# GODOT-086C · Inventario de Edran

Entrega independiente de C sobre `feat/godot-135a-c084-integration` en `8c7e17dc982abeb20efc4661fcfd436f69680ede`. Rama `feat/godot-086c-inventory-layout`. Queda para revisión e integración por A.

[Vista previa del inventario](obsidian_c/inventario.png)

La lámina es una composición estática en Chromium con objetos de ejemplo y recursos del proyecto. La captura en el motor queda pendiente.

## Uso

- Abrí **Inventario** con **I**. En la parte superior, el arma ocupa la ranura vertical izquierda. El casco y la coraza van en el centro. Las joyas flanquean la coraza, con guantes y botas debajo. El estandarte de la derecha muestra la clase y el nivel. Los espacios sin equipar muestran una silueta atenuada.
- Entre el equipo y la mochila quedan las gemas sueltas cuando está disponible el Joyero. La mochila muestra 12 columnas por 5 filas con la capacidad vigente. El contador refleja la ocupación real y el total visible al filtrar. El oro procede de la cartera del taller.
- Seleccioná una pieza para ver su ficha, comparación y acciones. En vista ancha, la ficha se abre a la izquierda. En ventanas estrechas ocupa el primer plano y **Volver** recupera la cuadrícula. Se mantienen clic derecho, marcas de favorito, engarces, búsqueda, filtros, orden, vista compacta y previsualización de arma en las modalidades que los ofrecen.

## Archivos y compatibilidad

- `scripts/ui/obsidian/inventory_layout.gd` monta el marco y las ranuras, usa las fuentes y ciudadela de Obsidiana, los emblemas de clase y el arte de objetos de Edran. `assets/edran_obsidian_c/inventory_frame.svg` y `inventory_cell.svg` son diseños originales.
- `scripts/items/inventory_panel.gd` conserva la selección por ID y las siete claves originales. Las casillas se crean según `inventory.capacity`. El aspecto alargado del arma equipada no cambia el espacio que ocupa en la mochila. No se añaden tipos de equipo, almacenamiento, acciones económicas ni campos de guardado.
- `scripts/loot_progression_v2/backpack.gd` usa la misma presentación. El botón de fuentes y conjuntos se reutiliza para evitar acumular enlaces a selecciones anteriores.
- `tests/ui/ux_admin_smoke.gd` esperaba 24 casillas en seis columnas, dato anterior a la capacidad actual de 60. Ahora contrasta también el número de botones con el inventario real. `tests/ui/hybrid_inventory_smoke.gd` comprueba las posiciones, el acceso por clic a la ficha y el retorno.

## Verificaciones realizadas

- Parche aplicado con `git apply --check` y `git apply` en una copia de `play/godot` en `971b9747fdab60c25e51bd0897a6b4c016c5e7ac`. Pasaron **23/23** scripts Python de integración y se resolvieron 18 referencias directas. Se revisaron delimitadores y declaraciones. `git diff --check` limpio.
- La prueba estática valida los siete huecos, los siete emblemas, las 60 casillas sin superposición, los dos SVG y los límites previstos de la ficha a 960×540, 1280×720, 1920×1080, 2560×1080, 720×1280 y 1024×768. Son cálculos de geometría. La legibilidad y el foco en ejecución requieren QA en Godot.
- La composición de Chromium cargó ilustraciones y fondos y comprobó los siete huecos, 60 espacios y ausencia de desbordamiento en sus contenedores.
- Después se aplicó también el diferencial del [PR #509](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/509) en `2c4227c7` a esa copia sin conflictos. Pasaron otra vez los controles Python específicos de encuentros e inventario. No hubo merge ni promoción.

Desde la raíz del proyecto Godot, con las herramientas de Cloud disponibles, se puede reproducir la revisión de datos y volver a generar la lámina.

```bash
set -e
for check in tests/integration_qa_v2/*.py; do python3 -B "$check"; done
python3 -B tools/obsidian_c/inventory_preview.py
```

## Pendiente para A

Por indicación del propietario, C no ejecutó Godot. Antes de promocionar, importar el proyecto ensamblado y probar con un perfil descartable. Las pruebas de administración requieren un directorio de datos nuevo y aislado.

```bash
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/ui/hybrid_inventory_smoke.gd
godot --headless --path . --script res://tests/ui/item_art_smoke.gd -- --no-save
godot --headless --path . --script res://tests/ui/ux_navigation_smoke.gd -- --no-save
XDG_DATA_HOME="$(mktemp -d -t edran-ux-test-XXXXXXXX)" godot --headless --path . --script res://tests/ui/ux_admin_smoke.gd -- --isolated-ux-test
```

Comprobar en campaña y Expediciones la navegación con ratón, teclado y pantalla táctil, el texto en 960×540, todas las ranuras, la ficha con arma 3D, el cambio de selección con filtros y la mochila llena. Probar el Joyero y comprobar que el enlace a fuentes abre la última selección. Verificar que abrir, comparar y cerrar conserve los mismos objetos.
