#!/usr/bin/env python3
"""Concatenate src/*, kits/vrivolci, kits/construction, kits/fauna, biomes/shighlands, and core/* into
dist/tallwalls.html (Tallwalls / Talodunon / Da-Talwal, Citadel of the Free Giants on Greenstep:
settlements/tallwalls/PLAN.md).

Built on core/engine, core/modhouse, core/city (+ core/city/cavern), core/terrain/39-core-cavern.js,
core/cavelight, core/water, core/terrain/43-core-ground.js, core/simulation, and core/region in place.

Usage: python3 tools/build.py settlements/tallwalls
       python3 build.py [--no-checks]
       python3 build.py --vendor-check
"""
import hashlib, json, os, re, subprocess, sys

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'src')
DIST = os.path.join(HERE, 'dist')
ROOT = os.path.dirname(os.path.dirname(HERE))

sys.path.insert(0, os.path.join(ROOT, 'tools'))
import buildlib  # noqa: E402
buildlib.through_tools_build(__file__)
import build_sources as BSRC  # noqa: E402

_cp = os.path.join(ROOT, 'tools', 'check_port.py')
if os.path.isfile(_cp) and not any(a in ('--no-checks', '--vendor-check', '--list-sources', '--help', '-h') for a in sys.argv[1:]):
    if subprocess.call([sys.executable, _cp, '--quiet', HERE]) != 0:
        sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')


def find_node():
    import glob as _g, shutil as _sh
    env = os.environ.get('NODE')
    if env:
        hit = _sh.which(env) or (env if os.path.isfile(env) else None)
        if hit:
            return hit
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


PAGE_ID = 'tallwalls'
KIT_ID = 'vrivolci'
OUT = os.path.join(DIST, PAGE_ID + '.html')
KVR_DIR = os.path.join(ROOT, 'kits', 'vrivolci')
CONS_DIR = os.path.join(ROOT, 'kits', 'construction')

CORE_DIRS = [os.path.join(ROOT, 'core', *d.split('/')) for d in (
    'shader', 'rand', 'drawn', 'materials/record', 'tags', 'furnish', 'atmos',
    'door', 'walk', 'walk/box', 'space', 'mask', 'clock')]
CORE_SOCKETS_SYM = os.path.join(ROOT, 'core', 'sockets', '38-symbols.js')

sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost  # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky  # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
import engine as kengine  # noqa: E402
sys.path.insert(0, KVR_DIR)
import vrivolci as kvr  # noqa: E402

CORE_HOST = khost.SHELL + kengine.HOST + kengine.INTERIORS_HOST
INTERIOR_SETS = ['vrivolci']
_B = lambda *p: os.path.join(ROOT, *p)

CITY_FILES = [
    '10-city-core.js', '12-city-index.js', '15-city-ground.js', '20-city-plan.js',
    '25-city-site.js', '31-city-steps-b.js', '32-city-steps-c.js', '33-city-strategies.js',
    '34-city-radial.js', '35-city-squares.js', '36-city-covered.js', '37-city-grid.js',
    '40-city-kcity.js',
    '../kits/10-core-kits.js', '42-city-multikit.js', '53-city-host-multikit.js'
]
CITY_PATHS = [_B('core', 'city', f) for f in CITY_FILES]

EXTRA_CORE = {
    '07-core-export.js': _B('core', 'export', '07-core-export.js'),
    '09-core-export-adapters.js': _B('core', 'export', '09-core-export-adapters.js'),
    '10e-core-export-scene.js': _B('core', 'export', '10-core-export-scene.js'),
    '10m-core-modhouse.js': _B('core', 'modhouse', '10-core-modhouse.js'),
    '20w-core-water.js': _B('core', 'water', '20-core-water.js'),
    '21w-core-water-shore.js': _B('core', 'water', '21-core-water-shore.js'),
    '22w-core-water-flow.js': _B('core', 'water', '22-core-water-flow.js'),
    '50w-core-water-draw.js': _B('core', 'water', '50-core-water-draw.js'),
    '51w-core-water-kinds.js': _B('core', 'water', '51-core-water-kinds.js'),
    '32b-city-cavern.js': _B('core', 'city', 'cavern', '10-city-cavern.js'),
    '32c-city-54-construct.js': _B('core', 'city', '54-city-host-construct.js'),
    '32d-cons-10-site.js': _B('kits', 'construction', 'src', '10-cons-site.js'),
    '32e-cons-20-lib.js': _B('kits', 'construction', 'src', '20-cons-lib.js'),
    '34r-00-region-core.js': _B('core', 'region', '00-region-core.js'),
    '34r-50-region-valley.js': _B('core', 'region', '50-region-valley.js'),
    '34r-60-vrivolci-tune.js': _B('core', 'region', 'data', 'vrivolci-tune.js'),
    '39c-core-cavern.js': _B('core', 'terrain', '39-core-cavern.js'),
    '39d-cavelight.js': _B('core', 'cavelight', '10-core-cavelight.js'),
    '43g-core-ground.js': _B('core', 'terrain', '43-core-ground.js'),
    '90c-cavelight-host.js': _B('core', 'cavelight', '90-core-cavelight-host.js'),
}
for _sf in sorted(os.listdir(_B('core', 'simulation'))):
    if re.match(r'^77-sim-.*\.js$', _sf):
        EXTRA_CORE['34a-' + _sf] = _B('core', 'simulation', _sf)

