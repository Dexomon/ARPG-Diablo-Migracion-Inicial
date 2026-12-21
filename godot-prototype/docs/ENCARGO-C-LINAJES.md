# Próxima etapa propuesta · Habitantes y adversarios de Edran

Plan para A, arte y programación. Pendiente de asignación. Esta entrega mantiene los ciudadanos actuales y prepara lugares de encuentro. Los emplazamientos y oficios de la tabla son candidatos. Los diálogos nuevos sirven de enlace con la historia y no fijan la identidad de ningún vecino.

## Orden de producción

1. **P0 · Identidad de los actores.** Separar linaje, facción, rol, actitud, escala y momento de campaña. El linaje identifica anatomía y presentación. Las relaciones y órdenes del encuentro deciden la hostilidad. Comprobar que dos personajes del mismo linaje pueden reaccionar de manera opuesta y que un civil nunca se incorpora por accidente a una oleada.
2. **P0 · Piloto de las Gradas.** Revisar los identificadores existentes tharun-civil y tharun-corona de scripts/asset_core/asset_catalog.gd con arte antes de fabricar variantes. Validar malla, esqueleto, altura real, paso, cámara, alcance, apoyo y lectura del ataque. Reservar espacio junto al puente de r2 antes de colocar un adulto de 5,1–5,7 m. Los Tharun quedan fuera de la creación de personajes.
3. **P1 · Lotes regionales.** Probar primero un habitante de cada morfología con pose, desplazamiento, giro, conversación y vestimenta. Para cada rol hostil aprobado añadir anticipación, golpe, recuperación, impacto y muerte. Revisar ambos niveles de detalle y carga simultánea por zona. Evitar reemplazar a los tres contactos de un pueblo sin conservar su resident_id.
4. **P1 · Historia y encuentros.** Vincular aliados, enemigos y encargos a evidencia de campaña. Las primeras visitas deben seguir siendo comprensibles si cambia el orden de exploración. Antes de integrar en partidas medir coste por grupo, colisiones, selección de objetivo, telegráficos y retorno al guardar.

## Matriz de presencias posibles

| ID | Linaje | Lugar de prueba | Rasgo o trabajo a validar |
|---|---|---|---|
| RAZ-001 | Humanos | h0 | Transporte de grano y variedad de cuerpos y oficios |
| RAZ-002 | Orvel | m2 | Postura compacta y herramientas de galería |
| RAZ-003 | Lethari | c0 | Orejas móviles, escucha y trabajo a baja luz |
| RAZ-004 | Sairen | r0 | Redes, humedad y buceo limitado |
| RAZ-005 | Khorai | h1 | Placas de piel y manejo de cántaros |
| RAZ-006 | Avarim | c1 | Equilibrio y membranas sensoriales en altura |
| RAZ-007 | Nethren | c2 | Aislamiento y movimiento con ropa de invierno |
| RAZ-008 | Demares | h4 | Diversidad corporal, intérpretes y refugiados |
| RAZ-009 | Gharok | h1 | Caravanas, colmillos, proporciones y cargas |
| RAZ-010 | Mavari | c0 | Equilibrio, cola y comunicación en pasarelas |
| RAZ-011 | Drakhen | c1 | Cuernos, cola, esmaltes e instrumentos |
| RAZ-012 | Durgan | m2 | Bancos de trabajo bajos y herramientas de precisión |
| RAZ-013 | Tharun | r2 | Puente de doble escala y tránsito mixto |
| RAZ-014 | Zareth | r0 | Viajeros del delta, cola y conductos de agua |
| RAZ-015 | Grivak | h3 | Cerrajería, escala de mostradores y representación gremial |
| RAZ-016 | Vaelun | m0 | Patas, cornamenta cuando corresponda y gálibo de senderos |
| RAZ-017 | Kireth | r0 | Visitantes de Ssar-Keth, antenas y articulaciones |
| RAZ-018 | Elyndar | m0 | Injertos, follaje y apoyo de estructuras radiculares |

## Quién puede combatir

- En r2, el Consejo de las Gradas (FAC-017) mantiene la infraestructura. Tras EVE-004 el mando de la Compañía de la Corona de Hierro (FAC-018) acepta la oferta del Arquitecto. Preparar una patrulla concreta y una alternativa civil. Respetar a los clanes que se retiran.
- En la Hondura, contrastar la Custodia del Umbral Interior (FAC-015) con una incursión identificada de un dominio expansionista. Preservar auxilio, refugiados y la colaboración con custodios de puertas (FAC-009).
- Para los demás linajes, aprobar primero la afiliación y el objetivo de cada unidad. FAC-007 admite agentes de distintos orígenes. La presión política sobre talleres o caravanas no convierte automáticamente en enemigos a sus miembros.
- Separar fauna, constructos, muertos y entidades de los linajes conscientes. El Coloso de Magma es un guardián mineral. El Dragón Ancestral tiene una identidad independiente de los Drakhen. Las restituciones requieren el aprendizaje previsto de Veyr y los jefes mantienen su función de evidencia.

Fuentes de continuidad en la biblia v0.8. [Linajes](../../docs/world/catalogos/04-razas.md), [pactos y facciones](../../docs/world/catalogos/06-civilizaciones-facciones-guerras.md), [Tharun](../../docs/world/04-gigantes-tharun.md), [rivalidades](../../docs/world/04-rivalidades-y-alianzas.md), [amenazas](../../docs/world/05-amenazas-y-hondura.md) y [jefes](../../docs/world/06-bosses-y-revelaciones.md).
