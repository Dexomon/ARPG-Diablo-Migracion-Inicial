extends RefCounted

const UNIQUES := [
	{"id":"umbral","name":"Filo del Umbral","slot":"arma","cls":null,"stat":"skillDamage","max":0.08,"condition":"singleTarget","cost":30},
	{"id":"vigilia","name":"Yelmo de la Vigilia","slot":"casco","cls":null,"stat":"healthPct","max":0.06,"condition":null,"cost":30},
	{"id":"bastion","name":"Coraza del Bastión","slot":"pecho","cls":null,"stat":"reduction","max":0.02,"condition":"guard","cost":30},
	{"id":"reloj","name":"Guantes del Reloj Roto","slot":"guantes","cls":null,"stat":"cooldown","max":0.03,"condition":null,"cost":30},
	{"id":"sendero","name":"Botas del Sendero Velado","slot":"botas","cls":null,"stat":"additive","max":0.06,"condition":"afterDodge","cost":30},
	{"id":"resonancia","name":"Anillo de Resonancia","slot":"anillo","cls":null,"stat":"resourceGeneration","max":0.1,"condition":"lowResource","cost":30},
	{"id":"eclipse","name":"Amuleto del Eclipse","slot":"amuleto","cls":null,"stat":"skillDamage","max":0.07,"condition":"area","cost":30},
	{"id":"juramento","name":"Juramento de Hierro","slot":"arma","cls":"guerrero","stat":"skillDamage","max":0.1,"condition":"area","cost":40},
	{"id":"muralla","name":"Muralla de Cenizas","slot":"pecho","cls":"guerrero","stat":"healthPct","max":0.08,"condition":"guard","cost":30},
	{"id":"lucero","name":"Lucero Errante","slot":"arma","cls":"cazador","stat":"skillDamage","max":0.1,"condition":"singleTarget","cost":40},
	{"id":"rastro","name":"Rastro de la Luna","slot":"botas","cls":"cazador","stat":"additive","max":0.08,"condition":"afterDodge","cost":30},
	{"id":"constelacion","name":"Constelación Fracturada","slot":"arma","cls":"arcanista","stat":"skillDamage","max":0.1,"condition":"alternating","cost":40},
	{"id":"oraculo","name":"Sello del Oráculo","slot":"anillo","cls":"arcanista","stat":"resourceGeneration","max":0.1,"condition":"lowResource","cost":30},
	{"id":"aurora","name":"Voto de la Aurora","slot":"arma","cls":"paladín","stat":"skillDamage","max":0.1,"condition":"guard","cost":40},
	{"id":"alba","name":"Manto del Alba","slot":"pecho","cls":"paladín","stat":"healthPct","max":0.08,"condition":"guard","cost":30},
	{"id":"velo","name":"Velo del Ocaso","slot":"arma","cls":"asesino","stat":"skillDamage","max":0.1,"condition":"afterDodge","cost":40},
	{"id":"silencio","name":"Sortija del Silencio","slot":"anillo","cls":"asesino","stat":"additive","max":0.08,"condition":"singleTarget","cost":30},
	{"id":"cenotafio","name":"Cenotafio de Cristal","slot":"arma","cls":"nigromante","stat":"skillDamage","max":0.1,"condition":"summon","cost":40},
	{"id":"eco","name":"Corona del Eco","slot":"casco","cls":"nigromante","stat":"resourceGeneration","max":0.1,"condition":"summon","cost":30},
	{"id":"loto","name":"Loto de Obsidiana","slot":"arma","cls":"monje","stat":"skillDamage","max":0.1,"condition":"alternating","cost":40},
	{"id":"serenidad","name":"Manos de Serenidad","slot":"guantes","cls":"monje","stat":"resourceCost","max":0.04,"condition":"lowResource","cost":30}
]

const SETS := [
	{"id":"fragua","name":"Hermandad de la Fragua","cls":"guerrero","slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"healthPct","value":0.04,"condition":null},{"pieces":4,"cost":20,"stat":"skillDamage","value":0.07,"condition":"area"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.1,"condition":"guard"}]},
	{"id":"horizonte","name":"Vigías del Horizonte","cls":"cazador","slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"additive","value":0.03,"condition":null},{"pieces":4,"cost":20,"stat":"skillDamage","value":0.07,"condition":"singleTarget"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.1,"condition":"afterDodge"}]},
	{"id":"prisma","name":"Círculo del Prisma","cls":"arcanista","slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"resourceGeneration","value":0.06,"condition":null},{"pieces":4,"cost":20,"stat":"skillDamage","value":0.07,"condition":"alternating"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.1,"condition":"area"}]},
	{"id":"lucentia","name":"Custodios de Lucentia","cls":"paladín","slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"healthPct","value":0.04,"condition":null},{"pieces":4,"cost":20,"stat":"reduction","value":0.024,"condition":"guard"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.1,"condition":"guard"}]},
	{"id":"penumbra","name":"Pacto de la Penumbra","cls":"asesino","slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"critChance","value":0.015,"condition":null},{"pieces":4,"cost":20,"stat":"skillDamage","value":0.07,"condition":"afterDodge"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.1,"condition":"singleTarget"}]},
	{"id":"osario","name":"Custodios del Osario","cls":"nigromante","slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"resourceGeneration","value":0.06,"condition":null},{"pieces":4,"cost":20,"stat":"skillDamage","value":0.07,"condition":"summon"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.1,"condition":"summon"}]},
	{"id":"equilibrio","name":"Senda del Equilibrio","cls":"monje","slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"resourceCost","value":0.025,"condition":null},{"pieces":4,"cost":20,"stat":"skillDamage","value":0.07,"condition":"alternating"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.1,"condition":"lowResource"}]},
	{"id":"viajero","name":"Legado del Viajero","cls":null,"slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"healthPct","value":0.04,"condition":null},{"pieces":4,"cost":20,"stat":"reduction","value":0.022,"condition":"afterDodge"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.08,"condition":"afterDodge"}]},
	{"id":"astros","name":"Observatorio de los Astros","cls":null,"slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"cooldown","value":0.02,"condition":null},{"pieces":4,"cost":20,"stat":"skillDamage","value":0.06,"condition":"area"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.08,"condition":"alternating"}]},
	{"id":"juramento-gris","name":"Juramento Gris","cls":null,"slots":["casco","pecho","guantes","botas","anillo","amuleto"],"bonuses":[{"pieces":2,"cost":15,"stat":"additive","value":0.03,"condition":null},{"pieces":4,"cost":20,"stat":"healthPct","value":0.06,"condition":"guard"},{"pieces":6,"cost":25,"stat":"skillDamage","value":0.08,"condition":"singleTarget"}]}
]
