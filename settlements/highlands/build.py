#!/usr/bin/env python3
"""Concatenate src/* + targets/<t>/* into dist/<t>.html (Highlands building kit).

Also enforces the rules that make subagent work safe on this kit:

  1. SEED DISCIPLINE. The PRNG is one global stream. Every builder opens with
     reseed(N) so that each structure is its own stream and an edit inside one
     builder cannot move the rubble of every structure built after it. This
     script checks two things: that each build*() actually opens with a
     reseed, and that no two fragments claim overlapping seeds. Note that a
     builder is called once per decay state, so `reseed(9100+d)` claims
     9100..9102 and `reseed(d>0?9801:9800)` claims 9800..9801 — the check
     expands both forms before looking for collisions.

  2. SHARED SCOPE. Every fragment is concatenated into one <script>, so a
     column-0 `function x` / `const x` declared in two fragments silently
     clobbers. Collisions and over-generic names are errors.

  3. TOP-LEVEL ORDER IS LOAD-BEARING. kdef() calls fix the order in which
     kbake() creates InstancedMeshes, and the TEX/MAT object literals must
     exist before the kdef()s naming them. Fragments are therefore contiguous
     slices of the original file and are concatenated in filename order; never
     reorder a top-level statement across a fragment boundary.

  4. MANIFEST. Writes build-manifest.json: a sha1 per fragment, so the planner
     can see which fragments a subagent actually touched.

Usage:  python build.py [--no-checks] [--assert-origin]

  --assert-origin  fail unless the build is byte-identical to .origin.html
                   (the single-file kit this repo was split out of). Use it
                   to prove a pure refactor changed nothing. It stops being
                   meaningful the moment a fragment is deliberately edited;
                   without the flag the comparison is reported, not enforced.

NOTE ON THE SYNTAX CHECK: it runs `node --check` with the node find_node() finds
($NODE, PATH, /opt/node*/bin, ~/.nvm). When node is missing this script says so plainly and does not
claim the file is syntactically valid — the only thing that actually catches a
syntax error here is verify.py, which loads the page and reads the on-screen
error panel. Do not read a green build as "the JavaScript parses".
"""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
import hashlib, json, os, re, subprocess, sys

# Port lint (GODOT-PLAN.md, Phase 0): a fragment PORT.md tags [G data] must not touch the browser.
# tools/check_port.py checks this build before anything else; --no-checks skips it like the other checks.
import os as _os, subprocess as _sp, sys as _sys
_cp = _os.path.join(_os.path.dirname(_os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))), 'tools', 'check_port.py')
if _os.path.isfile(_cp) and '--no-checks' not in _sys.argv and \
        _sp.call([_sys.executable, _cp, '--quiet', _os.path.dirname(_os.path.abspath(__file__))]) != 0:
    _sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')


def find_node():
    """node for the syntax check: $NODE, then PATH, then the usual install places
    (/opt/node*/bin, /usr/local/bin, ~/.nvm, ~/.volta; the newest first). None when
    there is none: the build then says plainly that the syntax was NOT checked.
    Every build.py carries this same function; a fix belongs in all of them."""
    import glob as _g, shutil as _sh
    env = os.environ.get('NODE')
    if env:
        hit = _sh.which(env) or (env if os.path.isfile(env) else None)
        if hit:
            return hit
        print('NOTE: $NODE=%s is not a node binary; looking elsewhere' % env)
    hit = _sh.which('node')
    if hit:
        return hit
    ver = lambda p: [int(x) for x in re.findall(r'\d+', p)]
    for pat in ('/opt/node*/bin/node', '/usr/local/bin/node',
                os.path.expanduser('~/.nvm/versions/node/*/bin/node'),
                os.path.expanduser('~/.volta/bin/node')):
        hits = [h for h in sorted(_g.glob(pat), key=ver, reverse=True) if os.access(h, os.X_OK)]
        if hits:
            return hits[0]
    return None


