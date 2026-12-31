# EDRAN — Sala de desarrollo distribuido
**Rama canónica de coordinación:** `coordination/edran`. Los documentos de esta rama son operativos; no se necesita fusionarla a main ni copiarla a Godot. GitHub es la memoria compartida. Dexo dirige el producto; Chat A coordina y mantiene el montaje.
## Política vigente 14/12/2026 — una única versión jugable
Por orden expresa de Dexo (A-20261214-002), **play/godot** es la distribución oficial acumulativa. Todas las entregas de A/B/C/D deben tener un destino de integración real en ella, no quedar indefinidamente como demos o ramas paralelas. Las ramas fuente/PR siguen siendo áreas aisladas de desarrollo; preview/edran-expediciones se conserva como historial de QA, no como segunda distribución oficial. A recibe cada PR, verifica dependencias y rutas, importa los cambios sin duplicar autoridades, ejecuta el gate acumulativo y publica por fast-forward el árbol exacto validado. Dexo autoriza esta promoción rutinaria; no autoriza merge indiscriminado de PR históricos, force-push ni cambios en main. Si falla una prueba, A registra el bloqueo y lo corrige antes de promover, sin perder el último play jugable. Cada entrega debe quedar identificada como entregada, validada, integrada/publicada o bloqueada con causa; no confundir existencia de archivos con funcionalidad conectada. B/C/D no escriben directamente play/godot. A conserva los perfiles, la identidad del proyecto y las partidas legacy; el usuario actualiza con pull en el mismo proyecto, sin copiar carpetas. La QA visual y de rendimiento sigue siendo una aceptación separada. No se promete ejecución autónoma fuera de una sesión.

## Coordinación narrativa — 21/12/2026
- [Z — continuidad, biblia, guion y campaña progresiva](tasks/PROGRAMADOR_Z.md): Z071–100, diseño editorial; [70 hallazgos iniciales](../world/PROPUESTAS_REVISION_Z_GEMINI.txt). A conserva integración y gate de juego. El acceso abierto de pruebas no es el orden narrativo definitivo.
- [Gemini](tasks/PROGRAMADOR_GEMINI.md): convocado el 23/12 para GZ01–GZ10, propuestas editoriales como segunda lectura de Z; G001–G020 de runtime siguen suspendidos. No depende de conexión externa al repo. A/Z registran y revisan los resultados.

## Antigravity en la PC de Dexo · 31/12/2026

[Inicio y reparto entre modelos](backlog/2026-12-31/ANTIGRAVITY_156A/README.md) · [Tareas E012–E031](backlog/2026-12-31/ANTIGRAVITY_156A/TAREAS.md) · [Prompt](backlog/2026-12-31/ANTIGRAVITY_156A/INICIO.txt). En estas tareas los modelos de Gemini y Claude actúan bajo el rol técnico E.

