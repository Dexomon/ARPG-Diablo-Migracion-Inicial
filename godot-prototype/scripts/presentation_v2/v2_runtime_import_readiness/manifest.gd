extends RefCounted
const MANIFEST="res://assets/edran_v2_runtime_import_readiness/manifest.json"
static func read()->Dictionary:
	var m=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	return m if m is Dictionary and m.get("schema")=="edran-d-runtime-readiness-1" else {}
static func inspect(m:Dictionary)->Dictionary:
	if m.get("schema")!="edran-d-runtime-readiness-1" or not m.get("blocks") is Array or m.blocks.size()!=11 or not m.get("chain") is Array or m.chain.size()!=12:return {}
	var last=m.get("start")
	for c in m.chain:
		if c.get("base")!=last:return {}
		last=c.get("head")
	if last!=m.get("head"):return {}
	var seen:Dictionary={}
	var missing:Array[String]=[]
	var deps:Array[String]=[]
	var size:=0
	for b in m.blocks:
		for f in b.files:
			if not f.get("path") is String or f.path.begins_with("/") or f.path.contains("..") or seen.has(f.path):return {}
			seen[f.path]=true
			size+=int(f.size)
			if not FileAccess.file_exists("res://"+f.path):missing.append(f.path)
		for ref in b.refs:
			if not FileAccess.file_exists("res://"+ref.path) and not ref.path in deps:deps.append(ref.path)
	if seen.size()!=int(m.files) or size!=int(m.bytes):return {}
	return {"manifestValid":true,"files":seen.size(),"declaredBytes":size,"missingOwn":missing,"missingLiteralDependencies":deps,"engineCertified":false,"activate":false}
