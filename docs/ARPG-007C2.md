# ARPG-007C2 — Calibración candidata del equipamiento

Base exacta: `24f0cbb0a219b11d954d50c2303928ef451435d5` (PR #7, todavía abierto al iniciar esta entrega). main estaba en `59f24829144cc6d4d05aa86b3c09c05190a14678`. Integrar primero #7 y revisar el diff de este PR. No se tocó el motor, guardado ni arranque. ARPG-001B pendiente, ARPG-002 bloqueada, ARPG-007 en progreso.

## Contrato candidato

- `evaluateCalibrated` en [calibration.mjs](../js/balance-v2/calibration.mjs) conserva el evaluador histórico `evaluate` como control. Reutiliza su validación y contabilidad por fuente. Paragon asigna ofensiva a daño aditivo, defensiva a vida porcentual, utilidad a generación de recursos y dominio a daño aditivo de habilidades. La salud bruta precede a la aplicación del porcentaje; la efectiva lo incluye. Las referencias enemigas y de iLvl siguen independientes.
- DPS base del arma: 0,50 × referencia de nivel 70 × presupuesto ofensivo de iLvl; daño por impacto = DPS base / APS base. Bonificaciones de velocidad en APS y límite de 3 APS. El coeficiente de habilidad debe declarar si es total o por impacto: el total se divide por el número de impactos para evitar contar dos veces.
- Salud innata adicional = 0,30 × (referencia de vida del nivel − 130). Vida base de las cuatro armaduras = 0,50 × referencia de vida a 70, ponderada por casco/pecho/guantes/botas 0,20/0,40/0,15/0,25 y escalada una vez según el presupuesto de vida de cada pieza. Armadura base total = 0,25 × K(70), resistencia base total = 0,20 × K(70), con los mismos pesos y escala min(Q_H,3). Las bases no se multiplican por rareza. Afijos y mitigación conservan sus fórmulas anteriores.
- Matriz provisional de compatibilidad de afijos principales para siete ranuras. Aún faltan secundarios, poderes, manos secundarias y piezas especiales. No hay generación aleatoria.
- Rotaciones sintéticas discretas: básico 130% de daño total, +20 recurso; principal 330%, coste 30; multiimpacto 330% dividido entre cuatro impactos, enfriamiento 1,5 s. Recurso máximo 100. El simulador aplica generación y reducción de coste/enfriamiento, limita las acciones según APS y tiempo sobre objetivo y prioriza el consumidor viable. La prueba de consumidor aislado parte de 100 recursos, las otras de cero. El informe mide 120 s: básico al 100% de tiempo sobre objetivo a nivel 1, mixto al 90% para las demás etapas. No son rotaciones de clase reales.

## Matriz y resultados

El [laboratorio](../tools/balance-v2/calibration-lab.mjs) mantiene 168 configuraciones anteriores y añade TI: 189 (siete clases, nueve etapas, tres perfiles). Cruza seis anclas de arma (20/25/30/35/40/50%) con defensa original, moderada (crecimiento innato 0,15; vida base 0,25; armadura 0,15; resistencia 0,10) y candidata (0,30/0,50/0,25/0,20). Equipo máximo, menos cuatro iLvl, iLvl del Tormento anterior y mixto (offsets 0/1/2/3/4/2/1). Se mantienen rareza, compras y proporción de afijos al variar iLvl; no se estima acceso real al equipo. 11 340 filas, cada una con tres TTK y métricas de impactos físicos/elementales. No se modifica ninguna curva de 007A.

En 63 configuraciones equilibradas de iLvl máximo, las anclas 20/25/30% cumplen 0 de las tres bandas simultáneas; 35/40% cumplen 14; 50% cumple 63. En las 189 configuraciones de máximo iLvl (todos los perfiles), supervivencia ante un impacto normal conectado físico o elemental: original 168/189, moderada y candidata 189/189. La defensa candidata reduce la fracción máxima de vida perdida por golpe normal conectado a aproximadamente 9,18% elemental frente a 20,43% en la moderada; se propone contrastarlas con hordas y curación antes de cerrar valores.

| Guerrero equilibrado, máximo iLvl | DPS | Vida | Normal s | Élite s | Jefe s | Impacto físico conectado |
|---|---:|---:|---:|---:|---:|---:|
| Inicial | 15,16 | 133,45 | 2,90 | 15,83 | 79,17 | 6,78 |
| Campaña | 267,26 | 952,42 | 1,89 | 10,32 | 51,58 | 28,58 |
| Maestro | 2 833,59 | 3 942,67 | 2,63 | 14,37 | 71,84 | 218,77 |
| TI | 3 520,16 | 4 320,69 | 2,65 | 14,46 | 72,29 | 247,11 |
| TV | 8 384,24 | 6 616,57 | 2,72 | 14,82 | 74,10 | 380,26 |
| TX | 24 807,94 | 12 586,01 | 2,80 | 15,29 | 76,43 | 709,79 |
| TXV | 75 718,39 | 26 157,42 | 2,80 | 15,28 | 76,41 | 1 623,82 |
| TXX | 224 041,44 | 56 210,49 | 2,89 | 15,76 | 78,81 | 3 714,90 |

Bandas normales 1–3 s, élites 8–20 s, jefes 45–120 s. Con el candidato, los equilibrados cumplen 63/63 máximos, 14/56 menos cuatro, 0/35 iLvl anterior y 56/56 mixtos; todos sobreviven el impacto normal de ambos tipos modelado. Guerrero equilibrado TXX con iLvl previo: 3,59 s y 48 132,73 vida. Es una transición más exigente, no un desbloqueo probado. Las mejoras aisladas se verifican con +1 iLvl de arma y de coraza. La supervivencia se mide por golpe conectado, no sólo por daño esperado. No hay simulación de muerte, fases ni cadencia enemiga.

## Reproducción

Entorno temporal Node v22.16.0. Se cotejaron los hashes Git de los diez archivos históricos necesarios con PR #7. Se ejecutaron 32/32 pruebas (24 históricas exactas + 8 nuevas), sin fallos ni dependencias.

```sh
node --test tests/balance-v2/*.test.mjs
node tools/balance-v2/calibration-lab.mjs summary > summary.json
node tools/balance-v2/calibration-lab.mjs rows > rows.json
node tools/balance-v2/calibration-lab.mjs baseline > baseline.json
```

Los tres informes históricos conservan SHA-256 exactos: encuentros 898ed3433ba2ef720722d588ceaf99e6f9e56f58565fdd5f8358832ae2b60f11; comparación 095efc534529db97347d427633f29f60bfa25eecfc0c79e14d116767ba19424f; equipamiento 8d6d90b72930b594134ce3adf4c040cb22b63c944001831764171644c824f71e. Los nuevos: summary 31a46325e4fc817bbd98c7b95ffc1b0026ded7a7ed3d272f94051066746092ff; rows 5b83a027162033278345fb37536b44a314e8668b17d86f1eceb8589179d8f3b6; baseline 7072eebff96e87e6c979c9d4bc5a5359be36bfb247bdedb02e11307e61f80e89.

## Límites y siguiente paso

No es balance definitivo: las clases tienen daño simétrico con compras equivalentes, el arma usa 1 APS en la matriz, y faltan habilidades reales, curación, movilidad, cadencia y hordas. Los presupuestos futuros de poderes, sets y gemas deben reservarse y medirse aparte; como sensibilidad ilustrativa, +20% DPS llevaría TXX equilibrado de 2,89 a 2,41 s. No se fijó aún un presupuesto definitivo para gemas ni se implementaron.

Engarces conservados como decisión de diseño: 0–1 naturales en armas, casco, anillo y amuleto, 0–3 en pecho, máximo final tres por pieza compatible, obtenibles mediante artesano o consumible sin reemplazar afijos. Candidatos: una gema legendaria por pieza y tres activas por personaje.

ARPG-007D deberá usar evaluateCalibrated, no el evaluador histórico, definir bases y afijos, calidad y generar objetos deterministas con procedencia; antes de integrar al motor siguen pendientes 001B y las dependencias de 002/008/010. 
