extends RefCounted
## Umbrales técnicos; nunca recompensas.
const SEASON_THRESHOLDS := [50, 120, 220, 350, 520, 740, 1000, 1350, 1750, 2250]
# id, kind, target, threshold, minLevel, source, description.
const ROWS := [
	["k100","defeat","all",100,1,"ACH","100 bajas"],
	["k1k","defeat","all",1000,1,"ACH","1000 bajas"],
	["k10k","defeat","all",10000,1,"ACH","10000 bajas"],
	["k50k","defeat","all",50000,1,"ACH","50000 bajas"],
	["e50","defeat","élite",50,1,"ACH","50 élites"],
	["e500","defeat","élite",500,1,"ACH","500 élites"],
	["b10","defeat","boss",10,1,"ACH","10 jefes"],
	["b50","defeat","boss",50,1,"ACH","50 jefes"],
	["l10","level","level",10,10,"ACH","Alcanzar nivel 10"],
	["l30","level","level",30,30,"ACH","Alcanzar nivel 30"],
	["l50","level","level",50,50,"ACH","Alcanzar nivel 50"],
	["l60","level","level",60,60,"ACH","Alcanzar nivel 60"],
	["l70","level","level",70,70,"ACH","Alcanzar nivel 70"],
	["camp1","campaign","acts",1,1,"ACH","Completar un acto técnico"],
	["camp3","campaign","acts",3,1,"ACH","Completar tres actos técnicos"],
	["camp5","campaign","acts",5,1,"ACH","Completar cinco actos técnicos"],
	["r10","activity","rift",10,1,"ACH","Completar diez fisuras normales (piloto)"],
	["r50","activity","rift",50,1,"ACH","Completar cincuenta fisuras normales (piloto)"],
	["gr5","rift_tier","extreme_rift",5,70,"ACH,ACTIVITY_API","Completar fisura extrema tier 5"],
	["gr10","rift_tier","extreme_rift",10,70,"ACH,ACTIVITY_API","Completar fisura extrema tier 10"],
	["gr25","rift_tier","extreme_rift",25,70,"ACH,ACTIVITY_API","Completar fisura extrema tier 25"],
	["contract-1","activity","contract",1,1,"QT,ACTIVITY_API (piloto)","Completar un contrato"],
	["quest-1","quest","quests",1,1,"QUEST_CORE_API (piloto)","Confirmar una misión piloto finalizada"]]

static func _row(row: Array) -> Dictionary:
	return {"id": row[0], "kind": row[1], "target": row[2], "threshold": row[3],
		"minLevel": row[4], "source": row[5] if row[5].begins_with("QUEST_CORE_API") else "js/main.js:" + row[5], "description": row[6]}

static func list_objectives() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row in ROWS: out.append(_row(row))
	for i in range(SEASON_THRESHOLDS.size()):
		out.append({"id": "season-tier-" + str(i + 1), "kind": "season_score", "target": "points",
			"threshold": SEASON_THRESHOLDS[i] * 100, "minLevel": 1, "source": "js/main.js:SPT,seaAdd",
			"description": "Acumular " + str(SEASON_THRESHOLDS[i]) + " puntos de temporada local"})
	return out

static func get_objective(id: String) -> Dictionary:
	if id.length() > 32: return {}
	for obj in list_objectives():
		if obj.id == id: return obj
	return {}
