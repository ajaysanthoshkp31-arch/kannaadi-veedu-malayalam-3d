#!/usr/bin/env python3
"""Generate v2.0 PBR textures, normal maps, Kerala wall art, contact shadows, SFX & broadcast-EQ Malayalam voices."""
import math
import os
import random
import struct
import subprocess
import wave
from PIL import Image, ImageDraw, ImageFilter

ROOT = "/home/antigravity/kannaadi-veedu-v2"
TEX = os.path.join(ROOT, "assets", "textures")
SFX = os.path.join(ROOT, "assets", "audio", "sfx")
VOICE = os.path.join(ROOT, "assets", "audio", "voice")
os.makedirs(TEX, exist_ok=True)
os.makedirs(SFX, exist_ok=True)
os.makedirs(VOICE, exist_ok=True)

def height_to_normal(h_img, strength=2.2):
    w, h = h_img.size
    hp = h_img.load()
    nimg = Image.new("RGB", (w, h), (128, 128, 255))
    np_ = nimg.load()
    for y in range(h):
        ym = (y - 1) % h
        yp = (y + 1) % h
        for x in range(w):
            xm = (x - 1) % w
            xp = (x + 1) % w
            dx = (hp[xp, y] - hp[xm, y]) / 255.0 * strength
            dy = (hp[x, yp] - hp[x, ym]) / 255.0 * strength
            nz = 1.0
            inv = 1.0 / math.sqrt(dx * dx + dy * dy + nz * nz)
            np_[x, y] = (
                max(0, min(255, int(((-dx * inv) * 0.5 + 0.5) * 255))),
                max(0, min(255, int(((-dy * inv) * 0.5 + 0.5) * 255))),
                max(0, min(255, int(((nz * inv) * 0.5 + 0.5) * 255))),
            )
    return nimg

