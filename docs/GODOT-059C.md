# GODOT-059C · Elección de gema en el refugio de World V2

Rama sobre #388. El botón **XP de gemas** aparece en refugios con botín V2. La lista muestra los tipos reunidos, la ubicación de cada copia y su progreso. Los porcentajes muestran el efecto potencial al equipar y cumplir la condición. La regla de 007E calcula coste y efecto. La vista recibe la proyección de #388 y sólo consume al pulsar **Aplicar un premio**. El cierre conserva la elección pendiente. La consola de QA admite desplazamiento para llegar a todos los controles.

## Recorrido para A y Dexo

1. En la distribución ensamblada, iniciar World V2 en un refugio del acto V con nivel 70, Maestro y botín y XP activados. Recargar región para iniciar esa expedición. Inspeccionar la colección vacía y cerrar con Esc.
2. Completar la extrema T1 en tiempo, volver al refugio y recoger la pieza. Abrir XP de gemas. Verificar una legendaria R0 si hay espacio para ambas gemas y un premio. Seleccionar, cerrar y reabrir sin consumir. La normal no concede esta elección.
3. Guardar el personaje V2 antes de gastar y cargarlo. Confirmar que la elección sigue disponible, aplicar y comparar la XP final con la vista previa. Guardar y cargar de nuevo. Comprobar que el premio no reaparece. La piedra de prueba pertenece a la expedición inicial.
4. Revisar foco y desplazamiento a 1280×720. Con el panel abierto intentar atacar, viajar, abrir mochila y diario. Probar una gema en pieza del alijo, una de rango máximo y dos premios acumulados con datos de QA.
5. Repetir sin botín o en Tormento de prueba. El servicio debe permanecer oculto.

Godot no ejecutado por indicación de Dexo. Pendientes la validación de interfaz, las entradas y la persistencia en la distribución de A. Sin cambios de cuenta, fórmulas, campaña ni reglas de las fisuras.
