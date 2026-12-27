# GODOT-107C · Evaluación de las quince variantes

Rama `feat/godot-107c-dungeon-catalog` sobre 106C #568, `8f537568ba8f4a400b5797f95efbb2706e8f411a`. CORE-009/044/049. [Contrato](../contracts/GODOT-107C.md).

El catálogo cruza cada acto con sus tres actividades, su zona de referencia, las rutas de ida y vuelta del hub y los recursos de suelo y muro. Reutiliza las validaciones de 105C y el proyector de encuentros de B. Comprueba la lista ordenada de bajas antes de ofrecer una proyección. La ruta normal conserva V1. Diez variantes de combate esperan prueba nativa y cinco dependen además de la interacción de reliquia. No se ha marcado ninguna como promovida. El ensayo experimental del primer refugio se mantiene optativo.

En godot-prototype ensamblado se ejecutó `python3 -B tests/integration_qa_v2/c107_catalog.py`. Los 15 destinos coincidieron con los cinco actos y tenían materiales presentes. Se obtuvieron 450 geometrías candidatas de 450 combinaciones del oráculo de B (0–28 y 4294967295, dificultad seed módulo cuatro). Este muestreo calcula galerías base. No mide las extensiones posteriores de hielo, ciudadela y abismo, el importador de assets, la población real ni el combate.

Pendiente con A tras importar el montaje, ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/c107_catalog.gd`. Comprobar también la visita jugable de cada variante antes de promoverla. Para retirar este bloque basta quitar el módulo y sus pruebas, sin cambiar el piloto anterior.
