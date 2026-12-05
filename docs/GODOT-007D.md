# GODOT-007D — Atlas de Disciplinas jugable (piloto)

Fuente #57 e11f49f28bdb3e0f9879674a23b4f3a75b1a3710 + #56 4ff20c70acb337bf5fc316ed8da8e13a9f8de4d5. Los 14 blobs C se conservan exactos. Núcleos B y código web intactos.

## Uso
L abre el Atlas en partida calibrada, Esc cierra; pausa real, navegación con scroll y selector de disciplina. 120 nodos asignables, 7 raíces y 151 conexiones auténticas de PAS-01, agrupadas en 9 disciplinas. Las coordenadas son una propuesta de interfaz propia. Clic en nodo para ver nombre, clase/tipo, coste y la ruta mínima calculada por el núcleo. Verde asignado, oro ruta propuesta, violeta objetivo. Asignar ruta compra cada paso en copia y confirma todo o nada. Reembolsar sólo si el estado conserva conectividad/requisitos. Se pueden marcar objetivos sin gastar, seleccionar maestría cuando los requisitos se cumplen y reiniciar asignaciones con doble confirmación. Los engarces se muestran pero todavía no hay joyas pasivas adquiribles.

## Política piloto y persistencia
PassiveAuthority deriva únicamente recibos nivel/1..nivel/N del nivel real validado por Progression, un punto por nivel incluido el inicial. No concede recibos campaña/endgame ni joyas; 70 máximo en esta entrega. La regla es técnica provisional y no fija los futuros hitos. Paragon es independiente. El puente llama a las reglas públicas de C y conserva el estado ante rechazo. Revisa revision previa; no confía en una lista de compras de UI.
El payload pasa de edran-character-1 a edran-character-2 con passiveAtlas (JSON canónico del núcleo v3, máximo 65536 caracteres). Se conserva el envoltorio de ProfileStore edran-character-1 y rutas de clase; v1 sin campo de pasivas se reconstruye con puntos derivados de nivel y compras vacías. v2 con campo ausente/vacío, identidad ajena, recibos no respaldados o contenido inválido se rechaza; se intenta el slot anterior válido conforme a política existente. Se escribe al otro slot, no se elimina el v1. Identidad estable edran:class:<clase>, alias paladín/paladin en frontera; corresponde a un único perfil por clase. No usar este formato para múltiples personajes sin nueva migración. No hay escritura automática desde UI: F6/guardados de transición existentes. Una versión anterior a 007D no puede interpretar payload v2: actualizar antes de cargar; no hacer downgrade.
**Todavía no se aplican efectos de combate.** El catálogo de PAS-01 sólo define intenciones, no magnitudes numéricas verificadas. C 007B audita esto. No se simulan DPS, vida, armadura ni bonificaciones. El cambio afecta asignaciones, presupuesto y guardado.
## Evidencia
Godot 4.7.2 Linux headless; Node/oráculo 007A ejecutado: 940/940 comparaciones, cero diferencias. Montaje completo 002E + modelos: PASSIVE_GAMEPLAY 44/44 (las siete clases, ruta/maestría, rechazo/revisión, planificación, nivel, pausa, geometría 1280×720 y 960×540, migración y slot previo, reconstrucción real de escena). Regresión 489/489: character profile 24, class selection 140, combat UI 24, dungeon gameplay 46, refuge equipment 28, region gameplay 35, secondary menus 157, start menu 26 y save 9. La prueba inicial de maestría asumía orden de opciones de catálogo; corregida para seleccionar el ID real del botón ordenado canónicamente.
```sh
node godot-prototype/tests/passives/oracle.mjs > /tmp/atlas-007a.jsonl
godot --headless --path godot-prototype --script tests/passives/parity.gd -- /tmp/atlas-007a.jsonl
godot --headless --path <montaje> --script res://tests/ui/passive_gameplay_smoke.gd
```
La última suite usa directorio de guardado único bajo user://tests; no pasar --no-save. Pendientes: revisión visual Windows, efectos de combate, joyas, hitos de campaña/endgame y ampliación del contenido. C 007B QA/efectos; B 012B criaturas. Próxima A integrar enemigos de B o 006D.
