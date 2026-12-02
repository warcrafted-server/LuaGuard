# Desarrollo y pruebas en el juego

El juego carga el addon desde la carpeta del repositorio mediante un enlace. `tools/enlazar.py` lo gestiona (carpeta `AddOns` de WoW Forever: se detecta sola o se indica con `--addons RUTA` o la variable `WOW_ADDONS`).

```
python tools/enlazar.py dev        # AddOns/LuaGuardDev -> este repo (unión de directorios en Windows, sin administrador)
python tools/enlazar.py publico    # AddOns/LuaGuard = copia real de lo que se publica
python tools/enlazar.py estado
python tools/enlazar.py quitar dev|publico
```

- **Desarrollo** (`LuaGuardDev`, «LuaGuard (dev)», usa `LuaGuardDev.toc`): los cambios se ven con `/reload`. Es lo que se usa mientras se programa.
- **Público** (`LuaGuard`, usa `LuaGuard.toc`): la copia exacta del paquete, para comprobar que lo que se subirá funciona antes de publicar. Se vuelve a ejecutar el comando tras cada cambio.
- Comparten globales y datos guardados (`LuaGuardDB`): en la pantalla de addons del juego, activa solo uno.
- `LuaGuardDev.toc` se genera con `python tools/toc_dev.py`.
