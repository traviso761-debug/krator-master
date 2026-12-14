#!/usr/bin/env python3
"""The Xanadu kit's own sheet: dist/xanadu.html (README.md, "Its own sheet"; MODULARITY-PLAN.md step 4).

    python3 build.py                    # build the sheet (python3 tools/build.py kits/xanadu records its inputs)
    python3 build.py --temples          # build dist/xanadu-temples.html: the modular temples (PLAN-MODULAR-TEMPLES.md)
    python3 build.py --no-checks        # skip the port lint and the shared-scope and seed checks
    python3 build.py --list-sources     # the repo files the page is made of (tools/dep_graph.py)

The page is the kit sheet of the kits on the Vernacular's contract (kits/iziz-vernacular/sheet.py: its shell, the Ancients core
read in place from kits/ancients/src, core/rand, core/tags, core/walk, core/door, core/host, core/atmos/placeholder,
core/materials) with the kit's fragments (xanadu.py FILES), what they draw through (the Vernacular's 69b, 69c and openings 69e5,
read in place from kits/iziz-vernacular) and targets/sheet/ (89z-rows.js, 88y-xasheet-matlib.js on the kit's tex/,
91t-xasheet-tags.js), and the citadel (xanadu.py CITADEL: 78l-78n, the hollow Moorish and Mughal buildings drawn from the interior
set kits/interiors/sets/xanadu-citadel.js, bundled alone as 69d-interiors-bundle.js: KratorInteriors for xcItem; no furniture
is placed on the sheet). No settlement is read; Xanadu's `xanadu` target stays (README.md, "Its own sheet"). kit_bundle.py (XAK,
for another world's page) is a separate product and does not change.
Core modules taken: core/rand, core/tags, core/walk, core/door, core/host, core/atmos (placeholder), core/materials."""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass
sys.path.insert(0, HERE)
import xanadu as kxa      # the kit's file list
sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
import sheet as ksheet    # the kit sheet: the shell and the core modules it takes (CORE_RAND, CORE_TAGS, CORE_WALK, CORE_DOOR, CORE_HOST)
CORE_RAND, CORE_TAGS, CORE_WALK = ksheet.CORE_RAND, ksheet.CORE_TAGS, ksheet.CORE_WALK   # core/rand, core/tags, core/walk (tools/check_core_use.py reads these names)
VERN = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src')

ksheet.port_lint(HERE)
paths = kxa.paths()
paths.update({f: os.path.join(VERN, f) for f in kxa.VERNACULAR + kxa.OPENINGS_VERN})   # what the kit draws through, read in place
paths.update(kxa.paths(kxa.CITADEL))   # Erewhon's citadel (2026-11-10, settlements/xanadu/KNOWN_ISSUES.md): its buildings on the sheet
# the Golden Way (2026-11-10, src/78o-xa-golden-way.js): with the citadel, named here and not in xanadu.py, which Longsong's build reads
paths.update(kxa.paths(['78o-xa-golden-way.js']))
# the Xanadui fort (2026-11-16, settlements/strongwall/PLAN.md section 5): its plan as data (80f, [G data]: XFORT) and its drawing (80g),
# named here and not in xanadu.py, so XAK (Longsong, kits/construction) and Xanadu's own pages are unchanged; its damaged and ruined
# states take core/terrain's rubble heaps (KRUBBLE) and core/ruins (KRUINS: targets/sheet/91u-xasheet-ruins.js watches them), read in place
FORT = ['80f-xa-fort-data.js', '80g-xa-fort.js']
paths.update(kxa.paths(FORT))
paths.update({'37c-core-rubble.js': os.path.join(ROOT, 'core', 'terrain', '37c-core-rubble.js'),
              '20-core-ruins.js': os.path.join(ROOT, 'core', 'ruins', '20-core-ruins.js'),
              '21-core-ruins-host.js': os.path.join(ROOT, 'core', 'ruins', '21-core-ruins-host.js'),
              # the beacon fort's lamp head (the Beacon's B5, 2026-11-23): the Ancients' piece, three.js only, read in place; 80g mounts it
              '89p-anc-beacon-lamp.js': os.path.join(ROOT, 'kits', 'ancients', 'pieces', '89p-anc-beacon-lamp.js')})
