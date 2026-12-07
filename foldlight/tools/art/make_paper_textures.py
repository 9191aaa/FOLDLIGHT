"""Turn the GPT Image Playground outputs into FOLDLIGHT assets.

seamless(): variance-preserving cross-fade between the image and its half-offset
copy, so opposite edges match while grain contrast stays the same.
overlay(): luminance detail -> RGBA where bright grain is white and dark grain is
black, with alphas calibrated for a given base luminance so the average colour of
whatever it is drawn over stays put.
"""
import sys
import numpy as np
from PIL import Image

def seamless(a):
    h, w = a.shape[:2]
    b = np.roll(np.roll(a, h // 2, 0), w // 2, 1)
    y = np.sin(np.pi * (np.arange(h) + 0.5) / h)[:, None]
    x = np.sin(np.pi * (np.arange(w) + 0.5) / w)[None, :]
    wa = (x * y) ** 0.8                     # 1 in the middle, 0 at the edges
    if a.ndim == 3:
        wa = wa[..., None]
    wb = 1.0 - wa
    mean = a.mean(axis=(0, 1))
    mixed = wa * (a - mean) + wb * (b - mean)
    return mean + mixed / np.sqrt(wa ** 2 + wb ** 2)

def luminance(rgb):
    return rgb @ np.array([0.2126, 0.7152, 0.0722])

def overlay(lum, base_l, target_std, max_light=0.45, max_dark=0.55):
    d = lum - lum.mean()
    d = d / d.std() * target_std            # desired change in 0-255 levels
    d = np.clip(d, -3.2 * target_std, 3.2 * target_std)
    light = np.clip(d / (255.0 - base_l), 0, max_light)
    dark = np.clip(-d / base_l, 0, max_dark)
    rgb = np.where(d[..., None] > 0, 255, 0).astype(np.uint8).repeat(3, axis=2)
    alpha = np.where(d > 0, light, dark)
    out = np.dstack([rgb, (alpha * 255).round().astype(np.uint8)])
    return Image.fromarray(out, "RGBA")

def seam_report(name, a):
    lr = np.abs(a[:, 0] - a[:, -1]).mean(); tb = np.abs(a[0] - a[-1]).mean()
    adj = np.abs(a[:, 1:] - a[:, :-1]).mean()
    print(f"{name}: seam L/R {lr:.2f} T/B {tb:.2f} vs adjacent {adj:.2f}")

# Usage: python3 make_paper_textures.py CREAM.png SEA.png KEY_ART.png OUT_DIR
cream_path, sea_path, key_path, out = sys.argv[1:5]
cream = np.asarray(Image.open(cream_path).convert("RGB"), float)
teal = np.asarray(Image.open(sea_path).convert("RGB"), float)
seam_report("cream before", cream); seam_report("teal before", teal)
cream_s = seamless(cream); teal_s = seamless(teal)
seam_report("cream after", cream_s); seam_report("teal after", teal_s)

def half(a):
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    return np.asarray(im.resize((512, 512), Image.LANCZOS), float)

# Card paper: PAPER #e6e4d5 is ~228 luminance. Grain std ~4.5 levels.
overlay(luminance(half(cream_s)), 228.0, 4.5).save(f"{out}/paper_grain_card.png", optimize=True)
# Sea floor: rendered floors measure about 45-52 luminance. Grain std ~3.2 levels.
overlay(luminance(half(teal_s)), 48.0, 3.2).save(f"{out}/paper_grain_sea.png", optimize=True)

key = Image.open(key_path).convert("RGB")
# Lossless: lossy WebP leaves 8x8 blocks in the dark fog even at quality 98.
key.resize((1920, 1080), Image.LANCZOS).save(f"{out}/title_key_art.webp", lossless=True, method=6)
