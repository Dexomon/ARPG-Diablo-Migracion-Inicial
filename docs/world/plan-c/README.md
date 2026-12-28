# Edran · De la biblia al juego

Plan de C para revisión de A y Dexo. Base documental [968ce8af](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/968ce8afcd63efc4d6c9b0a8ed2050b0ec9cc0d2/docs/world). La [biblia](../README.md) separa la dirección H aprobada de las propuestas de nombres, destinos, especies y cronología. Prevalecen las [decisiones del propietario](../01-decisiones.md) y la [auditoría](../02-auditoria.md). Los borradores A–G quedan como historial. Esta carpeta no edita el canon, la cola del equipo ni el juego.

## Qué conviene decidir primero

1. Resolver si el primer destino de transporte y AS-002 son el mismo lugar. Hasta entonces conservar los identificadores y el acceso actual a los servicios.
2. Aclarar el permiso de selección de Tharun y cómo conservar personajes existentes. Evitar que una restricción nueva invalide perfiles.
3. Probar en papel el trayecto del Refugio al archivo de Velmara. Mantener el objetivo de proteger registros y ayudar a viajeros. La primera parte tiene que funcionar sin adelantar la identidad divina del prisionero.
4. Revisar la frontera entre los cinco tramos de transporte y los seis actos narrativos. La cantidad de destinos no determina cuántos actos faltan. A debe aprobar una correspondencia antes de modificar los índices. Dejar la expedición jugable y el final abierto fuera de este primer bloque.

## Tres diagnósticos realizados

Lectura estática del proyecto [e9dca640](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3). No se ejecutó Godot. Las verificaciones en pantalla siguen pendientes.

### REG-003-01 · Cartografía del inicio

