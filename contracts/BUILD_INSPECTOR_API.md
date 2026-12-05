# Inspector de equipo y build

Añadir inspector.gd como CanvasLayer independiente. configure(provider,action), toggle, refresh y panel conservan el contrato de vistas. snapshot() entrega una copia profunda para inspección local. Proveedor: characterId, revision, cls (ID Godot), candidateId, slot, targetSlot, twoHand y twoHandVerified booleanos, comparison, before y after. A verifica posesión, nivel y compatibilidad. Para dos manos se exige arma y confirmación explícita del proveedor; sin regla disponible mantener twoHandVerified=false.

comparison conserva la forma real de arena._compare_item (arena.gd:839): {available:false,reason:String} o {available:true,metrics:[{name,old,new}]}. DPS básico procede de battle.attack_profile, vida y resistencia del evaluador. Una métrica ausente o null es desconocida. Sólo se resta el par suministrado. Las listas before y after proceden de contributions del proveedor para cada loadout; cada entrada tiene id único, source, category, stat y value. Una fuente con categoría set, gema, estrella o afijo se presenta tal como llegó, con su unidad nativa; las fracciones se conservan. No volver a añadir resonance.modifiers o gemContributions.

Confirmar consulta envía {kind:"quote",characterId,revision,itemId}; action devuelve bool. El consumidor vuelve a verificar la identidad y cotiza. Ningún método cambia slots o llama al taller.
