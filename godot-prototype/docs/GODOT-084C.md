# GODOT-084C · Obsidiana, opciones de aventura y paisajes

Entrega de C para integración por A. El trabajo comenzó sobre 131A (`716de1c2`). La base de entrega es la fuente publicada de 132A.1, PR #438, `0afd0b3ac3f1a2a9fbb5b302dbce39f2ae117315`. Se conservan las entregas anteriores. La distribución a jugadores sigue a cargo de A.

[Referencia de menús](landscapes_c/menus.jpg) · [Acto I](landscapes_c/pisos.jpg) · [Climas](landscapes_c/climas.jpg) · [Muros](landscapes_c/muros.jpg) · [Plazas](landscapes_c/plazas.jpg)

La lámina de interfaz es una composición de Chromium con las fuentes, fondos, iconos y retrato del proyecto. Las muestras de superficies usan WebGL 2 con geometría sintética. Queda pendiente capturar el resultado en Godot.

## Recorrido

- **Esc en campaña.** Continuar, guardar, opciones, controles y regreso con confirmación. Se conservan los 13 destinos del controlador y la elección de combate F3. Al salir de Opciones con Esc se vuelve a la pausa. El segundo Esc la cierra.
- **Esc en expediciones.** La misma página de ajustes se abre junto a Continuar. La escena mantiene el control de la pausa y los servicios. La portada, la selección y la creación mantienen sus recursos anteriores.
- **Puestos.** El diario de campaña da prioridad al retrato y la conversación del contacto, con acceso al diario y vuelta. Las consultas descriptivas conservan sus permisos. En expediciones, «Abrir puesto» comprueba de nuevo que sea el mismo contacto y usa la acción de E. No asigna recompensas ni abre servicios a distancia.
- **Tránsito.** El atlas y el directorio muestran estado, ubicación y filtros de acto y disponibilidad. Cambiar filtro cancela la confirmación. Cambiar de acto retira el destino del acto anterior, salvo el Refugio común. El mapa de rutas es esquemático. Las líneas muestran descubrimiento, la autoridad decide el viaje y la interfaz pide confirmación.
- **Presentación compartida.** 24 emblemas vectoriales, barra de volumen, desplazamiento y cabeceras con la paleta del inventario. Se actualizaron también códice, contratos, mapa local, mapa regional y exploración de expediciones. La visibilidad de sitios sigue dependiendo de las celdas descubiertas.

## Preferencias

`scripts/ui/menu_settings.gd` mantiene `read()` y `write()` para la portada. La página en partida usa `write_adventure()` para validar y guardar en una misma operación el volumen de 0 a 100, la pantalla completa y tres claves de la sección `display` de `user://edran-settings.cfg`.

| Clave | Admite | Inicial |
| --- | --- | --- |
| fps | 0, 30, 60, 90, 120, 144 | 0, sin límite adicional |
| vsync | booleano | activada |
| density | 0, 25, 50, 100 | 100 % |

Restablecer prepara los valores iniciales. Aplicar cambios los guarda y actualiza la sesión. Volver descarta la edición pendiente. Los valores de vídeo efectivos dependen de pantalla, plataforma y controlador. La densidad afecta solo la niebla baja y las partículas ambientales. No interviene en monstruos, botín, efectos de combate ni archivos de personaje.

## Paisajes

- `tools/landscapes_c/patina.py` produce dos PNG RGB periódicos de 512 × 512. El relieve contiene pendientes y grava. La pátina contiene hierbas, ramificaciones minerales y veta de tablas. El material las lee como datos en metros de mundo, con menor intensidad en caminos y plazas. Hay tratamientos de musgo, escarcha, sal, escorrentías y fisuras luminosas.
- El clima distingue motas de polvo, polen y hojas, brasas, luces del pantano, bruma, arena y nieve en las capas instanciadas existentes. Se ajustan las instancias visibles sin regenerar la zona. Se mantienen las colisiones, las rutas, los árboles y el Refugio original.
- Hay dos texturas nuevas y lecturas extra en el material. Quedan por medir coste de GPU, memoria y estabilidad visual a distancia.

