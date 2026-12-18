# GODOT-126B · Densidad regional por suelo y distancia caminable

`density.gd.compare(zone,seed,level,difficulty)` mide generación regional anterior y V2 de B. Cuenta ocupantes lógicos por mil celdas transitables y a cuatro pasos o menos de la ruta por cien pasos. Elige el primer destino común ordenado. Si los grafos difieren, muestra destinos por separado y marca `paired=false`. Sin sumar eventos o inferir rendimiento físico.
