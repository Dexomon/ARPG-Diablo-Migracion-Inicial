# GODOT-039B — Huella de Región: Lo que dejan las piedras
Base exacta #108. Enlaza exclusivamente la elección de 037B (slice-ruin-record /
resolve, mapa, i3, final archive o board). Propuesta de representación persistente
del slice, no revisión del canon.
- preserve: copia cubierta en site/f0/shelter, losa de referencia en site/r0/ruin,
  nota de consulta de mapa-routes.
- share: indicaciones en shelter hacia gate/f0/r0 y marca de retorno en ruin hacia
  gate/r0/f0, nota pública de mapa-routes.
Son los mismos sitios, pasos y servicio verificables, no puentes o rutas nuevas.
Las dos ramas tienen utilidad narrativa distinta, sin ventaja de daño, monedas,
XP, objeto, acceso especial ni recompensa. Las claves de vista son candidatos,
no mallas montadas ni efectos activos en el juego. A debe decidir presentación.
Si sitio omitido en un mapa, diferir decoración; no mover puerta ni actor.

Estado puro versionado, una decisión exclusiva por perfil, revisión 0/1, evidencia
de cierre autenticada externamente, quote, apply sobre copia, replay idéntico
idempotente, segunda elección/corrupción/baja de autoridad rechazada. Restore JSON
con revisión integral y evidencia original. El ledger real y CAS/persistencia
pertenecen a A; nunca instanciar autoridad desde los valores del jugador.

## Prueba real
Godot 4.7.2 Linux, copia aislada:
`godot --headless --path godot-prototype --script tests/region_trace_core/smoke.gd`.
109/109 comprobaciones: referencias, dos ramas, sin evidencia, perfiles cruzados,
duplicados/conflicto, adulteraciones tipo/valor, second choice, quote alterada,
replay, roundtrip JSON, copia defensiva y proyección por zona.
No se probó integración en guardado real ni cambio visual efectivo. Ver contrato.
