#!/usr/bin/env python3
"""Genera el icono de LuaGuard en el estilo de la interfaz (madera oscura y filete dorado).

Dibuja un escudo (guard) con una luna creciente («lua» es luna en portugués y el nombre del lenguaje).
Crea docs/img/logo.png (400x400, para CurseForge) y Media/Icon.tga y Media/MinimapIcon.tga (64x64, para el juego).
Herramienta de desarrollo: necesita Pillow.
Desde la 0.2.0 el icono es un dibujo recortado con tools/arte_iconos.py de Uniframe: ejecutar esto lo sustituiría por el antiguo.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
S = 4  # supermuestreo sobre un lienzo lógico de 400
ORO = (255, 209, 0, 255)
FILETE = (158, 122, 51, 255)
FILETE_SUAVE = (84, 64, 33, 255)
FONDO = (26, 19, 13, 255)
ESCUDO = (44, 33, 20, 255)


def escudo(cx, ancho, alto, arriba):
    """Contorno de escudo: borde superior recto y punta abajo (coordenadas lógicas, ya a escala)."""
    mitad = ancho / 2
    hombro = arriba + alto * 0.45
    fondo = arriba + alto
    pasos = [i / 40 for i in range(1, 41)]
    derecha = [(cx + mitad * (1 - t ** 2) ** 0.55, hombro + (fondo - hombro) * t ** 0.8) for t in pasos]
    izquierda = [(cx - x + cx, y) for x, y in reversed(derecha)]
    puntos = [(cx - mitad, arriba), (cx + mitad, arriba), (cx + mitad, hombro)] + derecha + izquierda + [(cx - mitad, hombro)]
    return [(x * S, y * S) for x, y in puntos]


def luna(cx, cy, radio):
    """Luna creciente: disco dorado al que se le resta otro desplazado."""
    lado = 400 * S
    mascara = Image.new("L", (lado, lado), 0)
    pintor = ImageDraw.Draw(mascara)
    pintor.ellipse(((cx - radio) * S, (cy - radio) * S, (cx + radio) * S, (cy + radio) * S), fill=255)
    corte = radio * 0.78
    ox, oy = cx + radio * 0.42, cy - radio * 0.22
    pintor.ellipse(((ox - corte) * S, (oy - corte) * S, (ox + corte) * S, (oy + corte) * S), fill=0)
    return mascara


def dibujar():
    lado = 400 * S
    imagen = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
    pintor = ImageDraw.Draw(imagen)
    pintor.rounded_rectangle((0, 0, lado - 1, lado - 1), radius=70 * S, fill=FONDO)
    pintor.rounded_rectangle((14 * S, 14 * S, lado - 14 * S, lado - 14 * S), radius=58 * S, outline=FILETE, width=6 * S)
    pintor.rounded_rectangle((30 * S, 30 * S, lado - 30 * S, lado - 30 * S), radius=44 * S, outline=FILETE_SUAVE, width=2 * S)

    contorno = escudo(200, 214, 262, 68)
    pintor.polygon(contorno, fill=ESCUDO)
    pintor.line(contorno + contorno[:2], fill=ORO, width=7 * S, joint="curve")
    interior = escudo(200, 178, 226, 86)
    pintor.line(interior + interior[:2], fill=FILETE, width=2 * S, joint="curve")

    mascara = luna(192, 190, 62)
    brillo = Image.new("RGBA", imagen.size, (0, 0, 0, 0))
    brillo.paste((255, 209, 0, 170), mask=mascara)
    imagen.alpha_composite(brillo.filter(ImageFilter.GaussianBlur(14 * S)))
    dorado = Image.new("RGBA", imagen.size, (0, 0, 0, 0))
    dorado.paste(ORO, mask=mascara)
    imagen.alpha_composite(dorado)
    return imagen.resize((400, 400), Image.LANCZOS)


def main():
    logo = dibujar()
    (ROOT / "docs" / "img").mkdir(parents=True, exist_ok=True)
    (ROOT / "Media").mkdir(exist_ok=True)
    logo.save(ROOT / "docs" / "img" / "logo.png")
    pequeno = logo.resize((64, 64), Image.LANCZOS)
    pequeno.save(ROOT / "Media" / "Icon.tga")
    pequeno.save(ROOT / "Media" / "MinimapIcon.tga")
    print("Iconos de LuaGuard generados")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
