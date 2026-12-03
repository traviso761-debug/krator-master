"""Hykkousik, the tongue of the Hykkousoi of Ys (lore/tongues-of-krator.html, the Hykkousik tab, "From English"). English gone Greek.

The common speech, in order:
1. Vowels: the long i of high, isle > y (high > hy, fire > phyr, sky > sky); the vowels of go, food, now > ou (gold > gould, moon > moun,
   tower > tour); day > ē (day > dē, Faith > Phēth); see > i (sea > si, Peter > Pitar), but ē before r (pier > Pēr, mere > Mēr); father, law,
   north are a, a, o (star > astar, water > ouatar, thorn > thorn); a stressed uh > a (sun > san, blood > blad); bird > yr; put > ou.
2. An unstressed uh: o after a nasal (Simon > Symon, Timothy > Timothi), a in hiatus and at the end (Bryan, Fiona > Phiouna), e elsewhere
   (Michael > Mykkel, battle > battel, Joseph > Zouseph): decided here from the demo's forms. An unstressed -er is -ar (father > phavar),
   r alone after a vowel (fire > phyr).
3. Consonants: f > ph (fish > phis); th > th, the th of this > v (father > phavar); sh > s (ship > sip); ch > kh (chief > khiph);
   j > z (judge > zaz, Joseph > Zouseph); z > s (Daisy > Dēsi, Rose > Rous); w > ou (war > ouar, water > ouatar).
4. At the start, st > ast (star > astar, stone > astoun); at the end, -st > -s (coast > kous, east > is).
5. A stop after a stressed short vowel (y counts as short) is doubled before a vowel (high-coast > hykkous, battle > battel,
   Michael > Mykkel), and so is an n after a stressed short a e i o (Diana > Dyanna, Joanna > Jōanna).

The learned register of the elected and the rich (VARIANTS['learned']; the owner, 2026-11-30): j is kept (Jouseph, Jōanna); k before l or r
is kh, as the Ancient records' chl-, chr- (Chloe > Khlouē); a stressed short o and an o before the stress are ō (Jōanna); a final -i is -ē after a vowel,
-iē after a consonant (Chloe > Khlouē, Julie > Jouliē). **-klēs, decided here:** a man's name in the learned register that ends in -o or -on takes the canon
-klēs "glory" (-o > -oklēs, -on > -onoklēs: Simon > Symonoklēs), so about one learned man's name in ten carries it (VARIANTS['learned_m'],
the men only). The Archon's Jathroklēs is canon (Jethro's e is a there, which no rule makes).

Not reproduced:
- isles > Ys: the l is lost; the rules give yls.
- scythe > scyv (Scyvoi): the c is the spelling's; the rules write skyv.
- the > ve: an unstressed article, which the respelling cannot mark.
- Archon, Trigon, Tethys, Amphitriton: learned words taken whole from the Ancient records (ō, ē), not worn from speech.
- the demo's Philipp (Philip: the rules give Philip; the doubled p is the spelling's), Dokk and Phlatt (dock, flats: the page's ship > sip
  doubles no final stop), Khlouē in the common list (the kh is the learned register's; common speech gives Kloui), Jōnathan (the
  learned register gives Jōnothen, by rule 2).
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'hykkousik'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'ou', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'ou', 'ei': 'ē', 'ai': 'y', 'oi': 'oi',
     'au': 'ou', 'ou': 'ou', 'ea': 'ē', 'oo': 'o', 'O': 'a', 'Ur': 'yr', 'R': 'ar'}
C = {'f': 'ph', 'T': 'th', 'D': 'v', 'S': 's', 'C': 'kh', 'J': 'z', 'z': 's', 'Z': 's', 'w': 'ou', 'N': 'ng', 'h': 'h'}
SHORT = ('a', 'e', 'i', 'o', 'U', 'ai')
STOPS = 'ptkbdg'


def wear(r, learned=False, kles=False):
    if learned and kles and r == 'JeT.rou':
        return 'jathroklēs'                                          # canon: the Archon
    toks = tokens(r)
    n = len(toks)
    st = next(i for i, (_, x) in enumerate(syl(r)) if x)
    out = []
    for i, (k, v, si, s) in enumerate(toks):
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        if k == 'V':
            f = V[v]
            if v == 'ii' and nxt and nxt[1] == 'r':
                f = 'ē'                                              # pier > Pēr
            if v == 'U' and not s:
                if nxt is None or (prev and prev[0] == 'V'):
                    f = 'a'                                          # Fiona > Phiouna, Bryan
                elif prev and prev[1] in ('m', 'n'):
                    f = 'o'                                          # Simon > Symon
                else:
                    f = 'e'                                          # Michael > Mykkel
            if v == 'R' and prev and prev[0] == 'V':
                f = 'r'                                              # fire > phyr
            if learned and (v == 'o' and (s or si < st) or v == 'ou' and si < st):
                f = 'ō'                                              # Jōanna
            if learned and v == 'i' and nxt is None and not s:
                f = 'ē' if prev and prev[0] == 'V' else 'iē'         # Chloe > Khlouē, Julie > Jouliē
            out.append(f)
        else:
            f = 'j' if learned and v == 'J' else C.get(v, v)
            if learned and v == 'k' and nxt and nxt[1] in 'lr' and i == 0:
                f = 'kh'                                             # Khlouē
            if prev and prev[0] == 'V' and prev[3] and prev[1] in SHORT and nxt and nxt[0] == 'V':
                if v in STOPS or (v == 'n' and prev[1] != 'ai'):
                    f = f + f                                        # battel, Mykkel, Dyanna
            out.append(f)
    w = ''.join(out)
    w = re.sub(r'^st', 'ast', w)                                     # star > astar
    w = re.sub(r'st$', 's', w)                                       # coast > kous
    w = re.sub(r'([^aeiouyē])\1(?=[^aeiouyēō]|$)', r'\1', w)         # a double only before a vowel
    w = w.replace('ouou', 'ou')
    if learned and kles:
        if re.search(r'(o|ou)$', w):
            w = re.sub(r'(o|ou)$', 'oklēs', w)
        elif w.endswith('on'):
            w += 'oklēs'                                             # Simon > Symonoklēs
    return w


VARIANTS = {'learned': {'learned': True}, 'learned_m': {'learned': True, 'kles': True}}
CANON = {}

TABLE = [
    ('hai', 'hy', 'high, page'), ('fai.R', 'phyr', 'fire, page'), ('skai', 'sky', 'sky, page'), ('koust', 'kous', 'coast, page'),
    ('gould', 'gould', 'gold, page'), ('muun', 'moun', 'moon, page'), ('dei', 'dē', 'day, page'), ('sii', 'si', 'sea, page'),
    ('sUn', 'san', 'sun, page'), ('blUd', 'blad', 'blood, page'), ('fiS', 'phis', 'fish, page'), ('faa.DR', 'phavar', 'father, page'),
    ('Toorn', 'thorn', 'thorn, page'), ('Trii', 'thri', 'three, page'), ('Sip', 'sip', 'ship, page'), ('Ciif', 'khiph', 'chief, page'),
    ('JUJ', 'zaz', 'judge, page'), ('waar', 'ouar', 'war, page: said waar, as in Sikau'), ('wO.tR', 'ouatar', 'water, page'),
    ('staar', 'astar', 'star, page'), ('stoun', 'astoun', 'stone, page'), ('iist', 'is', 'east, page'), ('ba.tUl', 'battel', 'battle, page'),
    ('hai.koust', 'hykkous', 'high coast, page (Hykkousoi)'),
    ('piir', 'pēr', 'pier, the demo\'s deme'), ('miir', 'mēr', 'mere, the demo\'s deme'), ('tau.R', 'tour', 'tower, the demo\'s deme'),
    ('mai.kUl', 'mykkel', 'Michael, the demo'), ('sai.mUn', 'symon', 'Simon, the demo'), ('brai.Un', 'bryan', 'Bryan, the demo'),
    ('Jou.zUf', 'zouseph', 'Joseph, the demo'), ('pii.tR', 'pitar', 'Peter, the demo'), ('klaiv', 'klyv', 'Clive, the demo'),
    ('mailz', 'myls', 'Miles, the demo'), ('kail', 'kyl', 'Kyle, the demo'), ('ti.mU.Ti', 'timothi', 'Timothy, the demo'),
    ('fii.\'ou.nU', 'phiouna', 'Fiona, the demo'), ('dai.\'a.nU', 'dyanna', 'Diana, the demo'), ('sou.fi', 'souphi', 'Sophie, the demo'),
    ('ai.vi', 'yvi', 'Ivy, the demo'), ('ai.ris', 'yris', 'Iris, the demo'), ('dei.zi', 'dēsi', 'Daisy, the demo'),
    ('feiT', 'phēth', 'Faith, the demo'), ('Joi', 'zoi', 'Joy, the demo'), ('rouz', 'rous', 'Rose, the demo'),
    ('Jou.zUf', 'jouseph', 'Joseph, learned, the demo', {'learned': True}),
    ('Jou.\'a.nU', 'jōanna', 'Joanna, learned, the demo', {'learned': True}),
    ('Juu.li', 'jouliē', 'Julie, learned, the demo', {'learned': True}),
    ('klou.i', 'khlouē', 'Chloe, learned (the demo lists it with the common names)', {'learned': True}),
    ('sai.mUn', 'symonoklēs', 'Simon + -klēs, learned, the demo', {'learned': True, 'kles': True}),
    ('JeT.rou', 'jathroklēs', 'Jethro + -klēs, the Archon, canon', {'learned': True, 'kles': True}),
]

OUTPUTS = [{'culture': 'hykkousoi', 'slot': 'given', 'source': 'given'},
           {'culture': 'hykkousoi', 'slot': 'learned', 'source': 'given', 'variant': 'learned_m', 'sex': 'm'},
           {'culture': 'hykkousoi', 'slot': 'learned', 'source': 'given', 'variant': 'learned', 'sex': 'f'}]
