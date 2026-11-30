"""Write the generated name lists into core/names/ (core/simulation/PROPOSAL-NAMES.md section 9).

    python3 tools/names/build.py            check every tongue's TABLE, then write core/names/20-gen-<culture>.js
    python3 tools/names/build.py --check    check only

Each tongue module (tools/names/tongues/<id>.py, see tools/names/tongue.py) declares what it makes:
    OUTPUTS = [{'culture': 'izani', 'slot': 'given', 'source': 'given'},
               {'culture': 'dilihan', 'slot': 'given', 'source': 'given', 'variant': 'dilihan'},
               {'culture': 'islanders', 'slot': 'word', 'source': 'words', 'kinds': ['sky', 'water']}]
'source' is 'given' (tools/names/source/given.tsv: entries [form, gloss, sex]), 'surnames' (surnames.tsv: [form, gloss]) or 'words'
(words.tsv: [form, gloss]); 'kinds' filters
the words; 'variant' names one of the module's VARIANTS; 'sex' ('m' / 'f') limits given names. A module may give 'post' (a function
form -> form, for a culture's own finish) in the output, and 'extra' (a function (meaning, kind) -> [form, gloss] or None) to give each
word a fourth field (the Order a colour Order's word belongs to) and drop the words it returns None for. A form the rules make twice is kept once (the first gloss wins).
The records in core/names/3x-names-*.js take a generated list with KNAMES.gen(culture, slot, handList): the hand list first (canon and
checked forms), then every generated entry not already in it.
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
import tongue as T  # noqa: E402


def plain(w):
    """a form with every mark stripped, lower case: how it compares with its English source"""
    import unicodedata
    return ''.join(c for c in unicodedata.normalize('NFD', w) if unicodedata.category(c) != 'Mn').lower()


def make(mod, out):
    opt = dict(mod.VARIANTS[out['variant']]) if out.get('variant') else {}
    post = out.get('post')
    canon = getattr(mod, 'CANON', {})
    rows, seen = [], set()
    if out['source'] == 'given':
        for name, sex, r in T.given():
            if out.get('sex') and sex != out['sex']:
                continue
            form = canon.get(name) or mod.wear(r, **opt)
            form = post(form) if post else form
            if not form or form.lower() in seen:
                continue
            seen.add(form.lower()); rows.append([T.cap(form), name, sex])
    elif out['source'] == 'surnames':
        for name, r in T.surnames():
            form = canon.get(name) or mod.wear(r, **opt)
            form = post(form) if post else form
            if not form or form.lower() in seen:
                continue
            seen.add(form.lower()); rows.append([T.cap(form), name])
    else:
        kinds = out.get('kinds')
        for meaning, r, kind in T.words():
            if kinds and kind not in kinds:
                continue
            ex = out['extra'](meaning, kind) if out.get('extra') else None
            if out.get('extra') and ex is None:
                continue
            form = canon.get(meaning) or mod.wear(r, **opt)
            form = post(form) if post else form
            if not form or form.lower() in seen:
                continue
            if plain(form) == meaning.lower() and meaning not in canon:
                continue                    # the owner, 2026-11-30: a word that wore to its own English is dropped (names are kept)
            seen.add(form.lower()); rows.append([T.cap(form), meaning] + (['', ex] if ex else []))
    return rows


def write(culture, slots, sources):
    p = os.path.join(ROOT, 'core', 'names', '20-gen-%s.js' % culture)
    body = ',\n'.join('  %s: [\n%s\n  ]' % (slot, ',\n'.join('    ' + json.dumps(e, ensure_ascii=False) for e in rows)) for slot, rows in slots.items())
    s = ('/* ==================== core/names 20: %s, generated (plain data, [G data]; do not edit) ==================== */\n'
         '/* Written by tools/names/build.py from tools/names/source/ by %s. Change the rules or the sources and rerun it. */\n'
         'KNAMES.GEN = KNAMES.GEN || {};\nKNAMES.GEN[%s] = {\n%s\n};\n') % (culture, ', '.join(sorted(sources)), json.dumps(culture), body)
    with open(p, 'w', encoding='utf-8', newline='\n') as f:
        f.write(s)
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def main(check_only=False):
    fails, per = 0, {}
    for tid in T.tongue_ids():
        mod = T.load(tid)
        good, bad = T.check(mod)
        fails += len(bad)
        print('%-12s table %d of %d' % (tid, len(good), len(good) + len(bad)))
        for out in getattr(mod, 'OUTPUTS', []):
            c = per.setdefault(out['culture'], {'slots': {}, 'src': set()})
            rows = make(mod, out)
            c['slots'].setdefault(out['slot'], [])
            have = {e[0].lower() for e in c['slots'][out['slot']]}
            c['slots'][out['slot']] += [e for e in rows if e[0].lower() not in have]
            c['src'].add('tools/names/tongues/%s.py' % tid)
    if fails:
        print('%d table rows wrong: nothing written' % fails)
        return 1
    if check_only:
        return 0
    for culture, c in sorted(per.items()):
        p = write(culture, c['slots'], c['src'])
        print('wrote %s (%s)' % (p, ', '.join('%s %d' % (k, len(v)) for k, v in c['slots'].items())))
    return 0


if __name__ == '__main__':
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except AttributeError:
        pass
    sys.exit(main('--check' in sys.argv))
