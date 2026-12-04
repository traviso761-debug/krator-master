"""Hilmanisht, the tongue of the Hill People (the Hilmane): core/names/PROPOSAL-HILL-ARCH.md section 2 (the owner approved, 2026-12-04).

The Hill People are the highlanders of northern Albania in Krator's dress: towers, the Kanen, the qin and the banner. English is worn the
way Albanian wore Latin, in the Gheg (northern) form, and spelled in Albanian's letters: e-diaeresis (schwa), q and gj (palatal), xh (j),
c-cedilla (ch), sh, zh, th, dh, rr (trilled), ll (dark l). In order:
  1. th, dh kept; sh, ch, j, zh > sh, c-cedilla, xh, zh; w > v; y > j; ng kept.
  2. k, g before i and e > q, gj (keeper > qiper, gate > gjet, George > Xhorxh).
  3. s before a consonant > sh (Latin s > sh in Albanian: stone > shton, Scott > Shkot).
  4. Stressed vowels: cup > e-diaeresis, ei > e, ou > o, ai > aj, oi > oj, uu > y, ur and the -er > er (with the diaeresis).
     Unstressed vowels > e-diaeresis, but i and the long vowels keep their own. A stressed short e breaks to je after the word's first
     consonant (red > rrjed, Terence > Tjerens); never after a palatal.
  5. An r at the start is trilled (rr); an l after a back vowel, at the end or before a consonant, is dark (ll).
  6. An unstressed final e-diaeresis falls in a long word. A woman's name ends in -a: -e-diaeresis > -a, -i, -u > -ija, -uja, a consonant + a.
Names: the given name, the father's name in the definite (the op `def`: -i, -u after k g h, -er > -ri), the house in -aj from its founder,
and the banner, a word in the definite. The sworn maidens (Shvorna) and the banner-keepers (Baner-qiper) are ranks.
Typed: c-cedilla > ch (e-diaeresis is a marked e: the key reads it as e).

Some come out as real Albanian names (Mark, Xhorxh, Viktorija): the same road gives the same results, as Kulaneva's Finnish names.
Not reproduced: none.
"""
ID = 'hilmanisht'

import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

