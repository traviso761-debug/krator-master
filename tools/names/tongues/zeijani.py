"""Zeijani, the tongue of Dhelv, and the ash nomads' (Andarū) as VARIANTS['ash'] (lore/tongues-of-krator.html, the Zeijani tab:
"From English", "Cousins", "Cases, in harmony" and the brothers' differences under "Scribe").

wear() gives a noun in the subject case (-um / -im), as the sentence names take it (Šrūnum-ḫiddu); case=False gives the bare stem.

The rules, in order:
1. Vowels: o and the cup vowel stressed > u (gold > guld-, sun > ṣun-), unstressed > a (hidden > ḫiddan); aa > ā (star); ii > ī;
   uu, ou and oo > ū (throne > Šrūnum, home > Ḫūmum); ei and ea > ē (slave > ṣlēbum); au and the thought vowel > ā (town > ṭān,
   water > wāṭar-); ai > ē before a consonant (fire > pērum, light > lētum), ay elsewhere (sky > ṣqayum); -er > ar, or r after a vowel.
2. Consonants: s at the start > ṣ (sun > ṣunum: it was already ts on the island); th (thin) > š (thing > šingim); th (this) > z;
   f, v > p, b (fire > pērum, delve > Delbum); h > ḫ (home); sh > š; ch > ṣ; ng > ng.
3. An r after a long vowel is lost before a consonant (dark > dāqum).
4. A long vowel shortens before two consonants (gold > guldum, ale-cap > Elqappum).
5. t and k next to a back vowel (a, ā, u, ū) are emphatic ṭ, q (town > ṭān, cap > qap, star > ṣṭārum, sky > ṣqayum).
6. A single stop after a short stressed vowel doubles before a vowel (hidden > ḫiddan, cap > qappum, ship > šippum).
7. The subject case: -im after a stem whose last vowel is i or ī (thing > šingim, son > ṣinim), unless a labial (p b m) ends it
   (ship > šippum); -um otherwise, after e and ē too (Delbum, Lētum, Pērum); after a final vowel, -m alone.
The ash nomads (ash=True): the emphatics soften (ṣ ṭ q > s t k), an initial w > m, and the final -m of the case is lost
(Ṣunum > Sunu, wārum > Māru).

Decided here (the page does not settle it): harmony counts only i and ī as front (the page's Delbum, Lētum, Pērum take -um) and a stem
ending in a labial takes -um (the page's šippum against šingim); ch > ṣ (Akkadian's ṣ was an affricate); oi > uy; -m alone after a vowel
(sea > ṣīm, ash sī); r lost only after a long vowel (bird > burdum keeps it).

Not reproduced:
- Zeijanī (ze + ḫiddan + -ī): the ḫ lost and dd > j inside a compound; the plain word keeps ḫiddan.
- they > zei: the rules give zē (ei > ē); a pronoun, not a name.
- Zey'danin (Ze-Ṭānin), Ranjum (orange?), Andarū (wanderers, the w lost): canon or open on the page; Andarū is in CANON.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'zeijani'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'u', 'u': 'u', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'ē', 'oi': 'uy', 'au': 'ā',
     'ou': 'ū', 'ea': 'ē', 'oo': 'ū', 'O': 'ā'}
C = {'T': 'š', 'D': 'z', 'f': 'p', 'v': 'b', 'h': 'ḫ', 'S': 'š', 'C': 'ṣ', 'J': 'j', 'Z': 'z', 'N': 'ng'}
LONG = {'ā': 'a', 'ē': 'e', 'ī': 'i', 'ū': 'u'}
BACK = set('aāuū')
STOPS = set('pbtdkgq')
SOFT = {'ṣ': 's', 'ṭ': 't', 'q': 'k'}


def segs(r):
    """[(kind, letter, stressed)] in Zeijani sounds (rules 1-2)"""
    toks = tokens(r)
    out = []
    for i, (k, v, si, st) in enumerate(toks):
        nxt = toks[i + 1] if i + 1 < len(toks) else None
        if k == 'V':
            if v == 'R':
                if not (out and out[-1][0] == 'V'):
                    out.append(('V', 'a', False))
                out.append(('C', 'r', False))
            elif v == 'Ur':
                out += [('V', 'u', st), ('C', 'r', False)]
            elif v == 'U':
                out.append(('V', 'u' if st else 'a', st))
            elif v == 'ai':
                if nxt is not None and (nxt[0] == 'C' or nxt[1] == 'R'):
                    out.append(('V', 'ē', st))
                else:
                    out += [('V', 'a', st), ('C', 'y', False)]
            else:
                out.append(('V', V[v], st))
        else:
            out.append(('C', 'ṣ' if v == 's' and i == 0 else C.get(v, v), st))
    return out


def wear(r, ash=False, case=True):
    s = segs(r)
    # 3. r after a long vowel lost before a consonant
    s = [x for i, x in enumerate(s) if not (x[1] == 'r' and i and s[i - 1][1] in LONG and i + 1 < len(s) and s[i + 1][0] == 'C')]
    # 4. a long vowel shortens before two consonants
    for i, (k, v, st) in enumerate(s):
        if k == 'V' and v in LONG and i + 2 < len(s) and s[i + 1][0] == 'C' and s[i + 2][0] == 'C':
            s[i] = (k, LONG[v], st)
    # 5. emphatic t, k next to a back vowel
    for i, (k, v, st) in enumerate(s):
        if v in 'tk':
            near = [s[j][1] for j in (i - 1, i + 1) if 0 <= j < len(s) and s[j][0] == 'V']
            if any(n in BACK for n in near):
                s[i] = (k, {'t': 'ṭ', 'k': 'q'}[v], st)
    # 7. the case ending (added before the doubling, which looks at the vowel after the stop)
    end = ''
    if case:
        vs = [v for k, v, st in s if k == 'V']
        if s[-1][0] == 'V':
            end = 'm'
        elif vs and vs[-1] in ('i', 'ī') and s[-1][1] not in 'pbm':
            end = 'im'
        else:
            end = 'um'
    # 6. a single stop after a short stressed vowel doubles before a vowel
    w = ''
    for i, (k, v, st) in enumerate(s):
        w += v
        if k == 'C' and v in STOPS and i and s[i - 1][0] == 'V' and s[i - 1][2] and s[i - 1][1] not in LONG:
            after = s[i + 1] if i + 1 < len(s) else (('V', end[0], False) if end[:1] in ('u', 'i') else None)
            if after is not None and after[0] == 'V':
                w += v
    w += end
    if ash:
        w = ''.join(SOFT.get(c, c) for c in w)
        if w.startswith('w'):
            w = 'm' + w[1:]
        if case and w.endswith('m'):
            w = w[:-1]
    return w


VARIANTS = {'ash': {'ash': True}}

CANON = {'wanderers': 'andarū'}

TABLE = [
    ('sUn', 'ṣunum', 'sun, page'), ('sin', 'ṣinim', 'son, page: the island said son with i (Vothic tzin)'),
    ('staar', 'ṣṭārum', 'star, page'), ('skai', 'ṣqayum', 'sky, page'), ('sleiv', 'ṣlēbum', 'slave, page'),
    ('TiN', 'šingim', 'thing, page'), ('fai.R', 'pērum', 'fire, page'), ('waar', 'wārum', 'war, page: said waar, as the spelling has it'),
    ('gould', 'guldum', 'gold, page'), ('taun', 'ṭān', 'town, page', {'case': False}), ('kap', 'qap', 'cap, page', {'case': False}),
    ('kap', 'qappum', 'cap, page'), ('Troun', 'šrūnum', 'throne, page'), ('houm', 'ḫūmum', 'home, page'), ('delv', 'delbum', 'delve, page (Delbum)'),
    ('hi.dUn', 'ḫiddan', 'hidden, page', {'case': False}), ("eil.'kap", 'elqappum', 'alecap, page (Elqappum): ale-cap, cap stressed as its own word'),
    ('Sip', 'šippum', 'ship, page overview'), ('lab', 'labbum', 'the lab, page overview (ze-labbum)'),
    ('lait', 'lētum', 'light, the demo'), ('daark', 'dāqum', 'dark, the demo'), ('taun', 'ṭānum', 'town, the demo'),
    ('sUn', 'sunu', 'sun, ash, page', {'ash': True}), ('sin', 'sini', 'son, ash, page', {'ash': True}),
    ('staar', 'stāru', 'star, ash, page', {'ash': True}), ('skai', 'skayu', 'sky, ash, page', {'ash': True}),
    ('sleiv', 'slēbu', 'slave, ash, page', {'ash': True}), ('TiN', 'šingi', 'thing, ash, page', {'ash': True}),
    ('waar', 'māru', 'war, ash, page (w > m)', {'ash': True}), ('gould', 'guldu', 'gold, ash, page', {'ash': True}),
    ('Sip', 'šippu', 'ship, ash, page overview', {'ash': True}), ('daark', 'dāku', 'dark, ash, the demo', {'ash': True}),
    ('taun', 'tānu', 'town, ash, the demo', {'ash': True}), ('Troun', 'šrūnu', 'throne, ash, the demo', {'ash': True}),
    ('houm', 'ḫūmu', 'home, ash, the demo', {'ash': True}), ('lait', 'lētu', 'light, ash, the demo', {'ash': True}),
]

KINDS = ['sky', 'earth', 'water', 'place', 'beast', 'quality']
OUTPUTS = [{'culture': 'zeijani', 'slot': 'subj', 'source': 'words', 'kinds': KINDS},
           {'culture': 'ashnomads', 'slot': 'subj', 'source': 'words', 'variant': 'ash', 'kinds': KINDS}]
