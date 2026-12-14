#!/usr/bin/env python3
"""Concatenate src/* into dist/eternian.html (the Eternian kit: the Eternal State, kits/eternian/PLAN.md).
Forked from kits/scyvoi (2026-10-20, as kits/islanders was): the engine is core/engine, read in place (core/engine/README.md); --vendor-check reports a src/ copy as a shadow.

Usage: python3 build.py [--no-checks]
       python3 build.py --chapters   (dist/eternian-chapters.html: the Order of Historians' chapterhouse at Lux on core/hall)
       python3 build.py --vendor-check   (drift from a vendored upstream; a core file shadowed by src/, the placeholder sky among them)

The page is one <script> made of, in filename order:
  src/*                 the kit (00-head.html ... 89-rows.js)
  core/engine           the engine (engine.py: 10-core ... 99-host-take, 99-tail.html), read in place
  core/rand             08-core-rand.js (KRAND: core/tags' uid is its hash)
  core/materials/record 23-mat-record.js, 24-tex-def.js, 25-matlib-host.js (KMAT: the material records and the library loader)
  core/tags             50/52/53-core-tags*.js (KTAGS: every placed thing is registered with its class and tags)
  core/furnish          50/52/53-core-furnish*.js (KFURN: the catalog furniture placement pass)
  core/walk             20-core-walk.js, box/24-core-walk-box.js (KWALK, KWALKBOX: the boxes a building draws are its floors and walls; core/engine/37-wk-rec.js)
  core/atmos            89-atmos-*.js (ATMOS: the sky's light on the library materials, ATMOS.skylight)
  core/door             10-core-door.js, 20-core-glass.js, 90-core-door-host.js (KDOOR, KGLASS, KDOORHOST: doors that open, real glass;
                        core/engine/36o-open.js draws them)
  core/script           30-script-eternian.js, 90-script-canvas.js (ETSCRIPT, KSCRIPT: the signs on banners, plaques and stones; src/28-et-mat.js)
  26-matlib-pack.js     GENERATED from tex/ (tools/textures/pack.py from materials.json): the library maps as data URLs
  38-furniture-bundle.js GENERATED (kits/catalog/furniture_bundle.py): the catalog as one closure, KratorFurniture
A src/ file with a core file's name overrides it (record why in KNOWN_ISSUES.md). 81-sky.js (KratorSky) is the
placeholder sky, read from core/atmos/placeholder (its README): a src/ copy is a shadow --vendor-check reports.

Checks (fragments share one JS scope):
  1. no column-0 const/let/var/function/class name is declared in two fragments, or is a generic short name;
  2. every building fragment (4x-7x, not core) opens with `// prefix: xx` and declares only names starting with it (any case: TK_ROPE is tk's);
  3. every defBuilding({...}) has a unique numeric `seed:`;
  4. `node --check` on the script when node exists (otherwise the build says the syntax was NOT checked:
     verify.py's error panel is then the only syntax check).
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
KIT_ID = 'eternian'
MODULAR = '--modular' in sys.argv
# THE ORDER'S CHAPTERHOUSE AT LUX (core/hall/PLAN-CHAPTERHOUSES.md, HM-16; 2026-12-07): python3 build.py --chapters writes
# dist/eternian-chapters.html: the kit with core/hall (11-17), core/modhouse (KHALL.spec stands on it), the core/engine adapter
# (core/hall/host/90, as 18-hall-engine-chapter.js), the dress and def (extra/chapter/73) and the page's one row (extra/chapter/89,
# in place of src/89-rows.js); the catalog's oidong culture in the bundle. In extra/chapter/, not extra/: --modular reads every
# extra/*.js. Its manifest is build-manifest-chapters.json; the sheet is unchanged.
CHAPTERS = '--chapters' in sys.argv and not MODULAR
# THE DAM-BASIN EXILES (core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md, BF-16; 2026-12-14): python3 build.py --bandits writes
# dist/eternian-bandits.html: the kit with core/space, core/camp (its numbered fragments, the shared outlaw HQ 52 among them)
# and BF-16's record (core/camp/outlaws/59a), the Fourth Dynasty's pieces (extra/bandits/74) and the page's rows
# (extra/bandits/89, in place of src/89-rows.js). In extra/bandits/, not extra/: --modular reads every extra/*.js. Its manifest is
# build-manifest-bandits.json; the sheet is unchanged.
BANDITS = '--bandits' in sys.argv and not MODULAR and not CHAPTERS
OUT = os.path.join(DIST, KIT_ID + ('-modular.html' if MODULAR else '-chapters.html' if CHAPTERS else '-bandits.html' if BANDITS else '.html'))
HALL_DIR = os.path.join(ROOT, 'core', 'hall')
HALL_FILES = {n: os.path.join(HALL_DIR, f) for n, f in (('11-core-hall.js', '10-core-hall.js'), ('12-core-hall-plan.js', '20-core-hall-plan.js'),
              ('13-core-hall-layout.js', '30-core-hall-layout.js'), ('14-core-hall-spec.js', '40-core-hall-spec.js'),
              ('15-core-hall-chapter.js', '60-core-hall-chapter.js'), ('16-core-hall-chapter-plan.js', '70-core-hall-chapter-plan.js'),
              ('17-core-hall-chapter-draw.js', '80-core-hall-chapter-draw.js'))}
HALL_FILES['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
HALL_FILES['18-hall-engine-chapter.js'] = os.path.join(HALL_DIR, 'host', '90-hall-engine-chapter.js')
CHAPTER_EXTRA = ('73-et-hall-chapter.js', '89-et-chapter-rows.js')
TEX_DIR = os.path.join(HERE, 'tex')
CORE_DIRS = [os.path.join(ROOT, 'core', *d.split('/')) for d in ('shader', 'rand', 'materials/record', 'tags', 'furnish', 'atmos', 'door', 'walk', 'walk/box', 'script')]
# the host shell from core/host (core/host/README.md): the camera, the frame loop and its clock (core/clock), the panel, the probe,
# and the authoring tools (inspect, polygon, path). core/engine's 99-host-take.js (with 92-world.js) hands it the
# page; it replaced the engine's own 92-camera.js and 91-probe.js (2026-10-18, kits/scyvoi/KNOWN_ISSUES.md "Host port").
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky   # the placeholder sky (KratorSky), read in place: MODULARITY-PLAN.md step 1
sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
import engine as kengine   # the building-kit engine, read in place: MODULARITY-PLAN.md step 2
CORE_HOST = list(khost.SHELL + kengine.HOST + kengine.INTERIORS_HOST)   # the polygon tool, the one key map, the cut-away storey by storey
INTERIOR_SETS = ['eternian']   # kits/interiors/sets/eternian.js: core/engine plans and furnishes them (91i-interiors.js; ?interiors=1, U)
VENDORED = {}
# GENERATED fragments, never written to src/
FURN_CULTURES = ['eternian', 'generic', 'generic-goods', 'jobs', 'scrap', 'arms']   # the Eternians' pieces, the shared goods, the trades, scrap; arms: the fort's armour stands (61-et-defence.js; Stage 8 D27, O5)
if CHAPTERS: FURN_CULTURES = FURN_CULTURES + ['oidong']   # the Order's pieces in the chapter's cuts
VIRTUAL = {'26-matlib-pack.js', '38-furniture-bundle.js', kengine.INTERIORS_FRAGMENT}
BUNDLE_GLOBALS = ('KratorFurniture',) + kengine.INTERIORS_GLOBALS


# the library pack beside the page (<build>.tex.<key>.js); --inline-packs puts it back in the page (2026-10-14: the
# gallery takes no file over 16 MB)
SIDE = None if '--inline-packs' in sys.argv else {}


def matlib_pack():
    """The library textures materials.json names, as data URLs (KMAT.pack). It reads the committed tex/ files
    only, never the library or an image encoder, so the build stays deterministic."""
    pj = os.path.join(TEX_DIR, 'pack.json')
    if not os.path.isfile(pj):
        return "/* no tex/pack.json: the kit runs on vertex colours only */\nKMAT.pack('eternian', {});\n"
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
    return dict({'26-matlib-pack.js': matlib_pack(), '38-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES)},
                **kengine.interiors(INTERIOR_SETS))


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
    core = dict(paths)
    paths.update({f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()})   # a src/ copy overrides the core one
    if CHAPTERS:   # build.py --chapters: core/hall and the chapter, the page's own row
        paths.update(HALL_FILES); core.update(HALL_FILES)
        paths.update({f: os.path.join(HERE, 'extra', 'chapter', f) for f in CHAPTER_EXTRA})
        paths.pop('89-rows.js', None)
    if BANDITS:   # build.py --bandits: core/space, core/camp and BF-16's record, the Fourth Dynasty's pieces, the page's rows
        camp = os.path.join(ROOT, 'core', 'camp')
        extra = {'20-core-space.js': os.path.join(ROOT, 'core', 'space', '20-core-space.js'),
                 '59a-camp-fourth-dynasty.js': os.path.join(camp, 'outlaws', '59a-camp-fourth-dynasty.js')}
        extra.update({f: os.path.join(camp, f) for f in os.listdir(camp) if re.match(r'\d\d-camp-.*\.js$', f)})
        paths.update(extra); core.update(extra)
        bd = os.path.join(HERE, 'extra', 'bandits')
        paths.update({f: os.path.join(bd, f) for f in os.listdir(bd) if f[0].isdigit() and f.endswith('.js')})
        paths.pop('89-rows.js', None)
    if MODULAR:   # opt-in modular architecture (ETMOD): core/space, core/modhouse + donors, seed host bar, and extra/88*..92m*
        sp_js = os.path.join(ROOT, 'core', 'space', '20-core-space.js')
        if os.path.isfile(sp_js) and '20-core-space.js' not in paths:
            paths['20-core-space.js'] = sp_js
            core['20-core-space.js'] = sp_js
        for mf in ('10-core-modhouse.js', '20-modhouse-donors.js'):
            paths[mf] = os.path.join(ROOT, 'core', 'modhouse', mf)
            core[mf] = paths[mf]
        for hf in ('11-modhouse-seed.js', '96m-modhouse-host.js'):
            paths[hf] = os.path.join(ROOT, 'core', 'modhouse', 'host', hf)
            core[hf] = paths[hf]
            if hf not in CORE_HOST:
                CORE_HOST.append(hf)
        extra_dir = os.path.join(HERE, 'extra')
        if os.path.isdir(extra_dir):
            for ef in sorted(os.listdir(extra_dir)):
                if ef[0].isdigit() and ef.endswith('.js'):
                    paths[ef] = os.path.join(extra_dir, ef)
            if '89m-et-mod-rows.js' in paths:
                paths.pop('89-rows.js', None)
    return paths, core


def main():
    paths, core = sources()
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
            if not (re.match(r'(?:[4-7]\d|8[0-8])[a-z]?-', f) and f.endswith('.js')) or is_core(f) or f in VIRTUAL: continue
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
        html = _mp.write_sidecar(SIDE, html, os.path.dirname(OUT), 'eternian.tex.js', prune=False)
    open(OUT, 'w', encoding='utf-8', newline='\n').write(html)
    if not MODULAR:
        json.dump({f: hashlib.sha1(bodies[f].encode()).hexdigest()[:12] for f in files}, open(os.path.join(HERE, 'build-manifest-chapters.json' if CHAPTERS else 'build-manifest-bandits.json' if BANDITS else 'build-manifest.json'), 'w', encoding='utf-8', newline='\n'), indent=1, sort_keys=True)
    body = html.rsplit('<script>', 1)[1].rsplit('</script>', 1)[0]
    node = find_node()
    if node:
        chk = os.path.join(HERE, '.syntax.js'); open(chk, 'w', encoding='utf-8', newline='\n').write(body)
        r = subprocess.run([node, '--check', chk], capture_output=True, text=True)
        os.remove(chk)
        if r.returncode: print(r.stdout + r.stderr); sys.exit(1)
        syn = '  syntax OK'
    else:
        syn = '  syntax NOT CHECKED (no node: verify.py is the check)'
    print('built dist/' + os.path.basename(OUT) + ' (%d fragments, %.0f KB)%s' % (len(files), os.path.getsize(OUT) / 1024, syn))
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
