# LuaGuard

Captura errores de Lua y los guarda en variables guardadas. Examínalos, búscalos y cópialos en el juego, filtra por addon y borra los antiguos a mano o automáticamente por antigüedad o tamaño. Panel de ajustes completo.

Addon exclusivo para **WoW Forever**. Autor: WarCrafted. [English version](README.en.md)

## Instalación

Descárgalo desde CurseForge, o copia la carpeta `LuaGuard` de la última versión de [Releases](https://github.com/warcrafted-server/luaguard/releases) en `World of Warcraft/_classic_/Interface/AddOns/`.

## Uso

- Un clic en el icono de LuaGuard del minimapa abre y cierra la ventana. El icono muestra cuántos errores lleva la sesión.
- **Enviar un error de prueba**, abajo a la izquierda mientras no hay errores, comprueba que todo funciona.
- La pestaña **Errores** lista lo capturado, lo más reciente primero, separado en «Esta sesión» y «Sesiones anteriores». Se puede buscar por texto y filtrar por addon, tipo (error, acción bloqueada, aviso) y sesión.
- Cada error muestra su mensaje, la pila de llamadas, las variables locales (si están activadas), cuántas veces se repitió, cuándo salió por primera y última vez y si fue en combate.
- **Copiar** abre un cuadro con el informe completo ya seleccionado: pulsa `Ctrl+C` y cierra con `Esc`. **Copiar todo** copia los 50 más recientes del filtro actual. El informe va en inglés para poder pegarlo en el rastreador de otro addon.
- **Proteger** marca un error para que nunca se borre solo; **Borrar** lo quita; **Borrar todo** (pide confirmar) deja solo los protegidos; **Limpiar ahora** aplica las reglas de limpieza.
- El engranaje abre los ajustes.

### Comandos (opcionales)

`/lg` (abre y cierra la ventana), `/lg list [n]` (últimos errores en el chat), `/lg clean`, `/lg clear`, `/lg test` (lanza un error de prueba), `/lg settings`, `/lg version`, `/lg diag`, `/lg minimap`, `/lg reset`, `/lg help`.

## Ajustes

- **Captura**: activar la captura, acciones bloqueadas (taint), avisos de Lua, guardar variables locales y conservar o no el aviso de error del juego.
- **Avisos**: línea en el chat por cada error nuevo (máximo 3 cada 10 segundos) y contador en el botón del minimapa.
- **Almacenamiento**: máximo de errores guardados (tope fijo que siempre se aplica).
- **Limpieza**: automática al entrar al juego y al guardar cada error, por antigüedad (días) y por tamaño (KB). Con Mayús el paso de los botones `-`/`+` es ×10. Las entradas protegidas nunca se borran. Muestra cuánto hay guardado y la última limpieza.
- **General**: escala de la ventana, botón del minimapa, idioma y recolocar posiciones.

## Dónde se guardan

En `WTF/Account/<CUENTA>/SavedVariables/LuaGuard.lua` (tabla `LuaGuardDB.errors`). El juego solo escribe ese archivo al hacer `/reload` o al salir. El tamaño que muestra LuaGuard es una estimación.

## Limitaciones

- Solo se capturan los errores que ocurren desde que LuaGuard se carga: los de addons que se cargan antes en esa misma entrada al juego se los lleva el gestor por defecto.
- Si otro addon cambia después el gestor de errores sin encadenar el anterior, LuaGuard vuelve a colocarse al entrar al juego y 10 y 60 segundos después.
- Un error repetido no crea otra entrada: sube su contador. Si salen más de 20 distintos por segundo, el resto se descarta.

## Idiomas

enUS, enGB, esES, esMX, deDE, frFR, itIT, ptBR, ruRU, koKR, zhCN y zhTW. Las traducciones, salvo inglés y español, están hechas por IA y sin revisar por hablantes nativos; si ves un fallo, abre una incidencia.

## Capturas

<!-- Añade aquí las capturas de docs/img con el número de versión en el nombre. -->

## Cambios

Consulta el [CHANGELOG](CHANGELOG.md).

## Licencia

WNCL-1.0 (WarCrafted Non-Commercial License). Consulta [LICENSE](LICENSE).
