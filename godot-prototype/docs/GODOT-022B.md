# GODOT-022B — Mecánicas de élite y jefe
Base 021B baab9203733a52ba2e646167c807b5249724a344; rama feat/godot-022b-elite-boss-mechanics.
## Auditoría legacy
- step (242–244): jefes genéricos círculo cada 4s/1s aviso y minions cada 10s, condición minN<6 (no cap real). bossTick (651–656): primero 5s, luego 6s tras aggro; Rey Esqueleto invoca 4 con minN<8, Araña 7 proyectiles abanico, Coloso 4 círculos 1.2s, Señor teleporta y nova 0.8s, Dragón 11 proyectiles. BIO/ZR y EncounterContent conservan IDs/perfiles y composición. No convertir distancias de JS a Godot arbitrariamente.
- z11 (1477–1482): fases <70%, <40%, <15%; 4 minions, velocidad/daño y adelanto del ataque, 16 proyectiles y escudo 10%. Piloto usa fase irreversible, mayor si salta umbrales; sólo intenciones, no buff/escudo ni cambio de cifras. Añade aviso previo cuando no existía; periodic independiente de genéricos para no sumar dos schedulers de jefe. No implementar teletransporte físico: nova es intención con procedencia de teleport legacy.
- mk1/mk3/z11 (576,1473): Veloz/Blindado/Furioso/Líder. AFE+afeInit/afeTick (1613–1629): tele/vamp/refl/cong/fund/prisn/orbi/plag, 1–3 afijos según dificultad y aleatoriedad, efectos históricos; metadatos descriptivos sin aplicar multiplicadores, RNG, reflejo o inmovilización.
- SEC (1305) diez únicos por actos: Gorak, Ysilde, Heraldo de Ceniza, Nashira, Skarn, Dama Escarcha, Malkeron, Cantor Hueco, Vorthas y Zyra; ring/summon/slam cada 5s, aviso slam 1.1s. No añadir especies ni alterar 79 IDs. miniBoss (1853) 2 en campo/1 fcrm otros, 3 afijos, nombre compuesto; descriptivo. OWN/minN/summonTick (1947–1951): slots propios 3, regeneración 15s; state cap candidato 8 estricto, no overshoot legacy. Duende VAR.goblinT/lz11 (1586): chance 0.18 en campo, huida 14s, SOLO metadata, no oro o drop. Cofres/cripta, Kraken, reino y recompensas no integrados.
- 5 jefes reales del roster, 20 registros descriptivos (12 affixes, 3 secret, goblin, miniboss, summoner, 2 genéricos); estado sólo cinco jefes. No distinguir perfiles matemáticos nuevos ni copiar recursos de otras franquicias. Avisos formas/cap son propuestas A debe validar contra escena y Balance. Sin golpes, buffs, invocación, colisión o premios.
## Pruebas
```sh
node godot-prototype/tests/boss_core/source_oracle.mjs
godot --headless --path godot-prototype --script tests/boss_core/boss_smoke.gd
```
Godot 4.7.2 Linux en copia temporal: 1542/1542 checks; cinco jefes, estados válidos, avisos y resolución, pausa, rewind, HP NaN, límites, muerte, fase, cancelación, salto largo y IDs únicos, minions al anunciar/ejecutar. Node: 8 AFE IDs, timings, umbrales y patrones de fuente. Sin simulación de combate real o aceptación visual. Integración A debe deduplicar IDs de intención y conservar un solo scheduler.
