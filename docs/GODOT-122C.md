# 122C · Nigromante, Monje y comparación táctil

Base #576. El grimorio permite comparar la base y las cinco variantes
incluso cuando todavía están bloqueadas. Seleccionar otra habilidad conserva
la consulta. La descripción visible de Monje explica el empuje, la protección
y la mejora de velocidad. La de Nigromante separa marca, invocaciones y curación.

Ejército de los Muertos solicita tres aliados durante 12 s cada uno. Prolongada
cambia la mejora personal de 0,1 a 0,18 s. No alarga las invocaciones. Pacto
de Sangre tiene curación base y drenaje adicional por impacto confirmado.
No se altera la ejecución. Reversión por commit completo.

## Evidencia de preparación

54/54 scripts Python del montaje y git diff --check. Los tres lotes C120–122
suman 2.520 combinaciones aritméticas independientes. 140 ID únicos, 41 tipos
y 700 fichas de runa con nombre y descripción. Esto no comprueba el efecto
de cada runa ni implica que todos los textos de origen sean correctos.
Ejecutado el primer comando. Los demás quedan para A con Godot y proyecto
importado, desde godot-prototype.

```sh
python3 -B tests/integration_qa_v2/c122_grimoire.py
godot --headless --path . --script res://tests/integration_qa_v2/c122_grimoire.gd
godot --headless --path . --script res://tests/ui/skill_gameplay_smoke.gd
godot --headless --path . --script res://tests/ui/ux_identity_prompt_smoke.gd
```

## Pase rápido en el teléfono

1. Descargar la rama test/edran-android, extraerla en una carpeta nueva y abrir
   godot-prototype/project.godot desde Godot 4.7.2. Esperar la importación.
   Usar un personaje descartable en el Refugio.
2. Entrar en Menú → Personaje → Disciplinas. Elegir una ruta de un punto.
   Comparar el saldo antes y después de asignar y devolver. Con una segunda
   compra dependiente debe quedar bloqueado retirar el puente.
3. En Menú → Personaje → Habilidades elegir una ranura y una habilidad.
   Pulsar Comparar runas. Deslizar para leer las seis alternativas.
   No deben cambiar la barra, los puntos ni la runa activa. En teclado se
   puede enfocar el texto y usar Re Pág y Av Pág.
4. Volver a la ficha y cambiar dos habilidades desbloqueadas de posición.
   Verificar el intercambio, el coste y la recarga al salir del Refugio.
   Fuera de la zona de edición debe seguir siendo posible consultar.
5. Revisar a 960×540, 1280×720 y 1920×1080. Registrar clase, nivel, runa,
   equipo, captura y pasos si un control queda fuera de pantalla.

El pase táctil, la ejecución de habilidades y las dimensiones reales siguen
pendientes. La rama de pruebas no se integra en play/godot.