# the opt-in pieces of 2026-12-05 (README.md, "Opt-in pieces"): more houses, the village temple, the great chorten, the
# prayer-wheel house (88m) and the garden's walks, beds, planters, gate, screen, baradari and tank (88n), from extra/, named here
# and not in xanadu.py, so XAK and the pages that take the kit are unchanged until the ride-along rebuild moves them into src/
XMOD_DATA = ('10-core-modhouse.js', '88p-xa-mod-record.js', '88q-xa-mod-parts.js')   # the modular houses' record and parts: no builders (88r's defs reseed)
OPTIN = ['88m-xa-homes-shrines.js', '88n-xa-garden-pieces.js', '88p-xa-mod-record.js', '88q-xa-mod-parts.js', '88r-xa-mod-houses.js']
paths.update({f: os.path.join(HERE, 'extra', f) for f in OPTIN})
paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')   # the record engine the modular houses' record (88p) is a spec on
generative = [f for f in kxa.BUILDINGS if f != '86b-xa-plants.js'] + ['78n-xa-citadel.js', '80g-xa-fort.js'] + [f for f in OPTIN if f not in XMOD_DATA]   # the plant shim draws no rnd() (Xanadu's DETERMINISTIC); 78l, 78m draw none


def interiors_bundle():
    """GENERATED: the interiors core with the citadel's set (KratorInteriors.sets.find('xa_cit_*'): the rooms 78n draws from)."""
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import kit_bundle
    return kit_bundle.bundle(['xanadu-citadel'])


