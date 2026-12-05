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

The three speeches (the owner, 2026-12-04: Korona speaks the Hum, a human, a toadman and a birdperson speech). LORE.md 6.18: the peoples
share no throat, but every throat makes pitch, so the meaning rides on the tune. A variant therefore keeps every tone, register and vowel
the rules above give, and changes only the consonants its throat makes; a carving (which records no consonant) reads the same in all three.
- human (VARIANTS['human']): the base Hum, as above. Humans made the Hum from English; it is theirs as spoken.
- toad (the toadmen of the warm inner-ring lakes, throat-sac singers): the Hum croaked from the throat.
  1. s > h (a sac has no hiss: sun > hāng); h > kh (the breath made a croak: hum > khāng).
  2. a final m, n > ng (the nasal closed in the throat, where the sac rings: moon > mung).
  3. the lost stop comes back as a throat stop: a rising syllable ends in -k (gold > kǒk, cat > kák); a falling one in a throat
     breath, -h (much > màh, please > pîh). The tune is unchanged; the croak only marks it.
- bird (the beaked people): the Hum piped and trilled through a bill, which cannot shape lips.
  1. no lips: p > t (fire > tāi), m > n (moon > nun, hum > ān).
  2. the breath sounds h and w are whistled away: the syllable starts on its vowel (water > ǒ, hum > ān).
  3. the trills: l > r (road > rǒ, rain > ren), and t is flicked against the bill, tr (star > trā, table > tré); a p become t
     does not trill (fire > tāi), so the two stay apart.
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


BIRD_ON = {'p': 't', 't': 'tr', 'm': 'n', 'h': '', 'w': '', 'l': 'r'}
VARIANTS = {'human': {}, 'toad': {'speech': 'toad'}, 'bird': {'speech': 'bird'}}


def wear(r, speech=None):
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
    first = ONSET.get(first, first)
    if speech == 'toad':
        first = {'s': 'h', 'h': 'kh'}.get(first, first)
        end = 'ng' if end else 'k' if contour == 'rise' else 'h' if contour == 'fall' else ''
    elif speech == 'bird':
        first = BIRD_ON.get(first, first)
        end = 'n' if end else ''
    return first + vowel + end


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
           {'culture': 'coyote', 'slot': 'syl', 'source': 'words', 'kinds': KINDS},
           {'culture': 'hum_human', 'slot': 'syl', 'source': 'words', 'kinds': KINDS, 'variant': 'human'},
           {'culture': 'hum_toad', 'slot': 'syl', 'source': 'words', 'kinds': KINDS, 'variant': 'toad'},
           {'culture': 'hum_bird', 'slot': 'syl', 'source': 'words', 'kinds': KINDS, 'variant': 'bird'}]
