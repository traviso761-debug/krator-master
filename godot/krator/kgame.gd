extends RefCounted
## A game: New Game and Load Game (the owner, 2026-12-04). New Game opens the character creator with its Pick Origin
## panel; Begin there makes the game's record and opens its place (the origin's scene). The record is the save:
## user://saves/<slot>.json, one file a game, written at the start and again on a save (F5 in the game).
##
##   KGame.current                          the game being played ({} for a page opened from the gallery)
##   KGame.creating                         the creator was opened by New Game (its Pick Origin panel and Begin)
##   KGame.new_game(preset, origin_id)      the record of a new game (the preset in the origin's clothes and stats)
##   KGame.write(rec) / read(slot)          the save written / read back ({} if none or not a game's)
##   KGame.list_saves()                     [{slot, name, origin, saved, label}], the newest first
##   KGame.begin(tree, rec)                 the game made current and its place opened
##   KGame.entry_of(rec)                    the gallery entry its place is opened by
## The record: {kind "krator_game", version, slot, name, origin, preset, inventory ({} until the place first makes the
## player: then the origin's kit), meta (the member's: a waterskin's draughts), location {scene, station, label, pos?, yaw?},
## world_s (the clock, once saved in play), objectives [{id, text, done}], created, saved}

const KOrigins := preload("res://krator/korigins.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const VERSION := 1

static var current: Dictionary = {}
static var creating := false
static var save_dir := "user://saves"


static func new_game(preset: Dictionary, origin_id: String) -> Dictionary:
	var o := KOrigins.get_origin(origin_id)
	if o.is_empty():
		return {}
	var p := PlayerAvatar.sanitize_preset(KOrigins.apply_to_preset(preset, origin_id))
	var now := int(Time.get_unix_time_from_system())
	var slot := "%s_%d" % [str(p.get("name", "wayfarer")).to_lower().validate_filename().replace(" ", "_"), now]
	# the game's character is its own (its portrait, drawn in the origin's clothes, is its own: krator/kportrait.gd)
	p["id"] = "game_" + slot
	var obj: Dictionary = o.get("objective", {})
	return {
		"kind": "krator_game",
		"version": VERSION,
		"slot": slot,
		"name": str(p.get("name", "Wayfarer")),
		"origin": origin_id,
		"preset": p,
		"inventory": {},
		"meta": (o.get("meta", {}) as Dictionary).duplicate(),
		"location": (o.get("location", {}) as Dictionary).duplicate(),
		"world_s": null,
		"objectives": [] if obj.is_empty() else [{"id": str(obj.get("id", "")), "text": str(obj.get("text", "")), "done": false}],
		"intro": str(o.get("text", "")),
		"created": now,
		"saved": now,
	}


static func _path(slot: String) -> String:
	return "%s/%s.json" % [save_dir, slot]


static func write(rec: Dictionary) -> bool:
	if str(rec.get("kind", "")) != "krator_game" or str(rec.get("slot", "")) == "":
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(save_dir) if save_dir.contains("://") else save_dir)
	rec["saved"] = int(Time.get_unix_time_from_system())
	var f := FileAccess.open(_path(str(rec["slot"])), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(rec, "\t"))
	f.close()
	return true


static func read(slot: String) -> Dictionary:
	var p := _path(slot)
	if not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not (d is Dictionary) or str((d as Dictionary).get("kind", "")) != "krator_game":
		return {}
	return d


static func list_saves() -> Array:
	var out: Array = []
	var dir := DirAccess.open(save_dir)
	if dir == null:
		return out
	for fn: String in dir.get_files():
		if not fn.ends_with(".json"):
			continue
		var rec := read(fn.get_basename())
		if rec.is_empty():
			continue
		var o := KOrigins.get_origin(str(rec.get("origin", "")))
		var saved := int(rec.get("saved", 0))
		out.append({"slot": fn.get_basename(), "name": str(rec.get("name", "")), "origin": str(o.get("name", rec.get("origin", ""))),
			"saved": saved, "label": "%s — %s — %s" % [str(rec.get("name", "")), str(o.get("name", "")), Time.get_datetime_string_from_unix_time(saved, true)]})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["saved"]) > int(b["saved"]))
	return out


static func delete(slot: String) -> void:
	if FileAccess.file_exists(_path(slot)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_path(slot)) if save_dir.contains("://") else _path(slot))


static func entry_of(rec: Dictionary) -> Dictionary:
	var loc: Dictionary = rec.get("location", {})
	var e := {"id": "game:" + str(rec.get("slot", "")), "name": "%s — %s" % [str(rec.get("name", "")), str(loc.get("label", ""))],
		"scene": str(loc.get("scene", "res://main.tscn"))}
	if loc.get("args") is Array:
		e["args"] = (loc["args"] as Array).duplicate()          # (the open Xanadu's --drawn)
	return e


## the game made current, its character the active one (who the place walks), and its place opened
static func begin(tree: SceneTree, rec: Dictionary) -> int:
	if rec.is_empty() or tree == null:
		return ERR_INVALID_PARAMETER
	current = rec
	creating = false
	PlayerAvatar.upsert_preset(rec.get("preset", {}) as Dictionary, true)
	var err := KratorGalleryNav.open_entry(tree, entry_of(rec))
	KratorGalleryNav.opened_from_home = true
	return err


## the game a scene opens into: the current one when the scene was opened as a game's place (its entry "game:<slot>"),
## or the save named by --game=<slot> (a shot, a test); {} for a page opened from the gallery
static func for_scene() -> Dictionary:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--game="):
			current = read(a.get_slice("=", 1))
			return current
	if not current.is_empty() and str(KratorGalleryNav.pending_entry.get("id", "")).begins_with("game:"):
		return current
	return {}


## the place's station from the current game (a scene's --at=<station> otherwise)
static func station_or(fallback: String) -> String:
	var st := str((current.get("location", {}) as Dictionary).get("station", ""))
	return st if st != "" else fallback
