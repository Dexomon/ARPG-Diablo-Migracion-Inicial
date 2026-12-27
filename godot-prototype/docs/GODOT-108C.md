# GODOT-108C · Bajas confirmadas en el HUD de mazmorra

Rama `feat/godot-108c-dungeon-objectives` sobre #569 `a7c22b28cda7bb102645371903ad5616f5a1893e`. CORE-044/030. [Contrato](../contracts/GODOT-108C.md).

El lector reconoce cinco objetivos de guardián y cinco de limpieza de la tabla existente. Se conecta al piloto optativo de la cripta del bosque. Los otros nueve quedan sujetos a la aprobación de su variante. Los cinco objetivos de reliquia se rechazan. El HUD del piloto muestra el objetivo, el número de amenazas restantes si murió primero el vigía y la indicación de salida al despejar el lugar. La interfaz lee texto almacenado tras cada baja y no reconstruye el mapa por fotograma.

## Reproducción

Desde godot-prototype ensamblado:

```sh
for t in tests/integration_qa_v2/*.py; do python3 -B "$t" || exit 1; done
# Pendientes para A con el proyecto importado
godot --headless --path . --script res://tests/integration_qa_v2/c108_receipts.gd
godot --headless --path . --script res://tests/integration_qa_v2/c106_visit.gd
```

Pasaron 47/47 scripts Python en el montaje local. El nuevo oráculo calcula 80 secuencias esperadas (10 objetivos × 4 dificultades × guardián primero o último) y comprueba estáticamente el orden del enganche, la limpieza y la ausencia de pagos en el lector. No prueba el runtime de Godot. El smoke GDScript pendiente usa daño inyectado a actores reales, 10 escenarios de combate y los 5 rechazos de reliquia. Comprueba actor vivo, sesión anterior, perfil sustituido, baja sin recibo y repetición.

Para probar manualmente abrir Mazmorras en el Refugio inicial, marcar Cripta de las raíces y confirmar. Buscar al vigía antes de despejar las salas, comprobar el contador y el portal sellado. Abandonar y volver a entrar para comprobar que el objetivo empieza desde cero. Las pruebas de derrota y liberación de nodos están incluidas en 106C.

Rollback mediante `--no-forest-crypt` o reversión del cambio de 108C para volver al contador anterior. No cambia perfiles, economía ni esquema de guardado. Antes de 109C se requiere revisión de A del protocolo de reliquias.
