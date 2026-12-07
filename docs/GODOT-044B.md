# GODOT-044B — Ofertas, variedad y objetivos encadenados
Padre #128 5ed4d9078f5a8c793507f52971645addebdaeb00. Extensión aditiva de
REGIONAL_ACTIVITY_CONTENT_API; el catálogo 043B queda intacto.
`offers.gd` selecciona hasta seis tarjetas, una por familia/sitio, usando
la autoridad externa de colocación/actores/capacidades y exclusiones.
No cambia reloj, progreso, campaña, economía, ni genera un actor.
- Anti repetición estricta de plantillas recientes y de candidatos; historial
  y rotación son de A, sin relajar exclusiones al agotarse. Permite menos
  ofertas o ninguna. Los filtros son orden-independientes.
- FNV1a/LCG por seed y visitId, desempate ID, no cambia ranking por revisión;
  el hash de offerId es identidad descriptiva, no recibo. A revalida la
  selección con revisión nueva y estado actual, toma reserva real al aceptar.
- Conteo conservador de bases de spawn v1 por sitio; no usar wings, jefe
  o reservas de campaña. Para capacidades nuevas se necesita ejecutor real.
- Chain de fases ordenadas con dependencia literal de la anterior y un
  objetivo principal por vista, progreso copiado de A, no estado B.
- No ofrece secreto por catálogo, ni rescate durante runtime actual; los
  ejemplos all_caps son fixtures QA, no activación de capacidades.
## Fixtures
En tests/regional_activity_content/fixtures tres JSON semilla 42, f0/c0
con las cuatro capacidades del piloto y f1 con todas para QA hipotética.
Los actores disponibles se aproximan con Manhattan <=12 en layout v1
(esto **no** verifica alcance físico/BFS, proximidad, vida ni colisión).
Se regeneran comparando bytes. A sustituye esta evidencia sintética por
los actores/objetos reales de la visita; no cargar fixtures en producción.
```sh
godot --headless --path godot-prototype --script tests/regional_activity_content/offers_smoke.gd -- "$(pwd)/godot-prototype/tests/regional_activity_content/fixtures"
godot --headless --path godot-prototype --script tests/regional_activity_content/offers_smoke.gd
godot --headless --path godot-prototype --script tests/regional_activity_content/catalog_smoke.gd
```

## Ejecución real
Godot 4.7.2 Linux headless fuente aislada: 32342/32342 comprobaciones,
560 layouts v1 (35 zonas × 4 seeds × 4 dificultades) y 1961 ofertas elegidas,
0 fallos. Verificación de capacidades, referencias, fases, límites, filtros,
orden estable, revisión obsoleta, ausencia de candidatos y bases, tipos
alterados, duplicados, IDs cruzados, entrada cíclica/caps, mutación de copias
y fixtures exactos. Los escenarios all_caps son hipotéticos, no evidencia
de ejecución de nuevas variantes. 043B conserva sus regresiones (se
repiten suite de catálogo y la importación en la copia 044B).
