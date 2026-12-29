#!/usr/bin/env python3
"""Generate original app icon and UI/audio assets for Kannaadi Veedu."""
import math
import os
import random
import struct
import subprocess
import wave
from PIL import Image, ImageDraw, ImageFilter

ROOT = "/home/antigravity/kannaadi-veedu"
ASSETS = os.path.join(ROOT, "assets")
os.makedirs(os.path.join(ASSETS, "audio", "music"), exist_ok=True)
os.makedirs(os.path.join(ASSETS, "audio", "sfx"), exist_ok=True)
os.makedirs(os.path.join(ASSETS, "audio", "voice"), exist_ok=True)
os.makedirs(os.path.join(ASSETS, "textures"), exist_ok=True)

def make_icon():
    size = 512
    img = Image.new("RGBA", (size, size), (12, 16, 26, 255))
    d = ImageDraw.Draw(img)
    # Radial-like warm dark studio backdrop
    for r in range(260, 0, -4):
        t = 1.0 - r / 260.0
        col = (int(12 + 24 * t), int(18 + 30 * t), int(34 + 44 * t), 255)
        d.ellipse([256 - r, 236 - r, 256 + r, 236 + r], fill=col)

    # Outer glowing mirror ring
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([52, 52, 460, 460], outline=(44, 197, 192, 180), width=18)
    gd.ellipse([74, 74, 438, 438], outline=(245, 183, 66, 200), width=10)
    glow = glow.filter(ImageFilter.GaussianBlur(10))
    img = Image.alpha_composite(img, glow)
    d = ImageDraw.Draw(img)

    # Crisp mirror ring
    d.ellipse([56, 56, 456, 456], outline=(44, 197, 192, 230), width=6)
    d.ellipse([76, 76, 436, 436], outline=(245, 183, 66, 255), width=7)

    # Stylized modern glass house roof + facade (mirror reflection motif)
    # Roof
    d.polygon([(128, 250), (256, 134), (384, 250)], fill=(26, 36, 56, 240), outline=(245, 183, 66, 255))
    d.line([(120, 254), (256, 128), (392, 254)], fill=(245, 183, 66, 255), width=12)
    # Facade glass panes
    d.rectangle([156, 250, 356, 378], fill=(18, 28, 46, 250), outline=(44, 197, 192, 255), width=6)
    # Glowing window panes (house lights)
    panes = [
        (174, 268, 238, 314, (245, 195, 92, 235)),
        (274, 268, 338, 314, (70, 210, 204, 215)),
        (174, 326, 238, 364, (58, 178, 180, 190)),
        (274, 326, 338, 364, (245, 165, 68, 210)),
    ]
    for x1, y1, x2, y2, col in panes:
        d.rectangle([x1, y1, x2, y2], fill=col)
    # Center glass arch doorway
    d.rounded_rectangle([232, 290, 280, 378], radius=24, fill=(252, 224, 150, 255), outline=(245, 183, 66, 255), width=4)
    # Subtle water reflection line
    d.line([(118, 396), (394, 396)], fill=(44, 197, 192, 200), width=5)
    d.line([(160, 412), (352, 412)], fill=(245, 183, 66, 150), width=4)

    out = os.path.join(ASSETS, "icon.png")
    img.save(out, "PNG")
    print(f"Saved icon: {out}")

def write_wav(path, samples, sr=22050):
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        data = b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples)
        wf.writeframes(data)

def wav_to_ogg(wav_path, ogg_path, bitrate="48k"):
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-i", wav_path, "-c:a", "libvorbis", "-b:a", bitrate, ogg_path],
        check=True
    )
    os.remove(wav_path)

