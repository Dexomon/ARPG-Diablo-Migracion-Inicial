# 119C · Grimorio y seis ranuras

Base #573. CORE-005 y CLS-*-06/07, alcance de configuración de barra. Las fichas
de especialización por clase y recomendaciones siguen pendientes. Las seis
ranuras tienen ID incluso si el nivel impide usarlas. Las dos primeras muestran
su capacidad de dos cargas en la ayuda. El básico funciona por separado.

Antes, el panel consultaba la revisión más reciente al confirmar y descartaba el
resultado. Una edición intermedia podía cambiar qué habilidad se desplazaba.
Ahora muestra la ranura en el listado, anticipa la sustitución o intercambio y
rechaza una revisión distinta. Cambiar runa actualiza también el icono de la
barra. Se protege la consulta inválida y la configuración fallida.
Revertir el commit completo no requiere migración.

## Reproducción

51/51 scripts Python del proyecto montado y git diff --check correctos.
Se verificaron los 140 ID y 840 selecciones teóricas de barra inicial al nivel
máximo. 42 sin movimiento, 210 intercambios y 588 sustituciones.
Ejecutado el primer comando. Pendientes con A los demás.

```sh
python3 -B tests/integration_qa_v2/c119_slots.py
godot --headless --path . --script res://tests/integration_qa_v2/c119_slots.gd
godot --headless --path . --script res://tests/ui/skill_gameplay_smoke.gd
godot --headless --path . --script res://tests/skill_core/test.gd
```

La nueva prueba usa personajes efímeros, provoca una edición entre selección
y confirmación, intenta duplicar, cambiar de clase, quitar runas y equipar a
nivel insuficiente, recorre el catálogo y comprueba el inicio del básico con
recurso cero. Verificar además controles físicos y que al mover una habilidad
en recarga se mantenga el tiempo restante. Sin resultados de motor en esta entrega.
