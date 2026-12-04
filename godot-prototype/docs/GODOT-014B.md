# GODOT-014B — Catálogo de activos originales

Base #59: `2c3b50a21029a557ef73180219c3e9ba56d62472`. Rama feat/godot-014b-asset-catalog.

## Procedencia y límites

ARPG-008C1/008C2: js/models-v2/{catalog,creatures,geometry,animation,runtime}.mjs y assets/models-v2/{collection,creatures}.gltf. Los 15 CREATURE_MODELS (5 jefes, 8 variantes de familia, 2 Tharun) y 7 CLASS_MODELS se reexportan uno por uno con tools/models-v2/export.mjs original, sin arte externo ni dependencias. No se encontró archivo LICENSE en esta revisión; no se atribuye ni licencia de terceros ni licencia nueva. Colores/materiales geométricos originales, sin texturas externas; no hay luces/cámaras. El modelo v3 de Guerrero, texturas PBR, equipo modular, animaciones de run/hit de las clases v3 y arte final de otras especies quedan fuera de este catálogo. Los siete modelos de clase v2 sí existen y se probaron; no son siete diseños v3.

## Mediciones reales de importación (Godot 4.7.2)

AABB en pose base, ejes X/Y/Z y metros antes del yaw; incluye armas, alas y adornos. Triángulos por instancia, no mallas únicas. Clips de glTF son <id>/idle, /walk, /attack, /defeat y /hit (criaturas) o /dodge (clases); Godot importa cada uno reemplazando / por _. Para clase se quita class- del ID de clip; paladin sin tilde. Se comprobaron los 110 clips.

| Modelo | Bytes | Triángulos | X × Y × Z (m) |
|---|---:|---:|---|
| class-arcanista | 44955 | 2600 | 1.277 × 2.336 × 0.885 |
| class-asesino | 42443 | 3016 | 0.755 × 1.800 × 0.830 |
| class-cazador | 44710 | 2576 | 1.145 × 1.875 × 0.880 |
| class-guerrero | 47142 | 2504 | 0.928 × 1.889 × 1.389 |
| class-monje | 40533 | 2588 | 0.562 × 1.746 × 0.924 |
| class-nigromante | 46125 | 2936 | 1.613 × 2.120 × 0.924 |
| class-paladin | 47566 | 2756 | 0.957 × 1.908 × 1.235 |
| coloso-magma | 32193 | 1500 | 1.104 × 3.078 × 2.423 |
| dragon-ancestral | 45361 | 1908 | 4.652 × 2.537 × 4.962 |
| goblin-ash | 35048 | 1872 | 0.696 × 1.260 × 0.880 |
| goblin-forest | 40606 | 1788 | 0.566 × 1.294 × 0.857 |
| golem-abyss | 31161 | 1452 | 0.825 × 2.388 × 1.749 |
| golem-frost | 35808 | 1436 | 0.800 × 2.436 × 1.696 |
| matriarca-arana | 47862 | 1720 | 2.303 × 1.482 × 3.139 |
| rey-esqueleto | 47727 | 2584 | 1.500 × 2.892 × 1.557 |
| senor-vacio | 38158 | 1372 | 1.198 × 2.956 × 1.514 |
| skeleton-citadel | 38176 | 1992 | 1.040 × 2.077 × 1.083 |
| skeleton-crypt | 33147 | 1948 | 0.630 × 1.538 × 1.038 |
| spider-ash | 47715 | 1720 | 1.302 × 0.789 × 1.420 |
| spider-cave | 47455 | 1720 | 1.191 × 0.722 × 1.299 |
| tharun-civil | 40548 | 1860 | 3.053 × 7.113 × 3.328 |
| tharun-corona | 41065 | 2024 | 4.075 × 7.784 × 3.440 |

## Correspondencia del roster (79 IDs)

Resolución determinista por familia y bioma verificado en CreatureCatalog. Cinco jefes conservan ID de modelo homónimo; skeleton (5): citadel -> skeleton-citadel, otros -> skeleton-crypt. Goblin (5): ash -> goblin-ash, otros -> goblin-forest. Spider (5): ash -> spider-ash, otros -> spider-cave. Golem frost -> golem-frost; citadel sin variante exacta -> fallback. Los 21 registros asociados reutilizan mallas cuando no hay variante regional; no representan 21 artes individuales. Los restantes 58 (incluidos archerS, no tiene arco en el modelo skeleton) son placeholder. golem-abyss, tharun-civil y tharun-corona se exportan pero no se asignan a enemigos del roster existente. No modificar encounter_core.

## Reproducción

```sh
node godot-prototype/tools/asset_core/export.mjs
node godot-prototype/tools/asset_core/export.mjs --check
godot --headless --path godot-prototype --editor --import
godot --headless --path godot-prototype --script tests/asset_core/asset_smoke.gd
```

Comandos ejecutados con copia temporal del proyecto para la importación Godot, excluyendo caché. 2636 comprobaciones, 0 fallos: geometría, transforms finitos, materiales, 22 PackedScene, rutas, dimensiones, 110 clips reales, copias, fallbacks, 79 registros. No evaluación visual en PC/GPU, no montaje/escenas/UI; A decide incorporación posterior.
