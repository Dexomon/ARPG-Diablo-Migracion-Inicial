# GODOT-105C · Adaptador de la cripta del bosque

Base A 145A.1 `85de20c3`, dependencia exacta #566 `05389fbf89934624dc0af59b9adc6c9ce0087a22`. Rama `feat/godot-105c-forest-adapter`. CORE-009/044/030 continúan abiertos.

DungeonValidator reproduce el generador V1 y compara el mapa entero. Reetiquetar un mapa o relajar esa comparación rompería la validación. DungeonBridge.prepare y DungeonRun conservan por ello su documento original, incluidas las claves de baja. La vista hija acepta exclusivamente la proyección regenerada por el manifiesto. La pantalla, los cuerpos y el BFS comparten ese plano. Las posiciones se desplazan junto a cada sala, con un solo perfil real de CombatBridge por ID. La población regional diferida de arena no participa en la ruta de mazmorra.

La cripta utiliza el objetivo de guardián de dungeon_objective_pool. Derrotarlo no basta para salir. El campo returnZone es descriptivo, no un permiso para viajar. El piloto no convierte el antiguo objetivo de exploración del catálogo en una recompensa. Ver [contrato](../contracts/GODOT-105C.md). Esta entrega no activa rutas. 106C conecta la entrada con una bandera opcional. Para revertir, retirar primero el consumidor y después estos dos módulos.

## Evidencia

Desde godot-prototype del paquete ensamblado (datos B en scripts/world_v2/dungeon_layout_variants_layout_data.gd), ejecutar:

```sh
python3 -B tests/integration_qa_v2/c105_forest.py
godot --headless --path . --script res://tests/integration_qa_v2/c105_forest.gd
```

Se ejecutó Python con el oráculo independiente de B sobre la distribución de prueba 85782856. Para 30 semillas (0–28 y 4294967295) por cuatro dificultades, 120 mapas conectados, 1380 posiciones relativas conservadas y 1680 celdas adicionales sumadas. Distancias del suelo previo sin cambios. El oráculo no ejecuta GDScript. El segundo comando queda para A y Dexo, incluyendo el contraste con Balance ensamblado, intentos de colisión, versión alterada, objetivo no soportado, tipos inválidos y rechazo de una segunda configuración.
