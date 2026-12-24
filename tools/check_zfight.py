#!/usr/bin/env python3
"""tools/check_zfight.py: the z-fighting ratchet over the Godot render check (ASSET-PACK-NOTES.md, idea 12).

  python tools/harness.py lock --priority --lane rtx -- godot --path godot --script res://tests/qa/zfight_run.gd -- \
      --town=skywatch --out=<dir>                      render each fixed camera of the town twice, a hair apart
  python tools/check_zfight.py <dir> [<dir> ...] [--list | --write-baseline]

godot/tests/qa/zfight_run.gd writes <dir>/zfight.json: per view the pixels drawn and the pixels that flipped between
two renders whose cameras stand a fraction of a millimetre apart, with the pixels that move on their own (water, wind,
particles: three still renders) taken out. A surface drawn twice in one place flips; a sound one does not.

A key is "<town>/<view>", its count the flipped pixels per 100,000 (under 2 is noise and dropped). GPUs and drivers
differ by a little, so a key passes up to a quarter over its baseline plus 3; the baseline is
tools/check_zfight_baseline.json, written from the rtx lane.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ratchet  # noqa: E402

NAME = 'check_zfight'
FLOOR = 2


def findings(dirs):
    out, detail = {}, {}
    for d in dirs:
        p = os.path.join(d, 'zfight.json') if os.path.isdir(d) else d
        if not os.path.isfile(p):
            print('check_zfight: no zfight.json in %s' % d)
            continue
        with open(p, encoding='utf-8') as fh:
            doc = json.load(fh)
        town = doc.get('town', 'town')
        for v in doc.get('views', []):
            px = max(1, int(v.get('pixels') or 1))
            n = int(v.get('flips', 0) * 100000 / px)
            if n >= FLOOR:
                k = '%s/%s' % (town, re.sub(r'_+', '_', re.sub(r'[^a-z0-9_]', '_', str(v.get('name', '?')).lower())).strip('_'))
                out[k] = n
                detail[k] = ['%d of %d pixels flip%s' % (v.get('flips', 0), px, (', mask ' + v['mask']) if v.get('mask') else '')]
    return out, detail


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    flags = [a for a in argv if a.startswith('--')]
    dirs = [a for a in argv if not a.startswith('--')]
    f, d = findings(dirs)
    towns = set(k.split('/')[0] for k in f)
    for dd in dirs:
        p = os.path.join(dd, 'zfight.json') if os.path.isdir(dd) else dd
        if os.path.isfile(p):
            with open(p, encoding='utf-8') as fh:
                towns.add(json.load(fh).get('town', 'town'))
    if '--write-baseline' not in flags:
        base = ratchet.load(NAME)
        for k, n in list(f.items()):
            if k in base and n <= base[k] * 1.25 + 3:
                f[k] = min(n, base[k])   # within the GPU's slack: not a growth
    return ratchet.main(NAME, f, flags, d, what='flip (per 100k px)', scope=lambda k: k.split('/')[0] in towns)


if __name__ == '__main__':
    sys.exit(main())
