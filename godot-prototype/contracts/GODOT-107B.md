# GODOT-107B · Rutas internas de los cinco pueblos

`navigation.gd.project(hub,seed,approved,protected=[],arrival_gate="")` proyecta para `scripts/expeditions_c/hub_directory.gd` los servicios admitidos por A, ambas puertas, entrada y piedra. 094B fija las huellas. El árbol de búsqueda en anchura de 171B excluye celdas ocupadas y reconstruye rutas mínimas. Un origen o destino inaccesible descarta el plan. A mantiene el control de interacción y viaje.