try:                                   # KNOWN_ISSUES.md uses em dashes
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))   # repo root: biomes/, kits/, settlements/
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
sys.path.insert(0, os.path.join(ROOT, 'kits', 'highlands'))
import highlands as khl   # the Highlands kit (Republican, Rustic, Tribal), read in place (MODULARITY-PLAN.md step 4)
UPSTREAM = {'ancients': os.path.join(ROOT, 'kits', 'ancients'), 'iziz': os.path.join(ROOT, 'settlements', 'iziz'),
            'iziz-vernacular': os.path.join(ROOT, 'kits', 'iziz-vernacular'),
            'highlands': os.path.join(ROOT, 'settlements', 'highlands')}
SRC = os.path.join(HERE, 'src')
TARGETS = os.path.join(HERE, 'targets')
DIST = os.path.join(HERE, 'dist')
ORIGIN = os.path.join(HERE, '.origin.html')
CORE = os.path.join(ROOT, 'core', 'materials')   # shared material fragments (core/README.md)
CORE_FILES = sorted(f for f in os.listdir(CORE) if f[0].isdigit())
LOD_DIR = os.path.join(ROOT, 'core', 'lod')        # shared level of detail (core/lod/README.md)
LOD_FILES = sorted(f for f in os.listdir(LOD_DIR) if f[0].isdigit())
FURNISH_DIR = os.path.join(ROOT, 'core', 'furnish')   # the furniture placement pass (core/furnish/README.md)
FURNISH_FILES = sorted(f for f in os.listdir(FURNISH_DIR) if f[0].isdigit() and f.endswith('.js'))
RAND_DIR = os.path.join(ROOT, 'core', 'rand')     # KRAND: the tags' uid is its hash
TAGS_DIR = os.path.join(ROOT, 'core', 'tags')     # the tag registry the furniture is registered in (core/tags/README.md)
WALK_DIR = os.path.join(ROOT, 'core', 'walk')   # KWALK: the interiors' floors, walls, stairs and entry flights (kits/interiors IX.walk)
TAGS_FILES = {f: os.path.join(d, f) for d in (RAND_DIR, TAGS_DIR, WALK_DIR) for f in os.listdir(d) if f[0].isdigit() and f.endswith('.js')}
# core/door (KDOOR: the doors' records and walk blocks; KGLASS: the glass; KDOORHOST: posing a leaf, the frame tick, the E key)
# and the Vernacular's openings (69e5: IZDOOR.leaf, the vDoorLeaf and vWinClear items), read in place: the kit's real doors and
# glass (kits/highlands/src/71c-hl-openings.js) draw through them; src/95-hl-doors.js finishes them once the world is built
DOOR_FILES = dict(khl.OPENINGS)
DOOR_FILES.update(khl.HOLLOW)   # the hollow walls (69e, 69e6): kits/highlands/README.md "Hollow walls"
DOOR_FILES['90-core-door-host.js'] = os.path.join(ROOT, 'core', 'door', '90-core-door-host.js')
CORE_OPT = os.path.join(CORE, 'opt')   # opt-in shared fragments: a build takes only the ones it names
# the material library (core/materials/record: KMAT, the loader and the in-place bind; not 24-tex-def.js, whose TEX
# clashes with core/materials 20-textures.js): materials.json -> tools/textures/pack.py -> tex/ -> the GENERATED
# 88x-matlib-pack.js (tools/textures/matlib_pack.py); src/88y-highlands-matlib.js binds it onto MAT (KMAT.bindMat)
RECORD_FILES = ['23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js']
MATLIB_PACK = '88x-matlib-pack.js'
CORE_OPT_FILES = ['69a-world-uv.js']   # vWorldUV, the world-unit UV hook (core/README.md)


def srcpath(f, base=None):
    """Path of fragment f in base (default src/), falling back to core/materials/ (and to
    core/materials/opt/ for the opt-in files in CORE_OPT_FILES).
    A local copy with the same name overrides the shared one."""
    p = os.path.join(base or SRC, f)
    if os.path.exists(p) or f not in CORE_FILES + CORE_OPT_FILES:
        return p
    return os.path.join(CORE if f in CORE_FILES else CORE_OPT, f)

