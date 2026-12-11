# GODOT-025D — piloto de rig
Base #171. 6 glTF reales, 3 clases, 16 articulaciones, cinco mallas skin por asset, seis clips. Reutiliza formas y materiales de la colección original, no copiar arte ajeno. Primera validación de escala falló antes de publicar; corregida escala de malla 1/16 y repetida conversión, 105128 checks de generación aprobados, cada asset regenerado idéntico. Pose matemática muestreada, no motor. 
| Clase | LOD0 triángulos | LOD1 triángulos | Vértices con dos pesos LOD0 |
|---|---:|---:|---:|
| guerrero | 2268 | 1604 | 984 |
| cazador | 2332 | 1648 | 948 |
| arcanista | 2312 | 1628 | 984 |
No Godot/Blender disponibles en PATH local. Smoke y galería escritos no ejecutados. La conversión no es rig artístico final, no mide deformación/clipping en GPU. Slots son piezas fuente separadas, no vestir GLB 013D. Run retime. A conserva integración y QA; C reservado.

Lectura independiente de los seis blobs glTF remotos: 89.782/89.782 verificaciones de bytes, accessor, skin/IBM, slots, pesos, joints, normales, posiciones, índices y tiempos. Script reproducible tests/presentation_v2/rigs/rig_oracle.mjs. No son pruebas independientes del importador ni del fitting; se registran separadas de 105.128 checks de generación (comparten invariantes). 
