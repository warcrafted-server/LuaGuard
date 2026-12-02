#!/usr/bin/env python3
"""Genera un icono provisional con las iniciales del addon, en el estilo de la interfaz (madera oscura y filete dorado).

Crea docs/img/logo.png (400x400, para CurseForge) y Media/Icon.tga y Media/MinimapIcon.tga (64x64, para el juego).
Es un punto de partida para poder hacer la primera subida: sustitúyelo por el icono definitivo cuando lo haya.
Herramienta de desarrollo: necesita Pillow.
"""
from pathlib import Path
import re

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
NOMBRE = next(p.stem for p in sorted(ROOT.glob("*.toc")) if not p.stem.endswith("Dev"))
S = 4  # supermuestreo sobre un lienzo lógico de 400
FUENTES = (
    "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf",
    "C:/Windows/Fonts/georgiab.ttf",
    "C:/Windows/Fonts/timesbd.ttf",
    "/System/Library/Fonts/Supplemental/Georgia Bold.ttf",
)


def iniciales(nombre):
    letras = re.findall(r"[A-Z][a-z0-9]*", nombre)
    return "".join(parte[0] for parte in letras[:2]) or nombre[:2].upper()


def fuente(tamano):
    for ruta in FUENTES:
        if Path(ruta).is_file():
            return ImageFont.truetype(ruta, tamano)
    return ImageFont.load_default(tamano)


def dibujar():
    lado = 400 * S
    imagen = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
    pintor = ImageDraw.Draw(imagen)
    pintor.rounded_rectangle((0, 0, lado - 1, lado - 1), radius=70 * S, fill=(26, 19, 13, 255))
    pintor.rounded_rectangle((14 * S, 14 * S, lado - 14 * S, lado - 14 * S), radius=58 * S, outline=(158, 122, 51, 255), width=6 * S)
    pintor.rounded_rectangle((30 * S, 30 * S, lado - 30 * S, lado - 30 * S), radius=44 * S, outline=(84, 64, 33, 255), width=2 * S)
    texto = iniciales(NOMBRE)
    letra = fuente(190 * S if len(texto) == 1 else 150 * S)
    caja = pintor.textbbox((0, 0), texto, font=letra)
    x = (lado - (caja[2] - caja[0])) / 2 - caja[0]
    y = (lado - (caja[3] - caja[1])) / 2 - caja[1]
    brillo = Image.new("RGBA", imagen.size, (0, 0, 0, 0))
    ImageDraw.Draw(brillo).text((x, y), texto, font=letra, fill=(255, 209, 0, 150))
    imagen.alpha_composite(brillo.filter(ImageFilter.GaussianBlur(14 * S)))
    pintor.text((x, y), texto, font=letra, fill=(255, 209, 0, 255))
    return imagen.resize((400, 400), Image.LANCZOS)


def main():
    logo = dibujar()
    (ROOT / "docs" / "img").mkdir(parents=True, exist_ok=True)
    (ROOT / "Media").mkdir(exist_ok=True)
    logo.save(ROOT / "docs" / "img" / "logo.png")
    pequeno = logo.resize((64, 64), Image.LANCZOS)
    pequeno.save(ROOT / "Media" / "Icon.tga")
    pequeno.save(ROOT / "Media" / "MinimapIcon.tga")
    print(f"Iconos de {NOMBRE} generados con las iniciales «{iniciales(NOMBRE)}»")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
