# GODOT-116A — Snapshot regional serializable y reconstrucción de viaje
Base: 115A ce779ca6ffc5e2d75c3c25dc2b7d7babadaaafbe, distribución 8b0264bd9ac756e16809e9373de0760f21e96080.

- Formato edran-v2-journey-1: seed, nivel de acceso, dificultades geométrica y de combate, revisión, contextos congelados, acceso y visitas. Codifica Vector3 como tres números, normaliza enteros JSON y verifica esquema estricto.
- Valida mapa generado desde catálogo y geometría, IDs de miembros, duplicados, intersección de bajas/supervivientes, perfil canónico de HP/escudo/fase y posiciones transitables. Refugios no admiten enemigos. Rechaza zonas, niveles, cantidades y revisiones inválidos.
- Reutiliza la misma validación de supervivientes del proveedor real de población, sin segunda fórmula de combate.
- Journey.capture_checkpoint exige refugio, actor vivo y población vinculada. Journey.restore_checkpoint sólo acepta una instancia nueva y asigna estado después de validar todos los datos. No emite recompensas ni escribe en disco.
- Smoke con combate real, viaje al refugio, JSON round-trip, corrupción de datos, reconstrucción y retorno al mapa: no reaparece el enemigo derrotado; el superviviente conserva su estado.

## Límite y dependencias
Todavía no se habilita restauración de expedición completa en UI ni se altera el checkpoint de personaje. El mundo restaurado debe emparejarse con identidad de sesión, autoridad de recibos/contratos, niebla, eventos, resultados de instancias y piedras. No se permite cargar sólo la mitad del estado ni reiniciar autoridad económica con mundo antiguo. El codec valida coherencia estructural, no autenticidad antitrampas. QA motor pendiente hasta gate; no certificación visual/FPS.
