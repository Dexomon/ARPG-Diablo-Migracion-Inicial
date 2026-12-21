# Linajes civiles de Edran

> Actualización posterior del propietario. [Linajes jugables](ENCARGO-C-LINAJES-JUGABLES.md) incorpora los 18 al creador de personajes. La reserva de Tharun para NPC sólo corresponde a esta primera etapa.

Primera implementación en los 25 pueblos de la partida normal. Hay 75 interlocutores estables y población de calle. Se pueden conocer los 18 linajes hablando con vecinos, incluso sin depender de a quién se vea caminar. Con E se lee el diálogo y con **Sobre este linaje** se despliega una nota. Los retratos son propuestas visuales de individuos, sin establecer apariencias obligatorias ni otorgar estadísticas.

![Muestras de los 18 linajes en Blender](lineages_c/linajes.jpg)

La lámina usa las mallas del juego con atuendos de muestra y alturas normalizadas para comparar las caras. La escala de los habitantes cambia en el juego. El render se preparó en Blender 4.3.2. La presentación y el movimiento en el motor quedan para revisión.

## Revisión de topónimos

Se indexaron los 47 documentos de la biblia v0.8. La referencia principal para la época y el mapa es la premisa H, con las correcciones de WORLD-002 y la correspondencia del apartado 5 del atlas. A–G son alternativas archivadas. El [mapa completo de los 25 pueblos](ENCARGO-C-PUEBLOS.md) enlaza las fuentes AS, PAC, REG y DIM de cada propuesta. Ninguno coincide literalmente con los 38 asentamientos AS. Los nombres locales siguen pendientes de aprobación editorial.

- r0, **Junco de Lúvara** sustituye a Junco de Sileva. Lúvara pertenece al oeste húmedo y los humedales de Sileva al litoral oriental. La tradición de los diques llegó con una cuadrilla de Salvia de Sileva.
- r2, **Paso del Doble Arco** sustituye a Paso de las Gradas. El puente local se inspira en el trabajo de los constructores del Valle de las Siete Gradas, en Eirvann. Se conserva el vínculo con PAC-012.
- Los otros 23 mantienen su nombre. Umbría de Alderoc, Patio de Oltar y Torno de Durgal aluden a comunidades de Nárvena. Posta del Tercer Pozo y Techos de Lana conservan vínculos de viaje con otras tierras. El acceso a la Hondura se limita a puestos de frontera. No se mueve ninguna capital ni se crea un nuevo asentamiento AS.

## Guía para encontrarlos

Cada fila recoge los tres contactos en el orden de sus identificadores locales. Los habitantes del mismo linaje pueden ejercer oficios diferentes. El actor conserva su linaje al volver a visitar el pueblo.

| Zona | Pueblo | Contactos y linajes |
|---|---|---|
| f0 | Saucebruma | Lina · Humanos / Roel · Vaelun / Ema · Lethari |
| h0 | Saucedal de Cal | Maela · Humanos / Berto · Humanos / Ona · Grivak |
| c0 | Umbría de Alderoc | Yria · Lethari / Vico · Mavari / Neli · Avarim |
| r0 | Junco de Lúvara | Dalma · Humanos / Suil · Sairen / Ibon · Kireth |
| m0 | Corteza Hueca | Aina · Elyndar / Nes · Orvel / Milo · Vaelun |
| f1 | Calderroja | Dara · Khorai / Nilo · Humanos / Bel · Durgan |
| h1 | Posta del Tercer Pozo | Rumi · Khorai / Zeda · Humanos / Hadra · Gharok |
| c1 | Viento de Laja | Oria · Avarim / Jano · Drakhen / Arel · Avarim |
| r1 | Acequia Alta | Mara · Lethari / Calen · Khorai / Del · Humanos |
| m1 | Sal de Cobre | Sima · Khorai / Navir · Lethari / Vera · Humanos |
| f2 | Nevaclara | Inés · Humanos / Udo · Nethren / Sol · Orvel |
| h2 | Patio de Oltar | Tura · Orvel / Meren · Nethren / Ivo · Humanos |
| c2 | Techos de Lana | Bren · Nethren / Dina · Nethren / Arlet · Humanos |
| r2 | Paso del Doble Arco | Garo · Tharun / Fara · Nethren / Luan · Humanos |
| m2 | Torno de Durgal | Pela · Durgan / Ruy · Orvel / Alia · Durgan |
| f3 | Broncealto | Ciro · Durgan / Alba · Humanos / Teo · Gharok |
| h3 | Patio de las Llaves | Eria · Grivak / Wen · Grivak / Vila · Humanos |
| c3 | Bajo de las Barcas | Rena · Sairen / Lucas · Humanos / Oriel · Zareth |
| r3 | Sello Partido | Bruna · Humanos / Lera · Lethari / Gal · Mavari |
| m3 | Tregua de Hierro | Paz · Orvel / Biel · Humanos / Nira · Durgan |
| f4 | Veloquieto | Ada · Humanos / Silo · Demares / Nara · Lethari |
| h4 | Umbral de los Huéspedes | Elia · Humanos / Tilo · Demares / Darael · Mavari |
| c4 | Cámara de la Vigilia | Gael · Demares / Rima · Orvel / Noé · Humanos |
| r4 | Baliza de Obsidiana | Lira · Sairen / Hugo · Humanos / Uma · Avarim |
| m4 | Nudo de Escoria | Sera · Durgan / Naim · Demares / Luz · Humanos |

