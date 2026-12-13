# GODOT-067C · Comercio y alijo en Expediciones

Tercera entrega de C sobre #396. Para jugar, usar la distribución raíz [preview/edran-expediciones](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/preview/edran-expediciones) con Balance y Loot incluidos. No usar Actualizar-Edran.cmd, que apunta a otra rama.

## Qué cambia

- El mercader y el alijo se activan sólo al iniciar o restaurar un personaje de Expediciones. Se abre un único panel desde Esc en el refugio o mediante E en el círculo del puesto. El permiso de servicio abarca el refugio activo, igual que para los otros oficios. El alcance de 2,6 m corresponde a E.
- Los cinco actos comparten los mismos servicios en esta prueba. La lista de referencias ambientales de cada acto sigue siendo una propuesta. No se activan encargos, personajes ni cambios del perfil de campaña.
- El taller existente sigue resolviendo compras, ventas, recompra de sesión, cotizaciones, protección de piezas y movimientos de alijo. La comparación usa el mismo equipo y Paragon que la mochila y muestra la pieza a reemplazar. No hay un segundo inventario ni cambios de precios.
- Se exige el panel activo, el personaje en el refugio y la identidad del taller actual. Al cerrar se revoca el acceso al alijo. Una apertura rechazada libera el control y avisa al jugador. El HUD distingue un traslado de una ganancia y muestra el saldo tras gastar.
- El guardado sigue siendo manual. Restaurar reconstruye el personaje y genera un identificador de sesión nuevo. El stock y la recompra no forman parte del guardado. Antes de salir, recomprá lo que quieras conservar.

## Evidencia estática

Desde el proyecto, estos comandos funcionaron sin ejecutar Godot.

```sh
python3 tests/integration_qa_v2/hub_paths.py
python3 tests/integration_qa_v2/hub_art.py
python3 tests/integration_qa_v2/hub_links.py
```

El modelo geométrico comprobó 540 casos y 4590 destinos. Arte verificó cinco actos, 30 señales y 42 retratos. El recorrido desde la escena y los dos scripts de prueba leyó 206 archivos, resolvió 205 referencias estáticas únicas y comprobó la presencia de 23 métodos. No evalúa cargas dinámicas, tipos en ejecución ni escenas. No se modificaron las autoridades del taller, Balance, Loot ni el formato de los perfiles.

## Revisión pendiente con A y Dexo

Ejecutar desde la distribución con recursos importados. No ejecutado en esta entrega por pedido de Dexo.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/hub_directory.gd
godot --headless --path . --script res://tests/integration_qa_v2/hub_trade.gd -- --no-save
```

El segundo caso exige guardado deshabilitado. Abre la escena real, acerca el actor por posición de prueba y verifica el rechazo fuera de alcance, la comparación, compra, doble confirmación, bloqueo de otro panel, traslado, cotización obsoleta y restauración en memoria. El surtido del mercader lo genera el taller normal.

En un perfil descartable, probar aparte el recorrido natural con H y E, salir con Esc, comprar, vender y recomprar, intentar vender un favorito, llenar la mochila y guardar una pieza mejorada en el alijo. Guardar desde Esc y volver a abrir tras cerrar el proceso. Comprobar oro, identidad de la pieza, engarces, historial y equipamiento. Revisar los cinco refugios, transiciones, latencia al abrir el mercader, mando y resoluciones pequeñas. No aprobar la integración antes de la revisión en motor.
