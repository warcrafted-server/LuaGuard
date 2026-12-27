#!/usr/bin/env python3
"""Genera Media/Badge.tga: el punto rojo sobre el que va el número de errores en el icono del minimapa.

Herramienta de desarrollo: necesita Pillow.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
LADO, S = 32, 8


def aviso():
    grande = LADO * S
    imagen = Image.new("RGBA", (grande, grande), (20, 6, 4, 0))
    pintor = ImageDraw.Draw(imagen)
    pintor.ellipse((S, S, grande - S, grande - S), fill=(20, 6, 4, 255))
    borde = 3 * S
    rojo = Image.new("RGBA", (grande, grande))
    trazo = ImageDraw.Draw(rojo)
    for y in range(grande):
        t = y / grande
        trazo.line((0, y, grande, y), fill=(round(224 - 90 * t), round(44 - 30 * t), round(30 - 20 * t), 255))
    mascara = Image.new("L", (grande, grande), 0)
    ImageDraw.Draw(mascara).ellipse((borde, borde, grande - borde, grande - borde), fill=255)
    imagen.paste(rojo, (0, 0), mascara)
    return imagen.resize((LADO, LADO), Image.LANCZOS)


if __name__ == "__main__":
    aviso().save(ROOT / "Media" / "Badge.tga")
