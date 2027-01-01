# GODOT-115C · Maniobras de guardianes y jefe errante

Base de código 7f518c16 (#604). Piloto para validar con A en PC. No dar por cerrada la fila de juego hasta probarlo en el montaje.

## Fuente y recorrido

- Los cinco identificadores de scripts/campaign_core/campaign_catalog.gd corresponden a los guardianes de scripts/encounter_core/creature_catalog.gd. El controlador se crea únicamente para guardianes regionales con fases o para la marca wanderingBoss. El entrenamiento y la mazmorra sin region_spawn_id quedan fuera.
- scripts/integration/region_population.gd ya limita wandering_boss a un miembro. scripts/integration/region_scene_bridge.gd marca ese actor. Se usa el mismo objeto y su misma recompensa. La asignación en scripts/enemy.gd es excluyente con las patrullas de #604.
- scripts/integration_c/c115_guardian_steps.gd entrega dirección o velocidad en XZ. Enemy mantiene movimiento, colisión, daño, animación, aviso, recarga, fases y escudo. CampaignEnemy conserva la autoridad del anfitrión. No se modifica la ruta de red ni se serializa el movimiento táctico.

| Enemigo | Aproximación a cielo abierto | Final de recuperación |
|---|---|---|
| Rey Esqueleto | Amago corto, cierre frontal | Paso lateral de hasta 0,30 s |
| Matriarca Araña | Flanco más abierto | Desplazamiento lateral de hasta 0,55 s |
| Coloso de Magma | Presión recta | Se planta para el próximo anillo |
| Señor del Vacío | Curva moderada | Retroceso en diagonal de hasta 0,42 s |
| Dragón Ancestral | Arco largo | Paso oblicuo de hasta 0,36 s |
| Jefe errante | Desvío corto | Salida breve de hasta 0,25 s |

El ID de aparición fija el primer lado. La aproximación se endereza a 35 cm del alcance. Chocar suspende la curva durante medio segundo. Sin línea de visión se conserva la ruta existente. La anticipación mantiene el área elegida al iniciar el golpe. El paso se calcula al resolverlo, prueba ambos lados y solo se permite en el tramo final de recuperación, una vez terminado el gesto. Si el jugador esquiva, se invierte la primera opción. Una obstrucción nueva detiene el paso. El pulso de fase no genera paso. La velocidad de persecución, los tiempos de ataque y los atributos siguen vigentes. Puede cambiar la exposición al daño por el recorrido.

El piloto del errante prueba un tramo libre de 1,8 m en cuatro direcciones, espera en el extremo y vuelve. Parte de la posición real al quedar inactivo tras la persecución. Si se bloquea la ida, intenta volver. Si se bloquea el regreso espera y reintenta cada medio segundo. No atraviesa cuerpos ni se teletransporta. Un obstáculo permanente puede impedir la vuelta. No se fuerza un regreso a la aparición original a través del mapa. Al entrar en combate abandona la patrulla. El reposo lejano del motor tiene prioridad. Cambio de objetivo, muerte, aturdimiento y pérdida de persecución cancelan la maniobra ofensiva.

## Verificación realizada sin motor

Desde godot-prototype se ejecutaron estos comandos.

    for t in c115_guardian_steps c114_tactics c111_crowd enemy_attacks enemy_grounding pack_scatter pack_labels; do python3 -B tests/integration_qa_v2/$t.py || exit 1; done
    node tests/encounter_ecology_v2/ecology_oracle.mjs

Pasaron los siete scripts Python y el oráculo Node (7.101 verificaciones, 500 grupos). La nueva referencia coteja las cinco identidades y el errante con los catálogos, 6.744 direcciones y 288 ventanas de recuperación a 15, 30, 60 y 144 Hz. Son cálculos independientes y controles de código. No ejecutan GDScript ni prueban la física.

## Pendiente con A

    godot --headless --path . --script res://tests/integration_qa_v2/c115_guardian_steps.gd
    godot --headless --path . --script res://tests/boss_phases_smoke.gd
    godot --headless --path . --script res://tests/guardian_status_smoke.gd
    godot --headless --path . --script res://tests/region_gameplay_smoke.gd

El primer script cubre los cinco actores, el aviso fijo al esquivar, la recuperación, la muerte, las paredes y el retorno. En juego probar los cinco actos, forzar el pulso final, cruzar una puerta estrecha, perder al objetivo más allá de 28 m y acercarse de nuevo. Para observar la patrulla del errante tras la persecución, mantenerse a unos 29 m sin superar el corte de actividad de 32 m. Interponer un cuerpo y retirarlo. Comprobar un solo pago del evento y contrastar posiciones entre anfitrión y cliente. Queda pendiente comprobar también la accesibilidad de la ruta en los terrenos de B164/190 y su integración con el presupuesto de C111.
