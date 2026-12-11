# GODOT-020D — equipamiento visible candidato
Base #165. 348 comprobaciones de fuente V8 durante auditoría (7 glTF/12 perfiles, 15 modelos referenciados; sin motor). Reutiliza todos los recursos existentes, añade crest SVG y manifest de anclajes. 49 combinaciones clase/slot y 12 perfiles escritos. Montaje rígido de armas por anclajes auditados, tintes de casco/coraza/manos/botas sobre geometría baked y referencias GLB separadas, adornos anillo/amuleto/escudo ceremonial. No se declara vestimenta skinned, fitting ni clipping resueltos. El escudo no crea slot de Loot. Godot no disponible en PATH (comprobado), smoke y galería no ejecutados. No cambio de player/arena/inventario/guardado. 

Oracle publicado reejecutado sobre contenido remoto exacto en V8: 360/360 (auditoría inicial 348 checks, parcialmente solapada, no sumarlas como suites independientes). Triángulos de las fuentes glTF, sumando instancias de mallas estáticas; no GPU, no pose deformada:

| Clase | Base | Arma(s) añadida(s) | 4 referencias de armadura | Subtotal antes de ornamentos (incluye ramas ocultas) |
|---|---:|---:|---:|---:|
| guerrero | 2504 | 1408 | 4324 | 8236 |
| cazador | 2576 | 1498 | 4324 | 8398 |
| arcanista | 2600 | 1674 | 4324 | 8598 |
| paladín | 2756 | 1522 | 4324 | 8602 |
| asesino | 3016 | 560 | 4324 | 7900 |
| nigromante | 2936 | 1674 | 4324 | 8934 |
| monje | 2588 | 656 | 4324 | 7568 |

Las referencias de galería tienen coste adicional deliberado, no presupuesto del gameplay. Los tintes no añaden triángulos; las referencias pueden omitirse en futura integración A. No se certifica rig, clipping ni tiempo CPU.
