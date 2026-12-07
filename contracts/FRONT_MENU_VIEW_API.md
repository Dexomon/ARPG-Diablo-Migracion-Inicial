# Portada · contrato de presentación

Instanciar scenes/front_menu/cover.tscn. configure(model) y refresh(model) devuelven bool. Señal action_requested(request). El DTO contiene revision entera no negativa, canContinue bool, options y capabilities Dictionary, status y lastCharacter. Estados: ready, empty, blocked, corrupt, error, disabled y loading. lastCharacter es {} o {id,name,classId,level,difficultyLabel}; usar los siete IDs Godot. Continuar requiere ready y personaje autorizado. A genera el resumen desde su validación de perfil, incluso si existe un archivo corrupto. El modelo se copia al entrar.

Intenciones de portada {kind,revision}: continue, characters, options, help, credits y quit. Esc abre la confirmación de salida; Esc o Cancelar la cierra. A revalida cada intención y se ocupa de la navegación y de cualquier guardado. Al retornar mostrar la portada y llamar restore_focus(). Un refresh cancela una confirmación de salida. Las pantallas secundarias enviarán back. Cuando el usuario carece de partida, Personajes permite pasar al selector.

## Opciones, ayuda y créditos

scenes/front_menu/options.tscn acepta el DTO común y page="options", "help" o "credits". status ready/loading/disabled/error, errorMessage opcional. capabilities.master/fullscreen/admin son booleanos, ausentes equivalen a false. En options, master es entero 0–100 y fullscreen booleano si la capacidad está activa. Los únicos defaults provienen de MenuSettings.DEFAULTS; A traduce master al campo persistido volume.

Editar sólo modifica el borrador local. Cancelar la confirmación conserva el borrador; Volver lo abandona cuando A refresca o cierra la vista. Restaurar prepara los valores candidatos y solicita confirmación si difieren. Confirmar emite apply_options con values que sólo contiene las claves soportadas. A valida, aplica/escribe y devuelve una revisión nueva tanto al aceptar como al rechazar. No se puede reenviar en la misma revisión. Un refresh cancela decisiones pendientes. El administrador requiere capacidad admin, página options y confirmación separada. La señal admin es una solicitud de sesión temporal; A garantiza que el laboratorio no use el guardado. Cómo jugar y Créditos sólo ofrecen back.

La escena QA muestra el flujo completo con un router en memoria. No prueba persistencia, pantalla completa física ni el mezclador de sonido.
