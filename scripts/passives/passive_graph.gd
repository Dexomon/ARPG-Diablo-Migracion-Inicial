extends RefCounted

const P := preload("passive_progress.gd")
const KINDS := ["menor","notable","especialización","engarce","maestría","clave","raíz"]
const MAX_NODES := 4096
const MAX_EDGES := 32768
var _nodes := {}
var _adj := {}
var _roots := {}
var _id := ""
var _hash := ""

func _build(def: Dictionary) -> bool:
	if not P.text(def.get("id")) or not def.get("nodes") is Array or not def.get("edges") is Array: return false
	if def.nodes.size()>MAX_NODES or def.edges.size()>MAX_EDGES: return false
	_id=def.id
	for src in def.nodes:
		if not src is Dictionary or not P.text(src.get("id")) or _nodes.has(src.id): return false
		if not P.text(src.get("label")) or not P.text(src.get("discipline")) or src.get("kind") not in KINDS: return false
		if not P.natural(src.get("region")) or src.region<1 or src.region>28 or not P.natural(src.get("cost")): return false
		var n := {"id":src.id,"region":int(src.region),"cost":int(src.cost),"kind":src.kind,"discipline":src.discipline,"label":src.label}
		if src.has("root"):
			if src.root not in P.CLASSES or _roots.has(src.root) or n.kind!="raíz" or n.cost!=0: return false
			n.root=src.root
			_roots[src.root]=n.id
		elif n.kind=="raíz" or n.cost==0: return false
		for k in ["options","requirements"]:
			n[k]=P.ordered(src.get(k,[]) if src.get(k)!=null else [])
			if n[k]==null: return false
		if n.kind=="maestría":
			if n.options.size()<2 or n.requirements.size()!=2: return false
		elif not n.options.is_empty() or not n.requirements.is_empty(): return false
		_nodes[n.id]=n
		_adj[n.id]=[]
	if _roots.size()!=7: return false
	for n in _nodes.values():
		for key in n.requirements:
			var req: Dictionary=_nodes.get(key,{})
			if req.get("kind")!="notable" or req.region!=n.region: return false
	for edge in def.edges:
		if not edge is Array or edge.size()!=2: return false
		var a: Variant=edge[0]
		var b: Variant=edge[1]
		if not _adj.has(a) or not _adj.has(b) or a==b or b in _adj[a]: return false
		_adj[a].append(b)
		_adj[b].append(a)
	for key in _adj: _adj[key].sort_custom(P.before)
	for root in _roots.values():
		if _reachable(root,_nodes)!=_nodes.size()-6: return false
	var rules := []
	for key in P.ordered(_nodes.keys()):
		var n: Dictionary=_nodes[key]
		rules.append([key,n.region,n.cost,n.get("root"),n.kind,n.options,n.requirements,_adj[key]])
	_hash=JSON.stringify(rules,"",false).sha256_text()
	return true

func _reachable(root: String,allowed: Dictionary) -> int:
	var queue := [root]
	var seen := {root:true}
	var i := 0
	while i<queue.size():
		for k in _adj[queue[i]]:
			if allowed.has(k) and not seen.has(k) and not _nodes[k].has("root"):
				seen[k]=true
				queue.append(k)
		i+=1
	return queue.size()

func snapshot() -> Dictionary:
	var nodes := []
	var edges := []
	var groups := {}
	for key in P.ordered(_nodes.keys()):
		var n: Dictionary=_nodes[key]
		nodes.append(n.duplicate(true))
		if not groups.has(n.region): groups[n.region]=[]
		groups[n.region].append(key)
		for other in _adj[key]:
			if P.before(key,other): edges.append([key,other])
	var regions := []
	for i in range(1,29):
		if groups.has(i): regions.append({"id":i,"nodeIds":groups[i]})
	return {"nodes":nodes,"edges":edges,"regions":regions,"roots":_roots.duplicate()}

static func _before(a: Dictionary,b: Dictionary) -> bool:
	if a.cost!=b.cost: return a.cost<b.cost
	if a.keys_used!=b.keys_used: return a.keys_used<b.keys_used
	return P.before(a.id,b.id)

static func _push(heap: Array,step: Dictionary) -> void:
	var i := heap.size()
	heap.append(step)
	while i>0:
		var parent := (i-1)>>1
		if not _before(step,heap[parent]): break
		heap[i]=heap[parent]
		i=parent
	heap[i]=step

static func _pop(heap: Array) -> Dictionary:
	var first: Dictionary=heap[0]
	var last: Dictionary=heap.pop_back()
	if heap.is_empty(): return first
	var i := 0
	while 2*i+1<heap.size():
		var child := 2*i+1
		if child+1<heap.size() and _before(heap[child+1],heap[child]): child+=1
		if not _before(heap[child],last): break
		heap[i]=heap[child]
		i=child
	heap[i]=last
	return first

func _route(start: String,target: String,selected: Dictionary,key_slots: int) -> Dictionary:
	var heap := [{"id":start,"cost":0,"keys_used":0,"prior":null}]
	var best := [{},{},{},{}]
	best[0][start]=0
	while not heap.is_empty():
		var step := _pop(heap)
		if best[step.keys_used][step.id]!=step.cost: continue
		if step.id==target:
			var path := []
			var cost: int=step.cost
			while step.prior!=null:
				if not selected.has(step.id): path.append(step.id)
				step=step.prior
			path.reverse()
			return {"cost":cost,"path":path}
		for key in _adj[step.id]:
			var n: Dictionary=_nodes[key]
			if n.has("root"): continue
			var buy := not selected.has(key)
			var keys_used: int=step.keys_used+int(buy and n.kind=="clave")
			var cost: int=step.cost+(n.cost if buy else 0)
			if keys_used>key_slots or cost>P.MAX_SAFE or cost>=best[keys_used].get(key,P.MAX_SAFE+1): continue
			best[keys_used][key]=cost
			_push(heap,{"id":key,"keys_used":keys_used,"cost":cost,"prior":step})
	return {}
