#!/usr/bin/env python3
"""Genera las notas de publicación y el CHANGELOG bilingüe a partir de docs/notas/X.Y.Z.md.

Cada nota empieza por `# X.Y.Z (AAAA-MM-DD)` y tiene las secciones `## English` y `## Español`,
cada una con categorías `### Added/Changed/Fixed/...` o `### Añadido/Cambiado/Corregido/...`.

  python tools/notas_release.py [X.Y.Z]   escribe docs/RELEASE_NOTES.md (versiones desde el último tag)
  python tools/notas_release.py --changelog   escribe CHANGELOG.md con todas las versiones
  python tools/notas_release.py --comprobar   falla si CHANGELOG.md no está al día
"""
import argparse
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
IDIOMAS = ("English", "Español")
CATEGORIAS = {
    "English": ("Added", "Changed", "Fixed", "Removed", "Deprecated", "Security"),
    "Español": ("Añadido", "Cambiado", "Corregido", "Eliminado", "Obsoleto", "Seguridad"),
}


def clave(version):
    return tuple(int(parte) for parte in version.split("."))


def categorias(version, idioma, texto):
    """Devuelve las categorías de un idioma, en orden, validando sus nombres y que no estén vacías."""
    encontradas = []
    actual = None
    for linea in texto.splitlines():
        if linea.startswith("### "):
            actual = linea[4:].strip()
            if actual not in CATEGORIAS[idioma]:
                raise ValueError(f"{version} ({idioma}): categoría desconocida '{actual}'; usa {', '.join(CATEGORIAS[idioma])}")
            encontradas.append([actual, 0])
        elif linea.strip().startswith("- ") and encontradas:
            encontradas[-1][1] += 1
    if not encontradas:
        raise ValueError(f"{version} ({idioma}): falta una categoría '### {CATEGORIAS[idioma][0]}'")
    for nombre, lineas in encontradas:
        if not lineas:
            raise ValueError(f"{version} ({idioma}): la categoría '{nombre}' no tiene ningún punto '- '")
    return [nombre for nombre, _ in encontradas]


def leer(version, root=ROOT):
    ruta = Path(root) / "docs" / "notas" / f"{version}.md"
    if not ruta.is_file():
        raise ValueError(f"falta docs/notas/{version}.md")
    lineas = ruta.read_text(encoding="utf-8").splitlines()
    titulo = re.fullmatch(r"# (\d+\.\d+\.\d+) \((\d{4}-\d{2}-\d{2})\)", lineas[0] if lineas else "")
    if not titulo or titulo.group(1) != version:
        raise ValueError(f"docs/notas/{version}.md debe empezar por '# {version} (AAAA-MM-DD)'")
    secciones = {}
    actual = None
    for linea in lineas[1:]:
        if linea.startswith("## "):
            actual = linea[3:].strip()
            secciones[actual] = []
        elif actual:
            secciones[actual].append(linea)
    for idioma in IDIOMAS:
        if idioma not in secciones:
            raise ValueError(f"docs/notas/{version}.md no tiene la sección '## {idioma}'")
        secciones[idioma] = "\n".join(secciones[idioma]).strip()
    en = categorias(version, "English", secciones["English"])
    es = categorias(version, "Español", secciones["Español"])
    mapa = [CATEGORIAS["English"].index(c) for c in en], [CATEGORIAS["Español"].index(c) for c in es]
    if mapa[0] != mapa[1]:
        raise ValueError(f"{version}: English y Español deben tener las mismas categorías y en el mismo orden")
    return titulo.group(2), secciones


def versiones_con_nota(root=ROOT):
    nombres = (p.stem for p in (Path(root) / "docs" / "notas").glob("*.md"))
    return sorted((n for n in nombres if re.fullmatch(r"\d+\.\d+\.\d+", n)), key=clave, reverse=True)


def tags(root=ROOT):
    try:
        salida = subprocess.run(["git", "tag", "--list", "v*"], cwd=root, capture_output=True, text=True)
    except OSError:
        return []
    if salida.returncode:
        return []
    return [m.group(1) for t in salida.stdout.splitlines() if (m := re.fullmatch(r"v(\d+\.\d+\.\d+)", t))]


def generar(version, root=ROOT):
    """Notas de la release: las versiones posteriores al último tag anterior, hasta `version`."""
    anteriores = [t for t in tags(root) if clave(t) < clave(version)]
    minimo = max(map(clave, anteriores)) if anteriores else None
    incluidas = [v for v in versiones_con_nota(root)
                 if clave(v) <= clave(version) and (minimo is None or clave(v) > minimo)]
    if version not in incluidas:
        leer(version, root)  # falla con un mensaje claro si falta la nota
    leidas = {v: leer(v, root) for v in incluidas}
    bloques = []
    for idioma in IDIOMAS:
        bloques.append(f"# {idioma}")
        for v in incluidas:
            fecha, secciones = leidas[v]
            bloques.append(f"## {v} ({fecha})\n\n{secciones[idioma]}")
    return "\n\n".join(bloques) + "\n"


def changelog(root=ROOT):
    bloques = [
        "# Changelog",
        "Notas de cada versión en español e inglés. Formato [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) "
        "y versionado [SemVer](https://semver.org/lang/es/). Se genera con `python tools/notas_release.py --changelog` "
        "a partir de `docs/notas/`; no se edita a mano.",
        "## [Sin publicar]",
    ]
    for version in versiones_con_nota(root):
        fecha, secciones = leer(version, root)
        partes = [f"## [{version}] - {fecha}"]
        for idioma in IDIOMAS:
            cuerpo = re.sub(r"^### ", "#### ", secciones[idioma], flags=re.M)
            partes.append(f"### {idioma}\n\n{cuerpo}")
        bloques.append("\n\n".join(partes))
    return "\n\n".join(bloques) + "\n"


def escribir(ruta, contenido):
    ruta = Path(ruta)
    if not ruta.is_absolute():
        ruta = Path.cwd() / ruta
    ruta.write_text(contenido, encoding="utf-8", newline="\n")


def main(argv=None):
    parser = argparse.ArgumentParser(description="Genera las notas de publicación y el CHANGELOG.")
    parser.add_argument("version", nargs="?", default=None)
    parser.add_argument("--salida", default=str(ROOT / "docs" / "RELEASE_NOTES.md"))
    parser.add_argument("--changelog", action="store_true", help="escribe CHANGELOG.md")
    parser.add_argument("--comprobar", action="store_true", help="falla si CHANGELOG.md no está al día")
    args = parser.parse_args(argv)
    try:
        if args.changelog or args.comprobar:
            esperado = changelog()
            destino = ROOT / "CHANGELOG.md"
            if args.comprobar:
                if not destino.is_file() or destino.read_text(encoding="utf-8") != esperado:
                    print("CHANGELOG.md no está al día: ejecuta python tools/notas_release.py --changelog", file=sys.stderr)
                    return 1
                return 0
            escribir(destino, esperado)
            return 0
        version = args.version or (ROOT / "VERSION").read_text(encoding="utf-8").strip()
        if not re.fullmatch(r"\d+\.\d+\.\d+", version):
            parser.error("la versión debe tener el formato X.Y.Z")
        escribir(args.salida, generar(version))
    except (ValueError, OSError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
