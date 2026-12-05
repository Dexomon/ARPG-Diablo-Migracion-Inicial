# OPEN_WORLD_CONTENT_API — GODOT-028B
Núcleo puro RefCounted en scripts/open_world_content. No cambia REGION_API.
`catalog.gd`: list_for_zone(zone_id:String)->Array[Dictionary],
get_site(id:String)->Dictionary. Zona técnica existente (35 no seguras);
[]/{} para desconocida. 12 sitios por campo y 8 por cada zona secundaria.
Site exacto: {id:String,zoneId:String,name:String,description:String,
minLevel:int,kind:String,tags:Array[String],source:String,gateId:String}.
ID site/{zoneId}/{slug}; slug estable. Kinds camp/shrine/watchtower/ruin/
shelter/entrance/secret/enclave. Tags biome, region.kind, kind.
Nombres/temas y descripciones originales candidatos, source proposal.
minLevel mínimo de banda técnica, no permiso de viaje. gateId "" en esta
revisión: los umbrales ornamentales NO son gates, no duplican los 86 pasos
de WORLD_API ni la señalización POI 020B. NPC/secret no instancia actor/cofre.
No canon ni rewards implícitos.

`planner.gd`: plan(layout:Dictionary,sites:Array[Dictionary])->Array[Dictionary]
retorna Placement exacto {siteId:String,x:int,y:int,sector:int}. También
plan_report(layout:Dictionary,sites:Array)->Dictionary o {} si inválido:
{version:"edran-sites-1",placements:Array[Dictionary],omitted:Array[String]}.
Layout v1 canónico validado por RegionValidator, 0..16 sitios, subconjunto
exacto del catálogo de zona, tipos estrictos, sin duplicados. Orden de
procesamiento canónico (no depende del orden de entrada). Resultados nuevos.
Filtra piso interior, radio Manhattan >=3 de entrance, gates, spawns, props
y otros sitios. Sector 0..8 (3x3, fila mayor, floor(3*y/height)*3+floor(3*x/width)).
Selección por menor ocupación de sector con candidatos, desempate rotativo,
RNG local desde seed XOR constante. Celdas no válidas no se reintentan sin
límite: se eliminan de buckets. Si falta espacio, reporta ID omitido y sigue.
No promete todos los sitios para toda semilla. Sin modificación de layout,
colisión, actores, eventos, recompensas o RNG global. Versionar este algoritmo
si se modifica (determinismo dentro de versión Godot probada).

A compone posición origin + Vector3((x+.5)*tile_size,0,(y+.5)*tile_size);
9m campo/6m secundario son su proyección actual, no valores del planner.
A debe comprobar miembros expandidos, decoraciones adicionales 024B,
visibilidad, terreno y proximidad reales antes de instanciar. No hay nueva
puerta ni zona segura. Evento futuro sólo si A confirma sitio/visita activos.
