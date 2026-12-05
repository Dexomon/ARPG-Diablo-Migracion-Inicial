extends SceneTree
const B = preload("../../scripts/atlas_boundary_core/boundary.gd")
var errors:=0
func ck(ok:bool)->void:
	if not ok:errors+=1
func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1:quit(2);return
	var f:=FileAccess.open(args[0],FileAccess.READ)
	if not f:quit(2);return
	var count:=0
	while f.get_position()<f.get_length():
		var row:Dictionary=JSON.parse_string(f.get_line())
		var result:=B.normalize_candidate({"op":row.op,"args":row.args})
		ck(not result.allowed);count+=1
	var a:={"characterId":"p","cls":"guerrero","earned":[]}
	var result:=B.normalize_candidate({"op":"empty","args":["guerrero",a]})
	ck(result.allowed)
	var raw:String=B.Atlas.pilot().serialize(result.canonical,a)
	ck(B.normalize_candidate({"op":"deserialize","args":[raw,a,0]}).canonical==result.canonical)
	for i in 121:
		var invalid:Variant=[null,false,0,[],{},INF,-1][i%7]
		ck(not B.normalize_candidate({"op":"deserialize","args":[raw,a,invalid] if i%7!=2 else [invalid,a]}).allowed)
	var over:Array=[]
	over.resize(121);over.fill("x");a.jewels=over
	ck(not B.normalize_candidate({"op":"empty","args":["guerrero",a]}).allowed)
	ck(count==8)
	print("8 probes, 121 invalid inputs; errors=",errors);quit(int(errors!=0))
