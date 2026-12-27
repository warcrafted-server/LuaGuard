# LuaGuard

Captura los errores de Lua de tus addons en **WoW Forever** y los guarda, para que los leas, los busques y los copies cuando quieras. [English version](README.en.md)

[Guía con imágenes](https://campfire.techmarc.es/luaguard) · [CurseForge](https://www.curseforge.com/wow/addons/luaguard)

## Requisitos

World of Warcraft: Forever (Interface 16001). No necesita ningún otro addon.

## Instalación

Desde la app de CurseForge, buscando «LuaGuard». A mano: copia la carpeta `LuaGuard` de la última [versión](https://github.com/warcrafted-server/luaguard/releases) en `World of Warcraft\_forever_\Interface\AddOns\` y reinicia el juego.

## Uso

- **Clic en su icono del minimapa**: abre y cierra la ventana. El número rojo del icono son los errores de esta sesión.
- **A la izquierda**, los errores, lo más reciente primero: qué addon ha fallado, hace cuánto y cuántas veces. Arriba se buscan por texto y se filtran por addon, tipo (error, acción bloqueada o aviso) y sesión.
- **A la derecha**, el error elegido entero: el mensaje, cuándo salió, si fue en combate y la pila de llamadas.
- **Copiar** abre el informe ya seleccionado: Ctrl+C para copiarlo y Esc para cerrar. Va en inglés, para pegarlo tal cual donde el autor del addon reciba los fallos. **Copiar todo** coge los 50 más recientes de los que estás viendo.
- **Proteger** evita que un error se borre solo. **Borrar todo** pide confirmarlo y deja los protegidos.
- **Enviar un error de prueba**, cuando no hay ninguno, comprueba que todo funciona.

La ventana se abre también en combate.

## Configuración

En **Esc > Opciones > AddOns > LuaGuard**, o con el botón «Ajustes» de la ventana: qué se captura, los avisos en el chat y en el minimapa, cuántos errores se guardan, la limpieza automática por antigüedad y tamaño, la escala y el idioma. Los avisos de Lua y las variables locales vienen apagados.

Los errores se guardan en `WTF/Account/<CUENTA>/SavedVariables/LuaGuard.lua`; el juego lo escribe al recargar o al salir.

Como atajo, `/lg` abre la ventana y `/lg help` enseña los demás comandos.

## Conviene saber

- Solo ve los errores que ocurren desde que se carga.
- Un error repetido no se apunta otra vez: sube su contador. Si salen más de 20 distintos en un segundo, los demás se descartan.
- Si otro addon ocupa el sitio del gestor de errores, LuaGuard se vuelve a poner al entrar, a los 10 segundos y al minuto.

## Idiomas

Inglés, español, alemán, francés, italiano, portugués, ruso, coreano y chino (simplificado y tradicional). Salvo inglés y español, son traducciones automáticas sin revisar por hablantes nativos.

## Más

[Cambios](CHANGELOG.md) · [Pendiente](TODO.md) · [Sugerencias](https://campfire.techmarc.es/ideas/luaguard)

## Licencia

WNCL-1.0 (WarCrafted Non-Commercial License). Consulta [LICENSE](LICENSE).
