# GODOT-057C · Gemas del botín V2

Desde #386, la economía optativa V2 usa la semilla del mundo y el identificador estable de cada baja o fisura para decidir los tipos. La identidad de cada gema incluye el reclamo de la expedición. Se publica con el ingreso dentro de la misma transacción validada y se conserva el tratamiento FIFO de piezas. Los contratos y la arena anterior conservan su política.

La referencia es `js/game-v2/progression.mjs`, líneas 83–116. Probabilidad ordinaria del 5 % en comunes, 20 % en élites, 50 % en minijefes y 100 % en jefes y fisuras. Rango limitado a 8 al caer. En extrema, nivel 70 y Maestro o superior, elige una de las seis legendarias aún ausentes entre sueltas y engarzadas, en rango 0. Las sueltas tienen capacidad 200 y la ordinaria ocupa el primer espacio. Si se llena la bolsa, combinar o engarzar libera espacio. Se conserva la cantidad de piezas del piloto 112A.

## Revisión pendiente de A y Dexo

Se generaron 432 resultados directamente con el módulo JS para tres semillas, seis fuentes y distintos inventarios. La comparación GDScript y las pruebas de límite están preparadas para el ensamblado con Loot 2.0. Godot queda pendiente por instrucción de Dexo. El comparador iguala los IDs de ambas entradas para aislar la selección. Los IDs de eventos de los dos motores difieren durante una partida.

```sh
node godot-prototype/tests/integration_qa_v2/gem_drop_oracle.mjs > /tmp/gems.jsonl
godot --headless --path "$EDRAN" --script tests/integration_qa_v2/gem_drops.gd -- /tmp/gems.jsonl
```

Para integración, repetir el mismo recibo con la mochila llena y contrastar oro, pieza y gemas. Completar la colección y comprobar que el séptimo cobro extremo ya sólo añade la ordinaria si hay espacio.
