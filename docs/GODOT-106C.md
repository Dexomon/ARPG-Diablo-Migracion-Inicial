# GODOT-106C · Piloto de la Cripta de las raíces

Sobre 105C #567 en `4151a9cd51133c508e4db53206c489ec8f5f9d0b`. Rama `feat/godot-106c-forest-visit`. Primer consumidor de campaña, experimental y optativo. No habilita las demás variantes.

## Recorrido para A y Dexo

1. Abrir el paquete ensamblado con un personaje de prueba en el Refugio del acto I. En pausa elegir **Mazmorras** o pulsar M.
2. Seleccionar la primera cripta y activar **Cripta de las raíces · Piloto**. Confirmar dos veces. Cambiar de opción entre confirmaciones debe cancelar la anterior. El acceso directo por la puerta y el botón sin marcar mantienen la geometría original.
3. Comprobar el dibujo del minimapa y los pasos entre muros. En las galerías hay raíces y ámbar que iluminan la piedra. Son ornamentos sin colisión, premio ni interacción.
4. Derrotar al guardián antes del resto. El portal sigue cerrado hasta eliminar todas las amenazas. Recoger el botín y usar el portal abierto. Debe volver al primer Refugio con un único informe y sin pago extra.
5. Repetir abandonando desde el tablero y luego al morir, eligiendo revivir en el Refugio. Verificar liberación de la vista y que al reabrir está desmarcado el piloto. La opción de revivir donde se cayó sigue conservando la visita.

El modo Expedición separado no usa esta entrada de arena. Queda fuera del bloque por pedido del propietario. El control de identidad, Balance, daño, entrega, portal, limpieza y retorno siguen en el flujo de campaña. Ver [contrato](../contracts/GODOT-106C.md).

## Evidencia y pendientes

En la distribución de prueba se ejecutaron 45/45 scripts de integración Python. El modelo independiente de 10 semillas reprodujo geometría, 1646 pasos de cuadrícula entre entrada, posiciones, salida y retorno, y 27 nichos en total. Las comprobaciones estáticas verifican la ruta y la reutilización del emisor. No representan combate, pagos ni movimiento de un personaje en Godot.

```sh
for t in tests/integration_qa_v2/*.py; do python3 -B "$t" || exit 1; done
# Pendientes en el montaje importado por A
godot --headless --path . --script res://tests/integration_qa_v2/c105_forest.gd
godot --headless --path . --script res://tests/integration_qa_v2/c106_visit.gd
godot --headless --path . --script res://tests/integration_qa_v2/c106_visit.gd -- --no-forest-crypt
godot --headless --path . --script res://tests/dungeon_gameplay_smoke.gd
```

El smoke de 106C usa un personaje descartable sin checkpoints y golpes forzados sobre actores reales. Siguen pendientes el recorrido natural, la inspección visual, la respuesta táctil y el rendimiento. Para desactivar, usar `--no-forest-crypt` después de `--`. Para retirar el código, revertir el parche de 106C antes de 105C. Sin migración de guardados.
