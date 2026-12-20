#!/usr/bin/env python3
"""tools/glb_readback.py: read every exported game GLB back and lint it, ratcheted (ASSET-PACK-NOTES.md, idea 1).

  python tools/glb_readback.py                        every GLB in godot/data/kits and godot/data/vehicles
  python tools/glb_readback.py godot/data/kits/marches.glb [...]   these files (or folders)
  python tools/glb_readback.py --kits marches yuni    named kits;  --vehicles fauna_rigged   named collections
  python tools/glb_readback.py --props --stations      the world props and stations (godot/data/props, godot/data/stations)
  ... --list                                           every finding, baselined or not
  ... --write-baseline                                 accept today's findings for the files read (only those keys move)

`tools/kit_pack.py --export-glb` and `tools/vehicles_pack.py --export-glb` run it on what they wrote and fail on a new
finding. It reads the written file, never the exporter's record of it, with the pack lint's checks
(`tools/glb_lint.py`) in the game's profile: the pack-only rules (names a buyer sees, words of the world, one root
named as the file, budgets) are left out, and these are added:

  scene     one scene; the scene's name is not the name of a top node (Godot's reader names its wrapper after the scene,
            and renames a clash "<name>2"); an unnamed scene ("Scene") with a top node named as the file clashes too
  reach     nothing the scene does not reach
  mesh      triangles with POSITION, NORMAL, TEXCOORD_0; indices inside the vertices; no NaN; accessor bounds true;
            a COLOR_0 white everywhere is dead (a bake that wrote nothing)
  material  each bound slot an image; the normal slot not another slot's image, and blue on average (a normal map,
            never a height map); an untextured material has a colour; no two materials of one name
  image     PNG or JPEG as its header says; no image embedded twice
  lib       every `lib` the file or its .glb.json names resolves to a set in core/materials/library or patterns
  rig       (a file with skins) joints reached and bound; weights to the skin's joints summing to 1; clips with a length;
            no socket (Socket_*, HitchSocket, Slot_*) among a skin's joints: Godot makes a joint a bone, so a lookup of
            the socket as a node finds nothing (a socket is an empty node under its bone)

A finding's key is "<folder>/<file>: <check>: <message>" with names and numbers folded, so one key counts every
instance of one fault in one file; the baseline (tools/glb_readback_baseline.json) holds today's counts.
"""
import hashlib
import io
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'pack'))
import glb  # noqa: E402
import glb_lint  # noqa: E402
import ratchet  # noqa: E402

NAME = 'glb_readback'
KITS_DIR = os.path.join(ROOT, 'godot', 'data', 'kits')
VEHICLES_DIR = os.path.join(ROOT, 'godot', 'data', 'vehicles')
# committed exports from godot/tools/build_*.py (not kit_pack.py): read in the default run, so a builder re-run that
# writes a new fault fails test_all
PROPS_DIR = os.path.join(ROOT, 'godot', 'data', 'props')
STATIONS_DIR = os.path.join(ROOT, 'godot', 'data', 'stations')
LIB_DIR = os.path.join(ROOT, 'core', 'materials', 'library')
PAT_DIR = os.path.join(ROOT, 'core', 'materials', 'patterns')
SOCKETISH = re.compile(r'^(Socket_|HitchSocket|Slot_|PassengerSocket|HelmSocket)')

# pack-only messages from glb_lint, not faults in a game file
SKIP = (
    re.compile(r'^names: '),
    re.compile(r'^scene: the root is named'),
    re.compile(r'^scene: the scene and its root share'),
    re.compile(r'^scene: the scene has no name of its own'),
    re.compile(r'^scene: \d+ root nodes'),
    re.compile(r'^scene: the root carries a transform'),
    re.compile(r'^scene: \d+ (animations|skins|cameras) in a static prop'),
    re.compile(r'^scene: a flat prop'),
    re.compile(r'^container: requires the extension'),
    re.compile(r'^mesh: .* is not indexed'),
    re.compile(r'^mesh: .* has a normal map and no TANGENT'),
    re.compile(r'^mesh: \d+ degenerate triangles'),
    re.compile(r'^material: .* reads TEXCOORD_'),
    re.compile(r'^material: .* occlusion and roughness are two images'),
    re.compile(r'^material: .* blends'),
    re.compile(r'^image: .* not powers of two'),
    re.compile(r'^rig: the clip "[^"]*" is not lower_snake'),
    re.compile(r'^rig: .* is skinned and its node carries a transform'),
    re.compile(r'^sockets: '),
    re.compile(r'^budget: '),
    re.compile(r'^mesh: .* carries a COLOR_0 that is white everywhere'),
    re.compile(r'^pivot: '),
)


def fold(msg):
    """One key for every instance of a fault: names in quotes and numbers folded, a mesh's name before 'primitive'."""
    m = re.sub(r'"[^"]*"', '"X"', msg)
    m = re.sub(r'^(mesh: )\S+( primitive)', r'\1<mesh>\2', m)
    m = re.sub(r'^(mesh: )\S+(: )', r'\1<mesh>\2', m)
    m = re.sub(r'^(rig: )\S+( (is|has))', r'\1<node>\2', m)
    return re.sub(r'-?\d+(\.\d+)?', '#', m)