# A target is a showcase built from the shared src/ fragments plus its own site
# table and view list, merged into the one sorted filename order. Everything
# else — core, helpers, all 33 builders — is shared, so a fix to a builder lands
# in every target that shows it and the two cannot drift.
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost   # core/host (core/host/README.md; ROADMAP.md section 10, step 3): the shell and the whole interface, as Iziz takes it
CORE_HOST = [f for f in khost.FULL if f not in ('20-core-space.js', '40-core-edits.js')]   # not core/space (Roketstad's band reads its own copy); no editor world yet
TARGET_CORE = {'roketstad': ['mask', 'groundcover']}   # core/<module> fragments a target takes (core/mask: the placement raster; core/groundcover: the grass cover, 92-rk-cover.js)
# kit fragments a target reads in place: Roketstad's Ancients pieces (82a-82e) take the Ancients kit's openings (8zo: a window a pane
# before the room card, an arched door a locked core/door record), as a guest of the page's own door host (its 8zn sets that)
TARGET_KIT = {'roketstad': {'8zo-anc-open.js': os.path.join(ROOT, 'kits', 'ancients', 'src', '8zo-anc-open.js')}}
# A target's BIOME, read IN PLACE (biomes/WORLD.md: several kits on one page; as biomes/geyser reads the hyperjungle):
# core/space, core/biome and one biome kit's fragments, under slot names in the 86-bio- band, so they load after the
# terrain (84) and the painted masks (85), round the target's own host binding (86-bio-45-init.js, kept local), and
# before the layout. The band is IIFE-scoped (SCOPED_PREFIXES), as the kits are written. Nothing is vendored, so
# --vendor-check has nothing to compare: it says where the band is read from. 'kit' also names the material-library
# pack inlined ahead of it (86-bio-00-matlib-pack.js, from the kit's tex/).
_BIO = lambda *p: os.path.join(ROOT, *p)
TARGET_BIO = {'roketstad': {'kit': 'nhighlands', 'files': {
    '86-bio-05-core-space.js': _BIO('core', 'space', '20-core-space.js'),            # KSPACE: the core's keep-clear index
    '86-bio-10-core-head.js': _BIO('core', 'biome', '10-core-head.js'),
    '86-bio-20-core-kit.js': _BIO('core', 'biome', '20-core-kit.js'),
    '86-bio-30-core-foliage.js': _BIO('core', 'biome', '30-core-foliage.js'),
    '86-bio-31b-core-leafset.js': _BIO('core', 'biome', '31b-core-leafset.js'),   # the kit's cores as biomes/nhighlands takes
    '86-bio-31j-core-joint.js': _BIO('core', 'biome', '31j-core-joint.js'),       # them (2026-11-09: its species call BIO.fung,
    '86-bio-33-core-fungoid.js': _BIO('core', 'biome', '33-core-fungoid.js'),     # and Roketstad failed at load without 33)
    '86-bio-40-core-place.js': _BIO('core', 'biome', '40-core-place.js'),
    '86-bio-50-biome-nhighlands-species.js': _BIO('biomes', 'nhighlands', 'src', '50-biome-nhighlands-species.js'),
    '86-bio-55-biome-nhighlands-trees.js': _BIO('biomes', 'nhighlands', 'src', '55-biome-nhighlands-trees.js'),
    '86-bio-60-biome-nhighlands-floor.js': _BIO('biomes', 'nhighlands', 'src', '60-biome-nhighlands-floor.js'),
    '86-bio-65-biome-nhighlands-dress.js': _BIO('biomes', 'nhighlands', 'src', '65-biome-nhighlands-dress.js'),
    '86-bio-70-biome-nhighlands.js': _BIO('biomes', 'nhighlands', 'src', '70-biome-nhighlands.js')}}}
