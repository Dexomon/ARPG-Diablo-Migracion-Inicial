# GODOT-129A — Integración acumulativa de C079–083

Base oficial 128A, distribución 3f6f79ebcffacacbe1c62754ce2b21e7c9d085f8, fuente 23fccb2ee6d2939126bfc0bda53d9f64b851351d. Se conserva la cadena directa #424 b2dd9cc → #425 b98d05d → #426 970a493 → #427 0fef19f → #428 92a3afd. Comparación: 87 rutas, ninguna eliminada. La fuente contiene los puntos de entrada reales de comercio, HUD, skill_runtime, enemy, poblaciones de campaña y V2, vistas regionales y centros V2. No se duplican autoridades ni se modifican guardados desde A.

## Playtest

- Campaña y Expediciones: HUD compartido, iconos de once armas, vista 3D del comerciante en anchura suficiente, señales de oficios. Consultar GODOT-079C.
- Probar las habilidades y runas de las siete clases, avisos y ataques enemigos, grupos dispersos y restauración de posiciones. Consultar GODOT-080C y 081C.
- Recorrer el acto I y las otras regiones accesibles. Nuevos suelos, caminos, atmósfera, hitos y piezas móviles; cuatro centros V2 renovados. El Refugio de campaña y el centro V2 del acto I conservan sus planos. Los hitos son visuales; no se desbloquean actos ni se inventan misiones. Consultar GODOT-082C y 083C.

## Validación

Importación y 5 suites nuevas C obligatorias, más regresiones reales de comercio, habilidades, población, escenarios y todas las 28 críticas de 128A. Conservar auditoría extendida y poner 095B al final (timeout anterior, sin certificarla). Publicación únicamente del árbol exacto aprobado. Las 21 pruebas Python son evidencia reportada por C, no ejecución de Godot por A. Pendiente comprobar resultado del gate, GPU, Windows y FPS.
