#!/usr/bin/env python3
"""The Xanadu kit's file list (kits/xanadu/README.md; MODULARITY-PLAN.md step 4). A build takes the kit by name:

    sys.path.insert(0, os.path.join(ROOT, 'kits', 'xanadu'))
    import xanadu as kxa
    paths.update({f: p for f, p in kxa.paths().items() if f not in paths})   # a local copy with the same name wins

The names are the ones the files had in settlements/xanadu/src (moved unchanged 2026-11-03), so they keep their place in
every build's filename order. The kit draws through the Ancients core (kits/ancients/src, core/materials) and the Iziz
Vernacular's materials and helpers (69b, 69c: kits/iziz-vernacular). Its library bind (88y-xanadu-matlib.js) and its
texture pack (materials.json, tex/) are still Xanadu's. kit_bundle.py seals the kit for another world's page (XAK).
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'src')
FOUNDATION = ['70-xa-tex.js', '71-xa-mat.js', '71c-xa-openings.js', '72-xa-helpers.js', '78a-xa-pattern-data.js', '78b-xa-pattern.js', '78c-xa-dome-plan.js', '78d-xa-dome-in.js',
              '88-xa-dress.js', '89-xa-trades.js']
BUILDINGS = ['74-xa-dwell.js', '75-xa-trade.js', '76-xa-farm.js', '77-xa-sacred.js', '78-xa-palace.js', '79-xa-guild.js',
             '80-xa-military.js', '81-xa-public.js', '82-xa-hill.js', '83-xa-turk.js', '84-xa-grandbath.js', '85-xa-water.js',
             '85b-xa-garden.js', '86-xa-vizier.js', '86b-xa-plants.js', '87-xa-spicer.js', '87b-xa-andean.js', '87c-xa-erewhon.js',
             # Stage 8 B9 (2026-11-24; T7, T11): the lake's trades (87k) and the opt-in pieces that waited in extra/ (88c the
             # caravanserai, 88d the lake craft, 88e the stall, 88f the harbour, 88g the works, 88h Gihon's pieces, 88k the
             # landing and the governor's house, 88l the mines' works) join every page of the kit and XAK. 87k1's rooms are
             # kits/interiors/sets/xanadu-lake.js now; 87k2 (the slate wall) stays opt-in. extra/ keeps 88i, 88j and 69dy
             '87k-xa-lake-trades.js', '88c-xa-caravanserai.js', '88d-xa-lakecraft.js', '88e-xa-stall.js', '88f-xa-harbour.js',
             '88g-xa-works.js', '88h-xa-gihon.js', '88k-xa-landing.js', '88l-xa-mine-works.js', '88m-xa-beast-stable.js',
             '88m-xa-homes-shrines.js', '88n-xa-garden-pieces.js']
FILES = sorted(FOUNDATION + BUILDINGS)
# Erewhon's citadel (2026-11-09; settlements/xanadu/citadel/BLUEPRINT.md and refs/citadel/STYLE.md): the Moorish and Mughal
# parameters (78l, [G data]: XMOOR), the vocabulary (78m: the materials owed in PROMPTS-NEEDED.md section 41, the arch heads, muqarnas, star
# ceilings, vaults, jali, iwan, water) and the citadel's hollow buildings drawn from their rooms (78n, on the interior set
# kits/interiors/sets/xanadu-citadel.js). A world takes them by name (paths(CITADEL)): Xanadu's Erewhon does; kit_bundle.py's XAK
# (Longsong, kits/construction) does not, so those pages are unchanged
CITADEL = ['78l-xa-moorish-data.js', '78m-xa-moorish.js', '78n-xa-citadel.js']
# Scrap Xanadu (PLAN-SCRAP.md; the owner, 2026-11-11): the Xanadu body in the Ancients' reclaimed panels, glazing, girders,
# cable and bronze. Opt-in: not in FILES, so the pages that take the kit stay as they are. The sheet is settlements/xanadu's
# `scrap` target; kit_bundle.bundle(scrap=True) seals it into XAK (with core/rand, whose hash varies its panels).
SCRAP = ['87s-xs-mat.js', '87t-xs-helpers.js', '87u-xs-build.js', '87v-xs-poor.js', '87w-xs-doors.js']
EXTRA = os.path.join(HERE, 'extra')
SCRAP_MOD = ['88s-xs-mod-record.js', '88t-xs-mod-parts.js', '88u-xs-mod-houses.js']
# the Prismatic Orders' statues and their roadside shrines (extra/, opt-in: settlements/xanadu/statues/STATUES.md): 77a the packed statues
# ([G data], 823 KB), 77b the image drawn (xnStatue) and the shrines (xa_shrine_*). Not in the sheet nor in kit_bundle (Longsong):
# a page names them. Erewhon's and the kit's settlement page take both; the temples page (build.py --temples) takes both for
# the grand sanctums' cult images. In settlements/xanadu/src until 2026-12-07 (a kit may not read a settlement)
STATUES = ['77a-xa-statue-cast.js', '77b-xa-shrines.js']
# what the kit draws through, by name, and where each now lives
ANCIENTS_CORE = ['10-core.js', '12-stats.js', '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js',
                 '50-registry.js', '54-mat-concrete.js', '69-mat-salvage.js']          # kits/ancients/src
VERNACULAR = ['69b-vern-mat.js', '69c-vern-helpers.js']                                 # kits/iziz-vernacular/src
# the real doors and glass (71c-xa-openings.js) draw through the Vernacular's openings (69e5: IZDOOR.leaf, the vDoorLeaf and
# vWinClear items, kits/iziz-vernacular/src) and core/door's records and glass (KDOOR, KGLASS), read in place
OPENINGS_VERN = ['69e5-iziz-openings.js']                                               # kits/iziz-vernacular/src
DOOR = ['10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js']                  # core/door (30: the leaves' look, KDOORLEAF)
# the hollow walls (2026-11-09): the Vernacular's hollow bodies (69e) and auto bodies (69e6: a solid block or battered mass that
# matches a shell of the def's interior set item, kits/interiors/sets/xanadu.js, is drawn hollow), read in place by the kit's pages
# that take the interiors (settlements/xanadu: the sheet and Erewhon, ?interiors=1); not in kit_bundle.py's XAK
HOLLOW_VERN = ['69e-vern-hollow.js', '69e6-vern-autobody.js']                          # kits/iziz-vernacular/src


def path(f):
    return os.path.join(SRC, f)


def paths(names=None):
    return {f: path(f) for f in (FILES if names is None else names)}


def extra_paths(names):
    return {f: os.path.join(EXTRA, f) for f in names}
