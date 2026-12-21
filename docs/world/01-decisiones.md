# WORLD-001 — Registro de decisiones y entrega

Versión 0.8 · Dirección H aprobada, detalles en revisión.

## Evaluación cualitativa de alternativas

Escala de diseño 1–5 (juicio del autor, no resultado empírico; no mide popularidad ni rendimiento).

| Criterio | A: distancia | B: oficios | C: año |
|---|---:|---:|---:|
| Identidad de mundo a través de exploración y mapas | 5 | 4 | 5 |
| Conexión con fabricación y Atlas | 4 | 5 | 4 |
| Variedad de biomas, fauna y paisajes | 5 | 4 | 5 |
| Conflictos entre comunidades con razones propias | 5 | 4 | 5 |
| Legibilidad de la premisa para jugador nuevo | 4 | 4 | 4 |
| Viabilidad sin añadir simulación nueva obligatoria | 4 | 5 | 3 |

**Recomendación de la primera ronda: A, La distancia prestada.** La red física fallida produce situaciones visibles al explorar, explica por qué importa recuperar rutas y abre una disputa característica sobre acceso y aislamiento. B sobresale si se quiere privilegiar artesanía, técnica y transmisión cultural. C sobresale si el arte de biomas y la ecología serán el principal atractivo. La consistencia del relato dependerá de límites claros, no de estas puntuaciones.

No fusionar A/B/C ni las nuevas D–G. Consultar la [comparativa ampliada](01-comparativa-ampliada.md). Si se aprueba A, pueden existir artesanos, calendarios y climas ordinarios (son componentes comunes de un mundo), no se incorpora por ello la ley sobrenatural B o C. Lo mismo aplica al elegir otra opción. Una variante híbrida exigirá volver a evaluar reglas y consecuencias.

## Decisiones en espera

| ID | Pregunta | Estado |
|---|---|---|
| DEC-W001-01 | ¿Aprobar H (variante autoral de D), otra alternativa o pedir una nueva variante? | Resuelto: H, variante del propietario de D; las otras opciones quedan archivadas |
| DEC-W001-02 | ¿Mantener fantasía oscura medieval/gótica como base, con esperanza y diversidad ambiental? | Propuesta consistente con la dirección actual |
| DEC-W001-03 | ¿Cuánto sabe la gente corriente de la ley sobrenatural? | Pendiente hasta 002 |
| DEC-W001-04 | ¿Qué papel tienen dioses/Titanes en la verdad objetiva frente a cultos e historias? | Pendiente hasta 002 |
| DEC-W001-05 | ¿Nombre definitivo del universo y juego? | Diferido; los tres títulos son de trabajo |
| DEC-W001-06 | ¿Qué nombres y fragmentos del prototipo conservar a efectos narrativos? | Diferido a inventario por categoría |

La aprobación de la premisa no aprueba todas las escenas sugeridas, cifras o nombres. La selección escrita en el chat será suficiente para actualizar este registro en el siguiente PR. Mantener el archivo de propuestas descartadas como historia de diseño, marcado explícitamente no canon.

## Preguntas para revisión independiente

- ¿Las reglas de cada alternativa permiten que exista una vida ordinaria y una economía sin poderes omnipotentes?
- ¿Hay un defecto que vuelva trivial el pago principal (viajes gratuitos, copias de técnicas, tiempo reversible)? Localizarlo en la regla.
- ¿Cada conflicto permite entender la posición opuesta sin justificar abusos?
- ¿Las siete clases tienen una razón para existir sin introducir restricciones de build o poderes incompatibles?
- ¿La apertura enseña una regla del mundo a través de acción y movimiento, no a través de exposición larga?
- ¿Las actividades repetibles quedan separadas de hechos históricos irrepetibles?
- ¿Se preservan IDs y contratos de Loot 2.0, Atlas y guardados?

## Traspaso / handoff

