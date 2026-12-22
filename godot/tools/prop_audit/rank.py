#!/usr/bin/env python3
"""godot/tools/prop_audit/rank.py: the audit's findings in one ranked list, measured and judged kept apart.

  python godot/tools/prop_audit/rank.py --static=<a.json,b.json> --zfight=<c.json,...> --moving=<mv.json,later.json> --look=<x.json,...>
        --shots=<rigs.json,props.json,...> --sweep=<sweep.json> --out=<dir>

`--static` and `--moving` are static_audit.py's and measure.py's results (a later file replaces a piece an earlier one failed on), `--zfight`
static_audit.py's run with PROP_AUDIT_ONLY=zfight (it replaces the overlap findings), `--look` what the reader of the sheets wrote, `--shots` the
sheets' indexes. It writes findings.csv (severity 3 is what a player sees at once, 1 what only a tool finds) and prints the counts.
"""
import collections
import csv
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import static_audit as sa  # noqa: E402

leaf = lambda s: re.sub(r'^(Pivot_|Node_)', '', str(s or 'base').split('/')[-1]) or 'base'
cm = lambda v: '%.0f cm' % (v * 100) if v < 1 else '%.2f m' % v


def moving(f, group):
    """(severity, words) for a finding of measure.py; None where the audit's own stage makes it"""
    k = f['k']
    if group == 'doors' and not (k == 'clip' and 'leaf' in str(f.get('b'))):
        return None                      # the test frame is plain: it has no pocket for a leaf to slide into, and a leaf's own thickness meets the jamb
    a = leaf(f.get('a'))
    if k in ('clip', 'bite'):
        d = f['depth'] - (f['rest'] if k == 'bite' else 0)
        s = 3 if d >= .15 else 2 if d >= .05 else 1
        if f['soft'] and s > 1:
            s -= 1                       # cloth and rope
        return s, '%s goes %s into %s%s' % (a, cm(f['depth']), leaf(f['b']), ' (%s at rest)' % cm(f['rest']) if f['rest'] > .005 else '')
    if k == 'float':
        g = f['gap']
        return (3 if g >= .15 else 2 if g >= .05 else 1), '%s touches nothing: %s' % (a, 'over 40 cm to the nearest part' if g >= 8 else cm(g) + ' to ' + leaf(f['near']))
    if k == 'detach':
        return (3 if f['gap'] >= .15 else 2 if f['gap'] >= .05 else 1), '%s leaves what holds it by %s' % (a, cm(f['gap']))
    if k == 'joint':
        return (2 if f['off'] >= .3 else 1), '%s turns about a point %s from where it is held' % (a, cm(f['off']))
    if k == 'axis':
        return 2, '%s turns %s' % (a, 'about an axis %.0f degrees off its own' % f['angle'] if f.get('angle') else 'off its centre by %s' % cm(f['offset']))
    if k == 'loop':
        return (3 if f['jump'] >= .4 else 2), '%s jumps %s when the loop restarts' % (a, cm(f['jump']))
    if k == 'snap' and ('Gangway' in a or re.match(r'Oar_\d+_[PS]$', a)):
        return None                      # eased in the game (the gangway swings over seconds, the oarsmen finish their stroke): the sweep compares the two ends
    if k == 'snap':
        return (2 if f['jump'] >= .15 else 1), '%s jumps %s in one frame when work starts or stops' % (a, cm(f['jump']))
    if k == 'slip':
        return 1, '%s and %s touch but run at different speeds' % (a, leaf(f['b']))
    if k == 'ground':
        return (3 if f['below'] >= .15 else 1), '%s goes %s below the ground' % (a, cm(f['below']))
    if k == 'operator' and 'share' not in f:
        return 1, 'the operator: %s' % ', '.join('%s %s' % (x, round(v, 2) if isinstance(v, float) else v) for x, v in f.items() if x != 'k')
    if k == 'operator':
        return (2 if f['share'] >= .15 else 1), 'the operator stands inside the machine (%.0f%% of the body)' % (f['share'] * 100)
    if k == 'link':
        if f['what'].startswith('one-way'):
            return 2, '%s turns one way for ever while %s goes up and down %s' % (a, leaf(f['b']), cm(f['travel']))
        return 2, '%s rises with its load %s (r = %.2f)' % (a, leaf(f['b']), f.get('corr', 0))
    return 1, k


