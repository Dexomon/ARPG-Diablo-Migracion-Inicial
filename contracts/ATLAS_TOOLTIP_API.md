# Ficha de nodo · 046C

Instanciar scenes/atlas_tooltips/atlas_tooltip.tscn (PanelContainer). configure(passiveAuthority) guarda el catálogo de la sesión. Al cambiar de personaje volver a configurar. show_node(id) presenta los datos al seleccionar, enfocar o señalar un nodo; devolverá false y ocultará la ficha si el ID es desconocido. Al emitir changed la autoridad, la integración debe volver a presentar el ID seleccionado.

Para un visor propio, node_details.gd expone configure(authority) y describe(id) → {id, revision, label, section, status, cost, requirement, route, effects} o {}. La ficha toma asignación y coste de ruta de snapshot/quote. Los requisitos de una maestría condicionan la elección de opción. El coste individual y el de la ruta se muestran por separado.

Los valores propuestos proceden de passive_design_core y se etiquetan como inactivos incluso tras asignar el nodo. Los ratios se muestran en porcentaje; los ataques por segundo, puntos y huecos conservan sus unidades. En esta base no existe una lista autorizada de modificadores efectivos de combate para estos nodos. Cuando A los active deberá proporcionar su procedencia por nodo y actualizar esta distinción antes de conectar la ficha.
