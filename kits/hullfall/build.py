#!/usr/bin/env python3
"""Concatenate src/* into dist/hullfall.html (the Hullfall kit: W9, the Dasri scrap village in the Station's crater,
kits/hullfall/PLAN.md). Started from kits/dust-devils/build.py (2026-12-14); kits/tin-skulls/src/40-ts-kit.js (the plates, the
vaults, the leaves and covers) is read in place, as lore/PLAN-DASRI-SPLIT.md section 4a asks.
Started from kits/lizardmen/build.py (2026-12-13; a standalone kit on core/engine with modular houses on core/modhouse and hollow
rooms through core/engine's interiors). The engine is read in place (core/engine/README.md); --vendor-check reports a src/ copy as a shadow.

Usage: python3 build.py [--no-checks]
       python3 build.py --vendor-check   (a core file shadowed by src/, the placeholder sky among them)
       python3 build.py --list-sources   (what the page is made of: tools/build_sources.py)

The page is one <script> made of, in filename order:
  src/*                 the kit (00-head.html ... 91z-hlf-world.js); 30-hlf-record.js is [G data]
  kits/tin-skulls       src/40-ts-kit.js, read in place (TS_IN_PLACE)
  core/engine           the engine (engine.py: 10-core ... 99-host-take, 99-tail.html), read in place
  core/modhouse         10-core-modhouse.js (KMODHOUSE) and its sheet's seed bar (host/11-modhouse-seed.js, host/96m-modhouse-host.js)
  core/rand, core/materials/record, core/tags, core/furnish, core/walk, core/atmos, core/door: as every engine kit (engine.py CORE_DIRS)
  core/ruins            20/21-core-ruins*.js (KRUINS: the wreck's pieces are watched; src/91z-hlf-world.js)
  26-matlib-pack.js     GENERATED from tex/ (none yet: vertex colours, KNOWN_ISSUES.md)
  38-furniture-bundle.js GENERATED (kits/catalog/furniture_bundle.py): the catalog as one closure, KratorFurniture
  39i-interiors-bundle.js GENERATED (core/engine/engine.py interiors()): kits/interiors' core, which plans the records' rooms

Checks (fragments share one JS scope): no top-level name in two fragments; building fragments (4x-7x) open with `// prefix: xx`;
every defBuilding has a unique numeric seed; `node --check` on the script when node exists.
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
KIT_ID = 'hullfall'
OUT = os.path.join(DIST, KIT_ID + '.html')
SETTLE = None
MODULAR = True   # the kit is all modular: core/modhouse, the seed bar and the interiors are always on
TEX_DIR = os.path.join(HERE, 'tex')
CORE_DIRS = [os.path.join(ROOT, 'core', *d.split('/')) for d in ('shader', 'rand', 'materials/record', 'tags', 'furnish', 'atmos', 'door', 'walk', 'walk/box', 'ruins', 'space', 'camp')]
# the host shell from core/host (core/host/README.md): the camera, the frame loop and its clock (core/clock), the panel, the probe,
# and the authoring tools (inspect, polygon, path). core/engine's 99-host-take.js (with 92-world.js) hands it the
# page; it replaced the engine's own 92-camera.js and 91-probe.js (2026-10-18, kits/scyvoi/KNOWN_ISSUES.md "Host port").
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky   # the placeholder sky (KratorSky), read in place: MODULARITY-PLAN.md step 1
sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
import engine as kengine   # the building-kit engine, read in place: MODULARITY-PLAN.md step 2
CORE_HOST = khost.SHELL + kengine.HOST + (kengine.INTERIORS_HOST if MODULAR else [])   # the polygon tool, key map, and cutaway under --modular
VENDORED = {}
# GENERATED fragments, never written to src/
FURN_CULTURES = ['dasri', 'scrap', 'nomad', 'generic', 'generic-goods', 'jobs']   # no Hullfall file: the Dasri's pieces, the scrap trades', the Free Dasri's, the shared goods, the trades
TS_IN_PLACE = ['kits/tin-skulls/src/40-ts-kit.js']   # the Tin-Skulls toolkit, read in place (not vendored)
VIRTUAL = {'26-matlib-pack.js', '38-furniture-bundle.js'} | ({kengine.INTERIORS_FRAGMENT} if MODULAR else set())
BUNDLE_GLOBALS = ('KratorFurniture',) + (kengine.INTERIORS_GLOBALS if MODULAR else ())


# the library pack beside the page (<build>.tex.<key>.js); --inline-packs puts it back in the page (2026-10-14: the
# gallery takes no file over 16 MB)
SIDE = None if '--inline-packs' in sys.argv else {}


def matlib_pack():
    """The library textures materials.json names, as data URLs (KMAT.pack). It reads the committed tex/ files
    only, never the library or an image encoder, so the build stays deterministic."""
    pj = os.path.join(TEX_DIR, 'pack.json')
    if not os.path.isfile(pj):
        return "/* no tex/pack.json: the kit runs on vertex colours only */\nKMAT.pack('hullfall', {});\n"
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
        SIDE[KIT_ID] = body
        return _mp.loader(KIT_ID)
    return ('/* ============================== LIBRARY PACK (generated) ==============================\n'
            '   build.py writes this from tex/ (tools/textures/pack.py from materials.json): per family the library set\n'
            '   and its processed maps. Do not edit; edit materials.json and repack. */\n'
            "KMAT.pack('" + KIT_ID + "', " + body + ');\n')


def virtual_bodies():
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    out = {'26-matlib-pack.js': matlib_pack(), '38-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES)}
    if MODULAR:
        out.update(kengine.interiors([]))
    if SETTLE:   # the settlement's own pack (its materials.json, tools/textures/pack.py), beside the kit's in the sidecar
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        out['26s-matlib-pack-%s.js' % SET_KEY] = _mp.fragment(SETTLE, SET_KEY, side=SIDE)
        VIRTUAL.add('26s-matlib-pack-%s.js' % SET_KEY)
    return out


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
    if SETTLE:   # the core files the settlement adds ("path" or "path=name" to sort at name), by repo path
        for entry in SET_CFG.get('core', []):
            p, _, nm = entry.partition('=')
            paths[nm or os.path.basename(p)] = os.path.join(ROOT, *p.split('/'))
    core = dict(paths)
    gen_files = set()
    paths.update({os.path.basename(p): os.path.join(ROOT, *p.split('/')) for p in TS_IN_PLACE})   # kits/tin-skulls, read in place
    paths.update({f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()})   # a src/ copy overrides the core one
    if MODULAR:   # opt-in modular houses (PLAN-MODULAR-HOUSES.md): core/modhouse, seed host bar, and extra/88p..89m
        paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
        core['10-core-modhouse.js'] = paths['10-core-modhouse.js']
        for hf in ('11-modhouse-seed.js', '96m-modhouse-host.js'):
            paths[hf] = os.path.join(ROOT, 'core', 'modhouse', 'host', hf)
            core[hf] = paths[hf]
            CORE_HOST.append(hf)
        extra_dir = os.path.join(HERE, 'extra')
        for ef in (sorted(os.listdir(extra_dir)) if os.path.isdir(extra_dir) else []):
            if ef[0].isdigit() and ef.endswith('.js'):
                paths[ef] = os.path.join(extra_dir, ef)
    if SETTLE:   # then the settlement's generated fragments and its src/ (a file with a kit file's name wins)
        for sub in (SET_CFG.get('gen', 'gen'), 'src'):
            d = os.path.join(SETTLE, sub)
            if os.path.isdir(d):
                found = {f: os.path.join(d, f) for f in os.listdir(d) if f[0].isdigit() and f.endswith('.js')}
                if sub != 'src':
                    gen_files.update(found)
                paths.update(found)
    return paths, core, gen_files


def main():
    paths, core, gen_files = sources()
    vb = virtual_bodies()
    files = sorted(list(paths) + list(vb))
    bodies = dict(vb)
    bodies.update({f: open(paths[f], encoding='utf-8', newline='').read() for f in files if f not in vb})
    BSRC.report(paths, vendored=VENDORED.values())   # --list-sources: what the page is made of, then exit
    is_core = lambda f: f in core and paths[f] == core[f]
    errs = []
    if '--no-checks' not in sys.argv:
        decl = {}
        for f in files:
            if not f.endswith('.js') or f in VIRTUAL or f in CORE_HOST: continue   # the host's files are IIFEs: each its own scope
            if SETTLE and f in SET_CFG.get('scoped', []): continue   # a settlement's closure (its sealed core/city): its names stay inside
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
            if not (re.match(r'[4-7]\d[a-z]?-', f) and f.endswith('.js')) or is_core(f) or f in VIRTUAL or f in gen_files: continue
            m = re.match(r'// prefix: (\w+)', bodies[f])
            if not m: errs.append('%s: building fragments start with `// prefix: xx`' % f); continue
            for n in RE_DECL.findall(bodies[f]):
                if not n.lower().startswith(m.group(1).lower()): errs.append('%s: top-level name `%s` does not start with prefix `%s`' % (f, n, m.group(1)))
    if errs:
        print('BUILD RULES FAILED:'); [print('  -', e) for e in errs]; sys.exit(1)
    html = ''.join(bodies[f] for f in files)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    if SIDE:   # the pack beside the page, under the gallery's 16 MB a file
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        html = _mp.write_sidecar(SIDE, html, os.path.dirname(OUT), (SET_CFG['out'][:-5] if SETTLE else KIT_ID) + '.tex.js', prune=False)
    open(OUT, 'w', encoding='utf-8', newline='').write(html)
    json.dump({f: hashlib.sha1(bodies[f].encode()).hexdigest()[:12] for f in files}, open(os.path.join(SETTLE or HERE, 'build-manifest.json'), 'w', encoding='utf-8', newline='\n'), indent=1, sort_keys=True)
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
    print('built ' + os.path.relpath(OUT, ROOT).replace(os.sep, '/') + ' (%d fragments, %.0f KB)%s' % (len(files), os.path.getsize(OUT) / 1024, syn))
    ki = os.path.join(SETTLE or HERE, 'KNOWN_ISSUES.md')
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
    paths, core, _ = sources()
    for f in sorted(core):
        if paths[f] != core[f]:
            print('  !  src/%-12s shadows %s' % (f, os.path.relpath(core[f], ROOT))); bad += 1
    print('vendor-check: ' + ('OK' if not bad else 'DRIFT'))
    return not bad


if __name__ == '__main__':
    if '--vendor-check' in sys.argv: sys.exit(0 if vendor_check() else 1)
    main()