Rama propuesta `docs/arpg-world-001` desde `main@5b748e8`. Alcance exclusivo `docs/world/`. Situación previa: PR #24 integrado; PR #25 de PAS-03A abierto e independiente al iniciar. No se toca esa rama ni el motor. Los documentos de raíz HANDOFF/TASKS/CHANGELOG permanecen intactos para no intervenir en el avance paralelo de pasivas; este registro documenta la entrega narrativa y su siguiente paso.

La base del encargo procede de [WORLD_BIBLE_BRIEF](../WORLD_BIBLE_BRIEF.md) y de la recapitulación previa de las ocho fases de Antigravity. No se recuperaron íntegramente los prompts originales; los nuevos documentos reconstruyen su alcance sin afirmar que reproduzcan su texto. Si aparecen posteriormente, contrastar antes de consolidar canon.

Verificación local de esta entrega exclusivamente textual: siete documentos, 25 enlaces relativos resueltos contra el árbol de main y los archivos nuevos, tres alternativas explícitamente independientes, ocho etapas, todas las rutas limitadas a docs/world/. Se cotejaron las especificaciones citadas y la base del repositorio; no se ejecutaron pruebas de juego o navegador porque no hay cambios ejecutables. La segunda ronda solicitada por el propietario añade cuatro alternativas, mantiene A/B/C sin modificaciones y actualiza este índice de decisiones. Se verificaron 33 enlaces relativos en los ocho archivos nuevos o actualizados y que el alcance permanezca en docs/world/. No se ejecutaron pruebas de gameplay (entrega documental). No hay canon nuevo. WORLD-002 sólo después de DEC-W001-01 resuelta.

## Tercera ronda: desarrollo de la propuesta del propietario

Registro histórico de la tercera ronda (antes de la corrección de identidad del archimago en la cuarta): Dexo expresa interés por D y aporta una trama propia: libro cerrado e indestructible hallado hace 700 años, expedición marítima, torre sumergida, prisionero de identidad falsa, custodia real, liberación de un archimago demoníaco encerrado por Titanes dormidos y guerra. Se registra como [H — El pacto de las páginas selladas](01H-pacto-paginas-selladas.md). No se interpreta como aprobación definitiva del universo. Los acontecimientos aportados se distinguen de las soluciones candidatas. [Campaña](01H-campana.md), [mundo](01H-mundo.md), [preguntas abiertas](01H-pendientes.md). Mantener A–G intactos. Sólo se toca docs/world/. Próximo gate: confirmar H y desarrollar WORLD-002 sin cerrar los detalles que aún no se definieron.

Verificación documental de la tercera ronda: siete archivos nuevos o actualizados, 33 enlaces relativos resueltos, tabla de nueve anclajes autorales y 17 preguntas pendientes. Ningún cambio ejecutable; no se ejecutaron pruebas de gameplay.

## Cuarta ronda — H aprobada y precisada

El propietario confirma la dirección H y corrige la identidad del archimago: uno de los cinco grandes dioses, rebelde que pretende imponer su propia visión del mundo. Los cuatro restantes se sacrifican; el libro titánico es una salvaguarda que, incluso si el prisionero escapa sin él, permite restituir a los cuatro. Sárevan cree que apropia su poder; en realidad las fórmulas permiten su retorno. Permanecen en letargo tras la restitución. Esta revisión sustituye las hipótesis anteriores incompatibles. [Auditoría WORLD-002](02-auditoria.md) distingue lo acordado de las propuestas nuevas. Se mantiene el archivo A–G. No se modifica el motor ni la rama de pasivas. Primer borrador de WORLD-003 (geografía y economía) incluido; completar catálogo territorial como siguiente fase.

## Quinta ronda — La guerra, el idioma y un mundo plural

El propietario establece que los jefes permiten aprender la lengua antigua, Sárevan no conoce al protagonista hasta un punto avanzado, y su escape provoca una guerra que abre accesos infernales y desestabiliza amenazas ya existentes. Confirma un mundo vasto con múltiples razas y ciudades mixtas o restringidas, pérdida del antiguo orden, dioses menores incapaces de restaurarlo, conflictos y pactos anteriores documentados en libros. Se desarrollan siete documentos nuevos de atlas, pueblos, conflictos, lecturas, expedición, amenazas y jefes; las cantidades, nombres, destinos individuales, geografía y momento exacto de reconocimiento son propuestas revisables. Consultar [auditoría de continuidad](02-auditoria.md). Mantener el alcance textual y A–G intactas.


