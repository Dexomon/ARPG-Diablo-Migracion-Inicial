# Edran en el editor de Godot para Android

Base GODOT-145A (`2603563c`). Rama de prueba `test/edran-android`. No hace falta exportar un APK. Usá el editor estándar Godot 4 para Android en horizontal y un personaje descartable. El proyecto usa GL Compatibility. Esta versión no cambia el formato ni la ubicación de las partidas. Dos copias del proyecto pueden compartir datos.

## Corrección del salón vacío

El ZIP de fuentes de `feat/edran-c-controles-android` deja oscuro **Crear personaje** porque le faltan los módulos y la configuración de la distribución. La comprobación inicial de geometría se hizo sobre una copia montada. El ZIP anterior solo se verificó por integridad y presencia de recursos táctiles. En adelante se debe verificar el archivo descargable con `python3 tools/verify-android-zip.py Edran.zip` antes de compartirlo.

Si ya clonaste esa rama en Termux, cerrá el editor y cambiá una sola vez al paquete completo.

```sh
cd ~/storage/shared/Documents/EdranTouch
git remote set-branches --add origin test/edran-android
git fetch origin test/edran-android
git switch --track origin/test/edran-android
```

Si hay ediciones locales incompatibles, conservá tu carpeta y descargá el ZIP aparte. No borres datos del editor. En el salón vacío debe habilitarse **Crear personaje**. Seleccioná una clase, escribí un nombre y tocá **Revisar creación** y **Confirmar creación**. Al volver al salón, elegí el personaje y pulsá **Entrar al Refugio**.

## Prueba rápida sin Git

1. Abrí el [ZIP de la rama](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/archive/refs/heads/test/edran-android.zip) en el navegador con tu sesión de GitHub. Extraelo en Documentos. Dale al editor acceso a los archivos si te lo pide.
2. En Godot elegí Importar, abrí `godot-prototype/project.godot` dentro de lo extraído y esperá que termine la importación.
3. Ejecutá el proyecto con ▶. Empezá desde la portada. El mando aparece al entrar al mundo. El ZIP se actualiza descargando otra copia en una carpeta nueva.

## Actualizaciones desde el teléfono

GitHub Mobile sirve para revisar las ramas y PR. Para sincronizar la carpeta del editor usá un cliente Git como Termux (F-Droid o GitHub oficial). Usá una carpeta nueva para el clon. No se puede hacer pull sobre el ZIP.

```sh
pkg install git
termux-setup-storage
```

Aceptá el permiso de archivos. Guardá los metadatos de Git en el espacio privado de Termux y el proyecto en Documentos.

```sh
mkdir -p ~/storage/shared/Documents
cd ~/storage/shared/Documents
git clone --depth 1 --single-branch -b test/edran-android --separate-git-dir="$HOME/edran-touch.git" https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial.git EdranTouch
```

Importá `Documents/EdranTouch/godot-prototype/project.godot`. Si el repositorio pide autenticación, usá tu usuario y un token de lectura autorizado cuando Git solicite la contraseña. No lo pegues en la URL ni en el chat.

Para actualizar, detené el juego, cerrá el proyecto y ejecutá en Termux lo siguiente.

```sh
cd ~/storage/shared/Documents/EdranTouch
git pull --ff-only
git log -1 --oneline
```

Reabrí el mismo proyecto. Si Git detecta cambios locales, revisá `git status` y conservá una copia de tus ediciones. El pull solo trae avances publicados en esa rama. Cuando A distribuya los controles en `play/godot`, cloná esa rama en otra carpeta con otro directorio de metadatos y abrí el `project.godot` de la raíz de esa distribución.

## Controles y aceptación manual pendiente

- Mové el stick izquierdo. Probá llevarlo al borde para correr y soltarlo para frenar. En el Refugio, acercate a la puerta sur de Camino al mundo y tocá **Usar** o el aviso de interacción. Comprobá también puertas, botín y diálogos en los pueblos.
- En combate aparecen el básico, seis ranuras, poción y esquiva. Tocá una habilidad desbloqueada mientras caminás. Mantené pulsada una canalizada o el ataque básico y soltá para parar. Verificá recarga, cargas, consumo, nivel requerido y ausencia de lanzamientos dobles. Se usa el mismo sistema de habilidades, clases y runas de teclado.
- Tocá el terreno para apuntar durante 2,5 s. El aro marca una posición de pantalla. Al expirar vuelve la selección habitual de objetivo o dirección. Los botones de habilidad no actualizan la mira.
- Tocá el minimapa regional, el objetivo o tu nombre para abrir mapa local, diario o ficha. Probá Bolsa, Grimorio, Viajar, Menú, Volver y el gesto Atrás. Abrí la bolsa en movimiento y regresá sin arrastrar el stick. El personaje debe quedar quieto. Repetí al minimizar la app, cambiar de mapa y revivir.
- Revisá en dispositivo los bordes, barra de gestos, legibilidad, rendimiento y multitáctil. Los menús normales conservan sus controles GUI. No se rediseñaron todas las operaciones de escritorio, como atajos con modificadores. Esta entrega cubre la arena normal y sus viajes.

## Validación

Desde la raíz del proyecto Godot, la prueba sin motor es `python3 -B tests/integration_qa_v2/encargo_touch.py`. Comprueba geometría en seis tamaños, referencias y conexiones de entrada. En la copia temporal de la distribución `1d6f5168` con el parche aplicado se ejecutó el conjunto de Python de `tests/integration_qa_v2/` (38 correctas, 0 fallidas).

Pruebas preparadas para A, pendientes de ejecución en un perfil descartable con los recursos importados.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/encargo_touch.gd -- --touch-controls
godot --path . -- --touch-controls
```

El primer comando inyecta eventos en la escena y comprueba movimiento, lanzamiento y pausa. El segundo habilita la vista previa con mouse en escritorio. La activación en Android es automática. Ninguno sustituye la verificación física con dos dedos.
