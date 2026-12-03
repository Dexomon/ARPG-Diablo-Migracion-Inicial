# WORLD-006 — Los jefes, la lengua Veyr y la aparición del rival

**Revisión 0.5 · Diseño narrativo candidato.** El propietario elige aprender la lengua antigua mediante jefes. Esta revisión sustituye el aprendizaje exclusivamente documental de los hitos LNG-002–006; la investigación complementa la evidencia obtenida tras los enfrentamientos. No se cambia código de juego. El archimago no conoce al jugador hasta avanzada la campaña.

## 1. Los cinco jefes que ya existen

Inventario de js/main.js en main@5b748e8: línea 199 BOSSES; BIO cinco biomas; bossTick líneas 651–657; BP y S.bp (bonificaciones históricas); loreDrop y LORE (15 páginas), miniBoss y S.lore. Se preservan las cadenas base e índices. La correspondencia BO-001–005 es un ID editorial, no un nuevo argumento a funciones del motor. No crear cinco dioses convertidos en monstruos.

| ID | Índice / nombre presente | Región del prototipo y ubicación propuesta | Ataque observado en código | Historia candidata y cómo enseña Veyr |
|---|---|---|---|---|
| BO-001 | 0, Rey Esqueleto | Bosque Maldito; cripta bajo un tramo de Lúvara | Levanta esqueletos, límite local de auxiliares | Custodio antiguo de sepulturas, reanimación de un vínculo de servicio, identidad previa pendiente. Peligroso antes por fallos de mantenimiento; tras la guerra una protección cede. En su recinto, recuperar una inscripción o testimonio con sujeto/destinatario. LNG-002. |
| BO-002 | 1, Matriarca Araña | Desierto de Ceniza; galerías de Meral en Neral | Abanico de proyectiles | Especie territorial adaptada a cavernas de meseta, desplazada por excavaciones y falta de protección. No habla Veyr: el registro de la entrada del Archivo de las Terrazas quedó inaccesible por su presencia. LNG-004. |
| BO-003 | 2, Coloso de Magma | Cumbres Heladas; cámara volcánica bajo Umbral | Áreas de magma señaladas | Guardián mineral de talleres y anclajes antiguos, no un Titán. Riesgo anterior contenido por aislación y mantenimiento. Una interfaz alterada lo hace atacar a visitantes. Tras desactivarlo/derrotarlo queda accesible la fórmula de límite. LNG-003. |
| BO-004 | 3, Señor del Vacío | Ciudadela Caída; fortaleza en una ruta de Dos Riberas | Teletransporte local y nova | Entidad infernal que entró por un acceso afectado en la fortaleza y pactó con un grupo local. Protege documentos de obligaciones que permiten distinguir consentimiento de subordinación. LNG-005. |
| BO-005 | 4, Dragón Ancestral | Abismo Infernal; recinto límite accesible desde Sileva | Abanico de proyectiles/aliento | Bestia extraordinaria asociada a un hábitat de límite, con historia anterior al retorno. Puede no seguir a Sárevan. Su dominio bloquea la vía de agua y el registro del anclaje de recuperación; se propone que el recinto sea una zona de contacto, no que Sileva sea el Infierno entero. LNG-006. |

La ruta Veyr tras recuperar el original puede visitar el Coloso antes de la Matriarca (reordenar el viaje narrativo, no renumerar BOSSES). Se puede conservar acceso al contenido de los cinco actos del prototipo como actividades independientes: la integración definirá qué encuentro es de historia. Las características observadas no acreditan modelos finales, equilibrio ni funcionamiento completo. El combate sigue siendo el centro del descubrimiento; el jugador derrota jefes por amenazas reales y no sólo para que suelten letras.

## 2. Recepción del conocimiento

La victoria de historia concederá acceso verificable a evidencia específica: una placa, un expediente, un relieve, un vestigio de juramento, un diario de un custodio. Un intérprete aliado compara con el original y el personaje aprende la pronunciación/relación necesaria. No todo monstruo conoce o recita la lengua: su guarida, función, objetos y testigos explican la revelación. La experiencia puede combinar combate, observación de ataque, escenas cortas y un registro de diario.

