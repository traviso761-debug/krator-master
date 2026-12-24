#!/usr/bin/env python3
"""The weather cells' presets and a biome's climate axes for Godot (core/atmos/GODOT.md, "Weather cells").

    python godot/tools/export_wxcells.py            # write godot/data/atmos/wxcells.json
    python godot/tools/export_wxcells.py --check    # fail if the written file differs

A page gets PRESETS.wxcells from core/atmos/wx/89-atmos-wx-cells.js and its axes from ATMOS.wxAxesFromCrops(CROPS, biome); a
Godot scene that is not an export (godot/guari.gd) reads this file instead:
  preset   PRESETS.wxcells as core/atmos/wx/golden-cells.json carries it (node core/atmos/wx/test-cells.js writes the golden
           from the presets and godot/tests/atmos/cells_test.gd holds godot/krator/atmos_cells.gd to it, so it is the same record)
  biomes   each kits/crops biome's axes, by ATMOS.wxAxesFromCrops's own arithmetic: warmth the mean of its zones' warmth-band
           midpoints over (WARMTH.length - 1), aridity 1 - the mean of their arid-band midpoints over (ARID.length - 1), pressure
           0.6 where its atm is 0 or less, 1.6 where 2 or more, else 1
"""
import json, os, re, sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
OUT = os.path.join(ROOT, 'godot', 'data', 'atmos', 'wxcells.json')


def _entries(src):
    """CROPS.BIOMES's records as (name, text): each top-level `name: {...}` matched by its braces, so a record that names an
    atmNote or runs over several lines is read whole (the first pass's one-line pattern skipped those: xanadu, rift, eastabyss...)"""
    body = src[src.index('CROPS.BIOMES = {') + len('CROPS.BIOMES = {'):]
    body = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), body, flags=re.S)
    out, i, depth, start, name = [], 0, 0, -1, None
    while i < len(body):
        ch = body[i]
        if depth == 0:
            if ch == '}':
                break
            m = re.match(r"\s*,?\s*'?([a-z][a-z0-9-]*)'?\s*:\s*\{", body[i:])
            if m:
                name, start = m.group(1), i + m.end() - 1
                depth, i = 1, i + m.end()
                continue
        elif ch == '{':
            depth += 1
        elif ch == '}':
            depth -= 1
            if depth == 0:
                out.append((name, body[start:i + 1]))
        i += 1
    return out


def crops_axes():
    src = open(os.path.join(ROOT, 'kits', 'crops', 'src', '10-crop-core.js'), encoding='utf-8').read()
    warmth = re.search(r"CROPS\.WARMTH\s*=\s*\[([^\]]*)\]", src).group(1).count("'") // 2
    arid = re.search(r"CROPS\.ARID\s*=\s*\[([^\]]*)\]", src).group(1).count("'") // 2
    out = {}
    for name, rec in _entries(src):
        m = re.match(r"\{\s*atm:\s*(-?[\d.]+)", rec)
        if not m:
            continue
        atm = float(m.group(1))
        ws, ars = [], []
        for z in re.finditer(r"warmth:\s*\[(-?[\d.]+),\s*(-?[\d.]+)\],\s*arid:\s*\[(-?[\d.]+),\s*(-?[\d.]+)\]", rec):
            ws.append((float(z.group(1)) + float(z.group(2))) / 2)
            ars.append((float(z.group(3)) + float(z.group(4))) / 2)
        if not ws:
            continue
        out[name] = {'warmth': sum(ws) / len(ws) / (warmth - 1), 'aridity': 1 - sum(ars) / len(ars) / (arid - 1),
                     'pressure': 0.6 if atm <= 0 else (1.6 if atm >= 2 else 1.0)}
    return out


def build():
    gold = json.load(open(os.path.join(ROOT, 'core', 'atmos', 'wx', 'golden-cells.json'), encoding='utf-8'))
    doc = {'format': 'krator-wxcells', 'from': 'godot/tools/export_wxcells.py',
           'note': 'PRESETS.wxcells (as core/atmos/wx/golden-cells.json carries it) and kits/crops biomes as weather axes',
           'preset': gold['preset'], 'wind_base': [0.8, 0.35], 'biomes': crops_axes()}
    return (json.dumps(doc, indent=1, sort_keys=True) + '\n').encode('utf-8'), doc


def main(argv):
    blob, doc = build()
    if '--check' in argv:
        ok = os.path.exists(OUT) and open(OUT, 'rb').read() == blob
        print('fresh' if ok else 'STALE: ' + os.path.relpath(OUT, ROOT))
        sys.exit(0 if ok else 1)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'wb') as f:
        f.write(blob)
    print('wrote godot/data/atmos/wxcells.json: the preset (%d keys), %d biomes (ehighlands %s)' % (
        len(doc['preset']), len(doc['biomes']), json.dumps(doc['biomes'].get('ehighlands'))))


if __name__ == '__main__':
    main(sys.argv[1:])
