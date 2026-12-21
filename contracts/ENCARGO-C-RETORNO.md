# Derrota y condición del equipo

Integrar después de #543 y #544 sobre 140A.2. Exportar ambos módulos encargo_defeat.gd y encargo_durability.gd de scripts/integration_c, más los enlaces en arena.gd, hud.gd e items/inventory.gd. El cambio menor en encargo_villages.gd explicita dos vectores de las fachadas.

Arena conserva la pausa del menú y la identidad de la actividad. DefeatPanel.present(offer, refuge) muestra el coste o la razón del bloqueo. La señal chosen(here) solicita una sola acción. Arena vuelve a verificar actividad, panel visible y muerte antes de resolver. El retorno gratuito no depende de que el registro sea legible.

Cada Inventory tiene condition_book. configure(directory, owner) usa la carpeta del personaje y Profile.campaign_id. La ruta vacía conserva la condición sólo en memoria. Un perfil anterior arranca al máximo. El archivo auxiliar item_condition.json tiene esta forma.

```json
{"format":"edran-repair-1","owner":"ejemplo","valuesById":{"pieza-a":90,"pieza-b":0}}
```

Sólo se guardan IDs dañados con valores enteros de 0 a 90, múltiplos de 10. La lectura exige propietario y versión correctos. Si falla, se bloquea el desgaste y se conserva el archivo. Las escrituras validan una copia temporal antes de renombrar. Este archivo es independiente de los checkpoints, por lo que recuperar uno anterior no revierte el desgaste. Incluirlo al copiar el directorio del personaje. Eliminar sólo este archivo restablece la condición. No ofrece protección contra edición manual.

quote(equipment) devuelve reason o bien after por ID, minimum, count y cost. pay(equipment, offer) vuelve a calcular y compara todo antes de cobrar. repair(inventory) limpia sólo las piezas propias de equipo, bolsa y alijo. Una pieza vendida conserva el coste si se recompra por el mismo ID. El registro puede retener IDs descartados para los que no existe notificación de destrucción definitiva. Límite de lectura de 4 MiB. No se modifica la procedencia, el historial de mejoras ni el perfil del personaje.
