# GODOT-066C · Identidad de los puestos del refugio

Sobre #395. Conecta en Expediciones los recursos de D de `955def7` y las referencias de B. Los directorios importados de D son idénticos a su fuente. No se han modificado sus ramas.

- Un conjunto de decoración por visita. El monumento representativo del acto está dentro de la reserva de cartografía. La herrería, el joyero y el mercader usan sus señales cuando están habilitados. El Cubo y el alijo tienen su propia silueta.
- Los representantes de oficio son figuras decorativas, con retrato y ayuda contextual al entrar al círculo de E. La marca de destino usa también un rombo. La lista de acciones la determina el anfitrión del refugio.
- Sin colisiones, luces dinámicas, procesos individuales, diálogos de campaña ni activación de personajes narrativos. Materiales por visita y distancia máxima de 35 m para los nuevos elementos de los puestos. El kit de D conserva sus parámetros propios.

## Verificación

`python3 tests/integration_qa_v2/hub_art.py` verificó los manifiestos de cinco actos, 30 referencias de señales y la estructura XML de 30 señales y 42 retratos. Los 21 retratos en dos variantes pertenecen al catálogo compartido. En Expediciones se consultan sólo los de los cinco oficios con representante. `git diff --cached --check` sin errores.

Sin ejecución ni capturas de Godot. A y Dexo deben revisar en la distribución los cinco actos, H y Esc, el solapamiento a 1280×720, orientación de los puestos, lectura de las tarjetas, oclusión con el héroe, coste de dibujo y ausencia de duplicados al cambiar de mapa y cargar. La colocación no certifica todavía la calidad visual ni la campaña completa.
