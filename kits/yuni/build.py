#!/usr/bin/env python3
"""Build the Yuni kit's own sheet: dist/yuni.html (kits/yuni/README.md, "Its own sheet").

    python3 build.py [--no-checks] [--list-sources] [--inline-packs]

The page (sheetbuild.py has the whole recipe), in filename order:
  targets/sheet/*          the sheet shell (the Yuni lineage's, which kits/locus and kits/eastern-abyssal take too), plus
                           30-ys-world.js (the one world name Yuni's 50-structure.js reads at load: BRIDGES, empty)
  src/*                    the kit (55-59c), yunikit.py's list
  settlements/yuni/src     THE YUNI ENGINE, read in place (ENGINE): 05-palette (PAL, FAMMAT), 10-core (rnd/reseed, noise,
                           geometry helpers, and Yuni's world, which a sheet target switches off: SHEET), 45-kit (the buckets,
                           the merged meshes, the openings, REGISTER), 47-texture (the families' maps), 50-structure (QF/TF,
                           arch walls and bands, the blunt tower), 51-fixtures (FIX: buildings, doors, windows, lights into
                           core/tags), 53-assets (ASSET, FURN, the frame F), 72-lights (LANTERN), 81-glow (the night light
                           volume, the panes on core/door's KGLASS), 86-inspect (the inspector's words over SITES). Not a core
                           module (MODULARITY-PLAN.md step 4b): the kit's sheet takes Yuni's fork, where its buildings came from
  core modules             CORE_MODULES below, the host shell with the inspector and marks, the placeholder sky; read in place
  46-matlib-pack.js        GENERATED: Yuni's library pack (settlements/yuni/materials.json -> tex/), read in place
"""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
import os, sys

# Port lint (GODOT-PLAN.md, Phase 0): a fragment PORT.md tags [G data] must not touch the browser.
import os as _os, subprocess as _sp, sys as _sys
_cp = _os.path.join(_os.path.dirname(_os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))), 'tools', 'check_port.py')
if _os.path.isfile(_cp) and '--no-checks' not in _sys.argv and '--list-sources' not in _sys.argv and \
        _sp.call([_sys.executable, _cp, '--quiet', _os.path.dirname(_os.path.abspath(__file__))]) != 0:
    _sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # noqa: F401  --list-sources (tools/dep_graph.py)
sys.path.insert(0, HERE)
import yunikit                              # the kit: its buildings (55-59c)
import sheetbuild                           # the Yuni lineage's kit sheet (targets/sheet, the recipe)
TOWN = 'yuni'                               # the world whose engine fork the kit draws through
ENGINE = sheetbuild.YUNI_ENGINE            # the engine's files, read in place from settlements/yuni/src (the docstring)
# every numbered fragment of each, read in place: KRAND (core/tags' uid is its hash), KTAGS, KMAT and TEX (the material
# records and the library loader), KDOOR / KGLASS / KDOORHOST (the doors and the glass)
CORE_MODULES = ['rand', 'tags', 'materials/record', 'door']
WALK_FILES = {'10-core-modhouse.js': os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'),
              '11-modhouse-seed.js': os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js'),
              '96m-modhouse-host.js': os.path.join(ROOT, 'core', 'modhouse', 'host', '96m-modhouse-host.js'),
              '20-core-walk.js': os.path.join(ROOT, 'core', 'walk', '20-core-walk.js')}   # KMODHOUSE + KWALK
CONFIG = {'YS_KIT': 'yuni', 'YS_SUBKIT': None, 'YS_BUILD': 'yuni-kit', 'YS_GROUND_COL': '#b9a27a', 'YS_LIM': 210,
          'YS_FAM_ORDER': ['mod', 'civic', 'rich', 'park', 'mid', 'trade', 'poor', 'prop'],
          'YS_FAM_NAME': {'mod': 'Modular Yuni houses', 'civic': 'Civic & neo-African', 'rich': 'Wealthy compounds', 'park': 'Park pieces (Guell)',
                          'mid': 'Middle-class houses', 'trade': 'Shops, taverns, workshops, caravanserai',
                          'poor': 'Poor quarters: mud & thatch', 'prop': 'Street furniture', 'furn': "The Order's furniture (FURN)"}}
HEAD = {'__TITLE__': 'Yuni Building Kit', '__LOADING__': 'Laying out the Yuni kit…', '__TARGET__': 'sheet',
        '__HINT__': "The Yuni kit (kits/yuni) on Yuni's engine, on core/host: I hovers the inspector, a click inspects, "
                    'P marks, F walks, E opens a door within reach. The blue tab on a footprint marks its FRONT.'}

