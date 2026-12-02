#!/usr/bin/env python3
"""Genera el TOC de desarrollo (NombreDev.toc) a partir del principal.

La copia de desarrollo se activa en el juego con un enlace simbólico del repo en AddOns\\NombreDev.
No lleva identificador de CurseForge, para que su aplicación no actualice encima del repositorio.
"""
import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NOMBRE = next(p.stem for p in sorted(ROOT.glob("*.toc")) if not p.stem.endswith("Dev"))


def generar():
    lineas = (ROOT / f"{NOMBRE}.toc").read_text(encoding="utf-8").splitlines()
    salida = []
    for linea in lineas:
        if linea.startswith("## X-Curse-Project-ID:"):
            continue
        if linea.startswith("## Title:"):
            linea = f"## Title: {NOMBRE} (dev)"
        elif linea.startswith("## Version:"):
            linea = linea.rstrip() + "-dev"
        elif linea.startswith("## IconTexture:"):
            linea = linea.replace(f"AddOns/{NOMBRE}/", f"AddOns/{NOMBRE}Dev/")
        salida.append(linea)
    return "\n".join(salida) + "\n"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    destino = ROOT / f"{NOMBRE}Dev.toc"
    esperado = generar()
    if args.check:
        if not destino.exists() or destino.read_text(encoding="utf-8") != esperado:
            print(f"{NOMBRE}Dev.toc no está actualizado")
            return 1
        return 0
    destino.write_text(esperado, encoding="utf-8", newline="\n")
    print(f"Generado {NOMBRE}Dev.toc")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
