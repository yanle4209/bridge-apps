#!/usr/bin/env python3
"""Genera el glifo de marca (iniciales) y los iconos de lanzamiento.

Glifo de marca en Playfair Display Bold (serif elegante, la cara de
display de la identidad; la UI sigue con su tipografía habitual).

Marca unificada del workspace:
  * factura_rapida  → XpressInvoice → glifo "XI"
  * citas_turnos    → XpressBook    → glifo "XB"

Ambos glifos se renderizan con el MISMO tamaño de fuente para que la
altura de letra sea idéntica en los dos iconos (el más ancho, "XB",
marca el límite del lienzo; "XI" queda más estrecho pero igual de
alto).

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

# Glifo del logo: Playfair Display Bold (serif elegante elegida para la
# marca). La fuente vive en el repo para que el generador sea reproducible.
FONT = os.path.join(
    os.path.dirname(os.path.abspath(__file__)), "fonts", "PlayfairDisplay.ttf"
)
FONT_WGHT = 700  # Bold: el peso alto aguanta en el icono pequeño


def _font(size: int) -> ImageFont.FreeTypeFont:
    """Playfair Display en el peso de marca (700)."""
    font = ImageFont.truetype(FONT, size)
    try:
        font.set_variation_by_axes([FONT_WGHT])
    except Exception:
        pass
    return font
YELLOW = (0xFB, 0xBF, 0x24, 255)  # #FBBF24
BROWN = (0x51, 0x3E, 0x0C, 255)  # #513E0C

APPS = {
    "factura_rapida": "XI",  # XpressInvoice
    "citas_turnos": "XB",  # XpressBook
    "xpress_menu": "XM",  # XpressMenu
}

CANVAS = 1024
MARGIN = 0.08  # margen del glifo dentro del lienzo del asset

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


def _common_font(texts: list[str]) -> ImageFont.FreeTypeFont:
    """Fuente a un tamaño común: el glifo más ancho marca el límite."""
    probe = _font(1000)
    inner = int(CANVAS * (1 - 2 * MARGIN))
    worst = max(
        (lambda b: max(b[2] - b[0], b[3] - b[1]))(probe.getbbox(t))
        for t in texts
    )
    return _font(max(8, int(1000 * inner / worst)))


def _glyph(text: str, font: ImageFont.FreeTypeFont) -> Image.Image:
    """Glifo centrado en lienzo transparente (asset de marca)."""
    img = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    bbox = font.getbbox(text)
    x = CANVAS / 2 - (bbox[0] + bbox[2]) / 2
    y = CANVAS / 2 - (bbox[1] + bbox[3]) / 2
    draw.text((x, y), text, font=font, fill=BROWN)
    return img


def _compose(inks: dict[str, Image.Image], box: int, ink_frac: float) -> dict:
    """Lienzos de [box] px con todos los glifos a la MISMA escala.

    La escala la marca el glifo más ancho: las alturas de letra quedan
    idénticas entre apps y solo varía el ancho.
    """
    ref_w = max(ink.width for ink in inks.values())
    scale = (box * ink_frac) / ref_w
    out = {}
    for text, ink in inks.items():
        resized = ink.resize(
            (max(1, round(ink.width * scale)), max(1, round(ink.height * scale))),
            Image.LANCZOS,
        )
        canvas = Image.new("RGBA", (box, box), (0, 0, 0, 0))
        canvas.alpha_composite(
            resized,
            ((box - resized.width) // 2, (box - resized.height) // 2),
        )
        out[text] = canvas
    return out


def main() -> None:
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.chdir(root)

    texts = list(APPS.values())
    font = _common_font(texts)
    glyphs = {t: _glyph(t, font) for t in texts}
    inks = {t: g.crop(g.split()[3].getbbox()) for t, g in glyphs.items()}
    print(
        "alturas de tinta:",
        {t: ink.size for t, ink in inks.items()},
        "(deben ser iguales)",
    )

    legacy = _compose(inks, max(LEGACY.values()), 0.60)
    fg = _compose(inks, max(FG.values()), 0.42)

    for app, text in APPS.items():
        print(f"{app}: glifo {text}")
        glyph_path = f"{app}/assets/brand_glyph.png"
        glyphs[text].save(glyph_path)
        print(f"  {glyph_path}")

        base = f"{app}/android/app/src/main/res"
        for density, size in LEGACY.items():
            icon = Image.new("RGBA", (size, size), YELLOW)
            icon.alpha_composite(
                legacy[text].resize((size, size), Image.LANCZOS)
            )
            path = f"{base}/mipmap-{density}/ic_launcher.png"
            icon.save(path)
            print(f"  {path} ({size}px)")
        for density, size in FG.items():
            path = f"{base}/mipmap-{density}/ic_launcher_foreground.png"
            fg[text].resize((size, size), Image.LANCZOS).save(path)
            print(f"  {path} ({size}px)")


if __name__ == "__main__":
    main()
