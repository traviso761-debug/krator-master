#!/usr/bin/env python3
"""tools/check_materials.py: the material lint over the library records and every build's materials.json
(ASSET-PACK-NOTES.md, idea 15), ratcheted.

  python tools/check_materials.py [--list | --write-baseline]

What it reads:
  - each library set's record (core/materials/library/<set>/meta.json, "record"; patterns/** likewise): the KMAT
    record a build's adapter starts from (core/materials/record/23-mat-record.js);
  - each build's materials.json, "families": the build's overrides of that record (metal, roughLift, specular), which
    KMAT.adapter applies when the build binds the set.

The rules (physical: a surface is a metal or it is not, and stone, earth and plaster are matte):
  range       roughness, metal and specular inside 0..1; a family's roughLift inside -1..1
  half-metal  metal between 0.1 and 0.9: no real surface is a tenth or half a metal (rust, paint and patina over metal
              are dielectrics: metal 0)
  metallic    metal above 0.05 on a set that is not a metal (wood, stone, cloth, ground, plants...)
  dull-metal  a bare metal set (no rust, paint, patina, oxide, verdigris, tarnish, scale, enamel in its name) recorded
              with metal under 0.5
  glossy      a matte mineral (rock, stone, ground, earth, sand, plaster, render, brick, concrete, ash, paving, masonry,
              wall) rougher than 0.5 in the record and the build: roughness under 0.5, or roughLift pulling it
              there, unless the set's name says it is polished, glazed, wet, icy, glassy, lacquered, tiled or a gem
  specular    a matte mineral with specular above 0.5 (the physical default; dry minerals want less)
  lib         a family's set exists in the library or in patterns

Every key is "<file>: <rule>: <set or family>", counted once; the baseline is tools/check_materials_baseline.json.
"""
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import ratchet  # noqa: E402

NAME = 'check_materials'
LIB = os.path.join(ROOT, 'core', 'materials', 'library')
PAT = os.path.join(ROOT, 'core', 'materials', 'patterns')
METAL_CATS = ('metal',)
NON_METAL_CATS = ('wood', 'stone', 'rock', 'ground', 'earth', 'cloth', 'fibre', 'card', 'bark', 'leaf', 'organic', 'roof',
                  'concrete', 'paving', 'ceramic', 'hide', 'plaster', 'bone', 'fruit', 'shell', 'brick', 'ice', 'wax',
                  'reed', 'food', 'skin', 'ash', 'fur', 'paper', 'rubber', 'feather', 'leather', 'glass', 'tile',
                  'mosaic', 'wall', 'plastic', 'wool', 'chitin', 'straw', 'wing', 'membrane', 'hair', 'render', 'thatch',
                  'weave', 'polymer', 'masonry', 'sand')
MINERAL_CATS = ('rock', 'stone', 'ground', 'earth', 'sand', 'plaster', 'render', 'brick', 'concrete', 'ash', 'paving',
                'masonry', 'wall')
COATED = re.compile(r'rust|paint|patina|oxid|verdigris|tarnish|scale|enamel|corrod|chipped|lacquer|grime', re.I)
SHINY = re.compile(r'polish|glaz|glass|wet|ice|icy|obsidian|lacquer|tile|marble|mica|gloss|varnish|slick|enamel|resin|'
                   r'quartz|crystal|lustre|luster|salt|nacre|jade|gem|geode|druze|onyx|amazonite|selenite|hematite|mirror|'
                   r'chalcedony|agate|opal|amber|jasper|malachite|lapis|pearl|shell', re.I)


def category(lib):
    if lib.startswith('patterns/'):
        return 'pattern'
    return lib.split('.')[0]


def lib_dir(lib):
    if lib.startswith('patterns/'):
        return os.path.join(PAT, *lib.split('/')[1:])
    return os.path.join(LIB, lib)