BIO_BAND = {
    '93b-bio-10-core-head.js': _B('core', 'biome', '10-core-head.js'),
    '93b-bio-20-core-kit.js': _B('core', 'biome', '20-core-kit.js'),
    '93b-bio-30-core-foliage.js': _B('core', 'biome', '30-core-foliage.js'),
    '93b-bio-31b-core-leafset.js': _B('core', 'biome', '31b-core-leafset.js'),
    '93b-bio-31j-core-joint.js': _B('core', 'biome', '31j-core-joint.js'),
    '93b-bio-34-core-impostor.js': _B('core', 'biome', '34-core-impostor.js'),
    '93b-bio-40-core-place.js': _B('core', 'biome', '40-core-place.js'),
    '93b-bio-50-biome-shigh-species.js': _B('biomes', 'shighlands', 'src', '50-biome-shigh-species.js'),
    '93b-bio-55-biome-shigh-trees.js': _B('biomes', 'shighlands', 'src', '55-biome-shigh-trees.js'),
    '93b-bio-60-biome-shigh-floor.js': _B('biomes', 'shighlands', 'src', '60-biome-shigh-floor.js'),
    '93b-bio-70-biome-shigh.js': _B('biomes', 'shighlands', 'src', '70-biome-shigh.js'),
}

VENDORED = {}
FURN_CULTURES = ['vrivolci', 'talovolci', 'dalab', 'shumari', 'generic', 'generic-goods', 'jobs', 'arms', 'scrap']
FAUNA_GROUPS = ['crawlers', 'flyers']
VIRTUAL = {
    '26-matlib-pack.js', '26b-shigh-matlib-pack.js', '26c-cons-matlib-pack.js',
    '32a-kcity-bundle.js', '38-furniture-bundle.js', '38f-fauna-bundle.js', kengine.INTERIORS_FRAGMENT
}
BUNDLE_GLOBALS = ('KratorFurniture', 'KratorFauna', 'KCITY') + kengine.INTERIORS_GLOBALS
SIDE = None if '--inline-packs' in sys.argv else {}


def kcity_bundle():
    body = []
    for p in CITY_PATHS:
        rel = os.path.relpath(p, ROOT).replace(os.sep, '/')
        with open(p, encoding='utf-8') as fh:
            body.append('\n/* ---- %s ---- */\n%s' % (rel, fh.read()))
        if rel.endswith('40-city-kcity.js'):
            body.append('\nwindow.KCITY = KCITY;\n')
    return (
        '/* KCITY: core/city + cavern in one closure (settlements/tallwalls/build.py). GENERATED: edit core/city. */\n'
        'var KCITY = (function(window){\n' + ''.join(body) +
        '\nKCITY.lib = { SL: SL, OCC: OCC, Raster: Raster, V: V, KSPACE: KSPACE, obb: obb, obbCorners: obbCorners,\n'
        '  inPoly: inPoly, offsetConvex: offsetConvex, plan: function(){ return PLAN; } };\n'
        'return KCITY;\n})(Object.create(window));\n'
    )


def shigh_matlib_pack(mp):
    sh_dir = os.path.join(ROOT, 'biomes', 'shighlands')
    sd = os.path.join(sh_dir, 'stations')
    other_fams = set()
    common_fams = set()
    if os.path.isdir(sd):
        for st in sorted(os.listdir(sd)):
            sj = os.path.join(sd, st, 'station.json')
            if os.path.isfile(sj):
                with open(sj, encoding='utf-8') as fh:
                    fams = json.load(fh).get('families', [])
                if st in ('common', 'conifers'):
                    common_fams.update(fams)
                else:
                    other_fams.update(fams)
    keep_kground = {'ground.puna', 'ground.gravel', 'rock.basalt'}
    excl = sorted(((other_fams - common_fams) - keep_kground) | {
        'bark.banded', 'bark.helix', 'bark.juniper', 'bark.rind', 'bark.rope', 'bark.skirt',
        'daisy', 'tussock',
        'ground.moss', 'ground.needles', 'ground.paramo', 'ground.snow', 'ground.sphagnum', 'ground.wetmoss',
        'needle.juniper', 'needle.pine', 'needle.spruce',
    })
    return mp.fragment(sh_dir, 'shigh', exclude=excl, side=SIDE, own=True)


def virtual_bodies():
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack as _mp
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'fauna'))
    import fauna_bundle
    return dict({
        '26-matlib-pack.js': _mp.fragment(KVR_DIR, KIT_ID, exclude=['tarred'], side=SIDE, own=True),
        '26b-shigh-matlib-pack.js': shigh_matlib_pack(_mp),
        '26c-cons-matlib-pack.js': _mp.fragment(CONS_DIR, 'construction', exclude=['brick', 'bundle', 'canvas', 'ground'], side=SIDE, own=True),
        '32a-kcity-bundle.js': kcity_bundle(),
        '38-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES, tex=True, side=SIDE),
        '38f-fauna-bundle.js': fauna_bundle.bundle(FAUNA_GROUPS, tex=True),
    }, **kengine.interiors(INTERIOR_SETS))


