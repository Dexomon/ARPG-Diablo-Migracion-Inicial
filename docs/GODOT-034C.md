# Regresión de integración transaccional

Comando desde godot-prototype: python tools/transaction_integration_qa/run.py. Copia temporal de play/godot 9c1bd6ffb812380b5de9d945535da3d0c7176af5, superposición exclusiva de vistas y pruebas de C. Diez entradas Godot ejecutadas sin errores, incluyendo 761/761 del alijo y 63/63 de presets. El script regenera el oráculo Node del Atlas y aísla XDG_DATA_HOME por prueba.

| Dominio | Criterios observados |
|---|---|
| Alijo | Rechazo de duplicado, equipado, bolsa/alijo lleno, personaje o revisión ajena; sin cambio tras fallo de escritura simulado; una sola pieza tras recargar el candidato. |
| Preset | Siete clases, seis slots, runas, Atlas/Paragon y referencias ausentes; presentación sin coste inventado ni ejecución de equipamiento/cooldown. |
| Actividad | Consulta, inicio, abandono, victoria inyectada por autoridad simulada, reclamo único, reloj, timeout y bloqueo reentrante. |

Atlas JS/Godot: null-jewels sí/no, null-revision no/sí, non-string-removal sí/no, trailing-comma no/sí. En ambos se rechazan recibo sin respaldo, revisión ajena y clase cruzada; ambos aceptan clave JSON repetida. Se propone un adaptador explícito que rechace ambigüedades y consulte al núcleo con autoridad separada. A debe validar recuperación tras fallo real de disco y la liquidación atómica de recompensas en gameplay.
