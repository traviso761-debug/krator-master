"""Vothic, the tongue of the Chichani of Voth (lore/tongues-of-krator.html, the Vothic tab, "From English"). Purépecha meets Dunmer.

The rules, in order:
1. At the start of a word: s + vowel > tz (sun > tzun, salt > tzol); st > tzh (star > tzhar); sp > ph (spear > phir); sk > kh (sky > khai);
   sl > hl (slave > hlev); tr > ch (tree > chi); str > chh (street > chhit). Inside a word t + l > hl (outlander > auhlandarh).
2. Consonants: sh > s (ship > sip); ch, j > sh (chief > shiv, Judith > Shudith); f, w > v (fire > vairh, war > vorh); th > th / dh;
   the s of measure > sh; z > s (Susan > Tzusïn); ng; kw written ku (the script writes kw as k with u). No c f j q w x.
3. Stressed vowels: uh > ï (us > ïs, blood > blït), but u after tz and kh (sun > tzun, skull > khul); the vowels of day and where are e and
   a (slave > hlev, Sarah > Tzara); the vowels of go, north, law are o (stone > tzhon, salt > tzol); long vowels shorten (moon > mun).
4. An unstressed uh dissimilates from the stressed vowel (decided here from the demo's forms): a after a front vowel (Stephen > Tzhivan,
   William > Vilyam), i after a (Sharon > Sarin), ï after a back vowel (Thomas > Tomïs, Susan > Tzusïn); a word-final uh is a (Sarah > Tzara,
   Stella > Tzhela). An unstressed -er is -ar (Walter > Voltarh, Edward > Edvart); after a vowel it is r alone (fire > vairh).
5. Unstressed syllables lost (the page's victory > vikt'ry): in a word of three syllables or more, a short vowel right after the stress
   goes when a syllable follows; a bare first vowel before the stress goes (Elizabeth > Lizabith).
6. Endings: a final r > rh (ear > irh, war > vorh), except in a word that begins with a breathed stop, tzh ph kh chh th, which spends its
   breath once (star > tzhar, spear > phir: decided here, the page's own forms); r before n is lost (thorn > thon); a final stop after l
   goes (gold > gol, salt > tzol, shield > sil); a final z after a consonant goes (Charles > Sharl), after a vowel it is s; a final
   b d g > p t k (egg > ek, red > ret).

Not reproduced:
- son > tzin: son and sun are one sound (sUn); the page's i parts them by spelling. The rules give tzun for both.
- they > dhai: the vowel of day is e everywhere else on the page (slave > hlev) and in the demo (Grace > Gres); the rules give dhe.
- the > dha: an unstressed article, which the respelling (one stress per word) cannot mark.
- victory > voth: the capital's name, worn past the rules (they give viktri). Canon.
- the demo's Chevorh (Trevor): -er is -ar everywhere else (Voltarh, Edvart, auhlandarh); the rules give Chevarh.
- the demo's proposed Hlori (Lori, l- breathed) and Rhosa (Rose, r- > rh, an -a added): a breathed l- would merge with sl- (sleep > hlip),
  and r- > rh breaks the page's red > ret; the rules give Lori, Ros. Questions for the owner.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'vothic'
STRESSED = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'ï', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'ai', 'oi': 'oi',
            'au': 'au', 'ou': 'o', 'ea': 'a', 'oo': 'o', 'O': 'o', 'Ur': 'ïr', 'R': 'ar'}
UNSTRESSED = dict(STRESSED, U=None, Ur='ar')
FRONT = ('i', 'e', 'ii', 'ei', 'ai', 'oi')
OPEN = ('a', 'aa', 'ea')
C = {'S': 'ʃ', 'C': 'sh', 'J': 'sh', 'f': 'v', 'w': 'v', 'T': 'th', 'D': 'dh', 'Z': 'sh', 'z': 's', 'N': 'ng'}
ONSET = [('str', 'chh'), ('st', 'tzh'), ('sp', 'ph'), ('sk', 'kh'), ('sl', 'hl'), ('tr', 'ch')]
DEVOICE = {'b': 'p', 'd': 't', 'g': 'k'}


def wear(r):
    toks = tokens(r)
    sy = syl(r)
    st = next(i for i, (_, s) in enumerate(sy) if s)
    sv = next(t[1] for t in toks if t[0] == 'V' and t[3])
    nsyl = len(sy)
    if not sy[0][1] and toks and toks[0][0] == 'V' and len([t for t in toks if t[2] == 0]) == 1:
        toks = toks[1:]                                            # Elizabeth > Lizabith
    out = []
    for i, (k, v, si, s) in enumerate(toks):
        prev = toks[i - 1] if i else None
        if k == 'V':
            if s:
                f = STRESSED[v]
            elif v == 'R':
                f = 'r' if prev and prev[0] == 'V' else 'ar'       # fire > vairh, Walter > Voltarh
            elif nsyl >= 3 and si == st + 1 and si < nsyl - 1 and v in ('a', 'e', 'i', 'o', 'u', 'U'):
                f = ''                                             # vikt'ry
            elif v == 'U':
                if si == nsyl - 1 and i == len(toks) - 1:
                    f = 'a'                                        # Sarah > Tzara
                elif sv in FRONT:
                    f = 'a'                                        # Stephen > Tzhivan
                elif sv in OPEN:
                    f = 'i'                                        # Sharon > Sarin
                else:
                    f = 'ï'                                        # Thomas > Tomïs
            else:
                f = UNSTRESSED[v]
            out.append(f)
        else:
            if v == 'w' and prev and prev[1] == 'k':
                out.append('u')                                    # kw written ku
            else:
                out.append(C.get(v, v))
    w = ''.join(out)
    for a, b in ONSET:
        if w.startswith(a):
            w = b + w[len(a):]
            break
    else:
        if w.startswith('s') and w[1:2] in 'aeiouï':
            w = 'tz' + w[1:]                                       # sun > tzun
    # the owner, 2026-11-30: an initial l is breathed (Lori > Hlori, as sl- > hl) and an initial r is the retroflex rh (Rose > Rhosa)
    if w.startswith('l'):
        w = 'hl' + w[1:]
    elif w.startswith('r') and not w.startswith('rh'):
        w = 'rh' + w[1:]
    w = re.sub(r'^(tzh|tz|kh)ï', lambda m: m.group(1) + 'u', w)     # sun > tzun, skull > khul
    w = w.replace('ʃ', 's')                                        # ship > sip, after the s- rules
    w = re.sub(r'(?<=.)tl', 'hl', w)                               # outlander > auhlandarh
    w = re.sub(r'rn', 'n', w)                                      # thorn > thon
    w = re.sub(r'(?<=l)[tdpbkg]$', '', w)                          # gold > gol, salt > tzol
    if len(toks) > 1 and toks[-1][1] == 'z' and toks[-2][0] == 'C':
        w = w[:-1]                                                 # Charles > Sharl
    if not w.endswith('ng'):
        w = re.sub(r'([bdg])$', lambda m: DEVOICE[m.group(1)], w)  # egg > ek
    if w.endswith('r') and not re.match(r'(tzh|ph|kh|chh|th)', w):
        w += 'h'                                                   # ear > irh; star > tzhar keeps its breath for the tzh
    w = re.sub(r'([^h])\1+', r'\1', w)                             # doubled letters once (not the h of chh)
    return w


CANON = {}

TABLE = [
    ('sUn', 'tzun', 'sun, page'), ('sOlt', 'tzol', 'salt, page'), ('staar', 'tzhar', 'star, page'), ('stoun', 'tzhon', 'stone, page'),
    ('spiir', 'phir', 'spear, page'), ('skai', 'khai', 'sky, page'), ('skUl', 'khul', 'skull, page'), ('sleiv', 'hlev', 'slave, page'),
    ('sliip', 'hlip', 'sleep, page'), ('trii', 'chi', 'tree, page'), ('truu', 'chu', 'true, page'), ('striit', 'chhit', 'street, page'),
    ('stroN', 'chhong', 'strong, page'), ('Sip', 'sip', 'ship, page'), ('Siild', 'sil', 'shield, page'), ('Ciif', 'shiv', 'chief, page'),
    ('JUJ', 'shïsh', 'judge, page'), ('woor', 'vorh', 'war, page'), ('fai.R', 'vairh', 'fire, page'), ('Toorn', 'thon', 'thorn, page'),
    ('Us', 'ïs', 'us, page'), ('blUd', 'blït', 'blood, page'), ('iir', 'irh', 'ear, page'), ('eg', 'ek', 'egg, page'), ('red', 'rhet', 'red: the page has ret; the owner made every initial r retroflex (2026-11-30)'),
    ('aut.\'lan.dR', 'auhlandarh', 'outlander, page: said out-LANDER, the stress on the compound\'s second part'),
    ('TiN', 'thing', 'thing, the page\'s "one word" table'), ('gould', 'gol', 'gold, the page\'s "one word" table'),
    ('stii.vUn', 'tzhivan', 'Stephen, the demo'), ('ed.wRd', 'edvart', 'Edward, the demo'), ('wOl.tR', 'voltarh', 'Walter, the demo'),
    ('fre.drik', 'vredrik', 'Frederick, the demo'), ('to.mUs', 'tomïs', 'Thomas, the demo'), ('wil.yUm', 'vilyam', 'William, the demo'),
    ('Caarlz', 'sharl', 'Charles, the demo'), ('sea.rU', 'tzara', 'Sarah, the demo'), ('suu.zUn', 'tzusïn', 'Susan, the demo'),
    ('Juu.diT', 'shudith', 'Judith, the demo'), ('Sa.rUn', 'sarin', 'Sharon, the demo'), ('ste.lU', 'tzhela', 'Stella, the demo'),
    ('greis', 'gres', 'Grace, the demo'), ('muun', 'mun', 'moon, the demo\'s root'), ('wind', 'vint', 'wind, the demo\'s root'),
    ('stoorm', 'tzhorm', 'storm, the demo\'s root'), ('fleim', 'vlem', 'flame, the demo\'s root'),
]

OUTPUTS = [{'culture': 'chichani', 'slot': 'given', 'source': 'given'},
           {'culture': 'chichani', 'slot': 'root', 'source': 'words',
            'kinds': ['sky', 'earth', 'plant', 'beast', 'body', 'arm', 'quality', 'colour', 'virtue']}]
