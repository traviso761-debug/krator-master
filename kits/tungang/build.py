#!/usr/bin/env python3
"""Concatenate src/* into dist/tungang.html (the Tungang kit: the Rift's tunnel people and their kin, kits/tungang/PLAN.md).
Started 2026-11-11 from kits/lizardmen's build: the engine is core/engine, read in place (core/engine/README.md);
--vendor-check reports a src/ copy as a shadow. One kit, three sets (PLAN.md section 0): so far the Fellgang set (`fg`),
the villages of section 3.3.1, and the Glazier set (`gz`), the eastern loj of Opal Valley (section 1.4, 3.4: 62-67, its host
84-gz-host.js, its sheet 91z/96z); the Tungang (`tg`) set is on Loj Twenny's branch.

Usage: python3 build.py [--no-checks]
       python3 build.py --vendor-check   (drift from a vendored upstream; a core file shadowed by src/)

The page is one <script> made of, in filename order:
  src/*                 the kit (00-head.html ... 96t-fg-views.js)
  core/engine           the engine (engine.py: 10-core ... 99-host-take, 99-tail.html), read in place
  core/rand             08-core-rand.js (KRAND: every seed; core/tags' uid is its hash)
  core/space            20-core-space.js (KSPACE: core/hamlet's overlap index)
  core/terrain          39-core-cavern.js (KCAVERN), host/39e (drawRock), host/39h (the rock cut): the Glaziers' rock on the sheet
  core/pueblo           10, 20, 30 (KPUEBLO: Wildcat's plans, the scrap pueblo's room cells, terraces, ladders, kivas)
  core/hamlet           10, 20, 30 (KHAMLET: the sheet's sample village) and fellgang/22-hamlet-fellgang.js (the opt-in
                        `fellgang` row with the `fowling` and `ice` focuses), with core/city/33-city-strategies.js (KCITY.prim)
  core/materials/record 23-mat-record.js, 24-tex-def.js, 25-matlib-host.js (KMAT: the material records and the library loader)
  core/tags             50/52/53-core-tags*.js (KTAGS: every placed thing is registered with its class and tags)
  core/furnish          50/52/53-core-furnish*.js (KFURN: the catalog furniture placement pass)
  core/atmos            89-atmos-*.js (ATMOS: the sky's light on the library materials, ATMOS.skylight)
  core/walk             20-core-walk.js, box/24-core-walk-box.js (KWALK, KWALKBOX: the boxes a building draws are its floors
                        and walls, core/engine/37-wk-rec.js, round walls src/37t-wk-ring.js; F walks the sheet)
  core/door             10-core-door.js, 20-core-glass.js, 90-core-door-host.js (KDOOR, KGLASS, KDOORHOST: the plate
                        doors on their cable hinges open with E; core/engine/36o-open.js draws them)
  26-matlib-pack.js     GENERATED from tex/ (tools/textures/pack.py from materials.json): the library maps as data URLs
  38-furniture-bundle.js GENERATED (kits/catalog/furniture_bundle.py, tex=True): the catalog as one closure, KratorFurniture
tungang_bundle.py seals the same kit fragments for another world (TG, its API.md): the riftrim stations' villages.

Checks (fragments share one JS scope):
  1. no column-0 const/let/var/function/class name is declared in two fragments, or is a generic short name;
  2. every building fragment (4x-7x, not core) opens with `// prefix: xx` and declares only names starting with it;
  3. every defBuilding({...}) has a unique numeric `seed:`;
  4. `node --check` on the script when node exists (otherwise the build says the syntax was NOT checked).
"""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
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
KIT_ID = 'tungang'
OUT = os.path.join(DIST, KIT_ID + '.html')
TEX_DIR = os.path.join(HERE, 'tex')
CORE_DIRS = [os.path.join(ROOT, 'core', *d.split('/')) for d in ('shader', 'rand', 'space', 'materials/record', 'tags', 'furnish', 'atmos', 'door', 'walk', 'walk/box',
                                                                  'pueblo')]
