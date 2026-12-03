# WORLD-001 — Continuidad narrativa con el prototipo

Estado: inventario de contratos y correspondencias propuestas. Base verificada: main `5b748e8`. Ningún mapeo de nombre a ID de implementación se ha aprobado.

## Fuentes del repositorio

- [Diseño actual](../GAME_DESIGN.md): siete clases, Refugio, zonas, cuevas, portales, barcos, mascotas/compañeros, familias de enemigos y actividades, progresión y endgame. La existencia de estos elementos en el código no certifica funcionamiento completo.
- [007I1](../ARPG-007I1.md), [Loot 2.0](../LOOT_V2_SPEC.md), [Economía](../ARPG-007F.md), [Únicos](../ARPG-007G1.md), [Sets](../ARPG-007G2.md), [Cubo](../ARPG-007G3.md), [Auditoría](../ARPG-007H.md): candidatos y perfil experimental separado; no confundir todos sus números con combate activo.
- [Presentación](../ARPG-008A.md), [Combate](../ARPG-008B1.md), [Taller 3D](../ARPG-008C1.md): visual isométrico 3D y recursos originales, peligros legibles; aceptación física pendiente.
- [Atlas](../ARPG-Pasivas-2.0-Plan.md), [PAS-01](../PAS-01.md), [PAS-02](../PAS-02.md): siete raíces, disciplina experimental, aspiración de 1.680 asignables, UI aislada. Los nombres de trabajo no son canon.
- [Mecánicas futuras](../MECANICAS_FUTURAS.txt): inventario de propuestas, no lista de características implementadas.
- [Código histórico](../../js/main.js): requiere inventario específico del libro de historia, textos de NPC, nombres internos y dependencias antes de sustituirlos. No se ejecutó un volcado del libro en esta entrega.

## Correspondencias sin cambiar reglas

| Vocabulario de diseño existente | A: distancia | B: oficios | C: año | Restricción técnica |
|---|---|---|---|---|
| Refugio | Cruce seguro y mantenimiento | Escuela/taller de paso | Cuenca estable | Mantener inicio y retorno |
| Zonas/puertas/barcos | Red física con tramos anclados y viajes ordinarios | Rutas de aprendizaje e intercambio | Rutas condicionadas por clima y transporte ordinario | Sin cambiar destinos o códigos |
| Oro y materiales | Pagos, herramientas y reparación | Cadena de producción | Suministros y tratamientos | Oro, polvo, metal, esencia, fragmentos se mantienen |
| Desmantelamiento | Recuperar componentes | Recuperar materia útil, no saber infinito | Recuperar material de reserva | No duplicar ingresos |
| Encantamiento y reforja | Ajustar propiedades por oficio | Reinterpretar patrón | Tratar o reconfigurar material | Conservar costes, límites, rarezas y recibos |
| Gemas y estrellas | Materiales y grados de trabajo | Índices de calidad artesanal | Materiales sensibles y grados de trabajo | No introducir costes o stats nuevos |
| Únicos y sets | Piezas de expediciones y escuelas | Técnicas célebres coordinadas | Equipo especializado | Identidades y ranuras existentes, no doble único/set |
| Cubo | Eco de una pieza útil | Patrón de técnica extraído | Patrón de tratamiento extraído | Consume insumo; no duplica pieza; presupuesto y compatibilidad actuales |
| Ancestral/primordial | Estado/excelencia del objeto | Calidad de la ejecución | Calidad y estabilidad | No edades obligatorias ni omnipotencia |
| Atlas | Itinerarios de aprendizaje | Oficios y escuelas | Prácticas de adaptación | No es mapa físico/raza; no sumar motores |
| Fisuras | Corredores de descarga dañados | Instalaciones desajustadas | Celdas de depósito inestables | No viaje temporal ni generación infinita de objeto histórico |
| Paragon | Maestría continua | Maestría continua | Maestría continua | No fijar techo narrativo o mecánico nuevo |
| Mascotas/compañeros | Relación con viajeros/fauna | Compañeros de trabajo | Fauna y relaciones sociales | No conceder habilidades nuevas |
| Dificultad y repetición | Riesgos de expediciones | Riesgos de trabajo | Riesgos ambientales | Abstracción jugable; no clonación literal |

## Políticas de continuidad

1. Se distinguirán nombres internos, nombres visibles provisionales, título de obra y nombre narrativo definitivo. No cambiar IDs al traducir.
2. Las historias de objetos y facciones nunca conceden stats que no existan. Una pieza puede ser valiosa por historia y modesta en combate. Una pieza primordial puede ser nueva y excepcional.
3. Una técnica reservada por clase no significa que una cultura sea incapaz de aprender las otras. Condiciones y recursos reales se documentan al llegar a WORLD-004.
4. Los siete roles se diferencian por entrenamiento, herramientas y decisiones; no imponen moralidad, etnia, origen biológico o género.
5. Los límites de duración/enfriamiento, budgets de equipos, maestrías, gemas y Cubo siguen en sus especificaciones numéricas. El texto no es autoridad de balance.
6. No se afirmará que cada muerte o repetición tiene una explicación física; se diferenciará la abstracción de juego de los sucesos únicos del canon. Hardcore, renacer, temporadas, dificultad y Paragon requieren una propuesta específica, no reencarnación infinita por defecto.
7. Si una futura narrativa requiere una mecánica inexistente (por ejemplo efectos de decisiones sobre rutas), registrarla con alcance, dependencias y criterio de aceptación. No incluirla en un PR narrativo automáticamente.
8. El primer encargo y los mapas se validarán con controles, legibilidad y flujo PC/móvil del vertical slice. La historia debe contarse durante el gameplay; no crear nuevos menús sobre el jugador.

## Auditoría que sigue tras la elección

Cruzar el índice de zonas, NPC, páginas del libro, familias de enemigos, armas y objetos reales con entidades nuevas. Cada fila tendrá origen exacto, ID interno, texto visible, estado (conservar / renombrar sólo presentación / diferir / reemplazar mediante otro PR), justificación y riesgo. Conservar una copia histórica y tabla de migración. Se pospone a las fases correspondientes: no inventar equivalencias hoy.

La [comparativa ampliada](01-comparativa-ampliada.md) incluye la correspondencia narrativa D–G; conserva íntegramente estas restricciones y los contratos de implementación.
