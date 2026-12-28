# 120C · Fichas de Guerrero y Cazador

Base #574. SK-*-02. El grimorio omitía las reducciones del personaje y redondeaba
para mostrar con una regla distinta. El botón de lanzamiento y la ficha usan
ahora la misma función. Se muestra el coste inicial y la recarga nominal
modificada, no los segundos restantes ni el consumo total de una canalización.
Sobrecarga avisa del consumo del saldo. Los valores base aparecen si difieren.

Se distinguen retroceso de Salto Evasivo, avance de Carga, radio de impacto,
radio creciente, área móvil y vuelo máximo. Un disparo de habilidad puede
recorrer 13,5 m sin obstrucción. El radio heredado de Flecha Perforante no se
muestra como explosión porque la rama de perforación no ejecuta el área.
No se modificaron valores de daño, coste ni geometría. Revertir el commit completo.

## Pruebas

52/52 scripts Python en el montaje y diff limpio. Aritmética independiente de
40 habilidades, cada una sin runa y con cinco runas en tres contextos. En 480
de 720 combinaciones hubo diferencia con la cifra sin reducción. No constituyen
lanzamientos en motor. Ejecutado el primer comando, pendientes los demás con A.

```sh
python3 -B tests/integration_qa_v2/c120_cards.py
godot --headless --path . --script res://tests/integration_qa_v2/c120_cards.gd
godot --headless --path . --script res://tests/skill_core/test.gd
godot --headless --path . --script res://tests/ui/skill_gameplay_smoke.gd
```

En K probar selección por teclado, toque y ratón, comparar información emergente
y panel desplazable con 960×540, 1280×720 y 1920×1080. Revisar también gasto
real, variantes canalizadas y tiempo entre cargas. El componente común se usa
en todas las clases. La cobertura de esta entrega se limita a las dos primeras.