def make_textures():
    rng = random.Random(2026)

    # 1. Organic skin micro-pore detail (grayscale multiplier tinted by skin_tone) + subtle normal map
    skin = Image.new("RGB", (256, 256), (242, 236, 232))
    sh = Image.new("L", (256, 256), 128)
    spx, shpx = skin.load(), sh.load()
    for y in range(256):
        for x in range(256):
            n = rng.randint(-7, 7)
            pore = -9 if (rng.random() < 0.045) else 0
            warm = int(4 * math.sin(x * 0.05) * math.cos(y * 0.05))
            v = 240 + n + pore + warm
            spx[x, y] = (max(200, min(255, v + 2)), max(195, min(255, v - 2)), max(190, min(255, v - 6)))
            shpx[x, y] = max(0, min(255, 128 + n * 2 + pore * 4))
    skin.filter(ImageFilter.GaussianBlur(0.5)).save(os.path.join(TEX, "skin_detail.png"))
    height_to_normal(sh.filter(ImageFilter.GaussianBlur(0.7)), 1.4).save(os.path.join(TEX, "skin_normal.png"))

    # 2. Warm luxury sandstone/marble floor + normal map (rich, NOT washed-out white!)
    m_img = Image.new("RGB", (256, 256), (178, 166, 150))
    m_h = Image.new("L", (256, 256), 160)
    md, mhd = ImageDraw.Draw(m_img), ImageDraw.Draw(m_h)
    for ty in range(0, 256, 64):
        for tx in range(0, 256, 64):
            shd = rng.randint(-10, 10)
            md.rectangle([tx + 1, ty + 1, tx + 62, ty + 62], fill=(176 + shd, 164 + shd, 148 + shd))
            for _ in range(3):
                vx, vy = tx + rng.randint(4, 30), ty + rng.randint(4, 30)
                ex, ey = min(tx + 61, vx + rng.randint(12, 34)), min(ty + 61, vy + rng.randint(8, 28))
                md.line([(vx, vy), ((vx + ex)//2 + rng.randint(-6, 6), (vy + ey)//2), (ex, ey)], fill=(142 + shd, 130 + shd, 118 + shd), width=1)
    for g in range(0, 256, 64):
        md.line([(g, 0), (g, 255)], fill=(122, 112, 100), width=2)
        md.line([(0, g), (255, g)], fill=(122, 112, 100), width=2)
        mhd.line([(g, 0), (g, 255)], fill=70, width=2)
        mhd.line([(0, g), (255, g)], fill=70, width=2)
    m_img.filter(ImageFilter.GaussianBlur(0.3)).save(os.path.join(TEX, "marble_v2.png"))
    height_to_normal(m_h.filter(ImageFilter.GaussianBlur(0.6)), 2.2).save(os.path.join(TEX, "marble_normal.png"))

    # 3. Rich polished Kerala teakwood planks + normal map
    t_img = Image.new("RGB", (256, 256), (112, 70, 38))
    t_h = Image.new("L", (256, 256), 150)
    td, thd = ImageDraw.Draw(t_img), ImageDraw.Draw(t_h)
    for row in range(8):
        y0 = row * 32
        b = rng.randint(-12, 12)
        td.rectangle([0, y0, 255, y0 + 30], fill=(116 + b, 72 + int(b * 0.7), 40 + int(b * 0.5)))
        for k in range(22):
            gy = y0 + rng.randint(1, 29)
            td.line([(0, gy), (255, gy)], fill=(88 + b, 52 + int(b * 0.5), 28 + int(b * 0.4)), width=1)
            thd.line([(0, gy), (255, gy)], fill=135 + rng.randint(-14, 14), width=1)
        td.line([(0, y0 + 31), (255, y0 + 31)], fill=(62, 36, 18), width=2)
        thd.line([(0, y0 + 31), (255, y0 + 31)], fill=65, width=2)
        jx = (row * 97 + 44) % 256
        td.line([(jx, y0), (jx, y0 + 31)], fill=(62, 36, 18), width=1)
        thd.line([(jx, y0), (jx, y0 + 31)], fill=70, width=1)
    t_img.save(os.path.join(TEX, "teak_v2.png"))
    height_to_normal(t_h, 2.5).save(os.path.join(TEX, "teak_normal.png"))

    # 4. Granite kitchen counter
    gr = Image.new("RGB", (256, 256), (42, 44, 50))
    gp = gr.load()
    for y in range(256):
        for x in range(256):
            r = rng.random()
            if r < 0.08:
                gp[x, y] = (145, 134, 118)
            elif r < 0.22:
                gp[x, y] = (68, 70, 78)
            else:
                v = rng.randint(-10, 10)
                gp[x, y] = (42 + v, 44 + v, 50 + v)
    gr.filter(ImageFilter.GaussianBlur(0.4)).save(os.path.join(TEX, "granite_v2.png"))

    # 5. Woven lounge rug (maroon + gold + teal geometric Kerala motif!)
    rug = Image.new("RGB", (256, 256), (98, 30, 36))
    rd = ImageDraw.Draw(rug)
    rd.rectangle([10, 10, 245, 245], outline=(212, 168, 72), width=6)
    rd.rectangle([24, 24, 231, 231], outline=(42, 148, 146), width=4)
    rd.polygon([(128, 48), (208, 128), (128, 208), (48, 128)], fill=(120, 40, 44), outline=(228, 184, 86))
    rd.ellipse([92, 92, 164, 164], fill=(34, 104, 108), outline=(232, 192, 96), width=4)
    rd.ellipse([112, 112, 144, 144], fill=(214, 166, 68))
    rug.save(os.path.join(TEX, "rug_v2.png"))

    # 6. Warm plaster wall texture
    pw = Image.new("RGB", (256, 256), (222, 212, 196))
    ppx = pw.load()
    for y in range(256):
        for x in range(256):
            n = rng.randint(-6, 6) + int(4 * math.sin(x * 0.08 + y * 0.04))
            ppx[x, y] = (222 + n, 212 + n, 196 + n)
    pw.filter(ImageFilter.GaussianBlur(0.8)).save(os.path.join(TEX, "plaster_wall.png"))

    # 7. Kerala backwaters sunset wall painting
    art = Image.new("RGB", (256, 160), (242, 178, 108))
    ad = ImageDraw.Draw(art)
    for y in range(160):
        t = y / 160.0
        if y < 95:
            col = (int(56 + 188 * (y / 95.0)), int(74 + 104 * (y / 95.0)), int(132 - 20 * (y / 95.0)))
        else:
            t2 = (y - 95) / 65.0
            col = (int(44 + 110 * (1 - t2)), int(88 + 40 * (1 - t2)), int(112 - 28 * t2))
        ad.line([(0, y), (255, y)], fill=col)
    ad.ellipse([104, 52, 152, 100], fill=(255, 224, 134))
    ad.polygon([(0, 96), (48, 80), (96, 94), (164, 78), (255, 96)], fill=(28, 52, 42))
    # Palm silhouette
    ad.line([(46, 118), (62, 52)], fill=(18, 28, 24), width=5)
    for dx, dy in [(-24, 8), (-18, -10), (4, -14), (22, -6), (26, 12)]:
        ad.line([(62, 52), (62 + dx, 52 + dy)], fill=(18, 28, 24), width=3)
    # Country boat
    ad.arc([148, 104, 212, 128], 10, 170, fill=(24, 22, 20), width=4)
    art.save(os.path.join(TEX, "wall_art_kerala.png"))

    # 8. Soft contact shadow decal (radial alpha PNG)
    cs = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    cpx = cs.load()
    for y in range(128):
        for x in range(128):
            d = math.hypot((x - 64) / 56.0, (y - 64) / 56.0)
            a = int(max(0.0, (1.0 - d * d)) ** 1.7 * 130)
            cpx[x, y] = (10, 12, 18, a)
    cs.save(os.path.join(TEX, "contact_shadow.png"))

    # 9. Detailed eye iris texture (warm rich South Indian dark-brown/amber ring!)
    iris = Image.new("RGB", (64, 64), (242, 238, 232))
    id_ = ImageDraw.Draw(iris)
    id_.ellipse([10, 10, 54, 54], fill=(38, 22, 12))
    id_.ellipse([14, 14, 50, 50], fill=(82, 48, 26))
    id_.ellipse([22, 22, 42, 42], fill=(12, 10, 10))
    id_.ellipse([34, 16, 42, 24], fill=(255, 255, 255))
    iris.save(os.path.join(TEX, "eye_iris.png"))
    print("Generated 9 v2.0 PBR textures & normal maps.")

def write_wav(path, samples, sr=22050):
    with wave.open(path, "w") as wf:
        wf.setnchannels(1); wf.setsampwidth(2); wf.setframerate(sr)
        data = b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples)
        wf.writeframes(data)

def make_new_sfx():
    sr = 22050
    rng = random.Random(77)

    # drink.wav
    s = [0.24 * math.exp(-((i / sr) % 0.16) * 28) * math.sin(2 * math.pi * (380 + 180 * ((i / sr) % 0.16)) * (i / sr)) for i in range(int(sr * 0.45))]
    write_wav(os.path.join(SFX, "drink.wav"), s, sr)

    # clean.wav (soft brush sweep)
    s = [0.16 * math.sin(math.pi * (i / int(sr * 0.45))) * (0.5 + 0.5 * math.sin(2 * math.pi * 6 * (i / sr))) * (rng.random() * 2 - 1) for i in range(int(sr * 0.45))]
    write_wav(os.path.join(SFX, "clean.wav"), s, sr)

    # exercise.wav (energetic pulse)
    s = [0.30 * math.exp(-((i / sr) % 0.28) * 18) * math.sin(2 * math.pi * 120 * (i / sr)) for i in range(int(sr * 0.56))]
    write_wav(os.path.join(SFX, "exercise.wav"), s, sr)

    # sit.wav (soft cushion thump)
    s = [0.28 * math.exp(-(i / sr) * 24) * math.sin(2 * math.pi * 92 * (i / sr)) for i in range(int(sr * 0.22))]
    write_wav(os.path.join(SFX, "sit.wav"), s, sr)

    # laugh.wav (light cheerful rising chimes)
    s = [0.0] * int(sr * 0.55)
    for k, f in enumerate([520, 620, 740]):
        st = int(k * 0.13 * sr)
        for i in range(st, min(len(s), st + int(0.16 * sr))):
            t = (i - st) / sr
            s[i] += 0.22 * math.exp(-t * 14) * math.sin(2 * math.pi * f * t)
    write_wav(os.path.join(SFX, "laugh.wav"), s, sr)

    # sigh.wav (gentle breathy exhale)
    lp = 0.0
    s = []
    for i in range(int(sr * 0.6)):
        t = i / sr
        env = math.sin(math.pi * t / 0.6) * 0.22
        lp = 0.9 * lp + 0.1 * (rng.random() * 2 - 1)
        s.append(lp * env * 2.2)
    write_wav(os.path.join(SFX, "sigh.wav"), s, sr)

    # hug.wav (warm harmonic swell)
    s = [0.20 * math.sin(math.pi * (i / int(sr * 0.65))) * (math.sin(2 * math.pi * 293.66 * (i / sr)) + 0.6 * math.sin(2 * math.pi * 440.0 * (i / sr))) for i in range(int(sr * 0.65))]
    write_wav(os.path.join(SFX, "hug.wav"), s, sr)

    # gasp.wav (quick tense stinger)
    s = [0.28 * math.exp(-(i / sr) * 9.0) * math.sin(2 * math.pi * (420 + 280 * (i / sr)) * (i / sr)) for i in range(int(sr * 0.35))]
    write_wav(os.path.join(SFX, "gasp.wav"), s, sr)
    print("Generated 8 new v2.0 SFX wav files.")

def synth_warm_ml(name, text, pitch, speed):
    raw_wav = os.path.join(VOICE, f"{name}_raw.wav")
    ogg = os.path.join(VOICE, f"{name}.ogg")
    subprocess.run(["espeak-ng", "-v", "ml", "-p", str(pitch), "-s", str(speed), "-w", raw_wav, text], check=True)
    # Warm broadcast EQ + gentle de-harshing + light compression
    af = "highpass=f=90,equalizer=f=240:t=q:w=1.2:g=3.5,equalizer=f=3800:t=q:w=1.5:g=-3.5,acompressor=threshold=-16dB:ratio=2.5"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw_wav, "-af", af, "-c:a", "libvorbis", "-b:a", "36k", ogg], check=True)
    os.remove(raw_wav)

