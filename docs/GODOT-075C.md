# GODOT-075C · Movimiento de las siete clases

Base #415 `e54117be`. Rama `feat/godot-075c-hero-motion`. Para la integración acumulativa de A. Sin promoción ni cambios de distribución.

En partida el jugador crea una biblioteca local de 16 animaciones. Las seis clases modulares usan sus articulaciones y el guerrero usa las transformaciones de reposo de su esqueleto. Se conservan el modelo, los anclajes de equipo, la derrota importada y el reproductor anterior si falta la jerarquía. Los enemigos y la portada no activan esta biblioteca.

- Reposo con respiración, marcha y carrera con fases contrapuestas, flexión de rodillas, compensación de tobillo y altura según la pierna de apoyo.
- Siete ataques base con anticipación, contacto y recuperación. Los ataques sucesivos combinan gestos según clase y equipo. El contacto visual al 45,83 % conserva la referencia de `player.gd`. El daño, la dirección, el temporizador y los desplazamientos conservan la autoridad original.
- Dos esquivas por perfil de movilidad, reacción a impactos en reposo y gestos de proyección, invocación, guardia, canalización y movilidad según el plan ejecutado. Las 140 habilidades comparten familias. El efecto puede comenzar antes de que termine el gesto.

## Evidencia y relevo

En un montaje temporal con los recursos de `play/godot` 715fb86 y la fuente de #415 más 075C se ejecutaron los siguientes controles desde la raíz del proyecto.

```sh
python3 tests/integration_qa_v2/hero_motion.py
python3 tests/integration_qa_v2/arsenal_rigs.py
python3 tests/integration_qa_v2/hub_links.py
```

Se verificaron siete jerarquías, doce articulaciones y raíz por modelo, 54 claves de 13 acciones, siete fases de contacto, 140 fichas de 41 tipos, 33 modelos de equipo y 235 referencias del recorrido de Expediciones. El primer recorrido estático general sobre la fuente sola encontró que faltaba `balance/curves.gd`. El montaje con los recursos publicados resolvió las 261 referencias directas revisadas.

Por indicación del propietario no se ejecutó Godot. A debe revisar la importación y ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/hero_motion.gd` en el montaje, además de las regresiones. Revisar en cámara las siete clases, transición de marcha a carrera, apoyo de pies en pendientes y contra muros, apuntado, arcos de los brazos con equipo, encadenado de básicos, canalización, esquiva, derrota y reingreso. Falta validar interpolación, recortes y coste de creación en motor.
