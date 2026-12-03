# PAS-02 — Laboratorio del Atlas de disciplinas

Rama de entrega a partir de `main@7e6ab43`, con PAS-01 integrado. El punto de entrada es [atlas-lab/index.html](../atlas-lab/index.html). Servir desde la raíz por HTTP local o HTTPS para disponer de Web Crypto.

```sh
python -m http.server 3000 --bind 127.0.0.1
```

Abrir `http://127.0.0.1:3000/atlas-lab/`. El piloto contiene siete raíces y los 120 nodos del catálogo aprobado. El selector **Estrés · sintético** construye un catálogo separado con 28 regiones, 1.680 asignables, siete raíces y 4.818 conexiones. Las etiquetas de muestra y su topología sólo se usan para evaluar escala.

## Recorrido

1. Seleccionar clase. La cámara parte de su raíz. Acercar con rueda, pellizco o botones; arrastrar para recorrer, pulsar el minimapa para saltar y usar **Ver todo** para encuadrar. Con foco en el mapa, las flechas desplazan y las teclas +/− cambian el zoom.
2. Buscar por nombre, ID o disciplina y combinar los filtros. El filtro de clase identifica el territorio de origen. Las regiones sin raíz aparecen como compartidas. El índice nativo permite inspeccionar cualquier resultado con teclado. Los filtros atenúan los demás nodos en el mapa. **Ficha** lleva al panel de detalle, también en móvil.
3. Inspeccionar coste individual, coste acumulado de ruta, saldo y gasto. El contorno identifica la selección y el anillo discontinuo señala un objetivo. Los símbolos distinguen tipos. Las líneas y sus trazos diferencian conexiones asignadas, disponibles, bloqueadas, planificadas y la ruta prevista. Marcar un objetivo conserva el saldo. Comprar cada posición requiere **Asignar nodo**. Si reembolsar rompe una conexión o un requisito, el núcleo devuelve el motivo y la instantánea anterior sigue vigente.
4. Usar recibos de nivel, campaña o endgame mediante el botón de progresión. Cada personaje de laboratorio empieza con tres recibos de nivel y dos referencias de joya experimentales. Para una maestría, adquirir el nodo y sus requisitos, elegir la opción y pulsar **Aplicar elección**. En un engarce, usar ese mismo control para insertar o retirar una referencia. Reiniciar devuelve las asignaciones y conserva los objetivos según PAS-01.
5. **Exportar** coloca la configuración en el campo JSON. Copiarla para conservarla tras cerrar la página. Para restaurar, seleccionar el mismo catálogo y personaje de laboratorio, otorgar los recibos de respaldo, pegar y pulsar **Importar**. La autoridad se construye en la sesión. Las exigencias de identidad, clase, versión, huella, restricciones y presupuesto se validan en PAS-01. Los cambios de clase o modo conservan en memoria las sesiones durante la visita.

## Implementación

El visor consume la topología inmutable y los comandos públicos de PAS-01. Para pintar las posiciones comprables sólo ensaya la compra pura de vecinos de la asignación activa. El dibujo reutiliza el layout, las referencias de aristas, el minimapa estático y los conjuntos de estados. La selección consulta la ruta con `quote`. Mover la cámara sólo solicita un cuadro Canvas 2D; los eventos de un mismo cuadro se agrupan. Se descartan nodos y conexiones por sus límites visibles y se reducen los símbolos al alejar. El recorrido de descarte sigue siendo lineal en la topología. La distribución se calcula a partir de las regiones y su tamaño sin fijar el número total de posiciones. El escenario medido llega a 1.687.

## Pruebas y mediciones

```sh
node --test --test-isolation=none tests/*/*.test.mjs
python tools/passives-v2/view-smoke.py
```

El smoke usa Playwright y Chromium instalados. `CHROMIUM_PATH` permite seleccionar otro ejecutable. `ATLAS_SCREENSHOTS=1` conserva capturas de escritorio y móvil en el directorio temporal. Se comprobaron filtros combinados, consulta, objetivos, compra, devolución, maestría, engarce, recibos, reinicio, exportación e importación, rechazo por personaje y catálogo incorrectos, conservación de sesiones y ausencia de escrituras en localStorage. En ambos tamaños se verificaron los 1.687 nodos dentro del área visible al encuadrar. En escritorio se ejercitaron rueda y arrastre; en móvil, un gesto de dos contactos.

Node v24.22.3 pasó **152/152** pruebas, incluidas las 148 previas y cuatro específicas del visor. Chromium headless 156.0.8078.79 ejecutó ambas configuraciones en el mismo host Linux Cloud. El benchmark alterna movimientos por teclado en la vista general durante 75 cuadros consecutivos; descarta los primeros 15. También selecciona 40 objetivos en el índice y descarta los primeros diez. La latencia mide desde la entrega del evento al siguiente callback de cuadro, después del dibujo programado. El heap corresponde al JS utilizado en dos instantes, primero en piloto y después en estrés. Incluye objetos todavía pendientes de recolección.

| Entorno | FPS | Cuadro mediana / p95 | Mover p95 | Seleccionar p95 | Heap piloto / estrés |
|---|---:|---:|---:|---:|---:|
| Escritorio 1440×900 | 60.0 | 16.7 / 16.7 ms | 17.5 ms | 17.8 ms | 4.60 / 8.80 MiB |
| Móvil emulado 390×844 | 60.0 | 16.7 / 16.8 ms | 18.4 ms | 17.9 ms | 4.36 / 7.99 MiB |

El entorno emula tamaño y eventos táctiles en Chromium de escritorio. Quedan pendientes la fluidez sostenida, la memoria total del proceso, la latencia física hasta pantalla y la legibilidad con lector de pantalla y Android real. La expansión de contenido, efectos e integración sigue en PAS-03/04/05.