## Verificación realizada sin iniciar Godot

En tres directorios temporales independientes se extrajo el paquete `203b2287`, se superpuso la carpeta `godot-prototype/` de cada fuente y se aplicó el mismo parche de C con `git apply --check` y `git apply`. No se modificó ninguna de esas ramas.

| Fuente | Aplicación | Controles Python | Referencias directas resueltas en GDScript modificado |
| --- | --- | --- | --- |
| 132A.1 · `0afd0b3a` | limpia | 22/22 | 133 |
| 133A · `b17a6d05` | limpia | 22/22 | 133 |
| 134A · `364a1777` | limpia | 22/22 | 134 |

Son las mismas 22 verificaciones en cada montaje. Incluyen reproducción binaria de ambas texturas, correspondencia de los siete climas con 39 perfiles, los 13 destinos, 24 celdas SVG y geometría teórica de ocho nodos y siete conexiones en 20 tamaños. La comprobación léxica de declaraciones, delimitadores y rutas no compila GDScript.

En Chromium con SwiftShader se tradujeron y enlazaron las tres parejas de shaders para WebGL 2. Se renderizaron 35 suelos regionales, cuatro plazas y seis paredes, comprobando errores de dibujo y variación de píxeles. Las partículas requieren revisión en movimiento.

Desde la raíz del proyecto ensamblado, con los recursos y herramientas disponibles, se pueden repetir los controles con estos comandos.

```sh
set -e
for script in tests/integration_qa_v2/*.py; do python3 -B "$script"; done
python3 -B tools/landscapes_c/surfaces.py
```

El segundo comando utiliza Chromium y Playwright y regenera las láminas de terreno. No se instalaron dependencias.

## Pendiente para A y Dexo

Ejecutar sobre el montaje completo, con perfil de prueba aislado y después de importar los recursos. Los siguientes comandos quedan pendientes por indicación de Dexo.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/adventure.gd
godot --headless --path . --script res://tests/ui/start_menu_smoke.gd
godot --headless --path . --script res://tests/ui/combat_preferences_smoke.gd
godot --headless --path . --script res://tests/campaign_view/journal_smoke.gd
godot --headless --path . --script res://tests/waypoint_view/view_smoke.gd
godot --headless --path . --script res://tests/integration_qa_v2/hub_dialogue.gd
godot --headless --path . --script res://tests/integration_qa_v2/landscapes.gd
```

Verificar el texto esperado en la prueba histórica de tránsito. Busca «Desierto» para `f1`, cuyo nombre de presentación actual es «Mar de Cenizas». No se cambió esa prueba ni se registró un fallo de ejecución.

1. A 960 × 540 y 1920 × 1080, revisar pausa, foco con teclado y mando, scroll y regreso. Probar guardar, cancelar regreso, restaurar valores y salir sin aplicar.
2. Aplicar volumen 0, pantalla completa, VSync, 60 FPS y ambiente al 25 %. Reabrir y reiniciar. Comprobar F3 y que el ajuste ambiental se conserve al cambiar de región. Volver a la configuración de prueba anterior.
3. Hablar con mercader, joyero, herrero y un puesto descriptivo. Probar diario, retorno y apertura del servicio. Confirmar que salir o perder el contacto impide la acción.
4. Seleccionar una piedra, armar un viaje y cambiar de filtro o acto. Confirmar que el viaje no se emite. Verificar bloqueo en combate, regreso y una única solicitud al confirmar.
5. Recorrer el primer acto y comparar paredes, puentes, plazas, niebla y hielo. Revisar perfiles al 0 y 100 %, legibilidad de ataques y coste en hardware real. Ejecutar la validación acumulativa de A antes de publicar.
