# C · Linajes jugables para integración de A

Apilar sobre #549, 452a1cd3. Incorporar primero el [paquete civil](ENCARGO-C-LINAJES.md) en la base de A. Conservar los cambios de persistencia de pueblos de 142A al componer las ramas. No copiar un perfil de pruebas a una instalación anterior. [Guía de creación y propuesta de afinidades](../docs/ENCARGO-C-LINAJES-JUGABLES.md).

## Dependencias y límites

1. Importar wardrobe.glb y kin.glb del paquete civil. Reutilizar LOOKS y NOTES de scripts/integration_c/encargo_lineages.gd. Los ID son los mismos que utiliza el reparto de vecinos.
2. scripts/character/appearance.gd expone lineage(look) y for_lineage(cls,key). Usar valid y normalized antes de consumir el aspecto. Se preservan la apariencia vacía y edran-look-1 para humanos. edran-look-2 admite exclusivamente un linaje conocido distinto de human en el campo adicional lineage, face 0–1, haircut 0–2 para adornos y el resto de límites anteriores. Las opciones son enteras incluso tras leer JSON. No se aceptan claves sobrantes, bonificaciones, rutas o atribución de clase distinta.
3. HeroDoll instala encargo_hero_form.gd una sola vez por linaje nuevo y ajusta piezas al cambiar la ropa. Recrear el muñeco al cambiar de clase o linaje. Las mallas se comparten, las texturas y animaciones pertenecen a cada figura. encargo_hero_motion.gd ajusta las rotaciones en los clips privados después de instalar la caída. Los archivos de scripts/hero_motion_c siguen idénticos a #549. El jugador existente recibe el mismo aspecto mediante visual.setup_custom.
4. Incorporar juntos appearance_editor, creation_panel, character_lobby y lobby_stage. La etapa de creación recibe gesture_requested sólo para su figura de previsualización. No se guarda el gesto. La revisión final incluye el nombre del linaje. La vista y la creación comparten la validación del perfil.
5. encargo_affinities.gd expone changes(key) en porcentajes con signo, describe(key,strengths) y preview(key,reference) para simular sobre valores numéricos finitos no negativos. Devuelve un diccionario nuevo o vacío si falla la validación. Sólo se consulta la descripción desde el editor. La simulación no implementa topes, redondeos, acumulación con otros sistemas ni cambios al perfil.

El esquema raíz y los archivos previos quedan intactos. Los clientes anteriores rechazarán los héroes edran-look-2. Mantener un directorio de prueba separado para regresar a una versión vieja. No existe conversión automática de personajes previos. La versión del esquema de apariencia no sirve para autorizar estadísticas.

## Evidencia y protocolo

- Se aplicó la diferencia acumulada desde 83a3ae8f, incluidos los recursos de #549, sobre un archivo temporal de play/godot 1a9509ca. Pasaron los 35 programas Python de tests/integration_qa_v2. El nuevo análisis estático de tablas y GLB cubre 126 pares, 16.128 proyecciones de mallas (64 máscaras de equipo y dos estados de casco por pareja), 17 nombres de gestos y 108 entradas de afinidad en #550 (ahora 102 y humano neutral). No ejecuta GDScript. Se comprobó también git diff --check.
- No se ejecutó Godot a pedido del propietario. Las pruebas de ejecución y la aprobación del aspecto siguen a cargo de A. La copia temporal no incluye ramas paralelas posteriores a 141A.2.

Desde el directorio del proyecto ensamblado se puede repetir la parte estática con el siguiente bloque.

```sh
set -e
for caso in tests/integration_qa_v2/*.py; do python3 -B "$caso"; done
```

Con una copia descartable e importada del proyecto, A tiene pendientes estos casos.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/encargo_playable.gd
godot --headless --path . --script res://tests/integration_qa_v2/hero_wardrobe.gd
godot --headless --path . --script res://tests/ui/title_flow_smoke.gd
```

- Revisar que los tres formatos de aspecto se guarden y recuperen, y que fallen versiones, claves, opciones y clases inválidas. El nuevo caso usa un directorio aleatorio bajo user:// y compara las pistas privadas con el humano de cada clase.
- En creación, alternar humano, Vaelun sin astas y Durgan sin barba. Cambiar de clase, volver y verificar tintes. Alternar equipo y casco. Probar la lista y el modo de movimiento reducido. Revisar recortes al rotar, con resoluciones estrechas y con navegación por mando.
- Ver los 17 gestos, en especial las colas Mavari, Zareth y Drakhen con arco, la caída y el regreso a reposo. Revisar pies, estelas de armas, alcance aparente, clipping y puntos de interacción en Tharun y Grivak. Comparar al humano con #549. Verificar el coste de abrir siete figuras y el cambio rápido de linaje.
- Confirmar creación, recargar, viajar a un pueblo y volver a elegir personaje. Comparar estadísticas y daño a equipo idéntico. La selección debe ser cosmética durante la evaluación.
