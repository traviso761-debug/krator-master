## THE BUILD CACHE (2026-12-17, Xanadu's load time): what a scene builds the same way every launch (a library's prototypes, a
## ground's fields) is written to disk once and read back the next time, keyed by everything it was built from:
##   - the project's script and shader text (every .gd, .gdshader and .gdshaderinc under res://, hashed through KratorCook's
##     stat index, so an unchanged file costs no read): a change to any script rebuilds every entry. Coarse on purpose: the
##     builders reach many scripts through load() at run time, and a stale entry draws the wrong world, a missed hit costs
##     one slow launch;
##   - the caller's own inputs (data files by their MD5, the environment's switches, a seed, a version), passed to key();
##   - the engine's version and VERSION below.
## A cache, not a build step: nothing in the repository is written, an entry missing, unreadable or keyed otherwise is built
## again, and only the newest entry of a name is kept.
##
## Where: user://krator-build-cache, or KRATOR_BUILD_CACHE_DIR. When: KRATOR_XA_CACHE=1 or =0; unset, on wherever a window is
## drawn and off headless (as krator/cook.gd: a test reads what it builds and writes nothing outside its folder).
## Thread-safe: the script hash is made once under a mutex; save() writes to a temporary name and renames it.
extends RefCounted

const VERSION := 1
const MEMO_KEEP := 3
const SRC_EXT := ["gd", "gdshader", "gdshaderinc"]
const SKIP_DIRS := [".godot", "data", "addons", ".import"]

## a nested object's variables that are its timings and counters, not its state
const NESTED_SKIP := ["stats", "metrics"]

static var on := -1
static var _dir := ""
static var _src_hash := ""
static var _class_paths: Dictionary = {}
static var _dep_cache: Dictionary = {}
static var _closure_cache: Dictionary = {}
static var _rx_res: RegEx = null
static var _rx_rel: RegEx = null
static var _rx_inc: RegEx = null
static var _rx_id: RegEx = null
static var _mx := Mutex.new()
static var stats := {"hit": 0, "miss": 0, "saved": 0, "load_ms": 0, "save_ms": 0, "src_ms": 0, "closure_ms": 0}


static func enabled() -> bool:
	if on < 0:
		var e := OS.get_environment("KRATOR_XA_CACHE")
		on = (1 if e != "0" else 0) if e != "" else (0 if DisplayServer.get_name() == "headless" else 1)
	return on == 1


static func root() -> String:
	if _dir == "":
		var e := OS.get_environment("KRATOR_BUILD_CACHE_DIR")
		_dir = e if e != "" else "user://krator-build-cache"
	return _dir


## the project's script and shader text as one hash (made once a process)
static func source_hash() -> String:
	_mx.lock()
	if _src_hash == "":
		var t0 := Time.get_ticks_msec()
		var files: PackedStringArray = []
		_walk("res://", files)
		files.sort()
		var ctx := HashingContext.new()
		ctx.start(HashingContext.HASH_MD5)
		for f: String in files:
			ctx.update((f + "=" + KratorCook.file_md5(f) + ";").to_utf8_buffer())
		_src_hash = ctx.finish().hex_encode()
		stats["src_ms"] = Time.get_ticks_msec() - t0
		stats["src_files"] = files.size()
		KratorCook.flush()
	var h := _src_hash
	_mx.unlock()
	return h


static func _ensure_class_map_locked() -> void:
	if not _class_paths.is_empty():
		return
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		var cn := str(entry.get("class", ""))
		var cp := str(entry.get("path", ""))
		if cn != "" and cp.begins_with("res://"):
			_class_paths[cn] = cp
	var all_src: PackedStringArray = []
	_walk("res://", all_src)
	var rx_cn := RegEx.new()
	rx_cn.compile("(?m)^\\s*class_name\\s+([A-Za-z_][A-Za-z0-9_]*)")
	for fp: String in all_src:
		if fp.ends_with(".gd"):
			var m_cn := rx_cn.search(FileAccess.get_file_as_string(fp))
			if m_cn != null and not _class_paths.has(m_cn.get_string(1)):
				_class_paths[m_cn.get_string(1)] = fp
	_rx_res = RegEx.new()
	_rx_res.compile("[\"'](res://[^\"']+\\.(?:gd|gdshader|gdshaderinc))[\"']")
	_rx_rel = RegEx.new()
	_rx_rel.compile("[\"']([^\"'/][^\"']*\\.(?:gd|gdshader|gdshaderinc))[\"']")
	_rx_inc = RegEx.new()
	_rx_inc.compile("#include\\s+\"([^\"]+\\.gdshaderinc)\"")
	_rx_id = RegEx.new()
	_rx_id.compile("\\b([A-Za-z_][A-Za-z0-9_]*)\\b")


