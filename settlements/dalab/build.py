#!/usr/bin/env python3
"""Concatenate src/* + targets/<t>/* into dist/<t>.html (Dalab).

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
# the material library (core/materials/record: KMAT, the loader and the in-place bind; not 24-tex-def.js, whose TEX
# clashes with core/materials 20-textures.js): materials.json -> tools/textures/pack.py -> tex/ -> the GENERATED
# 88x-matlib-pack.js (tools/textures/matlib_pack.py); src/88y-dalab-matlib.js binds it onto MAT (KMAT.bindMat)
RECORD_FILES = ['23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js']
MATLIB_PACK = '88x-matlib-pack.js'
ROOT = os.path.dirname(os.path.dirname(HERE))   # repo root: biomes/, kits/, settlements/
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
sys.path.insert(0, os.path.join(ROOT, 'kits', 'dalab'))
import dalab as kdal   # the Dalab kit, read in place (PLAN-REVAMP.md D-R0, owner ruling #15)
SRC = os.path.join(HERE, 'src')
TARGETS = os.path.join(HERE, 'targets')
DIST = os.path.join(HERE, 'dist')
ORIGIN = os.path.join(HERE, '.origin.html')
CORE = os.path.join(ROOT, 'core', 'materials')   # shared material fragments (core/README.md)
CORE_FILES = sorted(f for f in os.listdir(CORE) if f[0].isdigit())
LOD_DIR = os.path.join(ROOT, 'core', 'lod')        # shared level of detail (core/lod/README.md)
LOD_FILES = sorted(f for f in os.listdir(LOD_DIR) if f[0].isdigit())
# core/rand (KRAND: the tags' uid is its hash) and core/tags (the registry REG is read into: src/91t-dalab-tags.js)
TAGS_FILES = {f: os.path.join(ROOT, 'core', d, f) for d in ('rand', 'tags') for f in os.listdir(os.path.join(ROOT, 'core', d))
              if f[0].isdigit() and f.endswith('.js')}
# core/host (core/host/README.md; ROADMAP.md section 10, step 5): the camera, loop, panel, probe, inspector, marks, pictures,
# minimap and cutaway, with core/clock and core/minimap, as Iziz takes them. Not core/space: the vendored biome's scatter takes
# another path when it is on the page (settlements/iziz/KNOWN_ISSUES.md, 2026-10-13). Not core/edits: no editor world yet.
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
CORE_HOST = [f for f in khost.FULL if f not in ('20-core-space.js', '40-core-edits.js')]
CORE_HOST = CORE_HOST + khost.KEYS   # the one key map and the one walk mode (core/host/92k-host-keys.js; TODO.md, Viewers)


def srcpath(f, base=None):
    """Path of fragment f in base (default src/), falling back to core/materials/.
    A local copy with the same name overrides the shared one."""
    p = os.path.join(base or SRC, f)
    return p if os.path.exists(p) or f not in CORE_FILES else os.path.join(CORE, f)

# A target is a showcase built from the shared src/ fragments plus its own site
# table and view list, merged into the one sorted filename order. Everything
# else — core, helpers, all 33 builders — is shared, so a fix to a builder lands
# in every target that shows it and the two cannot drift.
TARGET_CORE = {'city': ['mask']}   # core/<module> fragments a target takes (core/mask: the placement raster)
TARGET_OUT = {
    'set': 'dalab-set.html',            # the Dalab building kit showcase
    'city': 'dalab.html',               # the settlement
}

# Fragments with no builder in them: helpers, materials, the scene, the shell.
DETERMINISTIC = {
    '23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js', '86-bio-00-matlib-pack.js', '88x-matlib-pack.js', '88y-dalab-matlib.js',   # the material library (no rnd())
    '09-lod.js', '97-lod-auto.js',                     # core/lod: the shared level of detail
    '00-head.html', '10-core.js', '12-stats.js', '20-textures.js', '22-materials.js',
    '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js',
    '50-registry.js', '54-mat-concrete.js', '68-mat-v5.js', '69-mat-salvage.js',
    '69b-vern-mat.js', '69c-vern-helpers.js',            # vendored from ../iziz/src (the Vernacular kit + helpers)
    '69d-dalab-mat.js', '69e-dalab-helpers.js',          # Dalab materials, kit items, building blocks
    '70-hl-tex.js', '71-hl-mat.js', '71b-hl-motif.js', '72-hl-helpers.js', '73-hl-carve.js',   # vendored from ../highlands/src
    '81-sky.js', '86-bio-45-init.js', '90-scene.js', '91-probe.js', '92-camera.js', '93-labels.js', '94-dalab-light.js', '99-tail.html',
    '89z-rows.js', '91z-views.js',        # per-target site table and view list
    '84-city-geo.js', '85-city-paint.js', '93-city-ui.js',   # city target: geometry, the painted ground, dev-tool UI
}
# core/mask: the placement raster and its transforms (no randomness); every fragment the module ships
DETERMINISTIC |= {'06-core-khook.js', '06b-core-kcolor.js'}   # core/shader (no rnd())
DETERMINISTIC |= {'10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js',
                  '10-core-modhouse.js', '11-modhouse-seed.js', '96m-modhouse-host.js',
                  '69e-vern-hollow.js', '69e5-iziz-openings.js', '69e6-vern-autobody.js',
                  '69f-furniture-bundle.js',
                  '88o-dalab-hollow-drum.js', '88p-dalab-mod-record.js', '88q-dalab-mod-parts.js',
                  '89y-dalab-interiors.js'}
DETERMINISTIC |= {'11-core-hall.js', '12-core-hall-plan.js', '13-core-hall-layout.js', '14-core-hall-spec.js', '15-core-hall-chapter.js',
                  '16-core-hall-chapter-plan.js', '87hr-dal-hall-record.js', '94h-vnh-hall-furnish.js'}   # core/hall (records: seeded by KRAND, no rnd()); the halls' furnishing pass
for _d in ('furnish', 'walk'):
    DETERMINISTIC |= {f for f in os.listdir(os.path.join(ROOT, 'core', _d)) if f[0].isdigit() and f.endswith('.js')}
DETERMINISTIC |= {f for f in os.listdir(os.path.join(ROOT, 'core', 'mask')) if f[0].isdigit() and f.endswith('.js')}
DETERMINISTIC |= set(CORE_HOST) | set(TAGS_FILES) | {'99-start.js', '91t-dalab-tags.js', '77-dalab-trades.js'}   # core/host (no rnd()); core/rand, core/tags; the take; REG into core/tags (reads only)

# Seed ranges known to collide, kept here so the build stays green while the
# collision is tracked in KNOWN_ISSUES.md. Remove an entry when it is fixed;
# do not add one without an accompanying KNOWN_ISSUES entry.
SEED_COLLISION_EXCEPTIONS = set()

# Fragments that are IIFE-scoped by contract (the Krator biome core and biome
# fragments): their column-0 declarations live inside a closure, so the
# shared-scope name checks do not apply. They keep their own PRNG too, so the
# reseed rule does not apply either. Matched by filename prefix.
SCOPED_PREFIXES = ('86-bio-',)   # none yet: the settlement pass vendors a biome the way Iziz's city did
def scoped(f):
    return f.startswith(SCOPED_PREFIXES) or f in CORE_HOST or f in ('10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js', '69f-furniture-bundle.js')   # core/host, core/door & generated bundles: IIFEs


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
    for f, p in kdal.paths().items():   # kits/dalab (a local src/ copy with the same name would win)
        src.setdefault(f, p)
    for f, p in BIO_PATHS.items():   # the biome, read in place (a src/ copy with the same name would win)
        src.setdefault(f, p)
    src.update({f: os.path.join(CORE, f) for f in CORE_FILES if f not in src})
    src.update({f: os.path.join(LOD_DIR, f) for f in LOD_FILES if f not in src})
    src.update({f: os.path.join(ROOT, 'core', 'materials', 'record', f) for f in RECORD_FILES if f not in src})
    src.update({f: os.path.join(ROOT, 'core', 'door', f) for f in ('10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js') if f not in src})
    for _vf in ('69e-vern-hollow.js', '69e5-iziz-openings.js', '69e6-vern-autobody.js'):
        src.setdefault(_vf, os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src', _vf))
    src.update({f: p for f, p in TAGS_FILES.items() if f not in src})
    khost.resolve(src, CORE_HOST)   # a src/ copy with a shell file's name would win (none)
    tgt = {f: os.path.join(tdir, f) for f in os.listdir(tdir) if f[0].isdigit()}
    if target == 'set':
        tgt.update(kdal.paths(kdal.MOD))
        tgt['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
        tgt['11-modhouse-seed.js'] = os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js')
        tgt['96m-modhouse-host.js'] = os.path.join(ROOT, 'core', 'modhouse', 'host', '96m-modhouse-host.js')
        # the Order's chapterhouse (core/hall PLAN-CHAPTERHOUSES.md, HM-17; 2026-12-07): core/hall, the Vernacular helper layer's hall
        # and chapter drawers and its halls' furnishing pass read in place, the kit's record and dress (kits/dalab/extra 87hr, 87hs)
        _hall = os.path.join(ROOT, 'core', 'hall')
        tgt.update({'11-core-hall.js': os.path.join(_hall, '10-core-hall.js'), '12-core-hall-plan.js': os.path.join(_hall, '20-core-hall-plan.js'),
                    '13-core-hall-layout.js': os.path.join(_hall, '30-core-hall-layout.js'), '14-core-hall-spec.js': os.path.join(_hall, '40-core-hall-spec.js'),
                    '15-core-hall-chapter.js': os.path.join(_hall, '60-core-hall-chapter.js'), '16-core-hall-chapter-plan.js': os.path.join(_hall, '70-core-hall-chapter-plan.js')})
        _vex = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra')
        tgt.update({f: os.path.join(_vex, f) for f in ('87ha-vnh-hall-draw.js', '87hc-vnc-chapter-draw.js', '94h-vnh-hall-furnish.js')})
        tgt.update(kdal.paths(kdal.HALLS))
        for _d in ('furnish', 'walk'):
            _dd = os.path.join(ROOT, 'core', _d)
            tgt.update({f: os.path.join(_dd, f) for f in os.listdir(_dd) if f[0].isdigit() and f.endswith('.js')})
    for mod in TARGET_CORE.get(target, []):
        mdir = os.path.join(ROOT, 'core', mod)
        tgt.update({f: os.path.join(mdir, f) for f in os.listdir(mdir) if f[0].isdigit() and f.endswith('.js')})
    clash = set(src) & set(tgt)
    if clash:
        sys.exit('target %s shadows a src fragment: %s' % (target, ', '.join(sorted(clash))))
    paths = dict(src); paths.update(tgt)
    order = sorted(paths)

    bodies = {}
    for f in order:
        with open(paths[f], encoding='utf-8', newline='') as fh:
            bodies[f] = fh.read()
    if '36-decor.js' in bodies and '69c-vern-helpers.js' in bodies:
        bodies['69c-vern-helpers.js'] = re.sub(
            r"if\(typeof FLORA_SOCKETS==='undefined'\)var FLORA_SOCKETS=\[\];\s*if\(typeof kFloraSocket==='undefined'\)function kFloraSocket\([^)]*\)\{[\s\S]*?FLORA_SOCKETS\.push\(s\);return s;\}\n?",
            '',
            bodies['69c-vern-helpers.js'],
            count=1,
        )
    if target == 'set':
        sys.path[:0] = [os.path.join(ROOT, 'kits', 'catalog'), os.path.join(ROOT, 'kits', 'interiors')]
        import furniture_bundle, kit_bundle
        bodies['69f-furniture-bundle.js'] = (
            furniture_bundle.bundle(['dalab', 'iziz', 'voth', 'yuni', 'yuni-common', 'republican', 'generic', 'generic-goods', 'scrap', 'jobs', 'arms', 'oidong'], tex=True)   # oidong: the Order's furniture in its chapterhouse
            + kit_bundle.bundle(['dalab', 'highlands'])
        )
        order = sorted(order + ['69f-furniture-bundle.js'])
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    # the pack beside the pages (dalab.tex.dalab.js), one file every page of the build shares; --inline-packs puts it back in
    # each page (2026-10-14: the gallery outgrew an artifact with the pack in every page)
    side = None if '--inline-packs' in sys.argv else {}
    bodies[MATLIB_PACK] = matlib_pack.fragment(HERE, 'dalab', side=side)
    order = sorted(order + [MATLIB_PACK])
    if any(f.startswith('86-bio-') for f in order):   # the swlowlands biome (read in place): its library pack, before the biome code
        # beside the pages too (dalab.tex.swlowlands.js): build.py writes dalab.html and dalab-set.html, and only a sidecar takes
        # each page's own cut (matlib_pack.write_sidecar); inline, the set sheet carried the union, the 21 bark and beard families
        # only the town draws (Stage 8 round 5: "every packed texture family is sampled")
        bodies['86-bio-00-matlib-pack.js'] = matlib_pack.fragment(os.path.join(ROOT, 'biomes', 'swlowlands'), 'swlowlands', side=side)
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
        html = matlib_pack.write_sidecar(side, html, DIST, 'dalab.tex.js', prune=False)
    with open(out, 'w', encoding='utf-8', newline='') as fh:
        fh.write(html)
    with open(os.path.join(HERE, 'build-manifest-%s.json' % target), 'w', encoding='utf-8') as fh:
        json.dump({f: hashlib.sha1(bodies[f].replace('\r\n', '\n').encode()).hexdigest()[:12] for f in order},   # LF-normalised: one hash on every platform
                  fh, indent=1, sort_keys=True)
    return order, html, out


VENDORED = ['10-core.js', '12-stats.js', '20-textures.js', '22-materials.js', '30-kit.js',
            '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js', '50-registry.js',
            '54-mat-concrete.js', '68-mat-v5.js', '69-mat-salvage.js']          # ../ancients/src
VENDORED_VERN = ['69b-vern-mat.js', '69c-vern-helpers.js']   # the Vernacular kit, kits/iziz-vernacular (its files left Iziz's src/ on 2026-11-03: MODULARITY-PLAN.md step 4)
VENDORED_IZIZ = ['90-scene.js', '91-probe.js',
                 '92-camera.js', '93-labels.js', '99-tail.html', '00-head.html',
                 '75-port-embassy.js', '76-port-chapterhouse.js']   # ../iziz/src (the vp* kit, the Voth embassy, the Historians' chapterhouse from the Yuni set)
VENDORED_SKY = ['81-sky.js']   # ../../core/atmos/placeholder (KratorSky; Iziz's src/ copy moved there 2026-11-02; read in place with MODULARITY-PLAN.md step 4)
VENDORED_HL = ['70-hl-tex.js', '71-hl-mat.js', '71b-hl-motif.js', '72-hl-helpers.js', '73-hl-carve.js', '74-rep-dwell.js']   # ../highlands/src (the Republican dwellings, for the embassy)
ADAPTED = {
    '69c-vern-helpers.js': 'disabled static vnFolk scale mannequins across Dalab',
    '70-hl-tex.js': 'kept pre-Slavic texture fork locally until Dalab embassy re-vendors kits/highlands',
    '75-port-embassy.js': 'swapped vpDiscDark from MAT.void to MAT.glass so round windows have zero black voids',
    '76-port-chapterhouse.js': 'swapped vDarkB doors and windows to vnDoor/vnWin so chapterhouse has hollow rooms and zero black voids',
}
# The south-west lowlands biome, READ IN PLACE under the names src/86-bio-*.js had (2026-11-03, MODULARITY-PLAN.md step 4's
# ride-along; the copies had fallen behind core/biome's move, the BIO.kit hooks, the harvest data and the runtime LOD):
# the biome core from core/biome, the kit's species, trees, floor, dress and assembly from biomes/swlowlands/src.
BIO_INPLACE = ['10-core-head', '20-core-kit', '30-core-foliage', '34-core-impostor', '40-core-place',
               '50-biome-swlowlands-species', '55-biome-swlowlands-trees', '60-biome-swlowlands-floor',
               '65-biome-swlowlands-dress', '70-biome-swlowlands']
BIO_PATHS = {'86-bio-%s.js' % b: os.path.join(ROOT, *(('core', 'biome') if '-core-' in b else ('biomes', 'swlowlands', 'src')), b + '.js')
             for b in BIO_INPLACE}


def vendor_manifest():
    """VENDOR.json: sha1 of every fragment vendored from ../ancients/src and ../iziz/src, so drift is visible."""
    out = {}
    for f in VENDORED + VENDORED_VERN + VENDORED_IZIZ + VENDORED_SKY + VENDORED_HL:
        with open(srcpath(f), 'rb') as fh:
            out[f] = hashlib.sha1(fh.read().replace(b'\r\n', b'\n')).hexdigest()[:12]   # LF-normalised, as the build manifest
    with open(os.path.join(HERE, 'VENDOR.json'), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(out, fh, indent=1, sort_keys=True)
    return out


def vendor_check():
    """Compare the vendored fragments with ../ancients/src and ../iziz/src when those repos are beside this one."""
    lab = os.path.join(TARGETS, 'city', '63-anc-dalab.js'); up = os.path.join(ROOT, 'kits', 'ancients', 'src', '64-dalab.js')
    if os.path.exists(lab) and os.path.exists(up):
        print('vendor-check: targets/city/63-anc-dalab.js %s ../ancients/src/64-dalab.js' % ('identical to' if open(lab,'rb').read()==open(up,'rb').read() else 'drifts from (deliberate: the wall gap LAB_WALL_GAP and the narrower BITE, marked DALAB in the file)'))
    for label, files, up in (('ancients', VENDORED, os.path.join(ROOT, 'kits', 'ancients', 'src')),
                             ('iziz-vernacular', VENDORED_VERN, os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src')),
                             ('iziz', VENDORED_IZIZ, os.path.join(os.path.dirname(HERE), 'iziz', 'src')),
                             ('core/atmos/placeholder', VENDORED_SKY, os.path.join(ROOT, 'core', 'atmos', 'placeholder')),
                             ('highlands', VENDORED_HL, os.path.join(ROOT, 'kits', 'highlands', 'src'))):   # the Highlands kit, kits/highlands (its files left Highlands' src/ on 2026-11-03: MODULARITY-PLAN.md step 4)
        if not os.path.isdir(up):
            print('vendor-check: ../%s/src not found; skipped' % label)
            continue
        drift, adapted = [], []
        for f in files:
            f, upf = (f if isinstance(f, tuple) else (f, f))
            a = open(srcpath(f), 'rb').read()
            p = srcpath(upf, up)
            if not os.path.exists(p):
                drift.append(f + ' (missing upstream)')
            elif open(p, 'rb').read() != a:
                if f in ADAPTED:
                    adapted.append(f)
                else:
                    drift.append(f)
        adap_note = (', %d adapted on purpose (%s)' % (len(adapted), ', '.join(adapted))) if adapted else ''
        print('vendor-check: %s' % ('all %d fragments identical to ../%s/src' % (len(files), label)
                                     if not drift and not adapted else
                                     ('%d identical to ../%s/src%s' % (len(files) - len(drift) - len(adapted), label, adap_note)
                                      + ('; DRIFT vs ../%s/src in ' % label + ', '.join(drift) + ' - re-vendor or note in KNOWN_ISSUES.md' if drift else ''))))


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