## Modelos y límites

Se reutiliza el vestuario original, incluida la representación humana. El kit añade 17 cabezas, dos variantes sin astas o barba, siete cuellos, tres colas móviles, una pezuña reutilizada en ambos pies y una vara de agrimensor. Garo ocupa el espacio de medición al norte del puente, lejos del circuito de caminantes. Su escala vertical es triple. La barba, el mandil y la vara se inspiran en el agrimensor de tharun-civil. La versión nueva usa el esqueleto articulado de los aldeanos para conservar los gestos. Los dos modelos anteriores quedan intactos.

Los cuerpos siguen compartiendo la estructura humanoide. Falta validar el contacto de pies, las colas al girar, la posición de la vara, las manos, la legibilidad de los rótulos y el coste de grupos en cámara. Esta etapa no habilita selección de raza, cambios a las clases, modificadores de combate, reputación, encargos ni variantes hostiles. El piloto Tharun sigue reservado a NPC.

## Reproducción y evidencias

Desde godot-prototype se ejecutaron los siguientes comandos.

```sh
python3 -B tools/lineages_c/forge.py
python3 -B tests/integration_qa_v2/encargo_lineages.py
python3 -B tests/integration_qa_v2/encargo_villages.py
blender -b -t 6 --python-exit-code 1 -P tools/lineages_c/gallery.py
```

Reconstrucción idéntica del GLB, 31 mallas y 20.208 triángulos en la biblioteca completa. Se comprobaron las coordenadas UV, posiciones, normales, cobertura de contactos y cotas de altura de cinco linajes. El recorrido estático alcanza los 75 contactos, incluido el nuevo punto de Garo, las 199 fachadas y las 25 salidas. En una copia temporal de la distribución 2ea54619 con el diferencial completo desde 7a4168bd, 34/34 scripts de integración Python aprobaron. Para repetir en la copia ensamblada, ejecutar `for t in tests/integration_qa_v2/*.py; do python3 -B "$t" || exit 1; done`. Las comprobaciones de biblia y regeneración requieren el árbol fuente.

