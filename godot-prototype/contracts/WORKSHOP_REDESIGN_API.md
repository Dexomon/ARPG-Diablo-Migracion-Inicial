# Taller de engarces · 045C

Instanciar workshop_view.tscn y esperar ready. Para cada revisión de inventario, personaje o taller crear una instancia nueva de insert_preview.gd y conservarla viva mientras se presente esa revisión. capture(workshopAuthority, inventory, rev) obtiene copias y devuelve {revision, gems, targets: Callable}; si falta el core devuelve {}. Ocultar el panel y usar el anterior si falla el montaje. configure/refresh reciben el DTO, opcionalmente error de la última petición. refresh exige revisión creciente y cancela selecciones previas.

targets(gemId) devuelve filas {itemId, index, label, cost} para engarces aceptados por transact sobre una copia validada y contributions sobre el equipo resultante. El índice original empieza en cero. Se usa GemsPath de GemBridge; WorkshopAuthority.quote carece de cotización de insert. El ensayo no invoca execute ni guarda el resultado. Cada revisión requiere una instantánea nueva incluso al cambiar la clase/nivel. El coste procede de transact.

action_requested emite {revision, type:"insert", itemId, gemId, index, cost}. A compara revisión y coste con su estado vigente, llama a WorkshopAuthority.execute una vez y refresca con resultado/error. Ningún comando se ejecuta desde el panel. Las demás operaciones siguen disponibles en el taller anterior.
