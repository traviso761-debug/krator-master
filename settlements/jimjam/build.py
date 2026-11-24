#!/usr/bin/env python3
"""Build the Jimjam kit page from sorted source and target fragments."""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
import hashlib
import json
import os
import re
import subprocess
import sys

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


HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(HERE)), 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
ROOT = os.path.dirname(os.path.dirname(HERE))
SRC = os.path.join(HERE, 'src')
TARGET = os.path.join(HERE, 'targets', 'kit')
DIST = os.path.join(HERE, 'dist')
CORE = os.path.join(ROOT, 'core', 'materials')
SHARED_MATERIALS = ['20-textures.js', '22-materials.js', '68-mat-v5.js']
SOCKETS = os.path.join(ROOT, 'core', 'sockets')
LOD_DIR = os.path.join(ROOT, 'core', 'lod')        # shared level of detail (core/lod/README.md)
LOD_FILES = sorted(f for f in os.listdir(LOD_DIR) if f[:1].isdigit())
# the material records (core/materials/record: KMAT, TEX and the browser loader) and the library pack
RECORD_DIR = os.path.join(ROOT, 'core', 'materials', 'record')
RECORD_FILES = ['23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js']   # not 24-tex-def.js: its TEX clashes with core/materials 20-textures.js (as in Ys)
TEX_DIR = os.path.join(HERE, 'tex')        # tools/textures/pack.py writes it from materials.json
PACK_FRAGMENT = '46-matlib-pack.js'        # GENERATED from tex/ (never written to src/)
# core/rand and core/tags: the registry core/host's inspector and minimap read (src/91t-jj-tags.js fills KTAGS.page from REG)
TAGS_FILES = {f: os.path.join(ROOT, 'core', d, f) for d in ('rand', 'tags') for f in os.listdir(os.path.join(ROOT, 'core', d))
              if f[:1].isdigit() and f.endswith('.js')}
# core/host (core/host/README.md; ROADMAP.md section 10, step 5): the camera, loop, panel, probe, inspector, marks, pictures,
# minimap and cutaway, with core/clock, core/space and core/minimap, as Iziz takes them. Not core/edits: no editor world.
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
CORE_HOST = [f for f in khost.FULL if f != '40-core-edits.js']
CORE_HOST = CORE_HOST + khost.KEYS   # the one key map and the one walk mode (core/host/92k-host-keys.js; TODO.md, Viewers)
SHARED_CORE = set(TAGS_FILES) | set(CORE_HOST)   # shared modules: each its own scope (IIFEs), left out of the name rules
MANIFEST_FILES = [
    '10-core.js', '12-stats.js', '30-kit.js', '32-surfaces.js', '34-kitdefs.js',
    '36-decor.js', '38-helpers2.js', '50-registry.js', '54-mat-concrete.js',
    '81-sky.js', '37-sockets.js', '80-cultures.js', *SHARED_MATERIALS,
]
DECL = re.compile(r'^(?:const|let|var|function)\s+([A-Za-z_$][\w$]*)', re.M)
BUILDER = re.compile(r'^function\s+(buildJj\w*)\s*\([^)]*\)\s*\{(.{0,100})', re.M)
PREFIX_FILES = {'60-jj-mat.js', '61-jj-helpers.js'}
ALLOWED_TARGET_GLOBALS = {'TITLE', 'GROUND_C', 'SITES', 'VIEWS', 'JJ_FURN_SITES', 'JJ_FLORA_SITES', 'JJ_ROW_ORDER', 'JJ_ROWS', 'JJ_ROW_Z', 'JJ_ROW_GAP'}


def source_paths():
    files = {f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[:1].isdigit()}
    for f in SHARED_MATERIALS:
        if f not in files:
            files[f] = os.path.join(CORE, f)
    for f in LOD_FILES:
        if f not in files:
            files[f] = os.path.join(LOD_DIR, f)
    for f in RECORD_FILES:
        files[f] = os.path.join(RECORD_DIR, f)
    for f, p in TAGS_FILES.items():
        if f not in files:
            files[f] = p
    khost.resolve(files, CORE_HOST)   # a src/ copy with a shell file's name would win (none)
    files[PACK_FRAGMENT] = None             # generated: matlib_pack()
    target_files = {f: os.path.join(TARGET, f) for f in os.listdir(TARGET) if f[:1].isdigit()}
    overlap = set(files) & set(target_files)
    if overlap:
        raise SystemExit('target shadows source fragments: ' + ', '.join(sorted(overlap)))
    files.update(target_files)
    return dict(sorted(files.items()))


def matlib_pack():
    """GENERATED fragment: the library textures materials.json names, as data URLs (KMAT.pack), as Girder's build.py
    does. It reads the committed tex/ files only, never the library or an image encoder, so the build stays
    deterministic. With no tex/pack.json, Jimjam runs on its procedural maps."""
    import base64
    pj = os.path.join(TEX_DIR, 'pack.json')
    if not os.path.isfile(pj):
        return "/* no tex/pack.json: Jimjam runs on its procedural textures */\nKMAT.pack('jimjam', {});\n"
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
    return ('/* ============================== LIBRARY PACK (generated) ==============================\n'
            '   build.py writes this from tex/ (tools/textures/pack.py from materials.json): per family the library set\n'
            '   and its processed maps. Do not edit; edit materials.json and repack. */\n'
            "KMAT.pack('jimjam', {\n" + ',\n'.join(out) + '\n});\n')


