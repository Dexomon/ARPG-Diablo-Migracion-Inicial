# Instrucciones para agentes del ARPG

Preservar el juego existente y modularizarlo de forma gradual. HTML, CSS, JavaScript, Canvas y Three.js son la base vigente. La dirección visual es oscura, gótica y medieval, con recursos originales. GitHub es la referencia compartida del código publicado, la documentación y el historial. La documentación se escribe en español y conserva los identificadores del código.

## Inicio de sesión

1. Confirmar la raíz del repositorio y ejecutar `git status --short --branch` y `git log -1 --oneline`. Si hay cambios ajenos a la tarea o alguien está editando esa carpeta, detener la edición e informar al propietario.
2. Leer [HANDOFF](docs/HANDOFF.md), [TASKS](docs/TASKS.md) y la documentación aplicable. Identificar la rama, el commit de referencia, una sola tarea autorizada, los archivos en alcance y las comprobaciones requeridas.
3. Coordinar con el propietario el uso de la carpeta. Un solo agente puede editarla a la vez. La revisión independiente puede hacerse sobre un diff compartido o una revisión identificada. Si la tarea amplía el alcance, pedir autorización antes de editar.

## Durante el trabajo

- Hacer cambios pequeños, verificables y reversibles. No reconstruir el juego ni efectuar refactorizaciones masivas.
- Conservar las funcionalidades y el motor gráfico. Eliminarlos o cambiarlos requiere autorización. Pedir aprobación antes de instalar dependencias. Preservar `legacy/` como respaldo.
- Mantener el orden de inicialización. Antes de extraer un módulo, revisar sus globales, los manejadores HTML y el orden de las reasignaciones de funciones. La migración de `main.js` a módulos ES requiere planificar esos contratos explícitamente.
- En una refactorización estructural, preservar comportamiento, balance, controles y compatibilidad de guardados.
- Mantener credenciales, tokens y secretos fuera de archivos, diffs, mensajes y entregas. Commits, push, merge y operaciones destructivas requieren autorización. Los hitos de commit del [plan histórico](docs/MIGRATION_PLAN.md) están sujetos a esa autorización.

## Cierre de sesión

1. Revisar `git status` y el diff, incluyendo archivos nuevos. Comprobar el alcance y ejecutar las verificaciones autorizadas según [TESTING](docs/TESTING.md).
2. Registrar pruebas realmente ejecutadas, entorno y resultados. Distinguir hechos verificados por inspección, resultados de ejecución, hipótesis, propuestas y funcionalidades pendientes.
3. Actualizar [HANDOFF](docs/HANDOFF.md), [TASKS](docs/TASKS.md) y los documentos pertinentes dentro del alcance autorizado. Dejar la rama, el commit base, los cambios locales, los problemas abiertos y el siguiente paso para que otro agente pueda continuar.
