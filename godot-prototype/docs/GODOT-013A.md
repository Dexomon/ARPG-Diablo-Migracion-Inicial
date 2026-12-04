# GODOT-013A — Menú principal, perfiles y pausa

Base #53 9d1aaf24a404bdfbed111f59e29c7842006be98c. El proyecto inicia en scenes/start_menu.tscn. Siete tarjetas con nombre, estado de perfil y nivel, detalle/atributo, comenzar/continuar, opciones y guía de controles. Emblema vectorial original, tema carbón/bronce, sin recursos externos. Esc desde gameplay abre pausa; Esc desde un panel abierto lo cierra. Pausa comparte la autoridad modal existente, no altera el reloj de combate ni input de otros dominios.

## Seguridad de estados
- profile_summary.gd inspecciona ambos slots de cada clase con Store.candidates y Profile.reconstruct completos, sin escribir. Corrupción o clase ajena bloquean la entrada; un slot anterior reconstruible permite continuar. No se cambia el esquema ni rutas de perfil. Selección se pasa mediante edran/session_class (sesión, no archivo).
- La pausa permite continuar, guardar y regresar al menú (dos clics). La autoridad de arena guarda antes de abandonar. Si el guardado falla, no abandona. Se advierte de pérdida de expedición y botín no recogido; modo descartable avisa que no guarda. F6/F9/N/M originales conservados.
- menu_settings.gd lee valores acotados, aplica volumen Master y fullscreen en cliente gráfico y guarda preferencias en user://edran-settings.cfg separado de perfiles. Sin aplicar no escribe; valores inválidos regresan a defaults. No hay música/sonido nuevo. Pantalla completa requiere confirmación visual Windows.
- --demo, --training y --direct saltan menú inicial (para pruebas). --no-save muestra tarjetas descartables; al regresar desde modo demo/training, sólo Guerrero puede iniciar entrenamiento. Fuentes no ensambladas no fingen núcleo calibrado.
- El mundo 011A y comparador permanecen; B continúa regiones; C activo 007A Atlas. No hay pasivas integradas aún.

## Verificación
Godot 4.7.2 Linux, montaje con 002E y modelos. START_MENU 26/26, START_MENU_SAVE 9/9 (XDG aislado: guardar/cargar Paladín, cambio de escena, rechazo de guardado bloqueado, opciones reales). Se comprueba respuesta a Esc, pausa/exclusión y layout a 1280×720 y 960×540 por geometría; no es inspección visual.
```sh
godot --headless --path <proyecto> --script res://tests/ui/start_menu_smoke.gd -- --no-save
XDG_DATA_HOME=/tmp/edran-menu-save-test-unico godot --headless --path <proyecto> --script res://tests/ui/start_menu_save_smoke.gd -- --isolated-menu-test
```
La segunda suite requiere un directorio de datos nuevo y aislado de Linux. No ejecutarla sobre partidas del usuario.
