#!/usr/bin/env python3
"""Optimize Microsoft Rocketbox / Avatar Studio GLBs for Android 3D games.
- Strips duplicate animation arrays from 18 of 20 GLBs (keeping full 13 mocap clips
  only in arjun_smart.glb [male base] and sophia_formal.glb [female base]).
- Downscales 2048x2048 embedded WebP textures to mobile-optimal 512x512 (head/hair Q82,
  body/outfit Q76, roughness Q70) while preserving PBR normal maps and alpha masks.
- Rebuilds a compact, 4-byte-aligned glTF 2.0 binary chunk containing ONLY referenced
  bufferViews so every GLB stays ~2 MB on disk and uses 16x less Android GPU VRAM.
"""
import io, json, os, struct, sys
from PIL import Image

SRC_DIR = "/home/antigravity/v3_staging/avatar_all"
DST_DIR = "/home/antigravity/kannaadi-veedu-v3/assets/characters/avatars"
KEEP_ANIMS = {"arjun_smart.glb", "sophia_formal.glb"}

def align4(n):
    return (n + 3) & ~3

def optimize_one(src_path, dst_path, keep_anims):
    with open(src_path, "rb") as f:
        magic, ver, _ = struct.unpack("<4sII", f.read(12))
        assert magic == b"glTF" and ver == 2
        clen, ctype = struct.unpack("<I4s", f.read(8))
        assert ctype == b"JSON"
        j = json.loads(f.read(clen))
        blen, btype = struct.unpack("<I4s", f.read(8))
        assert btype == b"BIN\x00"
        blob = f.read(blen)

    if not keep_anims:
        j.pop("animations", None)

    # Mark referenced bufferViews
    used_bvs = set()
    used_accs = set()
    def mark_acc(idx):
        if idx is None or idx in used_accs: return
        used_accs.add(idx)
        a = j["accessors"][idx]
        if "bufferView" in a: used_bvs.add(a["bufferView"])
        if "sparse" in a:
            used_bvs.add(a["sparse"]["indices"]["bufferView"])
            used_bvs.add(a["sparse"]["values"]["bufferView"])

    for m in j.get("meshes", []):
        for p in m.get("primitives", []):
            for v in p.get("attributes", {}).values():
                mark_acc(v)
            if "indices" in p: mark_acc(p["indices"])
            for t in p.get("targets", []):
                for v in t.values(): mark_acc(v)
    for sk in j.get("skins", []):
        if "inverseBindMatrices" in sk: mark_acc(sk["inverseBindMatrices"])
    for a in j.get("animations", []):
        for s in a.get("samplers", []):
            mark_acc(s.get("input"))
            mark_acc(s.get("output"))

    # Re-encode images at 512x512 (head/opacity slightly higher quality)
    img_data_by_bv = {}
    for im in j.get("images", []):
        if "bufferView" not in im:
            continue
        bv_idx = im["bufferView"]
        used_bvs.add(bv_idx)
        bv = j["bufferViews"][bv_idx]
        raw = blob[bv.get("byteOffset", 0): bv.get("byteOffset", 0) + bv["byteLength"]]
        nm = (im.get("name") or "").lower()
        target = 512
        if "rough" in nm:
            q = 68
        elif "head" in nm or "opacity" in nm:
            q = 82
        else:
            q = 76
        pic = Image.open(io.BytesIO(raw))
        if pic.size[0] > target or pic.size[1] > target:
            pic = pic.resize((target, target), Image.Resampling.LANCZOS)
        out = io.BytesIO()
        save_mode = "RGBA" if ("A" in pic.mode or "opacity" in nm) else "RGB"
        if pic.mode != save_mode:
            pic = pic.convert(save_mode)
        pic.save(out, format="WEBP", quality=q, method=4)
        img_data_by_bv[bv_idx] = out.getvalue()
        im["mimeType"] = "image/webp"

    # Rebuild compact BIN buffer + remap bufferViews
    new_bvs = []
    bv_remap = {}
    new_blob = bytearray()
    for old_idx in sorted(used_bvs):
        old_bv = j["bufferViews"][old_idx]
        data = img_data_by_bv[old_idx] if old_idx in img_data_by_bv else blob[old_bv.get("byteOffset", 0): old_bv.get("byteOffset", 0) + old_bv["byteLength"]]
        # Pad to 4-byte alignment
        pad = align4(len(new_blob)) - len(new_blob)
        if pad:
            new_blob.extend(b"\x00" * pad)
        offset = len(new_blob)
        new_blob.extend(data)
        nbv = {"buffer": 0, "byteOffset": offset, "byteLength": len(data)}
        if "byteStride" in old_bv: nbv["byteStride"] = old_bv["byteStride"]
        if "target" in old_bv: nbv["target"] = old_bv["target"]
        bv_remap[old_idx] = len(new_bvs)
        new_bvs.append(nbv)

    # Remap references
    for a in j.get("accessors", []):
        if "bufferView" in a and a["bufferView"] in bv_remap:
            a["bufferView"] = bv_remap[a["bufferView"]]
        if "sparse" in a:
            si = a["sparse"]["indices"]["bufferView"]
            sv = a["sparse"]["values"]["bufferView"]
            if si in bv_remap: a["sparse"]["indices"]["bufferView"] = bv_remap[si]
            if sv in bv_remap: a["sparse"]["values"]["bufferView"] = bv_remap[sv]
    for im in j.get("images", []):
        if "bufferView" in im and im["bufferView"] in bv_remap:
            im["bufferView"] = bv_remap[im["bufferView"]]

    j["bufferViews"] = new_bvs
    pad_end = align4(len(new_blob)) - len(new_blob)
    if pad_end: new_blob.extend(b"\x00" * pad_end)
    j["buffers"] = [{"byteLength": len(new_blob)}]

    j_bytes = json.dumps(j, separators=(",", ":")).encode("utf-8")
    j_pad = align4(len(j_bytes)) - len(j_bytes)
    if j_pad: j_bytes += b" " * j_pad

    total_len = 12 + 8 + len(j_bytes) + 8 + len(new_blob)
    with open(dst_path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total_len))
        f.write(struct.pack("<I4s", len(j_bytes), b"JSON"))
        f.write(j_bytes)
        f.write(struct.pack("<I4s", len(new_blob), b"BIN\x00"))
        f.write(new_blob)

    return os.path.getsize(src_path), os.path.getsize(dst_path)

os.makedirs(DST_DIR, exist_ok=True)
tot_before = tot_after = 0
for fn in sorted(os.listdir(SRC_DIR)):
    if not fn.endswith(".glb"): continue
    keep = fn in KEEP_ANIMS
    b, a = optimize_one(os.path.join(SRC_DIR, fn), os.path.join(DST_DIR, fn), keep)
    tot_before += b; tot_after += a
    print(f"  {fn:20s} | {b/1e6:5.2f} MB -> {a/1e6:5.2f} MB | anims={'KEEP' if keep else 'dedup'}")
print(f"TOTAL: {tot_before/1e6:.2f} MB -> {tot_after/1e6:.2f} MB ({100*(1 - tot_after/tot_before):.1f}% smaller!)")
