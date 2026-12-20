# 154B · Evidencia de inspección

`res://scripts/world_v2/secret_discovery_evidence/discovery.gd` expone `regional(m, ctx, visit, inspection)` para el plano regional original sin decorar y `dungeon(candidate, ctx, visit, inspection)` para la base 090B de una variante. Parámetros y resultados Dictionary. Devuelve {} si falla algún requisito.

A proporciona los cuatro argumentos desde el mapa activo, el personaje y su registro de interacciones confirmadas. No aceptar recibos construidos por la interfaz. Este módulo no autentica recibos ni decide si el jugador estaba cerca. El identificador de mapa debe cambiar al sustituir la instancia. No reutilizar la visita de otra partida.

- ctx contiene characterId, visitId, mapId, scope (region o dungeon), locationId (zona o variantId), seed, level y difficultyIndex. Estos tres últimos son enteros.
- visit repite esos ocho campos y añade receiptId y confirmed verdadero. Confirma el acceso a ese mapa en la visita actual.
- inspection repite los campos de visit con un receiptId distinto y agrega visitReceiptId, idéntico al de la visita, y targetId. El objetivo regional es el siteId secreto del mapa. En la mazmorra se usa clue/ seguido del variantId para identificar la interacción de pista.
- La respuesta edran-secret-inspection-1 contiene scope, locationId, targetId, clue y banderas de control. Nunca expone la ruta o las coordenadas ni autoriza desplazamiento, entrega o apertura. Repetir una lectura no consume una llave. No usar el resultado como comprobante de recompensa.

Se valida la geometría con el generador de cada acto. En mazmorras se usa exclusivamente la pista de 112B y se deja discoveryConfirmed en falso. El registro persistente y las interacciones físicas siguen bajo la autoridad de A.