def lib_resolves(lib):
    if not isinstance(lib, str) or not lib:
        return True
    if lib.startswith('patterns/'):
        return os.path.isdir(os.path.join(PAT_DIR, *lib.split('/')[1:]))
    return os.path.isdir(os.path.join(LIB_DIR, lib))


def _libs_in(obj, out):
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k == 'lib' and isinstance(v, str):
                out.add(v)
            else:
                _libs_in(v, out)
    elif isinstance(obj, list):
        for v in obj:
            _libs_in(v, out)


def _mean_rgb(data):
    try:
        from PIL import Image, ImageStat
    except ImportError:
        return None
    try:
        im = Image.open(io.BytesIO(data)).convert('RGB')
        im.thumbnail((64, 64))
        mean = ImageStat.Stat(im).mean
    except Exception:
        return None
    return tuple(v / 255.0 for v in mean[:3])


def is_normal_map(rgb):
    """A tangent-space normal map averages near (0.5, 0.5, 1): blue well above red and green."""
    r, g, b = rgb
    return b > 0.65 and b > r + 0.15 and b > g + 0.15


def extra_checks(f, js, binc):
    out = []
    scenes = js.get('scenes', [])
    if len(scenes) == 1:
        sname = scenes[0].get('name') or ''
        tops = [js['nodes'][r].get('name', '') for r in scenes[0].get('nodes', [])]
        wrapper = sname if sname and not sname.startswith('Scene') else f.stem
        if wrapper in tops:
            out.append('scene: the wrapper Godot makes is named "%s", as a top node: one is renamed "%s2"' % (wrapper, wrapper))
    mats = js.get('materials', [])
    # Only a byte-identical copy is a fault (the exporter did not share one material). Two materials
    # under one name that differ (one sided and double sided, another factor) are both needed: Godot
    # keeps them apart whatever their names.
    seen = {}
    for m in mats:
        nm = m.get('name', '')
        sig = json.dumps(m, sort_keys=True)
        seen[(nm, sig)] = seen.get((nm, sig), 0) + 1
    for (nm, _sig), c in seen.items():
        if nm and c > 1:
            for _ in range(c - 1):
                out.append('material: "%s" is written %d times identically' % (nm, c))
    images = js.get('images', [])
    hashes = {}
    for i, im in enumerate(images):
        if 'bufferView' not in im:
            continue
        h = hashlib.sha1(glb.image_bytes(js, binc, i)).hexdigest()
        if h in hashes:
            out.append('image: "%s" is embedded twice (as "%s")' % (im.get('name', i), images[hashes[h]].get('name', hashes[h])))
        else:
            hashes[h] = i
    textures = js.get('textures', [])
    checked = {}
    for m in mats:
        nt = m.get('normalTexture')
        if not nt or nt.get('index', 99999) >= len(textures):
            continue
        src = textures[nt['index']].get('source')
        if src is None or src >= len(images) or 'bufferView' not in images[src]:
            continue
        if src not in checked:
            checked[src] = _mean_rgb(glb.image_bytes(js, binc, src))
        rgb = checked[src]
        if rgb is not None and not is_normal_map(rgb):
            out.append('material: "%s" binds "%s" as its normal map and it is not one (mean rgb %.2f %.2f %.2f)' % (
                m.get('name', '?'), images[src].get('name', src), rgb[0], rgb[1], rgb[2]))
    libs = set()
    _libs_in(js.get('materials', []), libs)
    _libs_in(js.get('meshes', []), libs)
    _libs_in(js.get('nodes', []), libs)
    side = f.path + '.json'
    if os.path.isfile(side):
        try:
            with open(side, encoding='utf-8') as fh:
                _libs_in(json.load(fh), libs)
        except ValueError:
            out.append('lib: %s.json does not parse' % f.stem)
    for lib in sorted(libs):
        if not lib_resolves(lib):
            out.append('lib: "%s" names no set in the library' % lib)
    nodes = js.get('nodes', [])
    for skin in js.get('skins', []):
        for j in skin.get('joints', []):
            nm = nodes[j].get('name', '') if j < len(nodes) else ''
            if SOCKETISH.match(nm):
                out.append('rig: the socket "%s" is a joint of a skin: Godot makes it a bone, not a node' % nm)
    return out


def _hydrated_colour(js, msg):
    """'has neither a base colour': not a fault when the game colours it at load (kit_pbr_hydrator: the pack's family or
    a library set)."""
    mm = re.match(r'^material: (.+) has neither a base colour texture nor a factor$', msg)
    if not mm:
        return False
    for m in js.get('materials', []):
        if m.get('name') == mm.group(1):
            ex = m.get('extras') or {}
            return bool(ex.get('krator_pack') or ex.get('lib') or ex.get('fam'))
    return False