# core/hamlet by name (its other fragments are not needed here), its opt-in Fellgang row (a subfolder no other build lists:
# core/hamlet/fellgang/README.md), and the one core/city fragment the village generator reads (KCITY.prim)
CORE_FILES = ['core/hamlet/10-hamlet-wood.js', 'core/hamlet/20-hamlet-cultures.js', 'core/hamlet/fellgang/22-hamlet-fellgang.js',
              'core/hamlet/30-hamlet-village.js', 'core/city/33-city-strategies.js',
              # the Glaziers' set (their culture id is in core/tags' vocabulary since Stage 8): the cavern the sheet carves their rock in
              # (KCAVERN), its draw and its rock cut (the cut-away opens every void over its own floor)
              'core/terrain/39-core-cavern.js', 'core/terrain/host/39e-core-cavern-draw.js',
              'core/terrain/host/39h-core-cavern-cut.js',
              # its rock dressed in the library's rock face (KCAVERN.rockMaterial) through core/terrain's ground shader (KGROUND)
              'core/terrain/43-core-ground.js', 'core/terrain/host/39i-core-cavern-rock.js',
              # the Tungang set's test hold (src/91g-tg-sheet.js): core/city's cavern setting lays it (KCAVERN carves it, 39e draws the rock)
              'core/city/cavern/10-city-cavern.js',
              # Fellgang modular houses (PLAN-MODULAR-HOUSES.md): core/modhouse + seed reroll/copy controls
              'core/modhouse/10-core-modhouse.js', 'core/modhouse/host/11-modhouse-seed.js', 'core/modhouse/host/96m-modhouse-host.js',
              # the Fellgang raider bands (PLAN-FELLBANDS.md): core/camp's census and pitch, the outlaw HQ contract, the Fellgang camp
              # rows and the band records (KCAMP.fellBand lays each band's fell-fire; opt/51s and 91f draw them on the sheet)
              'core/camp/10-camp-cultures.js', 'core/camp/20-camp-census.js', 'core/camp/30-camp-pitch.js', 'core/camp/50-camp-outlaw.js',
              'core/camp/52-camp-outlaw-hq.js', 'core/camp/fellgang/52-camp-fellgang.js', 'core/camp/fellgang/53-camp-fellband.js',
              'core/camp/fellgang/54-camp-fellband-sim.js']
# the host shell from core/host (core/host/README.md): the camera, the frame loop and its clock (core/clock), the panel, the probe,
# and the authoring tools (inspect, polygon, path). core/engine's 99-host-take.js (with 92-world.js) hands it the page.
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky   # the placeholder sky (KratorSky), read in place: MODULARITY-PLAN.md step 1
sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
import engine as kengine   # the building-kit engine, read in place: MODULARITY-PLAN.md step 2
CORE_HOST = khost.SHELL + ['94-host-polytool.js']
VENDORED = {}
# GENERATED fragments, never written to src/
FURN_CULTURES = ['fellgang', 'tungang', 'xanadu', 'generic', 'generic-goods', 'jobs']   # the Fellgangs' pieces, the Tungangs' and Xanadu's (the Glaziers' rooms), the shared goods, the trades
VIRTUAL = {'26-matlib-pack.js', '38-furniture-bundle.js'}
BUNDLE_GLOBALS = ('KratorFurniture',)


# the library pack beside the page (<build>.tex.<key>.js); --inline-packs puts it back in the page (2026-10-14: the
# gallery takes no file over 16 MB)
SIDE = None if '--inline-packs' in sys.argv else {}


def pack_body(tex_dir=TEX_DIR):
    """The library textures materials.json names, as a KMAT.pack body (data URLs). It reads the committed tex/ files
    only, never the library or an image encoder, so the build stays deterministic. None without tex/pack.json."""
    pj = os.path.join(tex_dir, 'pack.json')
    if not os.path.isfile(pj):
        return None
    pack = json.load(open(pj, encoding='utf-8'))
    out = []
    for fam in sorted(pack['families']):
        e = pack['families'][fam]
        f = {'lib': e['lib'], 'scale': e['scale'], 'metal': e['metal'], 'normalScale': e['normalScale'],
             'specular': e.get('specular', 0.5), 'breakup': e.get('breakup'),
             'tint': e['tint']['keep'], 'mean': e['tint']['mean']}
        for k, name in sorted(e['files'].items()):
            f[k] = 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(tex_dir, name), 'rb').read()).decode()
        out.append(' %s: %s' % (json.dumps(fam), json.dumps(f, sort_keys=True)))
    return '{\n' + ',\n'.join(out) + '\n}'


