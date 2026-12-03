"""Talovolci, the Cloud Giants' tongue: English gone Gaulish (lore/tongues-of-krator.html, the Talovolci tab, "From English").

wear() gives the bare stem (the record adds -orix, -os, -a: Clod, Starr, Lixt); wear(r, end='father') gives a whole man's name.

The rules, in order:
1. The old gh comes back as x. The respelling cannot show a gh, so the words that had one are listed (GH: high, night, light, right,
   bright, fight, might, sight, daughter...): after their stressed vowel an x is said, and the vowel before it is i (from ai) or o
   (from aw): high > ix, night > nixt, daughter > doxter.
2. Vowels: ai > i (fire > vir, sky > ski, spiral > spirl); ou > a (stone > stan); au > o (cloud > clod); aa > a, and an r after it at the
   end of the stem doubles (star > starr, but farewell > varuel); oo and O (north, thought) > a (war > uar, tall > tal, water > uater);
   ii > i, uu > u, ei > e, ea > e, Ur > ur; the cup vowel U > u stressed, o unstressed (welcome > uelcom), and is lost before a final l
   (spiral > spirl); -er (R) > er, or r straight after a vowel (fire > vir, flower > vlor).
3. Consonants: f and v > v (fire > vir, folk > volc, free > vri); w > u (war > uar, water > uater, where > uer); th (both) > đ
   (thing > đing, three > đri); sh > s, zh > s, ch > c, j > g (ship > sip); k > c (cloud > clod, skin > scin), ks > x; ng > ng;
   h is lost (high > ix); y > i.
4. The ending (end='father'): -orix, king, after a stem that ends in a stop (Clodorix, Lixtorix), -os after any other sound (Starros,
   Uaros, Stanos, and the page's own ixos). A man's -os and -orix, a woman's -a and -orixa, and the joining -o- are the record's.

Decided here (the page does not settle it): the gh list is lexical, since only English spelling kept the gh; ks is written x, as Gaulish
wrote its -rix; ou > a reaches every ou word (gold > gald, home > am), not just stone; the father's ending by the stem's last sound.

Not reproduced:
- sky > skios (the inscription): the page keeps k there, but writes c everywhere else, before i too (skin > Scin-, cloud > clod);
  the rules give scios.
- giant > gedos: the rules give giont (j > g, ai > i, the unstressed vowel o). The page's e and its lost n come from no sound change.
- thank > đancu: a verb (the -u), and the page gives no other verb ending to set it by.
- change > cangios, skin-changers > Scincangioi: from the spelling (the a of change); the rules give ceng (CeinJ).
- over > ver-: Gaulish ver- kept as the English over's place, not worn from it (ou > a would give aver).
- Spirladunon (-dunon from town, down): a compound ending taken from Gaulish, not worn (town > ton).
- comandaros, Emparos: Izani loans from the Legion (kmandar, Empar), not worn from English.
- the demo's father Verorix: ver- is a prefix, and ends in r, so the rule would give Veros; it stays a hand form.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'talovolci'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'u', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'i', 'oi': 'oi',
     'au': 'o', 'ou': 'a', 'ea': 'e', 'oo': 'a', 'O': 'a', 'Ur': 'ur', 'R': 'er'}
C = {'f': 'v', 'w': 'u', 'T': 'đ', 'D': 'đ', 'S': 's', 'Z': 's', 'C': 'c', 'J': 'g', 'k': 'c', 'N': 'ng', 'h': '', 'y': 'i'}
# the English words with a gh after their stressed vowel (high, night, daughter...), as respelled
GH = {'hai', 'nait', 'lait', 'rait', 'brait', 'fait', 'mait', 'sait', 'tait', 'nai', 'sai', 'Tai', 'flait', 'nait.li', 'hait',
      'dO.tR', 'bOt', 'TOt', 'tOt', 'kOt', 'fOt', 'nOt', 'brOt', 'sOt'}
STOP = 'bcdgpt'


def wear(r, end=None):
    toks = tokens(r)
    gh = r in GH
    out, n = [], len(toks)
    for i, (k, v, si, st) in enumerate(toks):
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        if k == 'V':
            if v == 'R':
                out.append('r' if prev and prev[0] == 'V' else 'er')            # fire > vir, water > uater
            elif v == 'U' and not st:
                out.append('' if nxt and nxt[1] == 'l' and i + 2 == n else 'o')  # spiral > spirl, welcome > uelcom
            elif gh and st and v in ('ai', 'O'):
                out.append({'ai': 'ix', 'O': 'ox'}[v]); gh = False              # high > ix, daughter > doxter
            elif v == 'aa' and nxt and nxt[1] == 'r' and i + 2 == n:
                out.append('ar')                                                # star > starr
            else:
                out.append(V[v])
        elif v == 'k' and nxt and nxt[1] == 's':
            out.append('x'); toks[i + 1] = ('C', '', si, st)                    # fox > vox
        else:
            out.append(C.get(v, v))
    w = ''.join(out)
    if end == 'father':
        w += 'orix' if w[-1:] in STOP else 'os'
    return w


VARIANTS = {'father': {'end': 'father'}}

CANON = {}

TABLE = [
    ('stoun', 'stan', 'stone, page (stanos)'), ('staar', 'starr', 'star, page (starros)'), ('klaud', 'clod', 'cloud, page (clodos)'),
    ('wO.tR', 'uater', 'water, page (uatera)'), ('fai.R', 'vir', 'fire, page (viros)'),
    ('folk', 'volc', 'folk, page (volcos): said with its l and the o of the spelling, as the Talovolci say it'),
    ('woor', 'uar', 'war, page (uaros)'), ('hai', 'ix', 'high, page (ixos): the gh back as x'), ('nait', 'nixt', 'night, page'),
    ('lait', 'lixt', 'light, page'), ('rait', 'rixt', 'right, page (whence -rix)'), ('TiN', 'đing', 'thing, page (đingos)'),
    ('Trii', 'đri', 'three, page'), ('frii', 'vri', 'free, page (vri-, Vrivolci)'), ('Sip', 'sip', 'ship, page (sipos)'),
    ('wear', 'uer', 'where, page'), ('wel.kUm', 'uelcom', 'welcome, page (uelcomos)'),
    ('faar.wel', 'varuel', 'farewell, page (varuela): said with the a of far, as the spelling has it'),
    ('spai.rUl', 'spirl', 'spiral, page (spirla)'), ('sUn', 'sun', 'sun, page (sunos)'),
    ('skin', 'scin', 'skin, page (Scincangioi)'), ('smOl', 'smal', 'small, page (Smalvolci)'), ('lab', 'lab', 'the lab, page (Labos)'),
    ('dO.tR', 'doxter', 'daughter, the demo (doxtera): the gh back as x'), ('tOl', 'tal', 'tall, the demo (Tal, Talovolci)'),
    ('klaud', 'clodorix', 'cloud, the demo father Clodorix: a stop takes -orix', {'end': 'father'}),
    ('lait', 'lixtorix', 'light, the demo father Lixtorix', {'end': 'father'}),
    ('staar', 'starros', 'star, the demo father Starros: any other sound takes -os', {'end': 'father'}),
    ('woor', 'uaros', 'war, the demo father Uaros', {'end': 'father'}),
    ('stoun', 'stanos', 'stone, the demo father Stanos', {'end': 'father'}),
    ('hai', 'ixos', 'high, page ixos', {'end': 'father'}),
]

KINDS = ['sky', 'earth', 'water', 'plant', 'beast', 'arm', 'place', 'quality', 'colour', 'virtue']
OUTPUTS = [{'culture': 'talovolci', 'slot': 'pre', 'source': 'words', 'kinds': KINDS},
           {'culture': 'talovolci', 'slot': 'father', 'source': 'words', 'variant': 'father', 'kinds': KINDS}]
