# 147B · Geometría del acto I

C, sobre la base B146 fff4e6e8. Módulo puro res://scripts/world_v2/dungeon_layout_act1/forest.gd. Mantener la estructura de directorios de B al probar en una copia aislada.

- `generate(id: String, seed: int, level: int, difficulty: int) -> Dictionary` admite dungeon-variant/0/crypt, dungeon-variant/0/ruins, dungeon-variant/0/caverns. Semilla uint32, nivel entre el mínimo canónico y 70, dificultad 0–3. Devuelve {} si no existe alternativa segura. La versión edran-forest-recesses-1 contiene variantId, base (090B intacto), layout propio, branches, floorCount y runtimeEnabled falso. Cada rama identifica roomId, mouth y cells con coordenadas enteras x,y. Solo se abren muros interiores con una única boca hacia suelo existente.
- `validate(candidate: Dictionary) -> bool` regenera y exige igualdad estructural. El contexto de acceso del personaje sigue siendo externo. No otorgar descubrimientos ni premios a partir de esta geometría.
- `preview_or_fallback(candidate: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary` usa el contexto del llamador para regenerar. Si coincide, entrega la nueva geometría de previsualización. Si falta o se adulteró, devuelve la generación canónica de la actividad. Un contexto inválido devuelve {}. Verificar siempre el campo version.
- Enviar exclusivamente base a 091B y 092B. Conservar entrada y autorización de 089B. DungeonRun y su validador reciben solamente V1. La activación de nuevas visitas y persistencia requiere revisión de A y el manifiesto 152B. No sustituir una visita activa.