def make_sfx():
    sr = 22050
    rng = random.Random(42)

    # 1. click
    s = []
    for i in range(int(sr * 0.06)):
        t = i / sr
        env = math.exp(-t * 55)
        s.append(0.45 * env * math.sin(2 * math.pi * (920 - 400 * t) * t))
    write_wav(os.path.join(ASSETS, "audio/sfx/click.wav"), s, sr)

    # 2. notify (warm reality-show chime: D5-A5)
    s = []
    for i in range(int(sr * 0.55)):
        t = i / sr
        v = 0.0
        if t < 0.35:
            v += 0.38 * math.exp(-t * 9) * (math.sin(2 * math.pi * 587.33 * t) + 0.3 * math.sin(2 * math.pi * 1174.66 * t))
        if t >= 0.14:
            t2 = t - 0.14
            v += 0.36 * math.exp(-t2 * 7) * (math.sin(2 * math.pi * 880.0 * t2) + 0.25 * math.sin(2 * math.pi * 1760.0 * t2))
        s.append(v * 0.7)
    write_wav(os.path.join(ASSETS, "audio/sfx/notify.wav"), s, sr)

    # 3. footstep (soft tile/wood thud)
    s = []
    for i in range(int(sr * 0.11)):
        t = i / sr
        env = math.exp(-t * 36)
        s.append(0.32 * env * (math.sin(2 * math.pi * 115 * t) + 0.35 * (rng.random() * 2 - 1)))
    write_wav(os.path.join(ASSETS, "audio/sfx/footstep.wav"), s, sr)

    # 4. door (low creak + latch click)
    s = []
    for i in range(int(sr * 0.32)):
        t = i / sr
        v = 0.22 * math.exp(-t * 14) * math.sin(2 * math.pi * (180 + 40 * math.sin(t * 25)) * t)
        if 0.20 < t < 0.25:
            v += 0.35 * math.exp(-(t - 0.20) * 60) * (rng.random() * 2 - 1)
        s.append(v)
    write_wav(os.path.join(ASSETS, "audio/sfx/door.wav"), s, sr)

    # 5. kitchen (sizzle/clink)
    s = []
    for i in range(int(sr * 0.45)):
        t = i / sr
        env = math.sin(math.pi * t / 0.45)
        s.append(0.16 * env * (rng.random() * 2 - 1) + 0.22 * math.exp(-t * 18) * math.sin(2 * math.pi * 1480 * t))
    write_wav(os.path.join(ASSETS, "audio/sfx/kitchen.wav"), s, sr)

    # 6. water (gentle splash)
    s = []
    lp = 0.0
    for i in range(int(sr * 0.45)):
        t = i / sr
        env = math.exp(-t * 6.5) * min(1.0, t * 40)
        lp = 0.8 * lp + 0.2 * (rng.random() * 2 - 1)
        s.append(0.45 * env * lp)
    write_wav(os.path.join(ASSETS, "audio/sfx/water.wav"), s, sr)

    # 7. task_win (bright uplifting chord arpeggio)
    notes = [587.33, 739.99, 880.0, 1174.66]
    s = [0.0] * int(sr * 1.1)
    for idx, f in enumerate(notes):
        st = int(idx * 0.11 * sr)
        for i in range(st, len(s)):
            t = (i - st) / sr
            s[i] += 0.26 * math.exp(-t * 4.5) * math.sin(2 * math.pi * f * t)
    write_wav(os.path.join(ASSETS, "audio/sfx/task_win.wav"), s, sr)

    # 8. task_fail (low descending interval)
    s = [0.0] * int(sr * 0.65)
    for idx, f in enumerate([330.0, 246.94]):
        st = int(idx * 0.2 * sr)
        for i in range(st, len(s)):
            t = (i - st) / sr
            s[i] += 0.28 * math.exp(-t * 5.0) * math.sin(2 * math.pi * f * t)
    write_wav(os.path.join(ASSETS, "audio/sfx/task_fail.wav"), s, sr)

    # 9. nomination_bell (dramatic broadcast bronze bell)
    s = []
    for i in range(int(sr * 1.5)):
        t = i / sr
        env = math.exp(-t * 2.2)
        v = 0.4 * math.sin(2 * math.pi * 220 * t) + 0.28 * math.sin(2 * math.pi * 441.5 * t) + 0.18 * math.sin(2 * math.pi * 664 * t) + 0.1 * math.sin(2 * math.pi * 1046 * t)
        s.append(v * env * 0.72)
    write_wav(os.path.join(ASSETS, "audio/sfx/nomination_bell.wav"), s, sr)

    # 10. eviction_gong (deep dramatic reality gong)
    s = []
    for i in range(int(sr * 2.2)):
        t = i / sr
        env = math.exp(-t * 1.45) * min(1.0, t * 50)
        v = (0.48 * math.sin(2 * math.pi * 82.41 * t)
             + 0.30 * math.sin(2 * math.pi * 123.47 * t)
             + 0.22 * math.sin(2 * math.pi * 172.0 * t)
             + 0.12 * math.sin(2 * math.pi * 265.0 * t))
        s.append(v * env * 0.85)
    write_wav(os.path.join(ASSETS, "audio/sfx/eviction_gong.wav"), s, sr)
    print("Generated 10 SFX wav files.")

