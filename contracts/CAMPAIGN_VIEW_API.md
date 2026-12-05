# CAMPAIGN_VIEW_API — GODOT-025B
`scripts/campaign_view/journal.gd`: CanvasLayer (layer 20, process ALWAYS),
panel:PanelContainer de lectura. Tema original carbón/bronce; UI adaptativa
con scroll, selector de cinco actos, atajos a conversación/servicios, foco
inicial en Cerrar y Esc. A asigna tecla de apertura y exclusión con otros
paneles. No pausa el árbol ni intercepta movimientos fuera del panel;
el controlador A decide si bloquea inputs de gameplay mientras visible.

- `configure(provider:Callable, action:Callable)->void`: registrar funciones
  del controlador por sesión/contexto/perfil, reiniciar dedup local y refrescar.
  Puede llamarse antes de _ready. No reconfigurar desde dentro de callback.
- `toggle()->bool`: muestra/oculta, refresca al abrir, devuelve visibilidad.
- `refresh()->void`: provider sin argumentos retorna Snapshot o datos inválidos
  (muestra indisponible, sin acciones). No muta el resultado recibido.
  _busy protege de llamadas reentrantes.
- `panel` público; consultar visible, no modificar hijos internos.

Snapshot exacto:
`{chapterId:int,quests:Array[QuestRow],dialogue:Dictionary,services:Array[ServiceRow]}`.
chapterId 0..4 según CAMPAIGN_CONTENT_API, no capítulo legacy narrativo.
QuestRow exacto {id:String,status:String,progress:int,revision:int}; id uno
de 41 Campaign.objectives, revision 0..512 de CampaignProgress, progress
0..count. status locked (0), active (<count), completed (=count).
Hasta 41 sin duplicados; ausente muestra bloqueado. A deriva estos valores
desde su progreso validado; este módulo no valida ledger ni autoriza saltos.
Muestra títulos/descripciones canónicos, no datos arbitrarios de UI.

dialogue {} o {id:String,revision:int} con ID de Campaign.dialogue (10) y
revision 0..9007199254734991 de contexto NPC. Texto y NPC se derivan del
catálogo original; nextId vacío => cerrar, no inventar ramas.
ServiceRow {id:String,available:bool,revision:int} (16 IDs de ServiceCatalog,
sin duplicados). Sólo available=true presenta botón; descripción canónica.
Revision de contexto 0..9007199254734991, A cambia al renovar la autoridad/visita.
Todos IDs String <=64 y números int estrictos. Arrays no tipados aceptados
si sus elementos tienen las claves/tipos exactos. Snapshot inválido falla cerrado.

action recibe sólo un Dictionary nuevo, devuelve bool (true si aceptó
la intención, false si rechazó sin efecto; A debe gestionar idempotencia real):
- {kind:"track",id,revision}: seguir objetivo activo, no completar.
- {kind:"dialogue",id,choice:"close"|"next",revision}: elección de navegación.
  Todos los diálogos actuales sólo permiten close.
- {kind:"service",id,revision}: consultar servicio disponible, no comprar.
No hay claim/complete/XP/botín/monedas. Cada intención aceptada se suprime
localmente por kind/id/choice/revision hasta reconfigure (cap 512, falla
cerrado); intentos rechazados se pueden repetir explícitamente. Botones
obsoletos de generaciones anteriores no despachan. El controlador valida
actor activo, revisión, contacto y autoridad antes de actuar. Si cambia NPC
o perfil, reconfigure; no usar dedup local como seguridad de transacciones.
No se escribe guardado ni se invoca CampaignProgress.apply. A integra.