## Sexta ronda — Ampliación de razas fantásticas

Dexo conserva los ocho linajes iniciales y pide orcos, felinos humanoides, dracónicos, enanos, gigantes de aspecto humano con triple altura y lagartos humanoides, además de más razas de fantasía. Se proponen diez incorporaciones (18 en total), seis asentamientos (38 en total), tres acuerdos y dos lecturas adicionales. Ver [fichas de razas](04-razas-fantasticas.md). Los nombres propios, proporciones, afinidades regionales, asentamientos y los cuatro linajes suplementarios son revisables. Los gigantes no son Titanes; los Durgan no reemplazan a Orvel. No se decide selección de raza ni cambios en las siete clases, el motor o Loot 2.0.


## Séptima ronda — Historia entre pueblos y gigantes no jugables

Dexo define que los Tharun son exclusivamente enemigos, NPC, personajes importantes u otros habitantes; no jugables. Solicita ampliar rivalidades e historia base y dejar la creación de libros para después. Resuelve definitivamente la opción de gigante jugable planteada en 0.6. [Gigantes](04-gigantes-tharun.md), [historia política](03-historia-antigua-y-reinos.md), [rivalidades](04-rivalidades-y-alianzas.md) desarrollan seis sociedades antiguas, catorce acontecimientos adicionales, vínculos para los 18 linajes, ocho acuerdos adicionales y cuatro facciones nuevas. Cuatro gigantes de referencia (NPC-020–023) son propuestas. Fechas, instituciones específicas y personajes siguen revisables. Se mantienen 38 asentamientos, cuatro continentes, dos archipiélagos, dieciocho razas, ocho exploradores y los cuatro retornos. Los dieciséis textos previos no se modifican; no crear nuevos libros hasta nueva indicación. Sin cambios de engine, assets o estadísticas.


## Octava ronda — Organización de la biblia y coordinación de agentes

Dexo pide organizar todo lo hablado por títulos y listas en el repositorio, y preparar una tarea independiente para Antigravity mientras Codex revisa. Se añade [entrada principal](README.md), diez catálogos temáticos y [guía de agentes](GUIA-AGENTES.md). Incluye las entidades registradas, separa nombres y claves técnicas, recoge compañeros y mascotas y minijefes observados en main@5b748e8 sin convertirlos automáticamente en canon; mantiene roles pendientes sin inventar nombres. Propuesta de encargo ARPG-008C2 aislado. Sin cambio narrativo sustantivo, libros nuevos, motor, merge ni tareas de código. Los documentos de raíz se conservan. Los nombres y acontecimientos previos mantienen estado revisable.

## Novena ronda — 21/12/2026: continuidad v0.9 con Godot
El propietario pide revisar TODO C y actualizar la historia. Decisiones explícitas registradas por C-20261221-004/006: elegir los 18 linajes para toda clase (incluido Tharun, revoca v0.7), humano neutral, reparto y figuras según biblia, memoria de mapas durante la sesión. Las diferencias físicas no implican bonificaciones ni prohibiciones de campaña. Los porcentajes de otros linajes se mantienen candidatos, no activos. Se preserva la v0.7 como registro histórico. El [anexo Godot](07-continuidad-godot.md) incorpora el inventario de C #543–552 y compara con entregas previas; admite las localidades, voces y patios como capa local provisional de la biblia, sin duplicar AS ni adjudicar sucesos nuevos al origen de los pueblos. A propone los puentes narrativos descritos con sus estados; Dexo conserva la decisión final. No se altera el año 700, 5 grandes dioses, 4 restituciones dormidas, reconocimiento tardío ni se escriben nuevos libros.
