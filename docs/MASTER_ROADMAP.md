# Hoja de ruta maestra del ARPG

**Objetivo.** Mantener jugable la versión actual mientras se puede responder, para cada encuentro, cuánto poder tiene el personaje, de dónde viene la dificultad y por qué recibió esa recompensa. Sobre esa base, renovar el combate y permitir que cada decisión del jugador tenga un lugar reconocible en la interfaz.

Punto de partida: `main` en `9224c8f`. HTML, CSS, scripts clásicos, Canvas y Three.js siguen siendo la base. La Fase A2 completó el contrato natural, el cobro, el botín y la recarga, y verificó la temporada en condiciones registradas. El Guardián apareció naturalmente y se venció bajo control. ARPG-001 sigue en progreso por los casos críticos locales. [Resultados](TEST_RESULTS.md) · [Decisiones vigentes](DECISIONS.md)

## Orden recomendado

| Etapa | Entrega revisable | Condición para avanzar |
|---|---|---|
| 1. Cerrar la referencia y estabilizar QA | Completar ARPG-001 en equipo físico: CDN directo, GPU, puntero/cámara/HUD en ambos modos y comparación visual. Registrar aparte la victoria natural pendiente. Tramitar ARPG-004/005/006 individualmente. | Cada caso crítico tiene resultado, entorno y reproducción. Las incidencias tienen responsable de seguimiento y línea base previa a su corrección. |
| 2. Extraer sin cambiar reglas y medir | Ejecutar ARPG-002 solo tras desbloqueo, con los diez umbrales estacionales; después usar ARPG-003 para el contrato de guardados. En paralelo diseñar y alimentar el laboratorio con datos v1 y el inventario de pantallas. | Igualdad de valores en la primera extracción, guardados descartables restaurables y diferencias reproducibles por semilla. |
| 3. Resolver ambigüedades de reglas | Fijar procedencia de piezas y contexto de encuentro, unificar elegibilidad de rarezas y textos, probar límites numéricos y perfilar recursos gráficos. Una discrepancia confirmada se trata en un PR propio. | Combate y pago comparten versión y dificultad; UI y simulación explican una misma regla. Se distingue comportamiento histórico de cambio intencional. |
| 4. Balance 2.0 por familias | Introducir evaluador de referencia y candidato, primero en lectura. Migrar atributos/equipo, combate/defensa/recursos, XP/Paragon, botín/economía y finalmente fisuras/Renacer. | Propietario aprueba objetivos por tramo con resultados de laboratorio y partidas naturales. Cada dominio se puede desactivar con guardados compatibles. |
| 5. UI 2.0 y Combate 2.0 | Diseñar navegación en paralelo desde la etapa 2. Entregar paneles por recorrido y HUD por separado. Ensayar selección de blancos, señales de peligro, obstáculos, esquiva, cámara y respuesta antes de alterar más curvas. | Las funciones de cada pantalla tienen destino comprobado; comparar teclado, puntero, táctil y mando. Confirmar telegráficos y recuperación de control en hardware físico. |
| 6. Identidad y consolidación | Probar una secuencia original Refugio → encargo → enemigo → recompensa, con lenguaje visual y narrativo propios. Extender solo lo aprobado. Retirar duplicaciones que ya tengan equivalencia revisada. | Revisión artística, narrativa y funcional del recorrido; mismo contenido accesible, historial de versión y procedimiento de vuelta ensayado. |

## Cómo conservar una versión funcional

- Mantener una revisión jugable identificada y una partida descartable de referencia por hito. Separar PR de extracción, corrección, cambio de valores y rediseño para atribuir regresiones. Un único editor por copia de trabajo.
- Migrar primero mediante adaptadores. Comparar v1/v2 sobre copias con los mismos eventos; solo una ruta puede guardar, consumir un objeto o pagar. Habilitar una ruta por dominio y mantener retorno a v1 hasta verificar paridad o aceptar explícitamente la diferencia.
- En cada revisión: sintaxis y orden de scripts, creación/continuación de partida, movimiento, baja, botín, cobro y recarga; añadir pruebas específicas del dominio y paridad de modos si toca renderizado. Comparar con defectos preexistentes. Si falla un caso crítico, revertir esa unidad y conservar la evidencia.
- El propietario decide los objetivos de ritmo, bandas de poder, tratamiento de Renacer y dirección artística después de revisar muestras. Las tareas propuestas requieren autorización individual. Los resultados de laboratorio y de juego natural se registran con su procedencia.

[Backlog maestro y dependencias](MASTER_BACKLOG.md) · [Auditoría](TECHNICAL_AUDIT.md) · [Balance 2.0](BALANCE_V2.md) · [UI 2.0](UI_V2.md)
