# Presupuesto y persistencia del árbol clásico

Base de reproducción `main@5b748e8`. El constructor inicial de seis brazos contiene 55 nodos. Más adelante el inicializador que usa el alias `T=TREE` añade carriles laterales y prolonga los brazos. El grafo activo al cargar una partida tiene **601 nodos, 600 asignables y 1.068 conexiones bidireccionales**. Ocho notables funcionan como engarces. La afirmación del plan histórico sobre un límite de 54 asignables corresponde únicamente al primer constructor. El logro de 100 asignaciones sí es alcanzable con suficiente Paragon.

## Reproducción en dos perfiles descartables

Chromium ejecutó las rutas reales de compra, guardado y restauración de build en clásico y en Loot 2.0. Para reproducir sin subir un personaje durante horas, se fijaron los contadores y se preparó una asignación conectada.

| Caso | Base anterior | Corrección |
|---|---|---|
| Nivel 70, P3, 70 nodos y compra del nodo 71 | Compra aprobada. Cargar el perfil conserva 70; aplicar el recorte al conjunto original conserva 0. | Compra aprobada. Ambas operaciones conservan 71 y quedan 0 puntos. |
| Nivel 4, P3, cinco nodos | El perfil aplica cuatro; el recorte elimina los cinco. | Ambas operaciones conservan cinco. |

El primer estado es alcanzable jugando. La restauración de build es una operación ordinaria. El segundo requiere reducir el nivel tras obtener Paragon, usar administración o preparar una partida. La reproducción invoca el recorte directamente para aislarlo; el recorrido correctivo prueba también el selector de nivel y el ajuste de administración.

## Contrato y alcance

- **Autoridad.** `treeBudget()` devuelve nivel + suelo de Paragon/3. `pts()` resta sólo los asignados. La raíz está siempre activa y es gratuita. La compra exige ID del catálogo, adyacencia y saldo. Quitar un puente manualmente se rechaza si desconectaría descendientes.
- **Normalización.** `validatedTree` toma el conjunto completo de IDs candidatos. Desde la raíz recorre en anchura las adyacencias en el orden fijo del catálogo y se detiene en el presupuesto. Sólo visita candidatos conectados; ignora la raíz explícita, duplicados e IDs desconocidos. Conserva exactamente el mínimo entre presupuesto y número de candidatos alcanzables. Cada uno entra por una arista a un nodo ya visitado, por lo que cualquier prefijo elegido sigue conectado. Dos permutaciones conservan los mismos IDs. La salida mantiene su orden relativo original para preservar el recorrido de efectos de las partidas válidas.
- **Experiencia y nivel.** Las bajas, la simulación de bajas y la apertura de alijos consumen XP para subir nivel hasta 70 y luego Paragon. Contratos y campaña también pueden abonar XP. Los ascensos y los controles de administración que sólo aumentan nivel o Paragon amplían o mantienen el saldo. El selector de nivel y `ACT.lvd` sí pueden reducirlo. Crear otro personaje inicia el perfil de partida correspondiente. Los ensayos internos que cambian temporalmente nivel/Paragon no constituyen progresión.
- **Renacer.** El manejador existente conserva nivel 70 y reinicia Paragon y sus asignaciones propias. Antes de recalcular estadísticas se normaliza el árbol clásico al nuevo presupuesto de 70. La prueba interna de Renacer aísla el árbol activo y suspende el autoguardado durante su simulación.
- **Partidas y perfiles.** La carga efectiva, incluidas las importaciones aceptadas que reinician la página, normaliza los contadores antes de validar todos los IDs. Se conserva el formato de guardado, las claves por modo, los respaldos y los requisitos de importación. Restaurar una build crea una copia de sus datos: ajustar la asignación activa o editar Paragon, pasivas o runas después no reescribe el perfil almacenado. Sólo Guardar perfil sustituye esa instantánea.
- **Consumidores.** El cálculo de estadísticas, el HUD de puntos, los logros y los engarces leen el conjunto activo. La referencia y la pieza de joyería permanecen en la partida si su nodo queda fuera; su contribución deja de estar activa. No se reasignan joyas ni puntos de Paragon del equipo.

## Verificación y reproducción

```sh
node --check js/main.js
node --test --test-isolation=none tests/classic-passives/*.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs
export THREE_R128_PATH=/ruta/three.min.js
python tools/classic-passives/smoke.py
python tools/classic-passives/smoke.py --baseline --root /ruta/checkout-5b748e8
```

Los tests Node construyen ambos tramos del catálogo real. Comprueban la máxima cardinalidad y conectividad con niveles 1–70 y seis valores de Paragon, cuentas sin saldo, IDs inválidos, orden invertido, devolución de hojas, rechazo de puentes y aislamiento de perfiles. El smoke usa una sesión de navegador nueva por modo, elige cada clase mediante la creación de personaje, comprueba recortes, joyas, estadísticas y Renacer, y ejercita importación y recarga de un fixture con formato v12.

Para una eventual PAS-05, conservar por separado la instantánea clásica original, sus perfiles y las referencias de joyas. El conjunto activo normalizado es una entrada reproducible para comparar o proponer equivalencias. La topología, los IDs y las fuentes de puntos del Atlas requieren una política propia. Esta corrección no implementa conversión ni concede recibos del Atlas.

## Resultados y límites

- Node v24.22.3: 156/156, incluidas las 152 pruebas de la base y cuatro regresiones nuevas. Sintaxis de `js/main.js` verificada.
- Chromium 156 con SwiftShader y Three.js r128 local: reproducción previa en ambos modos y comprobación de las siete clases por modo. En Renacer se preparó el requisito real, se asignó hasta el presupuesto anterior y se verificó que quedaban 70 conectados y cero libres. La importación de prueba preservó tres nodos válidos, descartó un cuarto por presupuesto y conservó el respaldo previo al saneado.
- Regresiones de navegador ejecutadas: gameplay y controles, presentación, revisión con importación de guardados de PR #17 y Hardcore, modelos 3D, laboratorio de Balance/Loot y visor de pasivas. Reproducción adicional con `python tools/presentation/review-smoke.py` y `ARPG_PREVIOUS_ROOT` apuntando al checkout histórico.
- El ensayo interno de Renacer se comprobó con un saldo numérico de fragmentos y 71 asignaciones activas. Su comprobación de recompensa preexistente presupone ese saldo; invocada aisladamente con el campo ausente dio falso aunque árbol y almacenamiento se preservaron. La suite Node y los recorridos específicos son independientes de ese detalle.
- Los contadores y los inventarios de ensayo se prepararon en perfiles descartables. El tiempo de progresión natural hasta esos valores, hardware físico y migración al Atlas quedaron fuera de esta revisión. Los respaldos o perfiles independientes pueden conservar árboles previos; el validador no puede reconstruir IDs que una versión anterior ya borró de todas las copias.