static func _strip_comments(text: String) -> String:
	var out := PackedStringArray()
	for line: String in text.split("\n"):
		var s := line.strip_edges(true, false)
		if s.begins_with("#"):
			continue
		var in_q := ""
		var i := 0
		var n := line.length()
		var clean := ""
		while i < n:
			var ch := line.substr(i, 1)
			if in_q != "":
				clean += ch
				if ch == "\\" and i + 1 < n:
					clean += line.substr(i + 1, 1)
					i += 2
					continue
				if ch == in_q:
					in_q = ""
			else:
				if ch == "\"" or ch == "'":
					in_q = ch
					clean += ch
				elif ch == "#":
					break
				else:
					clean += ch
			i += 1
		out.append(clean)
	return "\n".join(out)


static func _direct_deps_locked(path: String) -> PackedStringArray:
	if _dep_cache.has(path):
		return _dep_cache[path] as PackedStringArray
	var out: PackedStringArray = []
	if not path.begins_with("res://") or not FileAccess.file_exists(path):
		_dep_cache[path] = out
		return out
	var raw := FileAccess.get_file_as_string(path)
	var seen := {}
	var base_dir := path.get_base_dir()
	if path.ends_with(".gdshader") or path.ends_with(".gdshaderinc"):
		for m: RegExMatch in _rx_inc.search_all(raw):
			var inc := m.get_string(1)
			var resolved := inc if inc.begins_with("res://") else base_dir.path_join(inc).simplify_path()
			if not seen.has(resolved) and FileAccess.file_exists(resolved):
				seen[resolved] = true
				out.append(resolved)
	var code := _strip_comments(raw)
	for m2: RegExMatch in _rx_res.search_all(code):
		var dep := m2.get_string(1)
		if not seen.has(dep) and FileAccess.file_exists(dep):
			seen[dep] = true
			out.append(dep)
	for mr: RegExMatch in _rx_rel.search_all(code):
		var rdep := base_dir.path_join(mr.get_string(1)).simplify_path()
		if not seen.has(rdep) and FileAccess.file_exists(rdep):
			seen[rdep] = true
			out.append(rdep)
	if path.ends_with(".gd"):
		for m3: RegExMatch in _rx_id.search_all(code):
			var w := m3.get_string(1)
			if _class_paths.has(w):
				var cp := str(_class_paths[w])
				if not seen.has(cp) and FileAccess.file_exists(cp):
					seen[cp] = true
					out.append(cp)
	_dep_cache[path] = out
	return out


## Transitive script and shader closure reachable from `roots` (plus kbuild_cache.gd and cook.gd).
## Used so editing an unrelated script (e.g. a UI, character, or city script) never invalidates
## terrain, river, Twins, Oidong, or flora cache entries.
static func closure_files(roots: Array) -> PackedStringArray:
	_mx.lock()
	_ensure_class_map_locked()
	var seen := {}
	var stack: Array[String] = ["res://krator/kbuild_cache.gd", "res://krator/cook.gd"]
	for r_v: Variant in roots:
		var rp := str(r_v)
		if rp != "" and rp.begins_with("res://"):
			stack.append(rp)
	while not stack.is_empty():
		var cur: String = stack.pop_back()
		if seen.has(cur):
			continue
		if not FileAccess.file_exists(cur):
			continue
		seen[cur] = true
		for dep: String in _direct_deps_locked(cur):
			if not seen.has(dep):
				stack.append(dep)
	_mx.unlock()
	var files := PackedStringArray()
	for p: Variant in seen.keys():
		files.append(str(p))
	files.sort()
	return files