def library_records():
    recs = {}
    for base, pre in ((LIB, ''), (PAT, 'patterns/')):
        if not os.path.isdir(base):
            continue
        for dp, dns, fns in os.walk(base):
            if 'meta.json' not in fns:
                continue
            rel = os.path.relpath(dp, base).replace(os.sep, '/')
            sid = rel if not pre else pre + rel
            try:
                with open(os.path.join(dp, 'meta.json'), encoding='utf-8') as fh:
                    rec = (json.load(fh) or {}).get('record') or {}
            except ValueError:
                rec = None
            recs[sid] = rec
    return recs


def rules_for(lib, metal, rough, spec, lift):
    """[(rule, text)] for one surface: its set id and the values in force (None where not given)."""
    out = []
    cat = category(lib)
    for nm, v in (('roughness', rough), ('metal', metal), ('specular', spec)):
        if v is not None and not 0 <= v <= 1:
            out.append(('range', '%s %s outside 0..1' % (nm, v)))
    if lift is not None and not -1 <= lift <= 1:
        out.append(('range', 'roughLift %s outside -1..1' % lift))
    if metal is not None:
        if 0.1 < metal < 0.9:
            out.append(('half-metal', 'metal %.2f' % metal))
        if metal > 0.05 and cat in NON_METAL_CATS:
            out.append(('metallic', 'metal %.2f on a %s set' % (metal, cat)))
        if cat in METAL_CATS and metal < 0.5 and not COATED.search(lib):
            out.append(('dull-metal', 'a bare metal set with metal %.2f' % metal))
    if cat in MINERAL_CATS and not SHINY.search(lib):
        r = rough
        if r is not None and lift is not None:
            r = r + lift
        if r is not None and r < 0.5:
            out.append(('glossy', 'roughness %.2f%s' % (r, (' (record %.2f, lift %+.2f)' % (rough, lift)) if lift is not None else '')))
        if spec is not None and spec > 0.5:
            out.append(('specular', 'specular %.2f' % spec))
    return out


def num(v):
    return float(v) if isinstance(v, (int, float)) and not isinstance(v, bool) else None


def findings():
    out, detail = {}, {}

    def add(where, rule, what, text):
        k = '%s: %s: %s' % (where, rule, what)
        out[k] = out.get(k, 0) + 1
        detail.setdefault(k, []).append(text)

    recs = library_records()
    for sid, rec in sorted(recs.items()):
        where = 'core/materials/%s/%s/meta.json' % ('patterns' if sid.startswith('patterns/') else 'library',
                                                    sid[len('patterns/'):] if sid.startswith('patterns/') else sid)
        if rec is None:
            add(where, 'record', sid, 'meta.json does not parse')
            continue
        for rule, text in rules_for(sid, num(rec.get('metal')), num(rec.get('roughness')), num(rec.get('specular')), None):
            add(where, rule, sid, text)
    files = subprocess.check_output(['git', 'ls-files', '*materials.json'], cwd=ROOT, text=True).split()
    for f in files:
        if f.startswith(('archive/', 'host/')):
            continue
        try:
            with open(os.path.join(ROOT, f), encoding='utf-8') as fh:
                d = json.load(fh)
        except ValueError:
            add(f, 'parse', f, 'does not parse')
            continue
        if not isinstance(d, dict) or not isinstance(d.get('families'), dict):
            continue
        for fam, spec in d['families'].items():
            if not isinstance(spec, dict) or not isinstance(spec.get('lib'), str):
                continue
            lib = spec['lib']
            rec = recs.get(lib)
            if rec is None and not os.path.isdir(lib_dir(lib)):
                if not spec.get('optional') and not spec.get('owed'):
                    add(f, 'lib', fam, 'names the set %s, which is not in the library' % lib)
                continue
            rec = rec or {}
            metal = num(spec.get('metal'))
            spec_v = num(spec.get('specular'))
            lift = num(spec.get('roughLift'))
            # only what the build itself sets is the build's to answer for; the record's own faults are keyed on it
            if metal is None and spec_v is None and lift is None:
                continue
            rough = num(rec.get('roughness'))
            for rule, text in rules_for(lib, metal, rough if lift is not None else None, spec_v, lift):
                add(f, rule, '%s (%s)' % (fam, lib), text)
    return out, detail


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    f, d = findings()
    return ratchet.main(NAME, f, argv, d)


if __name__ == '__main__':
    sys.exit(main())
