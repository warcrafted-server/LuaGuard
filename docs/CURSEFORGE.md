# Publicación en CurseForge

Pasos de la primera subida (solo una vez):

1. Crear el proyecto en CurseForge con el nombre `LuaGuard`, juego World of Warcraft, categoría de addons, licencia «Other» (WNCL-1.0 si aplica) y el logo `docs/img/logo.png`.
2. Copiar el Project ID a `## X-Curse-Project-ID` del `.toc` (y en el commit de esa versión).
3. Crear el token de la API en CurseForge y guardarlo como secreto `CF_API_KEY` en GitHub (Settings → Secrets and variables → Actions). Nunca en el repositorio.
4. Cuando se pida, crear el tag `vX.Y.Z`: el workflow `release.yml` empaqueta y sube a CurseForge y a GitHub.
5. Comprobar en CurseForge que el archivo aparece con el registro de cambios en los dos idiomas.

## Descripción del proyecto (inglés)

Captures Lua errors and keeps them in saved variables. Browse, search and copy them in-game, filter by addon, and clean up old ones manually or automatically by age or size. Rich settings panel.

## Descripción del proyecto (español)

Captura errores de Lua y los guarda en variables guardadas. Examínalos, búscalos y cópialos en el juego, filtra por addon y borra los antiguos a mano o automáticamente por antigüedad o tamaño. Panel de ajustes completo.

## Cada publicación

- Registro de cambios: sale de `docs/RELEASE_NOTES.md` (generado desde `docs/notas/`).
- Si cambia la descripción, actualizarla a mano en CurseForge con los textos de arriba.
