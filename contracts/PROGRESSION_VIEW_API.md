# Previsión de progresión

Instanciar progression_view.gd y usar configure(provider,action), toggle(), refresh(), panel. El proveedor devuelve characterId/revision y cuatro diccionarios: progression (snapshot de progression.gd), preview (Stats), authority y snapshot (REBIRTH_API). Publicar una revisión común que cubra todas las entradas. La vista presenta los valores efectivos y el umbral de XP vigente tal como los entrega A. Un campo ausente se muestra desconocido.

Revisar propuesta muestra pérdidas, conservación y beneficios; Confirmar emite {kind:"request_rebirth_review",characterId,revision,quote}. La acción devuelve bool y sólo solicita revisión. A sigue siendo responsable de elegibilidad vigente, persistencia, consentimiento final y política del modo real. La vista requiere coincidencia de nivel, rango, identidad, revisión y reglas para habilitar la intención.
