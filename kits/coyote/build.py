#!/usr/bin/env python3
"""Concatenate src/* into dist/coyote.html (the Coyote kit: the Coyote Men's settlements, kits/coyote/PLAN.md).
Started from kits/tents/build.py (2026-11-16: the newest kit on core/engine), with the new-build template's top lines
(tools/new_build/build.py.template: a plain python3 build.py re-runs itself through tools/build.py, so build-inputs.json is
always written).

Usage: python3 build.py [--no-checks]
       python3 build.py --vendor-check   (a core file shadowed by src/, the placeholder sky among them)
       python3 build.py --list-sources   (what the page is made of: tools/build_sources.py)

The page is one <script> made of, in filename order:
  src/*                 the kit (00-head.html ... 99-host-cy.js); 32-cy-contour.js is plain data ([G data]: the contour script)
  core/engine           the engine (engine.py: 10-core ... 99-host-take, 99-tail.html), read in place
  core/rand             08-core-rand.js (KRAND: core/tags' uid is its hash)
  core/materials/record 23-mat-record.js, 24-tex-def.js, 25-matlib-host.js (KMAT: the material records and the library loader)
  core/tags             50/52/53-core-tags*.js (KTAGS: every placed thing is registered with its class and tags)
  core/furnish          50/52/53-core-furnish*.js (KFURN: the catalog furniture placement pass)
  core/host             the shell (CORE_HOST: khost.SHELL and core/engine's HOST, the polytool and the key map)
  core/atmos            89-atmos-*.js (ATMOS: the sky's light on the library materials, ATMOS.skylight)
  core/door             KDOOR, KGLASS, KDOORHOST (core/engine/36o-open.js draws them)
  core/walk             KWALK and KWALKBOX (the floors, walls, ladders and the reach audit)
  26-matlib-pack.js     GENERATED from tex/ (tools/textures/pack.py from materials.json): the library maps as data URLs
  38-furniture-bundle.js GENERATED (kits/catalog/furniture_bundle.py): the catalog as one closure, KratorFurniture
A src/ file with a core file's name overrides it (record why in KNOWN_ISSUES.md). 81-sky.js (KratorSky) is the
placeholder sky, read from core/atmos/placeholder (its README): a src/ copy is a shadow --vendor-check reports.

Checks (fragments share one JS scope):
  1. no column-0 const/let/var/function/class name is declared in two fragments, or is a generic short name;
  2. every building fragment (4x-7x, not core) opens with `// prefix: xx` and declares only names starting with it;
  3. every defBuilding({...}) has a unique numeric `seed:`;
  4. `node --check` on the script when node exists (otherwise the build says the syntax was NOT checked:
     verify.py's error panel is then the only syntax check).
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'tools'))
import buildlib                                   # noqa: E402
buildlib.through_tools_build(__file__)            # item 25: build-inputs.json is always written
import base64, hashlib, json, os, re, subprocess, sys

# Port lint (GODOT-PLAN.md, Phase 0): a fragment PORT.md tags [G data] must not touch the browser.
import os as _os, subprocess as _sp, sys as _sys
_cp = _os.path.join(_os.path.dirname(_os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))), 'tools', 'check_port.py')
if _os.path.isfile(_cp) and '--no-checks' not in _sys.argv and '--vendor-check' not in _sys.argv and \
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


try: sys.stdout.reconfigure(encoding='utf-8')
except Exception: pass
HERE = os.path.dirname(os.path.abspath(__file__)); SRC = os.path.join(HERE, 'src'); DIST = os.path.join(HERE, 'dist')
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
OUT = os.path.join(DIST, 'coyote.html')
TEX_DIR = os.path.join(HERE, 'tex')

# read in place from outside the core folders the build pools (another kit's fragment, by path): none yet
READ_IN_PLACE = {}
# the host shell from core/host (core/host/README.md): the camera, the frame loop and its clock (core/clock), the panel, the probe,
# and the authoring tools (inspect, polygon, path). core/engine's 99-host-take.js hands it the page (KHOST.take); src/99-host-cy.js
# adds the kit's probe fields. A src/ file with a shell file's name would win.
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky   # the placeholder sky (KratorSky), read in place: MODULARITY-PLAN.md step 1
sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
import engine as kengine   # the building-kit engine, read in place: MODULARITY-PLAN.md step 2
CORE_HOST = khost.SHELL + kengine.HOST   # the polygon tool and the one key map (core/host/92k-host-keys.js)
# the engine's core folders (core/engine/engine.py CORE_DIRS: core/walk and its box reader among them, so 37-wk-rec.js registers the
# boxes the houses draw); core/space, core/hamlet and core/camp join at C2 and C4 (PLAN.md section 9)
CORE_DIRS = [os.path.join(ROOT, 'core', *d.split('/')) for d in ('shader', 'rand', 'materials/record', 'tags', 'furnish', 'atmos', 'door', 'walk', 'walk/box', 'ruins')]
assert set(kengine.CORE_DIRS) <= {'shader', 'rand', 'roof', 'materials/record', 'tags', 'furnish', 'atmos', 'door', 'walk', 'walk/box'}, \
    'core/engine/engine.py CORE_DIRS grew: list the new folder here'
# single core files the kit takes (C2, C4, C6): core/space (KSPACE), core/hamlet's villages (10-36), core/camp's census and pitch
# (10-30), core/water's flow drawing (C6: the test river under the water gate), and core/city's site wall + shared primitives
# (10, 15, 25, 33) sealed in one closure (19-kcity-site.js, as settlements/verge/build.py does, so clamp/smooth/V stay local;
# READ IN PLACE: this kit edits nothing under core/city)
_HAMLET = os.path.join(ROOT, 'core', 'hamlet')
_CAMP = os.path.join(ROOT, 'core', 'camp')
_WATER = os.path.join(ROOT, 'core', 'water')
_CITY = os.path.join(ROOT, 'core', 'city')
CITY_JS = [os.path.join(_CITY, f) for f in ('10-city-core.js', '15-city-ground.js', '25-city-site.js', '33-city-strategies.js')]
CORE_FILES = ([os.path.join(_CAMP, f) for f in ('10-camp-cultures.js', '11-camp-coyote.js', '20-camp-census.js', '30-camp-pitch.js')] +
              [os.path.join(ROOT, 'core', 'space', '20-core-space.js')] +
              [os.path.join(_WATER, f) for f in ('20-core-water.js', '22-core-water-flow.js', '50-core-water-draw.js', '51-core-water-kinds.js')] +
              [os.path.join(_HAMLET, f) for f in sorted(os.listdir(_HAMLET)) if re.match(r'\d\d-hamlet-.*\.js$', f) and f < '40'])
VENDORED = {}
# GENERATED fragments, never written to src/
FURN_CULTURES = ['generic', 'generic-goods', 'jobs']   # the shared goods and the trades until the coyote culture file (C8)
VIRTUAL = {'19-kcity-site.js', '26-matlib-pack.js', '38-furniture-bundle.js'}
BUNDLE_GLOBALS = ('KCITY', 'KratorFurniture')


# the library pack beside the page (<build>.tex.<key>.js); --inline-packs puts it back in the page (2026-10-14: the
# gallery takes no file over 16 MB)
SIDE = None if '--inline-packs' in sys.argv else {}


def matlib_pack():
    """The library textures materials.json names, as data URLs (KMAT.pack). It reads the committed tex/ files
    only, never the library or an image encoder, so the build stays deterministic."""
    pj = os.path.join(TEX_DIR, 'pack.json')
    if not os.path.isfile(pj):
        return "/* no tex/pack.json: the kit runs on vertex colours only */\nKMAT.pack('coyote', {});\n"
    pack = json.load(open(pj, encoding='utf-8'))
    out = []
    for fam in sorted(pack['families']):
        e = pack['families'][fam]
        f = {'lib': e['lib'], 'scale': e['scale'], 'metal': e['metal'], 'normalScale': e['normalScale'],
             'specular': e.get('specular', 0.5), 'breakup': e.get('breakup'),
             'tint': e['tint']['keep'], 'mean': e['tint']['mean']}
        for k, name in sorted(e['files'].items()):
            f[k] = 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(TEX_DIR, name), 'rb').read()).decode()
        out.append(' %s: %s' % (json.dumps(fam), json.dumps(f, sort_keys=True)))
    body = '{\n' + ',\n'.join(out) + '\n}'
    if SIDE is not None:   # the pack beside the page (tools/textures/matlib_pack.py write_sidecar)
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        SIDE['coyote'] = body
        return _mp.loader('coyote')
    return ('/* ============================== LIBRARY PACK (generated) ==============================\n'
            '   build.py writes this from tex/ (tools/textures/pack.py from materials.json): per family the library set\n'
            '   and its processed maps. Do not edit; edit materials.json and repack. */\n'
            "KMAT.pack('coyote', " + body + ');\n')


def kcity_site():
    body = ''.join('\n/* ---- %s ---- */\n%s\n' % (os.path.relpath(p, ROOT).replace(os.sep, '/'), open(p, encoding='utf-8').read()) for p in CITY_JS)
    return ('/* KCITY: core/city site wall + shared primitives in one closure (kits/coyote/build.py). GENERATED: edit core/city. */\n'
            'var KCITY = (function(){\n' + body +
            '\nKCITY.lib = { V: V, plFrame: plFrame, resample: resample, plLen: plLen, segDist: segDist, ryFacing: ryFacing };\n'
            'return KCITY;\n})();\n')


def virtual_bodies():
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    return {'19-kcity-site.js': kcity_site(), '26-matlib-pack.js': matlib_pack(), '38-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES)}


RE_DECL = re.compile(r'^(?:const|let|var|function|class)\s+([A-Za-z_$][\w$]*)', re.M)
RE_SEED = re.compile(r'defBuilding\(\{[^}]*?\bseed\s*:\s*(\d+)', re.S)
RE_KEY = re.compile(r'defBuilding\(\{\s*key\s*:\s*[\'"]([^\'"]+)[\'"]')
GENERIC = {'seed', 'base', 'dir', 'pos', 'tmp', 'i', 'j', 'k', 'n', 'p', 't', 'x', 'y', 'z', 'a', 'b', 'c', 'd', 'e', 'f', 'g',
           'h', 'm', 'q', 'r', 's', 'u', 'v', 'w'}


def sources():
    paths = {}
    for d in CORE_DIRS:
        paths.update({f: os.path.join(d, f) for f in os.listdir(d) if f[0].isdigit() and f.endswith('.js')})
    paths.update({f: khost.path(f) for f in CORE_HOST})
    paths.update(psky.paths(psky.SKY))
    paths.update(kengine.paths())
    paths.update({os.path.basename(p): p for p in CORE_FILES})
    core = dict(paths)
    paths.update(READ_IN_PLACE)   # not core: the build's checks apply to them
    paths.update({f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()})   # a src/ copy overrides the core one
    return paths, core


def main():
    paths, core = sources()
    vb = virtual_bodies()
    files = sorted(list(paths) + list(vb))
    bodies = dict(vb)
    bodies.update({f: open(paths[f], encoding='utf-8', newline='').read() for f in files if f not in vb})
    BSRC.report(dict(paths, **{os.path.basename(p): p for p in CITY_JS}), vendored=VENDORED.values())   # --list-sources: what the page is made of, then exit
    is_core = lambda f: f in core and paths[f] == core[f]
    errs = []
    if '--no-checks' not in sys.argv:
        decl = {}
        for f in files:
            if not f.endswith('.js') or f in VIRTUAL or f in CORE_HOST: continue   # the host's files are IIFEs: each its own scope
            for m in RE_DECL.finditer(bodies[f]): decl.setdefault(m.group(1), set()).add(f)
        for n in BUNDLE_GLOBALS:
            if n in decl: errs.append('top-level name `%s` in %s clashes with the generated furniture bundle' % (n, ', '.join(sorted(decl[n]))))
        for n, fs in sorted(decl.items()):
            if len(fs) > 1: errs.append('top-level name `%s` declared in more than one fragment: %s' % (n, ', '.join(sorted(fs))))
            if n in GENERIC and not all(is_core(f) for f in fs): errs.append('top-level name `%s` (%s) is too generic for a shared scope' % (n, ', '.join(sorted(fs))))
        seeds = {}
        for f in files:
            if f in VIRTUAL or is_core(f): continue
            for m in RE_SEED.finditer(bodies[f]): seeds.setdefault(int(m.group(1)), []).append(f)
            keys = RE_KEY.findall(bodies[f]); nseed = len(RE_SEED.findall(bodies[f]))
            if len(keys) != nseed: errs.append('%s: %d defBuilding keys but %d seeds' % (f, len(keys), nseed))
        for s, fs in seeds.items():
            if len(fs) > 1: errs.append('seed %d claimed twice: %s' % (s, ', '.join(fs)))
        for f in files:
            if not (re.match(r'[4-7]\d[a-z]?-', f) and f.endswith('.js')) or is_core(f) or f in VIRTUAL: continue
            m = re.match(r'// prefix: (\w+)', bodies[f])
            if not m: errs.append('%s: building fragments start with `// prefix: xx`' % f); continue
            for n in RE_DECL.findall(bodies[f]):
                if not n.lower().startswith(m.group(1).lower()): errs.append('%s: top-level name `%s` does not start with prefix `%s`' % (f, n, m.group(1)))
    if errs:
        print('BUILD RULES FAILED:'); [print('  -', e) for e in errs]; sys.exit(1)
    html = ''.join(bodies[f] for f in files)
    os.makedirs(DIST, exist_ok=True)
    if SIDE:   # the pack beside the page, under the gallery's 16 MB a file
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        html = _mp.write_sidecar(SIDE, html, os.path.dirname(OUT), 'coyote.tex.js', prune=False)
    open(OUT, 'w', encoding='utf-8', newline='').write(html)
    json.dump({f: hashlib.sha1(bodies[f].encode()).hexdigest()[:12] for f in files}, open(os.path.join(HERE, 'build-manifest.json'), 'w', encoding='utf-8', newline='\n'), indent=1, sort_keys=True)
    body = html.rsplit('<script>', 1)[1].rsplit('</script>', 1)[0]
    node = find_node()
    if node:
        chk = os.path.join(HERE, '.syntax.js'); open(chk, 'w', encoding='utf-8').write(body)
        r = subprocess.run([node, '--check', chk], capture_output=True, text=True)
        os.remove(chk)
        if r.returncode: print(r.stdout + r.stderr); sys.exit(1)
        syn = '  syntax OK'
    else:
        syn = '  syntax NOT CHECKED (no node: verify.py is the check)'
    print('built dist/coyote.html (%d fragments, %.0f KB)%s' % (len(files), os.path.getsize(OUT) / 1024, syn))
    ki = os.path.join(HERE, 'KNOWN_ISSUES.md')
    if os.path.exists(ki):
        op = [l.rstrip() for l in open(ki, encoding='utf-8') if l.startswith('- [ ]')]
        if op:
            print('\nOPEN ISSUES (%d) - KNOWN_ISSUES.md:' % len(op)); [print('  ' + l[6:]) for l in op]


def vendor_check():
    bad = 0
    for f, up in sorted(VENDORED.items()):
        same = open(up, 'rb').read() == open(os.path.join(SRC, f), 'rb').read()
        bad += not same
        print('  %s  src/%-12s %s (%s)' % ('=' if same else '!', f, 'identical' if same else 'DRIFTS', os.path.relpath(up, ROOT)))
    paths, core = sources()
    for f in sorted(core):
        if paths[f] != core[f]:
            print('  !  src/%-12s shadows %s' % (f, os.path.relpath(core[f], ROOT))); bad += 1
    print('vendor-check: ' + ('OK' if not bad else 'DRIFT'))
    return not bad


if __name__ == '__main__':
    if '--vendor-check' in sys.argv: sys.exit(0 if vendor_check() else 1)
    main()
