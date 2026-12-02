#!/usr/bin/env python3
"""Pruebas del addon fuera del juego: sintaxis, TOC, idiomas, notas y los tests de Lua (con lupa)."""
from pathlib import Path
import re
import subprocess
import sys

try:
    from lupa.lua51 import LuaRuntime
except ImportError as exc:
    raise SystemExit("Falta lupa.lua51; instala el paquete lupa (pip install lupa) para ejecutar las pruebas.") from exc

root = Path(__file__).resolve().parents[1]
nombre = next(p.stem for p in sorted(root.glob("*.toc")) if not p.stem.endswith("Dev"))
for test_file in sorted((root / "tests").glob("test_*.py")):
    subprocess.run([sys.executable, str(test_file)], cwd=root, check=True)

# TOC y versión
toc = (root / f"{nombre}.toc").read_text(encoding="utf-8")
version = (root / "VERSION").read_text(encoding="utf-8").strip()
toc_version = re.search(r"^## Version: (.+)$", toc, re.M).group(1)
assert version == toc_version, (version, toc_version)
dev_toc = subprocess.run([sys.executable, str(root / "tools" / "toc_dev.py"), "--check"],
                         cwd=root, capture_output=True, text=True)
assert dev_toc.returncode == 0, dev_toc.stderr or dev_toc.stdout

# Notas, cola de publicación y CHANGELOG de esta versión
assert (root / "docs" / "notas" / f"{version}.md").is_file(), f"Falta docs/notas/{version}.md"
cola = (root / "docs" / "PUBLICACIONES.md").read_text(encoding="utf-8")
assert re.search(rf"^\| {re.escape(version)} \|", cola, re.M), f"{version} no está en docs/PUBLICACIONES.md"
changelog = subprocess.run([sys.executable, str(root / "tools" / "notas_release.py"), "--comprobar"],
                           cwd=root, capture_output=True, text=True)
assert changelog.returncode == 0, changelog.stderr or changelog.stdout

# Todo el Lua está en el TOC y compila
listed = set(line.strip() for line in toc.splitlines() if line.strip().endswith(".lua"))
dirs = ["Core", "Locales", "Data", "State", "Engine", "UI", "Modules"]
sources = {str(path.relative_to(root)).replace("\\", "/") for folder in dirs
           if (root / folder).exists() for path in (root / folder).rglob("*.lua")}
assert sources <= listed, f"Lua no listado en TOC: {sorted(sources - listed)}"
assert all((root / path).is_file() for path in listed), f"El TOC lista archivos que no existen: {sorted(p for p in listed if not (root / p).is_file())}"
for source in sources:
    code = (root / source).read_text(encoding="utf-8")
    lua = LuaRuntime(unpack_returned_tuples=True)
    compiled, error = lua.eval("function(s) local fn, err = loadstring(s); return fn ~= nil, err end")(code)
    assert compiled, f"Error de sintaxis en {source}: {error}"

# Idiomas: cada idioma de `choices` tiene archivo y listado en el TOC, y todos traen las mismas claves.
locale_lua = (root / "Locales" / "Locale.lua").read_text(encoding="utf-8")
todos = re.findall(r'"([a-z]{2}[A-Z]{2})"', re.search(r"all = \{(.*?)\}", locale_lua, re.S).group(1))
elegibles = re.findall(r'"([a-z]{2}[A-Z]{2})"', re.search(r"choices = \{(.*?)\}", locale_lua, re.S).group(1))
alias = dict(re.findall(r'(\w+) = "(\w+)"', re.search(r"alias = \{(.*?)\}", locale_lua, re.S).group(1)))
assert len(todos) == 12 and set(elegibles) | set(alias) == set(todos), "Locale.lua debe cubrir los 12 idiomas del cliente"
claves = {}
for idioma in elegibles:
    archivo = f"Locales/{idioma}.lua"
    assert archivo in listed, f"{archivo} no está en el TOC"
    cuerpo = re.search(rf"NS\.L\._{idioma}\s*=\s*\{{(.*?)\n\}}", (root / archivo).read_text(encoding="utf-8"), re.S).group(1)
    claves[idioma] = set(re.findall(r"\b([A-Z][A-Z0-9_]*)\s*=", cuerpo))
referencia = claves["enUS"]
for idioma, conjunto in claves.items():
    assert conjunto == referencia, f"{idioma}: faltan {sorted(referencia - conjunto)}, sobran {sorted(conjunto - referencia)}"
for idioma in todos:
    assert re.search(rf"^## Notes-{idioma}:", toc, re.M) or idioma == "enUS", f"El TOC no tiene Notes-{idioma}"

# Codificación
for path in list(root.rglob("*.lua")) + list(root.rglob("*.md")):
    partes = path.relative_to(root).parts
    if partes[0] == "dist" or any(parte.startswith(".") for parte in partes):
        continue
    texto = path.read_text(encoding="utf-8")
    assert "Ã" not in texto and "�" not in texto, f"Acentos mal codificados en {path.relative_to(root).as_posix()}"

# Tests de Lua: no pueden crear globales fuera de las del addon (más las de tests/globals.txt, si existe)
mayus = nombre.upper()
allowed = {nombre, f"{nombre}Frame", f"{nombre}SettingsFrame", f"{nombre}DB", f"{nombre}CharDB",
           f"{nombre}_OnCompartmentClick", f"SLASH_{mayus}1", f"SLASH_{mayus}2", "SlashCmdList"}
allowed |= {f"{nombre}FrameTab{n}" for n in range(1, 10)}
extra = root / "tests" / "globals.txt"
if extra.is_file():
    allowed |= {linea.strip() for linea in extra.read_text(encoding="utf-8").splitlines() if linea.strip() and not linea.startswith("#")}
test_files = sorted((root / "tests").glob("test_*.lua"))
assert test_files, "No hay tests/test_*.lua"
for test_file in test_files:
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute("package.path = './?.lua;' .. package.path")
    lua.execute("dofile('tests/wowmock.lua')")
    before = set(lua.globals().keys())
    lua.execute(f"dofile({test_file.relative_to(root).as_posix()!r})")
    created = set(lua.globals().keys()) - before
    assert created <= allowed, f"Globales no permitidas en {test_file.name}: {sorted(created - allowed)}"
print(f"{nombre}: todas las comprobaciones pasaron.")
