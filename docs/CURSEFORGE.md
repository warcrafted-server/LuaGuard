# Ficha de CurseForge: LuaGuard

Todo lo que hay que rellenar en CurseForge, listo para copiar. Se actualiza en cada versión que cambie algo visible (ver «Cada publicación»). Estado de cada dato al final.

## 1. Datos del proyecto

| Campo | Valor |
|---|---|
| Nombre | `LuaGuard` |
| Juego / tipo | World of Warcraft → Addons |
| Categorías | Las más cercanas que ofrezca el formulario: Miscellaneous y la de herramientas para desarrolladores/addons (los nombres exactos pueden variar) |
| Versión de juego | WoW Forever (Interface 16001); en CurseForge, la versión de Classic que ofrezca |
| Logo | `docs/img/logo.png` (400×400) |
| Licencia | «Other» → WNCL-1.0 (texto en `LICENSE`; si el formulario pide enlace: `https://github.com/warcrafted-server/luaguard/blob/master/LICENSE`) |
| Enlace al código | `https://github.com/warcrafted-server/luaguard` |
| Enlace de incidencias | `https://github.com/warcrafted-server/luaguard/issues` |
| Project ID | pendiente: se ve en la ficha tras crear el proyecto; va en `## X-Curse-Project-ID` del `.toc` |

## 2. Resumen (Summary, máx. 250 caracteres)

Inglés (la ficha de CurseForge es en inglés; no tiene campo por idioma):

```
Catches Lua errors and keeps them for you. Browse, search and copy them in-game, filter by addon and clean old ones automatically. For WoW Forever.
```

Español (para el README y la web de GitHub):

```
Captura errores de Lua y los guarda por ti. Examínalos, búscalos y cópialos en el juego, filtra por addon y límpialos solos. Para WoW Forever.
```

## 3. Descripción general (pegar en CurseForge, formato Markdown/HTML)

Se escribe en inglés primero y el español debajo, separados por una línea. Actualízala cada vez que cambie la funcionalidad.

```markdown
# LuaGuard

**Never lose a Lua error again.** LuaGuard catches every Lua error, blocked action (taint) and warning, keeps them in your saved variables and lets you read, search and copy them in-game, with no need to hunt through chat or `/console scriptErrors`.

Exclusive to **WoW Forever**. Type `/lg` to open it.

## Features

- **Captures everything**: errors, blocked actions (taint) and warnings, with the full stack, local variables (optional), how many times it repeated, first/last time and whether it happened in combat.
- **Errors tab**: most recent first, split into "This session" and "Previous sessions". Search by text and filter by addon, type and session.
- **Copy in one step**: a box opens with the full report already selected, just press Ctrl+C. "Copy all" takes the 50 most recent of the current filter. Reports are in English so you can paste them straight into another addon's tracker.
- **Protect** an error so it is never deleted automatically; delete one, or clear everything but the protected ones.
- **Automatic cleanup** by age (days) and size (KB), plus a fixed cap that always applies. Protected errors are never removed.
- **Notices**: optional chat line per new error (rate-limited) and a counter on the minimap button.
- **Full settings panel** with sections, help texts and dependencies; window scale, language and positions.
- **12 languages**: enUS, enGB, esES, esMX, deDE, frFR, itIT, ptBR, ruRU, koKR, zhCN, zhTW (translations by Claude, not yet reviewed by native speakers).

## Commands

`/lg` open/close · `/lg list [n]` · `/lg clean` · `/lg clear` · `/lg test` (throws a test error) · `/lg settings` · `/lg minimap` · `/lg diag` · `/lg reset` · `/lg help`

## Notes

- It only captures errors that happen after LuaGuard has loaded. If another addon replaces the error handler later without chaining the previous one, LuaGuard puts itself back on login and 10 and 60 seconds later.
- A repeated error does not create a new entry: its counter goes up.
- Data is saved in `WTF/Account/<ACCOUNT>/SavedVariables/LuaGuard.lua` (written by the game on `/reload` or logout).

## Links

- Source code and issues: https://github.com/warcrafted-server/luaguard
- License: WNCL-1.0 (WarCrafted Non-Commercial License)

---

# LuaGuard (español)

**No pierdas nunca un error de Lua.** LuaGuard captura cada error de Lua, acción bloqueada (taint) y aviso, los guarda en tus variables guardadas y te deja leerlos, buscarlos y copiarlos en el juego, sin rebuscar en el chat ni usar `/console scriptErrors`.

Exclusivo para **WoW Forever**. Escribe `/lg` para abrirlo.

## Características

- **Captura todo**: errores, acciones bloqueadas (taint) y avisos, con la pila completa, variables locales (opcional), cuántas veces se repitió, primera y última vez y si fue en combate.
- **Pestaña Errores**: lo más reciente primero, separado en «Esta sesión» y «Sesiones anteriores». Búsqueda por texto y filtros por addon, tipo y sesión.
- **Copiar en un paso**: se abre un cuadro con el informe ya seleccionado, solo pulsa Ctrl+C. «Copiar todo» toma los 50 más recientes del filtro. Los informes van en inglés para pegarlos en el rastreador de otro addon.
- **Proteger** un error para que nunca se borre solo; borrar uno, o borrar todo salvo los protegidos.
- **Limpieza automática** por antigüedad (días) y tamaño (KB), más un tope fijo que siempre se aplica. Los protegidos nunca se borran.
- **Avisos**: línea opcional en el chat por cada error nuevo (con límite) y contador en el botón del minimapa.
- **Panel de ajustes completo** con secciones, ayudas y dependencias; escala de la ventana, idioma y posiciones.
- **12 idiomas** (traducciones de Claude, aún sin revisar por hablantes nativos).

## Comandos

`/lg` abrir/cerrar · `/lg list [n]` · `/lg clean` · `/lg clear` · `/lg test` (lanza un error de prueba) · `/lg settings` · `/lg minimap` · `/lg diag` · `/lg reset` · `/lg help`

## Notas

- Solo captura los errores que ocurren desde que LuaGuard se carga. Si otro addon cambia después el gestor de errores sin encadenar el anterior, LuaGuard se vuelve a colocar al entrar y 10 y 60 segundos después.
- Un error repetido no crea otra entrada: sube su contador.
- Los datos están en `WTF/Account/<CUENTA>/SavedVariables/LuaGuard.lua` (el juego los escribe al hacer `/reload` o al salir).

## Enlaces

- Código e incidencias: https://github.com/warcrafted-server/luaguard
- Licencia: WNCL-1.0 (WarCrafted Non-Commercial License)
```

