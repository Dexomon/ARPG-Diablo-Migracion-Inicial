extends RefCounted
const PATH="res://assets/edran_v2_integration_asset_manifest/manifest.json"
static func read()->Dictionary:
	var m=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not m is Dictionary or m.get("schema")!="edran-v2-d-integration-1":return {}
	return m
static func validate(m:Dictionary)->Dictionary:
	if m.get("schema")!="edran-v2-d-integration-1" or not m.get("blocks") is Array or m.blocks.size()!=23:return {}
	var seen:Dictionary={}
	var previous=m.get("start")
	var missing:Array[String]=[]
	var external:Array[String]=[]
	var bytes:=0
	for b in m.blocks:
		if b.get("base")!=previous or not b.get("files") is Array:return {}
		previous=b.head
		for f in b.files:
			if not f.get("path") is String or f.path.contains("..") or f.path.begins_with("/") or seen.has(f.path):return {}
			seen[f.path]=true
			bytes+=int(f.size)
			if not FileAccess.file_exists("res://"+f.path):missing.append(f.path)
		for r in b.references:
			if not FileAccess.file_exists("res://"+r.path) and not r.path in external:external.append(r.path)
	if previous!=m.head or seen.size()!=int(m.verifiedFiles) or bytes!=int(m.verifiedBytes):return {}
	return {"verifiedManifest":true,"files":seen.size(),"declaredBytes":bytes,"missingFiles":missing,"missingReferences":external,"engineTestsCertified":false,"activation":"none"}
