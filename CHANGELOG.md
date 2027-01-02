# Changelog

Notas de cada versión en español e inglés. Formato [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y versionado [SemVer](https://semver.org/lang/es/). Se genera con `python tools/notas_release.py --changelog` a partir de `docs/notas/`; no se edita a mano.

## [Sin publicar]

## [0.5.0] - 2027-01-02

### English

#### Added
- LuaGuard tells you when there is a newer version: if somebody in your guild or group has one, a dot shows on the minimap button and the tooltip says which. Only the version number travels, between players, and you can turn it off in the options.

### Español

#### Añadido
- LuaGuard avisa de que hay una versión nueva: si alguien de tu hermandad o de tu grupo la lleva, sale un punto en el botón del minimapa y se dice cuál al pasar el ratón. Solo viaja el número de versión, entre jugadores, y se apaga en las opciones.

## [0.4.1] - 2026-12-27

### English

#### Fixed
- The game's Lua warnings show their text again instead of "nil".
- Target markers set by macros and other addons (/tm) are no longer blocked because of this one.

### Español

#### Corregido
- Los avisos de Lua del juego vuelven a mostrar su texto en lugar de «nil».
- Las marcas de objetivo de macros y de otros addons (/tm) ya no se bloquean por culpa de este.

## [0.4.0] - 2026-12-27

### English

#### Added
- "About" and "What's coming" in LuaGuard's options: the version you have, the guide with images, where to ask for things and what we are working on.
- Each error shows the icon of the addon that failed, so you spot it at a glance.
- The window also opens in combat, which is when most errors happen.

#### Changed
- The error count on the minimap icon is now a red dot with the number inside, so you notice it.
- New window with the look of the game: real drop-down menus for addon, type and session, a cleaner list and the whole error on the right.
- All the settings are in the game options (Options > AddOns). LuaGuard's own settings panel and the list of commands are gone.

#### Fixed
- Color codes inside an error message are shown as they are instead of painting the text.

### Español

#### Añadido
- «Acerca de» y «Lo que viene» en las opciones de LuaGuard: la versión que tienes, la guía con imágenes, dónde pedir cosas y lo que estamos preparando.
- Cada error lleva el icono del addon que ha fallado, para reconocerlo de un vistazo.
- La ventana se abre también en combate, que es cuando más errores salen.

#### Cambiado
- El aviso del icono del minimapa es ahora un punto rojo con el número dentro, para que se vea.
- Ventana nueva con el aspecto del juego: desplegables de verdad para el addon, el tipo y la sesión, una lista más limpia y el error entero a la derecha.
- Todos los ajustes están en las opciones del juego (Opciones > AddOns). Desaparecen el panel de ajustes propio y la lista de comandos.

#### Corregido
- Los códigos de color dentro de un mensaje de error se enseñan tal cual, en lugar de pintar el texto.

## [0.3.1] - 2026-12-27

### English

#### Changed
- In the game's addon list, all Campfire Addons are grouped together, and pointing at one shows the website address.

### Español

#### Cambiado
- En la lista de addons del juego, todos los de Campfire Addons salen juntos, y al pasar el ratón por encima se ve la dirección de la web.

## [0.3.0] - 2026-12-27

### English

#### Added
- LuaGuard is in the game options (Options > AddOns), with all its settings and a button to open the error window. You can always get there, even with the minimap button hidden.

#### Fixed
- "Show minimap button" works when Uniframe keeps the minimap icons: both options are now the same one.

### Español

#### Añadido
- LuaGuard está en las opciones del juego (Opciones > AddOns), con todos sus ajustes y un botón que abre la ventana de errores. Se llega siempre, aunque el botón del minimapa esté oculto.

#### Corregido
- «Mostrar botón del minimapa» funciona cuando Uniframe guarda los iconos del minimapa: las dos opciones son ahora la misma.

## [0.2.1] - 2026-12-27

### English

#### Fixed
- The minimap button has a name, so addons that gather minimap icons can tell whose it is.

### Español

#### Corregido
- El botón del minimapa tiene nombre, para que los addons que recogen los iconos sepan de quién es.

## [0.2.0] - 2026-12-25

### English

#### Added
- "Send a test error" button in the window while there are no errors.

#### Changed
- New icon: a gold-rimmed shield with a crescent moon, easier to tell apart on the minimap.
- The chat notice and the empty window now say where to click instead of asking for a command.

### Español

#### Añadido
- Botón «Enviar un error de prueba» en la ventana mientras no hay errores.

#### Cambiado
- Icono nuevo: un escudo de borde dorado con una luna, más fácil de distinguir en el minimapa.
- El aviso del chat y la ventana vacía dicen dónde hacer clic en lugar de pedir un comando.

## [0.1.4] - 2026-12-02

### English

#### Changed
- Added the CurseForge project ID to the `.toc` so releases can be uploaded.

### Español

#### Cambiado
- Añadido el ID del proyecto de CurseForge al `.toc` para poder subir las versiones.

## [0.1.3] - 2026-12-02

### English

#### Added
- First screenshots for the project page: Errors tab, settings and About tab.

### Español

#### Añadido
- Primeras capturas para la ficha del proyecto: pestaña Errores, ajustes y «Acerca de».

## [0.1.2] - 2026-12-02

### English

#### Changed
- New icon: a shield with a crescent moon, in the style of the interface (replaces a placeholder with wrong initials).
- `docs/CURSEFORGE.md` is now the complete project page: name, summary, full description (English and Spanish), categories, license, images, first-upload steps and how to create the `CF_API_KEY` secret.

### Español

#### Cambiado
- Icono nuevo: un escudo con una luna creciente, en el estilo de la interfaz (sustituye a uno provisional con iniciales equivocadas).
- `docs/CURSEFORGE.md` es ahora la ficha completa del proyecto: nombre, resumen, descripción general (inglés y español), categorías, licencia, imágenes, pasos de la primera subida y cómo crear el secreto `CF_API_KEY`.

## [0.1.1] - 2026-12-02

### English

#### Added
- `tools/enlazar.py` to try the addon in the game before publishing: a development link (`LuaGuardDev`) and an installable copy of the public version (`LuaGuard`).

### Español

#### Añadido
- `tools/enlazar.py` para probar el addon en el juego antes de publicar: un enlace de desarrollo (`LuaGuardDev`) y una copia instalable de la versión pública (`LuaGuard`).

## [0.1.0] - 2026-12-02

### English

#### Added
- Captures Lua errors, blocked/forbidden actions and (optionally) Lua warnings, with call stack and optional local variables. Repeated errors only raise a counter.
- Errors tab with search and filters by addon, type and session, and a detail view for each error.
- Copy box with the full report selected for Ctrl+C, for one error or the 50 most recent of the current filter.
- Protect, delete one, delete all (with confirmation) and clean now, from the window.
- Automatic cleanup by age and by size, plus a hard limit of stored errors; protected errors are never deleted.
- Settings panel with sections (capture, notifications, storage, cleanup, general), tooltips, dependent options greyed out and live storage info.
- Minimap button with the session error count, chat notices for new errors, and the `/lg list`, `clean`, `clear`, `test` and `settings` commands.
- 12 languages.

### Español

#### Añadido
- Captura errores de Lua, acciones bloqueadas o prohibidas y, si se quiere, avisos de Lua, con pila de llamadas y variables locales opcionales. Un error repetido solo sube un contador.
- Pestaña Errores con búsqueda y filtros por addon, tipo y sesión, y el detalle de cada error.
- Cuadro de copia con el informe completo seleccionado para Ctrl+C, de un error o de los 50 más recientes del filtro actual.
- Proteger, borrar uno, borrar todo (con confirmación) y limpiar ahora, desde la ventana.
- Limpieza automática por antigüedad y por tamaño, más un tope fijo de errores guardados; los protegidos nunca se borran.
- Panel de ajustes con secciones (captura, avisos, almacenamiento, limpieza, general), ayudas, opciones dependientes atenuadas e información en vivo de lo guardado.
- Botón del minimapa con el contador de errores de la sesión, avisos en el chat de errores nuevos y los comandos `/lg list`, `clean`, `clear`, `test` y `settings`.
- 12 idiomas.
