extends "res://sanctum/sn_touch.gd"
## QIBLAI CONCESSION INTERFACE ([E] Use, [Alt] Reveal, [Ctrl] Goods, [I] Bag, [P] Organizations).

const QcWords := preload("res://qiblai_concession/qc_words.gd")
const QcWares := preload("res://qiblai_concession/qc_wares.gd")


func _init() -> void:
	words = QcWords
	wares = QcWares


func look_at_own(id: String) -> bool:
	if id == "qc_dip_rod":
		rd.call("observe", "Saffron Dip-Gauge Rod (HM-03)",
			"Calibrated to verify the History Monks' 1/8th share (5 t/yr) of Qiblai's 10% LC-06 municipal oil tithe.")
		return true
	if id == "qc_bore47_query":
		var solved := bool((host.get("flags") as Dictionary).get("burst_box_inspected", false))
		rd.call("observe", "Longsong's Query on Borehole #47",
			"Case closed — and unsettling: Core #47 grew from 311 g to 315 g and burst its soldered brass box from the inside." if solved else
			"Abbot Bede asks you to trace the anomalous stone pulled from Borehole #47 at 150 metres.")
		return true
	return super.look_at_own(id)


func _people(c: Dictionary) -> Array:
	var out: Array = []
	var fk: Node = host.get("folk")
	if fk == null:
		return out
	var st: Dictionary = fk.get("_st")
	for id: String in st:
		var s: Dictionary = st[id]
		var at: Vector3 = s["at"]
		if not bool(s.get("on", false)) or at.distance_to(c["viewer"]) > TALK_M:
			continue
		var p_root: Node3D = fk.call("figure_root", id)
		if p_root == null or not is_instance_valid(p_root):
			continue
		var cit: Dictionary = (host.get("sim") as Node).call("_cit", id)
		out.append({
			"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 1.28, 0),
			"name": str(((host.get("sim") as Node).call("describe", cit) as Array)[0]),
			"far": TALK_M + 3.0,
			"shapes": [p_root],
		})
	return out