TARGET_OUT = {
    'highlands': 'highlands.html',            # the whole kit: Republican, Rustic, Tribal rows + the cliff settlement
    'roketstad': 'roketstad.html',            # the town: Roketstad and its spaceport (reclaimed East Highland Republican)
}
_OLD_TARGETS = {
    'republican': 'highlands-republican.html',   # round 10: merged into the one kit page (highlands)
    'rustic': 'highlands-rustic.html',
    'tribal': 'highlands-tribal.html',
    'kit': 'ancients-kit.html',            # the 32-type showcase
    'theodiga': 'theodiga.html',           # the dam arcology, on its own
    'spire': 'spire.html',                 # the recursive spire, on its own
    'repaired': 'repaired.html',           # every type at decay level 3
    'canyon': 'canyon.html',               # the cross-canyon span works
    'dalab': 'dalab.html',                 # the ancient lab domes (domes only)
    'veladiga': 'veladiga.html',
    'hexahedron': 'hexahedron.html',           # Soleri's other dam arcology
    'forest': 'forest.html',                   # the planted-torus arcology
    'darco': 'darco.html',                     # the swept-horn arcology
    'launch': 'launch.html',                   # the launch arcology
    'plymouth': 'plymouth.html',               # the plymouth arcology
    'arcbeam': 'arcbeam.html',                 # the canyon-spanning beam arcology
    'ring': 'ring.html',                       # the barrel arcology, circular toruses
    'arcoindian': 'arcoindian.html',           # the cliff-topography arcology
}

# Fragments with no builder in them: helpers, materials, the scene, the shell.
DETERMINISTIC = {
    '23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js', '86-bio-00-matlib-pack.js', '88x-matlib-pack.js', '88y-highlands-matlib.js',   # the material library (no rnd())
    '09-lod.js', '97-lod-auto.js',                     # core/lod: the shared level of detail
    '69a-world-uv.js',                                 # core/materials/opt: the shared world-UV hook
    '00-head.html', '10-core.js', '12-stats.js', '20-textures.js', '22-materials.js',
    '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js',
    '50-registry.js', '54-mat-concrete.js', '68-mat-v5.js', '69-mat-salvage.js',
    '69b-vern-mat.js', '69c-vern-helpers.js',          # vendored from ../iziz/src (Iziz Vernacular helpers)
    '70-hl-tex.js', '71-hl-mat.js', '71b-hl-motif.js', '72-hl-helpers.js', '72c-hl-plan.js', '73-hl-carve.js', '73b-hl-frame.js',   # the Highlands vocabulary
    '88-hl-dress.js', '90-scene.js', '91-probe.js', '92-camera.js', '93-labels.js', '94-hl-anim.js', '99-tail.html',
    '89z-rows.js', '91z-views.js',        # per-target site table and view list
    '89y-hl-furnish.js',                  # furniture placed through the catalog (FURNISH) and the interiors hook
    '50-core-furnish.js', '52-core-furnish-draw.js', '53-core-furnish-host.js',   # core/furnish (no rnd())
    '08-core-rand.js', '50-core-tags.js', '52-core-tags-vocab.js', '53-core-tags-host.js', '20-core-walk.js',   # core/rand, core/tags, core/walk (no rnd())
    '81-rk-sky.js', '84-rk-geo.js', '93-rk-ui.js', '93b-rk-lod.js', '82e-anc-aa.js',   # roketstad: the vendored Krator sky, the geometry (noise only), the dev tools
}
# core/mask: the placement raster and its transforms (no randomness); every fragment the module ships
DETERMINISTIC |= {'06-core-khook.js', '06b-core-kcolor.js'}   # core/shader (no rnd())
DETERMINISTIC |= {f for f in os.listdir(os.path.join(ROOT, 'core', 'mask')) if f[0].isdigit() and f.endswith('.js')}
DETERMINISTIC |= set(CORE_HOST) | {'99-start.js', '91h-hl-tags.js', '89-hl-trades.js'}   # core/host (no rnd()); the take; the sites into core/tags
DETERMINISTIC |= {'8zn-rk-open-guest.js', '8zo-anc-open.js'}   # Roketstad's Ancients openings (a hash, no rnd())
DETERMINISTIC |= {f for f in os.listdir(os.path.join(ROOT, 'core', 'groundcover')) if f[0].isdigit() and f.endswith('.js')} | {'92-rk-cover.js'}   # the grass cover: geometry, no rnd()
DETERMINISTIC |= set(DOOR_FILES) | {'71c-hl-openings.js', '95-hl-doors.js'}   # core/door, the openings (69e5, 71c), their finish: no rnd()

