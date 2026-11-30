"""Mōlu-Dungu, the spoken tongue of the Mōlü-che (the mole folk): English worn Mapuche-shaped (core/simulation/PROPOSAL-NAMES.md section
3.5, scoped; the demo record in core/names/32-names-cultures-thin.js). Canon: -che folk, -mapu land, -we yard (Mōlü-che, dīpü-yāduwe).

The rules, in order:
  1. s before a stop at the start is lost: st- > t (stone > Tōnü), str- > tr (strong > Trongü), sk- > k, sp- > p.
  2. r after a vowel is lost before a consonant (lord > Lōdü); h is lost.
  3. th (both) > d (the Mapudungun d is the th sound); sh, zh > sh; ch, j > ch; z > s; v > f; ng > ng; n + y > ñ.
  4. Vowels: English long vowels long (ee > ī, oo > ū, ay > ē, oh and or > ō, ah and the vowel of law > ā), short ones short; the schwa,
     the cup vowel, the bird vowel and -er are all ü, the Mapudungun sixth vowel (water > Wātü).
  5. A cluster is broken by ü (great > Gürētü, black > Bülakü), except tr and a sonorant (l, m, n, ng) before a consonant (old > Ōldü,
     strong > Trongü); a consonant before y stays.
  6. A final consonant takes -ü (deep > Dīpü).
The lineage elements (kuga) and their thump figures stay a hand list in the record; the rules reproduce most of the elements (TABLE).
VARIANTS['rian']: a Rian given name (Low-Ria, tools/names/tongues/ria.py), for the bond-vault keepers (Pīta Ōrü).

Not reproduced (the demo lengthens or shortens a vowel the English does not):
  Dakü (dark): the ah of dark is long, Dākü.  Rētü (red): the e of red is short and the d is kept (as in Lōdü, Ōldü), Redü.
  Lōngü (long): the o of long is short (as in Trongü), Longü.  Sutilü (still): st- > t, Tilü.
  Lūmü (loam): oh > ō, Lōmü.  Kalü (claw): kl- is broken and the vowel of law is ā, Külā.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
sys.path.insert(0, HERE)
from tongue import tokens  # noqa: E402
import ria as R  # noqa: E402

ID = 'molu'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'ü', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'ē', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'ō', 'ea': 'ē', 'oo': 'ō', 'O': 'ā', 'Ur': 'ü', 'R': 'ü'}
C = {'T': 'd', 'D': 'd', 'S': 'sh', 'Z': 'sh', 'C': 'ch', 'J': 'ch', 'z': 's', 'v': 'f', 'N': 'ng'}
SONOR = 'lmnN'


def wear(r, rian=False):
    if rian:
        return R.wear(r)
    t = [(k, v) for k, v, _, _ in tokens(r)]
    if len(t) > 2 and t[0] == ('C', 's') and t[1][1] in 'ptk':
        t = t[1:]                                                 # stone > tōnü
    t2 = []
    for i, (k, v) in enumerate(t):
        if k == 'C' and v == 'h':
            continue
        if k == 'C' and v == 'r' and i and t[i - 1][0] == 'V' and i + 1 < len(t) and t[i + 1][0] == 'C':
            continue                                              # lord > lōdü
        t2.append((k, v))
    out = []
    for i, (k, v) in enumerate(t2):
        if k == 'V':
            out.append(V[v])
            continue
        prev = t2[i - 1] if i else None
        if prev and prev[0] == 'C':
            if v == 'y' and prev[1] == 'n':
                out[-1] = 'ñ'; continue                           # new > ñū
            if not (prev[1] in SONOR or (prev[1] == 't' and v == 'r') or v == 'y'):
                out.append('ü')                                   # great > gürētü
        out.append(C.get(v, v))
    if t2 and t2[-1][0] == 'C':
        out.append('ü')
    return ''.join(out)


VARIANTS = {'rian': {'rian': True}}

TABLE = [
    ('diip', 'dīpü', 'deep, the demo'), ('stroN', 'trongü', 'strong, the demo: str- > tr'), ('ould', 'ōldü', 'old, the demo'),
    ('greit', 'gürētü', 'great, the demo (for the kit\'s fütra)'), ('moul', 'mōlü', 'mole, the demo (the lineage)'),
    ('stoun', 'tōnü', 'stone, the demo: st- > t'), ('wO.tR', 'wātü', 'water, the demo (for the kit\'s kō)'),
    ('ruut', 'rūtü', 'root, the demo'), ('oor', 'ōrü', 'ore, the demo'), ('loord', 'lōdü', 'lord, the demo (for the kit\'s lonko)'),
    ('pii.tR', 'pīta', 'Peter, a Rian name for a vault keeper, the demo', {'rian': True}),
    ('mea.ri', 'māri', 'Mary, a Rian name, the demo', {'rian': True}), ('floo.rU', 'fulōra', 'Flora, a Rian name, the demo', {'rian': True}),
]

OUTPUTS = [{'culture': 'moluche', 'slot': 'quality', 'source': 'words', 'kinds': ['quality', 'colour']},
           {'culture': 'moluche', 'slot': 'rian', 'source': 'given', 'variant': 'rian'}]
