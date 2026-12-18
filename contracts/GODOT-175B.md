# GODOT-175B · Rutas de ida y vuelta por nivel y geometría

En scripts/integration/world_v2_journey.gd después de access_snapshot, itinerary.gd compare(hub,target,seed,level,access,contexts) recibe accessible y regions confirmados. Compara el mínimo en saltos de World.route con ambos itinerarios de Travel.route y comprueba las puertas recíprocas mediante 171B. Ante un rechazo vuelve a comprobar el suelo sin los miembros. Devuelve optimal, outbound, return, legs, issues y travelAllowed falso. Los pasos vía piedra son diagnóstico geométrico.
