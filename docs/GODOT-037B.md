# GODOT-037B — Cadena del slice
Base 036B, PR #103. Referencias 015B/017B/025B, WORLD_API, OPEN_WORLD_CONTENT_API,
dirección 05/12/2026 y docs/world (hechos y propuestas separados).
## Contenido
- Un camino que no conocemos: diario introductorio y retorno, los 13 objetivos
  exactos del acto técnico I, sin duplicar contadores o alterar requisitos.
- El techo entre raíces: Guía de Caminos, gate/town/f0, shelter y trail.
- Las piedras que guardan registro: entrada f0/r0, vestíbulo y puesto de restauración;
  vuelta r0/f0, decisión en i3 con mapa (conservar o compartir), cierre exclusivo.
- A la próxima jornada: entrega posterior al Tablón, no bloquea campaña.
- Una marca bajo el musgo: secreto desde descubrimiento real de site/f0/secret,
  interpretación prudente; nunca un origen mítico afirmado como hecho.
Seis tipos presentes: principal, secundaria, investigación, exploración, oculta,
encadenada. Regional (039B candidato), compañero y cacería previstos, sin inventar
actores, puertas, pruebas ni secuencias de eventos. Investigación ambiental cubre
la alternativa cacería/investigación. Sin elegido, sin sentencia sobre Veyr/Sárevan,
sin identificar propuestas con hechos ni prometer cantidades, duración o recompensas.
A decide la activación, validación de evidencia real, logística de sitios, persistencia
y presentación del diario; catálogo completo interno, describe_step con autoridad
para evitar secretos/rama contraria. 039B usa la elección resolve de slice-ruin-record.
## Prueba
Godot 4.7.2 Linux headless: --script tests/slice_quest_core/smoke.gd.
131/131 comprobaciones: tipos, 13 objetivos campaña, referencias, DAG, orden,
visibilidad sin autoridad, secreto, requisitos, ramas, perfil, duplicados y copias.
Sin juego o UI integrados. Ver contrato.