def make_music():
    sr = 22050
    # 1. ambient_house.ogg — warm Mohanam pentatonic (D E F# A B) loop, 16 seconds
    dur = 16.0
    n = int(sr * dur)
    melody = [293.66, 329.63, 369.99, 440.0, 493.88, 440.0, 369.99, 329.63,
              293.66, 440.0, 369.99, 493.88, 587.33, 493.88, 440.0, 369.99]
    s = [0.0] * n
    for i in range(n):
        t = i / sr
        # Gentle tanpura-like drone (D3 + A3)
        drone = 0.08 * math.sin(2 * math.pi * 146.83 * t) + 0.05 * math.sin(2 * math.pi * 220.0 * t)
        drone *= 0.85 + 0.15 * math.sin(2 * math.pi * 0.25 * t)
        # Soft warm pad chord swell
        pad = 0.05 * math.sin(2 * math.pi * 293.66 * t) + 0.04 * math.sin(2 * math.pi * 369.99 * t)
        pad *= 0.5 + 0.5 * math.sin(2 * math.pi * (1.0 / 8.0) * t)
        s[i] = drone + pad
    for idx, f in enumerate(melody):
        st = int(idx * 1.0 * sr)
        for j in range(int(sr * 1.4)):
            p = (st + j) % n
            t = j / sr
            env = math.exp(-t * 3.2) * min(1.0, t * 40)
            s[p] += 0.14 * env * (math.sin(2 * math.pi * f * t) + 0.2 * math.sin(2 * math.pi * f * 2 * t))
    w = os.path.join(ASSETS, "audio/music/ambient_house.wav")
    write_wav(w, s, sr)
    wav_to_ogg(w, os.path.join(ASSETS, "audio/music/ambient_house.ogg"), "48k")

    # 2. tension_nomination.ogg — 12 seconds deep pulse
    dur = 12.0
    n = int(sr * dur)
    s = [0.0] * n
    for i in range(n):
        t = i / sr
        beat = t % 1.0
        pulse = math.exp(-beat * 6.0) * (0.28 * math.sin(2 * math.pi * 73.42 * t) + 0.12 * math.sin(2 * math.pi * 110.0 * t))
        drone = 0.09 * math.sin(2 * math.pi * 73.42 * t + 0.3 * math.sin(2 * math.pi * 0.5 * t))
        tick = 0.08 * math.exp(-((t % 0.5) * 45)) * math.sin(2 * math.pi * 1200 * t)
        s[i] = pulse + drone + tick
    w = os.path.join(ASSETS, "audio/music/tension_nomination.wav")
    write_wav(w, s, sr)
    wav_to_ogg(w, os.path.join(ASSETS, "audio/music/tension_nomination.ogg"), "48k")

    # 3. finale_fanfare.ogg — 8 seconds celebratory fanfare
    dur = 8.0
    n = int(sr * dur)
    s = [0.0] * n
    chords = [
        (0.0, [293.66, 369.99, 440.0, 587.33]),
        (2.0, [329.63, 440.0, 493.88, 659.25]),
        (4.0, [392.0, 493.88, 587.33, 783.99]),
        (5.5, [293.66, 369.99, 440.0, 587.33, 880.0]),
    ]
    for start, freqs in chords:
        st = int(start * sr)
        for j in range(int(sr * 2.5)):
            p = st + j
            if p >= n:
                break
            t = j / sr
            env = math.exp(-t * 1.4) * min(1.0, t * 25)
            s[p] += env * sum(0.11 * math.sin(2 * math.pi * f * t) for f in freqs)
    w = os.path.join(ASSETS, "audio/music/finale_fanfare.wav")
    write_wav(w, s, sr)
    wav_to_ogg(w, os.path.join(ASSETS, "audio/music/finale_fanfare.ogg"), "48k")
    print("Generated 3 OGG music tracks.")

