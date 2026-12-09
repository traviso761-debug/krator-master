#!/usr/bin/env python3
"""The Talovolci building kit's file list (kits/talovolci/README.md). Read in place by build.py,
kit_bundle.py (`TVK`), and tools/kit_pack.py (`talovolci`)."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'src')

FOUNDATION = [
    '26k-kit.js',
    '28-tv-mat.js',
    '40-tv-kit.js',
    '41-tv-spiral.js',
    '68-tv-trades.js',
    '89-rows.js',
]

SETS = {
    'modular': [
        '53m-tv-mod-record.js',
        '54m-tv-mod-draw.js',
    ],
    'dwellings': [
        '50-tv-dwell-poor.js',
        '51-tv-dwell-mid.js',
        '52-tv-dwell-rich.js',
        '56-tv-spiral-village.js',
    ],
    'cult': ['60-tv-cult.js'],
    'civic': ['61-tv-civic.js'],
    'defence': ['62-tv-defence.js'],
    'works': ['64-tv-works.js'],
    'trades': ['65-tv-trades.js'],
    'farms': ['66-tv-farms.js'],
}

BUILDINGS = sorted(f for fs in SETS.values() for f in fs)
FILES = sorted(FOUNDATION + BUILDINGS)


def path(f):
    return os.path.join(SRC, f)


def paths(names=None):
    return {f: path(f) for f in (FILES if names is None else names)}


def set_files(*sets):
    return sorted(FOUNDATION + [f for s in sets for f in SETS[s]])
