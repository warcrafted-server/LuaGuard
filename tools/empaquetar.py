#!/usr/bin/env python3
"""Crea el ZIP instalable del addon en dist/NombreAddon-X.Y.Z.zip."""
from pathlib import Path
import re
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
NOMBRE = next(p.stem for p in sorted(ROOT.glob("*.toc")) if not p.stem.endswith("Dev"))
ADDON_DIRS = ("Core", "Locales", "Data", "State", "Engine", "UI", "Modules", "Media")
ADDON_FILES = (f"{NOMBRE}.toc", "LICENSE", "README.md", "README.en.md", "CHANGELOG.md")


def archivos():
    """Pares (ruta en el repo, ruta dentro de la carpeta del addon) de lo que se publica.

    Lo usa también enlazar.py para instalar la copia pública en el juego.
    """
    for nombre in ADDON_FILES:
        ruta = ROOT / nombre
        if ruta.is_file():
            yield ruta, nombre
    for carpeta in ADDON_DIRS:
        base = ROOT / carpeta
        if base.is_dir():
            for ruta in sorted(p for p in base.rglob("*") if p.is_file()):
                yield ruta, ruta.relative_to(ROOT).as_posix()


def main():
    version = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
    toc = (ROOT / f"{NOMBRE}.toc").read_text(encoding="utf-8")
    match = re.search(r"^## Version:\s*(.+)$", toc, re.M)
    if not match or match.group(1).strip() != version:
        print("VERSION no coincide con el TOC", file=sys.stderr)
        return 1
    destino = ROOT / "dist"
    destino.mkdir(exist_ok=True)
    zip_path = destino / f"{NOMBRE}-{version}.zip"
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as archivo:
        for ruta, relativa in archivos():
            archivo.write(ruta, f"{NOMBRE}/{relativa}")
    print(f"Creado {zip_path.relative_to(ROOT).as_posix()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
