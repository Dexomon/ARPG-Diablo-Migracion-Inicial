# 155B · Evaluación de las criptas selladas

Módulo `res://scripts/world_v2/sealed_crypt_acceptance/threshold.gd`. Reutiliza los cinco registros de sealed_crypts, las pistas de 154B y las variantes de 152B. Solo ofrece información a A. No cambia permisos, inventario, economía ni viajes.

- `assess(m, ctx, visit, inspection, facts, reserved = [])` recibe los cuatro primeros diccionarios de 154B en ámbito regional. reserved es un Array de puntos ya ocupados según el contrato del candidato regional. facts incluye characterId, visitId, mapId, accessibleZones, discoveredSiteIds (solo secretos), entryEligible y guardian.
- guardian registra characterId, zoneId, creatureId, receiptId y defeated. Es la baja del guardián de campaña, que puede haberse producido en otra visita. Su comprobante debe pertenecer al mismo personaje y ser distinto de la visita y de la inspección. Las tres evidencias deben venir de registros confiables de A.
- `assess_live(base, active, ctx, visit, inspection, facts, reserved = [])` admite el aumento de población de A. Entregar el plano canónico previo al aumento y, por separado, el activo. Solo pueden diferir packs y metrics. No autentica el contenido del grupo. Nunca pasar el mismo objeto modificado como plano original.

El Dictionary de salida tiene version, state, text, requirementsMet y banderas de control. unknown omite el texto si la evidencia no corresponde al lugar. sealed describe el sello tras una inspección válida si faltan requisitos. blocked indica que la ruta regional o la mazmorra de ida y vuelta no se pudo comprobar. review agrega id, title, variantId y returnZone. Solo en review se cumple requirementsMet. En todos los casos travelAllowed y runtimeEnabled siguen en falso. Ninguno de estos resultados es una autorización o un recibo. No revelar coordenadas ni crear llaves.

La validación regenera planos y calcula rutas. Ejecutarla al revisar el umbral, nunca por fotograma. Cualquier integración jugable posterior debe contemplar un retorno de emergencia independiente del estado de la entrada.
