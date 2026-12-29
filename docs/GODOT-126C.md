# GODOT-126C · Filtros y protección en el alijo

Base #581, 38b11a24. Apoyo parcial a CORE-007, CORE-019 y CORE-057. [Contrato](../contracts/GODOT-126C.md).

La mochila ya ofrecía búsqueda, filtros y favoritos. El alijo sólo mostraba la estrella. Ahora las dos columnas permiten buscar con o sin tildes, filtrar por ranura y rareza mínima, mostrar sólo favoritos y ordenar por nombre, rareza o nivel de objeto. Los totales de capacidad siempre muestran la ocupación real. Al filtrar se indica cuántos quedan visibles.

## Alcance de la revisión

| Caso | Autoridad existente y decisión |
|---|---|
| Venta, pérdida y taller | WorkshopAuthority conserva la protección contra venta, soltar, reciclaje, extracción, ascenso, transmutación y reforja. Se reutiliza la misma marca. |
| Propiedad y capacidad | StashRules valida personaje, revisiones, acceso y capacidad. Inventory conserva una sola ubicación y excluye lo equipado. No se crea un inventario paralelo. |
| Piezas del mismo tipo | Cada tirada conserva ID, engarces e historial. Una fila por instancia. No se fusionan piezas. Los saldos apilables de materiales y gemas del taller quedan fuera de la transferencia de equipo. |
| Recuperación | Se conserva CharacterProfile. La prueba prepara copias JSON de precisión completa y una ubicación duplicada que debe rechazarse. No se prueba fallo físico de disco. |

## Evidencia

Desde el repositorio fuente se ejecutaron los siguientes comandos.

```sh
node godot-prototype/tests/integration_qa_v2/c126_instances.mjs
python3 -B godot-prototype/tests/integration_qa_v2/c126_stash.py
```

Con Node 24.22.3 se comprobaron 12 pares reales de la misma base, 24 IDs, 72 inserciones y extracciones de gemas con el taller histórico, 72 repeticiones rechazadas y 72 restauraciones JSON. Estas operaciones comprueban la independencia de las instancias. El alijo de Godot tiene su propia prueba. Pasaron 58/58 scripts Python en la instalación acumulada, incluido el control estático del consumo de autoridad y la invalidación de selección.

## Pendiente con A y Dexo en el proyecto acumulado

```sh
godot --headless --path . --script res://tests/integration_qa_v2/c126_stash.gd
godot --headless --path . --script res://tests/stash_authority_smoke.gd
godot --headless --path . --script res://tests/merchant_authority_smoke.gd
godot --headless --path . --script res://tests/integration_qa_v2/hub_trade.gd
```

El nuevo guion exige 72 traslados en 12 perfiles temporales en memoria, incluidas las siete clases. Verifica también repetición, personaje ajeno, equipados, contacto perdido, capacidad, venta obsoleta, protección, búsqueda, ocultación de la selección y recuperación sin duplicados. Usa la regla de alijo lleno con 100 IDs y reduce la capacidad de una mochila descartable para el caso inverso. Ninguna de estas pruebas de motor fue ejecutada aquí.

En PC abrir el alijo con dos objetos del mismo tipo. Marcar uno, activar Solo favoritos, guardarlo y comprobar que la otra pieza no se mueve. Quitar la marca en el alijo y pulsar Limpiar para volver a verlo. Seleccionar una pieza, cambiar el orden y comprobar que no se puede ejecutar la propuesta anterior. Probar teclado, escala de interfaz, buscador y retorno al menú. Repetir desde la estación de servicios. No cerrar las filas de gameplay hasta verificarlo.

Para revertir, restaurar el panel de #581 y retirar las rutas c126 y estos documentos. No se requiere migración de guardados.
