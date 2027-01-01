# Campaña · Aviso del enemigo seleccionado

Rama sobre #606 (ec9cb990). El panel de objetivo presenta el ataque que está preparando el enemigo bajo el cursor o el elegido por el foco de Arena. No busca otros enemigos ni cambia prioridades.

| Indicador | Mientras el personaje está dentro |
|---|---|
| Flecha | Disparo · Al costado |
| Abanico | Barrido · Salí del arco |
| Círculo | Área · Salí del área |
| Disco | Golpe · Alejate |
| Doble onda | Pulso · Alejate |

Al salir, la dirección se reemplaza por «Fuera de área». Esto se refiere solo al ataque mostrado. El indicador ámbar o verde incluye símbolo, texto, tiempo restante redondeado hacia arriba a décimas y barra de avance. No garantiza daño ni invulnerabilidad. La línea de visión, las defensas y la resolución siguen a cargo del combate. Un muro puede proteger al personaje aunque esté dentro de la silueta.

## Datos

Enemy.inspection añade cast mientras existe ataque en preparación. Contiene remaining y duration en segundos y una copia de los valores de attack_plan. HUD.refresh toma la posición del jugador local incluso cuando otro personaje es el objetivo. HUD.show_target entrega ambos datos al control de scripts/integration_c/campaign_cast_bar.gd. El cálculo de pertenencia usa EncounterAttack.contains. La barra no corre un reloj propio, no lee la lista de enemigos ni captura clics. Se limpia al perder foco, morir o terminar el aviso. Con datos incompletos se conserva el aviso genérico. No hay cambios de protocolo, perfiles ni fórmulas.

## Comprobaciones

Desde godot-prototype pasaron las siguientes referencias.

    python3 -B tests/integration_qa_v2/campaign_cast_bar.py
    python3 -B tests/integration_qa_v2/enemy_attacks.py
    node tests/presentation_v2/guardian_phase_snapshot_view/oracle.mjs

La primera comprobación usa Pillow y la tipografía del proyecto. Cubre 40 combinaciones de texto y ancho, 8 duraciones y 6.750 muestras de tiempo. Las demás verifican el catálogo de ataques y 30 combinaciones de fase, escudo y aviso. Pendiente renderizado y ejecución del código GDScript con A.

    godot --headless --path . --script res://tests/integration_qa_v2/campaign_cast_bar.gd
    godot --headless --path . --script res://tests/encounter_gameplay_smoke.gd
    godot --headless --path . --script res://tests/guardian_status_smoke.gd
    godot --headless --path . --script res://tests/target_affix_badges_smoke.gd

En PC revisar 960×540 y 1280×720. Cruzar lateralmente un disparo manteniendo el cursor sobre el arquero, entrar y salir de un círculo, cambiar el foco y observar un pulso de fase con una racha activa. Comprobar clics, limpieza al pausar o viajar, altura del panel y tiempos en anfitrión y cliente. En cooperativo se muestra la última muestra recibida, sujeta a latencia.
