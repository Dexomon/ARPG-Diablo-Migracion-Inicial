# GODOT-104B · Dependencias mínimas y prueba aislada por acto

`bundle.gd.compare(act, root)` compara SHA-256 y el cierre de dependencias en una raíz de Godot para los actos 1–5. Devuelve `reuse`, `missing` y `conflicts`. `fixture(act)` llama a `compare` del adaptador del primer acto o `project` de los demás sólo con coincidencia exacta. `acts.json` enumera rutas, recursos, enlaces y firmas de entrada. A conserva sus cambios y revisa cualquier conflicto antes de una sustitución selectiva.
