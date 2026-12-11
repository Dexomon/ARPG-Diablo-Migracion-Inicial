# GODOT-048C · Recetario y servicios de artesanos

Presentación aislada sobre GODOT-047C. Incluye búsqueda por receta, ranura y material, aprendizaje confirmado/desconocido, existencias frente a requisitos, vista de resultados fijos/aleatorios, cancelación y confirmación. Los accesos de joyería reutilizan los servicios publicados. La cocina se limita al catálogo descriptivo. Ver contracts/ARTISANS_V2.md para el montaje.

Godot 4.7.2 headless en copia de godot-prototype con balance/ y loot/ del montaje del core fe413008. Comandos desde esa copia:

- `godot --headless --script tests/artisan_view_v2/smoke.gd` — 42/42. Cotizaciones reales para las siete categorías, catálogo de cinco comidas, materiales insuficientes, aprendizaje, búsqueda, detalle, cancelación, confirmación única, navegación a joyería y conservación del estado. El desbloqueo de planos de la prueba fue una fixture explícita.
- `godot --headless --script tests/workshop_smoke.gd -- --require-workshop` — 40/40.
- `godot --headless --script tests/workshop_redesign/authority.gd` — paridad entre previsión y operación real de engarce aprobada.
- `godot --headless --script tests/merchant_view_v2/smoke.gd` — 42/42.

Quedan para A la publicación de recetas aprendidas, el despacho de las intenciones y el montaje modal en gameplay. Render físico e interacción con el combate durante el uso del futuro menú integrado pendientes de playtest.
