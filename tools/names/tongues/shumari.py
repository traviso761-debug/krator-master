"""Shumari, the tongue of the Mamluk highland refuge of Shumar (lore/tongues-of-krator.html, the Shumari tab, "From English: Akkadian and
Japanese"). The caste suffix (-šu, -ra, -ko, -no) is the record's, not added here.

The rules, in order:
1. Vowels: the long vowels are marked: father, law > ā (star > suṭāru, water > wāṭarun); day, where > ē (Grace > Gurēsu, Mary > Mēri);
   see > ī (free > purī); go and a stressed lot > ō (stone > suṭōnun, cold > qōrudu, strong > suṭurōn); food > ū; north > u
   (ordeal > urudīru); high > ai (Simon > Ṣaimon), āy before a vowel (fire > pāyaru), ī before a voiceless stop (light > rīṭun: decided
   here from the two forms); uh > u when stressed (sun > ṣunun); an unstressed uh is o before a final n (Simon > Ṣaimon), else a.
   -er > -ar (Peter > Pīṭaru); an -er before a consonant is ā (Robert > Robāṭu); the r of father before a consonant is lost into the ā (Arthur > Āšaru).
2. Consonants (the Proto-Nazari shift): th > š (thing > šingun), the th of this > z; f, v > p, b (free > purī); l > r (light > rīṭun,
   ordeal > urudīru); sh > š (ship > šippu); ch > č; h > ḫ; s before i > š (silver > širubun); a final z > s.
3. Emphatics: t, k > ṭ, q before a back vowel (a ā o ō u ū, the added u too: star > suṭāru, cold > qōrudu); s > ṣ before a back vowel of
   the word itself (sun > ṣunun, Simon > Ṣaimon; but star > suṭāru, the u being added).
4. Clusters are broken by u, i after š č j (strong > suṭurōn, gold > gurudun); a final consonant takes -u, -i after š č j
   (ordeal > urudīru); a final n or ng is the moraic n and takes nothing (strong > suṭurōn); ng before a vowel is ng (thing > šingun).
5. Sokuon: a final voiceless stop or s after a short vowel doubles before its -u (ship > šippu, cap > qappu, Thomas > Ṭomassu).
6. Mimation (VARIANTS['mim'], the house names): the old noun ending -um worn to -n: a form ending in a vowel takes -n, one in n -un
   (war > wārun, sun > ṣunun, stone > suṭōnun, light > rīṭun). Given names have none.
CANON: gold > gurudu (the page's house Gurudun; Old Nazari guldum kept the u, where cold > qōrudu has ō). build.py applies CANON only to
given names, so the house list takes it from wear() by its respelling.

Not reproduced:
- cut > kattu: k before a is q everywhere else (cap > qappu); the rules give qattu.
- train > ṭirānu: the vowel of day is ē (the demo's Kēttu, Gurēsu) and clusters take u (strong > suṭurōn); the rules give ṭurēnu.
- silver > širubun: the -er is kept everywhere else (water > wāṭarun, Peter > Pīṭaru); the rules give širubarun.
- the demo's Robātu (the rules give Robāṭu: t before ā is emphatic; typed the same, Robatu), Šomassu (Thomas is said with t: Ṭomassu),
  Ṣāra (Sarah's vowel is that of Mary, Mēri: Sēra), Rūsu (Rose: go is ō, Rōsu), Kēttu (only a short vowel doubles: Kētu), Kennessu
  (Kenneth: th > š, Kenišu), Girēgu (Greg: clusters take u, Gurēgu), and the houses Qōrudu, Pāyaru, Ṭāru without mimation (the house
  list takes -n throughout: Qōrudun, Pāyarun, Ṭārun; the bare forms are in TABLE).
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'shumari'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'ō', 'u': 'u', 'U': 'u', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'ē', 'ai': 'ai', 'oi': 'oi',
     'au': 'aw', 'ou': 'ō', 'ea': 'ē', 'oo': 'u', 'O': 'ā', 'Ur': 'ā', 'R': 'ar'}
LONG = {'a': 'ā', 'e': 'ē', 'i': 'ī', 'o': 'ō', 'u': 'ū', 'ō': 'ō'}
C = {'T': 'š', 'D': 'z', 'f': 'p', 'v': 'b', 'l': 'r', 'S': 'š', 'C': 'č', 'J': 'j', 'h': 'ḫ', 'Z': 'š', 'N': 'ŋ'}
BACKV = 'aāoōuū'
WORD_CANON = {'gould': 'gurudu'}


def stem(r):
    toks = tokens(r)
    n = len(toks)
    out = []                      # (text, kind, original) kind 'V' / 'C'
    for i, (k, v, si, s) in enumerate(toks):
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        if k == 'V':
            f = V[v]
            if v == 'ai' and nxt and (nxt[0] == 'V'):
                f = 'āy'                                             # fire > pāyaru
            elif v == 'ai' and nxt and nxt[1] in 'ptk':
                f = 'ī'                                              # light > rīṭun
            elif v == 'U' and not s:
                f = 'o' if nxt and nxt[1] == 'n' and i + 2 == n else 'a'
            elif v == 'o' and not s:
                f = 'o'
            if v == 'R' and nxt and nxt[0] == 'C':
                f = 'ā'                                              # Robert > Robāṭu
            elif v == 'R':
                out.append(['a', 'V', True]); out.append(['r', 'C', True])     # Peter > Pīṭaru
                continue
            out.append([f, 'V', True])
        else:
            if v == 'r' and prev and prev[1] == 'aa' and nxt and nxt[0] == 'C':
                out[-1][0] = LONG.get(out[-1][0], out[-1][0])        # Arthur > Āšaru
                continue
            if v == 'z' and nxt is None:
                f = 's'
            elif v == 's' and nxt and nxt[1] in ('i', 'ii'):
                f = 'š'                                              # silver > širubun
            else:
                f = C.get(v, v)
            out.append([f, 'C', True])
    # break clusters and close the word
    seq = []
    for j, (f, k, o) in enumerate(out):
        seq.append([f, k, o])
        nx = out[j + 1] if j + 1 < len(out) else None
        if k == 'C' and f != 'ŋ' and not (f == 'n' and nx is None):
            if nx is None or nx[1] == 'C':
                if f == 'n' and nx is not None:
                    continue                                         # n before a consonant: the moraic n
                seq.append(['i' if f in ('š', 'č', 'j', 'y') else 'u', 'V', False])
    # sokuon: a final voiceless stop or s after a short vowel doubles before its -u
    if len(seq) >= 3 and seq[-1][2] is False and seq[-2][0] in ('p', 't', 'k', 's') and seq[-3][1] == 'V' and seq[-3][0] in ('a', 'e', 'i', 'o', 'u'):
        seq[-2][0] = seq[-2][0] * 2
    # emphatics
    for j, (f, k, o) in enumerate(seq):
        nx = seq[j + 1] if j + 1 < len(seq) else None
        if f[:1] in ('t', 'k') and nx and nx[1] == 'V' and nx[0][:1] in BACKV:
            seq[j][0] = f.replace('t', 'ṭ').replace('k', 'q')
        elif f == 's' and nx and nx[1] == 'V' and nx[2] and nx[0][:1] in BACKV:
            seq[j][0] = 'ṣ'
    w = ''.join(f for f, k, o in seq)
    return w


def wear(r, mim=False):
    w = WORD_CANON.get(r) or stem(r)
    if mim:
        w = w + 'n' if w[-1:] in 'aeiouāēīōū' else w + 'un'         # war > wārun, sun > ṣunun
    return re.sub(r'ŋ$', 'n', w).replace('ŋ', 'ng')                  # strong > suṭurōn, thing > šingun


VARIANTS = {'mim': {'mim': True}}
CANON = {}

TABLE = [
    ('sUn', 'ṣunun', 'sun, page', {'mim': True}), ('staar', 'suṭāru', 'star, page'), ('TiN', 'šingun', 'thing, page', {'mim': True}),
    ('frii', 'purī', 'free, page'), ('stroN', 'suṭurōn', 'strong, page'), ('oor.diil', 'urudīru', 'ordeal, page'),
    ('stoun', 'suṭōnun', 'stone, page', {'mim': True}), ('gould', 'gurudun', 'gold, page (canon: the house Gurudun)', {'mim': True}),
    ('kould', 'qōrudu', 'cold, page'), ('lait', 'rīṭun', 'light, page', {'mim': True}), ('Sip', 'šippu', 'ship, page'),
    ('kap', 'qappu', 'cap, page'), ('waar', 'wārun', 'war, page: said waar, as in Sikau', {'mim': True}),
    ('fai.R', 'pāyaru', 'fire, page (and the demo\'s house Pāyaru)'), ('wO.tR', 'wāṭarun', 'water, page', {'mim': True}),
    ('tOl', 'ṭāru', 'tall, the demo\'s house Ṭāru'),
    ('pii.tR', 'pīṭaru', 'Peter, the demo'), ('aar.TR', 'āšaru', 'Arthur, the demo'), ('sai.mUn', 'ṣaimon', 'Simon, the demo'),
    ('mea.ri', 'mēri', 'Mary, the demo'), ('greis', 'gurēsu', 'Grace, the demo'),
]

OUTPUTS = [{'culture': 'shumari', 'slot': 'given', 'source': 'given'},
           {'culture': 'shumari', 'slot': 'house', 'source': 'words', 'variant': 'mim', 'kinds': ['earth', 'sky', 'quality', 'colour', 'place']}]
