#!/usr/bin/env python3
"""Genera el glifo de marca (iniciales) y los iconos de lanzamiento.

Marca unificada del workspace:
  * factura_rapida  → XpressInvoice → glifo "XI"
  * citas_turnos    → XpressBook    → glifo "XB"

Salidas:
  * <app>/assets/brand_glyph.png — glifo marrón #513E0C sobre transparente,
    ajustado al bbox de la tinta (splash, paywall y PDFs lo usan como logo).
  * <app>/android/.../mipmap-*/ic_launcher.png — fondo amarillo #FBBF24 con
    el glifo marrón (PNG legacy).
  * <app>/android/.../mipmap-*/ic_launcher_foreground.png — glifo marrón
    sobre transparente (icono adaptativo; el fondo va en colors.xml).
"""
import os

from PIL import Image, ImageDraw, ImageFont

FONT = "/usr/share/fonts/aajohan-comfortaa-fonts/Comfortaa-Bold.otf"
YELLOW = (0xFB, 0xBF, 0x24, 255)  # #FBBF24
BROWN = (0x51, 0x3E, 0x0C, 255)  # #513E0C

APPS = {
    "factura_rapida": "XI",  # XpressInvoice
    "citas_turnos": "XB",  # XpressBook
}

LEGACY = {  # density -> px (ic_launcher.png, fondo a sangre)
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}
FG = {  # density -> px (ic_launcher_foreground.png, lienzo 108dp)
    "mdpi": 108,
    "hdpi": 162,
    "xhdpi": 216,
    "xxhdpi": 324,
    "xxxhdpi": 432,
}


def glyph_tight(text: str, margin: float = 0.08) -> Image.Image:
    """Glifo en lienzo cuadrado: la tinta ocupa 1-2*margin, centrada."""
    probe = ImageFont.truetype(FONT, 1000)
    bbox = probe.getbbox(text)
    ink_w, ink_h = bbox[2] - bbox[0], bbox[3] - bbox[1]

    canvas = 1024
    inner = int(canvas * (1 - 2 * margin))
    scale = inner / max(ink_w, ink_h)
    font = ImageFont.truetype(FONT, max(8, int(1000 * scale)))
    bbox = font.getbbox(text)
    ink_w, ink_h = bbox[2] - bbox[0], bbox[3] - bbox[1]

    img = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    x = canvas / 2 - (bbox[0] + bbox[2]) / 2
    y = canvas / 2 - (bbox[1] + bbox[3]) / 2
    draw.text((x, y), text, font=font, fill=BROWN)
    return img


def fit_ink(glyph: Image.Image, box: int, ink_frac: float) -> Image.Image:
    """Copia del glifo escalada para que su tinta ocupe ink_frac del lienzo."""
    ink = glyph.crop(glyph.split()[3].getbbox())
    target = max(1, int(box * ink_frac))
    scale = target / max(ink.size)
    resized = ink.resize(
        (max(1, round(ink.width * scale)), max(1, round(ink.height * scale))),
        Image.LANCZOS,
    )
    canvas = Image.new("RGBA", (box, box), (0, 0, 0, 0))
    canvas.alpha_composite(
        resized,
        ((box - resized.width) // 2, (box - resized.height) // 2),
    )
    return canvas


def main() -> None:
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.chdir(root)

    for app, text in APPS.items():
        print(f"{app}: glifo {text}")
        glyph = glyph_tight(text)

        glyph_path = f"{app}/assets/brand_glyph.png"
        glyph.save(glyph_path)
        print(f"  {glyph_path}")

        base = f"{app}/android/app/src/main/res"
        for density, size in LEGACY.items():
            icon = Image.new("RGBA", (size, size), YELLOW)
            icon.alpha_composite(fit_ink(glyph, size, 0.60))
            path = f"{base}/mipmap-{density}/ic_launcher.png"
            icon.save(path)
            print(f"  {path} ({size}px)")
        for density, size in FG.items():
            fg = fit_ink(glyph, size, 0.42)
            path = f"{base}/mipmap-{density}/ic_launcher_foreground.png"
            fg.save(path)
            print(f"  {path} ({size}px)")


if __name__ == "__main__":
    main()
