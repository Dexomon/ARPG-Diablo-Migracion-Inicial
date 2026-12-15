# GODOT-058C · Conservar la elección de XP de fisura

Sobre #387. Al liquidar el ingreso de una extrema ganada, el taller añade a sus recibos `rift-earned/<tier>/<clave de ingreso>`. Se comparte una sola escritura con las gemas y la economía. La emisión admite las 100 elecciones pendientes de 007I1. Al llegar al límite se conserva el botín y se omite una nueva elección, como en el navegador.

El checkpoint V2 existente transporta los recibos. Al restaurar se validan nivel del premio, unicidad, ingreso y reclamo relacionados. Los registros antiguos con XP ya cobrada conservan su valor. Las victorias previas que carecen de evidencia de tier no generan derechos retroactivos. El alcance es el personaje V2, incluido al comenzar otra expedición. La conservación entre sesiones requiere guardar al personaje.

## API de WorldV2Rewards

- `pending_rift_gems() -> Dictionary` entrega claves de cobro y tier. Excluye filas en cola o con pieza pendiente de recoger.
- `quote_rift_gem(claim, gem_id) -> Dictionary` ejecuta 007E en copia y devuelve identificadores, tipo, tier, rango y XP antes y después. Un resultado vacío indica que la operación no está disponible.
- `commit_rift_gem(quote) -> bool` vuelve a calcular la oferta antes de acreditar. La operación original por receiptId de #386 usa el mismo camino. Una fisura consumida queda registrada en shop.rifts.

### Validación delegada a A y Dexo

Se amplió `tests/integration_qa_v2/rift_gem_xp.gd` con guardado previo a la elección, restauración, bloqueo por mochila, manipulación de tier y reintento. Ejecutar con la distribución ensamblada y datos temporales. Godot queda pendiente. Confirmar que el reclamo también sobrevive a un segundo guardado después de la elección y que la cartera permanece igual.
