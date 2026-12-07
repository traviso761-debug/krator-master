#!/usr/bin/env python3
"""Concatenate src/* and core/* into dist/yusar.html (Cyberpunk Yusar Modular Building Kit, kits/yusar/README.md).
Built directly on core/engine in place (core/engine/README.md) with KMODHOUSE (10-core-modhouse.js + 20-modhouse-donors.js
+ host seed bar), KratorFurniture ('yusar-wheel', 'eternian', 'sw-arcology', 'pylon', 'post-apoc', 'scrap', 'generic'),
and KratorInteriors ('yusar-wheel', 'eternian', 'post-apoc').
Packed PBR textures named in materials.json (plus f_* catalog furniture detail maps) are read in place from committed .webp
packs strictly under kits/*/tex/ with zero duplicate binary files and zero backwards edges.

Usage: python3 tools/build.py kits/yusar
       KRATOR_ALLOW_PLAIN_BUILD=1 python3 build.py
       python3 build.py [--no-checks] [--vendor-check] [--list-sources]
"""
import base64, hashlib, json, os, re, subprocess, sys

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
    """node for the syntax check: $NODE, then PATH, then common install paths."""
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


KIT_ID = 'yusar'
OUT = os.path.join(DIST, KIT_ID + '.html')
CORE_DIRS = [os.path.join(ROOT, 'core', *d.split('/')) for d in (
    'shader', 'rand', 'drawn', 'materials/record', 'tags', 'furnish', 'atmos', 'door', 'walk', 'walk/box', 'space', 'mask')]

sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost  # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky  # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
import engine as kengine  # noqa: E402

MODHOUSE_HOST = ['11-modhouse-seed.js', '96m-modhouse-host.js']
CORE_HOST = khost.SHELL + kengine.HOST + kengine.INTERIORS_HOST + MODHOUSE_HOST
INTERIOR_SETS = ['yusar-wheel', 'eternian', 'post-apoc']
VENDORED = {}
FURN_CULTURES = ['yusar-wheel', 'eternian', 'sw-arcology', 'pylon', 'post-apoc', 'scrap', 'generic', 'generic-goods', 'jobs', 'arms']
VIRTUAL = {'26-matlib-pack.js', '38-furniture-bundle.js', kengine.INTERIORS_FRAGMENT}
BUNDLE_GLOBALS = ('KratorFurniture',) + kengine.INTERIORS_GLOBALS
SIDE = None if '--inline-packs' in sys.argv else {}

_LFS_DIR = None


def _lfs_objects_dir():
    global _LFS_DIR
    if _LFS_DIR is not None:
        return _LFS_DIR or None
    _LFS_DIR = ''
    try:
        r = subprocess.run(['git', 'rev-parse', '--git-common-dir'], cwd=ROOT, capture_output=True, text=True, encoding='utf-8')
        if r.returncode == 0 and r.stdout.strip():
            gd = r.stdout.strip()
            if not os.path.isabs(gd):
                gd = os.path.abspath(os.path.join(ROOT, gd))
            cand = os.path.join(gd, 'lfs', 'objects')
            if os.path.isdir(cand):
                _LFS_DIR = cand
    except Exception:
        pass
    return _LFS_DIR or None


def _read_webp(path):
    with open(path, 'rb') as fh:
        raw = fh.read()
    if BSRC.LISTING:
        return b''
    if raw.startswith(b'version https://git-lfs'):
        m = re.search(rb'oid sha256:([0-9a-f]{64})', raw)
        lfs = _lfs_objects_dir()
        if m and lfs:
            oid = m.group(1).decode('ascii')
            obj = os.path.join(lfs, oid[:2], oid[2:4], oid)
            if os.path.isfile(obj):
                with open(obj, 'rb') as ofh:
                    return ofh.read()
        buildlib.refuse_pointer(path, 'kits/yusar/build.py')
    return raw


