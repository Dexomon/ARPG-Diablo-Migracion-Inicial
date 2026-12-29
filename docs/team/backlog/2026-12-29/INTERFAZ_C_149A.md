# Edran · Segunda pasada visual para C

29/12/2026 · A · Complemento de [GODOT-135C y 136C](../../COLA_PERMANENTE_BC.md). Revisar primero la fuente [149A en #586](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/586) y el manifiesto aprobado en `play/godot`. Si ya evolucionó la base, revisar el diferencial. Mantener entregas previas e instrucciones directas de Dexo. No exigir rebase de una rama activa.

## Qué ya existe

A reutilizó la ciudadela, fuentes, colores y emblemas de Obsidiana e incorporó tres recursos vectoriales originales para bordes, cabeceras y botones. Están en `assets/edran_149a/` dentro del proyecto. Mantener la composición del inventario, el tamaño lógico de casillas y los gestos del comercio. Conservar el atlas y sus destinos. Las referencias externas orientan jerarquía, legibilidad, tono y material. No trasladar imágenes, textos, sistemas de tienda ni personajes de otros juegos.

El cambio alcanza portada, salón de personajes, opciones, espera al iniciar la partida, pausa, ficha, habilidades, diario, conversaciones, objetivo del HUD, comercio y cabecera de las piedras. No hay arte individual de carga para cada región ni retratos nuevos para todos los habitantes. La transición inicial es estática y usa la ciudadela. No existe cooperativo ejecutable. El [estudio de juego en grupo](COOPERATIVO_149A.md) queda en análisis por pedido de Dexo.

## Orden de trabajo

Usar las rutas reservadas de 135C para las tres primeras verificaciones, y 136C para la última. Respetar dependencias y conservar los bloques en curso. Entregar cada mejora por PR con consumidor real identificado. Si una ruta compartida de A, D o G necesita edición, dejar el adaptador y la integración exacta documentados para A. No marcar como jugable un componente aislado. No publicar directamente en play/godot.

### 135C · Foco, texto y lectura en movimiento

- Comparar una misma partida en 960×540, 1280×720, 1366×768 y 1920×1080. Verificar entrada con teclado, ratón y controles táctiles donde existan. Registrar dispositivo, escala de pantalla, resolución lógica y física.
- Probar Esc → Opciones → Gráficos → Volver, Esc → Admin → nivel 70 → K, cambiar la sexta habilidad por una superior permitida, equipar, volver sin reiniciar y comprobar otra clase. Verificar que el ornamento jamás reciba puntero o foco. En 960×540 el selector de combate está dentro del desplazamiento y debe verse al enfocarlo.
- Probar el nombre y rango de Paragon más largos admitidos. Si cambia el texto y no el ancho, revisar que la cartela siga dejando aire a ambos lados. En caso de recorte, asegurar que la información completa pueda leerse tanto con ratón como en táctil.
- Verificar que el fondo del objetivo permita leer tres líneas en nieve, bosque y suelo iluminado. El objetivo debe mantener el toque que abre el diario, la guía y el texto completo ya expuesto en la ayuda. Evitar colisiones con minimapa, objetivo enemigo y racha. D y G conservan el arte y el HUD de eventos.

### 135C · Diálogos y oficios

- Inventariar retratos confirmados en `scripts/presentation_v2/npc_portraits/portrait_catalog.gd`. Comprobar identidad, recurso disponible, nombre y retrato al abrir y cambiar de interlocutor. En ausencia de identidad visual usar la insignia de oficio disponible o dejar solo el nombre. No asociar una cara incorrecta.
- Comparar el aviso de campaña y los servicios con la charla inferior de viajero o vecino. En pantalla amplia probar la posición del retrato junto al nombre. En pantalla chica dar prioridad a la frase, respuesta y cierre. Hacer scroll con un texto largo y volver a la primera línea al cambiar de persona. Conservar el orden de foco, las revisiones y las acciones validadas por el diario.
- Verificar mercader, herrero y joyero con oferta vacía, nombres largos, inventario lleno, venta protegida y cambio de pestaña. Mantener precio, moneda, comparador y confirmación dentro del área visible. Probar que la cuadrícula, la ayuda y arrastrar para vender siguen funcionando. No cambiar tablas de precios ni reglas de botín.

### 135C · Transiciones

- Registrar la duración real de entrada en Windows y Android. Distinguir primer arranque y caché caliente. Confirmar que el primer cuadro muestra la ciudadela antes de cargar. Probar volver al título, Continuar y repetir con Admin. Revisar el retorno si falla la carga sin dejar controles bloqueados.
- Identificar qué viajes existentes tienen una espera perceptible antes de solicitar más arte. Proponer el nombre canónico del destino y una imagen propia ya disponible para cada acto. Usar la ciudadela cuando no haya una pieza confirmada. Evitar retrasos deliberados, porcentajes ficticios y pantallas que tapen un combate activo.

### 136C · Mapa y diario

- Verificar las dos pestañas del teletransportador y las señales de destino actual, descubierto y bloqueado. Conservar los 25 pueblos, 5 refugios y 35 regiones, los permisos de la partida normal y la excepción temporal de Admin. No cambiar la topología ni habilitar viajes por mostrar un marcador.
- Confirmar que el objetivo activo, bloqueado o terminado se distingue sin depender exclusivamente del color. Revisar que no desaparezcan los títulos largos, el contador, la acción de seguir y el vínculo a la conversación. Mantener la acción autorizada por la revisión actual.

## Evidencia solicitada

Registrar una captura por resolución relevante y una prueba de interacción por problema reproducido. Incluir pasos, resultado esperado, resultado observado y ruta afectada. Reutilizar `tests/integration_qa_v2/obsidian_menus_149a.gd`, `tests/front_menu/cover_test.gd`, `tests/front_menu/options_test.gd`, `tests/ui/title_flow_smoke.gd`, las suites de Admin, grimorio, tránsito, comercio e inventario. Identificar por separado qué se vio en pantalla y qué se comprobó en headless. No activar Expedición, cambiar el formato de perfiles ni incorporar red en este bloque.
