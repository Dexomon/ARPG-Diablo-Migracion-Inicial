# GODOT-055C · Integridad del checkpoint de personaje V2

Base #383 `a37853a`, pruebas sobre distribución 112A `635baa0`. El taller acepta objetos mínimos para **crear** estados. Al **restaurar** un checkpoint completo, reutilizar esos valores predeterminados admitía un saldo ausente como cero y registros parciales. Se reprodujo con sobres de prueba de checksum válido escritos por ProfileStore. La primera batería devolvió 97/106. Fallaron los nueve casos de copia incompleta con oro, polvo, metal, esencia, fragmentos, recibos de gemas, reclamos, recibos de ingresos o registro de fisuras. Son alteraciones controladas, sin evidencia de que el guardado normal genere estas omisiones.

La validación de personaje V2 exige el saldo completo, los libros de gemas y la XP de cada gema después de validar los tipos con las autoridades originales. Un índice temporal comprueba en tiempo lineal que cada reclamo de ingreso tenga su recibo `income/<claim>` y viceversa. También se cotejan favoritos al confirmar la escritura. Se conserva el esquema de 112A. Un candidato incompleto cede al otro slot válido. Si ambos fallan, el guardado protege los dos archivos para recuperación. Este control detecta omisiones, no autentica un perfil reescrito íntegramente.

En una copia del ensamblado 112A superponer los archivos de este PR bajo scripts y tests. Ejecutar con Godot 4.7.2 en un directorio de datos temporal.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path . --script tests/integration_qa_v2/checkpoint_integrity.gd
godot --headless --path . --script tests/world_v2_character_checkpoint_smoke.gd
godot --headless --path . --script tests/world_v2_checkpoint_ui_smoke.gd
godot --headless --path . --script tests/character_profile_smoke.gd
```

La nueva batería dio 111/111, incluidas las siete clases, las cuatro dificultades básicas distribuidas entre ellas, una estrella y un favorito por personaje, reintentos, desborde de mochila y recuperación de slots. Regresiones de checkpoint de personaje 14/14, interfaz de guardado 14/14, FIFO 14/14, contratos 30/30, fisuras 10/10 y alijo 17/17. El smoke de perfil de arena intentado inicialmente con `--no-save` falló al leer el guardado impedido por esa opción. Repetido con escritura habilitada en un directorio descartable pasó 30/30.