# THE ORDER'S CHAPTERHOUSES (core/hall/PLAN-CHAPTERHOUSES.md, C3; 2026-12-07): python3 build.py --chapters writes dist/yuni-chapters.html,
# the chapter at Yuni (HM-08) and the priory at Ostrukh (HM-07), core/hall's record drawn through the engine's frame F (extra/59w, the
# adapter; extra/59x, Yuni's dress and the assets), the cuts' Order pieces from the catalog (oidong) by the halls' furnishing pass,
# read in place (kits/iziz-vernacular/extra/94h). Only these assets are laid out: the kit's own are not on this page.
HALL_DIR = os.path.join(ROOT, 'core', 'hall')
HALL_FILES = {n: os.path.join(HALL_DIR, f) for n, f in (('11-core-hall.js', '10-core-hall.js'), ('12-core-hall-plan.js', '20-core-hall-plan.js'),
              ('13-core-hall-layout.js', '30-core-hall-layout.js'), ('14-core-hall-spec.js', '40-core-hall-spec.js'),
              ('15-core-hall-chapter.js', '60-core-hall-chapter.js'), ('16-core-hall-chapter-plan.js', '70-core-hall-chapter-plan.js'),
              ('17-core-hall-chapter-draw.js', '80-core-hall-chapter-draw.js'))}
CHAPTER_FILES = {f: os.path.join(HERE, 'extra', f) for f in ('59w-yu-chapter-adapter.js', '59x-yu-chapters.js')}
CHAPTER_FILES['94h-vnh-hall-furnish.js'] = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra', '94h-vnh-hall-furnish.js')
CHAPTER_CONFIG = dict(CONFIG, YS_BUILD='yuni-chapters', YS_LIM=120, YS_FAM_ORDER=['chapter'], YS_FAM_NAME={'chapter': "The Order's chapterhouses", 'furn': "The Order's furniture (FURN)"})
CHAPTER_HEAD = dict(HEAD, **{'__TITLE__': "Yuni — the Order's Chapterhouses", '__LOADING__': 'Laying out the chapterhouses…'})


def chapter_bundles():
    """65z-furniture-bundle.js: the catalog with the Order's culture (oidong), for the cuts' pieces."""
    def gen():
        sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
        import furniture_bundle
        return furniture_bundle.bundle(['oidong', 'generic'])
    return {'65z-furniture-bundle.js': gen}


