# GODOT-120A — Persistencia del diario de temporada
Base: 119A 9ff5a850c016e4f9343c7a59a50b4b04fbbdf9a9.

- Se conserva la correspondencia de cada fuente única con su prueba de endgame, incluso cuando bajas consecutivas se agrupan. IDs seriales sólo se consumen al aceptar eventos válidos.
- Codec edran-v2-journal-1: captura después de flush, período UTC y límites canónicos, pruebas, fuentes, estado del reducer, serial y rechazos. Normaliza enteros JSON y reconstruye ledger nuevo; verifica conteo de fuentes y correspondencia con recibos liquidados de combate/fisura, progresión y contratos del mismo tablero.
- No admite claims, no entrega recompensas, no activa renacer ni rota temporada. Un período vencido se conserva cerrado, no se crea otro automáticamente.
- Smoke de combate real con economía, viaje, captura y reconstrucción de diario + recibos; rechazo de progreso, fuente o período alterados y replay de baja. La UI real del diario consume el ledger reconstruido.
- Falta envelope completo, almacenamiento atómico y carga desde menú. No se modifica el guardado de personaje ni legacy. QA motor pendiente del gate.