## Hash only the scripts and shaders in the transitive closure of `roots` (cached per sorted root set).
static func closure_hash(roots: Array) -> String:
	var norm := PackedStringArray()
	for r_v: Variant in roots:
		var rp := str(r_v)
		if rp != "" and rp.begins_with("res://") and not norm.has(rp):
			norm.append(rp)
	norm.sort()
	var ckey := "|".join(norm)
	_mx.lock()
	if _closure_cache.has(ckey):
		var cached_h := str(_closure_cache[ckey])
		_mx.unlock()
		return cached_h
	_mx.unlock()
	var t0 := Time.get_ticks_msec()
	var files := closure_files(Array(norm))
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	for f: String in files:
		ctx.update((f + "=" + KratorCook.file_md5(f) + ";").to_utf8_buffer())
	var h := ctx.finish().hex_encode()
	KratorCook.flush()
	_mx.lock()
	_closure_cache[ckey] = h
	stats["closure_ms"] = int(stats.get("closure_ms", 0)) + (Time.get_ticks_msec() - t0)
	stats["closure_files"] = files.size()
	_mx.unlock()
	return h


## Reset cached script/closure hashes (for tests that mutate a temporary script on disk).
static func clear_hash_cache() -> void:
	_mx.lock()
	_src_hash = ""
	_dep_cache.clear()
	_closure_cache.clear()
	_mx.unlock()


static func _walk(dir: String, out: PackedStringArray) -> void:
	var da := DirAccess.open(dir)
	if da == null:
		return
	da.include_hidden = false
	for sub: String in da.get_directories():
		if dir == "res://" and SKIP_DIRS.has(sub):
			continue
		if sub.begins_with("."):
			continue
		_walk(dir.path_join(sub), out)
	for f: String in da.get_files():
		if SRC_EXT.has(f.get_extension()):
			out.append(dir.path_join(f))