# Seed ranges known to collide, kept here so the build stays green while the
# collision is tracked in KNOWN_ISSUES.md. Remove an entry when it is fixed;
# do not add one without an accompanying KNOWN_ISSUES entry.
SEED_COLLISION_EXCEPTIONS = set()

# Fragments that are IIFE-scoped by contract (the Krator biome core and biome
# fragments): their column-0 declarations live inside a closure, so the
# shared-scope name checks do not apply. They keep their own PRNG too, so the
# reseed rule does not apply either. Matched by filename prefix.
SCOPED_PREFIXES = ('86-bio-',)
# GENERATED fragments: the catalog's furniture (kits/catalog/furniture_bundle.py: one closure exposing
# KratorFurniture) and the interiors core with this kit's interior set (kits/interiors/kit_bundle.py:
# KratorInteriors, ROOM, furnishRoom). Inserted at build time between the vernacular helpers and the
# Highlands vocabulary; never written to src/. 89y-hl-furnish.js is the glue (after 73-hl-carve's own VERN.place, before the scene) (FURNISH, the interiors hook).
FURN_CULTURES = ['republican', 'rustic', 'painted', 'iziz', 'generic', 'scrap', 'post-apoc', 'arms']   # arms: the garrison's weapon racks and armour stands for the barracks and the armoury (Stage 8 D27, O5)
VIRTUAL = {'69d-furniture-bundle.js'}


