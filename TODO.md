# TODO

## Cuando le toque el turno (el usuario, 27-12-2026: recordárselo, traerá más arreglos)
- [ ] «Mostrar botón del minimapa» no hace nada en las opciones de LuaGuard si está Uniframe, porque Uniframe guarda el botón. Ligar las dos opciones con `Uniframe.MinimapButton(LuaGuardMinimapButton[, mostrar])` si existe y no devuelve `nil`; si no, la de siempre.
- [ ] Pasar sus ajustes a los del juego (Esc → Opciones → AddOns).

## Antes de publicar
- [ ] Probar en el juego todo lo de `docs/COMPROBACIONES.md` (0.1.0) y anotarlo en `docs/PUBLICACIONES.md`.
- [ ] Primera subida a GitHub y CurseForge (`docs/CURSEFORGE.md`): secreto `CF_API_KEY` y push (el Project ID ya está en el `.toc`).
- [ ] Capturas con errores reales, cuadro de copia y minimapa (`docs/CURSEFORGE.md` §4), mejor desde la copia pública.
- [ ] Ejecutar `luacheck .` (no hay `luacheck` en el PC de desarrollo; lo ejecuta el CI).

## Ideas
- [ ] Ignorar un error o un addon concreto (lista de ignorados) sin tener que borrarlo cada vez.
- [ ] Marcar errores como leídos y distinguir los nuevos en la lista.
- [ ] Exportar a un archivo legible fuera del juego (hoy se copia desde el cuadro de copia).
