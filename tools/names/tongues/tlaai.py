"""Tł'aai, the Beast Riders' Council speech (lore/tongues-of-krator.html, the Tł'aai tab, "From English"). Mongol and Apache with a
Star Wars edge; the Council follows the Quetzal dialect.

The rules, in order:
1. At the start: cl, cr > tł' (claw > tł'aa, crawler > tł'oolar); s + consonant > is- (spider > ispaadar, stick > istik); r > ar- or er-,
   by the harmony of the first vowel (raptor > araptar, rain > erę, river > eribar).
2. Consonants: th > ł (three > łii; the th of this too, as the demo's Heather > Khełar: decided here); w, v, f > b, b, p (wing > bį,
   war > baar, fly > plai, wolf > bulp); h > kh (horn > khon); kw > k' (quetzal > k'etsaal); z > ts; sh, ch, j stay.
3. Vowels: ai before a consonant > aa (night > naat', tiger > taagar, Ivy > Aabi), kept at the end (sky > iskai); the vowel of day > ee
   (Kate > Keet'); the vowel of law > oo (hawk > khook, crawler > tł'oolar), aa at the end of a word (claw > tł'aa); north and lot > o
   (horn > khon); go > o (gold > gol); bird > ör (girder > gördar); uh > a (sun > są), and an unstressed uh takes the harmony of the
   stressed vowel, e after a front one, a after a back one (Steven > Istibę); long ii, uu shorten but at the end of a word (three > łii,
   Steven > Istibę, Ruth > Aruł). A long vowel is written twice.
4. -er > -ar (raptor > araptar, girder > gördar: both of the page's forms take -ar, so the ending is not harmonised here).
5. r after a stressed vowel and before a consonant is lost (hard > khaad, horn > khon, girder > gördar).
6. Nasals: a final -n or -ng, and an n or ng before a stop, is a nasal vowel, written single (wing > bį, long > lǫ, rain > erę, stone > istǫ,
   Wendy > Bęndi, Frank > Prąk).
7. Endings: a final t is ejective, t' (night > naat', Robert > Arobart'); a final ld > l (gold > gol).
The tribe and the "of" ending (-in / -ün) are the record's.

Not reproduced:
- star > istar (the page's "one word" table, the demo's Istar): the rules keep the long aa, as in war > baar and hard > khaad (istaar).
- Dragonfly > Daraghanplai: the tribe's name breaks dr and turns g to gh; elsewhere clusters stay (bright > Braat', Frank > Prąk) and g
  between vowels stays (tiger > taagar).
- the demo's Baltar (Walter): the vowel of law is oo before a consonant (hawk > khook, crawler > tł'oolar); the rules give Booltar.
- the demo's Mak' (Mark): the page makes only a final t ejective, and hard > khaad keeps the long vowel; the rules give Maak.
- the demo's Tł'aara (Clara): the long aa of claw does not reach Clara's short a; the rules give Tł'ara.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'tlaai'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'aa', 'ii': 'ii', 'uu': 'uu', 'ei': 'ee', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'o', 'ea': 'ee', 'oo': 'o', 'O': 'oo', 'Ur': 'ör', 'R': 'ar'}
FRONT = ('e', 'i', 'ii', 'ei', 'ea', 'Ur')
C = {'T': 'ł', 'D': 'ł', 'w': 'b', 'v': 'b', 'f': 'p', 'h': 'kh', 'z': 'ts', 'S': 'sh', 'C': 'ch', 'J': 'j', 'N': 'ng'}
NASAL = {'a': 'ą', 'e': 'ę', 'i': 'į', 'o': 'ǫ', 'u': 'ų', 'ö': 'ö', 'ü': 'ü'}
STOPS = 'pbtdkgcjʔ'


def wear(r):
    toks = tokens(r)
    st_v = next(t[1] for t in toks if t[0] == 'V' and t[3])
    first_v = next((t[1] for t in toks if t[0] == 'V'), 'a')
    out = []
    n = len(toks)
    for i, (k, v, si, s) in enumerate(toks):
        nxt = toks[i + 1] if i + 1 < n else None
        if k == 'V':
            f = V[v]
            if v == 'U' and not s:
                f = 'e' if st_v in FRONT else 'a'                    # Steven > Istibę
            elif v == 'ai' and nxt and nxt[0] == 'C' or v == 'ai' and nxt and nxt[1] == 'R':
                f = 'aa'                                             # night > naat', fire > paar
            elif v == 'O' and nxt is None:
                f = 'aa'                                             # claw > tł'aa
            elif v in ('ii', 'uu') and nxt is not None:
                f = f[0]                                             # Ruth > Aruł
            elif v == 'R' and out and out[-1] and out[-1][-1:] in 'aeiouö':
                f = 'r'                                              # fire > paar
            out.append(f)
        else:
            if v == 'r' and i and toks[i - 1][0] == 'V' and toks[i - 1][3] and nxt and nxt[0] == 'C':
                out.append('')                                       # hard > khaad
            elif v == 'r' and i and toks[i - 1][1] == 'T':
                out.append('')                                       # three > łii
            elif v in ('n', 'N') and i and toks[i - 1][0] == 'V' and toks[i - 1][1] not in ('R', 'Ur') and (nxt is None or nxt[1] in 'pbtdkgCJ'):
                out.append('N' if v == 'N' or nxt is None else 'Nn')  # a nasal vowel: wing > bį, Wendy > Bęndi
            elif v == 'k' and nxt and nxt[1] == 'w':
                out.append("k'")
            elif v == 'w' and i and toks[i - 1][1] == 'k':
                out.append('')                                       # kw > k'
            else:
                out.append(C.get(v, v))
    w = ''.join(out)
    w = re.sub(r'^k(?=[lr])[lr]', "tł'", w)                          # claw > tł'aa
    w = re.sub(r'^s(?=[^aeiouöüąęįǫųh])', 'is', w)                     # spider > ispaadar
    if w.startswith('r'):
        w = ('e' if first_v in FRONT else 'a') + w                   # rain > erę, raptor > araptar
    w = re.sub(r'([aeiouö])\1?N', lambda m: NASAL[m.group(1)], w)  # a nasal vowel is written single: rain > erę
    w = w.replace('N', '')
    w = re.sub(r'ld$', 'l', w)                                       # gold > gol
    w = re.sub(r't$', "t'", w)                                       # night > naat'
    w = re.sub(r'([^aeiou])\1+', r'\1', w)
    w = re.sub(r'([aeiou])\1\1+', r'\1\1', w)
    return w


CANON = {}

TABLE = [
    ('klO', "tł'aa", 'claw, page'), ('krO.lR', "tł'oolar", 'crawler, page (the Longcrawler)'), ('Trii', 'łii', 'three, page'),
    ('ma.muT', 'mamuł', 'mammoth, page: the tribes said the vowel of put, as its spelling (ma.mUT would give mamał)'),
    ('nait', "naat'", 'night, page'), ("kwet.'saal", "k'etsaal", 'quetzal, page (kwet-SAHL)'), ('rap.tR', 'araptar', 'raptor, page'),
    ('rein', 'erę', 'rain, page'), ('wiN', 'bį', 'wing, page'), ('waar', 'baar', 'war, page: the riders said waar, as Sikau does'),
    ('flai', 'plai', 'fly, page'), ('hoorn', 'khon', 'horn, page'), ('haard', 'khaad', 'hard, page'), ('loN', 'lǫ', 'long, page'),
    ('spai.dR', 'ispaadar', 'spider, page'), ('tai.gR', 'taagar', 'tiger, page'), ('stik', 'istik', 'stick, page'),
    ('gUr.dR', 'gördar', 'girder, page'), ('re.fyuuJ', 'erepyuj', 'refuge, page (Maabin Erepyuj, Mav\'s Refuge)'),
    ('gould', 'gol', 'gold, page (gol, the metal)'), ('sUn', 'są', 'sun, the page\'s "one word" table'),
    ('stoun', 'istǫ', 'stone, the demo'), ('wulf', 'bulp', 'wolf, the demo'), ('red', 'ered', 'red, the demo'), ('ri.vR', 'eribar', 'river, the demo'),
    ('hOk', 'khook', 'hawk, the demo'), ('brait', "braat'", 'bright, the demo'), ('fai.R', 'paar', 'fire, the demo'), ('skai', 'iskai', 'sky, the demo'),
    ('ro.bRt', "arobart'", 'Robert, the demo'), ('hen.ri', 'khenri', 'Henry, the demo'), ('fraNk', 'prąk', 'Frank, the demo'),
    ('stii.vUn', 'istibę', 'Steven, the demo'), ('ruuT', 'aruł', 'Ruth, the demo'), ('he.DR', 'khełar', 'Heather, the demo'),
    ('wen.di', 'bęndi', 'Wendy, the demo'), ('keit', "keet'", 'Kate, the demo'), ('ai.vi', 'aabi', 'Ivy, the demo'),
]

OUTPUTS = [{'culture': 'riders', 'slot': 'given', 'source': 'given'},
           {'culture': 'riders', 'slot': 'word', 'source': 'words', 'kinds': ['sky', 'earth', 'beast', 'body', 'arm', 'quality', 'colour']}]
