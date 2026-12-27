# TODO

## Antes de publicar la 0.4.0
- [ ] Verla en el juego (`docs/COMPROBACIONES.md`, apartado 0.4.0) y preguntar al usuario por los arreglos que tenía pensados para LuaGuard.
- [ ] Capturas (`docs/CURSEFORGE.md`), láminas y guía de la web.

## Próximas entregas, una novedad cada una
- [ ] 0.5.0 Ignorar un error o un addon entero, con la lista de ignorados a mano para deshacerlo.
- [ ] 0.6.0 Errores nuevos marcados hasta que se leen; el número del minimapa cuenta solo los que faltan por leer.
- [ ] 0.7.0 Informe más completo: la versión del addon que falla, la zona y los demás addons cargados. Quitar de la pila las líneas del propio LuaGuard (`pcall`, `Core/Errors.lua`), que no dicen nada del fallo.
- [ ] 0.8.0 Resumen por addon: cuáles fallan más y desde cuándo.
- [ ] Sin anunciar: decir tras qué actualización de un addon empezó a salir cada error.

## Descartado
- Exportar a un archivo fuera del juego: un addon no puede escribir archivos propios, y copiar el informe ya lo resuelve.
