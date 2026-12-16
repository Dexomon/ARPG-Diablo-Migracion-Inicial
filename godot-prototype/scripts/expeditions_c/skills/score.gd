extends RefCounted
## Twenty entries per canonical class, in skill_core/catalog.json order.
## Motion, travelling figure, material, number of accents, hand-drawn seal.
## Each pair is an XY point (0..9 upwards). Spaces lift the brush.
const BOOK := {
"guerrero":[
["fault","spear","magma",7,"19474655322301 475978 55437261"],
["rush","spear","steel",3,"1227588721 354665 5358"],
["roar","horn","amber",5,"0736557497 366819 741859 335173"],
["cyclone","blade","iron",4,"26798893512107285572 553462"],
["crown","hammer","magma",6,"0836557498 3347517367 475974"],
["spring","crest","jade",3,"521637574354768252 5159"],
["wheel","blade","iron",3,"5528896776 5591234453 5507385756"],
["brand","axe","fire",4,"125787 831758 5118376625"],
["stampede","horn","magma",2,"092635455564759699 3542516275 474868"],
["collapse","horn","amber",8,"0115467491 1937557399 345163"],
["pillar","axe","iron",4,"415957617141 272957997725 235673"],
["bastion","crest","magma",5,"18599885512418 5936547251"],
["crater","hammer","magma",9,"1939667849 345685 13527293 5258"],
["salvo","blade","steel",7,"12295831 41596961 71899891"],
["quake","spear","amber",5,"052538424866728595 215181"],
["titan","hammer","magma",8,"083769799837 275788 37517187 415971"],
["herd","horn","iron",4,"1828596835 376587 0423558394 255185"],
["roar","horn","magma",3,"187538 388457 06416284 586334"],
["scythes","blade","steel",5,"1349776314 7391203759 442664"],
["shards","spear","iron",8,"0459965104 195591 179533 5159"]
],
"cazador":[
["rain","arrow","amber",6,"193941 183123 576661 425263 899581 738193"],
["vault","feather","jade",4,"035994 245773 435162"],
["salvo","arrow","leaf",5,"195199 375197 5159 13327393"],
["snare","fang","fire",6,"18377597632118 265687 563153"],
["lance","arrow","frost",2,"115699 6989999676 3593"],
["brand","fang","scarlet",4,"15699995311115 155595 5951"],
["wheel","moon","amber",2,"0919856131326585"],
["spire","spark","storm",3,"11589111 27568127 5159"],
["ribbon","arrow","sun",3,"0517283859879505 375173"],
["gate","feather","jade",2,"11598111 9236549877 536555"],
["cyclone","arrow","poison",5,"097958473313528998 556473"],
["swarm","fang","poison",6,"519567594627053151 455565 536257"],
["hail","arrow","leaf",7,"093215 384233 697263 899381"],
["chain","spark","storm",3,"115769435398 598999"],
["wheel","arrow","jade",8,"550546559564556945552165 115599"],
["eclipse","arrow","scarlet",9,"0837567797 276373 495145 355776 5359"],
["rush","arrow","leaf",7,"1928588899 251835 5159 558793"],
["fork","spark","sun",2,"092759473279 659583 5259"],
["infall","fang","void",5,"0918859572531118455787 4654"],
["rain","spear","frost",5,"287941 435275 618971 223252"]
],
"arcanista":[
["glacier","shard","frost",6,"5159 185592 125598 3758735237"],
["comet","fire","fire",3,"5215263859487686857252 5134557351"],
["bastion","prism","arcane",6,"17599784512417 3659765236 5159"],
["hail","fire","magma",4,"9774462612244469 786446 5835"],
["lance","ray","storm",3,"125699 045287 358399"],
["spring","moon","blood",5,"5916235183977659 3155665376"],
["wheel","prism","storm",3,"195999615119 2515859551 475362"],
["brand","star","storm",4,"1759975117 1377983113 455665"],
["ribbon","shard","frost",4,"014597 125699 155875 28685546"],
["spire","prism","arcane",4,"21599121 1559955115 455565"],
["gate","star","arcane",6,"1559955115 2752785827 173169"],
["storm","spark","storm",6,"173959799792 583645226759 2483"],
["meteor","fire","magma",5,"195946233151668999 19285478"],
["prison","shard","frost",8,"092213378351799889 212738526879 5159"],
["chain","spark","arcane",5,"08394663657799 145861 739388"],
["cosmos","star","fire",7,"0517455908 45978551653405 3358735233"],
["stars","star","arcane",6,"195598559151115519 3559655135"],
["wheel","star","arcane",5,"18597584235571863718 5159"],
["meteor","shard","frost",3,"151128479979635115 115599 456973"],
["infall","prism","void",7,"1528599877533211275688 36665236"]
],
"paladin":[
["salvo","hammer","sun",2,"18485898753418 5358236173"],
["bastion","crest","sun",3,"17589784511417 275877 355575 5159"],
["shrine","star","amber",6,"12589111 0559955105 355575 5159"],
["wings","feather","sun",3,"091836558699 1933547397 5159"],
["verdict","spear","sun",4,"4941516959 286977 235683 3241"],
["pillar","star","sun",7,"05365976955105 198391 5751"],
["wheel","hammer","amber",4,"1759976417 5358 213182 156654"],
["brand","crest","fire",3,"14528699591714 3474 5159"],
["rush","crest","sun",5,"1927588799 165291 455964"],
["shrine","crest","sun",4,"11175997819111 355575 5159"],
["bastion","prism","amber",8,"15175897851115 225977 5174"],
["ribbon","star","sun",2,"015999 145899 267784 5159"],
["verdict","hammer","amber",3,"151759977115 355374 5159"],
["wings","star","sun",5,"083946587699 0723548397 5158"],
["wheel","crest","sun",8,"1858975118 1198592111 455765"],
["seraph","star","sun",6,"0918568799 17537197 095991 355575 5159"],
["crater","hammer","sun",4,"175997735317 5159 1123538391"],
["pillar","spear","sun",3,"1147574181 315971 2373"],
["shrine","feather","sun",8,"05375877955105 185291 354764"],
["wings","crest","amber",6,"081945558699 1735537597 27527187"]
],
"asesino":[
["rush","blade","scarlet",2,"11567899 587699 253423"],
["veil","moon","void",3,"591834118591735953 335977"],
["salvo","blade","amethyst",5,"11595921 31598941 61999971"],
["swarm","fang","poison",5,"16589885512316 265684 375173"],
["veil","prism","amethyst",5,"011635867699 1244677846 356471"],
["scythes","blade","scarlet",2,"195591 935511 3752735737"],
["wheel","blade","poison",2,"09185979662709 915131544291"],
["brand","fang","poison",3,"195191 115999 355575 395772"],
["spire","blade","scarlet",3,"125999 219982 235683 5258"],
["gate","moon","void",3,"5917274251637559 3989985173"],
["cyclone","blade","amethyst",5,"072869994712528774 176534"],
["swarm","prism","poison",3,"0217577912 9135899731 465664"],
["scythes","blade","poison",4,"1157993311 9917335299 175883"],
["veil","fang","void",4,"01577698 225874 435393"],
["hail","blade","poison",6,"093531 375342 698672 991785"],
["eclipse","moon","amethyst",6,"5917362311638759 5586875335 355575"],
["vault","blade","poison",2,"053759978412 216173 285881"],
["plume","fang","poison",4,"061725455574959796 465955 3171"],
["wings","blade","void",2,"115899612559 1379574191"],
["scythes","blade","amethyst",7,"095261 195372 296493 398595 2378"]
],
"nigromante":[
["lance","bone","bone",3,"115899 694568 115546 213222"],
["shards","bone","blood",5,"1719589795716141311717 35456375 5259"],
["roots","bone","bone",3,"151758977561521215 365675 2251"],
["snare","skull","void",5,"17599885511317 365473 195191"],
["spring","fang","blood",3,"5915245184957659 335476 5358"],
["legion","skull","bone",5,"091535596599 1133567381 1738577897"],
["wheel","skull","void",4,"17295989857461311117 435363 3566"],
["brand","skull","void",4,"075997513207 185591 115598"],
["ribbon","fang","poison",3,"0154879991 245772 239956"],
["shrine","bone","bone",3,"115999 195591 155595 5258"],
["swarm","skull","void",4,"115977752311 3375987551 3564"],
["spire","bone","bone",5,"11597111 175391 136587 5159"],
["siphon","fang","void",5,"0918274251638599 355576 5159"],
["infall","skull","void",6,"082759988573411216365788 5376"],
["roots","skull","bone",4,"071839587997 155191 295479"],
["legion","fang","poison",9,"091736557599 16254251638596 315573 5951"],
["legion","bone","bone",3,"1916173558969975534119 214569"],
["siphon","skull","blood",3,"5917251153657597 395181 355567"],
["plume","bone","void",6,"15365976955115 175191 195599"],
["infall","moon","void",3,"9918576351442659829151 3574"]
],
"monje":[
["salvo","fist","sun",5,"1945547599 27426187 365773"],
["cyclone","moon","jade",2,"0527599765231555 253741"],
["lance","palm","jade",3,"265927 145854 335475 235183"],
["lotus","palm","jade",5,"055226591551 955284597551 5159"],
["dragon","fang","magma",4,"17395987957843413215 224567"],
["wheel","palm","sun",6,"0926587999 165281 375173 5159"],
["lotus","star","jade",3,"15375877955115 295179 356573"],
["brand","palm","amber",5,"1527394869798573613115 455573"],
["dragon","horn","jade",6,"051859958473517769 324251 1746"],
["ribbon","palm","jade",5,"115999 215987 335776 5159"],
["collapse","palm","jade",6,"0128587891 155595 336572 5159"],
["storm","fist","jade",4,"093545365873 5789946351 213578"],
["lotus","palm","sun",7,"08153658769598 1524518495 3375"],
["cyclone","feather","jade",6,"081736597898725111 46778334"],
["meteor","fist","sun",4,"1759997553613117 223578 475583"],
["dragon","fist","sun",8,"0519587997854261725315 226485 495773"],
["fork","fist","storm",4,"053758477894 229961 254275"],
["vault","moon","storm",3,"0926579873 119764 366173"],
["quake","palm","jade",3,"031735547792 1433547395 5179"],
["rain","fist","sun",5,"194223 395153 594475 798275 999783"]
]
}

