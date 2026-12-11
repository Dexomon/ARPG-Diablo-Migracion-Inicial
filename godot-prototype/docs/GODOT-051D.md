# GODOT-051D — LANDMARKS ACTO V

Base 050D a13242ab297e5b0c9451619fc10c16755937b273. B #208 99c91c32fbc05844ea42521a0f1d6d2cb186bd15, lectura de act_v_data.gd. 21 composiciones modulares (3 por zona), dos LOD, paleta de obsidiana, escala y formas diferenciadas. Reutiliza 048D y reserva 024D con ocupación externa. No es arte esculpido ni coloca en runtime. A decide integración.

## Pruebas
Oracle ejecutado en JavaScript: 581 verificaciones y 21 candidatos en 7 zonas. Se normalizaron los IDs landmark-v2/<zona>/<tipo>-<n> en la revisión del PR y se repitió el oracle. Siete proyecciones sintéticas de los datos de B, seed17, dificultad1; no ejecución del generador Godot de B. Primer lote alcanzó límite de herramientas antes de publicar; segundo detectó cono de radios inconsistentes, corregido antes del resultado final. No se ejecutó Godot, importación, galería ni GPU. Repetir: node godot-prototype/tests/presentation_v2/landmark_act5/oracle.mjs; smoke y galería desde Godot.
