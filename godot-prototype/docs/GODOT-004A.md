# GODOT-004A · Estadísticas, experiencia y progresión
ChatGPT, 2026-12-04 (Argentina). Rama `feat/godot-004a-character-progression`, base #34 `53c23c590b81015057fc2179923824f9548646d1`. PR #31 (`f6ef3c81ad978509b3e97a1e9921a79e0a9e0841`) se utiliza sólo para comprobar el puente en copia temporal. No se modifica `balance/`, `loot/`, los módulos JS ni la rama de Codex.

## Diseño
| Archivo | Responsabilidad |
|---|---|
| `scripts/progression/reference_data.gd` | Datos derivados reproducibles de 007A/007C2, tres grupos idénticos deduplicados automáticamente; sin lógica de balance duplicada. |
| `scripts/progression/reference.gd` | Consulta umbrales y perfiles nuevos, sin exponer el catálogo mutable. |
| `scripts/progression/progression.gd` | Estado por personaje, XP fraccionaria, varios ascensos por concesión, nivel 70 y Paragon, recibos idempotentes y rechazo atómico. |
| `scripts/progression/stats.gd` | Vista previa de atributos de siete clases y enlace a evaluador inyectado, validando contexto y presupuesto piloto para Paragon. |
| `scripts/progression/balance_bridge.gd` | Adaptador opcional a curvas y evaluador de #31. |
| `scripts/player.gd`, `arena.gd`, `hud.gd` | Inicialización, estadísticas de referencia al ascender, entrega de XP desde derrota autorizada, inventario y lectura en HUD. |
| `tools/progression-reference.mjs` | Regeneración a partir del oráculo JS, sin dependencias externas. |
| `tests/progression_smoke.gd` | Contratos, entradas inválidas, concurrencia reentrante de señal, paridad y recorrido controlado de arena. |

La XP de entrenamiento es candidata: tres bajas × 600 y jefe × 1.200 = 3.000. Umbral nivel 1 → 2: 1.680; al finalizar queda nivel 2 con 1.320/1.747 XP. No cambia ninguna recompensa preexistente ni cae un objeto adicional. Equipar sigue requiriendo clase, ranura y nivel. La vista de estadísticas es sin equipo y no afecta el combate demo. No se confunde el valor de salud de referencia con la salud entera de la escena.

Paragon conserva excedente tras nivel 70. El proveedor de referencia dispone de umbrales P0–P64; exige umbral siguiente válido, por lo que una concesión que terminaría en P65 o superior se rechaza íntegramente. El adaptador real no tiene esta cota de tabla. Se limita trabajo por concesión a 4.096 transiciones y el total a un número seguro JS. Las tasas XP por encuentro reales, reparto definitivo de puntos, pasivas/Atlas, persistencia común, vida fraccionaria y validación de aportes de equipo quedan pendientes. Los recibos son únicos en sesión, no una defensa frente a código que llame directamente al módulo con otro ID.

## Verificación
Godot 4.7.2. Sin activos opcionales y en ejecución headless. Resultados:
- Progresión independiente 31/31; arena 21/21; inventario 30/30; habilidades 24/24; misiones 14/14; probabilidades 497/497.
- Node 24.22.3: 163/163 pruebas JS; regeneración exacta del archivo de referencia confirmada por SHA-256.
- Copia temporal con `balance/` de #31: progresión 36/36, 134 umbrales exactos (69 niveles + 65 rangos), 490 perfiles × 14 estadísticas, tolerancia 1e-12 por el mayor entre uno y valor esperado, modificadores reales aceptados/rechazados y P70 con proveedor real.
- Reproducción de ambas variantes descrita en INSTALL_ORDER.md. Para la combinada, copiar sólo `godot-prototype/balance/` del commit #31 a una copia de trabajo desechable de esta rama. No unir las ramas remotas para reproducir.
- Las bajas se inducen por daño directo en los ensayos de progresión; no es una victoria natural medida. No hay prueba visual, GPU física, guardado o paridad de combate jugable. Las estadísticas no se aplican al daño entero de GODOT-001.

Próxima integración (propuesta): después de revisión #31/#35, adaptar Loot 2.0 al inventario manteniendo esquemas separados. La demo de progresión proporciona nivel y clase; el adaptador validará la pieza, las contribuciones de Balance y entregará recibos únicos. No acoplar fabricación, gemas ni poderes hasta sus contratos.