def matlib_pack():
    body = pack_body()
    if body is None:
        return "/* no tex/pack.json: the kit runs on vertex colours only */\nKMAT.pack('tungang', {});\n"
    if SIDE is not None:   # the pack beside the page (tools/textures/matlib_pack.py write_sidecar)
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        SIDE[KIT_ID] = body
        return _mp.loader(KIT_ID)
    return ('/* ============================== LIBRARY PACK (generated) ==============================\n'
            '   build.py writes this from tex/ (tools/textures/pack.py from materials.json): per family the library set\n'
            '   and its processed maps. Do not edit; edit materials.json and repack. */\n'
            "KMAT.pack('" + KIT_ID + "', " + body + ');\n')


def virtual_bodies():
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    return {'26-matlib-pack.js': matlib_pack(), '38-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES, tex=True)}   # with the library detail maps: the pieces textured, not vertex colours only


RE_DECL = re.compile(r'^(?:const|let|var|function|class)\s+([A-Za-z_$][\w$]*)', re.M)
RE_SEED = re.compile(r'defBuilding\(\{[^}]*?\bseed\s*:\s*(\d+)', re.S)
RE_KEY = re.compile(r'defBuilding\(\{\s*key\s*:\s*[\'"]([^\'"]+)[\'"]')
GENERIC = {'seed', 'base', 'dir', 'pos', 'tmp', 'i', 'j', 'k', 'n', 'p', 't', 'x', 'y', 'z', 'a', 'b', 'c', 'd', 'e', 'f', 'g',
           'h', 'm', 'q', 'r', 's', 'u', 'v', 'w'}


def sources():
    paths = {}
    for d in CORE_DIRS:
        paths.update({f: os.path.join(d, f) for f in os.listdir(d) if f[0].isdigit() and f.endswith('.js')})
    paths.update({os.path.basename(p): os.path.join(ROOT, *p.split('/')) for p in CORE_FILES})
    paths.update({f: khost.path(f) for f in CORE_HOST})
    paths.update(psky.paths(psky.SKY))
    paths.update(kengine.paths())
    core = dict(paths)
    opt = os.path.join(HERE, 'opt')
    if os.path.isdir(opt):
        paths.update({f: os.path.join(opt, f) for f in os.listdir(opt) if f[0].isdigit() and f.endswith('.js')})
    paths.update({f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()})   # a src/ copy overrides the core one
    return paths, core


def main():
    paths, core = sources()
    vb = virtual_bodies()
    files = sorted(list(paths) + list(vb))
    bodies = dict(vb)
    bodies.update({f: open(paths[f], encoding='utf-8', newline='').read() for f in files if f not in vb})
    BSRC.report(dict(paths, **{'(catalog detail maps)': os.path.join(ROOT, 'kits', 'catalog', 'tex', 'pack.json')}), vendored=VENDORED.values())   # --list-sources: what the page is made of, then exit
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
        html = _mp.write_sidecar(SIDE, html, os.path.dirname(OUT), KIT_ID + '.tex.js', prune=False)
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
    print('built dist/' + KIT_ID + '.html (%d fragments, %.0f KB)%s' % (len(files), os.path.getsize(OUT) / 1024, syn))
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
        print('  %s  src/%-12s %s (%s)' % ('=' if same else '!', f, 'identical' if same else 'DRIFTS', os.path.relpath(up, ROOT).replace(os.sep, '/')))
    paths, core = sources()
    for f in sorted(core):
        if paths[f] != core[f]:
            print('  !  src/%-12s shadows %s' % (f, os.path.relpath(core[f], ROOT).replace(os.sep, '/'))); bad += 1
    print('vendor-check: ' + ('OK' if not bad else 'DRIFT'))
    return not bad


if __name__ == '__main__':
    if '--vendor-check' in sys.argv: sys.exit(0 if vendor_check() else 1)
    main()
