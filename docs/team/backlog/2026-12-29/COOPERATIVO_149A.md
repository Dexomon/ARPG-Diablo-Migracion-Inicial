# Edran · Cooperativo privado sobre la partida normal

29/12/2026 · A · Análisis solicitado por Dexo. Estado de referencia [148A.2](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/82b7de7334c72f74e241371eab13ee1ec46c31a3). Sin implementación de red ni cambios en el balance publicado. Los porcentajes, el máximo de cuatro personas y la política de progreso son propuestas de prueba.

## La partida que queremos probar

Un amigo abre su partida en el Refugio. Los demás eligen su propio personaje y se unen. Los cuatro ven la misma región, deciden juntos a qué señal ir y vuelven por la piedra de tránsito. Para probar el ritmo empezaría con dos jugadores en Difícil. Uno puede pelear mientras el otro inspecciona las marcas. Después de la torre iría a un campamento en Experto para ver si conviene separar a dos élites o concentrar el daño. El recorrido depende de las ofertas y los enemigos que siguen presentes en esa semilla.

El objetivo es que un amigo pueda salvar tiempo con una decisión útil. Mantener la campaña normal, sus clases, sus siete desafíos, los pueblos, las mazmorras, el inventario y sus recompensas. Mantener Expedición desactivada. Evitar una cola pública, monedas, roles fijos, recompensas extra o actividades exclusivas.

## Cómo conectarse en el diseño propuesto

1. Una persona elige **Alojar partida** en el Refugio y sigue jugando con su personaje. Su equipo hace de servidor. Tres plazas remotas como máximo para el primer ensayo.
2. Los demás eligen **Unirse**, su héroe y la dirección del anfitrión. Primero probar dos equipos en la misma red. Godot admite el modelo con ENetMultiplayerPeer y conexiones por dirección y puerto.
3. Por internet, una conexión directa requiere que la ruta UDP hacia el anfitrión sea accesible. Una dirección privada de la casa de un amigo no basta. Cuando la red bloquea esa entrada, evaluar un servicio de retransmisión antes de prometer invitaciones por código. Un código por sí solo no proporciona conectividad.
4. Antes de entrar, validar la versión de protocolo, el contenido y la plaza. Confirmar acceso en el anfitrión. Una sesión privada por invitación no debe exponer el perfil completo ni registrar direcciones o secretos en las capturas de QA.
5. Al cerrar el anfitrión, terminar la sesión de grupo y conservar el último estado confirmado de cada participante. No elegir un servidor sustituto en la primera prueba.

