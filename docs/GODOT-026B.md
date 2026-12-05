# GODOT-026B — Bestiary and collection view
Base #77 0cb79a42d6511f16aab59c8dbd042e389fef3e3b.
UI CanvasLayer carbón/bronce original, 153 fichas de 021B, seis categorías y
total; barra de progreso, búsqueda, filtro, selección y detalle, foco y cierre.
Datos conocidos exclusivamente por unlocked autoritativo y count válido,
no se deduce un descubrimiento por inspección de catálogo. Fichas desconocidas
son neutras, sin spoilers por búsqueda o arte. Soporta proyección parcial
conservadora y falla cerrado si faltan campos o hay tipos/IDs inválidos.

El SubViewport usa modelos originales ya exportados en 014B: 21 asociaciones
del catálogo de 79 (algunas comparten familia/modelo), 58 fallback explícito.
Carga dinámica de PackedScene sólo al seleccionar descubierta; no sustituye
por otro monstruo ni afirma arte para otras categorías. Preview aislado,
estático, sin animaciones/combate y liberado al cambiar/cerrar.

## Pruebas
Godot 4.7.2 headless, `godot --headless --path godot-prototype --script tests/collection_view/collection_smoke.gd`:
443/443, validación de todas las 153 entradas/79 criaturas, todos los filtros,
79 fichas ocultas sin spoilers, estado real construido con State.apply
y autoridad de prueba, 21 asociaciones cargadas/58 fallback, búsqueda,
parcial/inválido, copias, pausa y layout 960x540/1280x720. No QA de píxeles
ni Windows. No premia ni guarda. Ver COLLECTION_VIEW_API.
