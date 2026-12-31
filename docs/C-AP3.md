# C-AP3 · Entrega a A y verificación de personalización

Revisar en orden [C-AP1 #590](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/590), [C-AP2 #591](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/591) y las pruebas de esta rama. La base solicitada es 150A.1. Se verificó en copia temporal que los cambios de archivos existentes aplican sobre 152A.1 (c89fbb66) conservando el bloqueo del cooperativo y el selector del salón. No se cambió la publicación, el esquema de red ni los comandos del combate.

## Evidencia disponible

- Python en dos montajes con las modificaciones de C, 58/59 en 151A.1 y 58/59 al aplicar también los seis cambios de 152A.1. obsidian_menus.py línea 67 falla por front_menu/cover. Reproducido también extrayendo solo scripts y prueba desde la base 8b0cfc6f sin cambios. El test coloca la portada en PROTECTED, aunque ya importa ui/obsidian/menu.gd y ese archivo importa skin.gd. A debe decidir si actualizar esa expectativa. No se relajó la prueba.
- [C-AP2](C-AP2.md) documenta el generador, controles del GLB, recuentos, licencias y [renders de Blender](lineages_c/linajes-f.jpg). La matriz de 16.128 comprueba referencias a mallas. Las colisiones visuales y la animación se deben comprobar en motor.
- Los siguientes pasos quedan pendientes con A. No se ejecutó Godot ni se abrieron partidas reales.

## Pruebas pendientes de ejecución

Desde el montaje completo e importado en Godot 4.7.2, con carpeta de datos aislada.

    godot --headless --path . --script res://tests/integration_qa_v2/c_ap1_appearance.gd
    godot --headless --path . --script res://tests/integration_qa_v2/c_ap3_lineage_qa.gd
    godot --headless --path . --script res://tests/integration_qa_v2/hero_wardrobe.gd
    godot --headless --path . --script res://tests/integration_qa_v2/encargo_playable.gd
    godot --headless --path . --script res://tests/ui/title_flow_smoke.gd
    godot --headless --path . --script res://tests/integration_qa_v2/export_aliases_150a.gd

La primera suite prepara perfiles del mismo tipo con distintas apariencias, rechazos, ida y vuelta JSON y reintento obsoleto. La segunda cubre 252 combinaciones clase/linaje/sexo, 17 clips por variante femenina, alternancia, anclajes, ausencia de pieza, bloqueo, cancelación y solicitud de edición, 12 guardados sintéticos y comparación completa de los dos puntos salvo el aspecto. Los archivos de prueba quedan en carpetas aleatorias ap1 y ap3 de user://. Desechar el entorno aislado después de revisar.

## PC y exportación

1. Con teclado y ratón a 960×540 y 1920×1080, repetir con táctil disponible en Windows. Crear, seleccionar clase, abrir personalización y recorrer los 18 linajes. Accionar Sexo, tintes, casco, giros, gesto y revisión. Verificar foco y desplazamiento hasta los botones inferiores. Con movimiento reducido no deben reproducirse gestos. Verificar también la alternativa sin 3D.
2. Probar cada clase con ambas variantes. Revisar pezuñas, astas, mandíbulas, trenzas, antenas, capuchas, escudos y armas desde la cámara de partida. Caminar, correr, esquivar, atacar, lanzar habilidades y caer. Comparar alcance, contactos de manos y origen de los efectos. Medir cuadro, memoria y tiempo de la primera carga frente a cambios repetidos con siete pedestales.
3. Crear dos héroes de la misma clase. Aplicar solo al segundo. Cerrar la aplicación y volver a abrir. Probar Esc y Cancelar, perfil sin aspecto, edran-look-1 y edran-look-2. Probar directorio de ensayo sin permisos de escritura y conservar la ranura recuperable. Repetir con 12 perfiles y con --no-save. Revisar que ningún dato salvo appearance y la envoltura de control cambie.
4. Exportar Windows, comprobar el GLB en PCK y repetir entrada y equipamiento en el EXE. Ante un fallo conservar la copia previa. Una versión sin edran-look-3 puede leer un punto anterior, por lo que se debe respaldar el directorio completo antes de probar o retroceder.

En el futuro validar sex contra m/f en el anfitrión y negociar versión con A antes de transmitirlo. No usar rutas, datos de personajes completos ni recursos recibidos de clientes. No conectar este bloque al cooperativo.
