# Comprobaciones manuales en juego

Una sección por versión. Márcala cuando se haya probado en el juego y anota el resultado en la columna «Probada» de `docs/PUBLICACIONES.md`.

## 0.4.0

Probada con la copia pública y el resto de addons publicados, el 2026-12-27: sin errores de Lua.

- [x] Clic en el icono del minimapa: ventana vacía con el escudo y «Enviar un error de prueba»; al pulsarlo, sale en la lista.
- [x] Icono del addon, hora y contador en cada fila; al elegir una, el error entero a la derecha.
- [x] Los tres desplegables y el buscador filtran la lista.
- [x] «Copiar» deja el informe seleccionado y Ctrl+C lo copia; «Copiar todo» también.
- [x] «Proteger» pone la estrella; «Borrar» quita uno; «Borrar todo» pide confirmarlo.
- [x] «Ajustes» abre las opciones del juego; ahí, «Lo que viene» enseña la versión y las dos direcciones, y «Abrir» cierra las opciones y enseña la ventana.
- [x] Al apagar «Limpieza automática», lo que depende de ella se apaga.
- [x] La ventana se abre en combate y «Ajustes» avisa de que no se puede.

## 0.1.0

Pendiente de comprobar.

- [ ] `/lg` abre y cierra la ventana; el botón del minimapa hace lo mismo, se puede arrastrar y muestra el contador de errores de la sesión.
- [ ] `/lg test` produce un error real: aparece en la lista, en el chat y en el contador del minimapa, y el aviso de error del juego sigue saliendo (o no, según el ajuste).
- [ ] Un addon que falle de verdad (o `/run error("prueba")`) se captura con su addon, mensaje y pila; repetirlo solo sube el contador.
- [ ] Tras `/reload`, los errores siguen ahí y aparecen en «Sesiones anteriores»; `WTF/Account/<CUENTA>/SavedVariables/LuaGuard.lua` los contiene.
- [ ] «Copiar» abre el cuadro con todo seleccionado; `Ctrl+C` y pegar fuera del juego funciona; el texto no se puede editar y `Esc` lo cierra. «Copiar todo» con varios errores también.
- [ ] Búsqueda y filtros por addon, tipo y sesión; los botones de ciclo cambian de valor y la lista se actualiza.
- [ ] Proteger, Borrar, Borrar todo (pide confirmar y deja los protegidos) y Limpiar ahora.
- [ ] Ajustes: secciones, ayudas al pasar el ratón, opciones dependientes atenuadas, Mayús cambia el paso ×10, desplazamiento con la rueda y el botón «Recolocar».
- [ ] Limpieza automática: bajar «Antigüedad máxima» y «Tamaño máximo» al mínimo elimina lo antiguo o lo que sobra, pero no lo protegido.
- [ ] Capturar acciones bloqueadas y avisos de Lua con una provocación real; «Guardar variables locales» añade las locales.
- [ ] Al cambiar de idioma se traducen la ventana y los ajustes sin recargar.
- [ ] En combate no se abre nada nuevo; al salir de combate sí. Los errores en combate se capturan.
- [ ] Convive con otro gestor de errores (BugSack/BugGrabber) si está instalado.
- [ ] `/lg diag` y `/reload` guardan el diagnóstico sin errores.
