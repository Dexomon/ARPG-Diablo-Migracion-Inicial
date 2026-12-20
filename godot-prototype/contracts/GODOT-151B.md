# 151B · Abismo

`res://scripts/world_v2/dungeon_layout_act5/abyss.gd` conserva las tres firmas y garantías de [148B](GODOT-148B.md) para `dungeon-variant/4/{crypt,ruins,caverns}`. Versión edran-abyss-galleries-1.

bossChamber contiene roomId, gates (pares outside e inside de celdas contiguas transitables), entry (última entrada al recinto antes del guardián), approach (desde inside hasta el jefe) y toExit (desde el jefe hasta la salida). El campo returnPath del candidato invierte la visita entera. Comprobar que la cuadrícula 3×3 centrada en el guardián está en la sala no autoriza generar más enemigos ni implica que la salida esté desbloqueada. No se crea un segundo jefe. El acceso, los permisos y la navegación real siguen en V1.
