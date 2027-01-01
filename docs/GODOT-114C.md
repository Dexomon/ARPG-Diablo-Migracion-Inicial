# GODOT-114C · Roles en grupos de campaña

Base 156A.2, fuente 5c2d2ed4. Cambio de movimiento para los miembros regionales con ID /roam/. Se conservan las posiciones de RegionPopulation, el aviso de grupo de Arena y la selección de objetivo de CampaignEnemy. No se instancian enemigos ni se aumenta el presupuesto de población. Quedan fuera las invocaciones, los encuentros especiales de la historia, el errante, los guardianes, las mazmorras y los grupos pack-v2 con controlador propio.

El módulo toma el rol de formación y la cadencia de la ecología, cotejando rol y ataque contra la criatura recibida. Los pares toman lados opuestos y cuatro anchuras según su índice. No se consulta a todo el grupo por fotograma. Un líder se mantiene cerca del eje. Un élite sin mando abre un poco más su curva.

| Rol | Respuesta visible |
|---|---|
| Ancla | Conserva el centro y abre poco la fila. |
| Vanguardia | Reparte el frente en carriles cortos. |
| Perseguidor | Anticipa parte del desplazamiento lateral del objetivo durante la carrera. |
| Acechador | Rodea por fuera y cierra el flanco antes de 3,1 s. |
| Hostigador | Amaga por un lado y endereza antes de 1,65 s. |
| Tirador | Se abre antes del disparo y cambia de sitio durante la recuperación. |
| Apoyo | Se separa del centro gradualmente y retrocede si está demasiado cerca tras atacar. |

Con visión cortada se conserva el camino de la región. Tras un choque con pared se suspende la curva 0,4 s. Footwork resuelve cruces con otros cuerpos, prueba el paso al terminar el ataque y cambia de lado si falla. No se mueve el objetivo del golpe anunciado. La dirección táctica se endereza al llegar a 35 cm del alcance. La evasión de compañeros sigue siendo independiente. Aturdimiento, cambio de objetivo, pérdida de contacto y reposo descartan los pasos pendientes. No hay cambios de daño, tiempos de golpe, recompensas, afijos, guardados o protocolo. Los ángulos son candidatos. El tiempo para alcanzar al jugador puede cambiar.

## Verificación sin motor

Desde godot-prototype se ejecutaron los siguientes comandos.

    node tests/encounter_ecology_v2/ecology_oracle.mjs
    for t in c114_tactics c111_crowd enemy_attacks enemy_grounding pack_scatter pack_labels
    do
        python3 -B tests/integration_qa_v2/$t.py || exit 1
    done

El oráculo dio 7.101 comprobaciones y 500 composiciones. La proyección independiente cubrió 22 familias, 74 variantes y 159.840 casos de dirección con avance frontal superior al 63 % en campo despejado. Se comprobaron también las 40 disposiciones de C111 con 4.800 apariciones, 27 familias y jefes de animación, 150 clips por formato, 2.870 grupos de dispersión y 216 proyecciones de rótulos. Son datos y geometría estática.

Pendiente con A en Godot para PC. Ejecutar en el montaje importado.

    godot --headless --path . --script res://tests/integration_qa_v2/c114_tactics.gd
    godot --headless --path . --script res://tests/integration_qa_v2/c111_crowd.gd

Recorrer los cinco actos. Provocar dos grupos, cambiar de dirección, entrar en un pasillo, interrumpir al tirador y cambiar de mapa. Comprobar posición en suelo, avance, ausencia de atascos y coincidencia con el aviso. Repetir con anfitrión e invitado entrando y saliendo de alcance. Medir coste en grupos densos antes de dar por cerrada la tarea.
