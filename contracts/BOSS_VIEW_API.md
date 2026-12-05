# BOSS_VIEW_API — GODOT-027B
`scripts/boss_view/telegraph.gd`: Node3D visual independiente de un encuentro.
Consume exactamente Intent v1 de BOSS_MECHANICS_API, no cambia HP, Balance,
IA, spawns, loot, hitboxes, movimientos, cooldowns ni scheduler. A conserva
única autoridad de ejecución. No callbacks o señales de daño.

## Métodos
- `configure(actor_id:String)->bool`: actor_id es el encounterId único de
  BOSS_CORE (ASCII [A-Za-z0-9:_/-] 1..80), NO bossId ni spawnId reutilizable.
  Configurar dos veces mismo ID no borra historia; otra identidad rechazada
  hasta clear. Una vista por encounter, desde su inicio.
- `advance(now_ms:int)->void`: reloj monotónico de simulación externo,
  0..9007199254740991. Rewind, inválido o sin configurar no cambia nada.
  Mismo reloj conserva progresión. Nunca consultar OS/Time ni _process.
- `consume(intent:Dictionary)->bool`: requiere configure y advance al instante
  atMs; false si inválido, repetido/obsoleto, otro actor, estado de secuencia
  incompatible. No modifica inputs, no ejecuta acción si false. A debe consumir
  en orden cada lote de State.advance; cancel, phase, warning si coinciden.
- `clear()->void`: libera de inmediato mallas y historial visual, vuelve a
  no configurado; repetible. Llamar al morir/desaparecer/abandonar encuentro.
  Nunca reusar encounterId anterior aunque clear permita configurar de nuevo.
- `inspection()->Dictionary`: copia con actorId:String, nowMs:int (-1 inicial),
  phase:int, seenCount:int, pending:Dictionary (Intent warning o {}),
  warningVisible:bool, progress:float [0,1], actionId:String ("" sin impacto),
  phaseVisible:bool, meshes:int. No es fuente de verdad del combate.

## Geometría
`set_placement(data:Dictionary)->bool` opcional, luego de configure y antes
de consumir warning. Data exacto {origin:Vector3,yaw:int|float,radius:int|float,
length:int|float,width:int|float,points:Array[Vector3]}. Todos finitos;
origin/points longitud <=100000, yaw -TAU..TAU, radius/length/width 0.05..64
metros, hasta 16 puntos sin duplicar. Coordenadas **locales a este root**;
yaw 0 apunta -Z. Origin/points a altura de suelo; desplazamiento visual +0.035m.
Defaults origin ZERO, yaw 0, radius 2, length 5, width .3, points [].
A debe usar root con transformación estable durante aviso/acción y alinear
la geometría elegida por el scheduler real. Para magma, summon, phase-minions,
phase-ring se pueden pasar puntos exactos, cantidad igual a count del aviso;
vacío genera una composición radial meramente ilustrativa. Si se reduce
count de summon en action, muestra primeros N del conjunto congelado.
La configuración se copia, nuevos valores afectan sólo el aviso siguiente;
acción usa misma geometría que aviso anterior. Las posiciones no son spawns
ni términos de daño. **No activar como telegráfico de peligro real sin
calibrar/confirmar posición, tamaño, ángulo y forma con A.** Defaults son demo,
no valores legacy convertidos. Si A no ejecuta mecánica debe cancelar/omitir
vista coherentemente, no emitir un ataque inexistente.

## Intent y secuencia
Las ocho claves exactas y dominios se toman de BOSS_MECHANICS_API:
{id:String,kind:String,mechanicId:String,shape:String,atMs:int,dueMs:int,
phase:int,count:int}. ID actor_id/boss/serial/kind; serial canónico 1..4096.
warning reserva sólo un visual pendiente, serial mayor que anterior, phase
actual y duración exacta:

| mechanicId | shape core | aviso ms | count | figura visual adaptada |
|---|---|---:|---:|---|
| summon | support | 600 | 1..4 | runas y señal de invocación |
| fan | arc | 750 | 7 | 7 franjas lineales en abanico |
| magma | circle | 1200 | 4 | 4 discos de impacto |
| nova | circle | 800 | 1 | disco y aro |
| breath | arc | 750 | 11 | cono planar |
| phase-minions | support | 850 | 1..4 | runas (fase 1) |
| phase-ring | circle | 1200 | 16 | 16 motivos radiales (fase 3) |

phase: phase-1/2/3, shape none, count 0, dueMs=atMs, fase estrictamente
mayor, serial nuevo y sin warning pendiente. No asume que todas fases
intermedias fueron visitadas. action/cancel comparten serial, mechanicId,
shape, phase y dueMs del warning, count=0 para cancel y action sólo atMs>=dueMs;
count idéntico excepto summon/minions puede reducirse a 1..count original.
No se acepta acción sin warning, no se inventa warning para un action tardío.
La vista comprueba coherencia del envelope, no autentica bossId ni autoridad;
A envía sólo transiciones del actor real. Como existe un pending por core,
se rechaza un segundo pending. Dedup IDs hasta 8192 (4096 pares), sin purgar.

Avance interpola alpha/color del aviso entre atMs y dueMs; luego oculta
aviso atrasado pero mantiene correlación hasta resolución explícita. Action
muestra flash 450ms, phase anillos violeta 1000ms; cancel elimina aviso sin
impacto. Todas duraciones visuales son artísticas, no alteran tiempos del
núcleo. Máx. 3 MeshInstance3D simultáneas (warning/action/phase), cada
ImmediateMesh acotada a 16 motivos de 32 sectores (círculos/anillos),
material sin iluminación y sin colisión. No hay timers, audio o efectos
de daño. Pausa misma marca de tiempo o no llamar advance. A integra y
comprueba visibilidad respecto de cámara, suelo, ataques y actor.