[REG-003](../catalogos/05-mapa-regiones-ciudades.md#L24) sitúa El Refugio al suroeste de Velmara. REG-006 ubica el bosque de Lúvara al oeste. El [transporte](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/integration/settlement/transit_catalog.gd#L6-L24) presenta cinco destinos de refugio. El primero se llama Refugio de Lúvara y tiene clave `town`. No hay vínculo explícito con REG-003 en esa tabla.

| Escala | Evidencia | Límite |
|---|---|---|
| Región | REG-002 Velmara → suroeste → REG-003 | Sin distancia definitiva |
| Transporte | Tramo 0 → town → Refugio de Lúvara | Alias o estación distinta por decidir |
| Dentro del pueblo | [Plano](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/towns_c/quarter_plan.gd#L5-L29) con acceso al mundo en (0, 36), taller en (−21, 13) y tienda en (14, 13) | Coordenadas X/Z locales, sin equivalencia a distancias del atlas |

### AS-002-01 · Habitantes, auxilio y continuidad

[AS-002](../catalogos/05-mapa-regiones-ciudades.md#L45) es una estación fortificada, mixta y abierta. [FAC-008](../catalogos/06-civilizaciones-facciones-guerras.md#L27) tiene que sostener la neutralidad durante la guerra. El [punto de viaje inicial](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/integration/settlement/transit_catalog.gd#L42-L45) está habilitado sin descubrimiento previo.

* La [vista](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/world/refuge_view.gd#L74-L84) define un grupo con humanos, Orvel, Sairen, Lethari, Mavari, Durgan, Grivak y Avarim. El barrio alternativo reúne humanos, Khorai, Vaelun, Nethren, Drakhen, Gharok, Zareth, Kireth, Elyndar y Demares.
* [TownLife](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/towns_c/town_life.gd#L42-L55) recorre la lista y varía la apariencia. Las listas permiten mezcla. Por sí solas no identifican viajeros desplazados, responsables de auxilio ni población simultánea.
* [Los nombres de acceso](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/world/refuge_view.gd#L14) distinguen Taller, Herrería y Tienda. Falta comprobar entrada, uso y retorno bajo cada estado de campaña. Repetir tras salir por Camino al mundo. La permanencia de los rótulos no acredita la del servicio.

### RAZ-013-01 · Escala y permiso de los Tharun

La [decisión escrita](../04-gigantes-tharun.md#L3) reserva estos gigantes a habitantes, aliados y enemigos. La [tabla de aspecto](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/integration_c/encargo_lineages.gd#L3-L17) indica escala 3 sobre 1,79 m, equivalente nominal de 5,37 m dentro del intervalo de [RAZ-013](../catalogos/04-razas.md#L21). Falta medir la malla, los apoyos y el paso por puertas. El NPC Garo en Paso del Doble Arco ya representa un oficio civil.

El [editor de aspecto](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/character_lobby/appearance_editor.gd#L66-L69) carga todas las claves de LOOKS, incluida tharun. La [construcción y validación](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/e9dca640674d7f1660525c71c3d7cf6d1b1a02f3/scripts/character/appearance.gd#L42-L64) acepta claves de esa tabla. Hay una discrepancia con la restricción escrita. Confirmar si la autorización de razas jugables también la reemplaza. Probar en copia descartable la lista, creación, equipamiento y recarga de un perfil anterior. Si se restringe la creación, separar ese permiso de la carga y de la aparición como NPC.

## Cruce de contenido existente

[Reparto por parada](reparto.csv) relaciona 25 aldeas de prueba con 75 interlocutores, transeúntes posibles, 18 linajes y 35 referencias distintas. Las 17 referencias AS indican influencias. No se puede concluir que haya 17 ciudades canónicas construidas o que falten exactamente 21. Por ejemplo, Saucebruma cita Alderoc. Paso del Doble Arco cita el Valle de las Siete Gradas. Conservar ambos nombres locales mientras se revisa la relación.

## Cola propuesta

2.071 tareas derivadas de 209 fichas mediante plantillas por disciplina y tipo de contenido. Tres tienen diagnóstico documental y 2.068 quedan propuestas. Las 4.278 dependencias organizan el trabajo de diseño. Ninguna obliga al jugador a recorrer los lugares en ese orden.

| Archivo | Tareas | Materia |
|---|---:|---|
| [Campaña](campana.csv) | 310 | Seis actos, libro, dioses, Veyr y cronología |
| [Lugares](lugares.csv) | 687 | 38 asentamientos, 20 regiones y la Hondura |
| [Pueblos](pueblos.csv) | 378 | 18 linajes, 12 personajes y seis civilizaciones |
| [Acuerdos](acuerdos.csv) | 410 | 20 facciones y 21 pactos o guerras |
| [Encuentros](encuentros.csv) | 286 | Jefes, secundarios, compañía, siete clases y circuitos locales |

Filtrar por prioridad y dependencias. P0 resuelve decisiones de continuidad. P1 prepara los recorridos y la investigación inicial. P2 desarrolla variantes. P3 espera la definición del cierre. Los prefijos ACT, ALI, SEC, CLS y ECO son locales a esta carpeta y siguen el orden de las tablas. El último número indica la entrega dentro de la ficha. Los demás prefijos conservan el identificador de la biblia. Antes de autorizar un bloque, cruzarlo con el backlog de A y con el trabajo ya realizado. La disciplina sugerida no reserva rutas ni asigna personas.

**Criterios transversales.** El año 0 marca el hallazgo. El original permanece cerrado 700 años. La torre sumergida admite aire y la luz se percibe de cerca. Durante la evacuación el héroe no llama la atención de Sárevan. La guerra de 664–683 ya ocurrió antes de la fuga. Ni todos los enemigos proceden de la Hondura ni todas las comunidades responden a un linaje. La [secuencia de Veyr](../catalogos/03-dioses-titanes-y-magia.md#L38-L44) vincula Odrava con BO-003 y Mairen con BO-002. Intercambiar esos jefes por orden numérico rompería la evidencia. Restituir no equivale a despertar ni a entregar poderes al lector. No agregar páginas coleccionables, libros, coeficientes ni recompensas.

## Repetir el control

Desde esta carpeta con Python 3.10 o posterior y un clon que contenga la revisión de PC.

```sh
python3 -B generar.py
python3 -B cotejar.py /ruta/al/clon
```

El primer comando valida claves, dependencias sin ciclos y reproducción byte a byte. El segundo lee tres tablas con git show, valida referencias a la biblia, el reparto por zona y las fuentes. Ambos se ejecutaron sin Godot. Para actualizar deliberadamente las tablas agregar `--escribir` y revisar el diff. Ante cambios del orden de las fichas sin ID, conservar la correspondencia histórica antes de publicar nuevos códigos. El contenido generado es una propuesta de trabajo sujeta a revisión editorial.