# the modular temples (PLAN-MODULAR-TEMPLES.md; 2026-12-07): a page of their own, dist/xanadu-temples.html, from targets/temples/
# (its rows and views), with the Orders (88v), the record (88w: XTEMPLE, on core/modhouse), the parts (88x) and the frame and defs
# (88xb) from extra/, and the sheet's own library bind and tags read in place. The kit's sheet does not take them.
# the Atitlan houses' families (xat*: their walls, stone and murals) are drawn only by the --atitlan page: the others leave them out
import json as _json
XAT_ONLY = tuple(f for f in _json.load(open(os.path.join(HERE, 'tex', 'pack.json'), encoding='utf-8')).get('families', {}) if f.startswith('xat'))
# the Black Ninth camp kit's families (xb*: PLAN-BANDITS.md, the Yuni frontier rule of 2026-12-10: new families stay kit-local) are
# drawn only by the --bandits page: the others leave them out
XB_ONLY = tuple(f for f in _json.load(open(os.path.join(HERE, 'tex', 'pack.json'), encoding='utf-8')).get('families', {}) if f.startswith('xb'))
TEMPLES = '--temples' in sys.argv
# the guild halls and mercenary halls (core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md H1, H2; 2026-12-07): dist/xanadu-halls.html, from
# targets/halls/, with core/hall (KHALL: the programmes, the set-out, the layout, the spec), the kit's spec and drawer (88za, 88zc) and the temples' parts they
# draw through (88x, 88xc: the matt wash, the flat roof, the furnishing hand-over), read from extra/
HALLS = '--halls' in sys.argv
XT_DATA = ('88v-xt-orders.js', '88w-xt-temple-record.js', '88wab-xt-lore-books.js', '88wb-xt-temple-hall.js', '88wc-xt-grand.js', '88wd-xt-temple-lights.js', '88we-xt-order-houses.js', '88x-xt-temple-parts.js')   # no builders (88xb's and 88xc's defs reseed)
if HALLS:
    XT = list(XT_DATA) + ['88xb-xt-temples.js', '88xc-xt-temple-hall-draw.js']
    XH = ['88za-xh-hall-record.js', '88zc-xh-hall-draw.js']
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    paths.update({f: os.path.join(HERE, 'extra', f) for f in XT + XH})
    # core/hall: the programmes, the set-out, the layout and the spec the kit's record (88za) is written on
    paths.update({'11-core-hall.js': os.path.join(ROOT, 'core', 'hall', '10-core-hall.js'), '12-core-hall-plan.js': os.path.join(ROOT, 'core', 'hall', '20-core-hall-plan.js'),
                  '13-core-hall-layout.js': os.path.join(ROOT, 'core', 'hall', '30-core-hall-layout.js'), '14-core-hall-spec.js': os.path.join(ROOT, 'core', 'hall', '40-core-hall-spec.js')})
    paths.update({f: os.path.join(HERE, 'targets', 'sheet', f) for f in ('88y-xasheet-matlib.js', '91t-xasheet-tags.js')})
    paths['89q0-qb-helpers.js'] = os.path.join(ROOT, 'kits', 'qiblai', 'src', '89q0-qb-helpers.js')
    paths['94t-xatemples-furnish.js'] = os.path.join(HERE, 'targets', 'temples', '94t-xatemples-furnish.js')   # the catalog pieces a cut hands over (XT_FURN), built as the temples' halls build theirs
    S = ksheet.compose(HERE, paths, generative=generative + ['88xb-xt-temples.js', '88xc-xt-temple-hall-draw.js', '88zc-xh-hall-draw.js'], pack='xanadu', exclude=XAT_ONLY + XB_ONLY,
                       virtual={'69d-interiors-bundle.js': interiors_bundle(),
                                '69d2-furniture-bundle.js': furniture_bundle.bundle(['xanadu', 'qiblai'], tex=True)}, target='halls')
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'xanadu-halls.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-halls.json
        with open(os.path.join(HERE, 'build-manifest-halls.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
        else:
            os.remove(mf)
    sys.exit(0)
# the Black Ninth's camp kit (PLAN-BANDITS.md; BF-11, 2026-12-14): dist/xanadu-bandits.html, from targets/bandits/, with the record
# (88ze: XBMOD, on core/modhouse), the materials and parts (88zf), the frames and defs (88zg) and the Tower of the Ninth Spoke (88zgt: the
# modular temples' tower plan, so the temples' record and drawer are read from extra/ as the halls page reads them), and the sheet's own
# library bind and tags read in place. Its families (xb*) are drawn by this page only. The kit's sheet does not take them.
BANDITS = '--bandits' in sys.argv
if BANDITS:
    # the temples' hollow masses (88xd, opt-in: this page alone takes it, and only xbTower asks for it: PLAN-MODULAR-TEMPLES.md T3)
    XT = list(XT_DATA) + ['88xb-xt-temples.js', '88xc-xt-temple-hall-draw.js', '88xd-xt-temple-hollow.js']
    XB = ['88xe-xb-mat.js', '88ze-xb-mod-record.js', '88zf-xb-mod-parts.js', '88zg-xb-mod-houses.js', '88zgt-xb-tower.js', '88zh-xb-fixed.js',
          '88zi-xb-camp.js', '88zj-xb-hq.js', '88zk-xb-monastery.js', '88zl-xb-works.js']
    paths.update({f: os.path.join(HERE, 'extra', f) for f in XT + XB})
    # core/camp's shared outlaw HQ contract (KCAMP.outlawHQ, 52) and what it reads (the culture rows 10, KCAMP.seedOf 20, the outlaw
    # row and KCAMP.lookout 50), read in place, keyed to load after core/rand and before the kit's camp (88zi)
    paths.update({'62a-camp-cultures.js': os.path.join(ROOT, 'core', 'camp', '10-camp-cultures.js'),
                  '62b-camp-census.js': os.path.join(ROOT, 'core', 'camp', '20-camp-census.js'),
                  '62c-camp-outlaw.js': os.path.join(ROOT, 'core', 'camp', '50-camp-outlaw.js'),
                  '62d-camp-outlaw-hq.js': os.path.join(ROOT, 'core', 'camp', '52-camp-outlaw-hq.js')})
    paths.update({f: os.path.join(HERE, 'targets', 'sheet', f) for f in ('88y-xasheet-matlib.js', '91t-xasheet-tags.js')})
    paths['89q0-qb-helpers.js'] = os.path.join(ROOT, 'kits', 'qiblai', 'src', '89q0-qb-helpers.js')
    # the interiors (XB4, 2026-12-14): the Vernacular's hollow bodies (69e, read in place) draw the houses round the record's planned
    # rooms (88zg); the catalog's furniture (the xanadu culture through its chain, one closure) furnishes them (targets/bandits/94b)
    paths['69e-vern-hollow.js'] = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src', '69e-vern-hollow.js')
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    S = ksheet.compose(HERE, paths, generative=generative + ['88xb-xt-temples.js', '88xc-xt-temple-hall-draw.js', '88zg-xb-mod-houses.js', '88zgt-xb-tower.js',
                                                    '88zh-xb-fixed.js', '88zj-xb-hq.js', '88zk-xb-monastery.js', '88zl-xb-works.js'],
                       pack='xanadu', exclude=XAT_ONLY, virtual={'69d-interiors-bundle.js': interiors_bundle(),
                                                                 '69d2-furniture-bundle.js': furniture_bundle.bundle(['xanadu'], tex=True)}, target='bandits')
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'xanadu-bandits.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-bandits.json
        with open(os.path.join(HERE, 'build-manifest-bandits.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
        else:
            os.remove(mf)
    sys.exit(0)
# the Atitlan block houses (ATITLAN.md; 2026-12-08): dist/xanadu-atitlan.html, from targets/atitlan/, with the record (88ob: XATMOD,
# on core/modhouse), the materials (88oa), the parts (88oc) and the frame and defs (88od) from extra/, and the sheet's own library
# bind and tags read in place. The kit's sheet does not take them.
ATITLAN = '--atitlan' in sys.argv
if ATITLAN:
    XAT = ['88oa-xat-mat.js', '88ob-xat-record.js', '88oc-xat-parts.js', '88od-xat-houses.js']
    paths.update({f: os.path.join(HERE, 'extra', f) for f in XAT})
    paths.update({f: os.path.join(HERE, 'targets', 'sheet', f) for f in ('88y-xasheet-matlib.js', '91t-xasheet-tags.js')})
    # the interiors (2026-12-09): the Vernacular's hollow bodies (69e, read in place) draw the storeys round the record's planned
    # rooms; the catalog's furniture (the xanadu culture through its chain, one closure) furnishes them (targets/atitlan/94a)
    paths['69e-vern-hollow.js'] = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src', '69e-vern-hollow.js')
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    S = ksheet.compose(HERE, paths, generative=generative + ['88od-xat-houses.js'], pack='xanadu', exclude=XB_ONLY,
                       virtual={'69d-interiors-bundle.js': interiors_bundle(),
                                '69d2-furniture-bundle.js': furniture_bundle.bundle(['xanadu'], tex=True)}, target='atitlan')
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'xanadu-atitlan.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-atitlan.json
        with open(os.path.join(HERE, 'build-manifest-atitlan.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
        else:
            os.remove(mf)
    sys.exit(0)
if TEMPLES:
    XT = list(XT_DATA) + ['88xb-xt-temples.js', '88xc-xt-temple-hall-draw.js'] + kxa.STATUES   # the statues: the great sanctums' cult images (88wb kind 'image')
    # the halls' catalog pieces (altars, images, banners, lamps, prayer wheels): the catalog's furniture as one closure
    # (KratorFurniture; targets/temples/94t places what 88xc hands it)
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    paths.update({f: os.path.join(HERE, 'extra', f) for f in XT})
    paths.update({f: os.path.join(HERE, 'targets', 'sheet', f) for f in ('88y-xasheet-matlib.js', '91t-xasheet-tags.js')})
    # the grand chapels of Qiblai are drawn in the Qiblai kit's grammar: its helpers (qnCube, qnBatK, qnWheelDeer, qnBanner,
    # qnChorten), read in place; none of its buildings
    paths['89q0-qb-helpers.js'] = os.path.join(ROOT, 'kits', 'qiblai', 'src', '89q0-qb-helpers.js')
    S = ksheet.compose(HERE, paths, generative=generative + ['77b-xa-shrines.js', '88xb-xt-temples.js', '88xc-xt-temple-hall-draw.js'], pack='xanadu', exclude=XAT_ONLY + XB_ONLY,
                       virtual={'69d-interiors-bundle.js': interiors_bundle(),
                                '69d2-furniture-bundle.js': furniture_bundle.bundle(['xanadu', 'qiblai'], tex=True)}, target='temples')
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'xanadu-temples.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-temples.json
        with open(os.path.join(HERE, 'build-manifest-temples.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    sys.exit(0)

S = ksheet.compose(HERE, paths, generative=generative, pack='xanadu', exclude=XAT_ONLY + XB_ONLY, virtual={'69d-interiors-bundle.js': interiors_bundle()})
BSRC.report()   # --list-sources: every file read above, then exit
ksheet.write(S, 'xanadu.html', do_checks='--no-checks' not in sys.argv)
