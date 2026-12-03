"""Shared helpers for the tongue scripts in tools/names/tongues/ (core/simulation/PROPOSAL-NAMES.md section 9).

A tongue script is a module tools/names/tongues/<id>.py with:
    ID = 'izani'                    the tongue's id
    def wear(r, **opt) -> str       a respelling (tools/names/source/README.md) worn into the tongue's page spelling, lower case
    TABLE = [(r, expected, why)]    the tongues page's own examples (and the demo's hand forms) the rules must reproduce
    CANON = {gloss: form}           (optional) canon names the rules do not make, used in place of wear()'s result
    VARIANTS = {name: {opt}}        (optional) named variants of wear (Dilihan's old Izani: {'court': False})

    python3 tools/names/tongue.py <id>          check one tongue's TABLE and print its wear of a few names
    python3 tools/names/tongue.py all           check every tongue
"""
import importlib, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'source')
VOWELS = ['aa', 'ii', 'uu', 'ei', 'ai', 'oi', 'au', 'ou', 'ea', 'oo', 'Ur', 'a', 'e', 'i', 'o', 'u', 'U', 'O', 'R']
CONS = list('pbtdkgfvszhmnlrwyTDSZCJN')


def _tsv(name):
    out = []
    with open(os.path.join(SRC, name), encoding='utf-8') as f:
        for line in f:
            if line.strip() and not line.startswith('#'):
                out.append(line.rstrip('\n').split('\t'))
    return out


def given():
    """[(name, sex, respelling)]"""
    return [tuple(r) for r in _tsv('given.tsv')]


def words():
    """[(meaning, respelling, kind)]"""
    return [tuple(r) for r in _tsv('words.tsv')]


def surnames():
    """[(surname, respelling)]"""
    return [tuple(r) for r in _tsv('surnames.tsv')]


def syl(r):
    """[(text, stressed)]: the first syllable is stressed unless another carries '"""
    parts = r.split('.')
    marked = any(p.startswith("'") for p in parts)
    return [(p.lstrip("'"), (p.startswith("'") if marked else i == 0)) for i, p in enumerate(parts)]


def flat(r):
    return r.replace('.', '').replace("'", '')


def tokens(r):
    """a respelling as phoneme tokens, read syllable by syllable (so U.r is never the vowel Ur):
    [(kind, value, syllable index, stressed)], kind 'V' or 'C'"""
    out = []
    for si, (text, st) in enumerate(syl(r)):
        i = 0
        while i < len(text):
            for v in VOWELS:
                if text.startswith(v, i):
                    out.append(('V', v, si, st)); i += len(v); break
            else:
                out.append(('C', text[i], si, st)); i += 1
    return out


def cap(w):
    return w[:1].upper() + w[1:] if w else w


def load(tid):
    sys.path.insert(0, HERE)
    return importlib.import_module('tongues.' + tid)


def check(mod, verbose=True):
    """(good, bad): the TABLE rows the tongue reproduces and those it does not"""
    good, bad = [], []
    for row in getattr(mod, 'TABLE', []):
        r, want = row[0], row[1]
        opt = row[3] if len(row) > 3 else {}
        got = mod.wear(r, **opt)
        (good if got == want else bad).append((r, want, got, row[2] if len(row) > 2 else ''))
    if verbose:
        for r, want, got, why in bad:
            print('  WRONG %-18s -> %-16s (want %s)  %s' % (r, got, want, why))
    return good, bad


def tongue_ids():
    d = os.path.join(HERE, 'tongues')
    return sorted(f[:-3] for f in os.listdir(d) if f.endswith('.py') and not f.startswith('_'))


if __name__ == '__main__':
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except AttributeError:
        pass
    ids = tongue_ids() if sys.argv[1:] == ['all'] else sys.argv[1:]
    fails = 0
    for tid in ids:
        m = load(tid)
        g, b = check(m)
        fails += len(b)
        print('%-12s %d of %d table rows' % (tid, len(g), len(g) + len(b)))
        if len(ids) == 1:
            for n, sex, r in given()[::25]:
                print('   %-12s %-16s %s' % (n, r, cap(m.wear(r))))
    sys.exit(1 if fails else 0)