Para A quedan las siguientes verificaciones tras importar los activos en la copia ensamblada.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/encargo_lineages.gd
godot --headless --path . --script res://tests/integration_qa_v2/encargo_villages.gd
godot --headless --path . --script res://tests/integration_qa_v2/encargo_live_acceptance_a.gd
```

Visitar r2, h3, c1, m0 y h4 en pantalla. Hablar con Garo y comparar su tamaño con los postes, probar el desplegable y cerrar varias veces con Esc. Volver al mapa y comprobar que los marcadores y el grupo enemigo siguen donde estaban. La verificación de A del bloque anterior no cubre esta ampliación.

## Plan previo y próximos lotes

Las propuestas que siguen conservan el diseño de #546 como referencia. Los primeros modelos civiles y su reparto se implementaron arriba. La afiliación, actores hostiles y encuentros permanecen pendientes de coordinación.

### Orden de producción

1. **P0 · Identidad de los actores.** Separar linaje, facción, rol, actitud, escala y momento de campaña. El linaje identifica anatomía y presentación. Las relaciones y órdenes del encuentro deciden la hostilidad. Comprobar que dos personajes del mismo linaje pueden reaccionar de manera opuesta y que un civil nunca se incorpora por accidente a una oleada.
2. **P0 · Piloto de las Gradas.** Revisar los identificadores existentes tharun-civil y tharun-corona de scripts/asset_core/asset_catalog.gd con arte antes de fabricar variantes. Validar malla, esqueleto, altura real, paso, cámara, alcance, apoyo y lectura del ataque. Reservar espacio junto al puente de r2 antes de colocar un adulto de 5,1–5,7 m. Los Tharun quedan fuera de la creación de personajes.
3. **P1 · Lotes regionales.** Probar primero un habitante de cada morfología con pose, desplazamiento, giro, conversación y vestimenta. Para cada rol hostil aprobado añadir anticipación, golpe, recuperación, impacto y muerte. Revisar ambos niveles de detalle y carga simultánea por zona. Evitar reemplazar a los tres contactos de un pueblo sin conservar su resident_id.
4. **P1 · Historia y encuentros.** Vincular aliados, enemigos y encargos a evidencia de campaña. Las primeras visitas deben seguir siendo comprensibles si cambia el orden de exploración. Antes de integrar en partidas medir coste por grupo, colisiones, selección de objetivo, telegráficos y retorno al guardar.

### Matriz de presencias posibles

| ID | Linaje | Lugar de prueba | Rasgo o trabajo a validar |
|---|---|---|---|
| RAZ-001 | Humanos | h0 | Transporte de grano y variedad de cuerpos y oficios |
| RAZ-002 | Orvel | m2 | Postura compacta y herramientas de galería |
| RAZ-003 | Lethari | c0 | Orejas móviles, escucha y trabajo a baja luz |
| RAZ-004 | Sairen | r0 | Redes, humedad y buceo limitado |
| RAZ-005 | Khorai | h1 | Placas de piel y manejo de cántaros |
| RAZ-006 | Avarim | c1 | Equilibrio y membranas sensoriales en altura |
| RAZ-007 | Nethren | c2 | Aislamiento y movimiento con ropa de invierno |
| RAZ-008 | Demares | h4 | Diversidad corporal, intérpretes y refugiados |
| RAZ-009 | Gharok | h1 | Caravanas, colmillos, proporciones y cargas |
| RAZ-010 | Mavari | c0 | Equilibrio, cola y comunicación en pasarelas |
| RAZ-011 | Drakhen | c1 | Cuernos, cola, esmaltes e instrumentos |
| RAZ-012 | Durgan | m2 | Bancos de trabajo bajos y herramientas de precisión |
| RAZ-013 | Tharun | r2 | Puente de doble escala y tránsito mixto |
| RAZ-014 | Zareth | r0 | Viajeros del delta, cola y conductos de agua |
| RAZ-015 | Grivak | h3 | Cerrajería, escala de mostradores y representación gremial |
| RAZ-016 | Vaelun | m0 | Patas, cornamenta cuando corresponda y gálibo de senderos |
| RAZ-017 | Kireth | r0 | Visitantes de Ssar-Keth, antenas y articulaciones |
| RAZ-018 | Elyndar | m0 | Injertos, follaje y apoyo de estructuras radiculares |

### Quién puede combatir

- En r2, el Consejo de las Gradas (FAC-017) mantiene la infraestructura. Tras EVE-004 el mando de la Compañía de la Corona de Hierro (FAC-018) acepta la oferta del Arquitecto. Preparar una patrulla concreta y una alternativa civil. Respetar a los clanes que se retiran.
- En la Hondura, contrastar la Custodia del Umbral Interior (FAC-015) con una incursión identificada de un dominio expansionista. Preservar auxilio, refugiados y la colaboración con custodios de puertas (FAC-009).
- Para los demás linajes, aprobar primero la afiliación y el objetivo de cada unidad. FAC-007 admite agentes de distintos orígenes. La presión política sobre talleres o caravanas no convierte automáticamente en enemigos a sus miembros.
- Separar fauna, constructos, muertos y entidades de los linajes conscientes. El Coloso de Magma es un guardián mineral. El Dragón Ancestral tiene una identidad independiente de los Drakhen. Las restituciones requieren el aprendizaje previsto de Veyr y los jefes mantienen su función de evidencia.

Fuentes de continuidad en la biblia v0.8. [Linajes](../../docs/world/catalogos/04-razas.md), [pactos y facciones](../../docs/world/catalogos/06-civilizaciones-facciones-guerras.md), [Tharun](../../docs/world/04-gigantes-tharun.md), [rivalidades](../../docs/world/04-rivalidades-y-alianzas.md), [amenazas](../../docs/world/05-amenazas-y-hondura.md) y [jefes](../../docs/world/06-bosses-y-revelaciones.md).