def validate(bodies):
    errors = []
    owners = {}
    for filename, body in bodies.items():
        if filename in SHARED_CORE:
            continue
        if filename.endswith('.js'):
            for match in BUILDER.finditer(body):
                if 'reseed(' not in match.group(2):
                    errors.append(f'{filename}: {match.group(1)} must open with reseed(seed)')
        for name in DECL.findall(body):
            if filename in PREFIX_FILES and not (name.lower().startswith('j') or name.startswith('buildJj')):
                errors.append(f'{filename}: top-level name {name!r} must use the JJ prefix')
            if filename.startswith('89z-') and name not in ALLOWED_TARGET_GLOBALS and name not in {'jj_helper_gallery'}:
                errors.append(f'{filename}: unexpected target global {name!r}')
            owners.setdefault(name, []).append(filename)
    for name, files in owners.items():
        if len(files) > 1:
            errors.append(f'top-level name {name!r} is declared in: {", ".join(files)}')
    if errors:
        raise SystemExit('BUILD RULES FAILED:\n  - ' + '\n  - '.join(errors))


def write_vendor_manifest():
    hashes = {}
    for f in MANIFEST_FILES:
        path = os.path.join(SRC, f)
        if not os.path.exists(path):
            path = os.path.join(CORE if f in SHARED_MATERIALS else SOCKETS, f)
        with open(path, 'rb') as src:
            hashes[f] = hashlib.sha1(src.read()).hexdigest()[:12]
    three = os.path.join(HERE, 'three.min.js')
    if os.path.exists(three):
        with open(three, 'rb') as src:
            hashes['three.min.js'] = hashlib.sha1(src.read()).hexdigest()[:12]
    with open(os.path.join(HERE, 'VENDOR.json'), 'w', encoding='utf-8', newline='\n') as out:
        json.dump(hashes, out, indent=2, sort_keys=True)
        out.write('\n')


def build():
    paths = source_paths()
    bodies = {}
    for f, path in paths.items():
        if path is None:
            bodies[f] = matlib_pack()
            continue
        with open(path, encoding='utf-8', newline='') as src:
            bodies[f] = src.read()
    validate(bodies)
    html = ''.join(bodies.values())
    title_match = re.search(r"const TITLE\s*=\s*'([^']*)'", bodies.get('89z-rows.js', ''))
    if title_match:
        html = re.sub(r'<title>.*?</title>', '<title>' + title_match.group(1) + '</title>', html, count=1)
    BSRC.report(vendor_check=vendor_check)   # --list-sources: every file read so far is what the page is made of (and what --vendor-check compares); then exit
    os.makedirs(DIST, exist_ok=True)
    output = os.path.join(DIST, 'jimjam-kit.html')
    with open(output, 'w', encoding='utf-8', newline='') as dst:
        dst.write(html)
    with open(os.path.join(HERE, 'build-manifest.json'), 'w', encoding='utf-8') as dst:
        json.dump({f: hashlib.sha1(body.encode()).hexdigest()[:12] for f, body in bodies.items()}, dst, indent=2, sort_keys=True)
        dst.write('\n')
    write_vendor_manifest()
    node = find_node() or 'node'
    script = html.rsplit('<script>', 1)[1].rsplit('</script>', 1)[0]
    scratch = os.path.join(HERE, '.syntax-jimjam.js')
    with open(scratch, 'w', encoding='utf-8') as dst:
        dst.write(script)
    try:
        result = subprocess.run([node, '--check', scratch], capture_output=True, text=True)
        if result.returncode:
            print(result.stdout + result.stderr)
            raise SystemExit(result.returncode)
        syntax = 'syntax OK'
    except FileNotFoundError:
        syntax = 'syntax not checked (Node.js not found)'
    print(f'built dist/jimjam-kit.html ({len(paths)} fragments, {os.path.getsize(output)/1024:.1f} KB; {syntax})')


def vendor_check():
    ancients = os.path.join(ROOT, 'kits', 'ancients', 'src')
    # The Ancients core is compared with kits/ancients (below), where it comes from; until 2026-11-03 it was compared
    # with Iziz's copies of it as well (MODULARITY-PLAN.md step 6: a copy is checked against its upstream, once).
    checks = []
    # KratorSky moved from Iziz's src/ to core/atmos/placeholder (2026-11-02); src/ keeps its copy until MODULARITY-PLAN.md step 4
    checks.append(('placeholder', '81-sky.js', os.path.join(ROOT, 'core', 'atmos', 'placeholder', '81-sky.js')))
    checks.extend(('materials', f, os.path.join(CORE, f)) for f in SHARED_MATERIALS)
    checks.extend(('sockets', f, os.path.join(SOCKETS, f)) for f in ('37-sockets.js', '80-cultures.js'))
    drift = []
    for kind, f, upstream in checks:
        local = os.path.join(SRC, f) if kind != 'materials' and kind != 'sockets' else os.path.join(CORE if kind == 'materials' else SOCKETS, f)
        if not os.path.exists(upstream) or not os.path.exists(local) or open(upstream, 'rb').read() != open(local, 'rb').read():
            drift.append(f'{kind}/{f}')
    for f in MANIFEST_FILES:
        if f in SHARED_MATERIALS or f in ('37-sockets.js', '80-cultures.js', '81-sky.js'):
            continue
        upstream = os.path.join(ancients, f)
        local = os.path.join(SRC, f)
        if os.path.exists(ancients) and (not os.path.exists(upstream) or open(upstream, 'rb').read() != open(local, 'rb').read()):
            drift.append(f'ancients/{f}')
    print('vendor-check: ' + ('all available upstream fragments match' if not drift else 'drift: ' + ', '.join(drift)))
    if drift:
        raise SystemExit(1)


if __name__ == '__main__':
    if '--vendor-check' in sys.argv:
        vendor_check()
    else:
        build()
