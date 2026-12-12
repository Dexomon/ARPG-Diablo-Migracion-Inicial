# GODOT-062C · Asignación y vista previa de Paragon en World V2

Sobre #391. El botón **Paragon** o P en el refugio abre el reparto del personaje V2. Muestra puntos libres, XP de rango y las cuatro ramas. Cada rama enseña el aporte actual y las opciones que se pueden pagar, de uno y diez puntos. Los porcentajes proceden de `balance/curves.gd::bonus`. Describen la contribución de esa rama. El cambio de DPS o vida final también depende de las demás fuentes y límites.

El panel de V2 deriva del panel de la arena. Pide confirmación para devolver los puntos y conserva el rango y la XP. Se usa la instancia de ParagonAllocation que WorldV2Rewards ya captura y restaura. Al reasignar se recalcula la evaluación completa del jugador. No se escriben rangos de prueba, no se otorgan puntos nuevos ni se toca el Atlas.

## Pruebas pendientes para el equipo

1. Probar P y el botón con nivel inferior a 70, a 70 sin puntos y con un rango natural. Revisar el saldo y que no se pueda asignar diez con nueve libres.
2. Con diez libres, contrastar la vista previa con el aporte después de asignar. Repetir en cada rama, revisar las estadísticas sin sumar dos veces las contribuciones. Comparar la vida antes y después de asignar defensiva con el personaje herido.
3. Cancelar la redistribución, revisar saldo, confirmar y verificar la devolución completa sin cambiar el rango ni la XP.
4. Guardar el personaje V2 con distribución mixta, volver a cargar y comparar. Revisar que el cambio de expedición no herede puntos ajenos. Verificar bloqueo fuera del refugio.

Sin ejecución de Godot por pedido de Dexo. Quedan pendientes la presentación, el redondeo visible y la revisión de las señales en el ensamblado.