const COLORS := {
	"magma":["#e64a21","#ffcf63"], "steel":["#749dbe","#edfcff"],
	"amber":["#ca7227","#ffe9a8"], "iron":["#ad6954","#ffdb99"],
	"jade":["#18b79f","#b1ffef"], "leaf":["#50b353","#e3ff93"],
	"fire":["#ff5727","#ffeb7f"], "frost":["#2f97ee","#cbffff"],
	"scarlet":["#e72e43","#ffb899"], "storm":["#3276f3","#9fffff"],
	"poison":["#6ac138","#e1fe60"], "sun":["#ffb638","#fffee0"],
	"void":["#8243d8","#ed91ff"], "arcane":["#6560fc","#edcfff"],
	"amethyst":["#b44bcc","#ffb8ee"], "bone":["#71b58c","#fff0ce"],
	"blood":["#b81647","#ff8798"]
}
const ELEMENTS := {"ice":"frost","shock":"storm","fire":"fire","void":"void","poison":"poison","blood":"blood"}
static var _paths := {}

static func _lines(id: String, text: String) -> PackedVector2Array:
	if _paths.has(id): return _paths[id]
	var pairs := PackedVector2Array()
	for sub in text.split(" ",false):
		var last := Vector2.ZERO
		for i in range(0,sub.length()-1,2):
			var pt := (Vector2(sub.unicode_at(i)-48,sub.unicode_at(i+1)-48)-Vector2(5,5))*.22
			if i>0 and pt!=last:
				pairs.append(last)
				pairs.append(pt)
			last=pt
	_paths[id] = pairs
	return pairs

static func compose(plan: Dictionary, direction: Vector3) -> Dictionary:
	var parts: PackedStringArray = plan.id.split("/")
	if parts.size()!=2 or not BOOK.has(parts[0]) or not parts[1].is_valid_int(): return {}
	var index := parts[1].to_int()
	if index<0 or index>=BOOK[parts[0]].size(): return {}
	var row: Array = BOOK[parts[0]][index]
	var palette: Array = COLORS[ELEMENTS.get(plan.element,row[2])]
	direction.y=0
	if direction.length_squared()<.00001: direction=Vector3.FORWARD
	return {"id":plan.id,"family":parts[0],"form":row[0],"figure":row[1],"count":row[3],
		"lines":_lines(plan.id,row[4]),"ink":Color(palette[0]),"light":Color(palette[1]),
		"aim":direction.normalized(),"rune":int(plan.rune.get("index",-1)),"kind":plan.kind}
