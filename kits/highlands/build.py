#!/usr/bin/env python3
"""The Highlands kit's own sheet: dist/highlands.html (README.md, "Its own sheet"; MODULARITY-PLAN.md step 4).

    python3 build.py                    # build the sheet (python3 tools/build.py kits/highlands records its inputs)
    python3 build.py --no-checks        # skip the port lint and the shared-scope and seed checks
    python3 build.py --list-sources     # the repo files the page is made of (tools/dep_graph.py)
    python3 build.py --frontier         # dist/highlands-frontier.html: the north-basin frontier homesteads (PLAN-FRONTIER.md, HF1)
    python3 build.py --reivers          # dist/highlands-reivers.html: BF-04 the Red-Chalk Reivers' camp kit (PLAN-REIVERS.md)
    python3 build.py --lake-pirates     # dist/highlands-lake-pirates.html: PF-07 the Lake Reavers, PF-08 the Bargewreckers

The page is the kit sheet of the kits on the Vernacular's contract (kits/iziz-vernacular/sheet.py: its shell, the Ancients core
read in place from kits/ancients/src, core/rand, core/tags, core/walk, core/door, core/host, core/atmos/placeholder,
core/materials) with the kit's fragments (highlands.py FILES: the foundation and the three sets), what they draw through
(the Vernacular's 69b, 69c and openings 69e5, read in place from kits/iziz-vernacular), core/furnish and the GENERATED
69d-furniture-bundle.js (kits/catalog/furniture_bundle.py: the catalog cultures 89y-hl-furnish.js places; kits/interiors/
kit_bundle.py: the interiors core and the Highlands set), and targets/sheet/ (89z-rows.js, 88y-hlsheet-matlib.js on the kit's
tex/, 91t-hlsheet-tags.js). No settlement is read; Highlands' `highlands` target stays (README.md, "Its own sheet").
Core modules taken: core/rand, core/tags, core/walk, core/door, core/host, core/atmos (placeholder), core/materials, core/furnish."""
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
import highlands as khl   # the kit's file list
sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
import sheet as ksheet    # the kit sheet: the shell and the core modules it takes (CORE_RAND, CORE_TAGS, CORE_WALK, CORE_DOOR, CORE_HOST)
CORE_RAND, CORE_TAGS, CORE_WALK = ksheet.CORE_RAND, ksheet.CORE_TAGS, ksheet.CORE_WALK   # core/rand, core/tags, core/walk (tools/check_core_use.py reads these names)
FURNISH_DIR = os.path.join(ROOT, 'core', 'furnish')   # KFURN: the catalog furniture placement pass (89y-hl-furnish.js)
FURNISH_FILES = ['50-core-furnish.js', '52-core-furnish-draw.js', '53-core-furnish-host.js']
VERN = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src')
VERNACULAR = ['69b-vern-mat.js', '69c-vern-helpers.js', '69e5-iziz-openings.js']   # what the kit draws through, read in place
# the catalog cultures the kit's furniture comes from, as Highlands' page bundles them (settlements/highlands/build.py FURN_CULTURES)
FURN_CULTURES = ['republican', 'rustic', 'painted', 'iziz', 'generic', 'scrap', 'post-apoc', 'arms']   # arms: the garrison's racks and stands (Stage 8 D27, O5)
FURN_BUNDLE = '69d-furniture-bundle.js'


def furniture_bundle(extra=()):
    """GENERATED: the catalog (KratorFurniture) and the interiors core with the Highlands set (KratorInteriors), two closures."""
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import furniture_bundle, kit_bundle
    return furniture_bundle.bundle(FURN_CULTURES + list(extra)) + kit_bundle.bundle(['highlands'])


