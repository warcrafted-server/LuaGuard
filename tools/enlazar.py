#!/usr/bin/env python3
"""Pone el addon en el juego para probarlo antes de publicar.

  python tools/enlazar.py dev        AddOns/NombreDev -> este repo (enlace): los cambios se ven con /reload
  python tools/enlazar.py publico    AddOns/Nombre = copia real de lo que se publica (como la de CurseForge)
  python tools/enlazar.py estado     qué hay ahora en AddOns
  python tools/enlazar.py quitar dev|publico

Carpeta AddOns: --addons RUTA, la variable WOW_ADDONS o, si no, la única C:/Wow/*/_forever_/Interface/AddOns.
La versión de desarrollo y la pública comparten globales y datos guardados: activa solo una a la vez.
En Windows el enlace es una unión de directorios (no pide permisos de administrador).
"""
import argparse
import glob
import os
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import empaquetar  # noqa: E402

ROOT, NOMBRE = empaquetar.ROOT, empaquetar.NOMBRE
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")


def es_enlace(ruta):
    return ruta.is_symlink() or getattr(os.path, "isjunction", lambda _: False)(ruta)


def carpeta_addons(indicada):
    if indicada or os.environ.get("WOW_ADDONS"):
        ruta = Path(indicada or os.environ["WOW_ADDONS"])
        if not ruta.is_dir():
            raise SystemExit(f"No existe la carpeta AddOns: {ruta}")
        return ruta
    candidatas = [Path(p) for p in glob.glob("C:/Wow/*/_forever_/Interface/AddOns") if Path(p).is_dir()]
    if len(candidatas) != 1:
        raise SystemExit("No encuentro una única carpeta AddOns de WoW Forever: indícala con --addons o WOW_ADDONS.")
    return candidatas[0]


def crear_enlace(enlace, destino):
    if os.name == "nt":
        resultado = subprocess.run(["cmd", "/c", "mklink", "/J", str(enlace), str(destino)], capture_output=True, text=True)
        if resultado.returncode != 0:
            raise SystemExit(resultado.stdout + resultado.stderr)
    else:
        os.symlink(destino, enlace, target_is_directory=True)


def quitar_enlace(enlace):
    # rmdir/unlink solo quitan el enlace; nunca rmtree, que borraría el repositorio.
    if os.name == "nt":
        os.rmdir(enlace)
    else:
        os.unlink(enlace)


def describir(ruta):
    if not ruta.exists() and not es_enlace(ruta):
        return "no existe"
    if es_enlace(ruta):
        return f"enlace a {os.path.realpath(ruta)}"
    return "carpeta con copia real"


def dev(addons):
    enlace = addons / f"{NOMBRE}Dev"
    if es_enlace(enlace):
        if Path(os.path.realpath(enlace)) == ROOT:
            print(f"Ya enlazado: {enlace}")
            return
        raise SystemExit(f"{enlace} apunta a otro sitio ({os.path.realpath(enlace)}); quítalo antes con: quitar dev")
    if enlace.exists():
        raise SystemExit(f"{enlace} existe y no es un enlace; no lo toco.")
    crear_enlace(enlace, ROOT)
    print(f"Enlace creado: {enlace} -> {ROOT}")
    print(f"En el juego se carga como «{NOMBRE} (dev)» con {NOMBRE}Dev.toc; /reload tras cada cambio.")


def publico(addons):
    carpeta = addons / NOMBRE
    if es_enlace(carpeta):
        raise SystemExit(f"{carpeta} es un enlace (copiar ahí tocaría el destino); quítalo antes con: quitar publico")
    if carpeta.exists():
        shutil.rmtree(carpeta)
    total = 0
    for origen, relativa in empaquetar.archivos():
        destino = carpeta / relativa
        destino.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(origen, destino)
        total += 1
    print(f"Copia pública instalada: {carpeta} ({total} archivos). Repite el comando tras cada cambio.")
    if es_enlace(addons / f"{NOMBRE}Dev"):
        print(f"Aviso: {NOMBRE}Dev también está enlazado; desactiva una de las dos en el juego.")


def estado(addons):
    print(f"AddOns: {addons}")
    for nombre in (f"{NOMBRE}Dev", NOMBRE):
        print(f"  {nombre}: {describir(addons / nombre)}")


def quitar(addons, cual):
    nombres = {"dev": [f"{NOMBRE}Dev"], "publico": [NOMBRE]}[cual] if cual else [f"{NOMBRE}Dev", NOMBRE]
    for nombre in nombres:
        ruta = addons / nombre
        if es_enlace(ruta):
            quitar_enlace(ruta)
            print(f"Enlace quitado: {ruta}")
        elif ruta.exists():
            if nombre == NOMBRE and cual == "publico":
                shutil.rmtree(ruta)
                print(f"Copia pública quitada: {ruta}")
            else:
                print(f"{ruta} no es un enlace: no lo toco.")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("accion", choices=["dev", "publico", "estado", "quitar"])
    parser.add_argument("cual", nargs="?", choices=["dev", "publico"])
    parser.add_argument("--addons", help="carpeta Interface/AddOns del juego")
    args = parser.parse_args()
    addons = carpeta_addons(args.addons)
    if args.accion == "dev":
        dev(addons)
    elif args.accion == "publico":
        publico(addons)
    elif args.accion == "quitar":
        quitar(addons, args.cual)
    if args.accion != "estado":
        estado(addons)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
