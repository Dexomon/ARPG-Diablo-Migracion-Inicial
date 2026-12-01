# Guía de trabajo para Gemini en Antigravity

Aplicá [AGENTS.md](AGENTS.md). Leé [HANDOFF](docs/HANDOFF.md) y [TASKS](docs/TASKS.md), y abrí como espacio de trabajo la carpeta que contiene `.git` e `index.html`.

1. Ejecutá `git status --short --branch` y `git log -1 --oneline` antes de editar. Si hay trabajo ajeno pendiente o Codex u otro agente tiene la carpeta asignada, informalo y pausá la edición.
2. Confirmá la tarea y su alcance. Respetá los cambios existentes. Solicitá aprobación para operaciones de alto impacto, como instalar dependencias, cambiar el motor, migrar datos guardados de forma destructiva, ejecutar operaciones destructivas de Git, hacer commit, push o merge.
3. Al entregar, revisá el diff y registrá en [HANDOFF](docs/HANDOFF.md) pruebas, resultados y estado de Git. Si tu encargo es revisar, identificá la revisión o el diff que recibiste y reportá archivos, funciones y pasos de reproducción.
