# GODOT-063C · Comparar piezas y explicar las fuentes de poder

Sobre #392. Dos accesos desde el refugio de World V2 con botín activado. **Comparar** permite filtrar por ranura y elegir cualquier pieza de la mochila. En el inventario, **Ver fuentes y conjuntos** parte del ID ya seleccionado. En campo sigue disponible la comparación rápida de la mochila.

El inspector usa la validación del panel anterior y las mismas dos evaluaciones que la comparación breve. Muestra DPS básico, vida máxima, resistencia, armadura, gasto de resonancia y estados de los umbrales de conjunto. Lista fuentes perdidas, añadidas o modificadas por ID. Se pueden incluir las que permanecen y consultar la procedencia al pasar el cursor. Las fuentes se muestran antes de aplicar topes. Las métricas representan el resultado del evaluador en condiciones neutras. Cambiar una pieza puede liberar presupuesto y activar o desactivar fuentes de otras piezas.

Los cambios se simulan con `preview_replacement`. La vista no ejecuta operaciones, modifica objetos, concede efectos temporales ni equipa al personaje. Ante falta de compatibilidad se muestra el impedimento en lugar de presentar valores cero. Las piezas a dos manos sin contrato verificado siguen bloqueadas en el inspector.

## Preparación de la revisión de la serie

Tomar esta punta sobre #392 → #391 → #390 → #389 → #388 → #387 → #386. Ensamblar con Balance, Loot, Gemas, Economía, Poderes y Cubo. La fuente de gameplay aislada carece de módulos de esas ramas. Revisar la compatibilidad con los cambios de A posteriores a #383. Todos los cambios de interfaz son del piloto de combate de World V2.

1. Activar botín y XP y recargar un refugio. Comparar con mochila vacía, fabricar dos piezas de igual ranura y probar el filtro y una ranura vacía. Abrir también desde una selección concreta de la mochila.
2. Revisar resultados por clase, pieza de nivel incompatible, gemas, estrellas y afijos modificados. Contrastar las cuatro métricas con el panel rápido. Equipar manualmente en una copia descartable y contrastar el resultado en reposo.
3. Cambiar una pieza que rompe un umbral de set o afecta al presupuesto del Cubo. Verificar los estados antes y después y que los efectos condicionales inactivos no se sumen. Activar y desactivar las fuentes conservadas.
4. Revisar saldos, gemas, inventario y equipo antes y después de consultar. Cerrar y cargar otro personaje. Comprobar que no se conserva la selección anterior. Verificar foco, desplazamiento, tamaño de texto y navegación por teclado.

La revisión en motor queda para A y Dexo. Ninguno de los siete candidatos de esta tanda se declara aprobado en Godot.
