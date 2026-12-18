# GODOT-172B · Exclusiones de hitos sobre el paisaje regional

En scripts/landscapes_c/landscape.gd aplicar clearance.gd plan(raw,roads,shelves,reserved) tras Vistas.plan, pasando desde scripts/world/region_v2_view.gd el layout V2 original y reservas adicionales de Vector2i a ID. keep conserva celdas y caras admitidas. exclude se puede añadir a taken para recalcular. conflicts identifica hito, celda y causa. Verifica muro, frente transitable, separación y márgenes de entrada, puerta, piedra, guardián, sitios y caminos. Uso interno de QA, sin revelar sitios ni cambiar colisiones.
