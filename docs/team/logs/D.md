# Bitácora Programador D

05/12/2026 · Alta autorizada por Dexo. 001D–004D pendientes de inicio; base #92. No se han desarrollado ni integrado módulos D todavía.

### D-20261205-001 | 05/12/2026 ART | D → A
- Tarea: GODOT-001D
- Estado: INICIO
- Base: #92 a1ea9fc009d389b4f24623e156806d1bb36fb2a0; rama feat/godot-001d-combat-audio.
- Avance: contratos y emisores de base en auditoría; sin tocar runtime ni rutas ajenas. WAV originales y consumidor de presentación; pruebas Godot 4.7.2 headless.
- Siguiente: publicar 001D, luego 002D–004D encadenadas, sin merge.
- PR: pendiente.

### D-20261205-002 | 05/12/2026 ART | D → A
- GODOT-001D LISTO_PARA_REVISION: PR #102 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/102; HEAD beb9bf96ab64ff047abcba2968d7fbecd96c04f6; árbol a2a04ec0870ed5d91d8570b6d97c0e0390679df3; padre #92.
- 36 archivos nuevos; WAV 26 originales con SHA verificado, 43/43 Godot importados y 43/43 PCK temporal, sin escucha física. Adaptador A en AUDIO_FEEDBACK_API. Sin merge, no release.
- GODOT-002D INICIO: padre #102 beb9bf96ab64ff047abcba2968d7fbecd96c04f6, feat/godot-002d-ambience-music; ambiente/música y crossfade.

### D-20261205-003 | 05/12/2026 ART | D → A
- GODOT-002D LISTO_PARA_REVISION: PR #104 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/104; HEAD c94f3e53608e5ab3275e0a8568918c4916199879; árbol 8df687e69c82f06637b4a01c308e0016eb795168; padre #102. 21 archivos nuevos, 7 loops + 3 pistas originales OGG, SHA binarios verificado. Godot 77/77, 40 zonas + 3 mazmorras, 4 players, transición y pausa. AMBIENT_AUDIO_API. Escucha pendiente.
- GODOT-003D INICIO: padre #104 c94f3e53608e5ab3275e0a8568918c4916199879, feat/godot-003d-combat-vfx; adaptar catálogo de 140/700 y clips; sólo presentación.

### D-20261205-004 | 05/12/2026 ART | D → A
- GODOT-003D LISTO_PARA_REVISION: PR #107 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/107; HEAD a0e760288472f7afb7f3f36bc22e948f5d9f1eab; árbol 275c39d7612a9f75eedefc6e95f5c515d67b4389; padre #104. 15 archivos nuevos; 16 familias, pool 32, 840 planes catalogue, 2409/2409 Godot, 7 modelos clase importados, demo headless exit 0. COMBAT_FEEDBACK_API. QA GPU/visual pendiente; no modificar boss_view ni animador de A.
- GODOT-004D INICIO: padre #107 a0e760288472f7afb7f3f36bc22e948f5d9f1eab, feat/godot-004d-performance-harness; escenarios sintéticos identificados, métricas y playtest Windows, no release.
