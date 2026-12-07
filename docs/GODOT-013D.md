# GODOT-013D — Grimorio y primeras habilidades legacy
Base #61, C #62–63/#65–66, B #64/#67–69. Modelos originales v2: siete clases y quince modelos de criatura; veintiuna asociaciones de 79. Guerrero mantiene GLB v3; sin recurso asociado se conserva fallback. Núcleos recibidos de C (skills, efectos, estadística, Renacer) y B (campaña, interiores, endgame) no equivalen a integración.

## Jugable
K abre grimorio modal y pausa mundo; 1–6 lanzan habilidades equipadas, F ataque, Q poción. Seleccioná ranura, habilidad y runa; cambios sólo en Refugio con identidad/nivel/revisión validados. Hay 20 opciones/clase, 5 runas/skill; seis slots inic. sin duplicados y bloqueo por nivel. Se informa coste/recarga real y ejecución pendiente. Recargas por skill ID, no posición. El ataque normal y daño recibido no se interrumpen. Perfil payload v3 persiste barra y runas, lee v1/v2 conservando autoridades y slot anterior. No downgrade.

Runtime piloto: 23 skills base, 18 variantes de runas, siete primeras habilidades disponibles a nivel 1. Tipos área, dash colisionable, proyectil/fan, curación y escudo; objetivo cercano o rumbo, proyectil físico con raycast y límite 64 simultáneos; perforación con exclusión de actor; escudo 30% vida máxima, Fantasma suma duración, Expansivo amplía radio/coste, Rápida cooldown. Unidades de espacio piloto 32 px/m, 360 px/s, vida máximo 1,2 s; slow 2,5 s y factor 0,4 provisionales. Se usa coeficiente legacy dentro del cálculo de Balance 2.0 de ataque; no afirmar paridad del daño/res/regen legacy, efectos adicionales o afijos específicos. No cobrar recursos ni iniciar cooldown al intentar variante pendiente; no equipar una variante no ejecutada. Faltan zonas/buffs, canales, cargas, invocaciones, elementos/procs y efectos particulares. No activar etiquetas por nombre: Escudo Reflectante usa comportamiento de escudo del legacy; no se inventa reflexión.

## Validación
Godot 4.7.2 Linux headless con núcleo ensamblado: 94/94 skill_gameplay_smoke, 36/36 encounter_gameplay, 44/44 passive_gameplay, 139/139 class_selection, 27/27 calibrated_combat. Pools/quotes/efectos/renacer/estadísticas C: cero fallos en cuatro suites. B: 2636/2636 assets, 663/663 campaña, 2131/2131 interiores, 372/372 endgame. Más regresiones: perfiles 24/24, cambio clase 8/8, UI combate 24/24, mazmorra 46/46, mazmorra desechable 5/5, equipo refugio 28/28, mundo 35/35 y recorrido 159/159, loot 38/38, Paragon 15/15, Resonancia 46/46, Taller 39/39, inicio 26/26. Loot y Taller ejecutados con --training --loot2 --no-save --require-loot; tests de cambio/mazmorra desechable/inicio con --no-save. Datos de prueba aislados. Sin aceptación visual Windows/GPU o victoria natural.

Ver ARPG_DESIGN_AUDIT.md y LEGACY_MIGRATION_MATRIX.md. Siguiente A: adaptadores de skills mediante contrato C, luego campaña/actividades. No publicar los núcleos como sistemas jugables.

---

