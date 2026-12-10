#!/usr/bin/env python3
"""Fulcrum, the Eternal State's capital (settlements/fulcrum/PLAN.md): the first ward drawn (step F3).

Reads in place: core/engine and the Eternian kit (kits/eternian/src, its modular extras in kits/eternian/extra: ETMOD and
the towers, on core/modhouse), kits/transit (KCANAL: quays, bridges, vessels), core/city/hex (KCITY.hex: the plan and
its fill) on core/space, and core/host, core/water, core/atmos, core/drawn, core/sched, core/mask, core/walk, core/door,
core/furnish, core/tags, core/export. The texture pack is kits/eternian/tex, written beside the page as a sidecar.

    python3 tools/build.py settlements/fulcrum
    python3 build.py --vendor-check    # report any src/ fragment shadowing core, kits/eternian or kits/transit
"""
import hashlib, io, json, os, re, subprocess, sys

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'src')
DIST = os.path.join(HERE, 'dist')
ROOT = os.path.dirname(os.path.dirname(HERE))

sys.path.insert(0, os.path.join(ROOT, 'tools'))
import buildlib                                     # noqa: E402
if '--vendor-check' not in sys.argv:
    buildlib.through_tools_build(__file__)
import build_sources as BSRC                        # noqa: E402

# Core adoption (PLAN.md section 1; checked by tools/check_core_use.py)
CORE_TAKEN = (
    'core/shader', 'core/rand', 'core/mask', 'core/drawn', 'core/sched',
    'core/materials', 'core/tags', 'core/furnish', 'core/water', 'core/atmos',
    'core/door', 'core/walk', 'core/export', 'core/host', 'core/engine',
    'core/space', 'core/city', 'core/modhouse', 'core/lod',
)

BUILD_ID = 'fulcrum'
PACK_KEY = 'eternian'
OUT = os.path.join(DIST, BUILD_ID + '.html')
ET_DIR = os.path.join(ROOT, 'kits', 'eternian')
ET_SRC = os.path.join(ET_DIR, 'src')
ET_EXTRA = os.path.join(ET_DIR, 'extra')
ET_TEX_PACK = os.path.join(ET_DIR, 'tex', 'pack.json')
TR_DIR = os.path.join(ROOT, 'kits', 'transit')

_cp = os.path.join(ROOT, 'tools', 'check_port.py')
if (not BSRC.LISTING and '--vendor-check' not in sys.argv and '--no-checks' not in sys.argv and os.path.isfile(_cp)):
    if subprocess.call([sys.executable, _cp, '--quiet', HERE]) != 0:
        sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')

sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost                                # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky                          # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
import engine as kengine                            # noqa: E402
sys.path.insert(0, TR_DIR)
import transit as ktransit                          # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
import matlib_pack as _mp                           # noqa: E402

CORE_DIRS = [
    os.path.join(ROOT, 'core', *d.split('/'))
    for d in ('shader', 'rand', 'mask', 'drawn', 'sched', 'materials/record', 'tags',
              'furnish', 'water', 'atmos', 'door', 'walk', 'walk/box', 'lod')
]
EXPORT_FILES = ['core/export/07-core-export.js', 'core/export/09-core-export-adapters.js']
MODHOUSE_HOST = ['11-modhouse-seed.js', '96m-modhouse-host.js']
CORE_HOST = list(dict.fromkeys(khost.FULL + kengine.HOST + kengine.INTERIORS_HOST + khost.KEYS + MODHOUSE_HOST))
INTERIOR_SETS = ['eternian']
FURN_CULTURES = ['eternian', 'generic', 'generic-goods', 'jobs', 'scrap', 'arms']

# plain fragments read in place, by the name they take in the page (the page sorts by name)
PLAIN = {
    '20-core-space.js': 'core/space/20-core-space.js',
    '10-core-modhouse.js': 'core/modhouse/10-core-modhouse.js',
    '20-modhouse-donors.js': 'core/modhouse/20-modhouse-donors.js',
    '38-city-hex.js': 'core/city/hex/38-city-hex.js',
    '39-city-hex-infill.js': 'core/city/hex/39-city-hex-infill.js',
}
# the Eternian kit's modular extras: the record engines and their drawers, not the sheet's rows or views
ET_EXTRA_FILES = ['88p-et-mod-record.js', '88q-et-mod-parts.js', '88r-et-mod-houses.js', '88t-et-tower-record.js', '88u-et-tower-draw.js',
                  '88v-et-comb-record.js', '88w-et-comb-draw.js',
                  '88x-et-granary-record.js', '88y-et-granary-draw.js']
