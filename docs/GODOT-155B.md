# 155B por C · Las cinco criptas

Sobre #534. Se conservan los lugares y guardianes del catálogo anterior. Cada umbral tiene una inscripción para la primera inspección y otra cuando se comprueban los requisitos.

| Cripta | Guardián regional | Regreso | Motivo |
|---|---|---|---|
| Raíces | Rey Esqueleto | s0 | Raíz y corona |
| Sol perdido | Matriarca Araña | s1 | Hilos de ceniza |
| Hielo azul | Coloso de Magma | s2 | Huella cálida |
| Nombres | Señor del Vacío | s3 | Cerrojo sin luz |
| Pactos | Dragón Ancestral | s4 | Cristal marcado |

Se comprueba el recorrido del emplazamiento secreto, el mapa anterior y el candidato nuevo. La rama de A amplía el número de enemigos en el mapa. El adaptador conserva una comparación estricta del terreno y deja separados los datos de población. No se habilitó el viaje.

## Controles ejecutados desde godot-prototype

- `python3 -B tests/world_v2/sealed_crypt_acceptance/conditions.py` cruzó las cinco entradas con el mundo, los guardianes y ambos catálogos de mazmorra. Modelo de nueve condiciones, 2560 combinaciones. 1920 sin evidencia, 630 selladas, 5 con paso reservado y 5 listas para revisión. Esto no prueba la física de las entradas.
- Los oracle.mjs de sealed_crypts, secret_candidates y dungeon_secret_routes completaron 105, 7386 y 4500 comprobaciones respectivamente con Node.
- Se repitieron las pruebas Python de 153B y 154B. Sobre una copia de 5c3905bc con #520–524 y #526–527 se verificaron 62 referencias preload directas de los 26 scripts de la propuesta acumulada. Se copiaron en una carpeta temporal de combinación. Pasaron los 30 scripts Python existentes de tests/integration_qa_v2. No ejecutan GDScript.

## Reproducción del montaje para A

Desde la rama B con este PR y con ASSEMBLY apuntando al proyecto separado de A. La herramienta aprovecha la de 152B y agrega las tres entregas nuevas y los dos archivos originales de sealed_crypts, ausentes en la copia de A. No sustituye los archivos del equipo ni cambia el ensamblador.

```sh
STAGE=$(mktemp -d)
python3 -B tests/world_v2/sealed_crypt_acceptance/project.py --assembled "$ASSEMBLY" --export "$STAGE/propuesta"
```

Revisar el contenido en la carpeta nueva antes de montar en una copia de pruebas. Pendiente con A desde esa copia, con Balance real disponible.

```sh
set -e
for module in dungeon_objective_pool secret_discovery_evidence sealed_crypt_acceptance; do
  godot --headless --path . --script "res://tests/world_v2/$module/smoke.gd"
done
```

Exigir una semilla utilizable en cada acto, bloqueo al reservar el acceso, rechazo de un cambio de suelo y compatibilidad con el aumento de población. Comprobar después hitboxes y regreso en escena cuando A habilite una visita de prueba.
