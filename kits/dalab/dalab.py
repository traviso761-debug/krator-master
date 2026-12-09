#!/usr/bin/env python3
"""The Dalab kit's file list (kits/dalab/README.md; settlements/dalab/PLAN-REVAMP.md D-R0). A build takes the kit by name:

    sys.path.insert(0, os.path.join(ROOT, 'kits', 'dalab'))
    import dalab as kdal
    paths.update({f: p for f, p in kdal.paths().items() if f not in paths})

Moved unchanged from settlements/dalab/src (2026-12-05, owner ruling #15), keeping every fragment's filename order across
Dalab, Span, Ledge, Shelf, Nulab, Blakhed, and Thalaba. Draws through the Ancients core (10..69) and Iziz Vernacular (69b,
69c); Dalab's texture pack (materials.json, tex/, 88y-dalab-matlib.js) stays in settlements/dalab.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'src')
EXTRA = os.path.join(HERE, 'extra')

FOUNDATION = ['69d-dalab-mat.js', '69e-dalab-helpers.js', '72b-dalab-marks.js', '77-dalab-trades.js']
BUILDINGS = ['70-dalab-dwellings.js', '71-dalab-trade.js', '71c-dalab-town.js',
             '72-dalab-civic.js', '73-dalab-sacred.js', '74-dalab-ranch.js',
             '74b-dalab-grown.js', '74c-dalab-clinics.js', '74d-dalab-giants.js',
             '74e-dalab-logistics.js', '74f-dalab-census-trades.js']
FILES = sorted(FOUNDATION + BUILDINGS)

LAKE = ['75-dalab-lake-works.js']
MOD = ['88o-dalab-hollow-drum.js', '88p-dalab-mod-record.js', '88q-dalab-mod-parts.js', '88r-dalab-mod-houses.js']
HALLS = ['87hr-dal-hall-record.js', '87hs-dal-halls.js']   # the Order's chapterhouse on core/hall (settlements/dalab's set target)

OPENINGS_VERN = ['69e5-iziz-openings.js']
HOLLOW_VERN = ['69e-vern-hollow.js', '69e6-vern-autobody.js']
DOOR = ['10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js']


def path(f):
    p = os.path.join(SRC, f)
    return p if os.path.isfile(p) else os.path.join(EXTRA, f)


def paths(names=None):
    return {f: path(f) for f in (FILES if names is None else names)}
