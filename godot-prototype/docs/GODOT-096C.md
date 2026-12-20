# 096C · Comprobación vertical del bestiario

Complemento visual de #523. La corrección de física #526 se puede revisar y aplicar aparte. Se preservan las colisiones, las 1269 pistas y los eventos del juego.

## Reproducción desde godot-prototype

```sh
python3 -B tests/integration_qa_v2/bestiary.py
blender -b -t 4 --factory-startup --python-exit-code 1 -P tools/bestiary_c/flight_audit.py -- /tmp/alturas.csv
diff -u docs/bestiary_c/clearance.csv /tmp/alturas.csv
blender -b -t 6 --factory-startup --python-exit-code 1 -P tools/bestiary_c/gallery.py -- /tmp/enemies.png
```

Blender 4.3.2. Se importaron 50 archivos originales de la biblioteca de 139A y 50 de la propuesta, incluidas las variantes de distancia. Reposo, marcha y ataque por separado, 61 muestras equidistantes por clip incluidos ambos extremos, 18.300 poses. Se usan los vértices transformados en cada instante, incluida la deformación del guardián. Se excluyen ayudas de edición del esqueleto. Las columnas feet miden el vértice inferior de la malla completa, que puede ser un accesorio. Las alturas en metros corresponden al modelo importado, antes de aplicar la escala y el movimiento del actor. Se redondean a cinco decimales. Puede haber diferencias de último decimal entre importadores.

[Datos completos](bestiary_c/clearance.csv) · [Lámina](bestiary_c/enemies.png)

## Hallazgos

Ninguna de las poses medidas reproduce el ascenso de varios metros. La mayor elevación del punto inferior en la propuesta fue de 0,752 m para el murciélago. La variación máxima del punto superior fue de 0,867 m al atacar el Rey Esqueleto, incluyendo su arma. El muestreo no cubre interpolación entre clips, colisión, animación procedural ni el importador de Godot.

En #523 se detectó penetración del suelo al caminar. Se corrigió el sentido de elevación de ocho patas por araña con un cambio local de ejes, se curvaron las garras del dragón y se biselaron las plantas de tres gigantes. Comparación de profundidad máxima al caminar con el mismo muestreo, en centímetros.

| Modelo | #523 | 096C |
|---|---:|---:|
| Matriarca | 21,15 | 0,32 |
| Araña de ceniza | 11,96 | 0,18 |
| Araña cavernaria | 10,94 | 0,16 |
| Dragón ancestral | 11,85 | 0,36 |
| Coloso | 7,89 | 1,09 |

El control exige menos de 2 cm en marcha en los siete modelos retocados. Sigue habiendo intersecciones pequeñas, hasta 5,06 cm en el ogro sin retocar. Las tolerancias visuales de la prueba no son parámetros de física. El control Python regeneró los 50 archivos byte a byte, 32 atlas, 79 identidades. La lámina ya encuadra al guardián por su piel real.

Pendiente con A en Godot: reimportar los siete GLB, observar los apoyos desde un lateral, alternar distancia, persecución y ataque. Si reaparece el vuelo, comparar la altura de la raíz física con la del hijo visual según #526. No modificar los avisos de suelo para seguir un modelo elevado.
