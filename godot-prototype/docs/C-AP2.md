# C-AP2 · Modelos femeninos por linaje y clase

Sobre C-AP1. [18 linajes](lineages_c/linajes-f.jpg) · [Frente, perfil y postura de las siete clases](lineages_c/clases-f.jpg).

Cada una de las 126 combinaciones se arma con el rig compartido. La biblioteca de heroínas contiene 40 cabezas (seis humanas y dos de cada linaje restante), cuatro peinados, tres cuerpos vestidos, 14 mangas, 42 prendas superiores, cuatro faldones y ocho accesorios. Son 115 mallas modulares originales. Las medidas de rostro en el generador son artísticas. Se heredan crestas, apéndices, colas, pezuñas, tintes, cascos, calzado y piezas de las piernas. Los adornos del casco abierto respetan astas y antenas. Las opciones de rostro cambian de etiqueta para mantener el índice de la personalización previa. La complexión no cambia al alternar sexo.

| Clase | Construcción |
| --- | --- |
| Guerrera | Láminas superpuestas y hombreras segmentadas |
| Cazadora | Bandolera, broches y bolsa de viaje |
| Arcanista | Cadena y tres gemas, mangas acampanadas |
| Paladina | Relieve alado y placas con rombos |
| Asesina | Cuello cerrado y correas cruzadas |
| Nigromante | Costillas de marfil y piedra central |
| Monja | Solapas cruzadas, cuentas y vendas |

El salón y Visual.setup_custom utilizan HeroDoll. El cambio de sexo intercambia mallas sobre los mismos pivotes y materiales. Se conservan mano, efecto, alcance, colisión y pistas de animación existentes. La carga de la biblioteca es diferida y compartida. Si falta una pieza, queda la del modelo base ya vestido. En exportación incluir assets/edran_lineages_c/heroines.glb incluso si se limita el empaquetado a escenas seleccionadas. La opción de ocultar casco conserva los rasgos elegidos. El retrato alternativo es el emblema o retrato de la clase existente.

## Procedencia y reproducción

Arte original de Edran generado desde el código del proyecto, bajo los mismos términos del repositorio. Reutiliza el exportador de vestuario y la anatomía de linajes, sin modelos, texturas ni bibliotecas de terceros añadidos al juego. Comandos desde godot-prototype.

    python3 -B tools/lineages_c/heroines.py
    python3 -B tests/integration_qa_v2/c_ap2_meshes.py
    blender -b -t 4 --python-exit-code 1 -P tools/lineages_c/heroine_gallery.py

La prueba comprueba reconstrucción byte a byte de ambos GLB de linaje, caras distintas, normales, UV, orientación y cobertura de 16.128 combinaciones de clase, linaje, seis ranuras y casco visible u oculto. Banco femenino de 108.456 triángulos. Con los rasgos por defecto, 3.866 a 7.330 triángulos por personaje, excluyendo armas y joyería procedimental. Cada pieza usa una superficie con la paleta existente de 16 canales. Sin materiales nuevos por cuadro.

Láminas de Blender 4.3.2 a tamaño de inspección comparable. Las poses son estudios con los ángulos de ataque de cada clase sin arma, iluminación de estudio y sin simulación de colisiones. Falta revisar en Godot las manos con armas, postura en combate, capas, cascos, efectos, rendimiento y exportación Windows. El bloque C-AP3 contiene la guía de ejecución para A.

## C-AP4 · Segunda pasada de silueta

[Ajuste de frente y perfil de la Cazadora](lineages_c/siluetas-f.jpg). La comparación usa la misma cámara, ropa, iluminación y postura con el GLB de #592 a la izquierda de cada par. El generador adapta el corte de las tres complexiones vestidas, marca la cintura y aumenta ligeramente el volumen frontal y de las caderas. El perfil se aplica también a correas, hombreras, placas y accesorios. La geometría se prepara fuera del motor. Los 40 rostros y cuatro peinados mantienen sus vértices originales.

La prueba de mallas controla las secciones de cintura, pecho, cadera y faldones, el ajuste de las corazas, el extremo del codo y los ocho complementos. El controlador sustituye las prendas adicionales solo en la variante femenina. No cambian los contratos de apariencia, la altura, los pivotes de animación ni los modelos masculinos o de NPC. Con A quedan pendientes la comprobación en Godot y la exportación de Windows, en especial cinturones, capas, adornos y el paso de las manos junto a la cadera durante la carrera.
