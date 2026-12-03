# PAS-03A — Primer catálogo territorial del Atlas de disciplinas

Base: `main@5b748e820250fc0b28a6af8abdb89e662590e283`, PR #24 integrado. Rama propuesta: `feat/pas-03a-class-disciplines`. Continúa PAS-01/02 y [el plan del Atlas](ARPG-Pasivas-2.0-Plan.md).

## Alcance y decisiones

Primer lote de 420 posiciones diseñadas, todavía **propuestas no calibradas**, no contenido del juego, ni canon de la biblia. Se conservan el catálogo piloto de 120 posiciones y el de estrés sintético de 1.680; no se reemplaza ni se migra ninguno. No se modifican el núcleo de asignación, el esquema 3, el motor, Loot/Balance 2.0, Paragon, los guardados ni los poderes de equipo.

Cada territorio contiene seis ramas de diez nodos, con nombres y contextos elegidos por disciplina. La numeración reserva dos territorios futuros por clase; las regiones 22–28 quedan reservadas para las universales.

| Región | Clase | Disciplina | Ramas de diez |
|---:|---|---|---|
| 1 | Guerrero | Dominio del hierro | Peso, guardia, contraataque, avance, dos manos, aliento |
| 4 | Cazador | Rastreo | Tiro, huella, retirada, trampa, contención, fondo |
| 7 | Arcanista | Canalización | Foco, pulso, fuego, frío, rayo, sello |
| 10 | Paladín | Égida | Escudo, juramento, amparo, consagración, respuesta, vigilia |
| 13 | Asesino | Sigilo | Entrada, salida, filo, veneno, sombra, pulso |
| 16 | Nigromante | Vínculos | Custodia, mandato, decadencia, reserva, protección, territorio |
| 19 | Monje | Cadencia | Secuencia, paso, equilibrio, temple, palma, aliento |

| Tipo | Por territorio | Total |
|---|---:|---:|
| Menor | 36 | 252 |
| Notable | 12 | 84 |
| Especialización | 6 | 42 |
| Engarce | 3 | 21 |
| Maestría | 2 | 14 |
| Clave | 1 | 7 |
| Total asignable | 60 | 420 |
| Raíz gratuita | 1 | 7 |

Total: 427 nodos y 532 aristas. Los menores son intenciones distintas en cada rama; comparten un vocabulario declarativo. Se permiten estadísticas similares en distintas regiones/contextos cuando sus costes y rutas representan decisiones distintas. Notables combinan dos intenciones, especializaciones definen una ventana y cada clave contiene un beneficio condicionado y penalización mientras se mantenga asignada. Los engarces no contienen un poder; su referencia y presupuesto de joya se validarán/calibrarán al integrar PAS-04. No se promete una potencia distinta para cada ID: no hay magnitudes de combate.

## Contratos

- `disciplines.mjs`: filas autorales de seis ramas por territorio, con contexto, compatibilidad y familia de estadísticas. Inmutables. Los IDs `disc-<disciplina>-<rama>-<posición>` no dependen de label, layout o traducción. Las otras 21 regiones futuras se podrán agregar sin cambiar estos IDs.
- `catalog.mjs`: grafo determinista, metadatos inmutables por ID, vocabulario, resumen de fichas y validación semántica. El constructor de PAS-01 valida topología, costes, requisitos, conectividad y estado. No se duplican comandos de asignación. Las 14 maestrías exigen dos notables distintos de la misma rama y ofrecen dos opciones. Los terminales (joya, maestría, clave) son hojas; las demás clases nunca son necesarias como puentes.
- Cada especialización declara evento autorizado, duración candidata de 2–4 s, recarga de 6,5–12 s, una acumulación como máximo y expresa que no emite nuevos disparadores. Los números de ventanas son hipótesis; aún no existe ejecución de eventos. PAS-04 debe definir umbrales medibles de los contextos (cerca/lejos, flanco, combate sostenido, familias de arma, etc.), traducción a stats y origen/eventos reales, y bloquear cadenas recursivas. No hay arbitraje, economía, inmunidades ni poderes activos nuevos.
- Los 114 nodos con efectos de alcance de clase exclusivo siguen siendo rutas adquiribles por cualquiera, pero la ficha advierte que el efecto no se aplicaría fuera de su clase. Los demás 306 son candidatos universales; pueden tener condiciones de equipo o acción. Esto no garantiza equivalencia de potencia.
- Cada ficha distingue dirección de la modificación, grado, contexto y compatibilidad. Los grados son etiquetas, no cifras; reducir coste/recarga es un beneficio, aumentar esos valores sería una desventaja.
- El identificador del catálogo incorpora SHA-256 de intenciones y restricciones (sin etiquetas traducibles); el núcleo conserva su propia huella de reglas topológicas. Los tres catálogos no aceptan mutuamente sus JSON. El registro externo de recibos sigue siendo obligatorio.
- Las claves cuestan 2 puntos, los demás asignables 1, máximo tres claves simultáneas y 120 recibos finitos de la autoridad de prueba. No hay asignación automática por seleccionar, filtrar o planificar.

## Atlas visual

Servir la raíz mediante `python -m http.server 3000 --bind 127.0.0.1` y abrir `http://127.0.0.1:3000/atlas-lab/`. Seleccionar **Disciplinas de clase · 420**. Conserva zoom, minimapa, filtros, planificación, progresión de ensayo y exportación/importación de PAS-02. El catálogo diseñado presenta seis ramales radiales por territorio; el piloto y estrés conservan el layout previo. Muestra intenciones y compatibilidad en la ficha; búsqueda admite también descripciones de efecto. El filtro de clase consume metadatos territoriales, no sólo presencia de una raíz. El laboratorio mantiene sesiones separadas por modo/clase, sin tocar partidas reales. No se instala dependencia nueva.

## Comprobaciones

```sh
node --test tests/passives-v2/catalog.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs
python tools/passives-v2/view-smoke.py
```

La suite de catálogo contrasta 2.940 citas (7 clases × 420 objetivos) con relajación de aristas independiente, valida 21 configuraciones de ejemplo (3 por clase), cada enlace fronterizo eliminado individualmente, asignación/reembolso, identidad, recibos, hashes, requisitos, límites de claves, compatibilidad, duplicados y seguridad declarativa. Cada clase tiene distancia mediana inicial de 16 puntos y máxima de 27 en esta topología simétrica; no implica equilibrio de builds. No se midieron DPS, EHP ni TTK.

Resultado independiente del 3/12/2026 en Linux, Node v24.22.3: **160/160** pruebas de la suite completa (152 previas + 8 nuevas; 24,65 s), cero omitidas. Se reconstruyó la revisión de PAS-02 con 132/133 blobs activos verificados; el único excluido fue el HTML histórico sin cambios. La sintaxis del smoke Python fue validada, pero su ejecución sigue bloqueada por ausencia de /usr/lib/chromium/chromium (exit 127). Se amplió el recorrido automatizado a modo 420, selección de efecto, filtros, compatibilidad, compra, importación y aislamiento. No se declara prueba visual nueva aprobada. Pendiente revisión externa de los 420 efectos y prueba física.

## Siguiente lote

PAS-03B: otras siete disciplinas (840 asignables acumulados, 14 regiones), mantener IDs del lote A y la revisión de grafo. PAS-03C: completar territorios de clase y siete compartidos (1.680 asignables, 28 regiones); revisar sinergias y alternativas antes de conectar estadísticas. PAS-04: fijar potencias, contratos de eventos, umbrales y presupuesto de efectos, auditar contra 007H. PAS-05: integración y migración separadas. Aceptación física del visor PC/móvil sigue pendiente.
