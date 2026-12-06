#!/usr/bin/env python3
"""The Free Giants / Vrivolci building kit's file list (kits/vrivolci/README.md). Read in place by
build.py, kit_bundle.py (`VRK`), and tools/kit_pack.py (`vrivolci`)."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'src')

FOUNDATION = [
    '26k-kit.js',
    '28-vr-mat.js',
    '40-vr-kit.js',
    '41-vr-hybrid.js',
    '68-vr-trades.js',
    '89-rows.js',
]

SETS = {
    'modular': [
        '53m-vr-mod-record.js',
        '54m-vr-mod-draw.js',
    ],
    'dwellings': [
        '50-vr-dwell-poor.js',
        '51-vr-dwell-mid.js',
        '52-vr-dwell-rich.js',
        '55-vr-freedmen.js',
        '56-vr-terrace-street.js',
    ],
    'cult': ['60-vr-cult.js'],
    'civic': ['61-vr-civic.js'],
    'defence': ['62-vr-defence.js', '62b-vr-citadel.js'],
    'works': ['64-vr-works.js', '64c-vr-undergate.js'],
    'trades': ['65-vr-trades.js'],
    'farms': ['66-vr-farms.js'],
}

BUILDINGS = sorted(f for fs in SETS.values() for f in fs)
FILES = sorted(FOUNDATION + BUILDINGS)


def path(f):
    return os.path.join(SRC, f)


def paths(names=None):
    return {f: path(f) for f in (FILES if names is None else names)}


def set_files(*sets):
    return sorted(FOUNDATION + [f for s in sets for f in SETS[s]])
