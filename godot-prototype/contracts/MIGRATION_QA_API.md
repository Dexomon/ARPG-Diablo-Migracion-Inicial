# Herramienta de auditoría de migración

Python 3, Godot 4 y Node para los oráculos históricos. Desde godot-prototype:

    python tools/migration_qa/audit.py RUTA_PROYECTO
    python tools/migration_qa/audit.py RUTA_RELEASE --run --source RUTA_REPOSITORIO
    python tools/migration_qa/audit.py . --run --only stash_view build_view activity_view migration_qa

Sin --run emite JSON con aristas literales, alcanzabilidad desde project.godot, otras escenas, tests y rutas sin llamador literal; un nombre dinámico requiere inspección manual. manifest verifica SHA-256 para los archivos declarados. El informe de rutas ausentes incluye cadenas de tests y directorios, no demuestra por sí solo errores de preload.

Con --run crea copia temporal, importa y ejecuta entradas tests/**/*.gd que empiezan con extends SceneTree. Cada proceso usa datos, caché y configuración XDG aislados. --source apunta al checkout de confianza que contiene js/ y tools/ de los oráculos: el proyecto temporal genera fixtures sin cambiar los originales. Devuelve JSON por script con estado, exit code, flags y muestra diagnóstica; fail por salida no cero o ERROR/Script Error; timeout en 120 s. La salida global es no cero si falla importación o cualquier prueba. --only limita por directorio inmediato. Las pruebas que necesitan recursos especiales deben documentar sus parámetros en el runner.
