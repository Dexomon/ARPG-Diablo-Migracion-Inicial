# INTERIOR_KIT_API — GODOT-033B

`scripts/interior_kit/catalog.gd` RefCounted:
- `list_for_zone(zone_id:String)->Array[Dictionary]`: 67 plantillas para 40 zonas WORLD_API; [] desconocida. 10 tipos refuge, dwelling, inn, workshop, crypt, cave, mine, temple, camp, fortress. Tipos según kind técnico y servicios canónicos (i0/i1 taller decorativo, i2 posada/refugio, i3 templo); seguros paleta forest provisional.
- `make_room(zone_id:String,kind:String,width:int,height:int)->Dictionary`: {id:String ("room/{zoneId}/{kind}"),zoneId:String,kind:String,biome:String,width:int,height:int}. Anchura/altura 4..12 celdas inclusive, tipo compatible con zona. {} inválido. ID identifica plantilla, no habitación física única.
- `validate(room:Dictionary)->bool`: seis claves exactas y tipos estrictos, igualdad con make_room. Copias independientes.

`view.gd` Node3D:
- `build(room:Dictionary,tile_size:float,origin:Vector3)->bool`: room válido; tile finito 0.5..16, origin finito longitud <=100000. Origin local esquina superior izquierda en suelo; dimensiones físicas width*tile, height*tile. Invalidez atómica. Reemplaza únicamente hijos propios. Cuatro módulos laterales; ninguna malla ocupa franja central X ni Z de anchura 1 celda (cruce de cuatro entradas centradas). Cap 16 mallas, 2 luces sin sombra. Mallas ArrayMesh originales (extrusión de perfiles, loft de anillos, arco hueco, estantería de caras); materiales/mallas reutilizados por instancia. Sin superficies de suelo ni muros centrales. No colisión, interacciones, permisos, loot o generación de layout.
- `inspection()->Dictionary`: {room:Dictionary,origin:Vector3,tileSize:float,meshCount:int,lights:int,bounds:Array[AABB],triangles:int}; bounds locales respecto a origin; triángulos totales instanciados, no métrica GPU. Copia profunda, {} vacío.
- `clear()->void`: elimina sólo contenido propio inmediatamente.
A selecciona rectángulo real de piso previamente verificado y adapta origin, orientación, altura y tamaño a puerta/corredor/servicio/extras reales. Si acceso no centrado, no montar hasta comprobar huellas o elegir otra estancia. Este contrato no extrae habitaciones de layout y no altera interiores/dungeons congelados. assets/profiles internos no son API estable.
