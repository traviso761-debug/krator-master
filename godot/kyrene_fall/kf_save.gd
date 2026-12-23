extends RefCounted
## What is kept of Kyrene's fall between sessions: what is carried, every side searched and what was left there, the doors opened, what is broken, where one stands, the hour.
## Opened by itself the scene keeps its own file (PATH), written as things happen: on taking or leaving something, on a door, each minute on foot, on the way out.
## Opened as a game's place (krator/kgame.gd) all this goes in the game's record, under "kyrene", with the inventory and the place where every game keeps them;
## a game is written only on F5, as everywhere else. A script run (a test, a shot) touches no file unless it names its own in `path`.

const KGame := preload("res://krator/kgame.gd")
const KOrigins := preload("res://krator/korigins.gd")
const SCENE := "res://kyrene_fall/kf_sites.tscn"
const PATH := "user://kyrene_fall.json"
const VERSION := 1
const EVERY := 60.0                         # seconds on foot between savings

static var path := PATH

var h: Node3D                               # kf_sites
var on := false                             # is anything kept at all
var game := {}                              # the game this is a place of, or {}
var rec := {}                               # as it was read, and as it was last written
var why := ""                               # why nothing is kept, to tell the player
var _t := 1.0                               # the first soon, so that there is somewhere to go back to


func _init(host: Node3D) -> void:
	h = host


## read what there is
func open() -> void:
	on = h.get_tree().get_script() == null or path != PATH
	if not on:
		return
	game = KGame.for_scene()
	rec = _of_game() if not game.is_empty() else _read()
	if int(rec.get("version", VERSION)) > VERSION:
		on = false
		rec = {}
		why = "What is kept was written by a newer version. It is left as it is, and nothing is saved."


func _of_game() -> Dictionary:
	KOrigins.ensure_items()
	var d: Dictionary = game.get("kyrene", {}) if game.get("kyrene") is Dictionary else {}
	return d.duplicate(true)


func _read() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if d is Dictionary and d.get("kind", "") == "kyrene_fall":
		return d
	DirAccess.rename_absolute(_abs(path), _abs(path + ".bad"))                  # not ours to write over
	push_warning("Kyrene: %s could not be read; it is now %s.bad" % [path, path])
	return {}


## begin again: what was kept is put by, not thrown away
static func put_by() -> void:
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(_abs(path), _abs(path + ".old"))


static func _abs(p: String) -> String:
	return ProjectSettings.globalize_path(p)


func site() -> String:
	return str(rec.get("site", ""))


## what the searcher had, and what they had done, given back
func restore(salvage: RefCounted, hurt: CanvasLayer) -> void:
	hurt.from_dict(rec.get("body", {}))
	var inv: Variant = game.get("inventory", {}) if not game.is_empty() else rec.get("inv", {})
	if inv is Dictionary and not inv.is_empty():
		salvage.from_dict({"inv": inv, "sides": rec.get("sides", {})})
	else:
		salvage.from_dict({"inv": salvage.get_script().new().inv.to_dict(), "sides": rec.get("sides", {})})
		if not game.is_empty():
			KOrigins.fill_inventory(salvage.inv, str(game.get("origin", "")))


## the doors opened before stand open, and any opened since are shut again
func doors() -> void:
	if h._core == null:
		return
	if rec.get("open", []).has(h._core.lock.id):
		h._core.open()
	elif not h._core.lock.locked:
		h._core.shut()


## what there is to keep now; {} if nobody has been on foot, or lived
func state() -> Dictionary:
	if h._foot == null or h._foot.hurt.dead:
		return {}
	var s: Dictionary = h._foot.scavenge.salvage.to_dict()
	var p: Vector3 = h._foot.stood
	var gone: Array = rec.get("open", []).duplicate()
	if h._core != null and not h._core.lock.locked and not gone.has(h._core.lock.id):
		gone.append(h._core.lock.id)
	return {"kind": "kyrene_fall", "version": VERSION, "site": h.site, "pos": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)],
		"yaw": snappedf(h._foot.yaw, 0.001), "pitch": snappedf(h._foot.pitch, 0.001), "open": gone, "inv": s.inv, "sides": s.sides, "body": h._foot.hurt.to_dict(),
		"hour": h._darling.people.hour if h._darling != null else rec.get("hour", null)}


## write it: true if it is safely down
func save() -> bool:
	var d := state() if on else {}
	if d.is_empty():
		return false
	_t = EVERY
	rec = d
	if game.is_empty():
		return _write(d)
	var part := d.duplicate()
	game["inventory"] = d.inv
	part.erase("inv")
	game["kyrene"] = part
	game["location"] = {"scene": SCENE, "station": h.site, "label": "Kyrene's fall", "pos": d.pos, "yaw": d.yaw}
	if d.hour != null:
		game["hour"] = d.hour
	KGame.current = game
	return KGame.write(game)


## whole or not at all: written beside, then put in its place
static func _write(d: Dictionary) -> bool:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	var good := f.store_string(JSON.stringify(d, "\t"))
	f.close()
	return good and DirAccess.rename_absolute(_abs(path + ".tmp"), _abs(path)) == OK


## something was done that should last
func keep() -> void:
	if game.is_empty():
		save()


## each frame on foot
func step(dt: float) -> void:
	_t -= dt
	if _t <= 0.0:
		_t = EVERY
		keep()
