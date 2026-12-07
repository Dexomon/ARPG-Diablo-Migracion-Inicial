# GODOT-042C · Tablero de expediciones

Base #125 107b38e98fee66e38b0adf12bdf8145e7ab63da5. Panel independiente, sellos geométricos originales y objetivo destacado. Consume ActivityCatalog, ContractCatalog y el validador y las reglas de confirmación de ActivityView. Las ramas regionales de B no son dependencias. La escena scenes/qa/activity_board_demo.tscn usa tres ofertas de prueba señaladas DEMO; su callback no crea una partida ni premios.

Desde godot-prototype ejecutar godot --headless -s tests/activity_board_view/board_test.gd y godot --headless scenes/qa/activity_board_demo.tscn --quit-after 3. Se verificaron foco y botón de confirmación a 960×540, 1280×720 y 1920×1080, reloj fresco, envío único, saldo insuficiente, error, oferta pendiente, tipo inexistente y revisión obsoleta. Falta A para conectar ofertas y recibos reales; pendiente aceptación visual en hardware.
