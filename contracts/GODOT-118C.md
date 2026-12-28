# 118C · Previsualización del Atlas

C mantiene la presentación. PassiveAuthority conserva la única instancia de
PassiveAtlas con identidad, clase, recibos y revisión.

- `preview_change(target: String, revision: int, operation: String) -> Dictionary`
  acepta route, refund y reset. Reset ignora el ID. Devuelve balance con spent y
  remaining, y sources con las contribuciones completas del candidato. Devuelve
  un diccionario vacío ante revisión obsoleta, operación inválida o rechazo.
  No emite changed, no entrega el estado interno y no admite candidatos de la UI.
- `PassivePanel.evaluate_sources` es un Callable opcional. Arena enlaza
  `_preview_atlas(sources: Array, extra: Dictionary = {}) -> Dictionary` al
  mismo workshop.preview usado en combate, con las mismas condiciones, equipo y
  Paragón. Sin evaluador se muestra solo el saldo. No instalar esas estadísticas
  en el jugador. La caché de consultas del taller continúa vigente.
- `c118_atlas_delta.gd::compare(before: Dictionary, after: Dictionary) -> String`
  presenta valores efectivos y señala topes cuando cambia el bruto pero se
  conserva el efectivo. Usa los rótulos del Atlas, porcentajes en pantalla y
  ataques por segundo para velocidad. No predice DPS, daño final ni curación.

El panel descarta su confirmación ante un cambio de autoridad. Ninguna
referencia persiste fuera de la escena. Mismo esquema 3 y mismos botones.