## a data file's hash (its MD5 through KratorCook's stat index), "" when it is missing
static func file_hash(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return KratorCook.file_md5(path)


## the files a build read (KratorCook's read log), each with its hash: kept in the entry, checked by deps_ok() before it is used
static func deps(paths: PackedStringArray) -> Dictionary:
	var d := {}
	for p: String in paths:
		d[p] = file_hash(p)
	return d


static func deps_ok(d: Variant) -> bool:
	if not (d is Dictionary):
		return false
	for p: String in (d as Dictionary).keys():
		if file_hash(p) != str(d[p]):
			return false
	return true


## every file under a folder, by its size and modified time (a bake's folder an entry is built from: a bake writes every file
## again, so a new bake is a new key; its bytes are not read, a ground's tiles are gigabytes)
static func dir_stat(dir: String) -> String:
	var files: PackedStringArray = []
	_walk_all(dir, files)
	files.sort()
	var s := ""
	for f: String in files:
		s += "%s=%d,%d;" % [f, FileAccess.get_size(f), FileAccess.get_modified_time(f)]
	return s.md5_text()


static func _walk_all(dir: String, out: PackedStringArray) -> void:
	var da := DirAccess.open(dir)
	if da == null:
		return
	for sub: String in da.get_directories():
		_walk_all(dir.path_join(sub), out)
	for f: String in da.get_files():
		if not f.ends_with(".import") and not f.ends_with(".uid"):
			out.append(dir.path_join(f))


## AN OBJECT'S STATE AS A HASH: its script variables, but those named in `skip` (or starting with one of `skip_prefix`), fed
## in a stable form: plain values and packed arrays as their bytes, arrays and dictionaries element by element (in order),
## an object by its script variables (to `depth`; a Node, a Mutex or an engine resource by its class only: they are not
## build state), a Callable by its method's name. Nothing that differs from run to run (an object's id) goes in, so the
## same state gives the same hash in every process. per_prop (optional) gets each top-level variable's own hash, for
## telling which one moved when an entry missed.
static func _add_script_chain(sc_v: Variant, out: Dictionary) -> void:
	var s: Script = sc_v as Script
	while s != null:
		if s.resource_path != "":
			out[s.resource_path] = true
		s = s.get_base_script()


## Collects `obj`'s own script (and inheritance chain) plus any nested script-variable objects' scripts into `out`.
static func object_scripts(obj: Object, out: Dictionary, depth := 3) -> void:
	if obj == null or depth < 0:
		return
	_add_script_chain(obj.get_script(), out)
	if depth == 0 or obj is Node or obj is Mutex or obj is Semaphore or obj is Thread:
		return
	for pr: Dictionary in obj.get_property_list():
		if (int(pr["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var v: Variant = obj.get(str(pr["name"]))
		if v is Object and v != null and not (v is Node or v is Mutex or v is Semaphore or v is Thread):
			object_scripts(v as Object, out, depth - 1)


static func state_hash(obj: Object, skip: Array, skip_prefix: Array = [], depth := 3, per_prop: Variant = null, out_scripts: Variant = null) -> String:
	if out_scripts is Dictionary and obj != null:
		_add_script_chain(obj.get_script(), out_scripts as Dictionary)
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	for pr: Dictionary in obj.get_property_list():
		if (int(pr["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var nm := str(pr["name"])
		if skip.has(nm):
			continue
		var skipped := false
		for sp: String in skip_prefix:
			if nm.begins_with(sp):
				skipped = true
				break
		if skipped:
			continue
		var c := HashingContext.new()
		c.start(HashingContext.HASH_MD5)
		_feed(c, obj.get(nm), depth, out_scripts)
		var h := c.finish()
		if per_prop is Dictionary:
			(per_prop as Dictionary)[nm] = h.hex_encode()
		_up(ctx, nm.to_utf8_buffer())
		_up(ctx, h)
	return ctx.finish().hex_encode()


static func _up(c: HashingContext, b: PackedByteArray) -> void:
	if not b.is_empty():
		c.update(b)


static func _feed(c: HashingContext, v: Variant, depth: int, out_scripts: Variant = null) -> void:
	var t := typeof(v)
	match t:
		TYPE_NIL:
			_up(c, PackedByteArray([0]))
		TYPE_ARRAY:
			var a: Array = v
			_up(c, ("A%d" % a.size()).to_utf8_buffer())
			if _plain(a):
				_up(c, var_to_bytes(a))
			else:
				for e: Variant in a:
					_feed(c, e, depth, out_scripts)
		TYPE_DICTIONARY:
			var d: Dictionary = v
			_up(c, ("D%d" % d.size()).to_utf8_buffer())
			# a timing is never build state (xa_region_ground's terrace keeps its build's "ms"): keys named ms, *_ms, *_us left out
			for tk: Variant in d.keys():
				if _timing(tk):
					d = d.duplicate()
					for tk2: Variant in d.keys():
						if _timing(tk2):
							d.erase(tk2)
					break
			if _plain(d):
				_up(c, var_to_bytes(d))
			else:
				for k: Variant in d.keys():
					_feed(c, k, depth, out_scripts)
					_feed(c, d[k], depth, out_scripts)
		TYPE_OBJECT:
			var o: Object = v
			if o == null:
				_up(c, PackedByteArray([1]))
				return
			_up(c, o.get_class().to_utf8_buffer())
			if depth <= 0 or o is Node or o is Mutex or o is Semaphore or o is Thread:
				return
			var sc: Variant = o.get_script()
			if out_scripts is Dictionary:
				_add_script_chain(sc, out_scripts as Dictionary)
			# an object that says what of it is build state (xanadu/xa_twins.gd: the same whether it was built or read back)
			if o.has_method("cache_state"):
				_feed(c, o.call("cache_state"), depth - 1, out_scripts)
				return
			if sc is Script:
				_up(c, str((sc as Script).resource_path).to_utf8_buffer())
				_up(c, state_hash(o, NESTED_SKIP, [], depth - 1, null, out_scripts).to_utf8_buffer())
			elif o is Image:
				_up(c, ("%dx%d" % [(o as Image).get_width(), (o as Image).get_height()]).to_utf8_buffer())
				_up(c, (o as Image).get_data().slice(0, 4096))
		TYPE_CALLABLE:
			var cb: Callable = v
			_up(c, ("C" + str(cb.get_method())).to_utf8_buffer())
		TYPE_SIGNAL, TYPE_RID:
			_up(c, PackedByteArray([2]))
		_:
			_up(c, var_to_bytes(v))


## an array or a dictionary holding no object or callable, at any depth: var_to_bytes is then stable and quick
static func _plain(v: Variant) -> bool:
	match typeof(v):
		TYPE_OBJECT, TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID:
			return false
		TYPE_ARRAY:
			var a: Array = v
			if a.is_typed() and a.get_typed_builtin() != TYPE_OBJECT and a.get_typed_builtin() != TYPE_CALLABLE:
				return true
			for e: Variant in a:
				if not _plain(e):
					return false
		TYPE_DICTIONARY:
			for k: Variant in (v as Dictionary).keys():
				if _timing(k) or not _plain(k) or not _plain((v as Dictionary)[k]):
					return false
	return true


## a dictionary key that names a timing (ms, *_ms, *_us): left out of a state's hash
static func _timing(k: Variant) -> bool:
	return k is String and (k == "ms" or (k as String).ends_with("_ms") or (k as String).ends_with("_us"))


## A STEP THAT ONLY CHANGES AN OBJECT'S DATA, MEMOISED: the object's state hashed before (state_hash, with `skip`), and the
## entry for that state read back if there is one (the variables the step changed, set again: true). Otherwise the step runs,
## the variables whose hash it moved are written (only plain values: a step that leaves an object in one is not cached), and
## false. keep_whole: variables in `skip` the step also writes (a stats dictionary), kept whole and merged back. Side effects
## past the object's variables (nodes, other objects, static caches) are the caller's to redo on a hit
static func memo_state(obj: Object, name: String, parts: Array, step: Callable, skip: Array, skip_prefix: Array = [],
		keep_whole: Array = [], script_roots: Array = []) -> bool:
	if not enabled():
		step.call()
		return false
	var t0 := Time.get_ticks_msec()
	var before := {}
	var scripts := {}
	var p2: Array = parts.duplicate()
	p2.append(state_hash(obj, skip, skip_prefix, 3, before, scripts))
	p2.append(args())
	var roots: Array = []
	if not script_roots.is_empty():
		roots = script_roots.duplicate()
		for sp_v: Variant in scripts.keys():
			if not roots.has(sp_v):
				roots.append(sp_v)
	var k := key(p2, roots)
	var path := root().path_join("%s-%s.bin" % [name, k])
	if FileAccess.file_exists(path):
		var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
		var d: Variant = f.get_var() if f != null else null
		if f != null:
			f.close()
		if d is Dictionary and (d as Dictionary).get("props") is Dictionary:
			var props: Dictionary = d["props"]
			for nm: String in props.keys():
				_set_prop(obj, nm, props[nm])
			for nm2: String in ((d as Dictionary).get("whole", {}) as Dictionary).keys():
				var cur: Variant = obj.get(nm2)
				if cur is Dictionary:
					(cur as Dictionary).merge((d["whole"] as Dictionary)[nm2], true)
				else:
					obj.set(nm2, (d["whole"] as Dictionary)[nm2])
			_count("hit", 1)
			_count("load_ms", Time.get_ticks_msec() - t0)
			return true
	_count("miss", 1)
	step.call()
	var t1 := Time.get_ticks_msec()
	var after := {}
	state_hash(obj, skip, skip_prefix, 3, after)
	var changed := {}
	for nm: String in after.keys():
		if str(before.get(nm, "")) != str(after[nm]):
			var v: Variant = obj.get(nm)
			if not _plain(v):
				push_warning("kbuild_cache: %s left %s holding an object: not cached" % [name, nm])
				return false
			changed[nm] = v
	var whole := {}
	for nm3: String in keep_whole:
		whole[nm3] = obj.get(nm3)
	DirAccess.make_dir_recursive_absolute(root())
	var tmp := "%s.tmp-%d" % [path, OS.get_thread_caller_id()]
	var fw := FileAccess.open_compressed(tmp, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if fw != null:
		fw.store_var({"props": changed, "whole": whole})
		fw.close()
		DirAccess.remove_absolute(path)
		DirAccess.rename_absolute(tmp, path)
		_count("saved", 1)
	var old_bins: Array = []
	for f_old: String in DirAccess.get_files_at(root()):
		if f_old.begins_with(name + "-") and f_old.ends_with(".bin"):
			var fp_old := root().path_join(f_old)
			if fp_old != path:
				old_bins.append([FileAccess.get_modified_time(fp_old), fp_old])
	old_bins.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	for qi in range(maxi(0, MEMO_KEEP - 1), old_bins.size()):
		DirAccess.remove_absolute(str((old_bins[qi] as Array)[1]))
	_count("save_ms", Time.get_ticks_msec() - t1)
	return false


## a variable set as it was written (a typed array takes the stored array's elements: set() refuses an untyped one)
static func _set_prop(obj: Object, nm: String, v: Variant) -> void:
	var cur: Variant = obj.get(nm)
	if cur is Array and (cur as Array).is_typed() and v is Array:
		(cur as Array).assign(v)
	else:
		obj.set(nm, v)


## filter user CLI arguments down to world-shaping switches (dropping camera/perf/ablation/shot switches)
static func filter_args(raw_args: PackedStringArray) -> String:
	var keep: Array = []
	for a: String in raw_args:
		var drop := false
		for pre: String in ["--start=", "--shot", "--hour=", "--out=", "--weather=", "--clouds=", "--walk=", "--eye=", "--look", "--day=",
				"--load=", "--load-shot=", "--quit-after-load", "--no-load-screen", "--no-warmup",
				"--kit-prof", "--hbench", "--no-town-prewarm", "--town-prewarm",
				"--defer-stations", "--no-defer-stations", "--no-city-hlod", "--city-hlod", "--no-erehwon-sim",
				"--only=", "--hours=", "--ablate", "--groups", "--rs-light", "--lib-wait=", "--jump-settle=", "--vsync", "--stop=",
				"--no-flora", "--no-grass", "--no-bushes", "--no-life", "--no-fauna", "--fauna", "--no-map",
				"--no-room-cull", "--cutaway", "--old-tree-lod", "--fast-settle", "--full-settle", "--no-flora-ready-cache", "--no-kit-cache",
				"--qiblai", "--gihon", "--south", "--theodiga", "--twins-tubes"]:
			if a.begins_with(pre):
				drop = true
				break
		if not drop:
			keep.append(a)
	keep.sort()
	return " ".join(keep)


## the command line as the build caches take it: what places the eye, the shots, the hour and the weather left out
static func args() -> String:
	var base := filter_args(OS.get_cmdline_user_args())
	var e := env(["KRATOR_XA_SKIP", "KRATOR_XA_PASS"])   # (KRATOR_XA_CACHE_VERIFY not: a verify run reads the same entries)
	return (base + " " + e).strip_edges()


## the environment's switches that steer a build: every KRATOR_* variable named
static func env(names: Array) -> String:
	var s := ""
	for n: String in names:
		s += n + "=" + OS.get_environment(n) + ";"
	return s


static func scoped_key(parts: Array, script_roots: Array) -> String:
	return key(parts, script_roots)


## an entry's key: the caller's parts, its script closure (or the whole project's source when script_roots is empty or KRATOR_CACHE_WIDE=1), the engine and VERSION
static func key(parts: Array, script_roots: Array = []) -> String:
	var a: PackedStringArray = []
	for p: Variant in parts:
		a.append(str(p))
	if not script_roots.is_empty() and OS.get_environment("KRATOR_CACHE_WIDE") != "1":
		a.append(closure_hash(script_roots))
	else:
		a.append(source_hash())
	a.append("v%d" % VERSION)
	a.append(str(Engine.get_version_info().get("hex", 0)))
	return "|".join(a).md5_text()


static func path_for(name: String, k: String) -> String:
	return root().path_join("%s-%s.res" % [name, k])


## the entry for (name, key), or null (no entry, the cache off, or unreadable)
static func load_entry(name: String, k: String) -> Resource:
	if not enabled():
		return null
	var p := path_for(name, k)
	if not FileAccess.file_exists(p):
		_count("miss", 1)
		return null
	var t0 := Time.get_ticks_msec()
	var r: Resource = ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_IGNORE)
	_count("load_ms", Time.get_ticks_msec() - t0)
	_count("hit" if r != null else "miss", 1)
	return r


## write an entry (a temporary name, then renamed; the name's older entries removed). Returns the bytes written, or -1
static func save_entry(name: String, k: String, res: Resource) -> int:
	if not enabled():
		return -1
	var t0 := Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(root())
	var p := path_for(name, k)
	var tmp := "%s.tmp-%d-%d.res" % [p.get_basename(), OS.get_process_id(), OS.get_thread_caller_id()]
	var err := ResourceSaver.save(res, tmp, ResourceSaver.FLAG_COMPRESS)
	if err != OK:
		push_warning("kbuild_cache: %s not written (%s)" % [p, error_string(err)])
		DirAccess.remove_absolute(tmp)
		return -1
	var da := DirAccess.open(root())
	if da != null:
		for f: String in da.get_files():
			if f.begins_with(name + "-") and f.ends_with(".res") and root().path_join(f) != p and not f.contains(".tmp-"):
				da.remove(f)
	DirAccess.remove_absolute(p)
	DirAccess.rename_absolute(tmp, p)
	_count("save_ms", Time.get_ticks_msec() - t0)
	_count("saved", 1)
	return FileAccess.get_size(p)


static func _count(k: String, by: int) -> void:
	_mx.lock()
	stats[k] = int(stats.get(k, 0)) + by
	_mx.unlock()