Referencias de motor · [Multijugador de alto nivel](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html) y [ENetMultiplayerPeer](https://docs.godotengine.org/en/stable/classes/class_enetmultiplayerpeer.html). El flujo anterior es una recomendación para Edran. No hay un botón de conexión operativo en 149A.

## Dónde se puede aprovechar lo que ya existe

| Situación real de campaña | Decisión que aporta un amigo | Qué debe comprobar la partida común |
|---|---|---|
| Marcas en los vestigios, ruina | Repartirse las tres inspecciones o cubrir al explorador | Tres marcas distintas en 75 s. Una sola confirmación en 40 s. |
| Buscar a los rezagados, refugio de camino | Cada uno acompaña a un viajero después de buscar las señales | Dos señales en 50 s, dos llegadas en 90 s y confirmación en 30 s. Si se aleja un escolta, otro puede estar cerca. |
| Señales a contrarreloj, torre | Elegir rutas opuestas antes de empezar | Tres señales en 45 s. Dos interacciones en la misma señal cuentan una vez. |
| Cubrir la retirada, torre | Uno despeja el paso y otro controla al grupo de enemigos | Activación en 25 s, seis bajas válidas en 90 s e informe en 30 s. No exigir el golpe final a cada amigo. |
| Vigía de élite, torre | Uno mantiene la atención de la élite mientras otro aprovecha la apertura | Seguir pista en 45 s, élite reservada en 100 s, volver en 30 s. No sustituirla por otra. |
| Doble amenaza, campamento | Concentrar ataques en una élite o combatir por separado | Pista en 40 s y dos élites diferentes en 120 s. Medir ambas estrategias. |
| Brecha urgente, campamento | Coordinar las cuatro bajas y la vuelta | Cuatro normales en 60 s, regreso en 25 s. No permitir confirmar desde fuera de la zona. |

Seguir las condiciones actuales de sitio, nivel, dificultad y fase. Conservar los límites de tiempo y el número de objetivos. Todos ven la misma etapa, el mismo contador y el mismo reloj. Mantener la curación al finalizar para los participantes válidos que siguen vivos. Un único resultado de sitio por mundo, sin generar pagos adicionales. Los efectos de curación o escudo de una habilidad conservan su alcance actual hasta revisar su definición. No convertir efectos personales en auras de grupo por accidente.

## Cuánto aumentar la dificultad

Propuesta aditiva sobre la vida y el daño ya calculados para la dificultad elegida. La tabla indica **aumento total respecto de una partida en solitario**. Contar al anfitrión, excluir a quien todavía carga y fijar el número al iniciar el encuentro. Los refuerzos usan el mismo número. Una caída o una reconexión no cura al jefe ni modifica la vida en mitad de una fase. Las altas nuevas entran en un punto seguro para el siguiente encuentro.

| Jugadores | Vida de frágiles, normales y resistentes | Vida de élites y minijefes | Vida de jefes y jefes de acto | Daño base enemigo, máximo |
|---:|---:|---:|---:|---:|
| 1 | +0 % | +0 % | +0 % | +0 % |
| 2 | +55 % | +75 % | +90 % | +4 % |
| 3 | +110 % | +150 % | +180 % | +8 % |
| 4 | +165 % | +225 % | +270 % | +12 % |

- Vida de grupo = redondear(vida individual × (1 + coeficiente × (jugadores − 1))). Los coeficientes son 0,55 / 0,75 / 0,90. Un jefe de 10.000 pasa a 19.000, 28.000 y 37.000.
- Daño de grupo = parte entera inferior de (daño individual × (100 + 4 × (jugadores − 1)) / 100). Usar daño individual entero. Ejemplo con 5 de daño y cuatro jugadores, el entero más cercano da 6 (+20 %), el inferior mantiene 5. El tope se aplica al ajuste de grupo antes de auras y fases.
- Mantener la cantidad de enemigos, cadencia, velocidad, radios, tiempos de aviso y ventanas de esquiva. Los escudos que dependen de la vida máxima se calculan una vez con la vida ajustada. No multiplicar el escudo de nuevo.
- Mantener XP, oro y probabilidades individuales por participante elegible y por baja. Una tirada de botín personal por participante, con su clase y nivel, sin multiplicar la tabla por el número de amigos. Medir los objetos por hora y la XP por hora antes de decidir si hace falta compensar. Una horda que cae antes ya da una ventaja de ritmo.

## Comprobación matemática sobre Balance 2.0

Se ejecutaron dos barridos locales en Godot 4.8 con los archivos de [encuentro](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/82b7de7334c72f74e241371eab13ee1ec46c31a3/balance/encounter.gd) y [curvas](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/82b7de7334c72f74e241371eab13ee1ec46c31a3/balance/curves.gd). En cada uno se evaluaron los niveles 1–70, índices de dificultad 0–3, siete arquetipos y grupos de 1–4. Son 7.840 combinaciones por barrido. El primer redondeo dio un máximo de ×1,20 de daño. Con redondeo hacia abajo, el máximo fue ×1,12.

Para reproducir, obtener el perfil con `Encounter.enemy(nivel, índice, arquetipo)`, redondear vida y daño base como en la creación del enemigo y aplicar la fórmula de arriba. Calcular los segundos con `Encounter.ttk(vida, jugadores * Curves.reference_power(nivel).dps)`. En ambos barridos se verificó que la vida y el daño no bajaran respecto del mismo perfil individual y que el tiempo teórico con igual aporte por persona no superara el individual. El segundo barrido también verificó el techo de daño de cada tamaño de grupo.

| Nivel 35 en Normal | Vida en solitario → cuatro | Daño por golpe antes de defensas | Segundos en solitario → cuatro |
|---|---:|---:|---:|
| Normal | 374 → 991 | 41 → 45 | 2,20 → 1,46 |
| Élite | 2.042 → 6.637 | 82 → 91 | 12,00 → 9,75 |
| Minijefe | 5.105 → 16.591 | 102 → 114 | 30,00 → 24,37 |
| Jefe | 10.211 → 37.781 | 123 → 137 | 60,00 → 55,50 |
| Jefe de acto | 17.018 → 62.967 | 137 → 153 | 100,00 → 92,50 |

Son perfiles puros del mismo nivel, sin variantes de criatura, afijos, fases, escudo, defensa, desplazamiento ni latencia. Arena puede generar jefes a un nivel superior. Estos resultados estiman duración a daño sostenido, no demuestran el desempeño real de una partida. En Maestro, el jefe de referencia del mismo nivel pasa de 132 a 122,10 s. Si en pareja uno aporta solo la mitad del DPS del otro, ese jefe de Normal pasaría de 60 a 76 s. En ese caso conviene revisar el +90 % antes de aumentar la dificultad. Probar clases repetidas y mixtas, niveles distintos y jugadores que estén ayudando con un objetivo.

## Qué hay que resolver en el código antes de habilitarlo

| Punto actual en el proyecto Godot | Riesgo concreto | Adaptación propuesta |
|---|---|---|
| `scripts/arena.gd`, creación, cámara, interacción y viaje usan un jugador y una zona | Todos los enemigos persiguen al anfitrión, o dos máquinas generan mapas diferentes | Un personaje identificado por participante. El anfitrión decide semilla, generación, posición válida, dificultad y cambio de región. Cada cliente conserva su cámara y sus controles. Esperar confirmación de carga de los presentes. |
| `scripts/enemy.gd` y `Arena._spawn` asignan un objetivo y resuelven el golpe contra ese actor | Cambiar de objetivo en pleno aviso puede convertir una esquiva en daño injusto | El anfitrión elige un héroe vivo alcanzable y conserva el aviso. Las áreas comprueban posición y obstáculos de cada jugador una vez por ataque. Si el objetivo cae, reevaluar sin teletransportar el golpe. |
| `Arena._record_enemy_defeat` compara los perfiles de élite con la preparación y usa identificadores de instancia locales | Modificar el perfil de encuentro puede invalidar la baja. Los identificadores de objeto difieren en cada equipo | Mantener el perfil original intacto. Aplicar el ajuste en vida y daño efectivos durante la creación, antes del escudo. Identificar cada baja por sesión, zona, visita y aparición. Conservar una constancia de pago por participante. |
| `scripts/integration/regional/site_challenge_a.gd` consulta un jugador, su mochila y su muerte. `offer_run_a.gd` ya valida visita, revisión, objetivo, etapa y tiempo | Abrir la mochila de un amigo congela el desafío o su muerte lo cancela para todos | Un reloj en el anfitrión. Validar cada acción por su emisor y por la revisión vigente. Una baja individual no cancela el desafío mientras queden participantes vivos. Reusar la derrota actual cuando caen todos. |
| `Arena` pausa el árbol para los paneles y controla Admin en la partida normal | Abrir inventario, mapa o Esc podría detener los demás equipos | Mantener la pausa individual actual en solitario. En cooperativo, bloquear solo el control local, avisar que la partida sigue y mantener Admin fuera de las sesiones compartidas. |
| `Arena._save_character_impl`, taller, progresión, alijo y tránsito | Sobrescribir el perfil anfitrión, duplicar pagos o abrir actos al invitado por viajar | El anfitrión conserva el mundo y su historia. Cada uno conserva su héroe. El invitado acredita solo recompensas confirmadas y objetivos propios que cumplan requisitos. No copiar actos, piedras o inventarios ajenos. Guardar después de validar el perfil y conservar el punto anterior si falla. |

## Criterios para una futura decisión de implementación

- Si Dexo autoriza red más adelante, probar primero dos instancias aisladas con perfiles de prueba, una región y el mismo desafío. Después grupos de tres y cuatro. Confirmar que el modo de uno conserva las pruebas actuales y la pausa.
- Medir una pelea con aporte igual, otra con un jugador a mitad de daño y una tercera con un miembro ocupado en la misión. Comparar tiempo de limpieza, golpes letales, duración de fases, XP y objetos por minuto con la misma semilla individual. Si un jefe normal de pareja dura más de un 15 % extra con compañeros desiguales, probar una curva más suave antes de tocar los premios.
- Probar desconexión al matar una élite, reingreso tras reclamar botín, dos inspecciones de la misma marca, cambio de zona con un cliente retrasado y cierre del anfitrión. Cada prueba debe terminar sin dobles pagos ni pérdida de un guardado confirmado.
- Medir la red entre dos equipos reales y la carga del anfitrión en las zonas más densas. Mantener los efectos visuales y de sonido locales. No prometer invitación por código ni juego por Internet hasta probar esa ruta.