def make_malayalam_voices():
    # Host announcements synthesized with offline espeak-ng Malayalam voice (dra/ml)
    clips = [
        ("host_welcome", "കണ്ണാടി വീട്ടിലേക്ക് സ്വാഗതം. നിങ്ങളുടെ യാത്ര ഇന്ന് തുടങ്ങുന്നു.", 40, 140),
        ("host_morning", "ശുഭോദയം വീട്ടുകാരേ. പുതിയൊരു ദിവസം ആരംഭിക്കുന്നു.", 42, 145),
        ("host_task", "വീട്ടുകാരേ, ഇന്ന് പ്രധാന ചുമതലയുടെ ദിവസമാണ്. തയ്യാറാകൂ.", 38, 142),
        ("host_nomination", "നാമനിർദ്ദേശ പ്രക്രിയ ആരംഭിക്കുന്നു. മനസ്സിലുള്ള പേര് പറയുക.", 34, 132),
        ("host_voting", "വോട്ടെടുപ്പ് ആരംഭിച്ചു. നിങ്ങളുടെ വോട്ട് രേഖപ്പെടുത്തൂ.", 34, 135),
        ("host_eviction", "വീട്ടുകാരുടെ വോട്ടിലൂടെ ഇന്നത്തെ പുറത്താക്കൽ പ്രഖ്യാപിക്കുന്നു.", 30, 128),
        ("host_finale", "ഗ്രാൻഡ് ഫിനാലെ! കണ്ണാടി വീടിന്റെ വിജയിയെ പ്രഖ്യാപിക്കുന്നു.", 46, 136),
        ("host_winner", "അഭിനന്ദനങ്ങൾ! നിങ്ങളാണ് കണ്ണാടി വീടിന്റെ വിജയി!", 50, 138),
        ("host_player_out", "വിട പറയേണ്ട സമയമായി. നിങ്ങളുടെ യാത്ര മനോഹരമായിരുന്നു.", 30, 126),
        # Generic mood/interaction reactions across pitch variants for natural character variety
        ("react_friendly_m", "നമസ്കാരം! എല്ലാം നല്ലതുപോലെ പോകുന്നില്ലേ?", 42, 150),
        ("react_friendly_f", "ഹായ്! നിന്നെ കണ്ടതിൽ വളരെ സന്തോഷം.", 74, 152),
        ("react_happy_m", "അടിപൊളി! അത് എനിക്ക് ഒത്തിരി ഇഷ്ടപ്പെട്ടു.", 48, 155),
        ("react_happy_f", "വൗ! ശരിക്കും സന്തോഷമായി.", 82, 156),
        ("react_angry_m", "അത് ശരിയല്ല! എനിക്ക് ഇത് ഇഷ്ടപ്പെട്ടില്ല.", 32, 162),
        ("react_angry_f", "അങ്ങനെ പറയുന്നത് മോശമാണ്!", 68, 165),
        ("react_sad_m", "എനിക്ക് കുറച്ച് വിഷമമുണ്ട്. ഒന്ന് ആലോചിക്കണം.", 36, 130),
        ("react_sad_f", "ഇത് കേട്ടപ്പോൾ സങ്കടം തോന്നി.", 70, 132),
        ("react_alliance_m", "നമുക്ക് ഒരുമിച്ച് മുന്നോട്ട് പോകാം. വിശ്വസിക്കാം.", 38, 144),
        ("react_alliance_f", "നീ എന്റെ കൂടെ നിന്നാൽ ഞാനും നിന്റെ കൂടെയുണ്ടാകും.", 76, 146),
        ("react_apology_m", "ക്ഷമിക്കണം, എന്റെ ഭാഗത്ത് തെറ്റുണ്ടായി.", 40, 138),
        ("react_apology_f", "സോറി, മനഃപൂർവ്വം പറഞ്ഞതല്ല.", 74, 140),
        ("react_gossip_m", "ഇന്നത്തെ കളിയെക്കുറിച്ച് എന്താണ് നിന്റെ അഭിപ്രായം?", 44, 148),
        ("react_gossip_f", "ശ്രദ്ധിച്ചോ? വീട്ടിൽ പുതിയ ഗ്രൂപ്പുകൾ വരുന്നുണ്ട്.", 78, 152),
    ]
    for name, text, pitch, speed in clips:
        wav_path = os.path.join(ASSETS, f"audio/voice/{name}.wav")
        ogg_path = os.path.join(ASSETS, f"audio/voice/{name}.ogg")
        subprocess.run(
            ["espeak-ng", "-v", "ml", "-p", str(pitch), "-s", str(speed), "-w", wav_path, text],
            check=True
        )
        wav_to_ogg(wav_path, ogg_path, "32k")
    print(f"Generated {len(clips)} Malayalam voice OGG clips.")