def still(f):
    k = f['k']
    if k == 'float':
        g = f['gap']
        return (3 if g >= .3 else 2 if g >= .05 else 1), 'a loose part %s from the rest (%s, about %s across)' % (cm(g), ', '.join(f['mats'][:2]), cm(f['size']))
    if k == 'zfight':
        return (2 if f['area'] >= .5 else 1), 'two faces in one plane over %.2f m2 (%s)' % (f['area'], ' / '.join(f['pairs'][0][:2]))
    if k == 'base':
        return 1, 'base off the ground or wall: %s' % ', '.join('%s %s' % (a, b if not isinstance(b, float) else round(b, 3)) for a, b in f.items() if a != 'k')
    if k == 'inside':
        return (3 if f.get('area', 0) >= 1 else 2), 'inside-out faces, %.1f m2' % f.get('area', 0)
    if k == 'normals':
        return 1, 'lit from the wrong side: normals against the faces over %.1f m2 (%s)' % (f.get('area', 0), ', '.join(f.get('mats', [])[:2]))
    if k == 'mat':
        return 2, 'no colour map: %s' % json.dumps({a: b for a, b in f.items() if a != 'k'})[:120]
    if k == 'scale':
        return 1, '%s %.2f m (usual %s)' % (f['what'], f['value'], f['ref'])
    return None                          # uv: mostly false alarms in the close-ups


TEMPLATE = re.compile(r'^.+?_(common|court|trade|works|training|poor)_(.+)$')


def tables(rows, path):
    """the severity 3 pieces, one row each (the catalogue's repeated furniture one row a template), as markdown"""
    by = collections.defaultdict(list)
    for r in rows:
        by[(r[2], r[3])].append(r)
    out = []
    cell = lambda l: '; '.join(dict.fromkeys(x[5].replace('|', '/') for x in l)) or '-'
    order = {'float': 1, 'inside': 1}
    groups = [('Moving parts and stations', ('stations', 'furniture', 'boats', 'trailers', 'lifts', 'doors')), ('Setpieces, ruins, trade goods and vehicles', ('setpieces', 'ruins', 'trade', 'vehicles'))]
    for title, gs in groups:
        l = []
        for (g, i), rs in by.items():
            top = [r for r in rs if r[0] == 3]
            if g in gs and top:
                m = sorted((r for r in top if r[1] == 'measured'), key=lambda r: order.get(r[4], 0))
                j = [r for r in top if r[1] == 'judged']
                l.append((-(len(m) > 0) - (len(j) > 0), -len(top), g, i, m, j, rs[0][7], (j or m)[0][6]))
        l.sort(key=lambda x: x[:4])
        out += ['### %s: %d pieces at severity 3' % (title, len(l)), '', '| Piece | File | Measured | Judged from the pictures | Picture |', '|---|---|---|---|---|']
        for _, _, g, i, m, j, f, pic in l:
            out.append('| `%s` (%s) | `%s` | %s | %s | %s |' % (i, g, f.replace('godot/data/', ''), cell(m[:3]), cell(j[:2]), pic))
        out.append('')
    tm, one = collections.defaultdict(list), []
    for (g, i), rs in by.items():
        top = [r for r in rs if r[0] == 3]
        if g != 'catalogue' or not top:
            continue
        q = TEMPLATE.match(i)
        (tm[q.group(1) + '_' + q.group(2)] if q else one).append((i, top))
    for k in [k for k in tm if len(tm[k]) == 1]:
        one += tm.pop(k)
    out += ['### Furniture templates repeated over the cultures: %d templates, %d pieces at severity 3' % (len(tm), sum(map(len, tm.values()))), '', '| Template | Pieces | Fault | Example |', '|---|---|---|---|']
    for k, l in sorted(tm.items(), key=lambda t: -len(t[1])):
        w = collections.Counter(r[5] for _, top in l for r in top).most_common(1)[0][0]
        out.append('| `<culture>_%s` | %d | %s | `%s`, %s |' % (k, len(l), w.replace('|', '/'), l[0][0], l[0][1][0][6]))
    out += ['', '### Single catalogue pieces: %d at severity 3' % len(one), '', '| Piece | Measured | Judged from the pictures | Picture |', '|---|---|---|---|']
    for i, top in sorted(one):
        out.append('| `%s` | %s | %s | %s |' % (i, cell([r for r in top if r[1] == 'measured']), cell([r for r in top if r[1] == 'judged']), top[0][6]))
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out) + '\n')