def lint(path):
    """[(message)] for one written GLB, in the game's profile."""
    opts = {'animated': True}
    f = glb_lint.File(path)
    data = glb.view(path)   # a memory map: the big kits (400 MB) are not copied into the process
    js, binc = glb_lint.lint_container(f, data)
    if js is None or f.errors:
        return list(f.errors)
    glb_lint.lint_scene(f, js, opts)
    if len(js.get('scenes', [])) == 1:
        glb_lint.lint_reach(f, js, binc)
        glb_lint.lint_meshes(f, js, binc)
        glb_lint.lint_materials(f, js, binc, opts)
        glb_lint.lint_shape(f, js, opts)
        if js.get('skins') or js.get('animations'):
            glb_lint.lint_rig(f, js, binc)
    if js.get('animations') and not js.get('meshes'):   # a clip library (godot/data/vehicles/fauna_clips): no mesh to draw
        f.errors = [e for e in f.errors if e != 'scene: the scene draws nothing']
    white = sum(1 for w in f.warnings if 'COLOR_0 that is white everywhere' in w)
    msgs = [m for m in f.errors + [w for w in f.warnings if w.startswith(('mesh:', 'material:'))]
            if not any(r.search(m) for r in SKIP) and not _hydrated_colour(js, m)]
    coloured = sum(1 for me in js.get('meshes', []) for pr in me.get('primitives', []) if 'COLOR_0' in pr.get('attributes', {}))
    if coloured and white == coloured:
        msgs.append('mesh: every COLOR_0 (%d primitives) is white: the colour bake wrote nothing' % coloured)
    if len(js.get('scenes', [])) == 1:
        msgs += extra_checks(f, js, binc)
    return msgs


def key_prefix(path):
    p = os.path.abspath(path)
    return '%s/%s' % (os.path.basename(os.path.dirname(p)), os.path.basename(p)[:-4])


def findings_for(paths, unchecked=None):
    """Findings by key. A file the machine has no memory to read is put in unchecked (when given):
    it is not checked, never a finding, so it never enters a baseline or counts as shrunk."""
    findings, detail = {}, {}
    for p in paths:
        pre = key_prefix(p)
        try:
            msgs = lint(p)
        except MemoryError:
            if unchecked is not None:
                unchecked.append(p)
            continue
        except Exception as e:  # a file the reader cannot parse is a finding, not a crash
            msgs = ['container: unreadable (%s)' % type(e).__name__]
        for m in msgs:
            k = '%s: %s' % (pre, fold(m))
            findings[k] = findings.get(k, 0) + 1
            detail.setdefault(k, []).append(m)
    return findings, detail


def is_lfs_pointer(p):
    try:
        return os.path.getsize(p) < 400 and open(p, 'rb').read(40).startswith(b'version https://git-lfs')
    except OSError:
        return True


def gather(args):
    paths = []
    for a in args:
        if os.path.isdir(a):
            for dp, _, fns in os.walk(a):
                paths += [os.path.join(dp, fn) for fn in fns if fn.lower().endswith('.glb')]
        elif os.path.isfile(a):
            paths.append(a)
        else:
            print('glb_readback: no such file %s' % a)
    return sorted(set(paths))


def check(paths, argv=()):
    """Lint these written files against the baseline; only their keys are compared. 0 pass, 1 a new finding."""
    skipped = [p for p in paths if is_lfs_pointer(p)]
    paths = [p for p in paths if p not in skipped]
    if skipped:
        print('glb_readback: %d LFS pointer(s) not read (git lfs pull them): %s' % (
            len(skipped), ', '.join(key_prefix(p) for p in skipped[:6])))
    unchecked = []
    findings, detail = findings_for(paths, unchecked)
    if unchecked:
        print('glb_readback: %d file(s) not checked, out of memory (their baseline keys are kept): %s' % (
            len(unchecked), ', '.join(key_prefix(p) for p in unchecked)))
    pres = set(key_prefix(p) + ': ' for p in paths if p not in unchecked)
    return ratchet.main(NAME, findings, list(argv), detail, scope=lambda k: k[:k.find(': ') + 2] in pres)


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    flags = [a for a in argv if a in ('--list', '--write-baseline')]
    rest = [a for a in argv if a not in flags]
    paths = []
    mode = None
    whole = []
    modes = {'--kits': KITS_DIR, '--vehicles': VEHICLES_DIR, '--props': PROPS_DIR, '--stations': STATIONS_DIR}
    for a in rest:
        if a in modes:
            if mode and not named:
                whole.append(mode)
            mode, named = modes[a], False
        elif mode:
            hit = os.path.join(mode, a + '.glb')
            paths.append(hit if os.path.isfile(hit) else os.path.join(mode, a))
            named = True
        else:
            paths.append(a)
    if mode and not named:
        whole.append(mode)
    paths += whole
    if not paths:
        paths = [KITS_DIR, VEHICLES_DIR, PROPS_DIR, STATIONS_DIR]
    return check(gather(paths), flags)


if __name__ == '__main__':
    sys.exit(main())
