"""Hām, the Hum: the trade tongue of Korona's tepuis, English worn to single syllables with six tones (lore/tongues-of-krator.html,
the Hām tab, "Six tones from English" and "From English"). The Coyote Men's names are the same syllables.

The rules, in order:
1. Unstressed syllables are lost (water > wǒ, market > ma, Korona > Lo). An open stressed syllable keeps the stop that follows it,
   as English says wa'er (water > wǒ, table > té); a closed one does not (market > ma).
2. A cluster keeps one consonant: l, r, w, y after another are lost, and s before another (star > tā, please > pî, three > tī,
   fly > pāi); in a final cluster a nasal is kept (wind > win), else the last (gold > kǒ).
3. The register, from the first consonant: high after a voiceless one (p t k f th sh ch s h: pā, sān, hām), low after a voiced one
   (b d g v z j: pa, kǒ, sai) or a sonorant or a vowel (wo, ma, ai).
4. The first consonant: b d g > p t k, v > p, z, zh, j > s, f > p, th > t, sh, ch > s, r > l (road > lǒ); ten consonants are left,
   p t k m n s h l w y.
5. The contour, from the last: a final stop leaves a rising one (cat > ká, gold > kǒ), a final s, z, sh, ch a falling one (pass > pâ,
   please > pî, much > mà), anything else a level one (star > tā, deal > ti); a final m, n, ng is kept as m or n, level (hum > hām,
   thing > tīn).
6. Vowels: the cup vowel > a (sun > sān, hum > hām); aa > a, ii > i, uu > u, ei > e (rain > len), ou > o (road > lǒ), oo and the
   thought vowel > o (war > wo, song > sōn); ai, au, oi stay (fire > pāi, cloud > káu); ea > e; the bird vowel > u.
7. The tone is marked on the first vowel letter: high ā á â, low a ǎ à.

Decided here (the page does not settle it): a final f, v or th counts as a stop (rising), since f and th became stops; the bird
vowel > u; in a final cluster with a nasal, the nasal is kept (the demo's wind > Win).

Not reproduced:
- huh > há: the question word's rising tone is the question's, not a lost stop.
"""
import os, sys, unicodedata
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'ham'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'o', 'Ur': 'u', 'R': 'a'}
ONSET = {'b': 'p', 'd': 't', 'g': 'k', 'v': 'p', 'z': 's', 'Z': 's', 'J': 's', 'f': 'p', 'T': 't', 'D': 't', 'S': 's', 'C': 's', 'r': 'l'}
VOICELESS = set('ptkfTSCsh')
STOPS = set('pbtdkgfvTD')
FALL = set('szSZCJ')
NASAL = {'m': 'm', 'n': 'n', 'N': 'n'}
MARK = {(True, 'level'): '̄', (True, 'rise'): '́', (True, 'fall'): '̂',
        (False, 'level'): '', (False, 'rise'): '̌', (False, 'fall'): '̀'}


def wear(r):
    sy = syl(r)
    si = next(i for i, (t, st) in enumerate(sy) if st)
    toks = tokens(r)
    mine = [t for t in toks if t[2] == si]
    if mine[-1][0] == 'V':                                  # an open syllable keeps a following stop (wa'er, ta'ble)
        after = [t for t in toks if t[2] == si + 1]
        if after and after[0][0] == 'C' and after[0][1] in 'pbtdkg':
            mine.append(after[0])
    vi = next(i for i, t in enumerate(mine) if t[0] == 'V')
    onset = [t[1] for t in mine[:vi]]
    coda = [t[1] for t in mine[vi + 1:] if t[0] == 'C']
    # 2. one consonant at the start
    onset = [c for j, c in enumerate(onset) if not (j and c in 'lrwy')]
    if len(onset) > 1 and onset[0] == 's':
        onset = onset[1:]
    first = onset[0] if onset else ''
    high = first in VOICELESS
    # 5. the contour
    nas = [c for c in coda if c in NASAL]
    end, contour = '', 'level'
    if nas:
        end = NASAL[nas[0]]
    elif coda:
        last = coda[-1]
        contour = 'rise' if last in STOPS else 'fall' if last in FALL else 'level'
    vowel = V[mine[vi][1]]
    vowel = unicodedata.normalize('NFC', vowel[0] + MARK[(high, contour)]) + vowel[1:]
    return ONSET.get(first, first) + vowel + end


TABLE = [
    ('paa', 'pā', 'pa (father), page'), ('pat', 'pá', 'pat, page'), ('pas', 'pâ', 'pass, page'), ('baar', 'pa', 'bar, page'),
    ('bat', 'pǎ', 'bat, page'), ('bats', 'pà', 'bats, page'), ('kat', 'ká', 'cat, page'), ('kats', 'kâ', 'cats, page'),
    ('gud', 'kǔ', 'good, page'), ('Jai.Unt', 'sai', 'giant, page'), ('fai.R', 'pāi', 'fire, page'), ('TiN', 'tīn', 'thing, page'),
    ('Sip', 'sí', 'ship, page'), ('woor', 'wo', 'war, page'), ('maar.kit', 'ma', 'market, page'), ('ai', 'ai', 'I, page'),
    ('gould', 'kǒ', 'gold, page'), ('wO.tR', 'wǒ', 'water, page'), ('pliiz', 'pî', 'please, page'), ('mUC', 'mà', 'much, page'),
    ('staar', 'tā', 'star, page'), ('diil', 'ti', 'deal, page'), ('hUm', 'hām', 'hum, page (Hām)'), ('sUn', 'sān', 'sun, page'),
    ('Trii', 'tī', 'three, page'), ("kU.'rou.nU", 'lo', 'Korona, page (Lo)'), ('roud', 'lǒ', 'road, page'), ('tei.bUl', 'té', 'table, page (té, the tepui)'),
    ('flai', 'pāi', 'fly, page (pāi-tá)'), ('trap', 'tá', 'trap, page (pāi-tá)'),
    ('rein', 'len', 'rain, the demo'), ('wind', 'win', 'wind, the demo'), ('klaud', 'káu', 'cloud, the demo'), ('skai', 'kāi', 'sky, the demo'),
    ('sON', 'sōn', 'song, the demo'), ('muun', 'mun', 'moon, the demo'),
]

KINDS = ['sky', 'earth', 'water', 'plant', 'beast', 'place', 'virtue']
OUTPUTS = [{'culture': 'hum', 'slot': 'syl', 'source': 'words', 'kinds': KINDS},
           {'culture': 'coyote', 'slot': 'syl', 'source': 'words', 'kinds': KINDS}]
