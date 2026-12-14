"""Jimjam's modular-house page: dist/jimjam-modular.html (PLAN-MODULAR-HOUSES.md, J1-J3).

    python3 tools/build.py settlements/jimjam --modular

The JJMOD record (extra/88p), its planner (88q) and drawer (88r) on the Iziz Vernacular's sheet contract
(kits/iziz-vernacular/sheet.py, as Dilihan's modular and frontier pages are): the Vernacular's helpers and hollow bodies,
core/modhouse, the interiors kit and core/furnish, and targets/modular/; Jimjam's own texture pack (tex/, the brick, plaster,
marble and terracotta families) bound onto the drawer's materials. The kit sheet's JJ framework has no interiors, door cuts
or furnishing, so the modular page is not on it. Jimjam's src/ is not read: the kit sheet, the city and Dilihan's pages
(which read Jimjam's src/ in place) are untouched.
The sheet writes build-manifest.json; this page's manifest is build-manifest-modular.json and the sheet's is restored."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import build_sources as BSRC                       # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
import sheet as ksheet                             # noqa: E402
import vernacular as kvern                         # noqa: E402
CORE_RAND, CORE_TAGS, CORE_WALK = ksheet.CORE_RAND, ksheet.CORE_TAGS, ksheet.CORE_WALK   # tools/check_core_use.py reads these names

FURNISH_DIR = os.path.join(ROOT, 'core', 'furnish')
FURNISH_FILES = ['50-core-furnish.js', '52-core-furnish-draw.js', '53-core-furnish-host.js']
FURN_CULTURES = ['jimjam', 'talia', 'iziz', 'generic', 'generic-goods', 'jobs']   # no scrap (LORE.md 6.14)
FURN_BUNDLE = '69d-furniture-bundle.js'
EXTRA = ['88p-jj-mod-record.js', '88q-jj-mod-plan.js', '88r-jj-mod-draw.js']
# the pack families the page draws (the rest of Jimjam's pack is the kit sheet's and the city's)
PACK_KEEP = {'brick', 'brickYellow', 'bandBrick', 'brickDark', 'ochre', 'brickDeep', 'marble', 'domeTerracotta'}


def furniture_bundle():
    if BSRC.LISTING:
        return ''
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import furniture_bundle as fb
    import kit_bundle
    return fb.bundle(FURN_CULTURES) + kit_bundle.bundle(['iziz', 'jimjam'])


def pack_exclude():
    import json
    with open(os.path.join(HERE, 'tex', 'pack.json'), encoding='utf-8') as fh:
        fams = json.load(fh).get('families', {})
    return tuple(sorted(f for f in fams if f not in PACK_KEEP))


def build():
    paths = kvern.paths(kvern.BASE)
    paths.update({
        '10-core-modhouse.js': os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'),
        '11-modhouse-seed.js': os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js'),
        '95i-iziz-interiors.js': os.path.join(ROOT, 'settlements', 'iziz', 'src', '95i-iziz-interiors.js'),
        '96m-modhouse-host.js': os.path.join(ROOT, 'core', 'modhouse', 'host', '96m-modhouse-host.js'),
    })
    paths.update({f: os.path.join(HERE, 'extra', f) for f in EXTRA})
    paths.update({f: os.path.join(FURNISH_DIR, f) for f in FURNISH_FILES})
    virtual = {FURN_BUNDLE: furniture_bundle()}
    S = ksheet.compose(HERE, paths, generative=['88r-jj-mod-draw.js'], pack='jimjam', virtual=virtual, target='modular',
                       exclude=pack_exclude())
    BSRC.report()   # --list-sources: every file read above, then exit
    mf = os.path.join(HERE, 'build-manifest.json')
    prev = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'jimjam-modular.html', do_checks='--no-checks' not in sys.argv)
    with open(mf, 'rb') as fh:
        mine = fh.read()
    with open(os.path.join(HERE, 'build-manifest-modular.json'), 'wb') as fh:
        fh.write(mine)
    if prev is not None:
        with open(mf, 'wb') as fh:
            fh.write(prev)
