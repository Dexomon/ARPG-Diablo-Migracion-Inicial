# ARPG-007G3 — Cubo de resonancias de Loot 2.0 (candidato)

Base main `4465a5eaf994f04f3129c47fa16bdd62fd4ca899`, PR #14 integrado. Rama `feat/arpg-007g3-cube`. Implementación aislada en Balance/Loot 2.0 y loot-lab; motor, guardados, arranque, módulos 007D–G2 y curvas intactos.

## Contrato del Cubo

`cube.mjs` implementa la versión `2.0-007G3.1`. El estado inicial (`createCube`) no tiene poderes desbloqueados. El catálogo (`cubeCatalog`) tiene las 21 identidades originales de 007G1 (siete universales, dos de cada clase), sin inventar nuevas identidades de botín. Los contratos de gemas y forja no cambian; las familias de asignación del Cubo son tres:

| Familia | Ranuras originales | Capacidad |
|---|---|---:|
| weapon | arma | 1 |
| armor | casco, pecho, guantes, botas | 1 |
| jewelry | anillo, amuleto | 1 |

`extracted` conserva el original 007D verificado de cada extracción y su ID de recibo; `consumed` registra IDs de todos los insumos consumidos por el Cubo; `assigned` guarda como máximo una identidad desbloqueada por familia. El catálogo deriva clase, condición, estadística, coste y efecto de `uniques`; no se aceptan esos valores desde la UI. `verifyCube` valida versión, forma, IDs únicos, original canónico, elegibilidad, asignación por familia y presencia de la evidencia en consumidos. Con economía comprueba recibos existentes, con taller comprueba que los IDs consumidos no reaparezcan. La biblioteca se comparte entre clases de la sesión; cambiar clase no borra poderes. No es un sistema de autoridad: datos e historial manipulables de forma coordinada por el cliente no pueden autenticarse sin persistencia e identidad de transacción confiables.

### Extracción y asignación

- Operaciones (excepto retirar asignación) habilitadas con jugador/encuentro nivel 70 y Maestro o superior. Para insumos se exige además origen de nivel 70 y Maestro+, base compatible con clase actual, no equipado y sin gemas insertadas.
- Sólo se extrae un único canónico de 007G1 compatible con la clase activa. No se puede extraer un set, una pieza normal o una identidad ya desbloqueada. Se consume la pieza, se elimina su historial artesanal y se conservan sus metadatos originales como evidencia. No devuelve oro ni materiales de desmantelamiento.
- El eco extraído aplica el **70% del máximo del catálogo** en todos los casos (tirada fija, no conserva la calidad ni la tirada física de la pieza); conserva coste 30/40 y condición. No se puede mejorar el eco con estrellas, gemas ni repetir la extracción para subir la tirada.
- Asignar o reemplazar un poder desbloqueado de su familia y compatible con clase no cuesta monedas; retirar asignación tampoco y mantiene la biblioteca. Se rechazan asignaciones idénticas, familias incorrectas y poderes bloqueados. Al cambiar clase/nivel, los poderes asignados permanecen visibles pero inactivos si no son elegibles. La resolución exige nivel 70 (la dificultad actual sólo restringe las operaciones de taller).
- Cada transacción (`cubeTransact`) usa un ID único, comparte recibos con economía 007F y valida también colisiones con los recibos del joyero existentes. El modelo del laboratorio usa espacios de IDs independientes para cada taller. No hay pago parcial ni consumo si falla una comprobación. El quote devuelve costes, ganancias y asequibilidad; no modifica estado.

## Recetas especiales

Costes candidatos fijos para el endgame; se usan las monedas ficticias del laboratorio ya existentes:

| Operación | Entrada | Oro | Metal | Esencia | Fragmentos | Salida |
|---|---|---:|---:|---:|---:|---|
| extract | Único compatible no desbloqueado | 6.000 | 0 | 5 | 3 | Desbloqueo, sin ítem |
| ascend | Épico compatible | 12.000 | 12 | 8 | 4 | Legendario/mítico, misma ranura compatible |
| transmute | Pieza de set compatible | 10.000 | 6 | 8 | 4 | Otra ranura del mismo set |
| distill | Materiales | 2.000 | 12 | 4 | 0 | +2 fragmentos |

