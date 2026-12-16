# GODOT-079C · Armería, señales del comercio y HUD

Entrega de C sobre GODOT-128A, fuente `23fccb2ee6d2939126bfc0bda53d9f64b851351d` del PR #423. El manifiesto de `play/godot` en `3f6f79e` confirma esa base, incluido el Refugio del PR #422. Se entrega para revisión de A, sin promoción directa.

![Lámina de las once familias, insignia comercial y barra del Arcanista](obsidian_c/arms_hud.jpg)

La lámina es una composición de referencia realizada en Chromium con las texturas nuevas, los símbolos de habilidades del proyecto y valores de ejemplo. La tipografía, el filtrado y la disposición final deben revisarse dentro de Godot.

## Comercio

La lista usaba la ranura para todas las imágenes. Las once familias compartían la clave `arma`. Ahora las ofertas muestran mandoble, hacha, martillo, maza, daga, arco, báculo, varita, guadaña, garras o nudillos según su `baseId`. Los iconos comparten el estilo del equipo anterior.

- `scripts/ui/obsidian/gear_art.gd` comparte las regiones de 512 × 512 de `arms.png` y `relics.png`. Las identidades verificadas de únicos y sets conservan la prioridad. La insignia con moneda y hojas cruzadas identifica la categoría general y sirve de reserva cuando falta una referencia válida.
- `scripts/ui/obsidian/merchant_art.gd` cruza la revisión de la oferta con `merchant_piece` para comprar y recomprar. Para las armas de la mochila usa una sola lectura de `snapshot()` por actualización con ventas de armas. Descarta los datos de la pieza si difieren el ID o la ranura. Guarda sólo los datos visuales de la revisión en curso. Filtrar, buscar y girar la vista no vuelven a leer el taller.
- `scripts/merchant_view_v2/merchant_view.gd` usa iconos de 40 px en ambas listas. Cuando la vista dispone de al menos 950 px de ancho y hay una referencia de arma válida, **Ver en 3D** abre el visor existente. Pulsar sobre el modelo lo gira. **Ver icono** vuelve a la ilustración. Cambiar la selección restablece la imagen. En la vista compacta se mantienen las listas y el detalle textual.
- `scripts/ui/obsidian/trade_sign.gd` aplica símbolos al comercio, herrería, armero y joyería. Se usan sobre las entradas de la tienda y la herrería, en el minimapa del Refugio, en los interiores y en los puestos habilitados de los centros de Expediciones. Los rótulos, retratos y zonas de interacción se conservan.

## Barra de combate

Campaña y Expediciones comparten `scripts/expeditions_c/field_hud.gd`. Las piezas de vidrio, metal y jade de `assets/edran_obsidian_c/hud/` rodean los dos orbes y las seis posiciones originales. Los valores actuales y máximos se muestran juntos. La vida distingue el escudo temporal y cada clase usa su propio recurso. Los nombres y colores que ya usaba `scripts/hud.gd` se centralizan en `hud_readout.gd`.

- Las dos primeras habilidades muestran sus cargas. Una habilidad utilizable puede seguir recuperando la siguiente carga. Las marcas y la línea de recarga se leen por separado del bloqueo breve tras lanzar la habilidad. Los tiempos positivos se redondean hacia arriba a décimas para evitar mostrar cero antes de que termine la espera.
- Se muestran recarga de poción, ataque básico, progreso de nivel o Paragon y aguante. El número junto a las flechas indica cuántas esquivas alcanza a pagar el aguante actual. Una acción en curso puede impedir esquivar.
- Pasar el cursor por una habilidad permite consultar nombre, runa si corresponde, coste y recarga. Las franjas de progreso muestran los valores exactos al pasar el cursor. La barra sigue ignorando los clics. En Expediciones se omite la ficha durante los avisos de peligro, indicaciones de camino o contactos con un puesto.

No se modifican precios, inventarios, cotizaciones, recibos, fórmulas, controles, guardados, escenas de portada ni selección de personaje. La apertura del comercio utiliza las autoridades existentes en ambos modos.

## Evidencia obtenida sin Godot

Se ejecutaron **16 de 16** scripts Python de `tests/integration_qa_v2/` con resultado correcto en una copia temporal de la distribución `3f6f79e` con los archivos de esta rama superpuestos. Para repetir desde la raíz del proyecto ensamblado

```sh
set -e
for script in tests/integration_qa_v2/*.py; do
    python3 -B "$script"
done
```

- La prueba nueva `merchant_heraldry.py` validó CRC, dimensiones, doce máscaras alfa distintas y márgenes de las doce celdas. Contrastó once familias con el catálogo y la existencia de sus 33 GLB, las seis piezas SVG y los nombres de los siete recursos.
- Se evaluaron 5.282 combinaciones de ancho y modo de juego entre 800 y 3.440 px en un cálculo independiente de los márgenes y centros de las seis teclas. Se revisó la composición estática en Chromium y se oscureció el fondo tras las cifras de XP y esquiva.
- `hub_links.py` recorrió 245 archivos, 259 referencias únicas y 23 métodos de los contratos. Se revisaron las referencias y delimitadores del cambio y pasó `git diff --cached --check`.

## Pendiente de validación con A

Por indicación de Dexo no se ejecutó Godot. Falta comprobar la importación, compilación, interacción real, rendimiento y legibilidad en la cámara de juego. Incluir los dos PNG, los seis SVG y los scripts de la entrega en el ensamblado antes de importar. Ejecutar con el perfil de QA aislado desde la raíz del proyecto importado

```sh
set -e
for test in integration_qa_v2/merchant_heraldry merchant_view_v2/smoke merchant_authority_smoke service_menus_smoke integration_qa_v2/refuge_wards; do
    godot --headless --path . --script "res://tests/$test.gd"
done
godot --headless --path . --script res://tests/integration_qa_v2/hub_trade.gd -- --no-save
```

La prueba nueva de GDScript usa ofertas controladas con nombres idénticos para comprobar el enlace por ID, la revisión, la protección, el visor y los estados del HUD. Las suites de autoridad, menús y Expediciones cubren transacciones reales en el entorno de prueba.

1. En campaña, seguir el emblema del mapa hasta la tienda. Revisar las señales de las dos puertas y de los cuatro oficios. Probar también un puesto comercial en Expediciones.
2. Elegir un arma, alternar entre ilustración y modelo, girarlo y volver a la lista. Comprobar precio y selección. Comprar, vender y recomprar una pieza elegible. Repetir con una favorita y verificar el bloqueo. Cambiar filtros, pestaña y cotización con la vista 3D abierta.
3. Probar a 960 × 540, 1112 × 632, 1280 × 720 y 1920 × 1080. Revisar encaje del minimapa, botón de confirmación, legibilidad de las cifras y ausencia de solapamiento con los avisos.
4. Verificar las siete clases, recurso agotado, escudo, una y dos cargas, habilidad bloqueada, retorno a marca, poción en espera y Paragon. Comparar tiempos de cuadro al mostrar la barra y al abrir el mercader con una mochila cargada.
