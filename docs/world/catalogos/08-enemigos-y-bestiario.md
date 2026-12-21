# 08 — Enemigos, jefes, fauna y seres míticos

**Biblia v0.8 · Vista de consulta.** Distinguir enemigos observados en código de especies y antagonistas narrativos propuestos. Los nombres inéditos de v0.1–0.7 permanecen provisionales salvo directrices expresas del propietario. Si una ficha cambia, actualizar la fuente y esta vista en la misma revisión. No son datos ejecutables.

## Jefes del prototipo y papel propuesto en H

| ID | Índice / nombre efectivo | Zona | Ataque | Historia y evidencia |
| --- | --- | --- | --- | --- |
| BO-001 | 0, Rey Esqueleto | Bosque Maldito; cripta bajo un tramo de Lúvara | Levanta esqueletos, límite local de auxiliares | Custodio antiguo de sepulturas, reanimación de un vínculo de servicio, identidad previa pendiente. Peligroso antes por fallos de mantenimiento; tras la guerra una protección cede. En su recinto, recuperar una inscripción o testimonio con sujeto/destinatario. LNG-002. |
| BO-002 | 1, Matriarca Araña | Desierto de Ceniza; galerías de Meral en Neral | Abanico de proyectiles | Especie territorial adaptada a cavernas de meseta, desplazada por excavaciones y falta de protección. No habla Veyr: el registro de la entrada del Archivo de las Terrazas quedó inaccesible por su presencia. LNG-004. |
| BO-003 | 2, Coloso de Magma | Cumbres Heladas; cámara volcánica bajo Umbral | Áreas de magma señaladas | Guardián mineral de talleres y anclajes antiguos, no un Titán. Riesgo anterior contenido por aislación y mantenimiento. Una interfaz alterada lo hace atacar a visitantes. Tras desactivarlo/derrotarlo queda accesible la fórmula de límite. LNG-003. |
| BO-004 | 3, Señor del Vacío | Ciudadela Caída; fortaleza en una ruta de Dos Riberas | Teletransporte local y nova | Entidad infernal que entró por un acceso afectado en la fortaleza y pactó con un grupo local. Protege documentos de obligaciones que permiten distinguir consentimiento de subordinación. LNG-005. |
| BO-005 | 4, Dragón Ancestral | Abismo Infernal; recinto límite accesible desde Sileva | Abanico de proyectiles/aliento | Bestia extraordinaria asociada a un hábitat de límite, con historia anterior al retorno. Puede no seguir a Sárevan. Su dominio bloquea la vía de agua y el registro del anclaje de recuperación; se propone que el recinto sea una zona de contacto, no que Sileva sea el Infierno entero. LNG-006. |

Vhor de la Corona de Hierro (NPC-021) es candidato a futuro jefe Tharun, no sexto índice ya implementado.

## Minijefes / únicos de zona del prototipo

SEC en js/main.js (línea 1305 de base main 5b748e8): índice de zona y clave de ataque histórica, no IDs editoriales BO nuevos. Sus nombres y biografías todavía no se adoptan como canon de Edran. No confundir con únicos equipables de Loot 2.0.

| Nombre visible | Zona | Clave SEC |
| --- | --- | --- |
| Gorak el Devorador | Bosque Maldito (0) | `ring` |
| Madre Telaraña Ysilde | Bosque Maldito (0) | `summon` |
| El Heraldo de Ceniza | Desierto de Ceniza (1) | `slam` |
| Nashira la Ardiente | Desierto de Ceniza (1) | `ring` |
| Skarn Rompehielos | Cumbres Heladas (2) | `slam` |
| La Dama Escarcha | Cumbres Heladas (2) | `summon` |
| Lord Malkeron | Ciudadela Caída (3) | `ring` |
| El Cantor Hueco | Ciudadela Caída (3) | `summon` |
| Vorthas el Antiguo | Abismo Infernal (4) | `slam` |
| Zyra Corazón Negro | Abismo Infernal (4) | `ring` |


## Cuatro tipos técnicos comunes

BIO y tyMod (líneas 406–416): arquetipos de combate, no cuatro especies biológicas.

| Clave histórica | Lectura de ataque/movimiento | Propuesta de activo |
|---|---|---|
| grunt | Enemigo base | Humanoide, criatura u otro según zona y facción |
| rusher | Rápido, aproxima distancia | Lectura de velocidad y embestida |
| arq | Mantiene distancia y dispara | Arquero o atacante a distancia |
| brute | Robusto, lento, más grande | Enemigo pesado; gigante sólo si relato y escala lo justifican |

## Familias narrativas

| Familia | Contención anterior | Tras la fuga |
| --- | --- | --- |
| Fauna terrestre peligrosa (lobos, arañas, murciélagos) | Cercas, vigilantes, senderos, conocimiento de hábitat, acuerdos de caza | Desplazamiento y pérdida de patrullas; la mayoría no recibe órdenes de Sárevan |
| Depredadores enormes y dragones | Zonas de exclusión, tributos o acuerdos locales en casos inteligentes, órdenes de cazadores, rutas alternativas | Incursiones y competencia por territorio; algunos individuos aceptan alianzas, otros actúan solos |
| No muertos y vestigios | Sepulturas protegidas, custodios, rituales de contención finita, acceso restringido a criptas | Se interrumpen cuidados, algunos sellos alterados; no toda nigromancia es hostil |
| Guardianes animados y constructos | Funciones delimitadas de protección, minería, anclajes, edificios o caminos | Estructura reconfigurada por Sárevan/agentes o protocolos desordenados; otros siguen neutrales |
| Criaturas del Infierno | Puertas selladas, patrullas, pactos de tránsito y protocolos de defensa | Incursiones desde puertas afectadas, ejército de determinados dominios; otros refugian o rechazan la guerra |
| Grupos mortales armados | Rivalidades, saqueo, guerras regionales, guardia o conflictos de propiedad | Nuevas alianzas, captura de rutas y rupturas de treguas; no se convierten mágicamente todos en un mismo bando |
| Élite y minijefe | Individuos poderosos, guardianes o jefes locales con razones propias | Algunos reciben promesas, materiales o conocimiento de Sárevan, otros ya eran peligrosos. No convertir título de dificultad en identidad moral |

Los lobos, arañas, murciélagos y dragones mencionados son ejemplos de fauna/amenaza, no catálogo de especies terminado. La nigromancia no es necesariamente hostil. El Coloso de Magma es un guardián mineral, no Titán ni Tharun. Los Drakhen no se equiparan al Dragón Ancestral. Los Demares conscientes no son bestias por ascendencia. Enemigos mortales pueden pertenecer a cualquier linaje y facción concreta; seres míticos, monstruos, animales, flora y dominios infernales necesitan fichas posteriores.

Fuentes: [amenazas y Hondura](../05-amenazas-y-hondura.md) · [jefes](../06-bosses-y-revelaciones.md) · [gigantes](../04-gigantes-tharun.md) · [código](../../../js/main.js).

## Familias actuales en Godot

El [inventario de continuidad](../07-continuidad-godot.md#bestiario-y-facciones) registra las 22 familias técnicas activas con propuestas de identidad. Conserva BO-001–005 y no convierte especies conscientes en facciones enemigas.
