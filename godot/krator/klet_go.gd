extends Node
## KLETGO (2026-12-25): a big node let go over frames. queue_free() on a drawn town frees every part of it in one frame (Erehwon
## City: tens of thousands). This frees them from the last leaf back, `budget_ms` of a frame's main thread at a time, and
## itself when the node is gone. Take it by path: `const KLetGo := preload("res://krator/klet_go.gd")`, then
## `KLetGo.start(node)` in place of `node.queue_free()`. It sits beside the node, under the same parent: if the parent is
## freed first, both go with it.
##
## A node with a script is freed whole, its children with it (its code may count on them), but for bodies whose children are
## bodies of their own (xanadu/xa_shape_body.gd split into cells).

const BUDGET_MS := 5.0
const BIG := 8                       # a carried array or dictionary of more than this is let go entry by entry

var target: Node = null
var budget_ms := BUDGET_MS
var report: Dictionary = {}          # filled in as it goes: parts, frames, max_ms (the longest frame's share), worst (its part)
var _stack: Array = []               # [node, its children, how many of them are left]
var _bag: Array = []                 # what the node now being freed carried: entries held here, let go one at a time


static func start(nd: Node, rep: Dictionary = {}, budget := BUDGET_MS) -> Node:
	var me: Node = (load("res://krator/klet_go.gd") as GDScript).new()
	me.name = "LetGo"
	me.set("target", nd)
	me.set("report", rep)
	me.set("budget_ms", budget)
	me.process_mode = Node.PROCESS_MODE_ALWAYS
	rep.merge({"parts": 0, "frames": 0, "max_ms": 0.0, "worst_ms": 0.0, "worst": ""}, true)
	nd.get_parent().add_child(me)
	return me


func _process(_dt: float) -> void:
	step(budget_ms)


## parts freed until `ms` of this frame is spent (< 0: all of them)
func step(ms: float) -> void:
	var t0 := Time.get_ticks_usec()
	report["frames"] = int(report["frames"]) + 1
	if is_instance_valid(target) and _stack.is_empty():
		_stack.append(_frame_of(target))
	while not _stack.is_empty() or not _bag.is_empty():
		if not _bag.is_empty():
			_empty_one()
			if ms >= 0.0 and Time.get_ticks_usec() - t0 > int(ms * 1000.0):
				break
			continue
		var top: Array = _stack[-1]
		var left := int(top[2])
		if left > 0:
			top[2] = left - 1
			var c: Variant = (top[1] as Array)[left - 1]
			if is_instance_valid(c):
				_stack.append(_frame_of(c as Node))
			continue
		var n: Node = top[0] if is_instance_valid(top[0]) else null
		if n == null:
			_stack.pop_back()
		else:
			var u := Time.get_ticks_usec()
			var what := str(n.name)
			var metas := n.get_meta_list()
			if n.get_script() == null and not metas.is_empty():
				# what a node carries (a town's lighting and door rigs, its report) can cost more than the node: one at a time
				what += "." + metas[-1]
				_bag.append(n.get_meta(metas[-1]))
				n.remove_meta(metas[-1])
			else:
				_stack.pop_back()
				n.free()
				report["parts"] = int(report["parts"]) + 1
			var d := (Time.get_ticks_usec() - u) / 1000.0
			if d > float(report["worst_ms"]):
				report["worst_ms"] = d
				report["worst"] = what
		if ms >= 0.0 and Time.get_ticks_usec() - t0 > int(ms * 1000.0):
			break
	report["max_ms"] = maxf(float(report["max_ms"]), (Time.get_ticks_usec() - t0) / 1000.0)
	if _stack.is_empty() and _bag.is_empty():
		queue_free()


## one carried thing let go. A big container's entries go in the bag in its place: a shallow copy, since others may hold the
## container itself (a kit's cached data) and it must not be emptied under them
func _empty_one() -> void:
	var v: Variant = _bag.pop_back()
	if v is Array and (v as Array).size() > BIG:
		_bag.append_array(v as Array)
	elif v is Dictionary and (v as Dictionary).size() > BIG:
		_bag.append_array((v as Dictionary).values())


func _frame_of(n: Node) -> Array:
	var open := n.get_script() == null or n.has_method("split")
	var ch: Array = n.get_children() if open and n.get_child_count() > 0 else []
	return [n, ch, ch.size()]
