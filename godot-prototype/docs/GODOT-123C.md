# 123C · Validación y matriz de runas

Base #577. Fuente de tareas en coordination/edran, revisión 1c103767,
docs/team/backlog/2026-12-09/BACKLOG_C.csv. Se cotejaron los 157 ID RU de C
con skill_core/catalog.json, en grupos de 50, 50, 50 y 7. Las otras 543 fichas
solo se leyeron para comprobar la partición. No se cambiaron efectos ni catálogo.

## Hallazgos y alcance

Antes, ExecutionSpec.supports consultaba habilidad e índice sin verificar
que los datos recibidos correspondieran a esa pareja. Un cambio de coste o
una runa ajena con igual índice podía devolver soporte afirmativo. Ahora
comprueba ambos documentos antes de la caché. El juego ya reconstruía los
planes desde catálogo. No se demostró una alteración de daño o guardado.

El comparador muestra cifras de radio, invulnerabilidad, coeficiente, potencia
o duración cuando corresponden. Cuatro habilidades ya perforan sin runa.
En estos casos se distingue el cambio de coeficiente de la perforación que
ya existía. En cuatro curaciones la adaptación reparte la misma cantidad
en pulsos. No se interpreta la duración como curación adicional.

| Modificadores | Filas |
| --- | ---: |
| Recarga | 67 |
| Potencia y recarga | 48 |
| Duración | 19 |
| Radio y coste | 9 |
| Perforación y coeficiente | 9 |
| Invulnerabilidad y recarga | 5 |

## Verificación reproducible

Ejecutados los dos comandos Python, el segundo con la ruta local a la copia
de coordinación. Los 55 scripts Python de integración pasaron en el montaje.
Se verificaron también las rutas estáticas de precarga y herencia desde los
22 GDScript modificados de 118C–123C. Se alcanzaron 295 scripts, sin rutas
ausentes ni ciclos en estas dependencias. Esto no compila el proyecto.

```sh
python3 -B tests/integration_qa_v2/c123_runes.py
python3 -B tests/integration_qa_v2/c123_runes.py --backlog "$COORD/docs/team/backlog/2026-12-09/BACKLOG_C.csv"
```

El segundo comando admite --write para regenerar la matriz en un árbol de
desarrollo. Los cálculos de referencia de coste y recarga usan equipo neutro.
El chequeo en motor queda pendiente con A. Ejecutar en proyecto ensamblado
e importado desde godot-prototype, con perfil descartable.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/c123_runes.gd
godot --headless --path . --script res://tests/skill_execution_core/test.gd
godot --headless --path . --script res://tests/ui/skill_gameplay_smoke.gd
godot --headless --path . --script res://tests/skill_execution_core/gameplay.gd
```

Revisar nivel previo y exacto, índice fraccionario, identidad falsa, caché
caliente, recursos insuficientes y recarga. Para el teléfono seguir
[GODOT-122C](GODOT-122C.md). Verificar en Comparar runas que Expansivo
de Golpe Sísmico aumenta el radio y que el coste base pasa de 15 a 17 de
Furia sin equipo de reducción. Revertir el commit completo no cambia partidas.
