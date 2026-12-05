# GODOT-034A — Integración audiovisual inicial
Base jugable 032A (61bc130), recursos originales de D (eb7b7ea), 51 archivos exactos de audio y presentación.
- Música de exploración, combate y jefe según proximidad de actores vivos; ambiente según zona canónica. Entrenamiento usa sonido del Refugio como alias audiovisual, no como identidad de campaña.
- Sonido y VFX en golpes calibrados confirmados, críticos, ataque básico cercano, esquiva, curación y derrotas acreditadas; sonido del lanzamiento real de proyectil y aviso de ataques de élites/jefes. Los avisos geométricos preexistentes siguen siendo autoridad visual del ataque.
- Pausa congela el reloj de presentación y las pistas; transición limpia efectos previos y cambia ambiente con crossfade. Volumen maestro existente, escucha espacial desde el jugador. Liberación explícita de streams al cerrar.
- Sin cambios al daño, recompensas, progresión, loot, campaña o perfil v4. Quedan por integrar sonidos de botín/UI, feedback de runas por familia, y el panel de controles separados de audio/accesibilidad. No se ha comprobado la calidad de la escucha ni renderizado/FPS con GPU física.
- QA en Godot headless: nueva suite 48/48, combate calibrado 28/28, mazmorra 46/46, sin errores de script o recursos al cerrar tras corregir la limpieza. Ejecutar `godot --headless --path . -s tests/audiovisual_gameplay/session_smoke.gd -- --no-save`.
