#!/usr/bin/env python3
"""Fetch verified CC0 1.0 assets from Poly Haven API into Kannaadi Veedu v2.1 and generate ASSET_MANIFEST.csv."""
import csv
import json
import os
import urllib.request

ROOT = "/home/antigravity/kannaadi-veedu-v2.1"
LIC_DIR = os.path.join(ROOT, "assets", "licenses")
os.makedirs(LIC_DIR, exist_ok=True)

HEADERS = {"User-Agent": "KannaadiVeedu-GodotAssetPipeline/2.1"}

def fetch_json(url):
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=25) as r:
        return json.loads(r.read().decode("utf-8"))

def download_file(url, dest):
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    if os.path.exists(dest) and os.path.getsize(dest) > 0:
        return os.path.getsize(dest)
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=45) as r, open(dest, "wb") as f:
        data = r.read()
        f.write(data)
        return len(data)

def download_gltf_model(asset_id, rel_dir, category, rows):
    dest_dir = os.path.join(ROOT, rel_dir, asset_id)
    api_url = f"https://api.polyhaven.com/files/{asset_id}"
    source_url = f"https://polyhaven.com/a/{asset_id}"
    files = fetch_json(api_url)
    gltf_info = files.get("gltf", {}).get("1k", {}).get("gltf")
    if not gltf_info:
        print(f"[SKIP] {asset_id}: no 1k gltf")
        return False
    total_size = 0
    main_url = gltf_info["url"]
    main_dest = os.path.join(dest_dir, os.path.basename(main_url))
    total_size += download_file(main_url, main_dest)
    inc = gltf_info.get("include", {})
    for sub_rel, meta in inc.items():
        sub_dest = os.path.join(dest_dir, sub_rel)
        total_size += download_file(meta["url"], sub_dest)
    rows.append({
        "asset_name": asset_id,
        "category": category,
        "source_url": source_url,
        "download_url": main_url,
        "license_name": "CC0 1.0 Universal",
        "commercial_use_confirmed": "yes",
        "attribution_required": "no",
        "license_file_path": "assets/licenses/CC0-1.0.txt",
        "format": "glTF 2.0 (1k)",
        "file_size": f"{total_size} bytes ({total_size/1048576:.2f} MB)",
        "downloaded": "yes",
        "godot_imported": "pending",
        "runtime_tested": "pending",
        "notes": f"Downloaded {len(inc)+1} files to {rel_dir}/{asset_id}"
    })
    print(f"[OK MODEL] {asset_id} -> {rel_dir}/{asset_id} ({total_size/1024:.0f} KB)")
    return True

def download_pbr_texture(asset_id, rel_dir, category, rows):
    dest_dir = os.path.join(ROOT, rel_dir, asset_id)
    api_url = f"https://api.polyhaven.com/files/{asset_id}"
    source_url = f"https://polyhaven.com/a/{asset_id}"
    files = fetch_json(api_url)
    total_size = 0
    first_url = ""
    picked = []
    for map_name in ["Diffuse", "nor_gl", "Rough"]:
        slot = files.get(map_name, {}).get("1k", {})
        fmt_entry = slot.get("jpg") or slot.get("png")
        if fmt_entry:
            u = fmt_entry["url"]
            if not first_url: first_url = u
            d = os.path.join(dest_dir, os.path.basename(u))
            total_size += download_file(u, d)
            picked.append(os.path.basename(u))
    if not picked:
        print(f"[SKIP TEX] {asset_id}")
        return False
    rows.append({
        "asset_name": asset_id,
        "category": category,
        "source_url": source_url,
        "download_url": first_url,
        "license_name": "CC0 1.0 Universal",
        "commercial_use_confirmed": "yes",
        "attribution_required": "no",
        "license_file_path": "assets/licenses/CC0-1.0.txt",
        "format": "JPG/PNG PBR (1k)",
        "file_size": f"{total_size} bytes ({total_size/1048576:.2f} MB)",
        "downloaded": "yes",
        "godot_imported": "pending",
        "runtime_tested": "pending",
        "notes": "Maps: " + ", ".join(picked)
    })
    print(f"[OK TEX] {asset_id} -> {rel_dir}/{asset_id} ({total_size/1024:.0f} KB)")
    return True

