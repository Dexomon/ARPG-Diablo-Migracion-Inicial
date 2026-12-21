# Visitas a pueblos

Arena crea un cartel a 3,25 m al este de la piedra de cada campo f0–f4. Si falta la piedra, usa la entrada. E a menos de 1,85 m, fuera del radio de la piedra, con camino seguro y sin canalización. El anexo local se crea bajo Arena fuera de la región. El campo queda oculto y desactivado, sin borrar enemigos ni recrear la visita. H o E en el cartel de salida vuelve a la posición guardada. Arena elimina la instancia al salir o desechar el mundo.

Village.build(zone, hero) usa exclusivamente las cinco claves de PLACES. contact devuelve -2 salida, -1 sin contacto o 0–2 vecino. Los tres habitantes estables por pueblo tienen metadato resident_id con village/índiceDeActo/índiceLocal, índices desde cero. line devuelve interlocutor y diálogo. Los demás son ambientación. No se escriben misiones, viajes ni guardados. Para revertir, retirar el enlace de Arena y el módulo.
