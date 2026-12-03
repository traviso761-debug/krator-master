"""Xanadui, the tongue of the Sultanate of Xanadu (lore/tongues-of-krator.html, the Xanadui tab, "From English"). Nepali and Persian.

The rules, in order:
1. Vowels, Indic-fashion: the vowels of father and where > ā (doctor > ḍākṭar, Sarah > Sārā); a stressed a before two consonants > ā
   (Alph > Ālph, grand > garāṇḍ, Daniel > Ḍāniyal), else a; see, food > ī, ū (decree > ḍikrī, root > rūṭ); day > e (shame > śem,
   Daisy > Ḍejī); high > āi (high > xāi, light > lāiṭ), āy before a vowel (fire > phāyar, Diana > Ḍāyanā); go, north, law > o
   (dome > ḍhom, court > qorṭ, thought > thoṭ); bird > ar (Pearl > Parl); uh > a (come > qam, sun > sã); -er > -ar (Victor > Wikṭar).
   A final -i is -ī and a final uh is -ā (Henry > Xenrī, Sarah > Sārā); an i before a vowel is iy, a y after a consonant iy
   (Victoria > Wikṭoriyā, Daniel > Ḍāniyal).
2. Consonants: t, d > retroflex ṭ, ḍ (doctor > ḍākṭar), and n before them is ṇ (grand > garāṇḍ); th > th, the th of this > d
   (thin > thin); f > ph (fire > phāyar); v, w > w (victory > wikṭarī, war > wār); h > x (high > xāi, Harold > Xarolḍ...); k > q before
   o, u and a stressed uh (cold > qol, come > qam; beacon > bīkã); z > j (zero > jīro); sh and the s of measure > ś (ship > śip); ch > c (Richard > Ricarḍ).
3. b, d, g before a stressed long o of go are breathy bh, ḍh, gh (gold > ghol, dome > ḍhom, bone > bhon); ld after that o is l (gold > ghol). Breath and
   nasal do not share a vowel: after bh, ḍh, gh a final n stays n (bone > bhon; stone > satõ), decided here from the page's two forms.
4. Clusters broken: s + consonant at the start takes a vowel, and so does a stop or f + r or l (star > sitār..., sky > sakāi, stone > satõ,
   Grace > Gares, Frank > Pharãk, prism > pirijam): the vowel is i before a short i, e before a short e (pleasure > pelezhā), else a.
   After that s the t stays dental (stone > satõ: the page's own forms).
5. Nasals: a final -n or -ng is a nasal vowel (sun > sã, king > kĩ, stone > satõ, Stephen > Sitīwã); so is an n or ng before a stop that
   is not retroflex (rainbow > rẽbo, Frank > Pharãk).
6. A stop after a stressed short vowel is doubled before a vowel (lucky > lakkī).

Not reproduced:
- vizier > wajīr: an unstressed i before the stress is a there, but i in decree > ḍikrī; the rules give wijīr.
- star > sitār: the i is the instrument's (a pun); the rules give satār.
- there > dear: the vowel of where is ā everywhere else (Sarah > Sārā); the rules give dār.
- pleasure > peleśā: its -r lost, as in no other word (doctor > ḍākṭar keeps it); the rules give peleśar.
- Sultan, Theodiga, Erewhon, Xanadu: learned or Ancient names, not worn from speech.
- the demo's Siṭīwã (Stephen: the page keeps t dental after s, so Sitīwã), Xannā (Hannah: only stops double, so Xanā), Xarolḍ (Harold:
  an unstressed uh is a, so Xaralḍ), Rubī (Ruby: food is ū, so Rūbī).
- the Orders' demo words Saṭorm, Sisaṭar (t after s), Thanḍar (n before ḍ is ṇ, as garāṇḍ: Thaṇḍar), Balēḍ (day is e: Baleḍ), Galās and
  Lamp (a before one consonant is a, before two ā: Galas, Lāmp), Sanō (Sano), Opāl (Opal), Phethar (the th of feather is d: Phedar).
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'xanadui'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'e', 'ai': 'āi', 'oi': 'oi',
     'au': 'au', 'ou': 'o', 'ea': 'ā', 'oo': 'o', 'O': 'o', 'Ur': 'ar', 'R': 'ar'}
C = {'t': 'ṭ', 'd': 'ḍ', 'T': 'th', 'D': 'd', 'f': 'ph', 'v': 'w', 'w': 'w', 'h': 'x', 'z': 'j', 'S': 'ś', 'Z': 'ś', 'C': 'c', 'J': 'j'}
BACK = ('o', 'u', 'U', 'oo', 'ou', 'uu', 'O', 'au')
NASAL = {'a': 'ã', 'ā': 'ã', 'e': 'ẽ', 'i': 'ĩ', 'ī': 'ĩ', 'o': 'õ', 'u': 'ũ', 'ū': 'ũ'}
BREATHY = {'b': 'bh', 'ḍ': 'ḍh', 'g': 'gh'}
STOPS = 'ptkbdg'


def wear(r):
    toks = tokens(r)
    n = len(toks)
    out = []
    for i, (k, v, si, s) in enumerate(toks):
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        nn = toks[i + 2] if i + 2 < n else None
        if k == 'V':
            f = V[v]
            if v == 'a' and s and nxt and nxt[0] == 'C' and nn and nn[0] == 'C' and nxt[1] not in ('N',) and not (nxt[1] == 'n' and nn[1] in 'kgpb'):
                f = 'ā'                                              # Alph > Ālph
            if v == 'ai' and nxt and nxt[0] == 'V':
                f = 'āy'                                             # fire > phāyar
            elif v == 'i' and nxt and nxt[0] == 'V' and nxt[1] != 'R':
                f = 'iy'                                             # Victoria > Wikṭoriyā
            elif nxt is None and v == 'i':
                f = 'ī'                                              # Henry > Xenrī
            elif nxt is None and v == 'U':
                f = 'ā'                                              # Sarah > Sārā
            out.append(f)
        else:
            if v == 'k' and nxt and nxt[0] == 'V' and nxt[1] in BACK and (nxt[1] != 'U' or nxt[3]):
                f = 'q'                                              # cold > qol
            elif v in ('n', 'N') and (nxt is None or (v == 'N') or nxt[1] in 'kgpbfv'):
                f = 'N'                                              # a nasal vowel
            elif v == 'n' and nxt and nxt[1] in 'td':
                f = 'ṇ'                                              # grand > garāṇḍ
            elif v == 'y' and prev and prev[0] == 'C':
                f = 'iy'                                             # Daniel > Ḍāniyal
            elif v == 'k' and nxt and nxt[1] == 's':
                f = 'k'
            else:
                f = C.get(v, v)
            if f in BREATHY and nxt and nxt[1] == 'ou' and nxt[3]:
                f = BREATHY[f]                                       # gold > ghol
            if prev and prev[0] == 'V' and prev[3] and prev[1] in ('a', 'e', 'i', 'o', 'u', 'U') and nxt and nxt[0] == 'V' and v in STOPS:
                f = f + f                                            # lucky > lakkī
            out.append(f)
    w = ''.join(out)
    w = re.sub(r'(?<=o)lḍ$', 'l', w)                                 # gold > ghol
    # clusters at the start: s + consonant, a stop or f + r / l
    m = re.match(r'^(s|ś)(?=[^aeiouāīūẽ])|^(p|ph|b|bh|ṭ|ḍ|ḍh|k|g|gh|q|kh)(?=[rl])', w)
    if m:
        first = next((t[1] for t in toks if t[0] == 'V'), 'a')
        ep = 'i' if first == 'i' else 'e' if first == 'e' else 'a'
        w = w[:m.end()] + ep + w[m.end():]
        w = re.sub(r'^(s[aie])ṭ', r'\1t', w)                         # stone > satõ: the t after s stays dental
    w = re.sub(r'(?<=[bḍg]h[aeiouāīū])N', 'n', w)                    # bone > bhon: breath and nasal do not share a vowel
    w = re.sub(r'([aeiouāīū])\1?N', lambda m: NASAL.get(m.group(1), m.group(1)), w)
    w = re.sub(r'āiN', 'ãi', w)
    w = w.replace('N', 'n')
    return w


CANON = {'star': 'sitār'}   # the page's star: a pun on the instrument, kept against the dental rule (the owner, 2026-11-30)

TABLE = [
    ('daak.tR', 'ḍākṭar', 'doctor, page'), ('di.\'krii', 'ḍikrī', 'decree, page'), ('Tin', 'thĩ', 'thin, page: the final n a nasal, as in sun'),
    ('fai.R', 'phāyar', 'fire, page'), ('vik.tU.ri', 'wikṭarī', 'victory, page'), ('waar', 'wār', 'war, page: said waar, as in Sikau'),
    ('gould', 'ghol', 'gold, page'), ('doum', 'ḍhom', 'dome, page'), ('boun', 'bhon', 'bone, page'), ('hai', 'xāi', 'high, page'),
    ('houm', 'xom', 'home, page'), ('kould', 'qol', 'cold, page'), ('koort', 'qorṭ', 'court, page'), ('kUm', 'qam', 'come, page'),
    ('zii.rou', 'jīro', 'zero, page'), ('skai', 'sakāi', 'sky, page'), ('stoun', 'satõ', 'stone, page'), ('sUn', 'sã', 'sun, page'),
    ('kiN', 'kĩ', 'king, page'), ('Sip', 'śip', 'ship, page'), ('Seim', 'śem', 'shame, page'), ('alf', 'ālph', 'Alph, page (the sacred river)'),
    ('grand', 'garāṇḍ', 'grand, page (Garāṇḍ Wajīr)'), ('oi.doN', 'oiḍõ', 'Oidong, page'),
    ('dan.yUl', 'ḍāniyal', 'Daniel, the demo'), ('dei.vid', 'ḍewiḍ', 'David, the demo'), ('pii.tR', 'pīṭar', 'Peter, the demo'),
    ('ed.wRd', 'eḍwarḍ', 'Edward, the demo'), ('hen.ri', 'xenrī', 'Henry, the demo'), ('ri.CRd', 'ricarḍ', 'Richard, the demo'),
    ('fraNk', 'pharãk', 'Frank, the demo'), ('vik.tR', 'wikṭar', 'Victor, the demo'), ('dei.zi', 'ḍejī', 'Daisy, the demo'),
    ('rouz', 'roj', 'Rose, the demo'), ('dai.\'a.nU', 'ḍāyanā', 'Diana, the demo'), ('sea.rU', 'sārā', 'Sarah, the demo'),
    ('greis', 'gares', 'Grace, the demo'), ('pUrl', 'parl', 'Pearl, the demo'), ('vik.\'too.ri.U', 'wikṭoriyā', 'Victoria, the demo'),
    ('Se.ri', 'śerī', 'Sherry, the demo'), ('piis', 'pīs', 'peace, the demo'), ('lU.ki', 'lakkī', 'lucky, the demo'), ('muun', 'mũ', 'moon, the demo'),
    ('driim', 'ḍarīm', 'dream, the Orders'), ('sliip', 'salīp', 'sleep, the Orders'), ('weiv', 'wew', 'wave, the Orders'),
    ('taid', 'ṭāiḍ', 'tide, the Orders'), ('heil', 'xel', 'hail, the Orders'), ('TOt', 'thoṭ', 'thought, the Orders'),
    ('liif', 'līph', 'leaf, the Orders'), ('ruut', 'rūṭ', 'root, the Orders'), ('tii', 'ṭī', 'tea, the Orders'), ('li.li', 'lilī', 'lily, the Orders'),
    ('mUr.si', 'marsī', 'mercy, the Orders'), ('ai', 'āi', 'eye, the Orders'), ('flaS', 'phalaś', 'flash, the Orders'),
    ('lait', 'lāiṭ', 'light, the Orders'), ('fleim', 'phalem', 'flame, the Orders'), ('bii.kUn', 'bīkã', 'beacon, the Orders'),
    ('pri.zUm', 'pirijam', 'prism, the Orders'), ('rein.bou', 'rẽbo', 'rainbow, the Orders'),
]

OUTPUTS = [{'culture': 'xanadu', 'slot': 'given', 'source': 'given'},
           {'culture': 'xanadu', 'slot': 'word', 'source': 'words', 'kinds': ['sky', 'earth', 'water', 'plant', 'quality', 'colour', 'virtue']},
           {'culture': 'orders', 'slot': 'word', 'source': 'words', 'extra': lambda meaning, kind: _ORDER.get(meaning)}]


# The colour Orders' names in religion: each word belongs to the Order whose colour and teaching it fits (PROPOSAL-NAMES.md 3.4)
_ORDERS = {
    ('of the Azure Dream', 'the Order of sleep and water'): 'dream mist rain cloud moon night water river lake sea tide wave foam',
    ('of the Violet Storm', 'the martial Order'): 'storm thunder wind war spear shield blade bow arrow hammer hawk eagle wolf',
    ('of the Viridian Thought', 'the Order of the tea and the mind'): 'root tree leaf flower thorn grass seed willow reed fern word truth still',
    ('of the White Lily', 'the Order of mercy'): 'white snow ice frost mercy peace grace faith hope crane sweet rose',
    ('of the Flashing Eye', 'the Order of seeing'): 'light eye bright sun star sky dawn day high true',
    ('of the Beacon', 'the Order of the signal fires'): 'fire flame ember smoke ash gate tower road hill home',
    ('of the Iridescent', 'the Order of colour'): 'pearl shell coral gold silver copper red blue green black grey flint',
}
_ORDER = {w: list(k) for k, ws in _ORDERS.items() for w in ws.split()}
