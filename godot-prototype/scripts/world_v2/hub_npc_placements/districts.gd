extends RefCounted
const Navigation = preload("res://scripts/world_v2/hub_navigation_contract/navigation.gd")
const Services = Navigation.Services
const DISTRICTS := [
	["Patio del fresno","Horno del vado","Archivo de raíces"],
	["Corral de las brasas","Cocina de la cantera","Posta del salitre"],
	["Taller del ventisquero","Fuego de la cornisa","Ronda del deshielo"],
	["Galería de bronce","Mesón de las esclusas","Patio del canal"],
	["Taller de obsidiana","Albergue de la falla","Custodia del arco"]
]

static func project(hub: String, seed: int, approved: Array, protected: Array=[]) -> Dictionary:
	var spec := Services.World.get_hub(hub)
	if spec.is_empty() or approved.size()<8: return {}
	var mounts := Services.project(hub,seed,approved,protected)
	if mounts.is_empty(): return {}
	var contacts := {}
	for row in mounts.mounts:
		var index := Services.Data.DATA.serviceIds.find(row.serviceId)
		if index<0 or contacts.has(row.npcId) or row.approach.is_empty(): return {}
		contacts[row.npcId]={"id":"post/%s/%s"%[hub,row.npcId],"name":DISTRICTS[spec.actIndex][int(index/3.0)],
			"sector":row.sectorId,"service":row.serviceId,"area":row.footprint,"cell":row.interactionCell}
	return {"hub":hub,"contacts":contacts,"runtimeEnabled":false}
