#!/usr/bin/env python3
"""Aplica la paleta BuscandoAndo a los iconos de lanzamiento.

- factura_rapida: el fondo navy #0D253D de los PNG legacy pasa a marrón
  #513E0C (el glifo dorado no se toca; el adaptativo usa colors.xml).
- citas_turnos: icono nuevo — cuadrado amarillo #FBBF24 con el glifo
  event_available en marrón #513E0C (PNG legacy + foreground adaptativo).
"""
from PIL import Image, ImageDraw, ImageFont

FONT = "/home/yanlerod/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf"
GLYPH = chr(0xE23F)  # event_available (Icons.event_available)
YELLOW = (0xFB, 0xBF, 0x24, 255)   # #FBBF24
BROWN = (0x51, 0x3E, 0x0C, 255)    # #513E0C
NAVY = (0x0D, 0x25, 0x3D)          # #0D253D

LEGACY = {  # density -> px (ic_launcher.png)
    "mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192,
}
FG = {  # density -> px (ic_launcher_foreground.png, lienzo 108dp)
    "mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432,
}


def glyph_layer(canvas: int, frac: float) -> Image.Image:
    """Glifo centrado cuya altura de tinta es `frac` del lienzo."""
    fs = canvas
    font = ImageFont.truetype(FONT, fs)
    bbox = font.getbbox(GLYPH)
    ink_h = bbox[3] - bbox[1]
    fs = max(8, int(fs * (canvas * frac) / ink_h))
    font = ImageFont.truetype(FONT, fs)
    bbox = font.getbbox(GLYPH)
    layer = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    x = canvas / 2 - (bbox[0] + bbox[2]) / 2
    y = canvas / 2 - (bbox[1] + bbox[3]) / 2
    draw.text((x, y), GLYPH, font=font, fill=BROWN)
    return layer


def recolor_navy(path: str) -> None:
    """Sustituye el fondo navy por marrón conservando el glifo dorado."""
    img = Image.open(path).convert("RGBA")
    px = img.load()
    w, h = img.size
    changed = 0
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            d = ((r - NAVY[0]) ** 2 + (g - NAVY[1]) ** 2 + (b - NAVY[2]) ** 2) ** 0.5
            if d < 120:  # navy puro y sus mezclas hacia el glifo
                px[x, y] = (BROWN[0], BROWN[1], BROWN[2], a)
                changed += 1
    img.save(path)
    print(f"  {path}: {changed} px recoloreados")


def make_citas_icons() -> None:
    base = "citas_turnos/android/app/src/main/res"
    for density, size in LEGACY.items():
        icon = Image.new("RGBA", (size, size), YELLOW)
        icon.alpha_composite(glyph_layer(size, 0.58))
        path = f"{base}/mipmap-{density}/ic_launcher.png"
        icon.save(path)
        print(f"  {path} ({size}px)")
    for density, size in FG.items():
        fg = glyph_layer(size, 0.46)
        path = f"{base}/mipmap-{density}/ic_launcher_foreground.png"
        fg.save(path)
        print(f"  {path} ({size}px)")


if __name__ == "__main__":
    import os

    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.chdir(root)

    print("factura_rapida: navy -> marrón")
    for density in LEGACY:
        recolor_navy(
            f"factura_rapida/android/app/src/main/res/mipmap-{density}/ic_launcher.png"
        )

    print("citas_turnos: icono nuevo amarillo + marrón")
    make_citas_icons()