RE_DECL = re.compile(r'^(?:const|let|var|function|class)\s+([A-Za-z_$][\w$]*)', re.M)
GENERIC = {'seed', 'base', 'dir', 'pos', 'tmp', 'i', 'j', 'k', 'n', 'p', 't', 'x', 'y', 'z',
           'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'm', 'q', 'r', 's', 'u', 'v', 'w'}


def sources():
    paths = {}
    for d in CORE_DIRS:
        paths.update({f: os.path.join(d, f) for f in os.listdir(d) if f[0].isdigit() and f.endswith('.js')})
    if os.path.isfile(CORE_SOCKETS_SYM):
        paths['38-symbols.js'] = CORE_SOCKETS_SYM
    paths.update({f: khost.path(f) for f in CORE_HOST})
    paths.update(psky.paths(psky.SKY))
    paths.update(kengine.paths())
    paths.update({f: p for f, p in kvr.paths().items() if f != '89-rows.js'})
    paths.update(EXTRA_CORE)
    paths.update(BIO_BAND)
    core = dict(paths)
    if os.path.isdir(SRC):
        paths.update({f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()})
    return paths, core


def main():
    paths, core = sources()
    vb = virtual_bodies()
    BSRC.report(
        dict(paths, **{'core/city/' + f: _B('core', 'city', f) for f in CITY_FILES}),
        vendored=VENDORED.values()
    )
    files = sorted(list(paths) + list(vb))
    bodies = dict(vb)
    for f in files:
        if f not in vb:
            with open(paths[f], encoding='utf-8', newline='') as fh:
                bodies[f] = fh.read()
    is_core = lambda f: f in core and paths[f] == core[f]
    errs = []
    if '--no-checks' not in sys.argv:
        decl = {}
        for f in files:
            if not f.endswith('.js') or f in VIRTUAL or f in CORE_HOST or f in BIO_BAND or f in EXTRA_CORE:
                continue
            for m in RE_DECL.finditer(bodies[f]):
                decl.setdefault(m.group(1), set()).add(f)
        for n in BUNDLE_GLOBALS:
            if n in decl:
                errs.append('top-level name `%s` in %s clashes with a generated bundle' % (
                    n, ', '.join(sorted(decl[n]))))
        for n, fs in sorted(decl.items()):
            if len(fs) > 1:
                errs.append('top-level name `%s` declared in more than one fragment: %s' % (
                    n, ', '.join(sorted(fs))))
            if n in GENERIC and not all(is_core(f) for f in fs):
                errs.append('top-level name `%s` (%s) is too generic for a shared scope' % (
                    n, ', '.join(sorted(fs))))
    if errs:
        print('BUILD RULES FAILED:')
        for e in errs:
            print('  -', e)
        sys.exit(1)

    html = ''.join(bodies[f] for f in files)
    os.makedirs(DIST, exist_ok=True)
    if SIDE is not None:
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        html = _mp.write_sidecar(SIDE, html, os.path.dirname(OUT), PAGE_ID + '.tex.js', prune=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(html)
    manifest = {f.replace(os.sep, '/'): hashlib.sha1(bodies[f].encode('utf-8')).hexdigest()[:12] for f in files}
    with open(os.path.join(HERE, 'build-manifest.json'), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(manifest, fh, indent=1, sort_keys=True)
        fh.write('\n')
    body = html.rsplit('<script>', 1)[1].rsplit('</script>', 1)[0]
    node = find_node()
    if node:
        chk = os.path.join(HERE, '.syntax.js')
        with open(chk, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(body)
        r = subprocess.run([node, '--check', chk], capture_output=True, text=True)
        os.remove(chk)
        if r.returncode:
            print(r.stdout + r.stderr)
            sys.exit(1)
        syn = '  syntax OK'
    else:
        syn = '  syntax NOT CHECKED (no node: verify.py is the check)'
    print('built dist/' + PAGE_ID + '.html (%d fragments, %.0f KB)%s' % (len(files), os.path.getsize(OUT) / 1024, syn))


def vendor_check():
    bad = 0
    paths, core = sources()
    for f in sorted(core):
        if paths[f] != core[f]:
            print('  !  src/%-12s shadows %s' % (f, os.path.relpath(core[f], ROOT)))
            bad += 1
    print('vendor-check: ' + ('OK' if not bad else 'DRIFT'))
    return not bad


if __name__ == '__main__':
    if '--list-sources' in sys.argv:
        paths, _ = sources()
        BSRC.report(dict(paths, **{'core/city/' + f: _B('core', 'city', f) for f in CITY_FILES}), vendored=VENDORED.values())
        sys.exit(0)
    if '--vendor-check' in sys.argv:
        sys.exit(0 if vendor_check() else 1)
    main()