ksheet.port_lint(HERE)
paths = khl.paths()
paths.update({f: os.path.join(VERN, f) for f in VERNACULAR})
# the hollow walls (69e, 69e6; README.md "Hollow walls"): with ?interiors=1 a furnished def's blocks are hollow and cut at its
# doors. Without them the sheet's rooms stood inside solid blocks (2026-12-08, asbuilt REVIEW section 0: 19 of 829 rooms reached)
paths.update(khl.HOLLOW)
paths.update({f: os.path.join(FURNISH_DIR, f) for f in FURNISH_FILES})
generative = [f for s in khl.SETS.values() for f in s]
if '--halls' in sys.argv:
    # the Republic's guild halls and mercenary halls (core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md H3; 2026-12-07): dist/highlands-halls.html,
    # from targets/halls/, with core/hall (KHALL), core/modhouse under it, the kit's record and dress (extra/87hr, 87hs) and the
    # Vernacular helper layer's hall drawer, views and furnishing pass, read in place (kits/iziz-vernacular/extra/87ha, 91v, 94h)
    VEX = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra')
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths.update({'11-core-hall.js': os.path.join(ROOT, 'core', 'hall', '10-core-hall.js'), '12-core-hall-plan.js': os.path.join(ROOT, 'core', 'hall', '20-core-hall-plan.js'),
                  '13-core-hall-layout.js': os.path.join(ROOT, 'core', 'hall', '30-core-hall-layout.js'), '14-core-hall-spec.js': os.path.join(ROOT, 'core', 'hall', '40-core-hall-spec.js'),
                  '15-core-hall-chapter.js': os.path.join(ROOT, 'core', 'hall', '60-core-hall-chapter.js'), '16-core-hall-chapter-plan.js': os.path.join(ROOT, 'core', 'hall', '70-core-hall-chapter-plan.js')})
    paths.update({f: os.path.join(VEX, f) for f in ('87hc-vnc-chapter-draw.js', '87ha-vnh-hall-draw.js', '91v-vnh-hall-views.js', '94h-vnh-hall-furnish.js')})
    paths.update({f: os.path.join(HERE, 'extra', f) for f in ('87hr-rep-hall-record.js', '87hs-rep-halls.js')})
    paths.update({f: os.path.join(HERE, 'targets', 'sheet', f) for f in ('88y-hlsheet-matlib.js', '91t-hlsheet-tags.js')})
    S = ksheet.compose(HERE, paths, generative=generative + ['87hs-rep-halls.js'], pack='highlands', virtual={FURN_BUNDLE: furniture_bundle(['oidong'])}, target='halls')   # oidong: the chapter's Order furniture
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'highlands-halls.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-halls.json
        with open(os.path.join(HERE, 'build-manifest-halls.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    sys.exit(0)
if '--frontier' in sys.argv:
    # the highlander frontier homesteads of the north basin (PLAN-FRONTIER.md, HF1; 2026-12-10): dist/highlands-frontier.html, from
    # targets/frontier/, with core/modhouse, the shared north-basin kit read in place (kits/north-basin: NBHULK's primitives and its
    # materials as a second pack, 'northbasin', 88x5-nb-matlib-pack.js) and the kit's record, planner and drawer (extra/88p, 88q, 88r)
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    NB_DIR = os.path.join(ROOT, 'kits', 'north-basin')
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths['11-modhouse-seed.js'] = os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js')
    paths['88o9-nb-hulk-record.js'] = os.path.join(NB_DIR, 'src', '40-nb-hulk-record.js')
    paths.update({f: os.path.join(HERE, 'extra', f) for f in ('88p-hl-fr-mod-record.js', '88q-hl-fr-mod-plan.js', '88r-hl-fr-mod-houses.js', '88s-hl-fr-civic.js')})
    side_nb = {}
    virtual = {FURN_BUNDLE: furniture_bundle(), '88x5-nb-matlib-pack.js': matlib_pack.fragment(NB_DIR, 'northbasin', side=side_nb)}
    S = ksheet.compose(HERE, paths, generative=generative + ['88r-hl-fr-mod-houses.js'], pack='highlands', virtual=virtual, target='frontier')
    S['side'].update(side_nb)
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'highlands-frontier.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-frontier.json
        with open(os.path.join(HERE, 'build-manifest-frontier.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    sys.exit(0)
if '--lake-pirates' in sys.argv:
    # PF-07 the Lake Reavers and PF-08 the Bargewreckers (PLAN-LAKE-REAVERS.md, PLAN-BARGEWRECKERS.md; 2026-12-14):
    # dist/highlands-lake-pirates.html, from targets/lake-pirates/, on the frontier page's stack (core/modhouse, kits/north-basin
    # read in place, the frontier record, planner and drawer, unedited) with core/camp's outlaw HQ and pirate cove
    # (52, 53, pirates/54), core/ruins (the shattered coves are watched) and the kit's lake files (extra/88p-hl-lr, 88p-hl-bw,
    # 88q-hl-lp, 88r-hl-lp, 88s-hl-lp, 88u-hl-lp); three packs: the kit's, 'northbasin' and 'lakepirates' (lake-pirates/tex)
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    NB_DIR = os.path.join(ROOT, 'kits', 'north-basin')
    LP_DIR = os.path.join(HERE, 'lake-pirates')
    CAMP = os.path.join(ROOT, 'core', 'camp')
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths['11-modhouse-seed.js'] = os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js')
    paths.update({'12b9-core-space.js': os.path.join(ROOT, 'core', 'space', '20-core-space.js'), '12c0-camp-cultures.js': os.path.join(CAMP, '10-camp-cultures.js'), '12c1-camp-census.js': os.path.join(CAMP, '20-camp-census.js'), '12c1p-camp-pitch.js': os.path.join(CAMP, '30-camp-pitch.js'),
                  '12c2-camp-outlaw.js': os.path.join(CAMP, '50-camp-outlaw.js'), '12c3-camp-outlaw-hq.js': os.path.join(CAMP, '52-camp-outlaw-hq.js'),
                  '12c4-camp-pirate-cove.js': os.path.join(CAMP, '53-camp-pirate-cove.js'), '12c5-camp-lake-pirates.js': os.path.join(CAMP, 'pirates', '54-camp-lake-pirates.js')})
    paths['88o7-core-ruins.js'] = os.path.join(ROOT, 'core', 'ruins', '20-core-ruins.js')
    paths['88o8-core-ruins-host.js'] = os.path.join(ROOT, 'core', 'ruins', '21-core-ruins-host.js')
    paths['88o9-nb-hulk-record.js'] = os.path.join(NB_DIR, 'src', '40-nb-hulk-record.js')
    paths.update({f: os.path.join(HERE, 'extra', f) for f in ('88p-hl-fr-mod-record.js', '88q-hl-fr-mod-plan.js', '88r-hl-fr-mod-houses.js',
                                                             '88q-hl-lp-plan.js', '88r-hl-lp-draw.js', '88s-hl-lp-pieces.js', '88u-hl-lp-cove.js')})
    paths['88p5-hl-lr-mod-record.js'] = os.path.join(HERE, 'extra', '88p-hl-lr-mod-record.js')   # after HLFR_MOD (88p-hl-fr), which it wraps
    paths['88p6-hl-bw-mod-record.js'] = os.path.join(HERE, 'extra', '88p-hl-bw-mod-record.js')
    side_nb, side_lp = {}, {}
    virtual = {FURN_BUNDLE: furniture_bundle(), '88x5-nb-matlib-pack.js': matlib_pack.fragment(NB_DIR, 'northbasin', side=side_nb),
               '88x6-lp-matlib-pack.js': matlib_pack.fragment(LP_DIR, 'lakepirates', side=side_lp)}
    S = ksheet.compose(HERE, paths, generative=generative + ['88r-hl-fr-mod-houses.js', '88r-hl-lp-draw.js'], pack='highlands', virtual=virtual, target='lake-pirates')
    S['side'].update(side_nb)
    S['side'].update(side_lp)
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'highlands-lake-pirates.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-lake-pirates.json
        with open(os.path.join(HERE, 'build-manifest-lake-pirates.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    sys.exit(0)
if '--reivers' in sys.argv:
    # BF-04 the Red-Chalk Reivers' camp kit (PLAN-REIVERS.md, R2-R5; 2026-12-14): dist/highlands-reivers.html, from targets/reivers/,
    # as the frontier page is made: core/modhouse, NBHULK's primitives and the north-basin pack read in place, the shared outlaw HQ
    # programme (core/camp 10, 20, 30, 50, 52: KCAMP.outlawHQ; outlaws/54: the lie-up's row), core/ruins (the shattered stage is watched), and the kit's record,
    # planner, drawer, code pieces and hold (extra/88p, 88q, 88r, 88s, 88u)
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    NB_DIR = os.path.join(ROOT, 'kits', 'north-basin')
    CAMP_DIR = os.path.join(ROOT, 'core', 'camp')
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths['11-modhouse-seed.js'] = os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js')
    paths['88o9-nb-hulk-record.js'] = os.path.join(NB_DIR, 'src', '40-nb-hulk-record.js')
    paths.update({'88o' + str(i) + '-camp-' + f[3:]: os.path.join(CAMP_DIR, f) for i, f in enumerate(
        ('10-camp-cultures.js', '20-camp-census.js', '30-camp-pitch.js', '50-camp-outlaw.js', '52-camp-outlaw-hq.js'), 1)})
    paths['88o6-camp-reivers.js'] = os.path.join(CAMP_DIR, 'outlaws', '54-camp-reivers.js')   # the lie-up's row (opt-in, R3)
    paths.update({f: os.path.join(ROOT, 'core', 'ruins', f) for f in ('20-core-ruins.js', '21-core-ruins-host.js')})
    paths.update({f: os.path.join(HERE, 'extra', f) for f in ('88p-hl-rv-mod-record.js', '88q-hl-rv-mod-plan.js', '88r-hl-rv-draw.js', '88s-hl-rv-code.js', '88u-hl-rv-hold.js')})
    side_nb = {}
    virtual = {FURN_BUNDLE: furniture_bundle(), '88x5-nb-matlib-pack.js': matlib_pack.fragment(NB_DIR, 'northbasin', side=side_nb)}
    S = ksheet.compose(HERE, paths, generative=generative + ['88r-hl-rv-draw.js'], pack='highlands', virtual=virtual, target='reivers')
    S['side'].update(side_nb)
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'highlands-reivers.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-reivers.json
        with open(os.path.join(HERE, 'build-manifest-reivers.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    sys.exit(0)
S = ksheet.compose(HERE, paths, generative=generative, pack='highlands', virtual={FURN_BUNDLE: furniture_bundle()})
BSRC.report()   # --list-sources: every file read above, then exit
ksheet.write(S, 'highlands.html', do_checks='--no-checks' not in sys.argv)