def pack_fragment(side):
    """Build 26-matlib-pack.js for 'yusar' from materials.json reading committed .webp packs in place."""
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    with open(os.path.join(HERE, 'materials.json'), encoding='utf-8') as fh:
        spec = json.load(fh).get('families', {})
    src_packs = {}
    out = []
    for fam in sorted(spec):
        meta = spec[fam]
        src_ref = meta.get('srcTex', '')
        rel_tex, src_fam = src_ref.split(':', 1)
        if not rel_tex.startswith('kits/'):
            raise RuntimeError('materials.json %s points outside kits/*: %s' % (fam, src_ref))
        tex_dir = os.path.join(ROOT, *rel_tex.split('/'))
        if tex_dir not in src_packs:
            with open(os.path.join(tex_dir, 'pack.json'), encoding='utf-8') as pfh:
                src_packs[tex_dir] = json.load(pfh).get('families', {})
        e = src_packs[tex_dir][src_fam]
        tint_cfg = meta.get('tint') or e['tint']
        rec = {
            'lib': meta.get('lib', e['lib']),
            'scale': meta.get('scale', e['scale']),
            'metal': meta.get('metal', e['metal']),
            'normalScale': meta.get('normalScale', e['normalScale']),
            'specular': meta.get('specular', e.get('specular', 0.3)),
            'breakup': meta.get('breakup', e.get('breakup')),
            'tint': tint_cfg.get('keep', e['tint']['keep']),
            'mean': e['tint']['mean'] if tint_cfg.get('mean') is None else tint_cfg['mean'],
        }
        for k, fn in sorted(e['files'].items()):
            raw = _read_webp(os.path.join(tex_dir, fn))
            rec[k] = '' if BSRC.LISTING else ('data:image/webp;base64,' + base64.b64encode(raw).decode('ascii'))
        out.append(' %s: %s' % (json.dumps(fam), json.dumps(rec, sort_keys=True)))

    # Bind f_* triplanar furniture detail maps from kits/catalog/tex/pack.json so 91f-furnish.js textures 100% of furniture
    cat_tex = os.path.join(ROOT, 'kits', 'catalog', 'tex')
    cat_pj = os.path.join(cat_tex, 'pack.json')
    if os.path.isfile(cat_pj):
        with open(cat_pj, encoding='utf-8') as cfh:
            cat_fams = json.load(cfh).get('families', {})
        for cfam in sorted(cat_fams):
            fkey = 'f_' + cfam
            if fkey in spec:
                continue
            ce = cat_fams[cfam]
            fn = ce.get('files', {}).get('map')
            if not fn:
                continue
            raw = _read_webp(os.path.join(cat_tex, fn))
            frec = {
                'lib': ce['lib'],
                'scale': ce['scale'],
                'metal': ce.get('metal', 0),
                'normalScale': ce.get('normalScale', 1.0),
                'specular': ce.get('specular', 0.25),
                'breakup': ce.get('breakup'),
                'tint': ce['tint']['keep'],
                'mean': ce['tint']['mean'],
                'map': '' if BSRC.LISTING else ('data:image/webp;base64,' + base64.b64encode(raw).decode('ascii')),
            }
            out.append(' %s: %s' % (json.dumps(fkey), json.dumps(frec, sort_keys=True)))

    body = '{\n' + ',\n'.join(out) + '\n}'
    if side is not None:
        side[KIT_ID] = body
        return matlib_pack.loader(KIT_ID)
    return ('/* ============================== LIBRARY PACK (generated) ==============================\n'
            '   build.py writes this from materials.json. Do not edit. */\n'
            "KMAT.pack('%s', %s);\n" % (KIT_ID, body))


def virtual_bodies():
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    return dict({
        '26-matlib-pack.js': pack_fragment(SIDE),
        '38-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES, harvested=True),
    }, **kengine.interiors(INTERIOR_SETS))


