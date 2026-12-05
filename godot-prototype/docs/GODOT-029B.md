# GODOT-029B — Regional events core
Base #82 5bcf8014d78e3388de469d5a8f75119562122f86.
25 propuestas originales: defender enclave, despejar amenaza, rescatar
exploradores, investigar reliquia y encuentro itinerante en cada bioma.
Cada familia tiene 2–3 fases, conteos/tiempos candidatos, compatible con
los sitios reales de 028B, sin modificar niveles de REGION_API.
Estado puro con evidencia externa, replay canónico, reloj simulado, expiración
y abandono explícitos. A congela nivel, verifica ocurrencias (incl. contacto,
actor/visita y objetivo), retiene ledger y decide si se ejecuta el encargo.
No hay spawn, premio, gold, XP, guardado ni lógica de escena.
Prueba Godot 4.7.2 `godot --headless --path godot-prototype --script tests/regional_event_core/events_smoke.gd`
12673/12673, 175 combinaciones zona/evento; todas fases/tipos, parcial,
pausa, recibos/ocurrencias, tipos, nivel, visitas, timeout/abandono,
estado adulterado, copias. Sin validación de gameplay. Ver contrato.
