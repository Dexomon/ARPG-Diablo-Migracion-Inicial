# C-AP1 · Personalización del salón

Base 150A.1, 8b0cfc6f. En Crear → Personalizar → Sexo, el selector cambia el borrador. En el salón, seleccionar un perfil guardado → Apariencia. La raza queda fija en edición. Probar giro y casco, cambiar tintes, cancelar con Esc o aplicar. La vista utiliza los huecos equipados del personaje. Los modelos de la segunda entrega completan la diferencia visual.

Los formatos edran-look-1 y edran-look-2 conservan sus validadores. edran-look-3 añade sex (m o f) y valida los restantes campos con la versión previa correspondiente. Sin el dato se conserva el modelo original. Los perfiles edran-character-4, incluso sin aspecto, admiten edición. Los esquemas de personaje 1–3 necesitan primero su actualización normal al guardar en partida. No se reescribe durante la lectura. Para la futura conexión se propone un único código validado, pendiente de acuerdo con A.

Solo el controlador acepta edit_appearance desde select con la revisión e ID vigentes. Roster verifica la huella del punto inspeccionado, reconstruye la copia, modifica solo appearance y escribe en la ranura opuesta al punto recuperable. No se ofrecen cambios en sesiones sin guardado. Conservar el cambio de A en _request y su bloqueo durante la sala. Para volver a versiones sin v3 usar una copia previa de las partidas.

Pruebas de datos ejecutadas con Python en fuente, hero_wardrobe, encargo_playable y encargo_lineages. Son regresiones del catálogo base. Nueva prueba de ejecución pendiente para A en montaje importado con Godot 4.7.2, desde la raíz de proyecto.

    godot --headless --path . --script res://tests/integration_qa_v2/c_ap1_appearance.gd

El diff de aplicación pasó git apply --check sobre el montaje 151A.1. hero_motion.py requiere el modelo de referencia, ausente en la fuente aislada. Ejecutado en ese montaje con éxito.
