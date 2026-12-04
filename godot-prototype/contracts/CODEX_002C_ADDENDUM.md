> Histórico: Codex publicó #37. Para el encargo vigente, leer [CODEX_002D_NEXT.md](CODEX_002D_NEXT.md).

# Mensaje complementario para Codex — no reinicia la tarea GODOT-002C

Ya tenés asignada GODOT-002C (gemas, engarces, taller). No rehagas lo ya implementado. Dexo pidió contrato estricto para que podamos desarrollar y probar varios scripts sin pisarnos.

1. Leé el archivo `godot-prototype/contracts/PARALLEL_API.md` en la rama `feat/godot-002b-gameplay-integration`. No la fusiones en tu rama; consultala en GitHub. Comprueba la sección 5 (API de gemas propuesta) y confirma o documenta diferencias. Mantener compatibilidad con #35. Si ya definiste métodos con otros nombres, preservalos y añadí una fachada si procede; no hagas un refactor general.
2. Conservá `loot/gems_api.gd` como frontera pública, con las firmas y estructuras del contrato. Validá todos los enteros incluidos los importados por JSON antes de convertir. No mutar originales. Si la API devuelve state/cost, `state` es nuevo, una copia profunda. No mezclar esquema demo con real.
3. Exportá `contributions(equipment,cls,level,conditions)` sin bases de equipo, con `contributions`, `effects`, `healPerProc`, `legendaryCount` exactos. ChatGPT ya implementó las bases/afijos de equipo en `scripts/integration/equipment_stats.gd`, así que sumar los mismos dos veces es un error. La curación es potencial; no modificar HP ni emitir golpes.
4. Usá exclusivamente tus rutas `loot/`, `balance/` si justificado, `tests/loot/`, `docs/codex/`. No tocar `scripts/`, escenas, `contracts/`, `INSTALL_ORDER.md` ni ensamblador. Ningún módulo de Codex debe precargar gameplay. Devolvé datos por API, no eventos UI.
5. En tu PR entrega una tabla firma/entrada/salida/tipo/error y un ejemplo JSON válido de cada operación. Documenta nombres y versiones definitivos. Probá paridad del JS, recibos duplicados, invalidación atómica y restauración. No fusiones ninguna rama. Si alguna parte no está lista, no simular: declarar pendiente.

La integración del taller se hará en ChatGPT cuando esta API esté revisada, sin modificar su núcleo.
