# GODOT-102B · Reproducción de visitas y recibos confirmados

En scripts/integration/world_v2_journey.gd, usar replay.gd project(start,maps,registered,receipts) sobre mapas canónicos congelados. registered es un índice por zona de ID de refuerzo a ID del dueño ya confirmado por A. Cada recibo contiene receiptId, zoneId, kind y targetId. travel debe apuntar a una puerta recíproca exacta. defeat, site y reinforcement requieren pertenencia a la zona. Sólo reconstruye visitas e índices, sin crear recibos ni escribir en disco. Rechaza la secuencia completa ante inconsistencia.