Ascensión y transmutación consumen una pieza y emiten una nueva, sin aumento neto de inventario; funcionan a capacidad llena. Buscan hasta 8192 tiradas por receta con semilla explícita y procedencia `source: alijo`, `rewardId: cube/<id de transacción>`, contexto aplicado. La ascensión no garantiza único, set, ancestral, primordial ni familia base exacta, sólo ranura/rareza/base equipable. Transmutación garantiza el set y otra ranura elegida entre las seis existentes; no duplica pieza ni eleva su calidad necesariamente. La nueva pieza conserva su propio origen, afijos, rareza, iLvl y engarces naturales; pierde las mejoras del insumo. Ambas operaciones rechazan salida con identidad repetida o consumida. Si la búsqueda falla, no cambia entrada, recibos ni saldo. La destilación es una conversión unidireccional de recursos con coste, sin receta inversa. Las recetas no modifican los generadores 007D, G1 o G2.

## Presupuesto y sinergias

`resolveCubePowers` consume primero el resultado canónico de `resolveGearPowers` (únicos por ranura, luego umbrales 2/4/6 de set) sin cambiar su prioridad. A continuación reserva los poderes del Cubo en orden weapon, armor, jewelry, con los mismos costes de 007G1, del **único techo de 100 puntos**. Un poder sin condición activa reserva si entra, para evitar reutilizar presupuesto al alternar condiciones. Se bloquea si la misma identidad única está equipada, incluso si ese poder físico está inactivo por condición o presupuesto. Estados: active, class, level, duplicate, budget, condition. No hay dos copias de un poder de la misma identidad ni se pueden inyectar poderes externos de categoría/prefijo cubo, poder o set.

`evaluateCubeCharacter` compone los aportes canónicos con `evaluateEconomicCharacter`, pasa las cuatro condiciones válidas al adaptador de gemas y conserva límites efectivos, APS, afijos y estrellas. Devuelve diagnóstico de powers, sets, cubeEffects, gearBudget con total y subreservas (uniqueSpent, setSpent, cubeSpent). Cada eco activo es una contribución `category: cubo`, `id: cubo/<powerId>`. Con Cubo vacío se reproducen las estadísticas G2. Se conserva el presupuesto separado de gemas y estrellas; no hay multiplicación de daño por receta o escalado adicional de afijos. Los estados booleanos siguen siendo escenarios hipotéticos, no eventos del motor. El techo de puntos no asegura balance definitivo ni óptimo global.

## Laboratorio visual

Panel 07 «Cubo de resonancias»: catálogo de 21 identidades y contador de desbloqueo; tres selectores con poderes desbloqueados compatibles, asignación, retiro y diagnóstico; costes y bloqueos de extracción, ascensión, transmutación y destilación. Las recetas usan la pieza seleccionada en el inspector; las destructivas piden confirmación de consumo, y seleccionan la salida nueva cuando existe. El personaje muestra reserva de únicos + sets + Cubo y los estados de efectos; comparador de equipo refleja los ecos que se bloquearían (duplicación/presupuesto) o activarían. La sesión no guarda ni toca partidas. Reiniciar devuelve un Cubo vacío.

## Evidencia ejecutada

Snapshot temporal de 48 archivos relevantes cotejados por SHA de GitHub, no clon completo; merge #14 confirmado sin diferencia de archivos respecto a su head. Node v24.22.3. Regresión inicial 81/81 y final **92/92**: 11 nuevas, cero fallos y omitidas. Se probaron las 21 extracciones por clase/familia y el catálogo completo en una sesión, liquidación del coste y borrado de historial, repetición de IDs y piezas, prueba de procedencia falsa, recibo ausente, incompatibilidad, nivel, engarces, saldos insuficientes y overflow, reemplazo/retiro, condiciones, bloqueo de duplicados, prioridad estable, composición con únicos/sets/gemas/estrellas, comparación sin mutación y reset. Se añadió un test de contrato DOM mínimo que ejecuta app.mjs y sus handlers reales: catálogo, extracción, asignación, bloqueo por duplicado, retiro, recetas y reset. No es un navegador y no mide diseño responsive.

