# Linajes civiles · contrato de integración

Base de este diferencial, GODOT-141A.2 en 83a3ae8f (#547). Preservar el foco diferido de A en Dialogue y sus ajustes de locomoción. Integrar en conjunto los siguientes recursos bajo res://.

- assets/edran_lineages_c/kin.glb. Importar antes de los scripts dependientes. Los nombres de malla son sensibles a mayúsculas. Requiere el mismo mapa UV de dieciséis tintes de wardrobe.glb.
- scripts/integration_c/encargo_lineages.gd. LOOKS y NOTES comparten 18 claves de presentación. CAST por zona contiene tres claves en orden de diálogo y un arreglo de transeúntes. local_key(zone, speaker, ordinal) requiere una zona de PLACES y un índice de 0 a 2 o negativo para transeúntes. La selección es determinista. Las claves RAZ de la biblia quedan en documentación.
- scripts/integration_c/encargo_citizen.gd. Hereda de scripts/towns_c/citizen.gd, reutiliza la paleta, los pivotes, los estados y los gestos. dress_local(outfit, key, variation) se llama una vez por instancia con un perfil válido de Roster y una clave de LOOKS. Las mallas son de sólo lectura y se comparten. Las tintas, posturas y metadatos pertenecen a cada actor. No registrar estos actores como enemigos.
- scripts/integration_c/encargo_settlements.gd y encargo_villages.gd. Se conservan zoneId, posiciones de entrada y resident_id. Village.line devuelve un arreglo nuevo con nombre, diálogo, nombre colectivo del linaje y nota. Dialogue.prepare sigue aceptando las dos primeras entradas. Desplegar la nota no dispara acciones de campaña.

Mantener también tests/integration_qa_v2/encargo_lineages.gd, encargo_lineages.py y la actualización de encargo_villages.py. Los scripts de generación, lámina y documentación son de desarrollo. El juego no necesita Blender ni Python. Para revertir, retirar este diferencial completo sobre #547. No hay migración de perfiles.
