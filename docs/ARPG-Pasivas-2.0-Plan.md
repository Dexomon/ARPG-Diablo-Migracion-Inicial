# ARPG — Atlas de disciplinas / Pasivas 2.0
**Propuesta de diseño y plan de implementación, 3 de diciembre de 2026.** No modifica el juego ni fija canon. Continúa las fichas MEC-CLS-01/02/03/06, MEC-PRG-03 y MEC-UIX-02 de `docs/MECANICAS_FUTURAS.txt`. Los nombres de las disciplinas son etiquetas de trabajo, no nombres definitivos de culturas o escuelas.

## 1. Auditoría antes de empezar

GitHub: main `0796f0b0cd716eb4ebd6440411323a0a1115576e`, PR #22 integrado. PR #20 y #21 abiertos, borradores, sin conflictos individuales detectados por GitHub. Cabezas #20 `99dd2ecc02edd725729464e7d1a68a85afec06ef` y #21 `8558fec3de476c6bc0a27f97cb5809fd47f09c14`. Sin reseñas o comentarios publicados en ambos al consultar. No se verifica una nueva rama de Codex en este control; no asumir que su última sesión se publicó.

Se verificaron los hashes de los archivos locales presentes (main 79, PR #20 83, PR #21 94) contra sus árboles remotos, sin discrepancias; hay 16 archivos remotos adicionales en cada revisión, fuera del snapshot local. En un worktree temporal se aplicaron los dos commits sobre el snapshot de main: sin conflictos, diff limpio y 133/133 pruebas Node v24.22.3 aprobadas en 23,43 s. Los dos smoke de navegador se intentaron y no arrancaron: falta /usr/lib/chromium/chromium. No hay medición visual de juego real ni de rendimiento físico. Ningún PR fusionado ni modificado en esta revisión.

**Corrección posterior verificada en el motor:** el recuento histórico siguiente sólo cubría el constructor inicial. El árbol activo alcanza 600 asignables y una raíz después de ampliar los brazos y carriles. El logro de 100 sí es alcanzable. [Contrato corregido y reproducción](CLASSIC_PASSIVE_POINTS.md)

Árbol legado, extraído y evaluado de `js/main.js` (ARMS/TREE):
- 55 nodos (1 raíz gratuita, 36 menores, 12 notables, 6 claves), 66 aristas no dirigidas, todos alcanzables desde la raíz.
- 54 asignables; ocho de los notables son también engarces. 30 combinaciones distintas de efectos entre los 54 asignables.
- Fórmula actual: nivel + floor(Paragon/3) - nodos asignados. Sin Paragon, se ocupa todo al nivel 54; a nivel 70 sobran 16 puntos. El logro de 100 nodos asignados no es alcanzable con el grafo actual.
- Riesgo: trimTree compara tamaño sólo con nivel y puede vaciar todas las asignaciones cuando hay puntos procedentes de Paragon; prfLoad recorta por nivel, no por la regla total. No cambiar ahora; fijar contrato de migración.
- renderTree reconstruye el SVG junto con render general; ya existe zoom, arrastre/pellizco, conectividad, perfiles y joyas. Con mil nodos, redibujar siempre y una capa SVG por nodo/edge no es una apuesta segura.
- Pasivas clásicas entran por S.tr en calc(); perfil Loot 2.0 construye char(s) con clase, nivel y equipo, sin pasivas propias. evaluateCalibrated admite modificadores positivos de fuente única y límites, pero la auditoría 007H rechaza aportes externos no validados. Varias claves clásicas son transformaciones con pérdidas, no simples bonificaciones. No conectar directamente la lista nueva a ambos motores.
- Reserva común de 100 puntos únicos/set/Cubo de 007G3 se conserva; el árbol tendrá presupuesto propio, más auditorías de combinaciones.

## 2. Filosofía y escala objetivo

Un atlas de disciplinas con siete raíces gratuitas, tres territorios próximos a cada clase y siete regiones compartidas. Regiones interconectadas por rutas alternativas; los puntos de inicio distintos afectan el coste de desplazamiento y acceso inicial, no obligan a jugar una única especialización. Los nodos generales de una región pueden ser utilizados por otras clases; efectos exclusivos sólo cuando su compatibilidad sea explícita y no interrumpa una ruta necesaria.

Objetivo de catálogo completo: 28 regiones × 60 nodos = 1.680 asignables, más siete raíces = 1.687 nodos visibles. Esto es una meta de arquitectura y contenido, no una afirmación de número de nodos de otro juego ni una exigencia de generar todo en un PR. Aumentar a 2.000+ sólo si variedad y utilidad lo justifican.

| Tipo | Por región | Total | Función |
|---|---:|---:|---|
| Menor | 36 | 1008 | Atributos, precisión, defensa, utilidad, rutas |
| Notable | 12 | 336 | Beneficio identificable, dos o tres stats relacionados |
| Especialización | 6 | 168 | Forma, cadencia, recurso o condición de una habilidad/familia |
| Engarce | 3 | 84 | Inserción de una joya compatible con presupuesto y propiedad |
| Maestría | 2 | 56 | Selección entre alternativas al completar una disciplina |
| Clave | 1 | 28 | Cambio de regla con coste de oportunidad explícito |
| Raíces gratuitas | — | 7 | Origen de cada clase |

No se debe rellenar el atlas con cientos de duplicados de + daño. El patrón gráfico puede reutilizarse; los efectos requieren revisión individual y una razón para existir. La imagen ARPG-atlas-pasivas-concepto.png dibuja las 1.687 marcas, con nodos abstractos; no constituye catálogo de stats ni grafo de juego listo.

### 21 territorios de clase (labels preliminares)
- Guerrero: Dominio del hierro (armas/impactos), Impulso (movilidad/presión), Fortaleza (resistencia/contraataque).
- Cazador: Rastreo (movimiento/percepción), Precisión (proyectiles/objetivos), Trampas (espacio/control).
- Arcanista: Canalización (recursos/cadencia), Resonancia (elementos), Control (zonas/recuperación).
- Paladín: Égida (guardia), Juramento (ventanas de ataque), Auxilio (protección/sostenimiento).
- Asesino: Sigilo (posición/ventanas), Filo (golpes rápidos), Evasión (movilidad y recuperación).
- Nigromante: Vínculos (invocaciones acotadas), Decadencia (estados persistentes), Custodia (defensa/recursos).
- Monje: Cadencia (secuencias), Equilibrio (recursos y movilidad), Temple (defensa activa).

### Siete territorios compartidos
Vitalidad, Resguardo, Artes de arma, Recuperación, Movilidad, Percepción, Eficiencia. No son clases. Las rutas de conexión permiten builds híbridas con coste; la identidad de las clases no depende de bloquear stats universales.

## 3. Puntos, rutas y presupuesto
Candidato a calibrar: hasta 120 puntos pasivos independientes (70 por nivel, 30 por hitos de campaña/expedición y 20 por hitos finitos de endgame). El jugador de endgame sólo podría asignar ~7,14% del atlas. Ninguna fuente se renueva al recargar, repetir misión o reiniciar región. Los hitos concretos requieren mapa e historia; hasta entonces los tests usan fixtures de otorgamiento. El presupuesto inicial puede variar por diseño. No adoptar de golpe ni mezclarlo con el Paragon clásico. Las reglas de Paragon 2.0 conservan autoridad separada.

Candidato adicional: máximo tres claves activas, maestría elegida una por nodo, coste de engarce y presupuesto de joya. No fijar números de DPS por tipo hasta comparar con 007H. Los nodos condicionales declaran evento, recarga, duración, límite de acumulación, etiqueta de origen e incompatibilidades. Prohibir ciclos infinitos de proc, ganancia de recursos por sí misma, conversión recursiva, inmunidad permanente, duplicación de poderes y bypass de requisitos. Las claves con desventajas necesitan reglas evaluables, no un modificador negativo improvisado en el evaluador actual. Las pasivas de fabricación/progresión económica necesitan pruebas de arbitraje, no deben ampliar el presupuesto sólo por invertir puntos.

### Ejemplos de candidatos (sin valores finales)
- Guardia recuperada: bloquear una vez habilita una respuesta controlada; no se dispara a sí misma.
- Paso de aguja: mejora espacio de evasión con coste de recuperación/defensa, sin atravesar muros.
- Foco lento: ataques canalizados más efectivos a cambio de cadencia/movilidad; no aumentar ambos simultáneamente sin coste.
- Custodia vinculada: un número limitado de invocaciones aporta defensa alternativa, no resucitación infinita ni pago por esbirro.
- Arco de contención: proyectil condicionado por dirección/objetivo real, sin reflejarse indefinidamente.
- Especialización de herrero: sólo si se aprueba presupuesto económico separado y no crea fabricación-vender-desmantelar rentable sin límite.

Cada nodo deberá ser legible de manera aislada, y su resultado combinado trazable. Evitar ventajas de combate dependientes sólo de presionar muchas veces una tecla.

## 4. UI de producción
Una única pantalla de talentos dentro del diario, a resolución adaptativa, no menús adicionales. Panel de detalle y barra pequeña de puntos; en móvil detalle deslizable, controles con áreas táctiles adecuadas. Vista general de regiones, vista de disciplina, zoom al nodo. Búsqueda por etiqueta, clase, stat y efecto; resaltar coincidencias y caminos sin comprar automáticamente. Filtros cosméticos, mini mapa, centrar clase/selección, navegación por teclado/mando. Distinción por forma y símbolo además de color: asignado, alcanzable, bloqueado, planificado y requisito no cumplido. Selección sólo inspecciona; asignar/reembolsar exige acción explícita; un drag nunca compra. Mostrar ruta más barata en puntos, bonificación prevista y explicación de requisito. Guardar planes offline sin conceder stats. No recrear interfaz, assets o símbolos distintivos de otro juego. No requiere WebGL para representar el grafo: Canvas/SVG eficiente para mapa de talentos es compatible con juego mundial 3D.

## 5. Arquitectura propuesta
`js/passives-v2/catalog.mjs` (schema, IDs inmutables, regiones), `graph.mjs` (aristas, BFS con coste, validación por clase), `allocation.mjs` (estado versionado, puntos, comandos puros, citas/respec), `effects.mjs` (sólo traductor de fuentes canónicas al evaluador; ninguna fórmula duplicada), `ui.mjs` (modelo de vista y eventos). Layout y etiquetas separados de reglas. Identidad de nodo no cambia por traducción, posición o rediseño. Aristas bidireccionales salvo reglas explícitas; ninguna clase puede tratar las otras seis raíces como gratuitas o puentes. Rutas siempre alcanzables desde raíz propia. Cualquier nuevo efecto especial se declara y prueba antes de activar.

Estado propuesto: versión y hash de catálogo, clase, raíz derivada de clase, IDs asignados únicos, puntos por fuentes identificadas, maestrías (opción por nodo), referencias de joya no duplicadas, planes sin efectos; recibos de adquisición y revisión de guardado si corresponde. La autoridad de puntos vive en la progresión; estado no acepta "puntos libres" arbitrarios. Operación de compra y refund atómica, quote de ruta no escribe estado, reembolso sólo si la conectividad se conserva. El planificador no es autoridad de estadísticas.

Migración: snapshot legado con S.tr/jwe/joyas, clase y perfiles; conservar copia independiente, tabla de IDs únicamente para equivalencias comprobadas, de otro modo ofrecer reinicio con puntos recalculados legítimamente y liberar joyas sin destruirlas. Ensayar carga, importación, cambio de personaje, reset, Hardcore y rollback. No borrar pasivas antiguas ni bonificaciones de partidas hasta revisión expresa. No sumar pasivas v1+v2, ni crear nodos clásicos virtuales para duplicar efectos. Un identificador proveedor por contribución (p.ej. pasiva/<id>/<stat>), validado contra nodo asignado y versión. Las bonificaciones 2.0 se comparan con sin pasivas, rutas medias y optimizadas por cada clase; revisar DPS, EHP, TTK, coste, condición, tasas y caps. No tocar core, equipo, 007G3 o auditoría 007H durante el primer corte.

## 6. Entregas propuestas (IDs provisionales, no duplican tickets ARPG-009 etc.)
PAS-01 — Catálogo, grafo, estado y pruebas aisladas: 7 raíces + 120 asignables piloto (7 grupos × 12 y 2 compartidos × 18); validar estructura, costos, conectividad por clase, reembolso, integridad, serialización, rutas y planes. Prueba de estrés topológica con 1.680 nodos sintéticos (sin afirmar contenido diseñado). Sin integración de motor.
PAS-02 — Visor: expandir mapa en panel/laboratorio externo temporal, zoom, arrastre, búsqueda, filtros, ruta, vista previa y accesibilidad; prueba desktop y móvil. Medir FPS/frame-time de interacción y memoria en grafo grande con dispositivo identificado; no agregar menú de jugador.
PAS-03 — Catálogo completo por regiones: 420 → 840 → 1.680 asignables reales; 28 regiones, validación semántica, compatibilidad, evitar duplicados inútiles. Revisar propuestas por lotes antes de añadirlas.
PAS-04 — Balance y sinergias: presupuestos individuales y agregados, 7 clases × ofensiva/defensiva/híbrida × tramo, niveles intermedios y 70, objetos ancestrales/primordiales, máximas estrellas/gemas, poderes únicos, sets/Cubo, condiciones apagadas/representativas/techo, estrategias alternativas. La auditoría debe aceptar únicamente pasivas derivadas de catálogo y estado validado; no eliminar su defensa contra aportes libres.
PAS-05 — Integración: adapter experimental independiente, guardado/migración, árbol como único origen autorizado del nuevo cálculo cuando la integración 007I2/008F esté lista. Volver al clásico conserva partida. No activar por defecto hasta paridad funcional y aprobación del diseño.
PAS-06 — Pulido e identidad: iconos/materiales originales, accesibilidad, revisión con biblia aprobada, calibración con juego real y optimización física PC/Android.

Pruebas mínimas piloto: IDs duplicados; referencia inexistente; arista a sí misma/duplicada; rutas desconectadas; raíz ajena; compra desconectada; doble compra; saldo insuficiente; reembolso con desconexión; reset y planes sin cambio; maestría no elegible; joya duplicada; save roundtrip; import inválido/revisión; entorno 1.680 nodos; límites numéricos; determinismo ante cambios de orden. Superadas en futuro, no ejecutadas ahora.

## 7. Próxima instrucción para Codex
Primero revisar PR #20 y #21, que siguen abiertos. Confirmar hashes, ejecutar su suite combinada y smoke con Chromium real de PC; probar teclado, mando/táctil, esquiva, peligros, los siete modelos, guardados y perfiles. Documentar resultados reales. Fusionar en orden #20 → #21 sólo cuando estén listos para revisión, comprobar regresión tras cada merge. No reescribir motor ni instalar dependencia sin aprobación.

Luego iniciar PAS-01 en rama independiente desde main actualizada: crear núcleo Pasivas 2.0 aislado, con 7 raíces y 120 nodos reales de muestra, 1.680 sintéticos de estrés, grafo y comandos puros, IDs estables, pruebas y especificación. Reservar diseño visual completo, nuevo balance, migración y cambio de motor para entregas posteriores. Consultar MECANICAS_FUTURAS.txt; no duplicar pasivas, joyas o Paragon clásicos. Proponer y documentar los valores piloto, no convertirlos en canon ni activar para jugadores. Entregar PR pequeño con pruebas y pasos de reproducción.
