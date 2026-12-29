# GODOT-124C · Dos cargas con runas distintas

Base de C en #578, `c44d212f`. [Contrato](../contracts/GODOT-124C.md). La matriz [123C](../tests/integration_qa_v2/c123_runes.csv.txt) identifica las 120 filas RU de C que modifican recarga entre 157 numéricas. Incluye 67 de tiempo, 48 combinadas con potencia y 5 con invulnerabilidad. El catálogo, el coste y las curvas permanecen intactos.

## Reproducción y cambio esperado

Con un guerrero descartable de nivel 16 o superior, asignar Grito de Guerra a una de las primeras dos ranuras. Sin reducción de equipo, usarlo sin runa y equipar Rápida antes de agotar la primera recarga. Tras el bloqueo corto, gastar la segunda carga. Medir desde el primer uso, descontando las pausas del menú.

| Orden | Antes, por lectura del código | Ahora, esperado |
|---|---|---|
| Sin runa y luego Rápida | 12 y 24 s | 12 y 19,2 s |
| Rápida y luego sin runa | 7,2 y 14,4 s | 7,2 y 19,2 s |

El segundo gasto reutilizaba la primera duración. Ahora cada uso conserva su cotización. La ficha activa, el texto al pasar el puntero y Comparar comparten el detalle de cambios con el mismo descuento de equipo. Se explicitan perforación, duración de aliados y pulsos de curación. En Contagio la vía de infección ignora la potencia. Se señala en la ficha y se reserva cualquier ajuste de daño a A.

## Verificación desde la raíz del proyecto

```sh
python3 -B tests/integration_qa_v2/c124_recharge.py
for f in tests/integration_qa_v2/*.py; do python3 -B "$f" || echo "$f"; done
godot --headless --path . --script res://tests/integration_qa_v2/c124_recharge.gd
```

Ejecutado en Python con siete clases y 720 combinaciones de orden y descuento. Se comprueba el oráculo decimal y la conexión estática. La rama fuente aislada dio 50/56 scripts. Seis requieren modelos o datos de mapas de la instalación acumulada. Allí pasaron los 56/56 con los cambios de C.

Pendiente en Godot con A y Dexo. El último comando prepara una escena descartable por clase, usa la autoridad de barra, ejecuta 240 pares de lanzamientos, prueba retirada de runa, coste, rechazo del tercer uso y recuperación. No certifica daño ni la interacción manual del menú. Revisar también la ficha con equipo y el cambio de ranura. No cerrar RU ni CLS por estos controles estáticos. Para revertir, retirar el commit de este bloque antes de ensamblar. No hay migración de partidas.
