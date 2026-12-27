# TODO

## Cuando le toque el turno (el usuario, 27-12-2026: recordárselo, traerá más arreglos)
- [ ] «Acerca de» y «Lo que viene» (`Web.lua` común), como en los demás addons.
- [ ] Quitar el panel de ajustes propio cuando la página del juego esté vista: hoy solo sale si el juego no deja crear la página.

## Antes de publicar
- [ ] Probar en el juego todo lo de `docs/COMPROBACIONES.md` (0.1.0) y anotarlo en `docs/PUBLICACIONES.md`.
- [ ] Primera subida a GitHub y CurseForge (`docs/CURSEFORGE.md`): secreto `CF_API_KEY` y push (el Project ID ya está en el `.toc`).
- [ ] Capturas con errores reales, cuadro de copia y minimapa (`docs/CURSEFORGE.md` §4), mejor desde la copia pública.
- [ ] Ejecutar `luacheck .` (no hay `luacheck` en el PC de desarrollo; lo ejecuta el CI).

## Ideas
- [ ] Ignorar un error o un addon concreto (lista de ignorados) sin tener que borrarlo cada vez.
- [ ] Marcar errores como leídos y distinguir los nuevos en la lista.
- [ ] Exportar a un archivo legible fuera del juego (hoy se copia desde el cuadro de copia).
