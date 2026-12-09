#!/usr/bin/env python3
"""Generates Android launcher icons for every app × flavor.

Dark BMS tile (#0A0C0F) with the lime accent (#C8F560) monogram in Urbanist
ExtraBold. Non-prod flavors get a coloured band (DEV / STG) so side-by-side
installs are easy to tell apart. Re-run after changing an app's monogram:

    python3 tool/generate_launcher_icons.py
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONT = ROOT / "packages/bms_theme/assets/fonts/Urbanist-ExtraBold.ttf"
APPS = {"station_manager": "St", "service_app": "Sv", "rider_app": "R"}
FLAVORS = {"main": None, "dev": ("DEV", "#FFB547"), "staging": ("STG", "#7CC4FF")}
SIZES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
BG, ACC = "#0A0C0F", "#C8F560"


def render(mono: str, band, size: int = 512) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((0, 0, size - 1, size - 1), radius=int(size * 0.22), fill=BG)
    f = ImageFont.truetype(str(FONT), int(size * (0.5 if len(mono) > 1 else 0.6)))
    box = d.textbbox((0, 0), mono, font=f)
    w, h = box[2] - box[0], box[3] - box[1]
    y_off = -size * 0.06 if band else 0
    d.text(((size - w) / 2 - box[0], (size - h) / 2 - box[1] + y_off), mono, font=f, fill=ACC)
    if band:
        label, colour = band
        top = int(size * 0.72)
        band_img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        bd = ImageDraw.Draw(band_img)
        bd.rectangle((0, top, size, size), fill=colour)
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, size - 1, size - 1), radius=int(size * 0.22), fill=255)
        img.paste(band_img, (0, 0), Image.composite(band_img, Image.new("RGBA", (size, size)), mask))
        lf = ImageFont.truetype(str(FONT), int(size * 0.17))
        lb = d.textbbox((0, 0), label, font=lf)
        d.text(((size - (lb[2] - lb[0])) / 2 - lb[0], top + (size - top - (lb[3] - lb[1])) / 2 - lb[1]), label, font=lf, fill=BG)
    return img


for app, mono in APPS.items():
    for flavor, band in FLAVORS.items():
        big = render(mono, band)
        for density, px in SIZES.items():
            out = ROOT / f"apps/{app}/android/app/src/{flavor}/res/mipmap-{density}/ic_launcher.png"
            out.parent.mkdir(parents=True, exist_ok=True)
            big.resize((px, px), Image.LANCZOS).save(out)
print("icons written")
