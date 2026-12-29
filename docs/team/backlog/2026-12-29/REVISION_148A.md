# Edran · Revisión de trabajo y pruebas del 29 de diciembre de 2026

[GODOT-148A.2 en play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/82b7de7334c72f74e241371eab13ee1ec46c31a3) · [Pruebas automatizadas](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52606978186) · [Diagnóstico de rutas de World V2](../../releases/GODOT-148A-095B.md)

## Qué puede probar Dexo

En la partida normal, acercarse al sitio y pulsar **E**. El panel permite aceptar el encargo habitual o elegir **un** desafío. Acercarse a las marcas doradas y seguir la flecha de la siguiente etapa. En combate solo cuentan las bajas señaladas como encargo. Las ofertas varían según el mapa generado, el nivel y los enemigos que siguen vivos.

| Lugar | Desafío | Dificultad mínima | Cómo se completa |
|---|---|---|---|
| Ruina | Marcas en los vestigios | Normal | Inspeccionar tres marcas en 75 s y volver al centro en 40 s. |
| Refugio de camino | Buscar a los rezagados | Difícil | Revisar dos señales en 50 s. Acercarse a cada viajero y acompañar a ambos al centro en 90 s. Confirmar en 30 s. |
| Torre | Señales a contrarreloj | Difícil | Revisar tres señales en 45 s. |
| Torre | Cubrir la retirada | Difícil | Activar la señal en 25 s, eliminar seis amenazas en 90 s e informar en 30 s. |
| Torre | Vigía de élite | Difícil | Seguir la pista en 45 s, derrotar a la élite en 100 s e informar en 30 s. |
| Campamento | Doble amenaza | Experto | Investigar en 40 s y derrotar a dos élites distintas en 120 s. |
| Campamento | Brecha urgente | Experto | Derrotar a cuatro enemigos normales en 60 s y regresar en 25 s. |

El tiempo se cuenta por fase. Pausar detiene el reloj. Derrota, abandono y salida de la región interrumpen el desafío. El resultado del sitio pertenece al mundo de la sesión. Si se genera otro mundo, se pueden volver a generar actividades. La victoria válida restaura la vida una vez. Se mantienen los premios ordinarios de combate y no se crea un pago económico de desafío ni una escritura nueva de perfil. Expedición permanece deshabilitada.

En Normal, la ruina del primer campo sirve para una prueba rápida. La regresión de combate genera h2 con nivel 29, dificultad Experto y semilla 10 en un mundo de prueba nuevo para cada caso. Repetir desafíos incompatibles en el mismo sitio exigiría otro mundo. La regeneración en Admin descarta el mapa temporal y el botín que quedó en el suelo.

## Recuento reproducible

Ejecutar `python docs/team/backlog/revisar_cola.py` en la rama de coordinación con Python 3.9 o superior. Revisa columnas, identificadores únicos, responsables, prioridades, referencias, ciclos y claves del inventario de eventos. El archivo no modifica datos.

| Responsable | P0 | P1 | P2 | P3 | Filas |
|---|---:|---:|---:|---:|---:|
| A | 8 | 254 | 616 | 1 | 879 |
| B | 9 | 122 | 286 | 1 | 418 |
| C | 3 | 110 | 295 | 1 | 409 |
| D | 1 | 124 | 384 | 1 | 510 |
| Total | 21 | 610 | 1.581 | 4 | 2.216 |

El recuento original de 2.206 precedía a las diez filas de 145A. Hay 3.752 dependencias internas sin ciclos y diez referencias al hito externo GODOT-145A. Los registros se distribuyen en 60 tareas de sistemas, 700 de regiones, 560 de habilidades, 700 de runas, 98 de clases, 88 de criaturas y diez de integración. Una habilidad puede generar cuatro filas. Un estado histórico pendiente requiere contraste con la versión jugable antes de asignarlo otra vez. La revisión de estructura cubre todas las filas. La verificación en el motor cubre lo indicado en los registros de pruebas.

El [inventario de eventos](../2026-12-21/EVENTOS_145A.csv) reúne 300 sitios físicos, siete plantillas regionales, 53 entradas de World V2 suspendidas, 42 propuestas narrativas y 80 hitos visuales. El plan editorial de Z y el material de #580 se revisan aparte para evitar contar dos veces las referencias de narrativa.

## Revisión de las 21 filas P0

