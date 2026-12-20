# 091C · Caminos de encuentro

La vía ancha orienta hacia las conexiones del mapa. Un rombo abierto en su empalme y una traza más angosta invitan a salir del eje para encontrar viajeros. Cuando hay espacio, el recorrido vuelve a incorporarse a la vía por otro punto. Así se puede hablar con un habitante y retomar la exploración sin desandar el trayecto. Los refugios conservan su propio callejero.

## Qué muestran los mapas

El [inventario de referencias](landscapes_c/referencias.csv) registra 841 entradas documentales con fuente y una hipótesis de diseño por fila. Es una lectura de índices y fichas públicas, con clasificación automática por señales. Las entradas pueden incluir un mismo espacio en distintas épocas, subzonas o varias plantas bajo un nombre. No cubre cada versión, fisura, semilla ni variante histórica. No se jugaron esos títulos durante el análisis.

- Path of Exile aporta 157 lugares de las tablas Progression de los diez actos, incluidas las dos fases del quinto, y 181 fichas del [índice de mapas](https://www.poewiki.net/wiki/Map). La fila de progresión señala agrupación editorial. En las fichas se combinaron etiquetas de terreno y palabras de Layout. Esas menciones pueden referirse a una parte del mapa. [Strand](https://www.poewiki.net/wiki/Strand) sugiere conservar la lectura del eje. [Academy](https://www.poewiki.net/wiki/Academy) ilustra el riesgo de perder la vuelta entre ramales. En Sendero de las Raíces, con cinco cruces, conviene que la señal de encuentro se reconozca sin abrir el mapa.
- Diablo III aporta 255 referencias de cinco actos. Se contaron enlaces distintos por apartado de interiores, accesos, misiones y eventos. Son indicadores de variedad documentada. Pueden incluir enlaces auxiliares y eventos mutuamente excluyentes. En [Fields of Misery](https://www.diablowiki.net/Fields_of_Misery) hay 15 enlaces de interiores y 9 de eventos. En [Dahlgur Oasis](https://www.diablowiki.net/Dahlgur_Oasis) hay 17 y 2. Una misma cantidad de desvíos puede tener ritmos diferentes. En Edran la senda lleva a quien ofrece el encargo y deja el descubrimiento de la meta al jugador. Tres referencias quedaron solo en índice y 20 fichas sin enlaces clasificados.
- [Diablo II](https://diablo2.diablowiki.net/Act_I) aporta 97 lugares de los cinco índices de acto. La marca de viaje se leyó por proximidad en el índice. El paso de Blood Moor a Cold Plains propone comprobar que se pueda recuperar la orientación tras viajar. [Last Epoch](https://lastepoch.tunklab.com/zones) aporta 151 entradas de zona, con era, nivel, encargos y señales de servicio cuando figuran. La variedad de usos recomienda dejar libre la llegada y reconocer los desvíos de lejos.

No se importaron mapas, arte ni distribuciones. Las ideas de la última columna de diseño son propuestas para evaluar, no un listado de funciones terminadas.

## Aplicación y límites

1. Después de situar encuentros en campaña o Expediciones V2, solo se consultan los hogares públicos. Las reservas incluyen el espacio ocupado por las metas. El generador no consume aleatoriedad de combate ni cambia la posición de un NPC. Los viajeros ya situados en una carretera no precisan ramal.
2. La búsqueda en anchura sale por celdas abiertas sin reservas. Primer enlace hasta seis pasos. Retorno opcional hasta diez, sin cruzar el interior del primer brazo y a tres celdas o más de su empalme. Se detiene en la primera carretera admisible. Si no hay solución, el lugar conserva su aspecto y acceso habituales. La distancia se mide en planta. Dos empalmes no garantizan que el usuario prefiera la vuelta.
3. El canal verde reserva cuatro bits altos para la senda. Se mantienen los bajos de paredes y los otros tres canales. Una actualización de textura por mapa con ramales. No hay mallas o consultas de ruta por cuadro. Los surcos forestales, áridos de ceniza, bordes de nieve, pavimento y grietas siguen el material de la provincia. La vegetación posterior evita la senda y puede variar respecto a una visita en la versión anterior.
4. Se conservan geometría transitable, salidas, descubrimiento, contenido de misiones, presupuesto de encuentros y datos guardados. El cambio es de orientación visual. No se puede afirmar cobertura de todos los NPC ni mejoras de rendimiento antes de medir en el motor.

## Plantillas de Edran

Salas y enlaces se cuentan antes del desplazamiento por semilla. Puertas cuenta salas con salida. Cruces cuenta salas con tres o más enlaces. Ciclos independientes equivale a enlaces menos salas más uno en cada grafo conectado. Los índices de sala empiezan en cero. Hay 25 regiones con dos ciclos. Esto justifica probar variaciones de lectura a escala local, especialmente en los mapas con una sola vuelta o con un fondo de saco sin puerta.

| ID | Región | Salas | Enlaces | Puertas | Cruces | Ciclos | Revisión |
|---|---|---:|---:|---:|---:|---:|---|
| f0 | Sendero de las Raíces | 9 | 12 | 4 | 5 | 4 | Distinguir puerta de ramal en sala 3 |
| c0 | Catacumbas de la Hiedra | 7 | 8 | 2 | 2 | 2 | Comprobar lectura de vuelta sin mapa |
| h0 | Aldea de los Sauces | 7 | 8 | 3 | 2 | 2 | Comprobar lectura de vuelta sin mapa |
| r0 | Pantano de los Faroles | 7 | 8 | 2 | 2 | 2 | Comprobar lectura de vuelta sin mapa |
| m0 | Cantera de Niebla | 8 | 9 | 3 | 3 | 2 | Comprobar lectura de vuelta sin mapa |
| s0 | Cripta de los Juramentos | 7 | 9 | 2 | 3 | 3 | Distinguir puerta de ramal en sala 0 |
| l0 | Santuario del Rey Sepulto | 6 | 7 | 2 | 2 | 2 | Comprobar lectura de vuelta sin mapa |
| f1 | Mar de Cenizas | 6 | 7 | 6 | 2 | 2 | Distinguir puerta de ramal en sala 3 |
| c1 | Cañón de los Ecos | 6 | 6 | 2 | 1 | 1 | Distinguir puerta de ramal en sala 1 |
| h1 | Caravasar de las Tres Lunas | 6 | 7 | 2 | 2 | 2 | Comprobar lectura de vuelta sin mapa |
| r1 | Acueducto Sepultado | 7 | 8 | 3 | 2 | 2 | Distinguir puerta de ramal en sala 2 |
| m1 | Galerías de Sal Roja | 8 | 9 | 2 | 2 | 2 | Distinguir puerta de ramal en sala 1 |
| s1 | Biblioteca de Vidrio | 7 | 8 | 2 | 2 | 2 | Comprobar lectura de vuelta sin mapa |
| l1 | Necrópolis del Sol Partido | 7 | 8 | 2 | 2 | 2 | Distinguir puerta de ramal en sala 1 |
| f2 | Paso de los Vientos | 7 | 8 | 4 | 3 | 2 | Distinguir puerta de ramal en sala 1 |
| c2 | Glaciar de los Susurros | 6 | 7 | 2 | 1 | 2 | Comprobar lectura de vuelta sin mapa |
| h2 | Fortaleza del Viento Norte | 7 | 8 | 3 | 2 | 2 | Distinguir puerta de ramal en sala 1 |
| r2 | Viaducto de Escarcha | 6 | 7 | 2 | 1 | 2 | Comprobar lectura de vuelta sin mapa |
| m2 | Forja de la Montaña Hueca | 8 | 9 | 2 | 3 | 2 | Distinguir puerta de ramal en sala 1 |
| s2 | Observatorio del Invierno | 7 | 9 | 2 | 4 | 3 | Distinguir puerta de ramal en sala 1 |
| l2 | Corona de Cristal | 7 | 8 | 2 | 1 | 2 | Comprobar lectura de vuelta sin mapa |
| f3 | Distrito de las Cenizas | 9 | 12 | 5 | 4 | 4 | Distinguir puerta de ramal en sala 1 |
| c3 | Cisternas de los Exiliados | 6 | 7 | 3 | 2 | 2 | Comprobar lectura de vuelta sin mapa |
| h3 | Mercado de las Máscaras | 7 | 8 | 3 | 3 | 2 | Revisar retorno desde sala 6 |
| r3 | Archivo de los Sellos | 7 | 8 | 3 | 2 | 2 | Distinguir puerta de ramal en sala 2 |
| m3 | Fundición del Bastión | 7 | 8 | 3 | 2 | 2 | Distinguir puerta de ramal en sala 1 |
| s3 | Cripta de la Catedral | 7 | 8 | 3 | 2 | 2 | Distinguir puerta de ramal en sala 1 |
| l3 | Palacio del Trono Vacío | 7 | 9 | 3 | 4 | 3 | Comprobar lectura de vuelta sin mapa |
| f4 | Umbral de los Fragmentos | 7 | 8 | 3 | 1 | 2 | Comprobar lectura de vuelta sin mapa |
| c4 | Laberinto de la Penumbra | 7 | 9 | 2 | 1 | 3 | Distinguir puerta de ramal en sala 0 |
| h4 | Santuario del Pacto Roto | 6 | 7 | 3 | 1 | 2 | Comprobar lectura de vuelta sin mapa |
| r4 | Archipiélago de Obsidiana | 6 | 7 | 3 | 1 | 2 | Distinguir puerta de ramal en sala 2 |
| m4 | Venas del Vacío | 8 | 10 | 2 | 3 | 3 | Revisar retorno desde sala 5 |
| s4 | Memoria de los Titanes | 7 | 9 | 3 | 3 | 3 | Distinguir puerta de ramal en sala 1 |
| l4 | Trono de la Ruptura | 7 | 9 | 2 | 4 | 3 | Comprobar lectura de vuelta sin mapa |

## Verificación

Sobre copia de 5c3905bc con rutas relativas, 25/25 scripts Python de tests/integration_qa_v2 pasaron con esta entrega y 27/27 con 089C, 090C y 091C juntas. Para repetir desde la raíz del proyecto ensamblado, ejecutar `for f in tests/integration_qa_v2/*.py; do python3 "$f" || exit 1; done`. El control byways.py reproduce la tabla, comprueba 256 combinaciones de máscara y compara 12.928 muestras en bordes compartidos con un modelo independiente. No ejecuta GDScript ni el shader.

Pendiente con A tras importar el proyecto, ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/byways.gd`. Probar con semilla 42 los cinco actos desde Admin y otra visita desde campaña. Seguir un tramo en cada dirección, revisar un viajero sobre carretera y otro apartado, comprobar que no se señale la meta antes de hablar, verificar que no se tapen puertas, rocas ni plazas, cambiar calidad y revisar coste de dibujo. Contrastar un refugio con la versión previa. No se ejecutó Godot por indicación del propietario.
