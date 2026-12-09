#!/usr/bin/env python3
"""Build dist/korona.html: the Korona & Silkhead Building Kit sheet (kits/korona/PLAN.md).

20 complete architectural ASSET buildings across 4 sub-traditions (KT7 Tepui Quartzite & Liana,
K7 Hoar-Table Cold-Turf, K4/K5 Inner-Lake Toad-Men Stilt & Reed, and KH6 Silkhead Guild Entrepôt)
on the Master Catalog ASSET engine (core/catalog/krator-furniture-core.js), matching kits/beast-riders/build.py.

Usage:  python3 build.py [--no-checks] [--list-sources] [--inline-packs] [--chapters]

--chapters writes dist/korona-chapters.html instead (dist/korona.html and build-manifest.json untouched): the Order's chapterhouse
at Silkhead (HM-14; core/hall/PLAN-CHAPTERHOUSES.md, C4), core/hall's record drawn by KHALL.drawChapter through the catalog
engine's adapter (core/hall/host/91) in Silkhead's dress (extra/61-sh-chapter.js), on its own sheet (extra/92-sh-chapter-sheet.js),
with the catalog's oidong culture for the Order's pieces. Its manifest is build-manifest-chapters.json.
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'tools'))
import buildlib                                   # noqa: E402
buildlib.through_tools_build(__file__)            # ensures build-inputs.json is always written
import build_sources as BSRC                      # noqa: E402
import base64, hashlib, json, re, shutil, subprocess

_cp = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'tools', 'check_port.py')
if os.path.isfile(_cp) and '--no-checks' not in sys.argv and '--list-sources' not in sys.argv and \
        subprocess.call([sys.executable, _cp, '--quiet', os.path.dirname(os.path.abspath(__file__))]) != 0:
    sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SRC = os.path.join(HERE, 'src')
DIST = os.path.join(HERE, 'dist')
CAT = os.path.join(ROOT, 'kits', 'catalog')
sys.path.insert(0, os.path.join(ROOT, 'core', 'catalog'))
import catalog as kcat                            # noqa: E402

CHAPTERS = '--chapters' in sys.argv
OUT = 'korona-chapters' if CHAPTERS else 'korona'
CORE_JS = [
    'core/rand/08-core-rand.js',
    # core/tags (README.md, "Core modules are not optional"): KTAGS, its vocabulary and the inspector's label, as
    # kits/ancient-transit reads them; the catalog engine does not tag its pieces yet
    'core/tags/50-core-tags.js',
    'core/tags/52-core-tags-vocab.js',
    'core/tags/53-core-tags-host.js',
    'core/door/10-core-door.js',
    'core/door/90-core-door-host.js',
]
BEFORE = [
    'krator-furniture-core.js',
    'krator-asset-engine.js',
    'krator-symbols.js',
    'krator-furniture-kit.js',
    'krator-master-furniture.js',
    'krator-master-furniture-generic.js',
    'krator-master-furniture-generic-goods.js',
]
OWN = [
    '10-kor-data.js',
    '20-kor-kit.js',
    '30-kor-tepui.js',
    '40-kor-hoar.js',
    '50-kor-toad.js',
    '60-sh-silkhead.js',
]
OWN_PREFIX = ('kor_', 'sh_')
AFTER = ['krator-furniture-runtime.js']
# the chapters page: core/hall (and KMODHOUSE, which KHALL.spec stands on) after core/rand, the Order's catalog culture with the
# catalog's files, the adapter and the chapter after the kit's own fragments, its own sheet in place of the kit's
HALL_JS = ['core/modhouse/10-core-modhouse.js'] + ['core/hall/' + f for f in (
    '10-core-hall.js', '20-core-hall-plan.js', '30-core-hall-layout.js', '40-core-hall-spec.js',
    '60-core-hall-chapter.js', '70-core-hall-chapter-plan.js', '80-core-hall-chapter-draw.js')]
CHAPTER_FURN = ['krator-master-furniture-oidong.js']
CHAPTER_OWN = [('core/hall/host/91-hall-catalog-chapter.js', os.path.join(ROOT, 'core', 'hall', 'host', '91-hall-catalog-chapter.js')),
               ('extra/61-sh-chapter.js', os.path.join(HERE, 'extra', '61-sh-chapter.js'))]
DETAIL = 'krator-furniture-detail.js'
SHEET = ['90-kor-sheet.js']
TOOLS = ['inspector.js', 'src/92-hover.js', 'src/93-polygon.js']
if CHAPTERS:
    CORE_JS = CORE_JS + HALL_JS
    BEFORE = BEFORE + CHAPTER_FURN
    SHEET = []

RE_DECL = re.compile(r'^(?:const|let|var|function|class)\s+([A-Za-z_$][\w$]*)', re.M)
RE_REG = re.compile(r'^(FURN|PLANT|ASSET)\(\s*\{\s*key\s*:\s*[\'"]([^\'"]+)[\'"]', re.M)
SIDE = None if '--inline-packs' in sys.argv else {}


def read(p):
    BSRC.note(p)
    with open(p, encoding='utf-8', newline='') as fh:
        return fh.read()


def kf_tex(side=None):
    """KF_TEX: catalog packed detail maps overridden by kits/korona/tex/ (materials.json)."""
    out = {}
    for d in (os.path.join(CAT, 'tex'), os.path.join(HERE, 'tex')):
        pj = os.path.join(d, 'pack.json')
        BSRC.note(pj)
        pack = json.load(open(pj, encoding='utf-8'))
        for fam, e in sorted(pack['families'].items()):
            name = e['files'].get('map')
            if name:
                mp_path = os.path.join(d, name)
                BSRC.note(mp_path)
                out[fam] = {
                    'lib': e['lib'],
                    'scale': e['scale'][0],
                    'mean': e['tint']['mean'],
                    'map': 'data:image/webp;base64,' + base64.b64encode(open(mp_path, 'rb').read()).decode()
                }
    if side is None:
        return 'const KF_TEX = %s;\n' % json.dumps(out, sort_keys=True)
    side['kftex'] = json.dumps(out, sort_keys=True)
    return ("const KF_TEX = (typeof KMAT_SIDE !== 'undefined' && KMAT_SIDE.kftex) || "
            "(console.warn('KF_TEX: detail maps missing (.tex.kftex.js did not load): vertex colours'), null);\n")


def main():
    parts = (
        [(f, read(os.path.join(ROOT, f))) for f in CORE_JS] +
        [(kcat.rel(f), read(kcat.path(f))) for f in BEFORE] +
        [('src/' + f, read(os.path.join(SRC, f))) for f in OWN] +
        ([(n, read(p)) for n, p in CHAPTER_OWN] if CHAPTERS else []) +
        [(kcat.rel(f), read(kcat.path(f))) for f in AFTER] +
        [('KF_TEX (GENERATED)', kf_tex(SIDE))] +
        [(kcat.rel(DETAIL), read(kcat.path(DETAIL)))] +
        [('src/' + f, read(os.path.join(SRC, f))) for f in SHEET] +
        ([('extra/92-sh-chapter-sheet.js', read(os.path.join(HERE, 'extra', '92-sh-chapter-sheet.js')))] if CHAPTERS else []) +
        [(kcat.rel(f) if '/' not in f else 'kits/catalog/' + f,
          read(kcat.path(f) if '/' not in f else os.path.join(CAT, f))) for f in TOOLS]
    )
    head_html = read(os.path.join(SRC, '00-head.html'))
    tail_html = read(os.path.join(SRC, '99-tail.html'))
    BSRC.report()

    if '--no-checks' not in sys.argv:
        errs, decl, keys = [], {}, {}
        for name, body in parts:
            for m in RE_DECL.finditer(body):
                decl.setdefault(m.group(1), set()).add(name)
            for kind, key in RE_REG.findall(body):
                keys.setdefault((kind, key), []).append(name)
        errs += ['top-level name `%s` declared in more than one file: %s' % (n, ', '.join(sorted(fs)))
                 for n, fs in sorted(decl.items()) if len(fs) > 1]
        errs += ['%s key %r registered more than once: %s' % (k[0], k[1], ', '.join(fs))
                 for k, fs in sorted(keys.items()) if len(fs) > 1]
        own = [k for (kind, k), fs in keys.items() if any(f.startswith(('src/', 'extra/')) for f in fs)]
        errs += ['%s: kit keys must start with %s' % (k, ' or '.join(OWN_PREFIX))
                 for k in own if not k.startswith(OWN_PREFIX)]
        want = 21 if CHAPTERS else 20   # the chapters page adds sh_order_chapter
        if len(own) != want:
            errs.append('expected exactly %d Korona/Silkhead ASSET keys, found %d' % (want, len(own)))
        if errs:
            print('BUILD RULES FAILED:')
            for e in errs:
                print('  -', e)
            sys.exit(1)

    script = ''.join('/* ---------- %s ---------- */\n%s%s' % (n, b, '' if b.endswith('\n') else '\n') for n, b in parts)
    html = head_html + '<script>\n' + script.replace('</script', '<\\/script') + tail_html
    os.makedirs(DIST, exist_ok=True)
    out = os.path.join(DIST, OUT + '.html')
    if SIDE:
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        html = _mp.write_sidecar(SIDE, html, DIST, OUT + '.tex.js')
    with open(out, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(html)
    with open(os.path.join(HERE, 'build-manifest-chapters.json' if CHAPTERS else 'build-manifest.json'), 'w', encoding='utf-8', newline='\n') as fh:
        man = {n: hashlib.sha1(b.encode('utf-8')).hexdigest()[:12] for n, b in parts}
        json.dump(man, fh, indent=1, sort_keys=True)

    node = os.environ.get('NODE') or shutil.which('node')
    syn = 'syntax NOT CHECKED (no node)'
    if node:
        chk = os.path.join(DIST, '.syntax.js')
        with open(chk, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(script)
        r = subprocess.run([node, '--check', chk], capture_output=True, text=True)
        if os.path.exists(chk):
            os.remove(chk)
        if r.returncode:
            print(r.stderr[-2000:])
            sys.exit(1)
        syn = 'syntax OK'
    side = sorted(f for f in os.listdir(DIST) if f.startswith(OUT + '.tex.') and f.endswith('.js')) if SIDE else []
    print('built dist/%s.html (%d KB%s)  %s' % (
        OUT, os.path.getsize(out) // 1024,
        ''.join('; %s %d KB' % (f, os.path.getsize(os.path.join(DIST, f)) // 1024) for f in side),
        syn
    ))


if __name__ == '__main__':
    main()