def make_textures():
    # Lightweight seamless procedural textures (256x256) for realism on Android
    rng = random.Random(101)

    # Marble floor tile
    img = Image.new("RGB", (256, 256), (226, 222, 214))
    d = ImageDraw.Draw(img)
    for y in range(0, 256, 64):
        for x in range(0, 256, 64):
            shade = rng.randint(-8, 8)
            d.rectangle([x, y, x + 63, y + 63], fill=(226 + shade, 222 + shade, 214 + shade))
            # Subtle vein
            vx = x + rng.randint(4, 20)
            vy = y + rng.randint(4, 20)
            d.line([(vx, vy), (vx + rng.randint(15, 38), vy + rng.randint(10, 35))], fill=(200, 194, 184), width=2)
    for g in range(0, 256, 64):
        d.line([(g, 0), (g, 255)], fill=(182, 176, 166), width=2)
        d.line([(0, g), (255, g)], fill=(182, 176, 166), width=2)
    img.save(os.path.join(ASSETS, "textures/marble_floor.png"))

    # Teakwood floor
    img = Image.new("RGB", (256, 256), (138, 92, 54))
    d = ImageDraw.Draw(img)
    for row in range(8):
        y0 = row * 32
        base = rng.randint(-12, 12)
        d.rectangle([0, y0, 255, y0 + 30], fill=(138 + base, 92 + int(base * 0.7), 54 + int(base * 0.5)))
        for k in range(18):
            gy = y0 + rng.randint(2, 28)
            d.line([(0, gy), (255, gy)], fill=(116 + base, 74 + int(base * 0.5), 42 + int(base * 0.4)), width=1)
        d.line([(0, y0 + 31), (255, y0 + 31)], fill=(86, 54, 30), width=1)
        jx = (row * 73 + 40) % 256
        d.line([(jx, y0), (jx, y0 + 31)], fill=(86, 54, 30), width=1)
    img.save(os.path.join(ASSETS, "textures/teak_floor.png"))

    # Garden grass turf
    img = Image.new("RGB", (256, 256), (62, 124, 58))
    px = img.load()
    for y in range(256):
        for x in range(256):
            n = rng.randint(-18, 18)
            px[x, y] = (max(0, min(255, 62 + n // 2)), max(0, min(255, 128 + n)), max(0, min(255, 56 + n // 2)))
    img.filter(ImageFilter.GaussianBlur(0.6)).save(os.path.join(ASSETS, "textures/grass_turf.png"))

    # Bathroom ceramic tile
    img = Image.new("RGB", (256, 256), (206, 224, 228))
    d = ImageDraw.Draw(img)
    for y in range(0, 256, 32):
        for x in range(0, 256, 32):
            s = rng.randint(-6, 6)
            d.rectangle([x, y, x + 30, y + 30], fill=(202 + s, 222 + s, 226 + s))
    img.save(os.path.join(ASSETS, "textures/bath_tile.png"))

    # Woven fabric normal-ish / albedo tint texture for realistic clothes
    img = Image.new("RGB", (128, 128), (235, 235, 235))
    px = img.load()
    for y in range(128):
        for x in range(128):
            weave = 12 if ((x + y) % 4 < 2) else -10
            jitter = rng.randint(-5, 5)
            v = max(180, min(255, 236 + weave + jitter))
            px[x, y] = (v, v, v)
    img.save(os.path.join(ASSETS, "textures/fabric_weave.png"))
    print("Generated 5 procedural PBR base textures.")

if __name__ == "__main__":
    make_icon()
    make_sfx()
    make_music()
    make_malayalam_voices()
    make_textures()
    print("ALL ASSETS GENERATED SUCCESSFULLY.")
