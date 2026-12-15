# GODOT-074C · Obsidiana minimalista

Propuesta 5 elegida por Dexo para los menús dentro de la partida. Entrega de presentación sobre #403 (`fe24e4c`). La portada, sus opciones y la selección de personaje conservan su diseño. Estado pendiente de revisión en Godot con A y Dexo.

## Qué se puede probar

- En el refugio, el mercader y el herrero comparten pestañas subrayadas, búsqueda, saldo, selección y acción de confirmación. La pieza seleccionada ocupa una columna central desde 950 px de ancho disponible en su contenedor. Por debajo se mantienen las listas, la descripción y las acciones. El herrero muestra el coste o la recuperación por separado y conserva las estrellas en el detalle.
- La mochila señala la selección con esquinas doradas. Mochila, arsenal, alijo, joyero, herrero, taller y Cubo comparten ilustraciones de equipo. Los iconos de únicos, conjuntos y armas se resuelven con el proveedor existente. En ofertas limitadas a la ranura se muestra una ilustración de categoría. El modelo giratorio del herrero requiere una pieza identificada.
- El mapa de actos distingue ubicación, visitas y destinos pendientes. El mapa de exploración ampliado tiene leyenda, porcentaje y símbolos propios para posición, paso, bloqueo, sitio y piedra. Las marcas de lugares siguen sujetas al descubrimiento.
- El diario, códice, contratos, ficha, habilidades, pasivas, Paragon, gemas, rutas, mazmorras, pausa e informes de Expediciones emplean la misma familia de paneles. Cada modo conserva sus accesos previos. El cambio visual no habilita menús de campaña en Expediciones.

## Aislamiento

`scripts/ui/obsidian/skin.gd` administra dos temas locales, normal y compacto. Dibuja el [paisaje](../assets/edran_obsidian_c/citadel.png) a escala con recorte proporcional y un velo de contraste. Los textos, precios y acciones siguen siendo controles de Godot. `menu.gd` y `compact.gd` reutilizan el montaje, el foco y el ajuste anteriores. `gear_art.gd` recorta seis regiones del [atlas de equipo](../assets/edran_obsidian_c/gear.png) y `showpiece.gd` presenta la selección. Ambos PNG se generaron para esta entrega. Las fuentes Liberation Serif y Sans Bold se distribuyen con su [licencia SIL OFL 1.1](../assets/edran_obsidian_c/OFL.txt).

En Expediciones la elección de clase comparte contenedor con la pausa. Al volver a elegir clase se desconecta el dibujo y se restauran el tema y el marco originales. En `scripts/arena.gd` se limita el cambio a la presentación de los paneles de inspección y progreso. Siguen vigentes los modelos de datos, las confirmaciones y la autoridad de las transacciones. Sin cambios en guardados, balance, economía, controles, combate ni modelos.

## Verificación estática

Desde la raíz del proyecto ensamblado en `preview/edran-expediciones`, con Python 3 y sin instalar paquetes, ejecutar este bloque en Bash.

```bash
set -e
for prueba in obsidian_menus hub_paths hub_art hub_links encounter_data contract_routes instance_routes arsenal_rigs arsenal_creatures
do
    python3 "tests/integration_qa_v2/$prueba.py"
done
```

Resultados de los controles de fuente y datos, con los modelos del montaje para las dos últimas comprobaciones.

- 30 rutas de importación al tema y nueve módulos independientes. Comparación adicional con `fe24e4c` de 27 archivos de entrada y utilidades, además de las funciones `choose`, `_choose_class` y `_embark`, sin diferencias.
- CRC de dos PNG, cuadrícula RGBA de seis celdas de 512 px y cabeceras de dos fuentes verificadas. Contraste mínimo de 6,66 a 1 en diez pares opacos de texto y fondo de selección o acción. Esta cifra excluye el paisaje, transparencias y estados deshabilitados.
- 540 casos geométricos de refugios, 4.590 destinos, 30 señales, 42 retratos y 223 referencias de integración. Modelo de selección con 3.150 combinaciones. Rutas de contratos en 70 niveles, 11.456 combinaciones con región potencial y 1.984 sin región compatible. Modelo de salas con 303 mapas y 270.038 pares alcanzables.
- 33 modelos en 11 familias, siete jerarquías, 19 adornos, seis clips de esquiva y 12 anclajes de criaturas verificados como datos.

## Pendiente en Godot

Por indicación del propietario no se ejecutó el motor. Falta comprobar importación, compilación de GDScript, render, foco, rendimiento y funcionamiento interactivo. El recorrido sugerido es el siguiente.

1. Abrir el proyecto ensamblado en 1280 × 720 y 1920 × 1080. Revisar portada, selección, entrada en Expediciones, pausa, regreso a selección y reingreso. Descartar restos del fondo nuevo en la portada o la selección.
2. En el refugio abrir mercader y herrero, filtrar hasta vaciar la lista, cambiar de pestaña, seleccionar otra pieza y cancelar una acción. Verificar que se limpien el detalle y el coste y que se conserven los recursos. Probar ambos lados del umbral de ancho.
3. Abrir mochila, joyero, alijo, taller y Cubo. Probar pieza ordinaria, única y de conjunto, textos largos, títulos con acentos, foco con teclado y cierre con Esc. Confirmar que una pieza protegida sigue protegida.
4. En campaña revisar diario, códice, habilidades, ficha y Atlas. En el mapa de actos comprobar el destino actual y las visitas. En el explorador alternar Tab y comprobar que un sitio desconocido siga oculto hasta visitarlo.
