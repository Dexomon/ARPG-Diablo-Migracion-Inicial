# GODOT-087C · Comercio con mochila

Fuente 138A `81fbfd6c`. La tienda muestra dos cuadrículas con el estilo de 086C, hasta 12 columnas y 60 posiciones con la capacidad habitual. En anchos reducidos hay menos columnas y desplazamiento vertical. Las pestañas Armas, Equipamiento y Recomprar, la búsqueda y los filtros afectan solo a la tienda. La mochila usa las ofertas de venta de la autoridad, excluye el equipo puesto y el alijo y marca las piezas protegidas con un rombo.

## Uso y criterio de surtido

- El mercader abre la tienda. El herrero y el armero conservan el taller y ofrecen **Comerciar** en la cabecera. En Expediciones el acceso depende de que el comercio esté habilitado.
- Seleccionar permite inspeccionar y confirmar. Arrastrar desde la mochila a la tienda o pulsar Mayús + clic izquierdo solicita la venta inmediata por la misma vía de cotización. El precio aparece en la descripción. Se conservan los bloqueos anteriores, incluidos favoritos, modificaciones y rarezas superiores a poco común.
- El mercader ofrece armas compatibles, anillos, amuletos, botas y guantes ligeros. El herrero ofrece armas, cascos, corazas, guantes y botas blindados. El armero se centra en armas, cascos, corazas y guantes blindados. El catálogo solo tiene una base de botas y una de guantes. Se consideran blindados si tienen un afijo explícito de armadura positivo. No hay cinturones en el catálogo actual.
- El generador canónico sortea hasta tres piezas por ranura entre candidatos válidos. Puede faltar alguna familia. La oferta se renueva al cambiar de nivel o iniciar otra sesión. Volver a abrir o actualizar la cotización conserva las bajas de stock. Cada puesto mantiene su propia recompra al precio pagado por la pieza durante la sesión, incluso al renovar el surtido. El filtro de oficio solo rige la compra de mercancía nueva.
- Sin cambios de guardado, precios, atributos ni efectos. La revisión de la autoridad y el recibo de un uso protegen la operación al cambiar de puesto. El arrastre identifica mochila, revisión y oferta.

## Verificación

Parche aplicado con `git apply --check` y `git apply` en una copia de la distribución `a2c94a2b`. Pasaron los 24 scripts de Python de `tests/integration_qa_v2/` y `git diff --check`. Estos controles no ejecutan GDScript.

Pendiente con A en la distribución ensamblada y perfil descartable, desde la raíz de Godot.

```sh
godot --headless --path . --script res://tests/merchant_authority_smoke.gd
godot --headless --path . --script res://tests/merchant_view_v2/smoke.gd
godot --headless --path . --script res://tests/service_menus_smoke.gd
godot --headless --path . --script res://tests/integration_qa_v2/merchant_heraldry.gd
godot --headless --path . --script res://tests/integration_qa_v2/hub_trade.gd -- --no-save
```

En pantalla comprobar ambos accesos, foco y desplazamiento, comparación 3D, arrastre sobre casillas vacías y ocupadas, cancelación fuera del puesto, venta rápida con Mayús, favoritos, recompra en el mismo puesto y conservación de oro e identidad al cambiar de vendedor. Verificar que al cerrar se recupera el control del personaje.