| IDs | Evidencia y alcance | Verificación que queda |
|---|---|---|
| CORE-001 y CORE-002 | La distribución incremental se prueba con la escena inicial y un manifiesto de archivos. La referencia 044A/045A es histórica. | Ensayar restauración en perfiles desechables antes de recomendar un retroceso de versión. |
| CORE-003 | c112_aim y skill_gameplay verifican puntería y acciones. | Comprobar visualmente cursor y paredes en pantalla y mando táctil. |
| CORE-004 | test_roster12, checkpoint_integrity y character_profile cubren perfiles y recuperación. | Probar una copia de guardado anterior en Windows y comprobar alijo y durabilidad. |
| CORE-005 | c118_atlas y passive_gameplay cubren vistas previas, gasto y reembolso. | Verificar paridad de la ficha de personaje después de una sesión larga. |
| CORE-006 y CORE-012 | merchant_authority, hub_trade y service_menus ejercen transacciones. | Repasar recompra, capacidad agotada y fallo de escritura antes de extender servicios a los pueblos. |
| CORE-013 y CORE-014 | La auditoría de 148A.1 reproduce la diferencia 095B de geometría en f0. El modo correspondiente sigue suspendido. | Continuar B181 con las [coordenadas ya aisladas](../../releases/GODOT-148A-095B.md). Preservar las referencias. |
| REG-f0-01, REG-c0-01, REG-h0-01, REG-l0-01, REG-r0-01, REG-m0-01 y REG-s0-01 | Son las siete fichas del acto I. Los IDs técnicos existen. Los nombres históricos del plan pueden diferir de los usados por el juego. | B y Z deben conciliar rutas, geografía y momento de apertura en campaña. El viaje de Admin no demuestra progresión normal. |
| CORE-015 | Las comprobaciones automáticas de modelos y hordas no miden legibilidad. | D debe contrastar la selección contra siete clases, siluetas superpuestas y paredes en GPU real. |
| CORE-017 y CORE-018 | Hay tienda, autoridad y pruebas de taller. | Revisar scroll, filtros, precio, stock, receta y foco en tres resoluciones. Probar cancelar sin gasto. |
| 145A-TRANSIT y 145A-EVENTS | Publicados el tránsito de 25 pueblos, cinco refugios y cinco piedras y las cuatro familias que recuperaron 145 sitios. El acceso opcional de Admin suma 30 regiones secundarias. | Conservar las regresiones de viaje y activación, junto con la prueba nueva de desafíos. |

## Próximos bloques por prioridad

1. **Pueblos y servicios, 145A-VILLAGE.** Usar el [inventario por zona](PUEBLOS_Y_CAMINOS.md). Probar el acceso a cada responsable por proximidad. Separar diálogo, servicio e interior. Probar un servicio en un único patio con autoridad existente y coste confirmado, sin crear 25 comercios iguales.
2. **Progresión normal, CORE-027, 145A-NARRATIVE y 145A-MAP.** Verificar los primeros quince minutos con un perfil limpio, sin Admin. Documentar la condición de apertura de cada acto, sus pistas en diálogo, el retorno al refugio y las rutas que siguen cerradas. Z conserva la revisión de canon y Gemini la segunda lectura editorial.
3. **Botín, CORE-033 y CORE-034.** C127 y C128 deben revisar la conexión del filtro y las trazas de caída. Alternar entre filtrado y mostrar todo conservando el mismo conjunto de objetos. A verifica recogida, favoritos, comparación y retorno a la región.
4. **Mazmorras y élites.** C105–108, C111–112 y C118–126 tienen entregas identificadas. Contrastar el alcance de cada una antes de retomar C109–110 y C113–117. Priorizar interacción con reliquias, bajas auténticas y restauración de una visita. La cripta piloto y el catálogo de variantes tienen alcances distintos.
5. **Rendimiento y presentación.** D179–180 y CORE-060 requieren tiempos de fotograma, modelos y siluetas con captura física. Antigravity conserva arte, rig y niveles de detalle. El tiempo de abrir un panel en Linux sin pantalla no representa el rendimiento completo en Windows.

Los bloques de B156–170 y B181–200 mantienen la secuencia de su cola. Las referencias anteriores indican dónde retomar la revisión y no cambian la propiedad de archivos. No se crean encargos nuevos para otras IA ni se reactiva Expedición.

## Evidencia de esta entrega

- [PR #585](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/585) y [validación de 148A.1](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52574005091). Las siete actividades terminaron en la partida normal, con 176 comprobaciones y 134 suites críticas aprobadas.
- Godot 4.8 local, Linux sin ventana, con escenas reducidas. El catálogo y las reglas pasaron 652 comprobaciones. En la versión optimizada se aprobaron 193 comprobaciones con actores de prueba y 87 de interfaz en 960×540, 1280×720 y 1920×1080.
- Muestreo de 35 regiones, cuatro dificultades y semilla 713. Se simularon 1.200 contactos y se contrastaron 702 ofertas con el selector del catálogo sin discrepancias. La geometría de distancia del escenario reducido es aproximada. Se verificó la validez de las ofertas presentadas, sin extrapolar su frecuencia al juego real.
- En la torre de h2, con tres opciones y siete mediciones por versión, la mediana local de reapertura pasó de 68,6 a 4,7 ms. Se reutilizan las descripciones de sitios. La lista de actores se vuelve a comprobar al aceptar y se excluyen objetivos reservados para élites de campaña.
- Godot 4.7.2 en CI para 148A.2. Importación, escena inicial y 134 suites críticas aprobadas. Los siete desafíos sumaron 187/187 comprobaciones. Se comprobaron 600 ubicaciones para los 300 sitios de las 35 regiones y dos semillas. El recorrido de pueblos pasó 113/113 y el tránsito 25/25. La prueba de caminos registró 14.269/14.269 comprobaciones sobre 105 historias y siete acciones. La autoridad de comercio pasó 47/47 y Admin 55/55. El manifiesto incluye 3.306 rutas, sin bajas frente a 147A.1. Los seis archivos de código y pruebas coinciden con los que se ejecutaron.
