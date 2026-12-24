## THE INTERACTION CONTRACT (2026-12-17): one way for every host to offer the player what [E] does where they stand.
## A candidate is a plain record: {kind, score, prompt, sub, act} (act: Callable(ctx) -> bool), the lowest score wins.
## A Picker holds the host's providers (Callable(ctx) -> a candidate, an Array of them, or {}), asks each, and gives the
## best: its prompt for the HUD (krator/interact_prompt.gd set_prompt) and its act for the key. ctx is what the providers
## share: {viewer (feet or eye, world), fwd_xz, ray_dir, center_col, center_dist, ...} as KInteract.ctx makes it.
## Scene nodes take part as KInteractable children (krator/interact/kinteractable.gd, the group "k_interactable"): the
## provider nodes_provider() offers each within its reach, gated (strength, an item, a lock) and read (a readable).
## The idea is Cogito's interaction components and its player interaction component (MIT, (c) 2023 Phazorknight;
## THIRD_PARTY_NOTICES.md); no code of it is here.
class_name KInteract
extends RefCounted

const GROUP := "k_interactable"


## the context a pick is made in. center_hit: a ray from the screen's middle ({collider, dist}, or {})
static func ctx(viewer: Vector3, ray_dir: Vector3, center_hit: Dictionary = {}, extra: Dictionary = {}) -> Dictionary:
	var f := Vector2(ray_dir.x, ray_dir.z)
	var c := {"viewer": viewer, "ray_dir": ray_dir, "fwd_xz": f.normalized() if f.length_squared() > 1e-4 else Vector2.ZERO,
		"center_col": center_hit.get("collider", null), "center_dist": float(center_hit.get("dist", INF))}
	c.merge(extra, true)
	return c


## a candidate record
static func cand(kind: String, score: float, prompt: String, sub: String, act: Callable, extra: Dictionary = {}) -> Dictionary:
	var c := {"kind": kind, "score": score, "prompt": prompt, "sub": sub, "act": act}
	c.merge(extra, true)
	return c


## the flat distance from the viewer to pos and how squarely the viewer faces it (1 ahead, 0 abeam; 1 when close or with no
## facing): (d, dot)
static func facing(c: Dictionary, pos: Vector3) -> Vector2:
	var v: Vector3 = c["viewer"]
	var to := Vector2(pos.x - v.x, pos.z - v.z)
	var d := to.length()
	var f: Vector2 = c["fwd_xz"]
	var dot := (to / d).dot(f) if (d > 0.25 and f != Vector2.ZERO) else 1.0
	return Vector2(d, dot)


## the score every picker shares: the distance, less `lean` metres for facing it squarely
static func score(d: float, dot: float, lean: float, bias: float = 0.0) -> float:
	return d - lean * maxf(0.0, dot) + bias


## whether the centre ray hit a node carrying `meta` within `reach`: the node, or null
static func ray_meta(c: Dictionary, meta: String, reach: float) -> Node:
	var col: Variant = c.get("center_col")
	if col is Node and is_instance_valid(col) and (col as Node).has_meta(meta) and float(c.get("center_dist", INF)) <= reach:
		return col as Node
	return null


class Picker extends RefCounted:
	var providers: Array = []   # [[name, Callable]]
	var last: Dictionary = {}

	func add(name: String, provider: Callable) -> void:
		providers.append([name, provider])

	## the best candidate, or {}
	func pick(c: Dictionary) -> Dictionary:
		var best: Dictionary = {}
		var best_s := INF
		for p: Array in providers:
			var r: Variant = (p[1] as Callable).call(c)
			var list: Array = r if r is Array else ([r] if r is Dictionary and not (r as Dictionary).is_empty() else [])
			for x_v: Variant in list:
				var x: Dictionary = x_v
				if x.is_empty():
					continue
				var s := float(x.get("score", INF))
				if s < best_s:
					best_s = s
					best = x
		last = best
		return best

	## the best candidate's act; false when there is none or it did nothing
	func interact(c: Dictionary) -> bool:
		var b := pick(c)
		if b.is_empty() or not (b.get("act") is Callable) or not (b["act"] as Callable).is_valid():
			return false
		return bool((b["act"] as Callable).call(c))

	## what the HUD shows: {prompt, sub} ("" when nothing is in reach)
	func prompt(c: Dictionary) -> Dictionary:
		var b := pick(c)
		return {"prompt": str(b.get("prompt", "")), "sub": str(b.get("sub", "")), "kind": str(b.get("kind", ""))}


## the KInteractable nodes in the tree's group within their reach, as candidates
static func nodes_provider(tree: SceneTree) -> Callable:
	return func(c: Dictionary) -> Array:
		var out: Array = []
		if tree == null:
			return out
		for n: Node in tree.get_nodes_in_group(GROUP):
			if n.has_method("candidate") and n.is_inside_tree():
				var x: Dictionary = n.call("candidate", c)
				if not x.is_empty():
					out.append(x)
		return out