Informe de sinergias: 70 builds dirigidas (7 clases × 2 dificultades TX/TXX × 5 configuraciones), 210 evaluaciones: G2 con todas las condiciones true, G3 con false y G3 con true. Equipo completo de 7 ranuras en cada configuración; mismo equipo en cada comparación. Gemas y estrellas se prueban aparte. Todas cumplen presupuesto, la reserva no depende de condiciones y no se deduce ningún tiempo real de adquisición.

| Configuración | Builds | Reserva | Ecos activos | Duplicados | Bloqueados por presupuesto | DPS medio adicional vs G2 | DPS máximo adicional | EHP máximo adicional |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Sólo Cubo (sin únicos/sets equipados) | 14 | 100 | 42 | 0 | 0 | 7,45% | 7,65% | 4,20% |
| 6 set + Cubo | 14 | 100 | 14 | 0 | 28 | 4,00% | 4,14% | 0% |
| 2 set + único + Cubo | 14 | 85 | 14 | 14 | 14 | 0% | 0% | 4,20% |
| 6 set + único + Cubo | 14 | 100 | 0 | 14 | 28 | 0% | 0% | 0% |
| 4 set + único universal + Cubo | 14 | 95 | 14 | 0 | 28 | 0% | 0% | 4,20% |

Muestras de receta + desmantelado inmediato del resultado, 102 ciclos independientes; saldo por recurso estrictamente negativo incluso excluyendo el valor del insumo. Ascensión: 42 (7 clases y 6 etapas), 32 legendarios y 10 míticos; transmutación: 60 (10 conjuntos × 6 ranuras origen), 51 legendarios y 9 míticos. Se verificó ranura objetivo y, para transmutación, misma identidad de set y ranura distinta.

| Ciclo | Δ oro | Δ metal | Δ esencia | Δ fragmentos |
|---|---:|---:|---:|---:|
| Ascender + desmantelar | −11.722 a −11.350 | −10 a −9 | −7 a −6 | −3 |
| Transmutar + desmantelar | −9.486 a −9.340 | −4 a −3 | −7 a −5 | −3 |

Informes repetidos byte a byte, SHA-256 summary f127cfa2a845473ab660a93c128ce95462c7cdc20f54ab483e6fed7ce320d916; recipes e372f9f5a3921edf3429779c4f0eec71ade8a9a9e55acfa802ec1bedf5545f24. No se infiere ausencia de cualquier ciclo económico futuro con recetas aún no implementadas ni balance definitivo por tiempo.

Sintaxis Node de módulos/pruebas/herramientas y js/boot.js, sintaxis Python, 103 IDs únicos y 58 referencias literales HTML, diff --check y contrato DOM: aprobados. Smoke Chromium ampliado para 1440×900, 390×844 y 320×720: **bloqueado**, falta /usr/lib/chromium/chromium (lanzador existente, binario ausente; exit 127). No se instalaron dependencias. La prueba visual real y Live Server físico siguen pendientes.

Reproducción desde raíz:

```sh
node --test tests/balance-v2/*.test.mjs
node tools/balance-v2/cube-lab.mjs summary
node tools/balance-v2/cube-lab.mjs builds
node tools/balance-v2/cube-lab.mjs recipes
python tools/balance-v2/visual-smoke.py
```

Próxima etapa propuesta: auditoría integral de Loot/Balance 2.0 (builds optimizadas, gemas/estrellas completas, bandas de TTK/EHP, progresión y economía por tiempo, pruebas visuales físicas) y plan de integración sin alterar partida existente. ARPG-007 sigue abierta, 001B pendiente, 002 bloqueada. No se autoriza integración al motor ni persistencia por esta entrega.
