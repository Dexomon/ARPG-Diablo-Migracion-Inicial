# 095C · Enemigos que suben al aparecer o reanudar la persecución

## Qué está confirmado

El reporte de Dexo describe un enemigo en altura, con el aviso de daño abajo y una caída posterior. Las versiones publicadas `play/godot` 5c3905bc y `pruebas/edran-b-c` 66c53f73 tienen el mismo scripts/enemy.gd que la fuente cc357c83. En esa fuente se observa lo siguiente.

- scripts/integration/encounter_attack.gd, líneas 16–26 y 80–91, proyecta origen y destino a Y = 0,035 y resuelve sobre XZ. scripts/enemy.gd:362 hace independiente la transformación del aviso. Esto explica que el indicador permanezca en el suelo si sube el actor.
- scripts/enemy.gd:562–620 ignora la altura para decidir persecución y alcance, pero conserva la velocidad vertical en el aire y aplica gravedad. Sin límite explícito de altura, una separación física en Y o un impulso pueden persistir durante una acción. El cuerpo tampoco se corregía al despertar. Los mapas actuales usan una superficie plana, por ejemplo scripts/world/region_view.gd:80 y scripts/world/dungeon_view.gd:60–61.
- En [CharacterBody3D 4.7.2](https://github.com/godotengine/godot/blob/4.7.2-stable/scene/3d/physics/character_body_3d.cpp#L127-L134) el modo de plataformas puede sumar velocidad al perder contacto. Un contacto con normal de suelo puede registrar una plataforma (líneas 546–552). En [PhysicsBody3D](https://github.com/godotengine/godot/blob/4.7.2-stable/scene/3d/physics/physics_body_3d.cpp#L154-L156) el bloqueo de eje también filtra el recorrido de la colisión. No se observó en directo qué contacto concreto inició el ascenso. La interacción entre cápsulas al activar el grupo es una hipótesis.
- La animación se aplica a un hijo de presentación en scripts/enemy.gd:526–544. El máximo positivo previsto por EnemyMotion.rise es 0,38 m. Se inspeccionaron 150 clips de reposo, marcha y ataque en cada una de las dos bibliotecas, anterior y #523. La mayor diferencia de una clave de traslación respecto del reposo fue 0,18 m en el murciélago. Es una medición local de claves y no descarta por sí sola un problema de importación o mezcla.

## Corrección

Los cuerpos de enemigo respetan el plano horizontal del nivel. El pie físico queda a 2 mm, por encima del margen seguro estándar de 1 mm. Se bloquea el eje Y, se tratan los contactos como paredes y se desactiva la herencia de velocidad de plataformas. Al crear, reactivar, restaurar y avanzar se anula cualquier desplazamiento vertical residual del cuerpo. Se conserva move_and_slide para XZ y las máscaras de colisión. No se trasladan el jugador, los avisos de daño ni las animaciones de ataque.

La restauración mantiene XZ y el estado del superviviente. Una altura antigua se corrige en memoria sin escribir ni migrar partidas. El cambio cubre a los consumidores de Enemy y sus subclases. Un futuro piso elevado, ascensor o salto físico necesitará un plano explícito por superficie antes de habilitarse. Revisar especialmente deslizamiento lateral en esquinas y frente a hordas.

## Evidencia y reproducción

- `python3 -B tests/integration_qa_v2/enemy_grounding.py` revisa el contrato, los clips locales y la recurrencia antigua bajo impulsos sintéticos. A 60 Hz, con 16 m/s inyectados y sin contactos, el máximo calculado fue de 12,928 m. No es una medición de la partida de Dexo.
- Sobre una copia de 5c3905bc con el parche relativo, pasaron 25/25 scripts Python de tests/integration_qa_v2. En copia con #520–524 y esta entrega pasaron 30/30.
- A debe ejecutar la prueba física en Godot. El propietario reservó ese paso para el equipo local. En una copia ensamblada con recursos importados, usar `godot --headless --path . --script res://tests/integration_qa_v2/enemy_grounding.gd`. Para comparar, copiar **solo** el mismo ensayo en la distribución anterior. La fase crowd crea 30 actores mediante Scatter, los duerme, acerca un objetivo y sigue avisos, impactos y alturas. La fase injected fuerza elevación, restauración y velocidades anómalas bajo una pared de prueba. Las métricas se imprimen por separado. Un fallo de la segunda fase no demuestra el disparador natural.
- Repetir tests/region_dormancy_smoke.gd, tests/region_pack_activation_smoke.gd, tests/region_population_density_smoke.gd, tests/integration_qa_v2/enemy_attacks.gd y tests/world_v2_survivor_smoke.gd. Luego probar una entrada a Sendero de las Raíces, acercarse y alejarse de grupos grandes en los bordes de cámara y junto a obstáculos. Confirmar pies en el piso, vuelo local de murciélagos, paredes sólidas, avisos, daño y regreso a la zona. No hay aprobación visual ni de física de Godot en esta entrega.
