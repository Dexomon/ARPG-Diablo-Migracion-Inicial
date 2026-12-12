extends RefCounted
const Collector=preload("res://scripts/presentation_v2/frame_pacing_diagnostics/collector.gd")
const TARGETS=[32,64,128,256]
static func summarize(target:int,info:Dictionary,frame_report:Dictionary,scope:String)->Dictionary:
	if target not in TARGETS or scope not in ["real_population","synthetic_meshes"] or not frame_report.get("sampleCount") is int:return {}
	if not frame_report.get("completed",false) or frame_report.sampleCount<1:return {}
	if scope=="real_population":
		if info.get("rewardEnabled")!=false or info.get("balanced")!=true:return {}
		for k in ["active","dormant","pending","dead","total"]:
			if not info.get(k) is int or info[k]<0:return {}
		if info.active+info.dormant+info.pending+info.dead!=info.total:return {}
	return {"scope":scope,"target":target,"population":info.duplicate(true),"actualExact":scope=="synthetic_meshes" and info.get("meshCount")==target,"intervals":frame_report.duplicate(true),"fpsCertified":false}
