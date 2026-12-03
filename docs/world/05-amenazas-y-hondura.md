# WORLD-005 — El Infierno, criaturas y contención

**Revisión 0.5 · Primer contrato narrativo de amenazas.** Dexo confirma que existen demonios del Infierno, monstruos variados y enemigos anteriores a la guerra; Sárevan los reúne o debilita las defensas que los contenían. No se presupone enemigo universal por especie o lugar de nacimiento. No modifica combate, loot ni IA.

> **Continuidad 0.7:** Los [gigantes Tharun](04-gigantes-tharun.md) son personas mortales, no Titanes o bestias por defecto; pueden ser civiles, aliados, soldados hostiles o jefes según afiliación. No son jugables. La [historia política](03-historia-antigua-y-reinos.md) y [rivalidades](04-rivalidades-y-alianzas.md) explican conflictos anteriores al regreso.

## 1. La Hondura (DIM-001)

«Infierno» es el nombre común de un ámbito distinto del mundo material, con sus propias geografías, dominios y seres conscientes. La Hondura es un nombre de trabajo de cartógrafos y custodios. No es necesariamente el lugar de destino de toda persona fallecida ni el producto de Sárevan. Existía antes de su fuga. No se define aún su origen, cosmología completa o número de estratos; distinguir de los Titanes, dioses menores y cultos mortales.

Los accesos requieren puntos de contacto y anclajes específicos. Algunas puertas permanecieron selladas durante siglos mediante protocolos locales; otras permiten tránsito regulado. Sárevan sabe remodelar estructuras y altera interfaces de ciertas puertas al escapar, aprovechando mantenimiento desigual y pactos fragmentados. Su facultad no abre todas las puertas arbitrariamente: requiere acceso, materiales, agentes o autoridad de dominio, y se debilita ante anclajes titánicos. La fuga inicia incursiones; distintas áreas sufren escaladas en días, semanas y meses. Algunas puertas no se abren y algunas comunidades infernales resisten sus proyectos.

Las sociedades de ambos lados reaccionan de manera distinta. Dominios hostiles pueden negociar con él para ampliar territorio, prestigio o rutas. Otros rechazan la subordinación; FAC-015 representa solamente una asociación que busca tránsito seguro y autonomía. Un Demar civil, un combatiente de una legión y una bestia de la Hondura no son el mismo perfil. Separar conflicto y naturaleza.

## 2. Cómo se contenían las amenazas antes de la guerra

| Familia | Antes del año 700 | Cambio tras la fuga |
|---|---|---|
| Fauna terrestre peligrosa (lobos, arañas, murciélagos) | Cercas, vigilantes, senderos, conocimiento de hábitat, acuerdos de caza | Desplazamiento y pérdida de patrullas; la mayoría no recibe órdenes de Sárevan |
| Depredadores enormes y dragones | Zonas de exclusión, tributos o acuerdos locales en casos inteligentes, órdenes de cazadores, rutas alternativas | Incursiones y competencia por territorio; algunos individuos aceptan alianzas, otros actúan solos |
| No muertos y vestigios | Sepulturas protegidas, custodios, rituales de contención finita, acceso restringido a criptas | Se interrumpen cuidados, algunos sellos alterados; no toda nigromancia es hostil |
| Guardianes animados y constructos | Funciones delimitadas de protección, minería, anclajes, edificios o caminos | Estructura reconfigurada por Sárevan/agentes o protocolos desordenados; otros siguen neutrales |
| Criaturas del Infierno | Puertas selladas, patrullas, pactos de tránsito y protocolos de defensa | Incursiones desde puertas afectadas, ejército de determinados dominios; otros refugian o rechazan la guerra |
| Grupos mortales armados | Rivalidades, saqueo, guerras regionales, guardia o conflictos de propiedad | Nuevas alianzas, captura de rutas y rupturas de treguas; no se convierten mágicamente todos en un mismo bando |
| Élite y minijefe | Individuos poderosos, guardianes o jefes locales con razones propias | Algunos reciben promesas, materiales o conocimiento de Sárevan, otros ya eran peligrosos. No convertir título de dificultad en identidad moral |

El jugador puede conocer métodos de defensa previos mediante los pueblos, contratos, arquitectura y relatos. Cuando se rompen, la geografía de combate cambia: rutas antes patrulladas quedan sin vigilancia, puertas y cuevas se vuelven peligrosas, campamentos protegen evacuación. No hace falta simular simultáneamente toda la actividad. Los estados antes/después del año 700 son cambios de campaña propuestos. El combate repetible no multiplica seres históricos.

## 3. Jefes y modelos

La inspección estática de js/main.js confirma cinco nombres base en BOSSES, sus habilidades en bossTick y su presencia en rutas antiguas y repetibles. [Tabla de historias y Veyr](06-bosses-y-revelaciones.md) asigna significados provisionales. No se considera a todos los mini-jefes existentes entidades históricas únicas: sus nombres se generan con combinaciones de MJN/MJS. Antes de crear modelos nuevos, diseñar silueta, comportamiento, territorio y señal legible, y verificar existencia de modelo/código y contratos. No reutilizar recursos distintivos de otros juegos. La batalla contra un gran Titán o una divinidad no es obligatoria sólo porque existe en lore.
