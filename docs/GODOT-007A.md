# GODOT-007A · Atlas de disciplinas

Port PAS-01 sobre #53, 9d1aaf24a404bdfbed111f59e29c7842006be98c. [Contrato para A](../contracts/PASSIVES_API.md). El catálogo reproduce 120 posiciones asignables, siete raíces, nueve regiones y 151 conexiones de pilotDefinition(). Son posiciones lógicas identificadas por ID; el piloto carece de coordenadas de pantalla.

El constructor comprueba IDs, tipos, costes, regiones, raíces, opciones, requisitos de maestría, aristas y alcanzabilidad desde cada raíz sin atravesar otra raíz. Admite hasta 4096 nodos y 32768 aristas, límites técnicos del puerto para definiciones externas. Dijkstra con heap conserva el mejor coste por nodo y claves consumidas; desempata por claves e ID. Selección, plan, recibos y referencias pertenecen al personaje autorizado. El piloto no entrega premios ni escribe partidas.

## Verificación

Node 24.22.3 y Godot 4.7.2 Linux headless. Desde la raíz:

```sh
node godot-prototype/tests/passives/oracle.mjs > /tmp/atlas-007a.jsonl
godot --headless --path godot-prototype --script tests/passives/parity.gd -- /tmp/atlas-007a.jsonl
node --test --test-isolation=none tests/passives-v2/*.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs
```

940 casos contra JS, cero diferencias. Las 853 cotizaciones incluyen los 840 pares clase/objetivo iniciales. Se compararon rutas, asequibilidad, saldo, estados y huella. El ensayo incluye definición alternativa ponderada, tres claves, dos maestrías, joyas, revisiones extremas, reembolsos, objetivos y recibos inválidos. Una secuencia encadena resultados reales de Godot y restaura desde JSON en cada paso. Se prueban además nueve definiciones inválidas, el alias de clase, copias defensivas y profile_v3.json generado por Node. Tolerancia numérica cero. El primer cotejo distinguía los tipos int y float que Godot usa para el mismo entero antes y después de JSON; se corrigió el comparador conservando igualdad exacta y separación de booleanos.

Atlas web 15/15 pruebas y suite JS completa 163/163. El editor informó restricciones para abrir sockets locales durante la importación. El ensayo del núcleo se ejecutó sin red ni montaje de 002E. El rendimiento de grafos grandes en Godot y la aceptación de UI quedan pendientes. GODOT-007B continúa en cola. Para integrar, A deberá proporcionar la autoridad real y confirmar únicamente estados aceptados.