RE_DECL = re.compile(r'^(?:const|let|var|function|class)\s+([A-Za-z_$][\w$]*)', re.M)
RE_SEED = re.compile(r'defBuilding\(\{[^}]*?\bseed\s*:\s*(\d+)', re.S)
RE_KEY = re.compile(r'defBuilding\(\{\s*key\s*:\s*[\'"]([^\'"]+)[\'"]')
RE_PREFIX = re.compile(r'(?://|/\*)\s*prefix:\s*(\w+)')
GENERIC = {'seed', 'base', 'dir', 'pos', 'tmp', 'i', 'j', 'k', 'n', 'p', 't', 'x', 'y', 'z',
           'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'm', 'q', 'r', 's', 'u', 'v', 'w'}


def sources():
    paths = {}
    for d in CORE_DIRS:
        paths.update({f: os.path.join(d, f) for f in os.listdir(d) if f[0].isdigit() and f.endswith('.js')})
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths['20-modhouse-donors.js'] = os.path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js')
    for hf in khost.SHELL + kengine.HOST + kengine.INTERIORS_HOST:
        paths[hf] = khost.path(hf)
    for mf in MODHOUSE_HOST:
        paths[mf] = os.path.join(ROOT, 'core', 'modhouse', 'host', mf)
    paths.update(psky.paths(psky.SKY))
    paths.update(kengine.paths())
    core = dict(paths)
    if os.path.isdir(SRC):
        paths.update({f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()})
    return paths, core


def main():
    paths, core = sources()
    vb = virtual_bodies()
    BSRC.report(paths, vendored=VENDORED.values())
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
            if not f.endswith('.js') or f in VIRTUAL or f in CORE_HOST or f == '20-modhouse-donors.js':
                continue
            for m in RE_DECL.finditer(bodies[f]):
                decl.setdefault(m.group(1), set()).add(f)
        for n in BUNDLE_GLOBALS:
            if n in decl:
                errs.append('top-level name `%s` in %s clashes with the generated bundle' % (
                    n, ', '.join(sorted(decl[n]))))
        for n, fs in sorted(decl.items()):
            if len(fs) > 1:
                errs.append('top-level name `%s` declared in more than one fragment: %s' % (
                    n, ', '.join(sorted(fs))))
            if n in GENERIC and not all(is_core(f) for f in fs):
                errs.append('top-level name `%s` (%s) is too generic for a shared scope' % (
                    n, ', '.join(sorted(fs))))
        seeds = {}
        for f in files:
            if f in VIRTUAL or is_core(f):
                continue
            for m in RE_SEED.finditer(bodies[f]):
                s_val = int(m.group(1))
                seeds.setdefault(s_val, []).append(f)
                if not (34501 <= s_val <= 34599):
                    errs.append('%s: seed %d outside Yusar range 34501..34599' % (f, s_val))
            keys = RE_KEY.findall(bodies[f])
            nseed = len(RE_SEED.findall(bodies[f]))
            if len(keys) != nseed:
                errs.append('%s: %d defBuilding keys but %d seeds' % (f, len(keys), nseed))
        for s, fs in seeds.items():
            if len(fs) > 1:
                errs.append('seed %d claimed twice: %s' % (s, ', '.join(fs)))
        for f in files:
            if not (re.match(r'(?:[4-7]\d|88)[a-z]?-', f) and f.endswith('.js')) or is_core(f) or f in VIRTUAL:
                continue
            m = RE_PREFIX.match(bodies[f])
            if not m:
                errs.append('%s: building/kit fragments must start with `// prefix: ysu`' % f)
                continue
            for n in RE_DECL.findall(bodies[f]):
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
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        html = _mp.write_sidecar(SIDE, html, os.path.dirname(OUT), KIT_ID + '.tex.js', prune=True)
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
    print('built dist/' + KIT_ID + '.html (%d fragments, %.0f KB)%s' % (len(files), os.path.getsize(OUT) / 1024, syn))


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
    if '--vendor-check' in sys.argv:
        sys.exit(0 if vendor_check() else 1)
    main()