# GODOT-013D — armaduras originales y banco de equipo
Padre exacto GODOT-012D #134 a2c0645988e3ac91eb3573382e090155c80444e8, árbol 9f43a62844f049b11b744e6b0ccc125a3a1a4c13. Base común #127, referencia 039A #123 y catálogo Loot real de 040A 118acc7e3297dbc3b3445912e39a725c868490f5. Rama feat/godot-013d-equipment-preview; PR independiente a feat/godot-012d-equipment-models. Sólo rutas exclusivas D; las 11 armas GLB/PNG de #134 se mantienen byte por byte.
## Entrega
Cuatro GLB originales de fantasía, con materiales propios y 4 PNG de la geometría real (240x240, software z-buffer), generador stdlib extendido, manifest de hashes/procedencia, adaptador y escena QA. Bases exactas casco (660 tris, 6 materiales), pecho/Coraza (944, 5), guantes par (1248, 6), botas par (1472, 6): 4324 tris en total. AABB, orientación y pivote de presentación reproducibles. No se crean anillo/amuleto: a escala de clase no se distinguen de forma fiable, texto explícito. No variantes por roll ni falsa transfiguración.
- Banco QA con personaje completo, selector clase/ranura/base, cambio y quitar vista, giro manual, idle real y movimiento reducido. Pieza independiente, miniatura y estado visible. Datos de ejemplo marcados; no gameplay, inventario o guardados.
- Montaje 14 de 16 pares clase/arma del catálogo real, copia aislada con pivotes existentes exactos. Guerrero R handR/weapon-mandoble; Cazador L handL/weapon-arco; Arcanista R handR/weapon-baculo; Paladín R handR/weapon-maza; Asesino handR/weapon-garras y handL/weapon-garras2; Nigromante R handR/weapon-guadana; Monje handR/weapon-nudillos y handL/weapon-nudillos2. Los sufijos 2 provienen del import real de nombres hermanos repetidos. Verificados en Godot, la daga del Cazador/Asesino queda en referencia por falta de agarre auditado. Mantener/modelar referencia no implica ajuste visual perfecto.
- Las cuatro armaduras quedan como referencia separada porque las colecciones actuales son rígidas (sin skin); armadura baked permanece. Ausencia de clase, pivote o GLB tiene fallback explícito; no inventar modelo. Para armadura vestible se requieren rig aprobado, skinned mesh en Blender, weights/fit por clase, ocultar segmentos baked, validar animaciones y clipping. A conecta tras revisar contrato v1.1; no se toca player, lobby, catálogo, balance ni distribución.
## Pruebas ejecutadas
Godot 4.7.2 Linux headless, copia aislada con recursos #127/#134, `loot/catalog.gd` 040A blob 7f15a29715a6653158b2226aad18892f1d943f48 y project.godot mínimo local NO incluido. Importaciones sin errores.
```sh
python tools/equipment_presentation/generate_models.py --group armor
python tools/equipment_presentation/verify_models.py weapons armor
godot --headless --editor --import --quit
godot --headless -s tests/equipment_presentation/test_equipment_preview.gd
godot --headless -s tests/equipment_presentation/test_weapons.gd
godot --headless -s tests/class_presentation/test_class_presentation.gd
# repetir para ambas escenas, resoluciones 960x540, 1280x720, 1920x1080:
godot --headless --resolution 960x540 --quit-after 20 res://scenes/qa/equipment_presentation_character.tscn
```
- 722/722 adaptador y demo: IDs/clases reales (17), materialCount, hashes y bounds importados, 16 pares de clase/arma, giro y seguimiento de pivote durante idle seek, 2 pares a ambas manos, referencia armaduras, texto de accesorios, idempotencia, copia independiente (sin mutar PackedScene), revisión stale/invalid, pivote perdido simulado sólo en copia QA, cap/clear/teardown, acciones de UI y encuadre de botones en tres tamaños.
- 331/331 regresión armas, 240/240 regresión presentación de clase; 121/121 + 44/44 reproducibilidad GLB/PNG, respectivamente. 6 ejecuciones de escenas headless exit 0.
- Fallback 7/7 armas + 18/18 equipo: copia descartable sin arco.glb, casco.glb y class-monje.gltf, sin .godot ni .import previos; reimportar y ejecutar `test_missing_weapon.gd` y `test_missing_preview.gd`. Caso modelo ausente preserva ficha; personaje ausente retrato + pieza separada. No borrar recursos del proyecto real.
- Total 1483/1483 comprobaciones. Medición puntual CPU headless configuración + 3 frames + inspección por par: 6.419–21.904 ms (incluye frames de espera; no benchmark de FPS); memoria estática de proceso al finalizar 28.41 MB. QA imprime métricas por par. Las composiciones PNG se revisaron offline, no captura Godot/GPU. Sin pantalla/renderer físico compatible ni prueba Windows real; montaje y clipping visual deben revisarse durante playtest.
