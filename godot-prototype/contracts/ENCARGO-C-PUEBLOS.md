# Contrato de visitas a los pueblos

Esta revisión amplía #544 sobre #545 (cf255f58). Para el ensamblado se necesitan los tres archivos scripts/integration_c/encargo_{villages,settlements,crafts}.gd y los enlaces de scripts/arena.gd. Mantener las dependencias previas de ciudadanos, menú y catálogo del mundo. Revertir este bloque completo recupera las cinco visitas de #545.

## Entrada y vuelta

- El catálogo usa 25 claves del grafo vigente. Cada sufijo 0–4 combina f, h, c, r y m. Sin pueblos en guaridas, sótanos, Refugio o Expedición.
- Una señal por zona, a 3,25 m al este de la piedra. Cuando falta piedra se ubica 2,1 m al este de la llegada efectiva, dentro de la celda de seis metros. Si se vuelve a entrar desde otra puerta, la referencia pasa a ser la nueva llegada.
- E a menos de 1,85 m. La puerta y la piedra mantienen prioridad. Se comprueban vida, transición, acciones, canalización, enemigos y apariciones pendientes en 12 m. La vuelta rápida al Refugio sigue limitada a f0–f4.
- El anexo suspende y oculta la región. No se revela su posición en el mapa. H desde el pueblo o E en su salida devuelve al punto guardado, conserva la instancia y restaura la cámara. Se destruye el anexo al salir.
- La conversación muestra la memoria local y las cuatro rutas hermanas. Los nombres de zonas proceden de World.display_name. La lista es informativa y no autoriza viajes.

## Datos

Village.PLACES referencia el catálogo de encargo_settlements.gd. Cada registro tiene name, square, colors (suelo, muro, cubierta, distintivo), center, church, homes (pares X/Z en metros), locals (tres pares de nombre y texto), landmark (motivo), threads (fuentes narrativas) y memory (historia local). Los motivos centrales se dibujan en los mismos lotes de mallas que las fachadas. Sólo se construye el asentamiento visitado.

Village.build(zone, hero) admite las claves del catálogo. contact devuelve -2 para la salida, -1 sin contacto y 0–2 para los interlocutores. line(index), history() y roads() alimentan Dialogue.prepare. Conservar el metadato resident_id y el orden de locals. Los cinco originales usan village/índiceDeActo/índiceLocal desde cero. Los nuevos usan village/zona/índiceLocal. Ejemplos válidos son village/0/2 y village/m2/0. No hay altas de misiones, cobros, guardados ni permisos de viaje.
