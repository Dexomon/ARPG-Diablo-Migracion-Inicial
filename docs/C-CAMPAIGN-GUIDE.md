# Guía de campaña · ruta y amenazas

Base de A 156A.2, 5c2d2ed4. Cambio independiente de GODOT-114C. En el diario (J), desplegar **Consultar ruta** o **Consultar ruta y amenazas** en el objetivo activo. La descripción muestra la persona, el lugar, el jefe o las bajas pendientes. Se conserva el texto del Capitán y la acción de seguimiento.

La ruta se calcula por anchura sobre las puertas de WorldCatalog. Solo al abrir la ficha se consulta la región con region_population_snapshot. En ausencia de una región se muestra el itinerario desde el Refugio. En los objetivos de élite se pueden comparar zonas y se preselecciona la actual si sirve. El nivel mínimo se obtiene de RegionCatalog. La consulta no autoriza viajes, descubre terreno ni revela la posición de enemigos.

En el acto I se consultan los vigías de campaign_encounter_core. En los demás se consultan los perfiles de élite de CreatureCatalog. Una zona compatible no garantiza enemigos vivos. La ficha permite cambiar de especie, consultar daño físico y elemental, alcance, aviso, recuperación y una recomendación de esquiva. Los datos de ataque proceden de EncounterAttack.spec, incluido el ataque cercano de reserva para support-signal. Las referencias de fase y las recomendaciones son texto de ayuda que debe revisarse si cambian los patrones. No se escribe en el registro de campaña, los objetivos, el inventario ni la red.

## Pruebas desde godot-prototype

    python3 -B tests/integration_qa_v2/campaign_field_guide.py
    python3 -B tests/integration_qa_v2/contract_routes.py
    python3 -B tests/integration_qa_v2/instance_routes.py
    python3 -B tests/integration_qa_v2/obsidian_menus.py

Pasaron las primeras tres comprobaciones. El modelo de referencia cubre 1.600 pares de origen y destino en 40 zonas, 35 listas regionales, 22 familias, 15 nombres de vigías y cinco guardianes. Es una referencia independiente para cotejar con el motor. Las otras dos comprobaciones cubren rutas de contratos y salas.

La comprobación histórica obsidian_menus.py falla en la línea 67 por front_menu/cover. Se reprodujo en una extracción limpia de 5c2d2ed4. La portada importa ui/obsidian/menu.gd que ya importa ui/obsidian/skin.gd. No se cambió la portada ni se debilitó la prueba.

## Pendiente con A en el montaje de PC

    godot --headless --path . --script res://tests/integration_qa_v2/campaign_field_guide.gd
    godot --headless --path . --script res://tests/campaign_view/journal_smoke.gd
    godot --headless --path . --script res://tests/campaign_core/guidance_smoke.gd

El primer script recorre las 41 etapas y comprueba las puertas en Godot. Pendiente ejecutar los tres, probar a 960×540 y 1280×720, navegar por teclado y mando y abrir el diario durante una visita. Comprobar que cambiar zona o enemigo en la guía no viaja, no cambia el objetivo rastreado y no altera las bajas. Verificar el salto desde el Refugio y las indicaciones de los cinco guardianes. No se ejecutó Godot en Cloud.