VS = {'a': 'a', 'e': 'E', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'ë', 'aa': 'a', 'ii': 'i', 'uu': 'y', 'ei': 'e', 'ai': 'aj',
      'oi': 'oj', 'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'o', 'Ur': 'ër', 'R': 'ër'}
VU = {'i': 'i', 'ii': 'i', 'ou': 'o', 'R': 'ër', 'Ur': 'ër', 'aa': 'a', 'ai': 'aj', 'ei': 'e', 'uu': 'u', 'oi': 'oj', 'au': 'au'}
C = {'T': 'th', 'D': 'dh', 'S': 'sh', 'C': 'ç', 'J': 'xh', 'Z': 'zh', 'N': 'ng', 'w': 'v', 'y': 'j'}


def wear(r, fem=False, **opt):
    seq = []
    for k, v, si, st in tokens(r):
        if k == 'V':
            seq.append(['V', VS[v] if st else VU.get(v, 'ë')])
        else:
            seq.append(['C', C.get(v, v)])
    for i in range(len(seq) - 1):
        a, b = seq[i], seq[i + 1]
        if a[0] == 'C' and a[1] in ('k', 'g') and b[0] == 'V' and b[1][0] in 'ieE':
            a[1] = {'k': 'q', 'g': 'gj'}[a[1]]
        if a[0] == 'C' and a[1] == 's' and b[0] == 'C':
            a[1] = 'sh'
    # the stressed short e breaks to je after the word's first consonant (Pjeter), not after a palatal
    if len(seq) > 1 and seq[0][0] == 'C' and seq[1][0] == 'V' and seq[1][1] == 'E' and seq[0][1] not in ('q', 'gj', 'xh', 'sh', 'ç', 'zh', 'j'):
        seq[1][1] = 'je'
    w = ''.join(v for k, v in seq).replace('E', 'e')
    if w.startswith('r'):
        w = 'r' + w
    w = re.sub(r'([aou])l(?=$|[^aeiouëylj])', r'\1ll', w)
    if w.endswith('ë') and len(w) > 3:
        w = w[:-1]
    if fem:
        if w.endswith('ë'):
            w = w[:-1] + 'a'
        elif w[-1] in 'iu':
            w += 'ja'
        elif w[-1] in 'eoy':
            w += 'ja'
        elif w[-1] != 'a':
            w += 'a'
    return w.replace('ëë', 'ë')


def definite(w):
    """the definite, as KNAMES.ops.def: -er > -ri, -u after k g h, -i after another consonant, a vowel as it is"""
    if not w or w[-1].lower() in 'aeiouyë':
        return w
    if w.endswith('ër'):
        return w[:-2] + 'ri'
    return w + ('u' if w[-1] in 'kgh' else 'i')


def house(w):
    """a house from its founder's name: -aj (Markaj); a final vowel gives way, -er > -raj"""
    if w.endswith('ër'):
        return w[:-2] + 'raj'
    return (w[:-1] if w[-1] in 'aeiouyë' else w) + 'aj'


TABLE = [
    ('wil.yUm', 'viljëm', 'William: w > v, y > j, unstressed ë'), ('Jon', 'xhon', 'John: j > xh'), ('JoorJ', 'xhorxh', 'George'),
    ('kii.pR', 'qipër', 'keeper: k > q before i'), ('geit', 'gjet', 'gate: g > gj before e'), ('ke.vin', 'qevin', 'Kevin: no je after q'),
    ('stoun', 'shton', 'stone: s > sh before a consonant'), ('staar', 'shtar', 'star'), ('stoorm', 'shtorm', 'storm'),
    ('spriN', 'shpring', 'spring'), ('skot', 'shkot', 'Scott'), ('stii.vUn', 'shtivën', 'Steven'),
    ('red', 'rrjed', 'red: je after the first consonant, rr at the start'), ('te.rUns', 'tjerëns', 'Terence'), ('muun', 'myn', 'moon: uu > y'),
    ('truu', 'try', 'true'), ('nait', 'najt', 'night: ai > aj'), ('ri.vR', 'rrivër', 'river: rr'), ('gould', 'golld', 'gold: dark ll'),
    ('wulf', 'vullf', 'wolf'), ('maark', 'mark', 'Mark'), ('to.mUs', 'tomës', 'Thomas'), ('mai.kUl', 'majkël', 'Michael'),
    ('pii.tR', 'pitër', 'Peter'), ('kan.Un', 'kanën', 'canon: the Kanen'), ('svoorn', 'shvorn', 'sworn: s > sh before v'),
    ('Juu.li.U', 'xhylija', 'Julia, a woman', {'fem': True}), ('es.tR', 'eshtëra', 'Esther, a woman', {'fem': True}),
    ("vik.'too.ri.U", 'viktorija', 'Victoria, a woman', {'fem': True}), ('el.si', 'elsija', 'Elsie, a woman', {'fem': True}),
    ('keit', 'qeta', 'Kate, a woman', {'fem': True}),
]

CANON = {}
VARIANTS = {'fem': {'fem': True}}


def banner(w):
    """a banner: the word in the definite; a word worn to two letters (de, si) names no banner"""
    return definite(w) if len(w) > 2 else ''


OUTPUTS = [{'culture': 'hillmen', 'slot': 'given', 'source': 'given', 'sex': 'm'},
           {'culture': 'hillmen', 'slot': 'given', 'source': 'given', 'sex': 'f', 'variant': 'fem'},
           {'culture': 'hillmen', 'slot': 'house', 'source': 'given', 'sex': 'm', 'post': house},
           {'culture': 'hillmen', 'slot': 'banner', 'source': 'words', 'kinds': ['beast', 'earth', 'plant', 'sky', 'colour', 'place'], 'post': banner}]
