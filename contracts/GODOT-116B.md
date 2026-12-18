# GODOT-116B · Decisiones y retorno de diez encargos regionales

`branches.gd.graph(act)` genera dos ramas por encargo y un punto de retorno común. `project(act,eligible,decisions,returns,hubs)` consume decisiones y devoluciones ya confirmadas por A en orden. Tras perder acceso, aguarda el pueblo o la siguiente orden sin invalidar las decisiones anteriores. No escribe en el diario.
