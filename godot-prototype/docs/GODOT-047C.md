# GODOT-047C · Comercio de Edran

CORE-012/017 sobre #150. Contrato revisionado y menú de compra, venta y recompra con iconos originales, búsqueda, saldo, existencias, detalle, cancelación y confirmación. Ver contracts/MERCHANT_V2.md.

Desde godot-prototype ejecutar `godot --headless --script tests/merchant_view_v2/smoke.gd`. Godot 4.7.2: 42/42 verificaciones con stock de prueba identificado; tres resoluciones (960×540, 1280×720, 1920×1080), desplazamiento, coste, fondos, protección, repetición y vencimiento incluso después de seleccionar. Durante la prueba se corrigió el filtro vacío que ocultaba el catálogo inicial. Pendientes de A: aprobación del contrato, proveedor comercial real, gestión atómica de recibos y montaje. Presentación física pendiente.