ET_SKIP = {'00-head.html', '89-rows.js'}
TR_DATA_SET = set(ktransit.DATA_FILES)

SIDE = None if '--inline-packs' in sys.argv else {}
VIRTUAL = {'26-matlib-pack.js', '38-furniture-bundle.js', kengine.INTERIORS_FRAGMENT}
BUNDLE_GLOBALS = ('KratorFurniture',) + kengine.INTERIORS_GLOBALS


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
    for pat in ('/opt/node*/bin/node', '/usr/local/bin/node', os.path.expanduser('~/.nvm/versions/node/*/bin/node')):
        hits = [h for h in sorted(_g.glob(pat), key=ver, reverse=True) if os.access(h, os.X_OK)]
        if hits:
            return hits[0]
    return None


def virtual_bodies():
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    return dict({
        '26-matlib-pack.js': _mp.fragment(ET_DIR, PACK_KEY, side=SIDE),
        '38-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES),
    }, **kengine.interiors(INTERIOR_SETS))


RE_DECL = re.compile(r'^(?:const|let|var|function|class)\s+([A-Za-z_$][\w$]*)', re.M)
RE_SEED = re.compile(r'defBuilding\(\{[^}]*?\bseed\s*:\s*(\d+)', re.S)
GENERIC = {'seed', 'base', 'dir', 'pos', 'tmp', 'i', 'j', 'k', 'n', 'p', 't', 'x', 'y', 'z',
           'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'm', 'q', 'r', 's', 'u', 'v', 'w'}


def sources():
    paths = {}
    for d in CORE_DIRS:
        paths.update({f: os.path.join(d, f) for f in os.listdir(d) if f[0].isdigit() and f.endswith('.js')})
    for rel in EXPORT_FILES:
        paths[os.path.basename(rel)] = os.path.join(ROOT, *rel.split('/'))
    paths.update({f: khost.path(f) for f in CORE_HOST if f not in MODHOUSE_HOST})
    paths.update({f: os.path.join(ROOT, 'core', 'modhouse', 'host', f) for f in MODHOUSE_HOST})
    paths.update(psky.paths(psky.SKY))
    paths.update(kengine.paths())
    paths.update({f: os.path.join(ROOT, *rel.split('/')) for f, rel in PLAIN.items()})
    core = dict(paths)
    for f in os.listdir(ET_SRC):
        if f[0].isdigit() and f not in ET_SKIP:
            paths[f] = os.path.join(ET_SRC, f)
    paths.update({f: os.path.join(ET_EXTRA, f) for f in ET_EXTRA_FILES})
    paths.update(ktransit.paths())
    upstream = dict(paths)
    if os.path.isdir(SRC):
        paths.update({f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()})
    return paths, core, upstream


def sort_key(f):
    # kits/transit's [G data] fragments (40-tr-canal, 41-tr-locks, 42-tr-transit) go before this build's own 4x data
    if f in TR_DATA_SET:
        return ('39t-' + f, f)
    return (f, f)


def main():
    BSRC.note(*(ktransit.rel_paths(ROOT) +
                ([os.path.relpath(ET_TEX_PACK, ROOT).replace(os.sep, '/')] if os.path.isfile(ET_TEX_PACK) else [])))
    paths, core, upstream = sources()
    if BSRC.LISTING:
        BSRC.report(paths)
        return
    vb = virtual_bodies()
    files = sorted(list(paths) + list(vb), key=sort_key)
    bodies = dict(vb)
    for f in files:
        if f not in vb:
            with io.open(paths[f], encoding='utf-8', newline='') as fh:
                raw = fh.read()
            if f.endswith('.js'):
                rel = os.path.relpath(paths[f], ROOT).replace(os.sep, '/')
                bodies[f] = '/* ---- %s ---- */\n%s' % (rel, raw)
            else:
                bodies[f] = raw
    BSRC.report(paths)
    is_core = lambda f: f in core and paths[f] == core[f]
    own = lambda f: os.path.dirname(paths.get(f, '')) == SRC
    errs = []
    if '--no-checks' not in sys.argv:
        decl = {}
        for f in files:
            if not f.endswith('.js') or f in VIRTUAL or f in CORE_HOST or f in ('07-core-export.js', '09-core-export-adapters.js'):
                continue
            for m in RE_DECL.finditer(bodies[f]):
                decl.setdefault(m.group(1), set()).add(f)
        for n in BUNDLE_GLOBALS:
            if n in decl:
                errs.append('top-level name `%s` in %s clashes with a generated bundle' % (n, ', '.join(sorted(decl[n]))))
        for n, fs in sorted(decl.items()):
            if len(fs) > 1:
                errs.append('top-level name `%s` declared in more than one fragment: %s' % (n, ', '.join(sorted(fs))))
            if n in GENERIC and not all(is_core(f) for f in fs):
                errs.append('top-level name `%s` (%s) is too generic for a shared scope' % (n, ', '.join(sorted(fs))))
        seeds = {}
        for f in files:
            if f in VIRTUAL or is_core(f):
                continue
            for m in RE_SEED.finditer(bodies[f]):
                seeds.setdefault(int(m.group(1)), []).append(f)
        for s, fs in seeds.items():
            if len(fs) > 1:
                errs.append('seed %d claimed twice: %s' % (s, ', '.join(fs)))
        for f in files:   # this build's own 4x-7x fragments: a prefix line, and top-level names that start with it
            if not (own(f) and re.match(r'[4-7]\d[a-z]?-', f) and f.endswith('.js')):
                continue
            raw_body = re.sub(r'^/\* ---- [^\n]+ ---- \*/\n', '', bodies[f])
            m = re.match(r'// prefix: (\w+)', raw_body)
            if not m:
                errs.append('%s: 4x-7x fragments start with `// prefix: xx`' % f)
                continue
            for n in RE_DECL.findall(raw_body):
                if not n.lower().startswith(m.group(1).lower()):
                    errs.append('%s: top-level name `%s` does not start with prefix `%s`' % (f, n, m.group(1)))
    if errs:
        print('BUILD RULES FAILED:')
        for e in errs:
            print('  -', e)
        sys.exit(1)
    html = ''.join(bodies[f] for f in files)
    os.makedirs(DIST, exist_ok=True)
    if SIDE:
        html = _mp.write_sidecar(SIDE, html, DIST, BUILD_ID + '.tex.js', prune=False)
    with io.open(OUT, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(html)
    manifest = {f: hashlib.sha1(bodies[f].encode('utf-8')).hexdigest()[:12] for f in files}
    with io.open(os.path.join(HERE, 'build-manifest.json'), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(manifest, fh, indent=1, sort_keys=True)
        fh.write('\n')
    body = html.rsplit('<script>', 1)[1].rsplit('</script>', 1)[0]
    node = find_node()
    if node:
        chk = os.path.join(HERE, '.syntax.js')
        with io.open(chk, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(body)
        r = subprocess.run([node, '--check', chk], capture_output=True, text=True)
        if os.path.exists(chk):
            os.remove(chk)
        if r.returncode:
            print(r.stdout + r.stderr)
            sys.exit(1)
        syn = '  syntax OK'
    else:
        syn = '  syntax NOT CHECKED (no node)'
    print('built dist/%s.html (%d fragments, %.0f KB)%s' % (BUILD_ID, len(files), os.path.getsize(OUT) / 1024.0, syn))


def vendor_check():
    paths, _, upstream = sources()
    bad = 0
    for f in sorted(upstream):
        if paths[f] != upstream[f]:
            print('  !  src/%-18s shadows %s' % (f, os.path.relpath(upstream[f], ROOT).replace(os.sep, '/')))
            bad += 1
    print('vendor-check: ' + ('OK' if not bad else 'SHADOWS'))
    return not bad


if __name__ == '__main__':
    if '--vendor-check' in sys.argv:
        sys.exit(0 if vendor_check() else 1)
    main()
