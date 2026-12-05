# GODOT-025A — todas las habilidades y runas con ejecución piloto (04/12/2026)
Base exacta #75 f00bd34b9195999d75593548e6c5e1ad5f9f32d1. C pausado; B continúa 024B–027B en sus rutas. A no modifica legacy, Balance/Loot, perfil ni rutas B.

## Mecánicas
- 32 bases y 166 variantes añadidas (140/140 y 700/700 totales). Órbitas que golpean por contacto, marcas que detonan por tiempo/muerte, búmeran con ida y vuelta, baliza 8 segundos con retorno gratis y test de colisión corporal, embestida de ocho pasos, contagio de veneno al morir.
- Canalizar Torbellino, Disparo Múltiple y Rayo Perforante: mantener pulsada la tecla, primer pago real y luego coste/3 cada 0,3 s, cortar al soltar, esquivar, perder autoridad de ranura/runa o quedarse sin recurso; por seguridad no apilar zonas completas ni efectos extra de la runa cada tick. Recarga completa al terminar, pausa congela.
- Dos cargas recuperables para las habilidades de ranuras 1 y 2: consumo por lanzamiento, mínimo 0,35 s entre activaciones, recuperación secuencial según ID y no posición; cambiar la barra no resetea deuda.
- Definitivas nivel 70: Ira de los Titanes (daño/AS/pulsos), Lluvia Mortal (30 impactos, daño crítico y daño), Cataclismo (cinco meteoros/nova fría), Cólera Divina (cura/escudo/daño/reducción/pulsos), Danza de Sombras (velocidades/cuchillas), Plaga de Muerte (peste/curación/invocación), Mil Puños (AS/daño/cuchillas). CD base 90 s, runas modifican CD legalmente. Buffs temporales, no efectos a los datos permanentes.
- Siete runas ambiguas: 4 Prolongada de curaciones reparten el mismo total en 6 pulsos durante 1,8 s (sin ganancia de vida adicional por redondeo), 3 Explosivo de abanico usan un radio propio de 30 px legacy (6 px de referencia ×5; 0,9375 m). Estos son diseños explícitos de adaptación, no equivalencia exacta con la web donde faltaban los campos base. Grimorio describe la adaptación.
- HUD muestra cargas, canal, ventana de retorno y definitiva. Texto de golpe reporta HP aplicado incluso con crítico/mark/overkill. Los efectos programados no saturan pantalla con avisos de fallo vacío. La muerte y transición limpian instancias; no se pueden cobrar recompensas por expirar efectos.
- Mantiene perfil v3, equipo y fórmulas Balance/Loot. Adaptador único con límites y subpasos. Visualización original provisional (mallas simples), no se garantiza balance exacto ni arte/animaciones por habilidad.

## Pruebas
Godot 4.7.2 Linux headless. Resultados de regresión abajo. Falta aceptación de partidas naturales, visual de Windows, rendimiento, ajuste de potencias, animaciones, procs y generación específica de recursos por clase. Siguiente A: conectar campaña, vistas de B cuando las termine, actividades y sistemas de alijo/Atlas/presets.

### Verificación principal
- 3642/3642 especificaciones de las 140 habilidades y 700 runas.
- 5187/5187 ejecución exhaustiva real (140 bases, 700 runas, cero pendientes), pago/recarga/limpieza.
- 77/77 pruebas dirigidas: cargas, swap, canal y agotamiento/pausa, daño orbital, marca expira o detona al morir, embestida, proyectil ida/vuelta, retorno sin segundo cobro con pared, contagio, siete definitivas, curación adaptada y abanico explosivo.
- 13/13 efectos anteriores; 94/94 Grimorio y perfil v3; 27/27 combate calibrado; 46/46 Resonancia con oráculo ensamblado; 24/24 UI combate.
- Regresiones: perfiles 24/24, selección clases 140/140, encuentros 36/36 (indicador HUD corregido), regiones 35/35, tour de 35 zonas 159/159, refugio/equipo 28/28, filtros UI 6/6, mazmorra 46/46 y Atlas 44/44. Suites de guardado en directorios desechables con guardado habilitado; las de juego sin guardado.
