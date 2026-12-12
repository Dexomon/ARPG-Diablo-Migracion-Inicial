# GODOT-054C · Regresión del taller

Sobre #383 (`a37853a`), la distribución 112A (`635baa0`) todavía reproduce el problema del #220. El smoke antiguo trata el retorno de `toggle()` como booleano y consulta `pieces` en el joyero. Falla dos aserciones y se interrumpe en la línea 141. El proceso terminó por timeout de 30 s (124).

El smoke conserva las pruebas económicas anteriores. En la arena comprueba visibilidad y pausa del menú y sigue el flujo del herrero para la mejora. Selecciona el casco por ID entre las instancias del personaje, revisa y cancela la cotización, confirma la operación y contrasta el detalle, un recibo y el débito de cada moneda con la cotización. Usa señales de los controles reales en la escena instanciada. El desplazamiento físico hasta el NPC queda para playtest.

En una copia descartable del ensamblado 112A sustituir únicamente `tests/workshop_smoke.gd` por el de este PR. Ejecutar desde la carpeta con project.godot con Godot 4.7.2 y XDG_DATA_HOME temporal.

```sh
godot --headless --editor --path . --import
godot --headless --path . --script tests/workshop_smoke.gd -- --require-workshop --no-save
godot --headless --path . --script tests/workshop_smoke.gd -- --require-workshop --no-save --legacy-ui
```

Resultado final de ambas ejecuciones 48/48 por modalidad, salida 0. También se ejecutaron `tests/service_menus_smoke.gd` (23/23), `tests/workshop_redesign/authority.gd` (paridad true) y `tests/workshop_redesign/layout.gd` (cero incidencias en cuatro tamaños lógicos). El montaje de A puede volver a exigir la prueba con dependencias obligatorias.