if __name__ == '__main__' and '--chapters' in sys.argv:
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    sheetbuild.build(HERE, 'yuni-chapters', CHAPTER_CONFIG, CHAPTER_HEAD, TOWN, ENGINE, CHAPTER_FILES, CORE_MODULES,
                     core_files=dict(WALK_FILES, **HALL_FILES), pack_key='yuni', bundles=chapter_bundles(), shell_extra=['30-ys-world.js'])
    if os.path.isfile(mf):   # the kit's sheet keeps build-manifest.json; this page's is build-manifest-chapters.json
        with open(os.path.join(HERE, 'build-manifest-chapters.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    sys.exit(0)

# THE FRONTIER HOMESTEADS (PLAN-FRONTIER.md; 2026-12-09): python3 build.py --frontier writes dist/yuni-frontier.html, the YFMOD
# records (src/59f-59h) drawn through Yuni's engine, with the four new families (src/06-yf-families.js). Only these assets are laid
# out; the kit's own and the modular town houses are not on this page, so no other page changes.
FRONTIER_CONFIG = dict(CONFIG, YS_BUILD='yuni-frontier', YS_LIM=120, YS_FAM_ORDER=['frontier', 'glass-eaters'],
                       YS_FAM_NAME={'frontier': 'Frontier homesteads of the SE basin', 'glass-eaters': 'The Glass-Eaters (BF-06): houses and HQ pieces', 'furn': "The Order's furniture (FURN)"})
FRONTIER_HEAD = dict(HEAD, **{'__TITLE__': 'Yuni — Frontier Homesteads', '__LOADING__': 'Laying out the frontier homesteads…'})

FRONTIER_FURN_CULTURES = ['yuni', 'yuni-common', 'nomad', 'generic', 'generic-goods', 'jobs']   # the yuni-poor and yuni-common chains (kits/interiors 30-programs.js)


def frontier_bundles():
    """65z-furniture-bundle.js: the catalog (KratorFurniture) and the interiors core (KratorInteriors; no set: every frontier
    house's item is made from its record, 59f YFMOD.interior) that 59i furnishes the houses' interiors with."""
    def gen():
        sys.path[:0] = [os.path.join(ROOT, 'kits', 'catalog'), os.path.join(ROOT, 'kits', 'interiors')]
        import furniture_bundle, kit_bundle
        return furniture_bundle.bundle(FRONTIER_FURN_CULTURES) + kit_bundle.bundle([])
    return {'65z-furniture-bundle.js': gen}


if __name__ == '__main__' and '--frontier' in sys.argv:
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    sheetbuild.build(HERE, 'yuni-frontier', FRONTIER_CONFIG, FRONTIER_HEAD, TOWN, ENGINE, yunikit.paths(yunikit.FRONTIER), CORE_MODULES + ['furnish'],
                     core_files=WALK_FILES, pack_key='yuni', shell_extra=['30-ys-world.js'], bundles=frontier_bundles())
    if os.path.isfile(mf):   # the kit's sheet keeps build-manifest.json; this page's is build-manifest-frontier.json
        with open(os.path.join(HERE, 'build-manifest-frontier.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    sys.exit(0)

# THE SITES (openworld/PLAN-YUNI-SITES.md 4.1 and 4.2; Travis, 2026-12-15: "build Ranger HQ and Lasso"); S2 and S3, 2026-12-21: Upsprings, Downback, Spindle Fan (3.2, 3.3, 5.1); S4 to S6: Darling, Ostrukh, Sista Riba, Bissa, Pit-Head 04): python3 build.py --sites
# writes dist/yuni-sites.html: the sites' records (extra/59s, YSITES, [G data]) drawn through Yuni's engine with the kit's pieces
# and the sites' own (extra/59t), the sites' pieces in the rows (extra/69 marks the town's as the town's), each site laid out
# whole below them (extra/71) with its views (extra/90). No other page loads these files.
SITES_FILES = {f: os.path.join(HERE, 'extra', f) for f in ('59s-yu-sites-record.js', '59t-yu-sites-parts.js', '59u-yu-sites-rooms.js',
                                                         '59v-yu-sites-blocks.js', '66-yu-sites-furnish.js', '69-yu-sites-page.js',
                                                         '71-yu-sites-draw.js', '90-yu-sites-views.js')}
# the interiors (Travis, 2026-12-15: "build interiors"): every 59v building's rooms planned and furnished by 66 (YSF) on the
# catalog and the interiors core, bundled as 65z as the frontier page does; 'arms' for the racks the barracks, the duty room and
# the armouries need, 'geomancer' for the Geomancers' rooms at Lasso
SITES_FURN_CULTURES = FRONTIER_FURN_CULTURES + ['arms', 'geomancer', 'eastabyss']   # eastabyss: Downback's Tabisti houses (the 'tabisti' chain)


def sites_bundles():
    def gen():
        sys.path[:0] = [os.path.join(ROOT, 'kits', 'catalog'), os.path.join(ROOT, 'kits', 'interiors')]
        import furniture_bundle, kit_bundle
        return furniture_bundle.bundle(SITES_FURN_CULTURES) + kit_bundle.bundle([])
    return {'65z-furniture-bundle.js': gen}
SITES_CONFIG = dict(CONFIG, YS_BUILD='yuni-sites', YS_LIM=120, YS_FAM_ORDER=['prop', 'civic', 'house'],
                    YS_FAM_NAME={'prop': "The sites' pieces: walls, towers, gates, yards", 'civic': "The Rangers' hall",
                                 'house': "The sites' buildings, with their rooms", 'furn': "The Order's furniture (FURN)"})
SITES_HEAD = dict(HEAD, **{'__TITLE__': 'Yuni — site plans (all ten planned Yuni sites)', '__LOADING__': 'Laying out the Yuni sites…'})

if __name__ == '__main__' and '--sites' in sys.argv:
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    kit = yunikit.paths(yunikit.FILES + yunikit.MOD)
    kit.update(SITES_FILES)
    sheetbuild.build(HERE, 'yuni-sites', SITES_CONFIG, SITES_HEAD, TOWN, ENGINE, kit, CORE_MODULES + ['furnish'], core_files=WALK_FILES,
                     pack_key='yuni', shell_extra=['30-ys-world.js'], bundles=sites_bundles())
    if os.path.isfile(mf):   # the kit's sheet keeps build-manifest.json; this page's is build-manifest-sites.json
        with open(os.path.join(HERE, 'build-manifest-sites.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    sys.exit(0)

if __name__ == '__main__':
    sheetbuild.build(HERE, 'yuni', CONFIG, HEAD, TOWN, ENGINE, yunikit.paths(yunikit.FILES + yunikit.MOD), CORE_MODULES, core_files=WALK_FILES,
                     pack_key='yuni', shell_extra=['30-ys-world.js'])
