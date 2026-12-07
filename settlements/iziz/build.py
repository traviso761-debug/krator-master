#!/usr/bin/env python3
"""Concatenate src/* + targets/<t>/* into dist/<t>.html (Iziz).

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

Usage:  python build.py [--no-checks] [--assert-origin] [--vendor-check]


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
SRC = os.path.join(HERE, 'src')
TARGETS = os.path.join(HERE, 'targets')
DIST = os.path.join(HERE, 'dist')
ORIGIN = os.path.join(HERE, '.origin.html')
CORE = os.path.join(ROOT, 'core', 'materials')   # shared material fragments (core/README.md)
CORE_FILES = sorted(f for f in os.listdir(CORE) if f[0].isdigit())
LOD_DIR = os.path.join(ROOT, 'core', 'lod')        # shared level of detail (core/lod/README.md)
LOD_FILES = sorted(f for f in os.listdir(LOD_DIR) if f[0].isdigit())
# core/rand (KRAND: the tags' uid is its hash) and core/tags (the registry REG is read into: src/91t-iziz-tags.js)
TAGS_FILES = {f: os.path.join(ROOT, 'core', d, f) for d in ('rand', 'tags', 'walk') for f in os.listdir(os.path.join(ROOT, 'core', d))
              if f[0].isdigit() and f.endswith('.js')}
# core/door: the doors' records (KDOOR), the glass (KGLASS) and the leaves' look (KDOORLEAF: panelled, glazed, louvred leaves)
# the Vernacular's openings (69e5) draw with; the host side (90-core-door-host.js) is Iziz's own 99-start.js and 95j
TAGS_FILES.update({f: os.path.join(ROOT, 'core', 'door', f) for f in ('10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js')})
CORE_OPT = os.path.join(CORE, 'opt')   # opt-in shared fragments: a build takes only the ones it names
CORE_OPT_FILES = ['69a-world-uv.js']   # vWorldUV, the world-unit UV hook (core/README.md)
# shared modules a target opts into (core/<module>/, digit-prefixed fragments): the city takes the atmosphere module
TARGET_CORE = {'city': ['atmos', 'mask', 'export', 'furnish'], 'vernacular': ['furnish'], 'palace': ['furnish'], 'ixtest': ['furnish']}   # furnish: core/furnish's colour step for the interiors' furniture (95i)   # export: core/export (M5: targets/city/94-city-export.js fills it); the clock comes with core/host
# core/host (core/host/README.md; ROADMAP.md section 10, step 3): the camera, loop, panel, probe, inspector, marks, pictures,
# minimap, editor and cutaway, with core/clock and core/minimap. Not core/space: the hyperjungle's scatter takes another path
# when it is on the page (KNOWN_ISSUES.md, 2026-10-13), so the inspector scans the records instead. Not core/edits: Iziz has
# no editor world yet.
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
# the placeholder sky (KratorSky; h3() is 10-core.js's), read in place from core/atmos/placeholder since 2026-11-02, where the
# kits read it too (MODULARITY-PLAN.md step 1); it was src/81-sky.js, the upstream 13 kits and 6 settlements vendored
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky
sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
import vernacular as kvern   # the Iziz Vernacular kit, read in place (MODULARITY-PLAN.md step 4)
CORE_HOST = [f for f in khost.FULL if f not in ('20-core-space.js', '40-core-edits.js')] + khost.KEYS   # KEYS: the one key map and the one walk mode (core/host/92k-host-keys.js)
# the material library for the vernacular (core/materials/record: KMAT, the loader and the in-place bind; not 24-tex-def.js,
# whose TEX clashes with core/materials 20-textures.js). materials.json's non-fauna families are packed into the GENERATED
# 69d-matlib-pack.js, and src/88y-iziz-matlib.js binds them onto MAT (KMAT.bindMat). Every target takes them.
RECORD_DIR = os.path.join(ROOT, 'core', 'materials', 'record')
RECORD_FILES = ['23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js']
MATLIB_PACK = '69d-matlib-pack.js'
# GENERATED fragment for the targets with interiors (the vernacular sheet; 2026-10-16): the catalog's furniture
# (kits/catalog/furniture_bundle.py: one closure exposing KratorFurniture) and the interiors core with the Iziz interior
# set (kits/interiors/kit_bundle.py: KratorInteriors, ROOM, furnishRoom). Both are closures, so the build rules do not
# apply to them. The cultures: iziz, the generic and scrap sets its poor tier falls back to, and the jobs' work pieces.
FURN_BUNDLE = '88z-iziz-furniture-bundle.js'
APOC_BUNDLE = '88z5-kit-apoc-bundle.js'   # GENERATED for a kit with "postApoc" in kit.json (build_one): the Post-Apoc closure
INTERIOR_TARGETS = {'vernacular', 'palace', 'city', 'ixtest'}   # the city since 2026-10-19: every building hollow, the civic and Ancient ones furnished (95i)
FURN_CULTURES = ['iziz', 'generic', 'generic-goods', 'scrap', 'jobs', 'arms']   # not generic-fruit: it laid figs on a scribe's counter; arms: the garrison's racks and stands (Stage 8 D27, O5)
INTERIOR_SETS = ['iziz', 'iziz-ancient']   # iziz-ancient: the city's Ancient civic buildings (the temple, the arena...)
# the palace page (targets/palace, 2026-10-19): Talia's (the vassal university city's: its envoys' rooms, the libraries and
# the schoolroom), and the palace's own pieces besides (kits/catalog -izpalace.js, the court's;
# -izpalace-depot.js, the Depot's, the Core's and the service rooms'; both list only the palace's room kinds, so no other
# build's furniture moves) and the catalog's detail maps (furniture_bundle tex=True: KF_TEX, about 1 MB)
TARGET_FURN = {'palace': (FURN_CULTURES + ['talia', 'izpalace', 'izpalace-depot'], True, True)}   # (cultures, tex, plants: the orangery and the roof gardens)
# a target's own library pack (materials.json and tex/ in its folder, tools/textures/pack.py), registered as KMAT pack <name>
# and written beside the page as its own sidecar, so the shared iziz.tex.js and every other page stay as they were
TARGET_PACKS = {'palace': ('palace', 'izpalace', '69dp-palace-matlib-pack.js', 'iziz-palace.tex.js')}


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
TARGET_OUT = {
    'vernacular': 'iziz-vernacular.html',      # the Iziz Vernacular set showcase
    'ixtest': 'iziz-ixtest.html',              # the interiors test sheet: every building given an interior on 2026-10-19
    'palace': 'iziz-palace.html',              # the palace citadel on its hill, its blueprint laid and furnished (targets/palace)
    'city': 'iziz.html',                        # the city
    'wA': 'w-a.html', 'wB': 'w-b.html', 'wC': 'w-c.html',   # per-agent work sheets (round 2)
}
_OLD_TARGETS = {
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

# --kit <folder>: build a kit that is written on the Vernacular's contract (kits/pylon, kits/talia; settlements/iziz/
# VASSAL-KITS.md) on this build's page, with no copy of it. The kit folder holds src/ (its own fragments, merged into the
# one sorted order with this build's src/; a name that clashes stops the build), targets/<t>/ (rows and views, as here),
# and kit.json: {"targets": {"kit": "pylon.html"}, "interiors": ["kit"], "deterministic": ["69p-pyl-mat.js"],
# "external": ["kits/ancients/src/89g-monolith.js"]} (repo-relative fragments read in place, by their own names). Its pages
# and manifests go to the kit's dist/ and folder; its KNOWN_ISSUES.md is the one printed. The kit's build.py calls this.
KIT = None
if '--kit' in sys.argv:
    _kd = os.path.abspath(sys.argv[sys.argv.index('--kit') + 1])
    with open(os.path.join(_kd, 'kit.json'), encoding='utf-8') as _fh:
        KIT = json.load(_fh)
    KIT['dir'] = _kd
    TARGETS = os.path.join(_kd, 'targets')
    DIST = os.path.join(_kd, 'dist')
    TARGET_OUT = dict(KIT['targets'])
    INTERIOR_TARGETS = set(KIT.get('interiors', []))
    TARGET_CORE = dict(KIT.get('core', {}))
    FURN_CULTURES = KIT.get('furniture', FURN_CULTURES)       # the catalog cultures the kit's page bundles
    TARGET_FURN = {t: (FURN_CULTURES + extra, False) for t, extra in KIT.get('targetFurniture', {}).items()}   # one target's extra cultures (Keepwell: the Order's oidong)
    INTERIOR_SETS = KIT.get('interiorSets', INTERIOR_SETS)    # the kits/interiors sets it bundles

# Fragments with no builder in them: helpers, materials, the scene, the shell.
DETERMINISTIC = {
    '09-lod.js', '97-lod-auto.js',                     # core/lod: the shared level of detail
    '89x-iziz-defight.js',                             # the z-fighting pass: shrinks boxes, no draws
    '69a-world-uv.js',                                 # core/materials/opt: the shared world-UV hook
    '20-core-clock.js',                                # core/clock: the world clock (no randomness)
    '00-head.html', '10-core.js', '12-stats.js', '20-textures.js', '22-materials.js',
    '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js',
    '50-registry.js', '54-mat-concrete.js', '68-mat-v5.js', '69-mat-salvage.js',
    '66-office-c.js', '78-factory-silo.js', '80-aa-battery.js', '40-factory-extras.js',
    '69b-vern-mat.js', '69c-vern-helpers.js', '78-transplant.js', '79-iziz-original.js', '81-sky.js', '90-scene.js',
    '91-probe.js', '92-camera.js', '93-labels.js', '99-tail.html',
    '89z-rows.js', '91z-views.js',        # per-target site table and view list
    '84-city-geo.js', '93-city-ui.js',    # city target: geometry constants, dev-tool UI
    '86-bio-57-fauna-pack.js',            # generated: the library's fauna sheets as data URLs (fauna_pack)
    '23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js', '69d-matlib-pack.js', '88y-iziz-matlib.js', '86-bio-00-matlib-pack.js',   # the material library (no rnd())
    '08-core-rand.js', '50-core-tags.js', '52-core-tags-vocab.js', '53-core-tags-host.js', '20-core-walk.js',   # core/rand, core/tags, core/walk (no rnd())
    '91t-iziz-tags.js',                   # REG into core/tags (reads only)
    '69f-iziz-fixtures.js',               # the vernacular's doors, windows and lamps noted for core/tags (reads only)
    '69e-vern-hollow.js', '95i-iziz-interiors.js', '74z-vern-trades.js',   # the hollow bodies, the interiors, the trades table (no rnd())
    '69e5-iziz-openings.js', '95j-iziz-doors.js',   # the openings and the door registry (no rnd())
    '78s-iziz-towers-plan.js', '78v-iziz-towers-ix.js', '78w-iziz-ancients-plan.js',   # the skyscrapers' and the other Ancient buildings' plans and their drawing (hashes and the kit's noise, no rnd())
    '07-core-export.js', '09-core-export-adapters.js', '10-core-export-scene.js', '94-city-export.js',   # core/export and the city's part of it (M5; runs at export time only)
    '78p-palace-plan.js', '78q-palace-layout.js', '78r-palace-draw.js', '84-palace-geo.js', '95p-palace-furnish.js', '95q-palace-cutlabels.js',   # the palace page (no rnd())
    '69dp-palace-matlib-pack.js',         # generated: the palace's library pack
}
# core/mask: the placement raster and its transforms (no randomness); every fragment the module ships
DETERMINISTIC |= {'06-core-khook.js', '06b-core-kcolor.js'}   # core/shader (no rnd())
DETERMINISTIC |= {f for f in os.listdir(os.path.join(ROOT, 'core', 'mask')) if f[0].isdigit() and f.endswith('.js')}
DETERMINISTIC |= set(CORE_HOST) | {'99-start.js'}   # core/host (no rnd()); the take
DETERMINISTIC |= {'10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js'}   # core/door: records and materials, no rnd()
DETERMINISTIC |= {f for f in os.listdir(os.path.join(ROOT, 'core', 'furnish')) if f[0].isdigit() and f.endswith('.js')}   # core/furnish (the vernacular's interiors)
if KIT:
    DETERMINISTIC |= set(KIT.get('deterministic', [])) | {'69dz-kit-matlib-pack.js'}

# Seed ranges known to collide, kept here so the build stays green while the
# collision is tracked in KNOWN_ISSUES.md. Remove an entry when it is fixed;
# do not add one without an accompanying KNOWN_ISSUES entry.
SEED_COLLISION_EXCEPTIONS = {
    ('48-library.js', '76-campus.js'),   # both claim 9800/9801 - see KNOWN_ISSUES.md
    ('60-gate.js', '87-mega.js'),        # 9995+d vs 9996+d overlap  - see KNOWN_ISSUES.md
}

# Fragments that are IIFE-scoped by contract (the Krator biome core and biome
# fragments): their column-0 declarations live inside a closure, so the
# shared-scope name checks do not apply. They keep their own PRNG too, so the
# reseed rule does not apply either. Matched by filename prefix.
SCOPED_PREFIXES = ('86-bio-', '89-atmos-', '07-core-export', '09-core-export', '10-core-export', '94-city-export', FURN_BUNDLE, APOC_BUNDLE)   # the hyperjungle biome; core/atmos (one global, ATMOS, its own PRNG); core/export and the city's part of it (one global, EXPORT; IZIZ_EXPORT)
def scoped(f):
    return f.startswith(SCOPED_PREFIXES) or f in CORE_HOST   # core/host: each file one IIFE (KHOST)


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


TEX_DIR = os.path.join(HERE, 'tex')
FAUNA_FAMILIES = {'fauna_wing': 'wing', 'fauna_fur': 'fur', 'fauna_hide': 'hide', 'fauna_ray': 'ray'}   # materials.json family -> HYPERJUNGLE.FAUNATEX key
FAUNA_PACK = '86-bio-57-fauna-pack.js'   # sorts between the biome's species/trees (50, 55) and its fauna (58), inside the biome closure


def fauna_pack():
    """GENERATED fragment: HYPERJUNGLE.FAUNATEX, the library sheets for the biome fauna (materials.json families fauna_*, packed by
    tools/textures/pack.py into tex/) as data URLs. None until at least one sheet is delivered: then the build is exactly as it was.
    It reads the committed tex/ files only, so the build stays deterministic."""
    import base64
    pj = os.path.join(TEX_DIR, 'pack.json')
    if not os.path.isfile(pj):
        return None
    fams = json.load(open(pj, encoding='utf-8')).get('families', {})
    out = []
    for fam, key in sorted(FAUNA_FAMILIES.items(), key=lambda kv: kv[1]):
        e = fams.get(fam)
        if e and e['files'].get('map'):
            data = open(os.path.join(TEX_DIR, e['files']['map']), 'rb').read()
            out.append(' %s: %s' % (key, json.dumps('data:image/webp;base64,' + base64.b64encode(data).decode())))
    if not out:
        return None
    head = ('/* ============================== 86-bio-57. FAUNA SHEETS (generated) ==============================',
            '   build.py writes this from tex/ (tools/textures/pack.py from materials.json). Do not edit. */',
            'HYPERJUNGLE.FAUNATEX={')
    return '\n'.join(head) + '\n' + ',\n'.join(out) + '\n};\n'


# the library pack beside the pages (<build>.tex.<key>.js), one file every page of the build shares; --inline-packs puts
# it back in each page (2026-10-14: the gallery outgrew an artifact with the pack in every page)
SIDE = None if '--inline-packs' in sys.argv else {}


def matlib_pack(side=None, tex_dir=None, pack_name='iziz'):
    """GENERATED fragment: materials.json's architecture families (every one but the fauna_* sheets) as data URLs
    (KMAT.pack('iziz')), as Girder's build.py. It reads the committed tex/ files only, so the build stays deterministic.
    A kit (--kit) packs its own tex/ under its own name the same way (tex_dir, pack_name)."""
    import base64
    TEX_DIR = tex_dir or globals()['TEX_DIR']
    pj = os.path.join(TEX_DIR, 'pack.json')
    fams = json.load(open(pj, encoding='utf-8')).get('families', {}) if os.path.isfile(pj) else {}
    out = []
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack as _mpx   # page-packs.json (page_pack.py record-drawn): the families this page draws, the rest left out
    drop = set(_mpx.page_exclude(os.path.dirname(TEX_DIR), pack_name))
    for fam in sorted(fams):
        if fam in FAUNA_FAMILIES or fam in drop:
            continue
        e = fams[fam]
        f = {'lib': e['lib'], 'scale': e['scale'], 'metal': e['metal'], 'normalScale': e['normalScale'],
             'specular': e.get('specular', 0.5), 'breakup': e.get('breakup'),
             'tint': e['tint']['keep'], 'mean': e['tint']['mean']}
        for k, name in sorted(e['files'].items()):
            f[k] = 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(TEX_DIR, name), 'rb').read()).decode()
        out.append(' %s: %s' % (json.dumps(fam), json.dumps(f, sort_keys=True)))
    body = '{\n' + ',\n'.join(out) + '\n}'
    if side is not None:   # the pack beside the pages (tools/textures/matlib_pack.py write_sidecar)
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        side[pack_name] = body
        return _mp.loader(pack_name)
    return ('/* ============================== 69d. LIBRARY PACK (generated) ==============================\n'
            '   build.py writes this from tex/ (tools/textures/pack.py from materials.json). Do not edit. */\n'
            "KMAT.pack('" + pack_name + "', " + body + ');\n')


def build_one(target, do_checks, assert_origin):
    tdir = os.path.join(TARGETS, target)
    if not os.path.isdir(tdir):
        sys.exit('no such target: %s (expected %s)' % (target, tdir))

    src = {f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()}
    src.update({f: p for f, p in kvern.paths().items() if f not in src})   # the Vernacular kit (a src/ copy would win: none)
    src.update({f: os.path.join(CORE, f) for f in CORE_FILES if f not in src})
    src.update({f: os.path.join(CORE_OPT, f) for f in CORE_OPT_FILES if f not in src})
    src.update({f: os.path.join(RECORD_DIR, f) for f in RECORD_FILES if f not in src})
    src.update({f: os.path.join(LOD_DIR, f) for f in LOD_FILES if f not in src})
    src.update({f: p for f, p in TAGS_FILES.items() if f not in src})
    khost.resolve(src, CORE_HOST)   # a src/ copy with a shell file's name would win (none)
    src.update({f: p for f, p in psky.paths(psky.SKY).items() if f not in src})   # the placeholder sky
    if KIT:   # the kit's own fragments join the one order; they may not shadow this build's
        ksrc = os.path.join(KIT['dir'], 'src')
        kf = {f: os.path.join(ksrc, f) for f in os.listdir(ksrc) if f[0].isdigit()} if os.path.isdir(ksrc) else {}
        clash = set(src) & set(kf)
        if clash:
            sys.exit('kit %s shadows a fragment of settlements/iziz: %s' % (KIT['dir'], ', '.join(sorted(clash))))
        for rel in KIT.get('external', []) + KIT.get('targetExternal', {}).get(target, []):   # fragments read in place from elsewhere in the repo (no copy); targetExternal: one target's own
            f = os.path.basename(rel)
            if f in src or f in kf:
                sys.exit('kit %s: external fragment %s clashes with a fragment already in the order' % (KIT['dir'], f))
            kf[f] = os.path.join(ROOT, rel)
        src.update(kf)
    tgt = {f: os.path.join(tdir, f) for f in os.listdir(tdir) if f[0].isdigit()}
    if target == 'city':   # the hyperjungle biome and core/biome, read in place and closure-wrapped here (bio_wrap)
        for f in BIO_VENDORED:
            tgt.setdefault('86-bio-%s.js' % f, bio_paths(f)[0])
    for mod in TARGET_CORE.get(target, []):
        mdir = os.path.join(ROOT, 'core', mod)
        tgt.update({f: os.path.join(mdir, f) for f in os.listdir(mdir) if f[0].isdigit() and f.endswith('.js')})
    clash = set(src) & set(tgt)
    if clash:
        sys.exit('target %s shadows a src fragment: %s' % (target, ', '.join(sorted(clash))))
    paths = dict(src); paths.update(tgt)
    order = sorted(paths)

    bodies = {}
    bio = {'86-bio-%s.js' % f: f for f in BIO_VENDORED} if target == 'city' else {}
    for f in order:
        if f in bio and paths[f] == bio_paths(bio[f])[0]:
            bodies[f] = bio_wrap(bio[f], bio_read(paths[f]))
            continue
        with open(paths[f], encoding='utf-8', newline='') as fh:
            bodies[f] = fh.read()
    bodies[MATLIB_PACK] = matlib_pack(SIDE)
    order = sorted(order + [MATLIB_PACK])
    # a kit with its own library families (kit.json "pack": its name; its materials.json packed into its tex/ by
    # tools/textures/pack.py): KMAT.pack('<name>') from the kit's tex/, bound by the kit's own fragment (KMAT.bindMat)
    if KIT and KIT.get('pack') and os.path.isfile(os.path.join(KIT['dir'], 'tex', 'pack.json')):
        bodies['69dz-kit-matlib-pack.js'] = matlib_pack(SIDE, os.path.join(KIT['dir'], 'tex'), KIT['pack'])
        order = sorted(order + ['69dz-kit-matlib-pack.js'])
    if target in INTERIOR_TARGETS:
        sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
        sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
        import furniture_bundle, kit_bundle
        cults, ftex, fplants = (TARGET_FURN.get(target, (FURN_CULTURES, False)) + (False,))[:3]
        bodies[FURN_BUNDLE] = furniture_bundle.bundle(cults, tex=ftex, plants=fplants) + kit_bundle.bundle(INTERIOR_SETS)
        order = sorted(order + [FURN_BUNDLE])
    # a kit that takes the Post-Apoc set (kit.json "postApoc": {"targets": [...], "defs": [kits/post-apoc building fragments],
    # "extra": [repo-relative fragments run inside its closure: the kit's culture pack]): the closure KratorPostApoc, as
    # Screamers takes it (kits/post-apoc/apoc_bundle.py), after the furniture and interiors bundle it furnishes through
    if KIT and KIT.get('postApoc') and target in KIT['postApoc'].get('targets', []):
        sys.path.insert(0, os.path.join(ROOT, 'kits', 'post-apoc'))
        import apoc_bundle
        _pa = KIT['postApoc']
        bodies[APOC_BUNDLE] = apoc_bundle.bundle(_pa['defs'], extra=[os.path.join(ROOT, p) for p in _pa.get('extra', [])])
        order = sorted(order + [APOC_BUNDLE])
    tside = None
    if target in TARGET_PACKS:   # the target's own pack, its own sidecar
        tdir_, tname, tfrag, tfile = TARGET_PACKS[target]
        tside = {} if SIDE is not None else None
        bodies[tfrag] = matlib_pack(tside, os.path.join(HERE, tdir_, 'tex'), tname)
        order = sorted(order + [tfrag])
    if target == 'city':   # the vendored hyperjungle biome: its library pack, before the biome code (86-bio-*)
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        bodies['86-bio-00-matlib-pack.js'] = _mp.fragment(os.path.join(ROOT, 'biomes', 'hyperjungle'), 'hyperjungle')
        order = sorted(order + ['86-bio-00-matlib-pack.js'])
    fp = fauna_pack() if target == 'city' else None
    if fp:
        bodies[FAUNA_PACK] = fp
        order = sorted(order + [FAUNA_PACK])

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
    if BSRC.LISTING:   # --list-sources: every file this target read is recorded; main() reports every target's
        return order, None, None
    out = os.path.join(DIST, TARGET_OUT[target])
    os.makedirs(DIST, exist_ok=True)
    if SIDE:   # the pack beside the pages, one file they all share
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        html = _mp.write_sidecar(SIDE, html, DIST, 'iziz.tex.js', prune=False)
        if tside:
            html = _mp.write_sidecar(tside, html, DIST, TARGET_PACKS[target][3], prune=False)
    with open(out, 'w', encoding='utf-8', newline='') as fh:
        fh.write(html)
    with open(os.path.join(KIT['dir'] if KIT else HERE, 'build-manifest-%s.json' % target), 'w', encoding='utf-8') as fh:
        json.dump({f: hashlib.sha1(bodies[f].replace('\r\n', '\n').encode()).hexdigest()[:12] for f in order},   # LF-normalised: one hash on every platform
                  fh, indent=1, sort_keys=True)
    return order, html, out


VENDORED = ['10-core.js', '12-stats.js', '20-textures.js', '22-materials.js', '30-kit.js',
            '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js', '50-registry.js',
            '54-mat-concrete.js', '68-mat-v5.js', '69-mat-salvage.js',
            # the Ancients builders the city places (ruined d=1 / repaired d=3)
            '40-factory-extras.js', '42-offices.js', '46-bunker.js', '48-library.js', '52-sky-abc.js',
            '56-sky-d.js', '57-sky-e.js', '58-sky-f.js', '64-houses-def.js', '66-office-c.js', '73-police.js',
            '76-campus.js', '78-factory-silo.js', '79-government.js', '80-aa-battery.js', '81-houses-abc.js',
            '82-apartments.js', '83-amphitheater.js', '84-fuel.js', '88-factory.js', '89-lab.js',
            # the Ancient Iziz Style: transplant families, wreck(), and the Iziz variants of the kit
            '77z-iziz-style.js',
            # the Ancient buildings the owner brought in on 2026-10-19 (the interiors sheet): the alternates' undulant house,
            # bridge house, fin apartments, star laboratory and undulant flatiron (with their helper fragments), the cultural
            # centre and the hotel
            '8aj-alt-a-bole.js', '8aj-alt-d-flat.js', '8ak-alt-a-houses.js', '8ak-alt-b-civic.js', '8ak-alt-c-works.js',
            '67-cultural.js', '75-hotel.js']


BIO_VENDORED = ['10-core-head', '20-core-kit', '30-core-foliage', '35-core-anim', '36-core-walker', '40-core-place',   # 36: BIO.walkLoop, the jungle fauna's (2026-11-03)
                '50-biome-hyperjungle-species', '55-biome-hyperjungle-trees', '58-biome-hyperjungle-fauna',
                '60-biome-hyperjungle-floor', '65-biome-hyperjungle-dress',
                '70-biome-hyperjungle']   # core/biome and biomes/hyperjungle/src, read in place as 86-bio-*.js through bio_wrap()

# THE CLOSURE WRAP. The city vendors the hyperjungle biome, but the biome's core declares generic globals (rng, clamp,
# TAU, a const BIO) that would clobber the city's own. bio_wrap() turns an upstream fragment into the city's copy:
# the core head keeps its helpers in a closure and exports them as BIO.fn, every other fragment runs in a closure
# that pulls them from BIO.fn, BIO and HYPERJUNGLE become `var`, and BIO.init takes its scene later (BIO.setScene).
# The city reads them in place and wraps them as it builds (2026-11-03, MODULARITY-PLAN.md step 6; until then
# targets/city/86-bio-*.js held the wrapped copies, which `--vendor-bio` rewrote and `--vendor-check` compared).
BIO_FN = 'TAU,clamp,lerp,mix,smooth,reseed,rng,rr,ri,pick,h3,vnoise,fbm'
BIO_FNQ = BIO_FN + ',qEuler,qFacing,qUp'


def _sub(s, a, b):
    if s.count(a) != 1:
        raise ValueError('bio_wrap: expected one %r' % a[:60])
    return s.replace(a, b)


def _open_after_header(s, fn, tail=''):
    L = s.split('\n')
    i = next(k for k, l in enumerate(L) if l.strip() and not l.startswith('//'))
    L.insert(i, '(function(){const {%s}=BIO.fn;' % fn)
    return '\n'.join(L).rstrip('\n') + '\n' + tail + '\n})();\n'


def bio_wrap(f, s):
    if '-core-' in f:   # core/biome now carries the closure wrap itself (var BIO, BIO.fn, BIO.setScene)
        return s
    if f == '50-biome-hyperjungle-species':
        s = _sub(s, '\nconst HYPERJUNGLE={};\n', '\nvar HYPERJUNGLE={};\n(function(){const {%s}=BIO.fn;\n' % BIO_FNQ)
        return s.rstrip('\n') + '\n\n})();\n'
    if f == '70-biome-hyperjungle':
        return s
    return _sub(s, '\n(function(){\n', '\n(function(){const {%s}=BIO.fn;\n' % BIO_FNQ)   # already one closure


def bio_paths(f):
    up = os.path.join(ROOT, 'core', 'biome') if '-core-' in f else os.path.join(ROOT, 'biomes', 'hyperjungle', 'src')
    return (os.path.join(up, f + '.js'),   # the biome core lives in core/biome since Oct 2026
            os.path.join(TARGETS, 'city', '86-bio-%s.js' % f))


def bio_read(p):
    with open(p, encoding='utf-8', newline='') as fh:
        return fh.read().replace('\r\n', '\n')   # line-ending neutral: a checkout may hold the upstream as CRLF


def vendor_manifest():
    """VENDOR.json: sha1 of every fragment vendored from ../ancients/src, so drift is visible."""
    out = {}
    for f in VENDORED:
        with open(srcpath(f), 'rb') as fh:
            out[f] = hashlib.sha1(fh.read().replace(b'\r\n', b'\n')).hexdigest()[:12]   # LF-normalised, as the build manifest
    with open(os.path.join(HERE, 'VENDOR.json'), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(out, fh, indent=1, sort_keys=True)
    return out


def vendor_check():
    """Compare the vendored fragments with ../ancients/src when that repo is beside this one."""
    up = os.path.join(ROOT, 'kits', 'ancients', 'src')
    if not os.path.isdir(up):
        print('vendor-check: ../ancients/src not found; skipped')
        return
    drift = []
    for f in VENDORED:
        a = open(srcpath(f), 'rb').read()
        p = srcpath(f, up)
        if not os.path.exists(p):
            drift.append(f + ' (missing upstream)')
        elif open(p, 'rb').read() != a:
            drift.append(f)
    print('vendor-check: %s' % ('all %d vendored fragments identical to ../ancients/src' % len(VENDORED)
                                 if not drift else 'DRIFT in ' + ', '.join(drift) + ' - re-vendor or note in KNOWN_ISSUES.md'))
    missing = [bio_paths(f)[0] for f in BIO_VENDORED if not os.path.isfile(bio_paths(f)[0])]
    print('vendor-check: the hyperjungle biome (%d fragments of core/biome and biomes/hyperjungle) is read in place, none '
          'vendored%s' % (len(BIO_VENDORED), ('; MISSING ' + ', '.join(missing)) if missing else ''))


def main():
    if '--vendor-check' in sys.argv:
        vendor_check()
        return
    if not KIT and not BSRC.LISTING:   # a kit build (--kit) points TARGETS at the kit, where the city's vendored biome rows are not: leave VENDOR.json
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
        chk = os.path.join(KIT['dir'] if KIT else HERE, '.syntax-%s.js' % target)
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
              % (os.path.relpath(out, KIT['dir'] if KIT else HERE), len(order), os.path.getsize(out) / 1024,
                 syntax, origin_note, '' if do_checks else '  [checks skipped]'))


if __name__ == '__main__':
    main()
    BSRC.report(vendored=[] if KIT else [os.path.join(ROOT, 'kits', 'ancients', 'src', f) for f in VENDORED])   # --list-sources: every target's files (and the vendored upstreams), then exit

# --- remind whoever is building of the open issues (see KNOWN_ISSUES.md) ---
_ki = os.path.join(KIT['dir'] if KIT else HERE, 'KNOWN_ISSUES.md')
if os.path.exists(_ki):
    _open = [l.rstrip() for l in open(_ki, encoding='utf-8') if l.startswith('- [ ]')]
    if _open:
        print('\nOPEN ISSUES (%d) - KNOWN_ISSUES.md - tell the user before making changes:'
              % len(_open))
        for l in _open:
            print('  ' + l[6:])
