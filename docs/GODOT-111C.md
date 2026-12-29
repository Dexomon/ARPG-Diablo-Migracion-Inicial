# 111C · Persecución interrumpida y contactos

Base #570. CORE-003/047 y MOB-*-01 continúan en validación. En
`scripts/enemy.gd`, un objetivo ausente o muerto antes del primer golpe dejaba
la velocidad horizontal anterior y la marcha al pasar de CHASE a IDLE.
La salida ahora frena y restablece la pose al interrumpir la acción. Se mantiene
la Y de 0,002 m, el salto visual local, la máscara y el movimiento del caso activo.
Reversión por commit completo. Ningún cambio de partidas.

## Evidencia recuperada

[Job de validación de 140A.2](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50690868116/job/156417608487),
revisión 7a4168bd, sección enemy_grounding, 20 de diciembre de 2026.

```
Godot Engine v4.7.2.stable.official.ed1daf0bf
GROUND crowd samples=9000 maxBodyY=0.00200000009499 maxVisualY=0.37985572218895 maxVy=0.0 warnings=1749
GROUND injected samples=660 maxBodyY=0.00200000009499 maxVisualY=0.0 maxVy=0.0 warnings=57
ENEMY_GROUNDING 32878/32878
```

En esa revisión, `tests/integration_qa_v2/enemy_grounding.gd::_sample`
incrementa warnings por actor y fotograma con telegraph.visible. Hubo cero
líneas WARNING de motor en esa sección. Eso no demuestra ausencia de contactos
ni valida las densidades nuevas.

## Reproducción desde godot-prototype ensamblado

```sh
python3 -B tests/integration_qa_v2/c111_crowd.py
godot --headless --path . --script res://tests/integration_qa_v2/c111_crowd.gd > /tmp/c111.log 2>&1
python3 -B tests/integration_qa_v2/c111_crowd.py --log /tmp/c111.log
```

Ejecutado aquí el primer comando y los 48 scripts Python de integración,
48 correctos. Geometría estática de 40 configuraciones y 4.800 posiciones iniciales
con repeticiones. Pendientes los dos últimos comandos con A. Sin medidas de FPS.

La prueba reutiliza actores y objetivos de enemy_grounding. En cada ciclo reparte
32, 64, 128 o 256 lobos simultáneos en carriles de 16, con suelo, puerta de 3 m
y obstáculo lateral. Exige pasar la puerta y golpear por carril. Dispara una vez
a través del hueco y otra contra el muro. Inyecta caída o impulso al paso 20,
observa 150 pasos, interrumpe el objetivo y verifica reposo. Diez ciclos por
densidad. Son pruebas de contacto en grupos, queda aparte reunir los 256 contra
un único objetivo en mapa real. Consultar el contrato para interpretar los contadores.
