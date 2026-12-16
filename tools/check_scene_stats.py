#!/usr/bin/env python3
"""tools/check_scene_stats.py: the ratchet on a town's scene statistics (ASSET-PACK-QUALITY-PLAN.md, idea 5).

  python tools/harness.py lock --lane auto --stall 30 -- godot --headless --path godot \
      --script res://tests/qa/scene_stats_run.gd -- --scene=res://skywatch.tscn --out=<dir>
  python tools/check_scene_stats.py <dir> [<dir> ...] [--list | --write-baseline]

godot/tests/qa/scene_stats_run.gd writes <dir>/scene_stats.json: a town's placements by kind, lights, animated nodes and
meshes, the placements its builder refused (when it keeps that count) and the pairs of placements whose footprints overlap.
The last two should be empty. Two keys a town: "<town>/refused" and "<town>/overlaps", each its count; a town whose
builder keeps no refusal count has no refused key. The baseline is tools/check_scene_stats_baseline.json; a key may only
fall. The rest of the file (kinds, lights, animated) is for the reader and for idea 19: numbers a document quotes.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ratchet  # noqa: E402

NAME = 'check_scene_stats'


def load(d):
    p = os.path.join(d, 'scene_stats.json') if os.path.isdir(d) else d
    if not os.path.isfile(p):
        return None
    with open(p, encoding='utf-8') as fh:
        return json.load(fh)


def findings(docs):
    out, detail = {}, {}
    for doc in docs:
        town = doc.get('town', 'town')
        if doc.get('refused') is not None and int(doc['refused']) > 0:
            k = '%s/refused' % town
            out[k] = int(doc['refused'])
            detail[k] = ['the builder refused %d placement(s)' % out[k]]
        n = int(doc.get('overlaps') or 0)
        if n > 0:
            k = '%s/overlaps' % town
            out[k] = n
            detail[k] = ['%s (%s) over %s (%s): %.2f m2' % (p.get('a'), p.get('a_kind'), p.get('b'), p.get('b_kind'), p.get('m2', 0))
                         for p in (doc.get('overlap_pairs') or [])[:12]]
    return out, detail


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    flags = [a for a in argv if a.startswith('--')]
    docs = []
    for d in [a for a in argv if not a.startswith('--')]:
        doc = load(d)
        if doc is None:
            print('check_scene_stats: no scene_stats.json in %s' % d)
            continue
        docs.append(doc)
        print('check_scene_stats: %s: %d placements of %d kinds, refused %s, %d overlapping pairs' % (
            doc.get('town'), doc.get('placements', 0), len(doc.get('kinds') or {}), doc.get('refused'), doc.get('overlaps', 0)))
    f, d = findings(docs)
    towns = set(doc.get('town', 'town') for doc in docs)
    return ratchet.main(NAME, f, flags, d, what='count', scope=lambda k: k.split('/')[0] in towns)


if __name__ == '__main__':
    sys.exit(main())
