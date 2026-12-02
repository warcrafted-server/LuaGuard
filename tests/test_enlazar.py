#!/usr/bin/env python3
"""tools/enlazar.py sobre una carpeta AddOns temporal: enlace de desarrollo, copia pública y quitar."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
nombre = next(p.stem for p in sorted(root.glob("*.toc")) if not p.stem.endswith("Dev"))


def enlazar(*args, addons):
    return subprocess.run([sys.executable, str(root / "tools" / "enlazar.py"), *args, "--addons", str(addons)],
                          capture_output=True, text=True, cwd=root)


with tempfile.TemporaryDirectory() as tmp:
    addons = Path(tmp)
    resultado = enlazar("dev", addons=addons)
    assert resultado.returncode == 0, resultado.stdout + resultado.stderr
    dev = addons / f"{nombre}Dev"
    assert (dev / f"{nombre}Dev.toc").is_file() and os.path.realpath(dev) == str(root.resolve())
    assert enlazar("dev", addons=addons).returncode == 0

    resultado = enlazar("publico", addons=addons)
    assert resultado.returncode == 0, resultado.stdout + resultado.stderr
    copia = addons / nombre
    assert (copia / f"{nombre}.toc").is_file() and not (copia / f"{nombre}Dev.toc").exists()
    assert not (copia / "tests").exists() and not (copia / "tools").exists()
    assert enlazar("publico", addons=addons).returncode == 0

    # Quitar el enlace no toca el repositorio; la copia real solo se quita pidiéndolo.
    assert enlazar("quitar", "dev", addons=addons).returncode == 0
    assert not dev.exists() and (root / f"{nombre}Dev.toc").is_file()
    assert enlazar("quitar", "publico", addons=addons).returncode == 0 and not copia.exists()

    # Una carpeta que ya existe y no es un enlace no se pisa con el enlace de desarrollo.
    (addons / f"{nombre}Dev").mkdir()
    assert enlazar("dev", addons=addons).returncode != 0
print("enlazar: correcto")