def main():
    a = dict(x[2:].split('=', 1) for x in sys.argv[1:])
    load = lambda k: [json.load(open(p, encoding='utf-8')) for p in a.get(k, '').split(',') if p]
    where, src, grp = {}, {}, {}
    for d in load('shots'):
        for x in d:
            where.setdefault(x['id'], '%s r%d c%d-%d' % (x['sheet'][:-4], x['row'], x['col'], x['col'] + len(x['cells']) - 1))
            grp.setdefault(x['id'], x['group'])
    for p in sa.listing():
        src.setdefault(p['id'], 'godot/data/' + p['glb'])
    for d in load('sweep'):
        for s in d['subjects']:
            src[s['id']] = str(s.get('src') or src.get(s['id']) or ('godot/krator/ride_cars.gd' if s['group'] == 'boats' else 'godot/krator/kdoor.gd')).replace('res://', 'godot/')
    rows = []
    add = lambda i, g, how, kind, sev, what, pic='': rows.append((sev, how, g, i, kind, what, pic or where.get(i, ''), src.get(i, '')))
    zf = {r['id']: [f for f in r['f'] if f['k'] == 'zfight'] for d in load('zfight') for r in d}
    seen = set()
    for d in load('static'):
        for r in d:
            if (r['id'], r['group']) in seen:
                continue
            seen.add((r['id'], r['group']))
            fs = r.get('f', [])
            if zf:
                fs = [f for f in fs if f['k'] != 'zfight' or r['id'] not in zf] + zf.get(r['id'], [])
            best = {}
            for f in fs:
                if f['k'] == 'scale' and r['group'] in ('stations', 'trade'):
                    continue
                if f['k'] == 'float' and r['id'] in grp and grp[r['id']] == 'stations' and f['gap'] < .01:
                    continue
                w = still(f)
                if w and f['k'] == 'inside' and r['group'] == 'stations':
                    w = (2, w[1] + ', not seen in the pictures')
                if w:
                    best.setdefault(f['k'], []).append(w)
            for k, l in best.items():
                l.sort(key=lambda t: (-t[0], t[1]))
                n = len(l)
                add(r['id'], r['group'], 'measured', k, l[0][0], l[0][1] + (' (and %d more)' % (n - 1) if n > 1 else ''))
    mv = {}
    for d in load('moving'):
        for r in d:
            if 'error' not in r or (r['id'], r['group']) not in mv:
                mv[(r['id'], r['group'])] = r
    for (i, g), r in mv.items():
        if 'error' in r:
            print('NOT MEASURED', i)
        for f in r.get('f', []):
            w = moving(f, g)
            if w:
                add(i, g, 'measured', f['k'], *w)
    for d in load('look'):
        for x in d:
            add(x['id'], grp.get(x['id'], ''), 'judged', x['kind'], int(x['sev']), x['what'] + (' [%s confidence]' % x['conf'] if x['conf'] != 'high' else ''),
                '%s %s' % (str(x['sheet']).replace('.jpg', ''), x['cell']))
    rows.sort(key=lambda r: (-r[0], r[1] != 'measured', r[2], r[3], r[4]))
    with open(os.path.join(a['out'], 'findings.csv'), 'w', encoding='utf-8', newline='') as f:
        w = csv.writer(f)
        w.writerow(['severity', 'how', 'group', 'piece', 'kind', 'finding', 'picture', 'file'])
        w.writerows(rows)
    tables(rows, os.path.join(a['out'], 'tables.md'))
    c = collections.defaultdict(set)
    for r in rows:
        c[(r[1], r[2], r[4], r[0])].add(r[3])
    t = collections.defaultdict(dict)
    for (how, g, k, s), v in c.items():
        t[(how, g, k)][s] = len(v)
    print('%d findings on %d pieces' % (len(rows), len({r[3] for r in rows})))
    for k in sorted(t):
        print('%-9s %-10s %-9s' % k, 'sev3 %4d  sev2 %4d  sev1 %4d' % tuple(t[k].get(s, 0) for s in (3, 2, 1)))
    for how in ('measured', 'judged'):
        for g in sorted({r[2] for r in rows}):
            print('PIECES %-9s %-10s sev3 %d, sev2+ %d, any %d' % (how, g, *[len({r[3] for r in rows if r[1] == how and r[2] == g and r[0] >= s}) for s in (3, 2, 1)]))
    return 0


if __name__ == '__main__':
    sys.exit(main())
