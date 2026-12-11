extends RefCounted
## Regional fantasy damage channels. Data only, no independent combat formula.
const CHANNELS={
	"spider":["poison",.35],"scorp":["poison",.50],"slime":["poison",.60],
	"frostwolf":["ice",.50],"mage":["arcane",.85],"cultist":["arcane",.60],
	"ghost":["void",.70],"wraith":["void",.80],"imp":["fire",.60],"lavaImp":["fire",.90],
	"matriarca-arana":["poison",.60],"coloso-magma":["fire",.80],
	"senor-vacio":["void",.85],"dragon-ancestral":["fire",.65]
}
const LABELS={"physical":"Físico","poison":"Veneno","ice":"Hielo","arcane":"Arcano","void":"Vacío","fire":"Fuego"}
static func channel(creature_id:String)->Dictionary:
	var at:=creature_id.find("-")
	var key:=creature_id.substr(at+1) if at>=0 else ""
	var row:Array=CHANNELS.get(key,["physical",0.0])
	return {"id":row[0],"fraction":row[1],"label":LABELS[row[0]]}
static func split(amount:int,fraction:float)->Dictionary:
	if amount<=0 or not is_finite(fraction) or fraction<0.0 or fraction>1.0:return {}
	var elemental:=float(amount)*fraction
	return {"physical":float(amount)-elemental,"elemental":elemental}
