#!/usr/bin/env python3
"""The Dilihan vassal-city kit's own sheet: dist/dilihan.html, plus dist/dilihan-modular.html under --modular
(README.md; settlements/iziz/VASSAL-KITS.md).

    python3 tools/build.py kits/dilihan     # build dist/dilihan.html, dist/dilihan.tex.dilihan.js & build-inputs.json
    python3 build.py --modular              # build dist/dilihan-modular.html (DILMOD modular houses + hollow interiors)
    python3 build.py --list-sources         # the repo files the page is made of (tools/dep_graph.py)

The default page is the kit sheet on the Iziz Vernacular contract (kits/iziz-vernacular/sheet.py) with kits/iziz-vernacular
read in place, this kit's fragments (dilihan.py FILES: 69r..73d), and targets/sheet/ (88y-dlsheet-matlib.js, 89z-rows.js,
91t-dlsheet-tags.js). With --modular, it bundles KMODHOUSE (10-core-modhouse.js, 20-modhouse-donors.js, 11-modhouse-seed.js,
96m-modhouse-host.js), 88g-iziz-graft-draw.js, extra/88p..88r, KratorInteriors + KratorFurniture, and targets/modular/* into
dist/dilihan-modular.html while keeping dist/dilihan.html intact."""
import base64, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import buildlib                                    # noqa: E402
buildlib.through_tools_build(__file__)             # item 25: build-inputs.json is always written
import build_sources as BSRC                       # noqa: E402  (--list-sources: tools/dep_graph.py)
try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

sys.path.insert(0, HERE)
import dilihan as kdil                             # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
import sheet as ksheet                             # noqa: E402
import vernacular as kvern                         # noqa: E402
CORE_RAND, CORE_TAGS, CORE_WALK = ksheet.CORE_RAND, ksheet.CORE_TAGS, ksheet.CORE_WALK   # tools/check_core_use.py reads these names

FURNISH_DIR = os.path.join(ROOT, 'core', 'furnish')
FURNISH_FILES = ['50-core-furnish.js', '52-core-furnish-draw.js', '53-core-furnish-host.js']
FURN_CULTURES = ['iziz', 'generic', 'generic-goods', 'scrap', 'jobs']
FURN_BUNDLE = '69d-furniture-bundle.js'


def pack_fragment(side):
    """Build 88x-matlib-pack.js for 'dilihan' from materials.json reading committed .webp packs in settlements/jimjam/tex/ and kits/iziz-vernacular/tex/."""
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    with open(os.path.join(HERE, 'materials.json'), encoding='utf-8') as fh:
        spec = json.load(fh).get('families', {})
    src_packs = {}
    out = []
    for fam in sorted(spec):
        src_ref = spec[fam].get('srcTex', '')
        rel_tex, src_fam = src_ref.split(':', 1)
        tex_dir = os.path.join(ROOT, *rel_tex.split('/'))
        if tex_dir not in src_packs:
            with open(os.path.join(tex_dir, 'pack.json'), encoding='utf-8') as pfh:
                src_packs[tex_dir] = json.load(pfh).get('families', {})
        e = src_packs[tex_dir][src_fam]
        rec = {
            'lib': e['lib'],
            'scale': e['scale'],
            'metal': e['metal'],
            'normalScale': e['normalScale'],
            'specular': e.get('specular', 0.5),
            'breakup': e.get('breakup'),
            'tint': e['tint']['keep'],
            'mean': e['tint']['mean'],
        }
        for k, fn in sorted(e['files'].items()):
            with open(os.path.join(tex_dir, fn), 'rb') as wfh:
                raw = wfh.read()
            rec[k] = '' if BSRC.LISTING else ('data:image/webp;base64,' + base64.b64encode(raw).decode())
        out.append(' %s: %s' % (json.dumps(fam), json.dumps(rec, sort_keys=True)))
    side['dilihan'] = '{\n' + ',\n'.join(out) + '\n}'
    return matlib_pack.loader('dilihan')


def modular_furniture_bundle():
    """Bundle KratorFurniture + KratorInteriors for hollow DILMOD houses on dist/dilihan-modular.html."""
    if BSRC.LISTING:
        return ''
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import furniture_bundle, kit_bundle
    return furniture_bundle.bundle(FURN_CULTURES) + kit_bundle.bundle(['iziz'])


ksheet.port_lint(HERE)
modular = '--modular' in sys.argv
paths = kdil.full_paths(include_vern_buildings=True)
generative = list(kvern.BUILDINGS + kdil.BUILDINGS)
side = {}
virtual = {ksheet.MATLIB_PACK: pack_fragment(side)}

if modular:
    paths.update({
        '10-core-modhouse.js': os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'),
        '11-modhouse-seed.js': os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js'),
        '20-modhouse-donors.js': os.path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'),
        '88g-iziz-graft-draw.js': os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra', '88g-iziz-graft-draw.js'),
        '88p-dil-mod-record.js': os.path.join(HERE, 'extra', '88p-dil-mod-record.js'),
        '88q-dil-mod-parts.js': os.path.join(HERE, 'extra', '88q-dil-mod-parts.js'),
        '88r-dil-mod-houses.js': os.path.join(HERE, 'extra', '88r-dil-mod-houses.js'),
        '95i-iziz-interiors.js': os.path.join(ROOT, 'settlements', 'iziz', 'src', '95i-iziz-interiors.js'),
        '96m-modhouse-host.js': os.path.join(ROOT, 'core', 'modhouse', 'host', '96m-modhouse-host.js'),
    })
    paths.update({f: os.path.join(FURNISH_DIR, f) for f in FURNISH_FILES})
    generative.append('88r-dil-mod-houses.js')
    virtual[FURN_BUNDLE] = modular_furniture_bundle()

S = ksheet.compose(HERE, paths, generative=generative, pack=None, virtual=virtual, target='modular' if modular else 'sheet')
S['side'] = side
S['pack'] = 'dilihan'
BSRC.report()   # --list-sources: every file read above, then exit
ksheet.write(S, 'dilihan-modular.html' if modular else 'dilihan.html', do_checks='--no-checks' not in sys.argv)