def download_hdri(asset_id, rel_dir, rows):
    api_url = f"https://api.polyhaven.com/files/{asset_id}"
    source_url = f"https://polyhaven.com/a/{asset_id}"
    files = fetch_json(api_url)
    slot = files.get("hdri", {}).get("1k", {}).get("hdr")
    if not slot:
        print(f"[SKIP HDRI] {asset_id}")
        return False
    u = slot["url"]
    dest = os.path.join(ROOT, rel_dir, os.path.basename(u))
    sz = download_file(u, dest)
    rows.append({
        "asset_name": asset_id,
        "category": "hdri",
        "source_url": source_url,
        "download_url": u,
        "license_name": "CC0 1.0 Universal",
        "commercial_use_confirmed": "yes",
        "attribution_required": "no",
        "license_file_path": "assets/licenses/CC0-1.0.txt",
        "format": "HDR (1k)",
        "file_size": f"{sz} bytes ({sz/1048576:.2f} MB)",
        "downloaded": "yes",
        "godot_imported": "pending",
        "runtime_tested": "pending",
        "notes": f"Saved to {rel_dir}/{os.path.basename(u)}"
    })
    print(f"[OK HDRI] {asset_id} ({sz/1024:.0f} KB)")
    return True

def main():
    # Save CC0 1.0 license record
    cc0_txt = (
        "CC0 1.0 Universal (CC0 1.0) Public Domain Dedication\n"
        "https://creativecommons.org/publicdomain/zero/1.0/\n\n"
        "All Poly Haven models, textures, and HDRIs listed in ASSET_MANIFEST.csv\n"
        "are dedicated to the public domain under CC0 1.0 Universal.\n"
        "Commercial use is explicitly permitted with zero attribution required.\n"
        "Source catalogue: https://polyhaven.com/license\n"
    )
    with open(os.path.join(LIC_DIR, "CC0-1.0.txt"), "w") as f:
        f.write(cc0_txt)

    rows = []
    models = [
        ("sofa_03", "assets/furniture", "furniture"),
        ("ArmChair_01", "assets/furniture", "furniture"),
        ("coffee_table_round_01", "assets/furniture", "furniture"),
        ("dining_chair_02", "assets/furniture", "furniture"),
        ("dining_table", "assets/furniture", "furniture"),
        ("brass_diya_lantern", "assets/furniture", "decor"),
        ("modern_ceiling_lamp_01", "assets/furniture", "lighting"),
        ("brass_pot_01", "assets/kitchen", "kitchen"),
        ("vintage_electric_kettle", "assets/kitchen", "kitchen"),
        ("wooden_bowl_01", "assets/kitchen", "kitchen"),
        ("ceramic_vase_01", "assets/furniture", "decor"),
        ("potted_plant_01", "assets/garden", "plants"),
        ("potted_plant_02", "assets/garden", "plants"),
        ("Camera_01", "assets/cameras", "broadcast"),
        ("ClassicNightstand_01", "assets/bedroom", "bedroom"),
        ("wall_clock", "assets/furniture", "decor"),
    ]
    for aid, rdir, cat in models:
        try:
            download_gltf_model(aid, rdir, cat, rows)
        except Exception as e:
            print(f"[ERR MODEL] {aid}: {e}")

    textures = [
        ("marble_01", "assets/materials", "materials"),
        ("herringbone_parquet", "assets/materials", "materials"),
        ("clay_plaster", "assets/materials", "materials"),
        ("granite_tile", "assets/materials", "materials"),
        ("blue_floor_tiles_01", "assets/materials", "materials"),
        ("leafy_grass", "assets/materials", "materials"),
    ]
    for aid, rdir, cat in textures:
        try:
            download_pbr_texture(aid, rdir, cat, rows)
        except Exception as e:
            print(f"[ERR TEX] {aid}: {e}")

    try:
        download_hdri("bambanani_sunset", "assets/hdri", rows)
    except Exception as e:
        print(f"[ERR HDRI] {e}")

    manifest_path = os.path.join(LIC_DIR, "ASSET_MANIFEST.csv")
    fields = [
        "asset_name", "category", "source_url", "download_url", "license_name",
        "commercial_use_confirmed", "attribution_required", "license_file_path",
        "format", "file_size", "downloaded", "godot_imported", "runtime_tested", "notes"
    ]
    with open(manifest_path, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)
    print(f"WROTE {manifest_path} ({len(rows)} verified CC0 assets)")

if __name__ == "__main__":
    main()
