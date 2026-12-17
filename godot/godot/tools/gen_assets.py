# Generates Slide Runner's shipped assets deterministically in CI:
# 8 themed 2048x2048 ground textures (PNG) + 8 per-map music loops (OGG).
import numpy as np
from PIL import Image
import os, subprocess, wave as wave_mod

HERE = os.path.dirname(os.path.abspath(__file__))
TEX = os.path.join(HERE, "..", "assets", "tex")
MUS = os.path.join(HERE, "..", "assets", "music")
os.makedirs(TEX, exist_ok=True)
os.makedirs(MUS, exist_ok=True)
S = 2048

def fractal(base_size, octaves=5, seed=0):
    r = np.random.default_rng(seed)
    out = np.zeros((S, S), np.float32)
    amp = 1.0; total = 0.0; size = base_size
    for o in range(octaves):
        g = r.random((size, size)).astype(np.float32)
        img = Image.fromarray((g * 255).astype(np.uint8)).resize((S, S), Image.BICUBIC)
        out += np.asarray(img, np.float32) / 255.0 * amp
        total += amp; amp *= 0.55; size = min(size * 2, S)
    return out / total

def fine_grain(seed, strength=0.10):
    r = np.random.default_rng(seed)
    return (r.random((S, S)).astype(np.float32) - 0.5) * strength

