# GODOT-027D — presentación de servicios y botín
Base #177 exacta. Cinco establecimientos candidatos, 12 SVG originales (stash +5 estados +6 rareza), 17 bases canónicas y 5 rarezas/3 calidades. Reutiliza herrero/mercader #165, amplía accesorios y agrega joyero, cofre visual, tablón. Cofre no crea un servicio ni activa alijo; A conserva autoridad. Pool fijo de 64, 3 presets y accesibilidad por forma/texto/alto contraste. No sonido/partículas/loot/HUD/acción nueva. 552 checks del catálogo V8. Smokes y galería escritos no ejecutados por ausencia de Godot, pendiente import y visual/GPU. 

Oracle remoto: regeneración exacta 552/552 (repetición no sumar), 4758 comprobaciones de referencia de DTO/plan (17×5×3×6 combinaciones de entradas, 125 casos servicio/bioma/estado, errores, pool 512), 36 comprobaciones de formato básico de 12 SVG. Fallo inicial de fixture: múltiples focos no garantizan que un ID arbitrario entre en el cap. Corregida premisa, casos separados para un foco y para múltiples. No prueba GDScript ni render.
| Preset | Visibles | Omitidos | Recogidos |
|---|---:|---:|---:|
| low | 16 | 465 | 31 |
| standard | 32 | 449 | 31 |
| high | 64 | 417 | 31 |
512 entradas sintéticas, no 512 pickups reales. Script tests/presentation_v2/loot_services/presentation_oracle.mjs. No repetir ni agregar sonido por hover.