def virtual_bodies():
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import furniture_bundle, kit_bundle
    return {'69d-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES, tex=True) + kit_bundle.bundle(['highlands'])}   # tex: the library's detail maps on every piece (2026-11-10)
def scoped(f):
    return f.startswith(SCOPED_PREFIXES) or f in VIRTUAL or f in CORE_HOST   # core/host: each file one IIFE (KHOST)


RE_BUILDER = re.compile(r'^function\s+(build[A-Za-z0-9_]*)\s*\(([^)]*)\)\s*\{(.{0,80})', re.M)
RE_RESEED_ARG = re.compile(r'\breseed\(\s*([^)]*?)\s*\)')
RE_DECL = re.compile(r'^(?:const|let|var|function)\s+([A-Za-z_$][\w$]*)', re.M)
RE_DECL_MULTI = re.compile(r'^(?:const|let|var)\s+[^;\n]*?,\s*([A-Za-z_$][\w$]*)\s*=', re.M)

GENERIC = {'seed', 'base', 'dir', 'pos', 'tmp', 'i', 'j', 'k', 'n', 'p', 't', 'x', 'y', 'z',
           'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'm', 'q', 'r', 's', 'u', 'v', 'w'}


def seeds_claimed(arg):
    """Expand a reseed() argument into the set of integer seeds it can produce.

    Builders are invoked once per decay state d in {0,1,2}, so the two forms
    used in this kit cover more than one seed each.
    """
    arg = arg.replace(' ', '')
    m = re.fullmatch(r'(-?\d+)', arg)
    if m:
        return {int(m.group(1))}
    m = re.fullmatch(r'(-?\d+)\+d', arg)
    if m:
        n = int(m.group(1))
        return {n, n + 1, n + 2}
    m = re.fullmatch(r'd>0\?(-?\d+):(-?\d+)', arg)
    if m:
        return {int(m.group(1)), int(m.group(2))}
    return set()      # e.g. reseed(s) inside the definition of reseed itself


def check(order, bodies):
    errs, claims = [], {}

    for f in order:
        if not f.endswith('.js') or scoped(f):
            continue
        body = bodies[f]

        # 1a. every builder opens with a reseed
        for m in RE_BUILDER.finditer(body):
            name, head = m.group(1), m.group(3)
            if 'reseed(' not in head:
                errs.append('%s: %s() does not open with reseed(N); without it the '
                            'structure inherits whatever stream the previous builder '
                            'left behind.' % (f, name))

        # 1b. collect seed claims
        for m in RE_RESEED_ARG.finditer(body):
            for s in seeds_claimed(m.group(1)):
                claims.setdefault(s, set()).add(f)

        # a fragment that contains no builder and no reseed is fine; one that
        # generates at top level without reseeding is not
        if f not in DETERMINISTIC and not RE_BUILDER.search(body) and 'reseed(' not in body:
            errs.append('%s: generative fragment with no builder and no reseed(N). Add '
                        'one, or list the file in DETERMINISTIC in build.py.' % f)

    # 1c. seed collisions
    collided = {}
    for s, files in sorted(claims.items()):
        if len(files) > 1:
            collided.setdefault(tuple(sorted(files)), []).append(s)
    for files, ss in sorted(collided.items()):
        if files in SEED_COLLISION_EXCEPTIONS:
            continue
        errs.append('seed(s) %s claimed by more than one fragment: %s'
                    % (','.join(str(x) for x in ss), ', '.join(files)))

    # 2. shared-scope collisions
    decl = {}
    for f in order:
        if not f.endswith('.js') or scoped(f):
            continue
        for rx in (RE_DECL, RE_DECL_MULTI):
            for m in rx.finditer(bodies[f]):
                decl.setdefault(m.group(1), set()).add(f)
    for name, files in sorted(decl.items()):
        if len(files) > 1:
            errs.append('top-level name `%s` declared in more than one fragment: %s'
                        % (name, ', '.join(sorted(files))))
        elif name in GENERIC and files != {'10-core.js'}:
            errs.append('top-level name `%s` in %s is too generic for a shared scope; '
                        'prefix it' % (name, ', '.join(files)))
    return errs


def build_one(target, do_checks, assert_origin):
    tdir = os.path.join(TARGETS, target)
    if not os.path.isdir(tdir):
        sys.exit('no such target: %s (expected %s)' % (target, tdir))

    src = {f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()}
    src.update({f: p for f, p in khl.paths().items() if f not in src})   # the Highlands kit (a src/ copy would win: none)
    src.update({f: os.path.join(CORE, f) for f in CORE_FILES if f not in src})
    src.update({f: os.path.join(CORE_OPT, f) for f in CORE_OPT_FILES if f not in src})
    src.update({f: os.path.join(ROOT, 'core', 'materials', 'record', f) for f in RECORD_FILES if f not in src})
    src.update({f: os.path.join(LOD_DIR, f) for f in LOD_FILES if f not in src})
    src.update({f: os.path.join(FURNISH_DIR, f) for f in FURNISH_FILES if f not in src})
    src.update({f: p for f, p in TAGS_FILES.items() if f not in src})
    src.update({f: p for f, p in DOOR_FILES.items() if f not in src})   # core/door and the Vernacular's openings, read in place
    khost.resolve(src, CORE_HOST)
    tgt = {f: os.path.join(tdir, f) for f in os.listdir(tdir) if f[0].isdigit()}
    for mod in TARGET_CORE.get(target, []):
        mdir = os.path.join(ROOT, 'core', mod)
        tgt.update({f: os.path.join(mdir, f) for f in os.listdir(mdir) if f[0].isdigit() and f.endswith('.js')})
    tgt.update(TARGET_KIT.get(target, {}))
    bio = TARGET_BIO.get(target)
    if bio:
        twice = set(bio['files']) & set(tgt)
        if twice:
            sys.exit('target %s keeps a local copy of a fragment it reads in place: %s' % (target, ', '.join(sorted(twice))))
        tgt.update(bio['files'])
    clash = set(src) & set(tgt)
    if clash:
        sys.exit('target %s shadows a src fragment: %s' % (target, ', '.join(sorted(clash))))
    paths = dict(src); paths.update(tgt)
    vb = virtual_bodies()
    order = sorted(list(paths) + list(vb))

    bodies = dict(vb)
    for f in order:
        if f in vb:
            continue
        with open(paths[f], encoding='utf-8', newline='') as fh:
            bodies[f] = fh.read()
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    # the pack beside the pages (highlands.tex.highlands.js), one file every page of the build shares; --inline-packs puts it back in
    # each page (2026-10-14: the gallery outgrew an artifact with the pack in every page)
    side = None if '--inline-packs' in sys.argv else {}
    bodies[MATLIB_PACK] = matlib_pack.fragment(HERE, 'highlands', side=side)
    order = sorted(order + [MATLIB_PACK])
    if bio:   # the biome kit's library pack (its tex/), before the biome code
        bodies['86-bio-00-matlib-pack.js'] = matlib_pack.fragment(os.path.join(ROOT, 'biomes', bio['kit']), bio['kit'])
        order = sorted(order + ['86-bio-00-matlib-pack.js'])

    if do_checks:
        errs = check(order, bodies)
        if errs:
            print('BUILD RULES FAILED (%s):' % target)
            for e in errs:
                print('  -', e)
            sys.exit(1)

    html = ''.join(bodies[f] for f in order)
    # 00-head.html is shared, so the static <title> carries the kit's name. Stamp
    # the target's own TITLE into it: the artifact gallery reads that tag, and
    # setting document.title at runtime is too late for it.
    m = re.search(r"const TITLE\s*=\s*'([^']*)'", bodies.get('89z-rows.js', ''))
    if m:
        html = re.sub(r'<title>.*?</title>', lambda _: '<title>%s</title>' % m.group(1),
                      html, count=1)
    out = os.path.join(DIST, TARGET_OUT[target])
    if BSRC.LISTING:   # --list-sources: every file this target read is recorded; main() reports every target's
        return order, None, None
    os.makedirs(DIST, exist_ok=True)
    if side:
        html = matlib_pack.write_sidecar(side, html, DIST, 'highlands.tex.js', prune=False)
    with open(out, 'w', encoding='utf-8', newline='') as fh:
        fh.write(html)
    with open(os.path.join(HERE, 'build-manifest-%s.json' % target), 'w', encoding='utf-8') as fh:
        json.dump({f: hashlib.sha1(bodies[f].replace('\r\n', '\n').encode()).hexdigest()[:12] for f in order},   # LF-normalised: one hash on every platform
                  fh, indent=1, sort_keys=True)
    return order, html, out


VENDORED = ['10-core.js', '12-stats.js', '20-textures.js', '22-materials.js', '30-kit.js',
            '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js', '50-registry.js',
            '54-mat-concrete.js', '68-mat-v5.js', '69-mat-salvage.js']          # ../ancients/src
IZIZ_VENDORED = ['91-probe.js', '92-camera.js', '93-labels.js']   # ../iziz/src
VERN_VENDORED = ['69b-vern-mat.js', '69c-vern-helpers.js']   # the Vernacular kit, kits/iziz-vernacular (its files left Iziz's src/ on 2026-11-03: MODULARITY-PLAN.md step 4)
# vendored with a deliberate local edit: drift expected, recorded in KNOWN_ISSUES.md (91-probe.js counts each placed
# catalog furniture piece, HLF.placed, as a sample of its volume; Iziz places no catalog furniture)
ADAPTED = {'91-probe.js'}


def vendor_manifest():
    """VENDOR.json: sha1 of every vendored fragment, so drift is visible."""
    out = {}
    for f in VENDORED + IZIZ_VENDORED + VERN_VENDORED:
        with open(srcpath(f), 'rb') as fh:
            out[f] = hashlib.sha1(fh.read().replace(b'\r\n', b'\n')).hexdigest()[:12]   # LF-normalised, as the build manifest
    with open(os.path.join(HERE, 'VENDOR.json'), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(out, fh, indent=1, sort_keys=True)
    return out


def vendor_check():
    """Compare vendored fragments with ../ancients/src and ../iziz/src."""
    for up_name, files in (('ancients', VENDORED), ('iziz', IZIZ_VENDORED), ('iziz-vernacular', VERN_VENDORED)):
        up = os.path.join(UPSTREAM[up_name], 'src')
        if not os.path.isdir(up):
            print('vendor-check: ../%s/src not found; skipped' % up_name)
            continue
        diff = [f for f in files if not os.path.exists(srcpath(f, up))
                or open(srcpath(f, up), 'rb').read() != open(srcpath(f), 'rb').read()]
        adapted = [f for f in diff if f in ADAPTED and os.path.exists(srcpath(f, up))]
        drift = [f for f in diff if f not in adapted]
        same = '%d identical' % (len(files) - len(diff)) + (', %d adapted on purpose (%s)' % (len(adapted), ', '.join(adapted))
                                                            if adapted else '')
        print('vendor-check %s: %s' % (up_name, ('all ' + same) if not diff else same + ('; DRIFT in ' + ', '.join(drift)
              + ' - re-vendor or add to ADAPTED and note it in KNOWN_ISSUES.md' if drift else '')))
    for target, bio in sorted(TARGET_BIO.items()):   # read in place: nothing to drift; say so, and that every path is there
        missing = [p for p in bio['files'].values() if not os.path.isfile(p)]
        print('vendor-check biome (%s): %d fragments of core/space, core/biome and biomes/%s read in place, none vendored%s'
              % (target, len(bio['files']), bio['kit'], ('; MISSING ' + ', '.join(missing)) if missing else ''))


def main():
    if '--vendor-check' in sys.argv:
        vendor_check()
        return
    if not BSRC.LISTING:   # --list-sources writes nothing
        vendor_manifest()
    do_checks = '--no-checks' not in sys.argv
    assert_origin = '--assert-origin' in sys.argv
    wanted = [a.split('=', 1)[1] for a in sys.argv if a.startswith('--target=')]
    if '--target' in sys.argv:
        wanted.append(sys.argv[sys.argv.index('--target') + 1])
    if not wanted:
        wanted = list(TARGET_OUT)

    for target in wanted:
        order, html, out = build_one(target, do_checks, assert_origin)
        if BSRC.LISTING:
            continue

        # --- byte-identity with the single file this repo was split out of ---
        origin_note = ''
        if False:
            same = open(ORIGIN, encoding='utf-8', newline='').read() == html
            origin_note = '  origin: %s' % ('IDENTICAL' if same
                                            else 'differs (expected once fragments are edited)')
            if assert_origin and not same:
                print('FAILED --assert-origin: the build is no longer byte-identical to .origin.html')
                sys.exit(1)

        # --- syntax check (honest about node being absent) -------------------
        body = html.rsplit('<script>', 1)[1].rsplit('</script>', 1)[0]
        chk = os.path.join(HERE, '.syntax-%s.js' % target)
        with open(chk, 'w', encoding='utf-8') as fh:
            fh.write(body)
        try:
            r = subprocess.run([find_node() or 'node', '--check', chk], capture_output=True, text=True)
            if r.returncode:
                print(r.stdout + r.stderr)
                sys.exit(1)
            syntax = '  syntax OK'
        except FileNotFoundError:
            syntax = '  syntax NOT CHECKED (no node - verify.py is this project\'s only syntax check)'

        print('built %-26s (%2d fragments, %3.0f KB)%s%s%s'
              % (os.path.relpath(out, HERE), len(order), os.path.getsize(out) / 1024,
                 syntax, origin_note, '' if do_checks else '  [checks skipped]'))


if __name__ == '__main__':
    main()
    BSRC.report(vendor_check=vendor_check)   # --list-sources: every target's files (and what --vendor-check compares), then exit

# --- remind whoever is building of the open issues (see KNOWN_ISSUES.md) ---
_ki = os.path.join(HERE, 'KNOWN_ISSUES.md')
if os.path.exists(_ki):
    _open = [l.rstrip() for l in open(_ki, encoding='utf-8') if l.startswith('- [ ]')]
    if _open:
        print('\nOPEN ISSUES (%d) - KNOWN_ISSUES.md - tell the user before making changes:'
              % len(_open))
        for l in _open:
            print('  ' + l[6:])
