"""Hayrant, the Utari-Kuran chain (lore/tongues-of-krator.html, the Eternian tab, "The Outer Wall & the Utari-Kuran chain").
VARIANTS['timpar'] is the Timpar-Kuran mountain accent.

The rules, in order:
 1. No voiced stops and no f, v: b d g > p t k; f v > p (timber > timpar, five > paip, far > par, go > ko).
 2. l > r (highland > hayrant, clan > kuran); wh > hu (whale > hueru); th (thin) > s, th (this) > t; ch, j > c; sh, s, z > s
    (thing > sin, much > mac, ship > sip, please > puris); ng > n; a w before u is lost (wolf > urup); a y after a consonant is lost.
 3. An r (not one from l) closing a syllable before a consonant is lost (market > maket).
 4. s + a stop + r or l at the start loses its s (stranger > terenca).
 5. Clusters are broken by a vowel: e when the next vowel is e (State > setet, stranger > terenca), u otherwise (star > sutar,
    clan > kuran, welcome > werukam, gold > korut); a nasal before a stop or c is not broken (timpar, hayrant, terenca).
    A final l (now r) takes u (whale > hueru).
 6. Vowels a i u e o only: the u of up, uh > a (sun > san, highland > hayrant); father > a; ee > i; oo > u; day, where > e;
    go, north, law > o; the i of high > ai before p t k, ay elsewhere (five > paip, high > hay); an unstressed i in a closed syllable
    > e (market > maket); -er > ar (timber > timpar).
 7. An r at the end is lost when the word has an r already (stranger > terenca, but timber > timpar).
A word then ends in a vowel or one of p t k m n r s w y (and c, as the page's mac).
Timpar-Kuran (VARIANTS['timpar']): a k before a back vowel (a, o, u) is the ejective k' (kuran > k'uran, kanopi > k'anopi).

Not reproduced: Repen (raven: rule 6 gives repan), Sida (cedar: sitar), Pea (bear: per) and K'urest (crest: k'uresut, the final
st broken), all the Timpar record's thin forms; goodbye > kut-pai (a compound; the rules make pay at a word's end); thank > tenk
(the page's own th > s gives sank). Respelled: canopy as ka.no.pi (the arcology's name read off its sign, Kanopi is canon) and whale as
hweil (the page's wh > hu: the coast kept the old wh).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'hayrant'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'o', 'Ur': 'a', 'R': 'a'}
C = {'b': 'p', 'd': 't', 'g': 'k', 'v': 'p', 'f': 'p', 'T': 's', 'D': 't', 'C': 'c', 'J': 'c', 'S': 's', 'Z': 's', 'z': 's', 'N': 'n'}
STOPS = ('p', 't', 'k', 'c')
NASALS = ('m', 'n')


def wear(r, timpar=False):
    toks = tokens(r)
    seq = []                                    # [sound, kind, from_l, syllable, stressed]
    for i, (k, v, si, st) in enumerate(toks):
        if k == 'V':
            if v == 'i' and not st and i + 1 < len(toks) and toks[i + 1][0] == 'C' and toks[i + 1][2] == si:
                seq.append(['e', 'V', False, si, st])
            else:
                seq.append([V[v], 'V', False, si, st])
            if v in ('Ur', 'R'):
                seq.append(['r', 'C', False, si, st])
            continue
        if v == 'w' and seq and seq[-1][0] == 'h':
            seq.append(['u', 'V', False, si, st]); continue               # wh > hu
        if v == 'w' and i + 1 < len(toks) and toks[i + 1][1] in ('u', 'uu'):
            continue
        if v == 'y' and seq and seq[-1][1] == 'C':
            continue
        if v == 'l':
            seq.append(['r', 'C', True, si, st]); continue
        seq.append([C.get(v, v), 'C', False, si, st])
    # 3. an r closing a syllable before a consonant is lost
    seq = [x for j, x in enumerate(seq) if not (x[0] == 'r' and not x[2] and j > 0 and seq[j - 1][1] == 'V'
                                                 and j + 1 < len(seq) and seq[j + 1][1] == 'C')]
    # 4. s + stop + r at the start
    if len(seq) > 2 and seq[0][0] == 's' and seq[1][0] in STOPS and seq[2][0] == 'r':
        seq = seq[1:]
    # 5. clusters broken
    out = []
    for j, x in enumerate(seq):
        out.append(x)
        if x[1] != 'C':
            continue
        nxt = seq[j + 1] if j + 1 < len(seq) else None
        if nxt is None:
            if x[2]:
                out.append(['u', 'V', False, 0, False])                   # whale > hueru
            elif len(out) > 1 and out[-2][1] == 'C' and not (out[-2][0] in NASALS and x[0] in STOPS):
                out.insert(len(out) - 1, ['u', 'V', False, 0, False])     # gold > korut
            continue
        if nxt[1] == 'C' and not (x[0] in NASALS and nxt[0] in STOPS):
            later = next((y[0] for y in seq[j + 1:] if y[1] == 'V'), '')
            out.append(['e' if later == 'e' else 'u', 'V', False, 0, False])
    seq = out
    # 7. dissimilation of a final r
    if len(seq) > 1 and seq[-1][0] == 'r' and not seq[-1][2] and any(y[0] == 'r' for y in seq[:-1]):
        seq = seq[:-1]
    w = ''
    for j, x in enumerate(seq):
        s = x[0]
        if s == 'ai':
            nxt = seq[j + 1][0] if j + 1 < len(seq) else ''
            s = 'ai' if nxt in STOPS else 'ay'
        if timpar and s == 'k' and j + 1 < len(seq) and seq[j + 1][0][:1] in ('a', 'o', 'u'):
            s = "k'"
        w += s
    return w


VARIANTS = {'timpar': {'timpar': True}}
CANON = {}

TABLE = [
    ('tim.bR', 'timpar', 'timber, page'), ('gou', 'ko', 'go, page'), ('faiv', 'paip', 'five, page'), ('faar', 'par', 'far, page'),
    ('hai.lUnd', 'hayrant', 'highland, page'), ('hweil', 'hueru', 'whale, page (respelled hw: the coast kept wh)'), ('klan', 'kuran', 'clan, page'),
    ('wel.kUm', 'werukam', 'welcome, page (weru-kam)'), ('TiN', 'sin', 'thing, page'), ('mUC', 'mac', 'much, page'),
    ('strein.JR', 'terenca', 'stranger, page'), ('Sip', 'sip', 'ship, page'), ('pliiz', 'puris', 'please, page'), ('steit', 'setet', 'State, page'),
    ('staar', 'sutar', 'star, page'), ('ka.no.pi', 'kanopi', 'canopy, page (Kanopi, read off its sign)'), ('maar.kit', 'maket', 'market, page'),
    ('houm', 'hom', 'home, page'), ('hai', 'hay', 'high, page'), ('sUn', 'san', 'sun, page'), ('gould', 'korut', 'gold, page'),
    ('wear', 'wer', 'where, page (Maket wer an?)'),
    ('klan', "k'uran", 'clan, Timpar-Kuran', {'timpar': True}), ('ka.no.pi', "k'anopi", 'canopy, Timpar-Kuran', {'timpar': True}),
    ('gould', "k'orut", 'gold, Timpar demo', {'timpar': True}), ('wulf', 'urup', 'wolf, Timpar demo (Urup)', {'timpar': True}),
    ('tim.bR', 'timpar', 'timber, Timpar demo', {'timpar': True}), ('hai', 'hay', 'high, Timpar demo', {'timpar': True}),
]

KINDS = ['sky', 'earth', 'water', 'plant', 'beast', 'place', 'quality']
OUTPUTS = [{'culture': 'hayrant', 'slot': 'word', 'source': 'words', 'kinds': KINDS},
           {'culture': 'timpar', 'slot': 'word', 'source': 'words', 'variant': 'timpar', 'kinds': KINDS}]
