# GODOT-020B — Presentación del mundo
Base #69 5e6feb3dd03fa2c004e53cc4cf95b3c11cdd6602; feat/godot-020b-world-presentation.

## Auditoría de fuentes
- js/main.js BIO (406–412) define 5 nombres, bg/gr/ob/tint. rebuild3 (731) usa piso, niebla y paredes, variantes un para c/m/s. addOb (698) árbol boscoso, piedras y estalagmitas/cristales; addDoor geometría de pasos, addFurn mobiliario y banners. OB son obstáculos legacy, los props de Region actual son decorados no bloqueantes; EP son proyectiles (no decoración), no migrar daño/colisión ni VFX. No alterar ninguna geometría anterior.
- loadZone (527–541): campos con campamentos/puertas, cuevas/minas y casas/sótanos con cofres, ruinas, guarida con jefe; EVT (637) emboscada/cofre/altar/fuente/cristal/mercader/tesoro/jefe errante y genEvents aplica f/c/r/m. POI inventaría puntos de interés sin ubicación, eventos o botín real.
- docs/world/README.md, 01H-campana y catalogos/05-mapa-regiones-ciudades: REG/AS y territorio infernal son propuestas de geografía de Edran; no asignar esos IDs a los cinco biomas técnicos. No simular capital, puerto, regiones no existentes.
- js/models-v2/{geometry,catalog,creatures} y assets/models-v2/v3 son modelos originales de personajes/armas/creaturas, no biblioteca de escenas de bioma. Dimensiones de props candidatas (0.15–0.9 m), alias decor-*, no anunciar meshes ni audio disponibles; no fabricar assets externos. Las paletas reutilizan 20 colores BIO contrastados por oráculo Node, ambient usa tint como candidato. No reemplazar iluminación/niebla efectiva A.

## Contenido
5 estilos, 18 props exactos Region (3 por bioma + 3 compartidos), 151 POI en las 40 zonas World (incluye 86 referencias a gates dirigidos), 5 musicKey semánticas. A decide material, malla, presentación, colocación, audio y colisión. Sólo metadatos.
## Pruebas ejecutadas
Godot 4.7.2 Linux, Node 24.22.3:
```sh
node godot-prototype/tests/world_presentation_core/source_oracle.mjs
godot --headless --path godot-prototype --script tests/world_presentation_core/presentation_smoke.gd
```
En copia temporal: 1385/1385 checks, 5 BIO/20 colores por oráculo. Todas las 35 regiones y 40 zonas, referencias, tipos, dimensiones finitas, IDs, invalid queries, independencia de copias. Sin QA visual/GPU ni integración de escena.
