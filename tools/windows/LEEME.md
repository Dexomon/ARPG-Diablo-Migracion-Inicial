# Actualizar una copia de prueba de Edran

## Para quien exporta

1. Cerrá el juego, actualizá play/godot y abrí el mismo proyecto en Godot.
2. Exportá para Windows como Edran.exe en una carpeta vacía fuera del proyecto. Usá el preset GL, sin firma ni cifrado, con el PCK incluido o separado. Conservá el nombre del proyecto y las opciones de datos de usuario. Abrí el juego y verificá la versión en Cooperativo.
3. Arrastrá Edran.exe sobre tools/windows/Empaquetar-Edran.cmd del proyecto actualizado. Necesitás Python 3.8 o superior solamente en la PC que arma el ZIP.
4. Probá el ZIP extraído. Compartí en privado el mismo ZIP y su SHA-256 con todos. El empaquetador toma la versión del proyecto y no puede detectar un EXE viejo. No reutilices una exportación anterior. No copia perfiles, claves, el ejecutable de consola ni otros archivos arbitrarios. Si existe el ZIP anterior, usá otra carpeta.

## Para quien recibe

1. Cerrá Edran. Antes de actualizar por primera vez guardá una copia de la carpeta del juego dentro de %APPDATA%\Godot\app_userdata (Edran - Godot Prototype) en otro lugar. No la reemplaces con los datos de otra persona.
2. Extraé TODO el ZIP en una carpeta local tuya, por ejemplo Juegos\Edran. En la siguiente actualización usá la misma carpeta de destino y reemplazá Jugar-Edran.cmd. Si Windows agrega una carpeta con el nombre del ZIP, seleccioná manualmente el destino.
3. Abrí Jugar-Edran.cmd o directamente el Edran.exe de la subcarpeta nueva. Confirmá la versión y tus personajes. Si necesitás volver atrás, conservá la versión anterior y tu copia de seguridad. Versiones antiguas pueden no leer perfiles más nuevos.
4. Para jugar de a dos elegí Cooperativo, la misma red privada o VPN y la misma versión. Uno elige su IPv4 de esa red y aloja. El otro ingresa esa dirección y el código. 127.0.0.1 solo sirve para dos procesos en la misma PC. No expongas UDP 32151 a Internet. La invitación no cifra el tráfico. Esc desconecta a ambos.

No hay descargas automáticas ni sincronización de guardados. Actualizar-Edran.cmd es para el repositorio de desarrollo, no se distribuye.