IMPORT_TMPL = """[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://assets/tex/%s.png"

[params]

compress/mode=2
compress/high_quality=false
compress/lossy_quality=0.7
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""

def save(rgb, name):
    arr = (np.clip(rgb, 0, 1) * 255).astype(np.uint8)
    Image.fromarray(arr).save(os.path.join(TEX, "%s.png" % name))
    # VRAM-compressed ground textures: lossless storage was 35 MB of the APK for
    # surfaces that are procedural noise seen at speed. Godot fills in the uid and the
    # per-platform paths on first import; only the params matter here.
    with open(os.path.join(TEX, "%s.png.import" % name), "w") as f:
        f.write(IMPORT_TMPL % name)
    print(name, "ok", flush=True)

# 0 Sakura meadow + petals
n = fractal(6, 5, 100); d = fractal(64, 4, 101)
base = np.stack([0.55 + 0.25*d, 0.75 + 0.20*n, 0.45 + 0.2*d], -1)
r2 = np.random.default_rng(102)
pet = (r2.random((S, S)) > 0.9985)
py, px = np.nonzero(pet)
for y, x in zip(py, px):
    y0, y1 = max(0, y-3), min(S, y+4); x0, x1 = max(0, x-3), min(S, x+4)
    base[y0:y1, x0:x1] = [1.0, 0.75, 0.85]
base += fine_grain(103, 0.08)[..., None]
save(base, "ground0")

# 1 Golden Harvest wheat rows
n = fractal(8, 5, 110)
yy = np.arange(S, dtype=np.float32)[:, None]
rows1 = (0.5 + 0.5 * np.sin(yy * 2 * np.pi / 46.0 + n * 3.0))
base = np.stack([0.85 + 0.15*rows1*n, 0.68 + 0.2*rows1, 0.30 + 0.15*n], -1) * (0.8 + 0.25*rows1)[..., None]
base += fine_grain(113, 0.09)[..., None]
save(base, "ground1")

# 2 Sunset Canyon strata
n = fractal(4, 6, 120)
strata = (0.5 + 0.5 * np.sin(np.arange(S, dtype=np.float32)[:, None] * 2 * np.pi / 90.0 + n * 8.0))
base = np.stack([0.75 + 0.2*strata, 0.42 + 0.18*strata*n, 0.28 + 0.12*n], -1)
base += fine_grain(123, 0.10)[..., None]
save(base, "ground2")

# 3 Mystic Temple stone tiles + moss
n = fractal(32, 4, 130)
tx = np.arange(S)
tile = (((tx[:, None] // 128) + (tx[None, :] // 128)) % 2).astype(np.float32)
base = np.stack([0.42 + 0.10*tile + 0.15*n, 0.40 + 0.10*tile + 0.18*n, 0.38 + 0.08*tile + 0.12*n], -1)
moss = fractal(16, 4, 131)
m = moss > 0.62
base[m] = base[m] * 0.6 + np.array([0.2, 0.45, 0.2]) * 0.4
base += fine_grain(133, 0.08)[..., None]
save(base, "ground3")

# 4 Neon Cyber grid
n = fractal(8, 5, 140)
gx = (np.arange(S) % 128)
line = ((gx < 6)[:, None] | (gx < 6)[None, :]).astype(np.float32)
base = np.stack([0.10 + 0.15*n, 0.10 + 0.12*n, 0.16 + 0.15*n], -1)
base += line[..., None] * np.array([0.1, 0.85, 0.95], dtype=np.float32)
base += fine_grain(143, 0.06)[..., None]
save(base, "ground4")

# 5 Glacier ice + lava veins
n = fractal(6, 6, 150)
crack = np.abs(fractal(24, 5, 151) - 0.5) < 0.012
base = np.stack([0.65 + 0.25*n, 0.80 + 0.15*n, 0.95 + 0.05*n], -1)
base[crack] = [1.0, 0.45, 0.10]
base += fine_grain(153, 0.07)[..., None]
save(base, "ground5")

# 6 Sky Temple marble + clouds
n = fractal(5, 6, 160)
vein = np.abs(np.sin(n * 12.0))
base = np.stack([0.92 - 0.15*vein, 0.93 - 0.14*vein, 0.98 - 0.10*vein], -1)
cl = fractal(10, 5, 161) > 0.60
base[cl] = base[cl] * 0.85 + np.array([0.75, 0.85, 1.0], dtype=np.float32) * 0.15
base += fine_grain(163, 0.05)[..., None]
save(base, "ground6")

# 7 IMPOSSIBLE rainbow anomaly
h = fractal(4, 5, 170)
hue = (h + np.arange(S, dtype=np.float32)[:, None] / S * 0.5) % 1.0
i6 = (hue * 6) % 6
f = i6 - np.floor(i6); q = 1 - f
i0 = np.floor(i6).astype(int) % 6
r = np.select([i0==k for k in range(6)], [1,q,0,0,f,1])
g = np.select([i0==k for k in range(6)], [f,1,1,q,0,0])
b = np.select([i0==k for k in range(6)], [0,0,f,1,1,q])
base = np.stack([0.25+0.75*r, 0.25+0.75*g, 0.25+0.75*b], -1)
base += fine_grain(173, 0.08)[..., None]
save(base, "ground7")

SR = 44100
def synth_track(idx, path_wav):
    specs = [
        (261.6, [0,2,4,7,9], 96, 0.25, 0.6),
        (293.7, [0,2,4,5,7,9,11], 104, 0.35, 0.5),
        (220.0, [0,2,3,5,7,8,10], 88, 0.45, 0.4),
        (246.9, [0,1,4,5,7,8,11], 92, 0.30, 0.45),
        (261.6, [0,2,3,7,8], 128, 0.55, 0.8),
        (233.1, [0,3,5,6,7,10], 100, 0.40, 0.7),
        (277.2, [0,4,6,7,11], 84, 0.25, 0.55),
        (311.1, [0,1,3,6,8,9], 132, 0.60, 0.9),
    ]
    root, scale, bpm, sq_mix, bright = specs[idx]
    beat = 60.0 / bpm
    bars = int(112.0 / (beat * 4))
    dur = bars * 4 * beat
    n2 = int(dur * SR)
    out = np.zeros(n2, np.float32)
    roots = [0, 5 if len(scale) > 5 else 3, 3, 4]
    bar_len = int(4 * beat * SR)
    step_dur = beat / 2
    steps = int(dur / step_dur)
    mel_rng = np.random.default_rng(500 + idx)
    deg = 0
    for s in range(steps):
        deg += mel_rng.choice([-2,-1,-1,0,0,1,1,2])
        deg = max(-4, min(12, deg))
        octv, dg = divmod(deg, len(scale))
        f = root * 2.0 ** ((scale[dg % len(scale)] + 12 * octv) / 12.0)
        i0 = int(s * step_dur * SR); i1 = min(n2, int((s + 0.9) * step_dur * SR))
        if i1 <= i0: continue
        tt = np.arange(i1 - i0) / SR
        env = np.exp(-tt * (4.0 - bright * 2.0))
        wv = (1 - sq_mix) * np.sin(2 * np.pi * f * tt) + sq_mix * np.sign(np.sin(2 * np.pi * f * tt)) * 0.4
        wv += bright * 0.3 * np.sin(4 * np.pi * f * tt)
        out[i0:i1] += (wv * env * 0.30).astype(np.float32)
    for b in range(bars):
        chord_root = roots[b % len(roots)]
        f = root / 2 * 2.0 ** (scale[chord_root % len(scale)] / 12.0)
        i0 = b * bar_len; i1 = min(n2, i0 + bar_len)
        if i1 <= i0: break
        tt = np.arange(i1 - i0) / SR
        out[i0:i1] += (np.sin(2 * np.pi * f * tt) * (0.35 + 0.15 * np.sin(2 * np.pi * tt / (4 * beat))) * 0.35).astype(np.float32)
    hat_rng = np.random.default_rng(900 + idx)
    hats = int(dur / (beat / 2))
    for hnum in range(hats):
        if hnum % 2 == 0: continue
        i0 = int(hnum * beat / 2 * SR)
        ln = int(0.03 * SR)
        if i0 + ln > n2: continue
        noise = hat_rng.standard_normal(ln).astype(np.float32) * np.exp(-np.arange(ln) / (SR * 0.008))
        out[i0:i0+ln] += noise * 0.08
    out = np.tanh(out * 1.4) * 0.8
    fade = int(SR * 2)
    out[:fade] *= np.linspace(0, 1, fade); out[-fade:] *= np.linspace(1, 0, fade)
    stereo = np.stack([out, np.roll(out, int(0.011 * SR))], -1)
    data = (stereo * 32767).astype(np.int16)
    with wave_mod.open(path_wav, "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(data.tobytes())

for i in range(8):
    wav = os.path.join(MUS, "track%d.wav" % i)
    synth_track(i, wav)
    ogg = os.path.join(MUS, "track%d.ogg" % i)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "2", ogg], check=True)
    os.remove(wav)
    print("track%d ok" % i, flush=True)
print("ALL ASSETS DONE")
