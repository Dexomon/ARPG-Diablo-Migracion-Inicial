# 112C · Disparos al cursor y cobertura

Base #571. CORE-003/047 y SK-*-02 pendientes del pase en motor.
Revertir como commit completo, incluido el preload en skill_runtime.gd.

## Dos casos reproducibles

1. Apuntar a suelo vacío 8 m al frente, con un enemigo 3 m delante y 1,5 m
   a la derecha. Antes, targetId igual a cero activaba búsqueda a 10 m y
   65° y desviaba la flecha. Ahora sigue el rumbo del clic o toque. Un cuerpo
   que se interpone sí recibe el impacto. Probar también sin puntero en móvil,
   donde se conserva la adquisición automática.
2. Habilidad perforante a 360/32 m/s. En un paso de 0,1 s recorre 1,125 m.
   Situar centros de cápsulas a 0,42 y 1,32 m con una pared fina a 0,85 m.
   Antes, la consulta única encontraba al primero y continuaba detrás del muro
   en el siguiente paso. Ahora resuelve el primer contacto y termina en el muro.
   Quitar la pared debe permitir ambos impactos una vez por cuerpo.

Los básicos de cazador, arcanista y nigromante conservan sus 64 m a 40 m/s.
Las otras cuatro clases mantienen el arco cuerpo a cuerpo. Los proyectiles
de habilidades conservan duración de 1,2 s. No se tocaron armas, coeficientes,
recursos, selección de runas ni las señales de presentación.

## Validación

En el proyecto montado pasaron los 49 scripts Python de integración y
git diff --check. La primera corrida detectó que el test comparaba paladín
con paladin. Se corrigió el test según SkillCatalog.canonical y se repitió la
suite completa. El control offline recorre 70 pares de habilidad y runa reales,
20 rayos fuera del eje y 72 referencias geométricas independientes. No prueba
el motor ni el daño.

Pendiente A y Dexo desde godot-prototype ensamblado e importado, con perfil descartable.

```sh
python3 -B tests/integration_qa_v2/c112_aim.py
godot --headless --path . --script res://tests/integration_qa_v2/c112_aim.gd
godot --headless --path . --script res://tests/basic_ranged_flights_smoke.gd
godot --headless --path . --script res://tests/ui/cursor_aim_smoke.gd
godot --headless --path . --script res://tests/skill_execution_core/gameplay.gd
```

c112_aim prueba dos habilidades con cinco runas por clase, arma inicial,
básico calibrado, ejecución según soporte declarado, 20 fallos con señuelo,
selección por proyección de cámara, primer contacto, cobertura, exclusiones y
limpieza al viajar. Inyecta la entrada y controla los pasos. Verificar aparte
la legibilidad de Fallo y el toque real, mando, equipo alternativo y cambio
de mapa durante una ráfaga. No se evaluaron rendimiento ni latencias.
