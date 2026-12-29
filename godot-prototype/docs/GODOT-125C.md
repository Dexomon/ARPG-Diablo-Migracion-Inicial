# GODOT-125C · Banco determinista de las siete clases

Base #579, 88e923ee. Sigue la serie 118–124C. Apoya CORE-051, CORE-054 y CLS-*-09. [Contrato y métricas](../contracts/GODOT-125C.md). No cambia atributos, balance, HUD ni partidas. No sustituye el análisis externo G018.

## Condiciones

Los niveles 10, 35 y 70 representan inicio con una runa ya desbloqueada, mitad y tope. Cada fila enfrenta a un élite de su nivel en Normal. Se compara primero la misma clase y nivel cambiando sólo el arma. El resto del equipo se conserva. Los cruces entre clases describen estas tiradas, sin igualar la calidad aleatoria de piezas diferentes.

1. Loot 007D.1, semilla 125, encounterId `c125/{cls}/{level}`, rewardId `equipo`, fuente normal, dificultad 0 y nivel de encuentro igual al del personaje. Tomar el primer objeto equipable por ranura y la siguiente arma compatible entre ordinales 0–255. Se descartan las repeticiones de otras ranuras. Nunca se elige según DPS.
2. Sin Paragon, gemas, Atlas, poderes, conjuntos, taller ni efectos temporales. Usar EquipmentStats.evaluate con los originales verificados. Se mide el DPS básico que consume Player.apply_calibrated_stats. La vida de la ficha conserva decimales antes de redondear los puntos del actor.
3. Guerrero, cazador y arcanista usan habilidad 0 y runas 0, 3 y 4 por etapa. Paladín y nigromante usan habilidad 0, asesino y monje habilidad 2, con runas 0, 1 y 2. Se valida la barra y se mide el primer contacto directo. No se agregan proyectiles hipotéticos, eco, veneno ni golpes secundarios. Recarga por lanzamiento y recurso al segundo se informan aparte.
4. TTK continuo de ataque básico, con golpes esperados y sin desplazamiento. Para supervivencia se repite el ataque del élite por separado como físico y elemental. No se suman ambas mitigaciones.

## Resultados ejecutados fuera de Godot

Node.js 24.22.3. El oráculo usa generateLoot, verifyLoot, evaluateLootCharacter, enemy, attack y defense del motor histórico. Para los términos exclusivos de Godot se generan expectativas independientes a partir del catálogo, la regla de redondeo del coste y la regeneración documentada en el controlador. El cálculo de TTK sigue audit.mjs. Se repitieron ambas generaciones y se verificó el archivo exacto. Los intervalos corresponden a las siete configuraciones iniciales de cada etapa, antes de cambiar el arma.

| Nivel | DPS básico | TTK élite (s) | Vida efectiva física | Vida efectiva elemental |
|---:|---:|---:|---:|---:|
| 10 | 18,52–22,96 | 18,42–22,84 | 430–600 | 385–455 |
| 35 | 89,96–130,70 | 15,62–22,70 | 1.155–1.551 | 1.058–1.228 |
| 70 | 998,69–1.498,28 | 12,35–18,53 | 4.754–5.241 | 4.429–4.857 |

De 21 reemplazos, 11 mejoran DPS y 10 lo reducen. En cuatro, vida y DPS cambian en sentidos contrarios. El cazador de nivel 35 cambia daga por arco, gana 13,63 de vida, pierde 15,31 de DPS y tarda 2,63 s más. No se deduce una clasificación de clases ni una rotación óptima. Algunas muestras de los niveles 10 y 35 superan la referencia histórica de 20 s para élites usando sólo ataque básico. Antes de ajustar coeficientes hacen falta rotaciones reales y varias semillas.

## Reproducción

Desde la raíz del repositorio fuente se ejecutaron estos comandos.

```sh
node godot-prototype/tests/integration_qa_v2/c125_oracle.mjs
node --test tests/balance-v2/*.test.mjs
python3 -B godot-prototype/tests/integration_qa_v2/c125_builds.py
```

Los 13 archivos de Balance pasaron. Se comprobaron 21 configuraciones, 42 evaluaciones y 777 diferencias. El oráculo sólo se regenera agregando `--write` y revisando el diff. La copia para PC incluye el resultado. La ejecución de Node necesita el repositorio fuente.

Desde la raíz del proyecto acumulado para PC pasaron 57/57 scripts de Python de tests/integration_qa_v2. Este comando de motor queda pendiente para A y Dexo.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/c125_builds.gd
```

Se espera una matriz completa reproducible, cero fallos, igualdad exacta de las restas internas y tolerancia entre motores de 1e-9 por el mayor entre 1 y el valor absoluto de referencia. El test compara identidad, procedencia y métricas. También rechaza clases y niveles inválidos, NaN, infinitos y claves incompatibles. Las expectativas JS no acreditan paridad ejecutada ni pruebas de gameplay. Revertir el bloque retirando sus rutas c125 y ambos documentos. No hay cambios en datos persistentes.
