# GODOT-085C · Camino al mundo y encuentros de Edran

Entrega de C para integrar por A desde `feat/godot-085c-roadside-encounters` sobre 135A.1 (`8c7e17dc982abeb20efc4661fcfd436f69680ede`). Sin promoción a la rama jugable.

[Lista de los 105 encuentros, con desenlaces](landscapes_c/encuentros.md) · [Galería de modelos en Blender](landscapes_c/viajeros.jpg) · [Seis esquinas en WebGL 2](landscapes_c/bordes.jpg)

## Recorrido

1. Desde la plaza del Refugio, bajá por la avenida hasta la puerta sur con faroles verdes. El minimapa indica **Mundo**. Pulsá **E** en el umbral, en `(0, 0, 36)`. Se retiró el arco interior y sus dos obstáculos.
2. El Mapa de Edran muestra los cinco destinos de entrada y los siete nombres de la región seleccionada. Elegí el acto I y confirmá **Sendero de las Raíces**. Se conservan las restricciones de nivel y las rutas de viaje.
3. Buscá a los viajeros junto a las rutas. La burbuja del mapa aparece al explorar su casilla. Usá **E** para leer el pedido. Podés irte sin aceptarlo. Al aceptar aparece una guía de camino y una cruz en el mapa si ya exploraste el destino.
4. Interactuá con el objeto o derrotá a los integrantes del grupo indicado. Volvé al viajero para ver el desenlace y cerrar el pedido. Se puede retomar otro pedido hablando con su personaje.

## Integración y alcance

- **Regiones.** El catálogo de nombres de campaña coincide con los datos de las 35 regiones V2. La tarjeta, el listado, la confirmación y los rótulos usan el nombre de presentación. El diagrama utiliza los nombres breves. Los ID internos siguen iguales.
- **Bordes.** En las 35 regiones con paisaje, las cajas físicas conservan la navegación y el bloqueo. La superficie visible pasa a taludes irregulares con materiales regionales. `banks.gd` agrupa sectores de 12 × 12, usa una máscara de ocho vecinos y subdivide únicamente el borde. El material mezcla el suelo al pie de la pendiente. Los recintos urbanos y el modo técnico sin paisaje conservan su tratamiento. No se abren atajos a través de la montaña.
- **Campamentos y arquitectura.** `planner.gd` busca repisas cerca de grupos reales, con hasta tres campamentos separados, una posada y una ruina donde hay espacio. Hay cinco diseños de empalizada según la facción del grupo, con variante regional si se desconoce. Son estructuras escénicas sin interior jugable ni colisión nueva. No se crean enemigos ni recompensas adicionales.
- **Historias.** Tres pedidos por región, hasta dos disponibles por visita según espacio y grupo apto. Hay 19 de investigación, 19 de combate, 15 de recogida, 15 de reparación, 14 de encendido, 12 de señalización y 11 de rescate. Cada uno tiene título, oficio, petición, objetivo y desenlace propios. Comparten siete mecánicas. El sistema reutiliza el vestuario modular de los residentes y mantiene las identidades fijas del pueblo.
- **Autoridad.** El plan parte del componente accesible de la entrada y reserva puertas, sitios, piedra, piezas de escenografía y población. Usa un generador local por semilla y región. En campaña también recibe una variación por salida. Ignora refuerzos posteriores para que no cambien los pedidos. La guardia consulta las bajas de la expedición correspondiente e ignora jefes y eventos preexistentes. No se ofrece sin un grupo seleccionable.
- **Estado.** `encounters.gd` administra aceptación, objetivo, regreso y cierre. La guía recalcula distancias al elegir o cambiar de objetivo. Los mapas consultan las marcas cuando se redibujan. Campaña y Expediciones usan sus respectivos controladores de pausa. El registro vive en memoria durante la expedición. Al iniciar otra o recargar se pierde. No se serializa ni concede oro, XP, botín o crédito de misión. Los objetos de encargo son visuales.

## Pruebas ejecutadas fuera de Godot

El parche se aplicó con `git apply --check` y `git apply` sobre una copia aislada del paquete `play/godot` en `971b9747fdab60c25e51bd0897a6b4c016c5e7ac`. No se modificó esa rama. Los archivos del cambio no se superponen con el diferencial de 136A en `dea3162e` respecto de 135A.1.

| Control | Resultado |
| --- | --- |
| Scripts Python de integración sobre la copia | 23/23 con salida 0 |
| Refugio | 5 GLB y plano reproducibles, 16 umbrales, 11 marcadores activos, 4 puertas y plaza alcanzables sobre pavimento |
| Datos | 35 nombres V1/V2 coincidentes, 105 historias distintas, lista Markdown idéntica al catálogo |
| Arte | 18 modelos en el GLB reproducible, 16.630 triángulos en total, índices, normales, colores y dimensiones revisados |
| Geometría de referencia en Python | 256 máscaras, 20.736 muestras de vértice, 18.432 pares de bordes compartidos |
| Chromium y SwiftShader | 45 muestras de materiales y 6 esquinas con desplazamiento de vértices, sin errores WebGL. La lámina de esquinas se reprodujo con el mismo SHA-256 |
| Inspección estática | 141 referencias directas únicas resueltas en el paquete, delimitadores y declaraciones revisados, `git diff --check` limpio |

Para reproducir desde la raíz del proyecto Godot, con las herramientas ya disponibles en Cloud, ejecutar los generadores en una copia de trabajo. Los comandos de arte vuelven a escribir las láminas.

```bash
set -e
python3 -B tools/refuge_c/build.py
python3 -B tools/landscapes_c/roadside.py
python3 -B tools/landscapes_c/encounter_list.py
for check in tests/integration_qa_v2/*.py; do python3 -B "$check"; done
blender -b -t 5 -P tools/landscapes_c/gallery.py -- --roadside
python3 -B tools/landscapes_c/surfaces.py
python3 -B tools/landscapes_c/surfaces.py --banks
```

## Pendiente para A antes de integrar

Por indicación del propietario, C no ejecutó Godot. Las láminas son muestras de Blender y de geometría sintética en WebGL 2. Falta comprobar importación, compilación de GDScript y shaders, entrada real, apariencia y rendimiento en el motor.

```bash
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/integration_qa_v2/roadside.gd
godot --headless --path . --script res://tests/integration_qa_v2/landscapes.gd
godot --headless --path . --script res://tests/ui/playtest_integration_smoke.gd
```

- Verificar en campaña y Expediciones la guía, conversación, cancelación, cambio de objetivo y entrega única. Repetir una visita con invocaciones, comprobar que un superviviente impide cerrar la guardia y que las bajas anteriores siguen contando.
- Probar los cinco actos, los nombres extensos en ventana pequeña y el regreso al Refugio. Comparar la esquina de la captura en la entrada de f0 desde ambos lados. Revisar sombras, clipping, pies de las estructuras, legibilidad de los carteles y colisiones en curvas.
- Medir tiempos de carga y de cuadro con la densidad habitual. Comprobar la interacción junto al botín, cofre, piedra y accesos. Verificar que comerciantes, diario, guardados y contratos sigan funcionando antes de promocionar.
