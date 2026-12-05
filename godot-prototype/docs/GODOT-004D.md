# GODOT-004D · harness audiovisual y guía de aceptación
Padre #107. Diagnóstico independiente, no integra A, no escribe perfiles ni telemetría externa. No modifica opciones. Repetir desde godot-prototype:
```
godot --headless --editor --import --quit
godot --headless -s tests/feedback_qa/test_metrics.gd
godot --headless -s tools/feedback_qa/benchmark.gd
```
CSV/JSON locales en user://feedback_qa/edran-feedback-benchmark.*. No publicar build. Se distingue frame real de trabajo CPU de fixture; 60 warmup, 180 pasos medidos por escenario a 16 ms de simulación, seed 20261205; pre/post limpieza, incluye espera deliberada de 150 ms de audio. 660/660 assertions. Benchmark completo 540 filas, caps y teardown aprobados (nodos vuelven a 1). Entorno aislado Linux 13, AMD EPYC 9V74, 9 procesadores lógicos asignados, Godot 4.7.2 stable gl_compatibility, headless 0×0, GPU/VRAM/draw calls no medidos, max_fps 0. No simula colisiones, navegación, enemigos reales, guardado o toda arena. Medidas segunda ejecución con métricas ampliadas:
| Actores sintéticos | Frame ms med/p95/p99 | Trabajo CPU ms med/p95/p99 | Pico memoria estática bytes | Pico nodos | Carga ms | Limpieza ms (incluye espera 150) |
|---:|---|---|---:|---:|---:|---:|
|20|6.903/7.053/7.449|0.361/0.502/1.853|33554633|144|6.654|151.413|
|50|6.906/7.101/7.155|0.370/0.609/1.746|33982833|174|5.101|151.320|
|100|6.901/7.091/7.156|0.396/0.594/1.765|34262221|224|5.151|151.381|
Máximo de 16 voces de combate, 4 slots ambientales/música activos, 22 efectos simultáneos (<24 cap default), pool 96 nodos, cero partículas GPU y luces VFX. No extrapolar FPS; los intervalos incluyen espera de motor y no render físico. Carga de fixture no es carga completa de zona. Picos de trabajo ~2.5 ms coinciden potencialmente con cargas/cambios de recurso, no se atribuye causalidad sin profiler por función.
## Próxima validación Windows 1080p
PC física de referencia debe identificarse al empezar: CPU, GPU/modelo y VRAM, RAM, versión Windows/controlador, Godot, renderer, resolución real, preset, refresco, cap/VSync, fuente de energía. Aún no tenemos esos datos, no se certifica ninguna máquina. Ejecutar PowerShell desde godot-prototype (tras importación, mismo commit y GPU real):
```powershell
& "C:\Path\Godot.exe" --resolution 1920x1080 -s tools/feedback_qa/benchmark.gd
```
Ejecutar 3 veces con VSync/configuración registrada y conservar CSV/JSON por corrida; para medir coste máximo usar también VSync off y sin cap en una corrida distinta. Anotar temperatura, apps abiertas, y preset. Objetivo provisional 60 FPS sostenidos a 1080p en PC de prueba que se identifique (16.67 ms/frame), p95 <=16.67 ms en trayectoria representativa, p99 <=33.33 ms, sin pausas perceptibles al entrar en región. No umbral automático en CI; usar depurador Monitors/Profiler y comparar #92 vs integración de A.
## Playtest 35–40 min (A integra primero)
| Minutos | Recorrido y aceptación |
|---|---|
|0–5|Inicio/crear personaje, pausa, opciones. Leer HUD, controlar con WASD/ratón/teclas vigentes, confirmar mapeo y foco; probar master/mute y distintas escalas.|
|5–12|Refugio, NPC/diario, puerta/región y recorrido por hito. Ambiente cambia sin cortes bruscos, música no reinicia por frame; cámara sin saltos y navegación libre.|
|12–22|Combate normal en grupos, atacar/esquivar/guardar y lanzar skills de forma fluida. Comparar proyectil/melee/área, golpes y críticos; UI y loot se distinguen sin depender sólo del color. Registrar cooldown, eventos duplicados, oversaturation, latencia perceptiva.|
|22–30|Mazmorra/élites/jefe (si desbloqueado por A); aviso audible y por forma/texto antes del golpe, ventanas selectivas, no detención masiva de normales. Probar cambios rápidos de contexto y volúmenes, recuperación de guardia. Si objetivo élites sigue bloqueado, marcar NO PROBADO; no simular.|
|30–35/40|Botín común/raros/legendario si obtenido, inventario y mejoras, regreso, pausa/salida y recarga bajo autoridad A. Alternar reducción de movimiento/destellos, silencios y foco. Revisar que música/efectos no sobrevivan al cambio de sesión.|
Registrar para cada fila fecha, build SHA, hardware, pasos, esperado/observado, reproducibilidad, severidad, screenshot/video local opcional. Checklist: [ ] sin pérdida de input ni crash [ ] audio no enmascara avisos [ ] elementos reconocibles sin color [ ] no clipping perceptible [ ] accesibilidad respeta pausa/mute [ ] límites durante multitudes [ ] no fugas de nodos [ ] carga/transiciones aceptables [ ] recompensas/guardado intactos [ ] métricas GPU y frame p95/p99 del recorrido real [ ] observación humana. A decidir ajustes y aceptación.
## Recomendaciones A/B (no cambios)
P0 mezclar master común y limiter con headroom para 16 SFX +4 loops; verificar picos y prioritización perceptual. Precalentar los cues más frecuentes al entrar, no bloquear frame de golpe. Conectar IDs de eventos confirmados y congelar reloj en pausa; en viaje clear y no reutilizar ID en la misma visita. Efectos rayos/proyectiles visuales siguen eventos reales, no son autoridad. Preservar telegraph B en todos los presets.
Propuesta de calidad: Bajo 12 voces/12 VFX, Medio 16/24, Alto 16/32 (sólo tras medición); reducción de movimiento/destellos independiente, sin sacrificar avisos. Comparar coste de Label3D, transparencias y sombras de escena, agrupar decoración con MultiMesh y plan sectores B, no quitar modelos ni colisiones por rendimiento. Faltan pruebas de GPU, Windows, control/mando, escucha y playtest humano. No reclamar rendimiento de juego completo.