def make_new_voices():
    clips = [
        # New emotions & actions
        ("react_laugh_m", "ഹാഹാ! അത് പൊളി തമാശയായിരുന്നു!", 50, 152),
        ("react_laugh_f", "ഹഹഹ! എനിക്ക് ചിരി അടക്കാൻ പറ്റുന്നില്ല!", 82, 154),
        ("react_cry_m", "ഇത് എനിക്ക് താങ്ങാൻ പറ്റുന്നില്ല… വളരെ വിഷമമായി.", 34, 122),
        ("react_cry_f", "എന്റെ മനസ്സ് വല്ലാതെ വേദനിക്കുന്നു…", 68, 124),
        ("react_hug_m", "സമാധാനിക്ക്… ഞാൻ എപ്പോഴും നിന്റെ കൂടെയുണ്ട്.", 40, 134),
        ("react_hug_f", "വിഷമിക്കണ്ട, നമ്മൾ ഒരുമിച്ച് നേരിടും.", 76, 136),
        ("react_secret_m", "ആരോടും പറയല്ലേ… ഒരു വലിയ രഹസ്യമുണ്ട്.", 36, 132),
        ("react_secret_f", "പതുക്കെ കേൾക്കൂ, ഇതൊരു രഹസ്യമാണ്.", 72, 134),
        ("react_confront_m", "ഇനി ഒളിച്ചുകളി വേണ്ട! സത്യം മുഖത്തുനോക്കി പറയൂ!", 30, 160),
        ("react_confront_f", "നേരിട്ട് പറയാൻ ധൈര്യമുണ്ടെങ്കിൽ പറയൂ!", 66, 160),
        ("react_support_m", "നീ ചെയ്തത് ശരിയാണ്, ഞാൻ നിന്നെ പിന്തുണയ്ക്കും.", 42, 142),
        ("react_support_f", "നല്ല ധൈര്യമുള്ള തീരുമാനം! ഞാൻ കൂടെയുണ്ട്.", 76, 144),
        ("host_day9", "അന്തിമ പോരാട്ടവും അവസാന നാമനിർദ്ദേശവും ആരംഭിക്കുന്നു.", 36, 134),
        ("host_tiebreak", "വോട്ടുകൾ സമനിലയിലാണ്! ഇനി ടൈ-ബ്രേക്ക് വോട്ടെടുപ്പ്!", 38, 138),
    ]
    for n, t, p, s in clips:
        synth_warm_ml(n, t, p, s)
    print(f"Generated {len(clips)} new broadcast-EQ Malayalam voice OGG clips.")

if __name__ == "__main__":
    make_textures()
    make_new_sfx()
    make_new_voices()
    print("ALL V2.0 ASSETS READY.")
