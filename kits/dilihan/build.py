#!/usr/bin/env python3
"""The Dilihan vassal-city kit's own sheet: dist/dilihan.html, plus dist/dilihan-modular.html under --modular
(README.md; settlements/iziz/VASSAL-KITS.md).

    python3 tools/build.py kits/dilihan     # build dist/dilihan.html, dist/dilihan.tex.dilihan.js & build-inputs.json
    python3 build.py --modular              # build dist/dilihan-modular.html (DILMOD modular houses + hollow interiors)
    python3 build.py --halls                # build dist/dilihan-halls.html (the Order's chapterhouse, HM-13b, on core/hall)
    python3 build.py --frontier             # build dist/dilihan-frontier.html (DLFMOD north-basin homesteads, PLAN-FRONTIER.md D1)
    python3 build.py --list-sources         # the repo files the page is made of (tools/dep_graph.py)

The default page is the kit sheet on the Iziz Vernacular contract (kits/iziz-vernacular/sheet.py) with kits/iziz-vernacular
read in place, this kit's fragments (dilihan.py FILES: 69r..73d), and targets/sheet/ (88y-dlsheet-matlib.js, 89z-rows.js,
91t-dlsheet-tags.js). With --modular, it bundles KMODHOUSE (10-core-modhouse.js, 20-modhouse-donors.js, 11-modhouse-seed.js,
96m-modhouse-host.js), 88g-iziz-graft-draw.js, extra/88p..88r, KratorInteriors + KratorFurniture, and targets/modular/* into
dist/dilihan-modular.html while keeping dist/dilihan.html intact. With --halls, it takes core/hall (KHALL, the chapters 60/70)
and core/modhouse under it, the kit's record and dress (extra/87hr, 87hs), the Vernacular helper layer's hall and chapter
drawers, views and furnishing pass read in place (kits/iziz-vernacular/extra/87ha, 87hc, 91v, 94h) and targets/halls/ into
dist/dilihan-halls.html (core/hall/PLAN-CHAPTERHOUSES.md, C2). With --frontier, it takes core/modhouse, the frontier record,
planner and houses (extra/88s, 88t, 88u), kits/north-basin's hulk parts (src/40-nb-hulk-record.js, read in place) and its
materials as a second pack ('northbasin', 88x5-nb-matlib-pack.js), and targets/frontier/ into dist/dilihan-frontier.html
(PLAN-FRONTIER.md). Its manifest is build-manifest-frontier.json; build-manifest.json stays the sheet's."""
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


def modular_furniture_bundle(extra=()):
    """Bundle KratorFurniture + KratorInteriors for hollow DILMOD houses on dist/dilihan-modular.html."""
    if BSRC.LISTING:
        return ''
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import furniture_bundle, kit_bundle
    return furniture_bundle.bundle(FURN_CULTURES + list(extra)) + kit_bundle.bundle(['iziz'])


ksheet.port_lint(HERE)
modular = '--modular' in sys.argv
halls = '--halls' in sys.argv
frontier = '--frontier' in sys.argv
NB_DIR = os.path.join(ROOT, 'kits', 'north-basin')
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

if halls:
    # the Order's chapterhouse at Dilihan (core/hall PLAN-CHAPTERHOUSES.md, HM-13b; 2026-12-07)
    VEX = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra')
    HALL = os.path.join(ROOT, 'core', 'hall')
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths.update({'11-core-hall.js': os.path.join(HALL, '10-core-hall.js'), '12-core-hall-plan.js': os.path.join(HALL, '20-core-hall-plan.js'),
                  '13-core-hall-layout.js': os.path.join(HALL, '30-core-hall-layout.js'), '14-core-hall-spec.js': os.path.join(HALL, '40-core-hall-spec.js'),
                  '15-core-hall-chapter.js': os.path.join(HALL, '60-core-hall-chapter.js'), '16-core-hall-chapter-plan.js': os.path.join(HALL, '70-core-hall-chapter-plan.js')})
    paths.update({f: os.path.join(VEX, f) for f in ('87hc-vnc-chapter-draw.js', '87ha-vnh-hall-draw.js', '91v-vnh-hall-views.js', '94h-vnh-hall-furnish.js')})
    paths.update({f: os.path.join(HERE, 'extra', f) for f in ('87hr-dil-hall-record.js', '87hs-dil-halls.js')})
    paths.update({f: os.path.join(HERE, 'targets', 'sheet', f) for f in ('88y-dlsheet-matlib.js', '91t-dlsheet-tags.js')})
    paths.update({f: os.path.join(FURNISH_DIR, f) for f in FURNISH_FILES})
    generative.append('87hs-dil-halls.js')
    virtual[FURN_BUNDLE] = modular_furniture_bundle(['oidong'])   # the chapter's Order furniture (KHALL.ORDER_PIECES)

if frontier:
    # the north-basin frontier homesteads (PLAN-FRONTIER.md, D1): the record, its planner and drawer, the shared hulk parts
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths['11-modhouse-seed.js'] = os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js')
    paths['88s0-nb-hulk-record.js'] = os.path.join(NB_DIR, 'src', '40-nb-hulk-record.js')
    paths['88s1-nb-graveyard.js'] = os.path.join(NB_DIR, 'src', '42-nb-graveyard.js')   # the boat graveyard round Boatmurder (NBGRAVE)
    paths['50-db-wrecks.js'] = os.path.join(ROOT, 'biomes', 'dambasins', 'src', '50-db-wrecks.js')   # DBW.hullOf: the hulk steads' hulls (D2)
    paths.update({f: os.path.join(HERE, 'extra', f) for f in ('88s-dil-frontier-record.js', '88t-dil-frontier-plan.js', '88u-dil-frontier-houses.js', '88v-dil-boatmurder.js')})   # 88v: Boatmurder and the wreck camps (D5)
    generative.append('88u-dil-frontier-houses.js')
    virtual['88x5-nb-matlib-pack.js'] = matlib_pack.fragment(NB_DIR, 'northbasin', side=side)
    # the interiors drawn (2026-12-10): hollow houses planned and furnished as the modular page's are (69e, 95i, core/furnish)
    paths['95i-iziz-interiors.js'] = os.path.join(ROOT, 'settlements', 'iziz', 'src', '95i-iziz-interiors.js')
    paths.update({f: os.path.join(FURNISH_DIR, f) for f in FURNISH_FILES})
    virtual[FURN_BUNDLE] = modular_furniture_bundle()

target = 'modular' if modular else 'halls' if halls else 'frontier' if frontier else 'sheet'
S = ksheet.compose(HERE, paths, generative=generative, pack=None, virtual=virtual, target=target)
S['side'] = side
S['pack'] = 'dilihan'
BSRC.report()   # --list-sources: every file read above, then exit
out = 'dilihan-modular.html' if modular else 'dilihan-halls.html' if halls else 'dilihan-frontier.html' if frontier else 'dilihan.html'
mf = os.path.join(HERE, 'build-manifest.json')
own_mf = 'build-manifest-halls.json' if halls else 'build-manifest-frontier.json' if frontier else None
prev_mf = open(mf, 'rb').read() if own_mf and os.path.isfile(mf) else None
ksheet.write(S, out, do_checks='--no-checks' not in sys.argv)
if own_mf and os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is its own
    with open(os.path.join(HERE, own_mf), 'wb') as fh:
        fh.write(open(mf, 'rb').read())
    if prev_mf is not None:
        with open(mf, 'wb') as fh:
            fh.write(prev_mf)
