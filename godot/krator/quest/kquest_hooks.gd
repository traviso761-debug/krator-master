class_name KQuestHooks
extends RefCounted
## Quest hooks (core/quest, KQUEST): the premises a place offers the player, read from the repo's
## core/quest/hooks/<site>.json (outside res://, so by the globalized project path and "..").
## A hook's giver and steps name plan references ({lot}, {deck}, {camp}, {body}, {house}, {farm}, {lift}, {cavern}, {xyz});
## the site supplies the resolver that turns one into a position, since only it knows its plan.
## Nothing English goes into the world: a giver is a bare Marker3D, its title kept as metadata for the HUD.


## The repo's core/quest/hooks folder.
static func hooks_dir() -> String:
	return ProjectSettings.globalize_path("res://").path_join("../core/quest/hooks").simplify_path()


## Every hook for a site (an empty Array when the file is missing or unreadable).
static func load_site(site: String) -> Array:
	var p := hooks_dir().path_join(site + ".json")
	if not FileAccess.file_exists(p):
		push_warning("KQuestHooks: no hooks file " + p)
		return []
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not (data is Array):
		push_warning("KQuestHooks: " + p + " is not a JSON array")
		return []
	return data as Array


## A reference's position: resolver.call(at) -> Vector3 or null. An xyz reference resolves without the site.
static func resolve(at: Variant, resolver: Callable) -> Variant:
	if not (at is Dictionary):
		return null
	var d := at as Dictionary
	if d.has("xyz"):
		var a: Array = d["xyz"] as Array
		return Vector3(float(a[0]), float(a[1]), float(a[2])) if a.size() == 3 else null
	if not resolver.is_valid():
		return null
	var v: Variant = resolver.call(d)
	return v if v is Vector3 else null


## One Marker3D per hook's giver under parent, named QuestHook_<id>, with metadata quest_id, quest_title,
## quest_kind and quest_site. Returns how many were placed (a giver that does not resolve is skipped, warned).
static func place_markers(parent: Node3D, hooks: Array, resolver: Callable) -> int:
	var n := 0
	for h: Variant in hooks:
		if not (h is Dictionary):
			continue
		var hd := h as Dictionary
		var giver: Dictionary = hd.get("giver", {}) as Dictionary
		var pos: Variant = resolve(giver.get("at", null), resolver)
		if pos == null:
			push_warning("KQuestHooks: giver of %s does not resolve" % str(hd.get("id", "?")))
			continue
		var m := Marker3D.new()
		m.name = "QuestHook_" + str(hd.get("id", "")).replace("-", "_")
		m.position = pos as Vector3
		m.gizmo_extents = 0.5
		m.set_meta("quest_id", str(hd.get("id", "")))
		m.set_meta("quest_title", str(hd.get("title", "")))
		m.set_meta("quest_kind", str(hd.get("kind", "")))
		m.set_meta("quest_site", str(hd.get("site", "")))
		m.add_to_group("quest_hooks")
		parent.add_child(m)
		n += 1
	return n
