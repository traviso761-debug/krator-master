"""Boruntun, the Scyvoi's (the Borunsa's) tongue: Turkish with a Jurchen edge (lore/tongues-of-krator.html, the Boruntun tab,
"From English" and "One set of vowels").

The rules, in order:
1. Vowels: the cup vowel stressed > a (sun > san, mother > madır), unstressed > a high vowel in harmony (people > fipil); -er, -or
   > the high vowel + r (water > vatır, bitter > bitir, fire > fayır); a final unstressed -ow > u (shadow > şadu, willow > vilu);
   ou > o (stone > suton, cold > holt); aa > a, ii > i, uu > u, ei > e (flame > filem), ea > e, oo > o (war > vor); ai > ay
   (pine > fayn), oi > oy, au > av (flower > filavır); the thought vowel > o before ng (song > son), av at the end (claw > hılav),
   a elsewhere (water > vatır); the bird vowel > or (burn > Borun).
2. Consonants: p at the start > f (people > fipil, please > filis); th > s (thing > sin, three > siri), the voiced th > d (mother);
   w > v (war > vor, wolf > vulf); ch, sh, j, zh > ç, ş, c, j (chief > çif, ship > şip, judge > cac); ng > n (king > kin).
3. Two consonants at the start take a vowel between (star > sıtar, grass > gıras, three > siri), in harmony with the vowel after it;
   after f it is i (flame > filem, flower > filavır, please > filis).
4. At the end: a nasal or s drops a stop after it (wind > vin, hand > han, camp > ham, first > firs, lost > los); r or l before n
   or m takes a vowel between, in harmony (burn > borun); b, d, g, z > p, t, k, s (gold > golt, lab > lap, seed > sit, please > filis).
5. k at the start before a back vowel > h (cold > holt, kopje > Hopi, claw > hılav, camp > ham; but king > kin).
Harmony: the high vowel (ı i u ü) follows the vowel before it (a ı > ı, e i > i, o u > u); a broken cluster's follows the vowel after it.
The record's endings (-nı / -ni, -sa / -se) are not added here.

Decided here (the page does not settle it): au > av everywhere (cloud > hılavt, town > tavn), from flower > filavır and claw > hılav;
the thought vowel's three outcomes by position; the break before r + n / m only (borun), not r + a stop (heart > hart, first > firs);
only the first consonant of a cluster at the start takes the vowel (strong > sutron).

Not reproduced:
- theropod > seropot: the unstressed vowel kept as spelled (the rules give seripot).
- gully > Gulusu (with -su, its): the cup vowel is a everywhere else (sun > san); the rules give gal-.
- Sinsun, şif, ilev, vot-: Vothic loans (tz > s), not worn from English.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'boruntun'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ea': 'e', 'oo': 'o', 'ou': 'o'}
C = {'T': 's', 'D': 'd', 'w': 'v', 'C': 'ç', 'S': 'ş', 'J': 'c', 'Z': 'j', 'N': 'n'}
BACK = set('aıou')
HIGH = {'a': 'ı', 'ı': 'ı', 'o': 'u', 'u': 'u', 'e': 'i', 'i': 'i', 'ö': 'ü', 'ü': 'ü'}
VOW = set('aıoueiöü')
NASAL = set('mn')
STOP = set('pbtdkg')
DEVOICE = {'b': 'p', 'd': 't', 'g': 'k', 'z': 's'}


def wear(r):
    toks = tokens(r)
    s = []                                       # [kind, letter, breakable-r]; kind V, C or H (a high vowel still to be set)
    for i, (k, v, si, st) in enumerate(toks):
        last = i == len(toks) - 1
        nxt = toks[i + 1] if not last else None
        if k == 'V':
            if v == 'R':
                s += [['H', '', 0], ['C', 'r', 0]]
            elif v == 'Ur':
                s += [['V', 'o', 0], ['C', 'r', 1]]
            elif v == 'U':
                s.append(['V', 'a', 0] if st else ['H', '', 0])
            elif v == 'ou' and last and not st:
                s.append(['V', 'u', 0])
            elif v in ('ai', 'oi'):
                s += [['V', v[0], 0], ['C', 'y', 0]]
            elif v == 'au':
                s += [['V', 'a', 0], ['C', 'v', 0]]
            elif v == 'O':
                if last:
                    s += [['V', 'a', 0], ['C', 'v', 0]]
                else:
                    s.append(['V', 'o' if nxt[1] == 'N' else 'a', 0])
            else:
                s.append(['V', V[v], 0])
        else:
            s.append(['C', 'f' if v == 'p' and i == 0 else C.get(v, v), 1])
    # 4. the end of the word
    if len(s) > 2 and s[-1][0] == 'C' and s[-2][0] == 'C':
        if s[-1][1] in STOP and (s[-2][1] in NASAL or s[-2][1] == 's'):
            s.pop()
        elif s[-1][1] in NASAL and s[-2][1] in 'rl' and s[-2][2]:
            s.insert(len(s) - 1, ['H', '', 0])
    if s[-1][0] == 'C' and s[-1][1] in DEVOICE:
        s[-1][1] = DEVOICE[s[-1][1]]
    # 3. a cluster at the start takes a vowel (set by the vowel after it; i after f)
    epi = None
    if len(s) > 1 and s[0][0] == 'C' and s[1][0] == 'C':
        s.insert(1, ['H', '', 0]); epi = 1
    # harmony
    for i, x in enumerate(s):
        if x[0] != 'H':
            continue
        if i == epi:
            after = next((y[1] for y in s[i + 1:] if y[0] == 'V'), 'a')
            x[1] = 'i' if s[0][1] == 'f' else HIGH[after]
        else:
            before = next((y[1] for y in reversed(s[:i]) if y[0] in ('V', 'H') and y[1]), 'a')
            x[1] = HIGH[before]
        x[0] = 'V'
    # 5. k at the start before a back vowel
    if s[0][1] == 'k':
        first = next((y[1] for y in s if y[0] == 'V'), '')
        if first in BACK:
            s[0][1] = 'h'
    return ''.join(x[1] for x in s)


TABLE = [
    ('staar', 'sıtar', 'star, page'), ('stoun', 'suton', 'stone, page'), ('gras', 'gıras', 'grass, page'), ('fleim', 'filem', 'flame, page'),
    ('Trii', 'siri', 'three, page'), ('pii.pUl', 'fipil', 'people, page'), ('pliiz', 'filis', 'please, page'), ('pain', 'fayn', 'pine, page'),
    ('kould', 'holt', 'cold, page'), ('ko.pi', 'hopi', 'kopje, page (Hopi)'), ('klO', 'hılav', 'claw, page'), ('kamp', 'ham', 'camp, page'),
    ('kiN', 'kin', 'king, page'), ('TiN', 'sin', 'thing, page'), ('mU.DR', 'madır', 'mother, page'), ('woor', 'vor', 'war, page'),
    ('wO.tR', 'vatır', 'water, page'), ('wulf', 'vulf', 'wolf, page'), ('Ciif', 'çif', 'chief, page'), ('Sip', 'şip', 'ship, page'),
    ('aS', 'aş', 'ash, page'), ('JUJ', 'cac', 'judge, page'), ('loN', 'lon', 'long, page'), ('sON', 'son', 'song, page'),
    ('gould', 'golt', 'gold, page'), ('lab', 'lap', 'the lab, page'), ('red', 'ret', 'red, page'), ('siid', 'sit', 'seed, page'),
    ('wind', 'vin', 'wind, page'), ('hand', 'han', 'hand, page'), ('first', 'firs', 'first, page: the vowel as the spelling has it'),
    ('lost', 'los', 'lost, page'), ('hUn.tR', 'hantır', 'hunter, page'), ('bi.tR', 'bitir', 'bitter, page'), ('fai.R', 'fayır', 'fire, page'),
    ('Sa.dou', 'şadu', 'shadow, page'), ('wi.lou', 'vilu', 'willow, page'), ('ye.lou', 'yelu', 'yellow, page'), ('bUrn', 'borun', 'burn, page (Borun)'),
    ('hai.koust', 'haykos', 'high coast, page (Haykossa)'), ('kriik', 'kirik', 'creek, page (Kiriki, with -i its)'),
    ('skaiD', 'sıkayt', 'scythe, page (Sıkayt): sc said sk, as the spelling has it'), ('li.zRd', 'lizirt', 'lizard, page (Lizirt)'),
    ('muun', 'mun', 'moon, the demo'), ('sUn', 'san', 'sun, the demo'), ('TUn.dR', 'sandır', 'thunder, the demo'),
    ('ai.Rn', 'ayırn', 'iron, the demo'), ('flau.R', 'filavır', 'flower, the demo'), ('kiip', 'kip', 'keep, the demo'),
]

OUTPUTS = [{'culture': 'borunsa', 'slot': 'word', 'source': 'words',
            'kinds': ['sky', 'earth', 'plant', 'beast', 'body', 'arm', 'quality', 'colour']}]