| Hito | Fuente obligatoria candidata | Resultado |
|---|---|---|
| LNG-001 | Demostración real, antes de la torre | Apertura para lectura |
| LNG-002 | BO-001 y evidencia de su custodia | Reconocer destinatario y que no se recibe todo el poder |
| LNG-003 | BO-003 y anclaje REG-011 | Comprender límite; restituir Odrava |
| LNG-004 | BO-002 y testimonio REG-012 | Comprender procedencia; restituir Mairen |
| LNG-005 | BO-004 y compromiso legítimo REG-013 | Comprender vínculo; restituir Ithrel |
| LNG-006 | BO-005 y condiciones REG-014 | Comprender restitución; restituir Véscara |
| LNG-007 | Cuatro restituciones verificadas y lectura conjunta | Comprender salvaguarda y preparar culminación |

El original recuperado sigue siendo necesario para completar retornos, y el anclaje y condiciones por dios siguen vigentes. La lectura de la demostración no basta. No se cambia la regla de que los cuatro permanecen dormidos tras su restitución. No se dan poderes divinos equipables.

A futuro, un comando autorizado de encuentro único deberá emitir recibo narrativo por BO y revisión de campaña. S.lore (colección histórica aleatoria), S.bp (pasiva histórica) y kills repetibles no son autoridad del nuevo conocimiento. No usar porcentaje de drop, no permitir que arena, fisura, modo admin, dificultad repetida o minijefe aleatorio adelanten historia. Si el jugador abandona tras vencer antes de recoger evidencia, se reabre el acceso sin exigir una tirada: diario y fuente recuperable permiten continuar. Una segunda victoria no duplica conocimiento ni recibos o atributos. Todos los perfiles y clases pueden aprenderlo mediante los mismos objetivos. Sin menús extra permanentes, sin micrófono, sin puzles obligatorios de escritura. Ver [libros](03-libros-y-lecturas.md).

## 3. Cuándo conoce Sárevan al protagonista

| Momento | Qué sabe el archimago | Qué hace el personaje |
|---|---|---|
| Prólogo y actos I–II | Conoce a los testigos, no al jugador; espera autorización del exterior | Trabaja en tierra protegiendo la expedición |
| Acto III | Reconoce la delegación y el libro, no individualiza a quienes mantienen acceso y evacuación | Participa en una unidad de apoyo; no es el elegido que se enfrenta al dios |
| Acto IV | Sabe que el original se perdió de su custodia y hay resistencia; desconoce quién dirige cada operación | Ayuda a recuperar el libro y combatir incursiones; aprende primer elemento de Veyr |
| Acto V temprano | Recibe informes sobre anclajes activos, atribuye al archivo o a grupos contrarios; no conoce aún al protagonista en particular | Odrava y Mairen son restituidas, siguen dormidas |
| Acto V avanzado (después de Ithrel) | Los informes de Mael/Irden y de varios encuentros relacionan al personaje con tres retornos y la custodia del original. Lo identifica por primera vez. | Se convierte en objetivo específico, recibe un desafío o mensaje a través de un emisario. No se fija una batalla perdida obligatoria. |
| Acto VI | Sabe quién es y qué ha logrado, ofrece o exige un acuerdo para impedir el último tramo de su plan | Confrontación y desenlace aún abiertos; capacidad del protagonista deriva de juego, aliados y evidencia, no de sangre o profecía |

Esta progresión exige que el jugador no tenga una conversación privada de reconocimiento con Sárevan en la torre. El villano puede haber visto miembros anónimos de la delegación, sin saber nombre, identidad o futuro del personaje. Importancia ganada por acciones; el mundo no se congela hasta que el jugador llega.

## 4. Sucesos de expedición y campaña

Ver [expedición](04-expedicion-y-destinos.md): fallece Tarek, Ceyr desaparece y luego reaparece, Elira/Naelia/Brena/Neris resisten o apoyan a viajeros, Irden y Mael se incorporan a la Concordia. Las lealtades propuestas crean consecuencias a largo plazo: testimonios incompatibles, un aliado que se vuelve rival, rescate marítimo, información de ruta y aprendizaje sin dependencia de un traidor. La guerra se expande con incursiones infernales y conflictos entre dominios y reinos; algunos enemigos de antes siguen actuando independientemente. La liberación de cuatro dioses no equivale a resolver todas las guerras.

El orden de actos y destino de cada personaje se revisarán escena por escena. No agregar modelos, diálogos, eventos, claves de persistencia, nuevas estadísticas ni sistemas de combate en esta entrega documental.
