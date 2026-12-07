# GODOT-009D · Kit de feedback audiovisual UI
Padre #121 299d654336e51cf7ecb55013f1b8bdfa2f9192c0, árbol 92cb63ef8ed08fb0913dc06fb438ee7dcbe267ef; base A exacta #116. Ocho SFX originales: abrir (ascenso), cerrar (descenso), sección (tick), equipar (impacto metal suave), confirmar (dos tonos ascendentes), denegar (dos graves secos), proximidad (un tono discreto), objetivo (tres notas). 85–380 ms; WAV PCM mono 16-bit 22050Hz, pico −9.37 dBFS por archivo, ganancia adicional .6. Generador Python estándar y SHA-256, sin muestras ajenas. El importador Godot 4.7 puede comprimirlos por defecto; formato de fuente verificado aparte, no se altera preset.
## Comportamiento
UIFeedback Node + notice_view opcional; máximo 3 AudioStreamPlayer fijos, sin AudioServer global. Dedupe 1024/30s, reloj externo UI y timeout, contexto por cambio real (no spam de proximidad/objetivo). Señal de aviso textual + símbolo y tono, uno a la vez, sin capturar foco; reducción de movimiento real. Confirm/deny prioridad por encima de navegación; mute no borra información visual. No autoridad de equipamiento ni objetivos. Bind read-only al CombatAudio 001D real; cap compartido evaluado al llamar/advance (para techo estricto A reserva plazas en combate), fallback semántico de 001D si faltan dos cues. No tocar mixer global, menú de A ni mapas.
## Pruebas realizadas
Linux Godot 4.7.2 stable headless, GL Compatibility; proyecto aislado con catálogo, siete GLTF, CombatAudio y WAV 001D que corresponden byte a byte a #116. Comandos desde godot-prototype:
```sh
python tools/ui_feedback_view/verify_audio.py
godot --headless --editor --import --quit
godot --headless -s tests/ui_feedback_view/test_ui_feedback.gd
python tools/ui_feedback_view/check_missing.py
godot --headless -s tests/class_presentation/test_class_presentation.gd
godot --headless --resolution 960x540 res://scenes/qa/ui_feedback_demo.tscn --quit-after 3
godot --headless --resolution 1280x720 res://scenes/qa/ui_feedback_demo.tscn --quit-after 3
```
- 8/8 WAV originales regenerados exactos, verificados SHA256, cabecera PCM y pico.
- 1248/1248 checks Godot: import real WAV 8, dedup/cooldown, 100 polls idénticos sin repetición, reentrada, objetivo, revisión stale, prioridad, mute/motion, pool/ledger, cap compartido con instancia real CombatAudio sin mutation del peer, destrucción, señal y demo en dos viewports. Smoke real AudioStreamPlayer (confirm, playing y expiry); resto de secuencias usa simulación de playback explícita para evitar fuga dummy headless. **No prueba escucha**.
- Fallback fixture independiente sin cues nuevos (3/3) reproduce confirm y error originales, open ausente silencioso con aviso. Copia temporal, no renombrar recursos del proyecto.
- Regresión #121 240/240. Ambas demo resoluciones exit 0. No se probó render GPU, mando, mezcla física, percepción de avisos ni integración de paneles de A.
## Handoff
A integra después de 008D: respetar contrato UI_FEEDBACK_VIEW_API.md. Usar clase/prompt real; distinguir UI clock / gameplay clock, no duplicar recibos sonoros. Probar volumen máster+UI, saturación con 13 SFX + 3 UI (+ 4 loops), focus, posibilidad de desactivar feedback. Los sonidos sintéticos son piloto; ajustar mezcla/volúmenes según escucha manual y opinión Dexo. Rutas sólo asignadas a D, sin merge ni release.
