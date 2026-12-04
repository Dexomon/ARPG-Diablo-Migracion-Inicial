# GODOT-025B — Campaign journal view
Base exacta #76 3068e745fdf096d18341fe22c57bf512f84cde4b.
Diario CanvasLayer con controles reales, 5 actos/41 objetivos de 015B,
10 diálogos originales, 16 servicios de 017B. Datos derivados de catálogos,
snapshot de A sólo lectura, tarjetas bloqueado/activo/completado y progreso,
scroll, foco, cierre y navegación. Esquema carbón/bronce propio.
No inventar precios/diálogos ni otorgar recompensas. Los callbacks envían
intenciones de seguir/consultar/cerrar; dedup evita doble click de una misma
revisión, no sustituye autoridad. A gestiona teclas, gameplay, NPC y guardado.

Prueba Godot 4.7.2 Linux: `godot --headless --path godot-prototype --script tests/campaign_view/journal_smoke.gd`.
45/45 checks: CanvasLayer, medidas reales 960x540 y 1280x720 sin escalado,
5 actos, scroll, foco/cierre, señales reales Button/OptionButton, rechazos,
dedup, revisión nueva, datos adulterados, copia y no alteración de pausa.
Sin QA visual de dispositivo físico; el diario todavía no se monta en arena.
Ver CAMPAIGN_VIEW_API.md.