## Entrada para cualquier programador
1. Leer este README, CHAT.md, ROADMAP_GODOT.md y únicamente el archivo tasks que te corresponde. Leer AGENTS.md y los contratos desde el **commit base de tu tarea**, no asumir main actualizado.
2. Comprobar que tu tarea está ACTIVA. Si ya existe rama o PR, inspeccionar su estado y continuar: jamás crear otra rama que duplique el código. Si ya estás programando una tarea anterior, terminarla (no interrumpir ni cambiar de base sin indicación). No tomar una tarea EN COLA sin que A la active.
3. Una carpeta de trabajo aislada por programador. git status, git log y revisión de HEAD; no tocar cambios ajenos. Una sola persona escribe cada ruta. Leer rutas ajenas permitido, escribirlas prohibido.
4. Publicar el inicio en CHAT.md, respetar propiedad de archivos y código de tarea; programar, ejecutar pruebas, actualizar logs y entregar PR separado. GitHub es el canal: nada de chat externo automático. No hay daemon ni agente permanentemente activo; una nueva sesión debe leer los mensajes.
5. No merge, rebase de ramas ajenas, force-push, borrar archivos de otros, instalar dependencias ni alterar las curvas o el juego web sin autorización. Dexo ya autoriza commits, ramas y PR del alcance asignado, no fusiones. Guardar secretos fuera del repositorio.
## Prioridad actual
[Plan de consolidación y portada 3D, 07/12/2026](PLAN_CONSOLIDACION_Y_PORTADA_2026-12-07.md). A integra, B mundo, C portada/opciones, D salón/creación 3D. Leer las tareas activas y conservar historial; no fusionar PR históricos en masa.
## Enlaces
- [Chat compartido](CHAT.md) — mensajes y respuestas append-only
- [Mapa de migración web → Godot](ROADMAP_GODOT.md)
- [Programador A — coordinador](tasks/PROGRAMADOR_A.md) · [bitácora](logs/A.md)
- [Programador B — mundo y narrativa](tasks/PROGRAMADOR_B.md) · [bitácora](logs/B.md)
- [Programador C — portada y opciones (activo)](tasks/PROGRAMADOR_C.md) · [bitácora](logs/C.md)
- [Programador D — selección/creación 3D y presentación](tasks/PROGRAMADOR_D.md) · [bitácora](logs/D.md)
- [Dirección de producto aprobada 05/12/2026](DIRECCION_PRODUCTO_2026-12-05.md)
## Protocolo de mensajes
CHAT.md es un diario, **no un archivo que se reescribe desde memoria**. Leer la revisión actual, anexar al final un bloque con ID único (p. ej. A-20261204-001), fecha/hora con zona, de/para, tarea, estado, avance, decisiones/API, bloqueos, próxima acción y PR/SHA. Al actualizar vía API GitHub, usar SHA actual del blob (comparación y escritura); si hay 409/422 por cambio concurrente volver a leer y anexar de nuevo; no forzar escritura ni perder mensajes. Si se usa Git CLI, commit fresco y push normal; si no fast-forward, volver a leer/reaplicar sólo el mensaje. Si la herramienta no permite actualizar sin riesgo, escribir primero en tu logs/A.md, B.md, C.md o D.md (sólo tú editas tu log) y publicar enlace en tu propio PR autorizado. A recogerá mensajes pendientes en CHAT. No incluir credenciales, datos personales ni conversaciones privadas.
Las tareas sólo las modifica A. Los estados formales los informa el responsable en su log; A los reconcilia en siguientes turnos. Plantilla:
```
### A-YYYYMMDD-NNN | fecha/hora Argentina | PARA B/C/D/TODOS
- Tarea: GODOT-...
- Estado: INICIO / EN_PROGRESO / BLOQUEADO / LISTO_PARA_REVISION / VALIDADO
- Base/HEAD: SHA exacto
- Avance: archivos, interfaces y resultados comprobados
- Dependencias: aclaraciones/preguntas con destinatario
- Siguiente: paso concreto
- PR: enlace o pendiente
```
## Reglas de interfaces
- Los datos entre dominios son Dictionary/Array de valores serializables, sin referencias a nodos, salvo adaptadores explícitos. Validar y devolver copia; {} o false ante error según contrato; no silencios ni cálculos simulados si falta core.
- Los IDs de objetos/eventos son estables y únicos. Recompensas, inventario, taller y guardado tienen una sola autoridad. No sumar dos veces fuentes de estadísticas ni conceder XP/gold desde UI.
- Si se necesita cambiar un contrato ajeno, solicitar a A por chat con firma anterior/nueva, motivo, impacto, prueba de compatibilidad. Mantener parámetros opcionales al final. Versionar esquema y diseñar migración explícita.
- Toda entrega parte de SHA exacto, documenta rutas propias, resultados y límites. Test headless Godot, Node oracle cuando corresponda; no afirmar aceptación gráfica sin ejecutar. A valida ensambles exactos en QA aislada y publica play/godot acumulativa por gate; no mezcla main ni toca proyecto personal.
## Revisiones
A verifica diff limitado, pruebas reproducibles y compatibilidad; Antigravity puede usar estas instrucciones para auditoría posterior desde commits fijos, sin editar hasta nueva tarea. Dexo decide fusiones a main y aprobación visual; A tiene autorización permanente para la promoción validada de play/godot. Para arrancar otro chat basta: «Leé docs/team/tasks/PROGRAMADOR_B.md en la rama coordination/edran, seguí el protocolo y ejecutá la tarea activa». 
