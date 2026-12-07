# GODOT-037A — UX contextual e interacciones directas (07/12/2026)
Base 036A (PR #113, 8e13a4f1f9d7dedbcbad6ba6b457583017f5d489).

Auditoría de referentes y backlog: [UX_REFERENTES_ARPG_2026-12-07](design/UX_REFERENTES_ARPG_2026-12-07.md).

- Inventario: búsqueda por etiqueta, orden original/rareza/nombre/tipo, clic derecho para equipar o desequipar; utiliza IDs exactos y autoridad existente. Orden y filtro no mutan los objetos. Escribir en campos de búsqueda ya no dispara atajos de otros menús.
- Ficha F1: cuatro métricas visibles (DPS básico estimado, vida, armadura, resistencia); detalles por pestañas. Conserva todos los 21 atributos evaluados y avisos de límites. XP y recurso en resumen.
- Atlas L: buscar nodos por nombre, disciplina o ID, selección y centrado, regresar a la raíz; ruta completa en tooltip, símbolos además del color. No se añadieron efectos que el núcleo todavía no aplica. Paragon P: progreso XP, puntos asignados y disponibles.
- Taller T: selectores de engarces existentes y afijos por nombre, índices canónicos internos. Sólo cotizaciones autorizadas; confirmación visible fija. Cubo C: coste/ganancia y confirmación explícita fija; cambia selección → invalida cotización. Las operaciones siguen delegadas a WorkshopAuthority. Se conserva confirmación por segundo clic en Cubo para compatibilidad.
- Diario J: muestra activos por defecto, historial completo opcional, avance de acto y diálogo/servicios prioritarios. La consulta no cambia el estado.
- Menús secundarios: botón de cierre fijo compartido. HUD: coste y recarga reales en tooltip de habilidad; aviso de recurso insuficiente visible. Sin cambios en balance, mapas o perfiles.
- Códice: revisión funcional satisfactoria; ya dispone de filtro, búsqueda, fichas y ocultación de identidades desconocidas, no se alteró.

## QA (Godot headless 4.7.2)
1187/1187 comprobaciones en 16 suites: CHARACTER_VIEWS 19, COLLECTION_VIEW 443, COMBAT_UI 24, ELITE_GAMEPLAY 79, ENCOUNTER_GAMEPLAY 36, CAMPAIGN_VIEW 45, PASSIVE_GAMEPLAY 44, REFUGE_EQUIPMENT 27, REGION_GAMEPLAY 45, SECONDARY_MENUS 157, AUDIOVISUAL_GAMEPLAY 48, SKILL_GAMEPLAY 94, START_MENU_SAVE 9, START_MENU 26, UX_ADMIN 49, UX_NAVIGATION 42. Suite UX_NAVIGATION prueba clic derecho real, campo enfocado, vista ordenada sin mutación, datos efectivos, búsqueda de nodo sin gasto, selectores reales y confirmaciones visibles a 1280×720/960×540. Cantidad de verificaciones de afijos puede variar por fixture de botín; última ejecución 42. Importación sin errores de script. Los tests de encabezado/confirmación y HUD ahora prueban el control/tooltip realmente presentado y no el texto de la versión anterior.

Ejecutar con entorno aislado y `--no-save`:
`godot --headless --path . --script tests/ui/ux_navigation_smoke.gd -- --no-save`.

Pendiente: prueba visual en monitor físico (no se ejecutó render interactivo); iconos individuales, favoritos protegidos, alijo funcional, accesibilidad/reasignación, señalización de mundo y actividades; B/D mantienen trabajo de mapas por separado. No se requiere migrar partidas.