## 4. Imágenes (galería del proyecto)

CurseForge acepta capturas en la pestaña **Images**. Las hace el usuario en el juego y se nombran `docs/img/luaguard-X.Y.Z-<tema>.png` (no se inventan). Recomendadas, en este orden:

Hechas (versión 0.1.2, desde la copia de desarrollo, por eso el título dice «LuaGuardDev»):

| Archivo | Muestra | Pie (inglés) |
|---|---|---|
| `luaguard-0.1.2-errores-vacio.png` | Pestaña Errores sin errores, con búsqueda y filtros | Errors tab: search and filter by addon, type and session |
| `luaguard-0.1.2-ajustes.png` | Panel de ajustes (captura, avisos, limpieza) | Settings: capture, notices and automatic cleanup |
| `luaguard-0.1.2-acerca-de.png` | Pestaña «Acerca de» con comandos | About tab with the command list |

Pendientes (cuando haya errores reales), y mejor desde la copia pública para que no salga «Dev»:

1. `luaguard-X.Y.Z-errores.png`: lista con varios errores y un detalle abierto. Pasaría a ser la imagen principal.
2. `luaguard-X.Y.Z-copiar.png`: cuadro de copia con el informe seleccionado.
3. `luaguard-X.Y.Z-minimapa.png`: botón del minimapa con el contador.

La primera sube como imagen principal. Al cambiar de versión, sustituye solo las que ya no se parezcan a la interfaz. Pie de cada imagen en inglés.

## 5. Primera subida paso a paso (solo una vez)

1. **Crear el proyecto**: en <https://www.curseforge.com/project/create> (Author Portal → *Create a project*), juego **World of Warcraft**, tipo **Addons**. Rellena nombre, resumen (§2), descripción (§3), categorías, licencia y logo (§1). Deja el proyecto sin publicar hasta subir el primer archivo.
2. **Project ID**: aparece en la ficha del proyecto (barra lateral, «Project ID»). Comunícaselo a Claude: lo pone en `## X-Curse-Project-ID` del `.toc` en el commit de esa versión.
3. **Clave de la API (`CF_API_KEY`)**:
   1. Entra en <https://www.curseforge.com/account/api-tokens> con la cuenta dueña del proyecto.
   2. Crea un token con un nombre reconocible (p. ej. `luaguard-github`) y cópialo: solo se muestra una vez.
   3. En GitHub: repositorio → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**. Nombre exacto `CF_API_KEY`, pega el valor y guarda.
   4. Nunca va en el repositorio, en un archivo ni en el chat. Si se filtra, revócalo en la misma página y crea otro.
4. **Subir a GitHub** (con la aprobación del usuario para el push). Comprueba que el CI de `tests.yml` queda en verde.
5. **Primera versión**: cuando se pida, tag `vX.Y.Z` sobre el commit; `release.yml` empaqueta con BigWigs Packager y sube a CurseForge y GitHub (el tag debe coincidir con `VERSION`).
6. **Comprobar** en CurseForge: el archivo aparece, la versión de juego es la correcta, el registro de cambios sale en los dos idiomas y el proyecto pasa la revisión de CurseForge (la primera vez puede tardar).

## 6. Cada publicación

- Registro de cambios: sale de `docs/RELEASE_NOTES.md` (generado desde `docs/notas/`).
- Revisa si la versión cambia algo de lo que cuenta la descripción (§3), el resumen (§2) o las capturas (§4). Si es así, actualiza este documento **en el mismo commit** y después pega el texto nuevo en CurseForge (la descripción no se sincroniza sola).
- Tras publicar, anota la fecha en `docs/PUBLICACIONES.md`.

## 7. Estado de la ficha

| Elemento | Estado |
|---|---|
| Nombre, resumen, descripción, categorías, licencia | redactados aquí |
| Logo | `docs/img/logo.png` (escudo con luna) |
| Capturas | 3 hechas (0.1.2, vacías y de desarrollo); faltan las de errores reales, copia y minimapa |
| Project ID | pendiente (hay que crear el proyecto) |
| `CF_API_KEY` | pendiente (secreto de GitHub, lo crea el usuario) |
| Remoto de GitHub y primer push | pendiente (necesita aprobación) |
