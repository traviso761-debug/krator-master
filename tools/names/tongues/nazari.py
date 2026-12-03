"""Old Nazari, the tongue of the Nazari (Nazar is a ruin; its people are slaves, escapees and freedmen): THIN, flagged
(core/simulation/PROPOSAL-NAMES.md section 3.6; the demo record in core/names/34-names-more.js). Its rules are the Shumari tab's
"Old Nazari" cognate column (the scratchpad tongue_data.txt, "=== SHU cog") and the Proto-Nazari changes it shares with Zeijani ("=== SHU
change", "=== ZEI CH"): the emphatics, th > š, f v > p b, and the mimation worn to a final -u (ṣunum > ṣunu, guldum > guldu).

The rules, in order:
  1. th > š, the voiced th > z; f > p, v > b; h > ḫ; sh, zh, ch > š; j kept; z > s (Susan > Ṣūsanu); ng > ng.
  2. Vowels: a short stressed vowel in an open syllable is lengthened (Thomas > Ṭūmasu); o > u (short or long: Ṭūmasu), oh > ō (stone >
     ṣṭōnu), ee > ī, oo > ū, ay > ē, my > ē (fire > pēru), ah, the vowel of law and the vowel of Mary > ā (water > wāṭaru, Sarah > Ṣāra);
     the cup vowel > u (sun > ṣunu); the schwa > a; -er > ar after a consonant (Peter > Pīṭaru), r after a vowel (fire > pēru).
     A long vowel before two consonants is short (gold > guldu).
  3. A voiceless stop after a short stressed vowel closing its syllable doubles (ship > šippu).
  4. The emphatics: s at the start of a word > ṣ (sun > ṣunu, Sarah > Ṣāra); t and k next to a back vowel (a o u), or after that ṣ, > ṭ
     and q (star > ṣṭāru, Peter > Pīṭaru, Thomas > Ṭūmasu). This runs before the -u, which makes nothing emphatic (Robert > -bartu).
  5. A final consonant takes the old nominative -u (Peter > Pīṭaru); a name ending in a vowel keeps it (Sarah > Ṣāra).

Not reproduced:
  qōldu (cold, the page's column): gold and cold differ there (guldu, qōldu); the rule follows guldu, so quldu.
  Kēṭu (Kate): t is next to no back vowel before the -u is added, Kētu (taking the -u into the rule would make Robert Rubarṭu instead).
  Rubartu (Robert): the stressed o of an open syllable is lengthened, as in Ṭūmasu, so Rūbartu.
  Dābidu (David): ay > ē, Dēbidu.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'nazari'
SV = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'u', 'u': 'u', 'U': 'u', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'ē', 'ai': 'ē', 'oi': 'ūy',
      'au': 'ū', 'ou': 'ō', 'ea': 'ā', 'oo': 'ō', 'O': 'ā', 'Ur': 'ar', 'R': 'ar'}
UV = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'u', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'e', 'oi': 'uy',
      'au': 'u', 'ou': 'u', 'ea': 'a', 'oo': 'u', 'O': 'a', 'Ur': 'ar', 'R': 'ar'}
LENGTHEN = {'a': 'ā', 'e': 'ē', 'i': 'ī', 'u': 'ū'}
SHORTEN = {'ā': 'a', 'ē': 'e', 'ī': 'i', 'ō': 'u', 'ū': 'u'}
C = {'T': 'š', 'D': 'z', 'f': 'p', 'v': 'b', 'h': 'ḫ', 'S': 'š', 'Z': 'š', 'C': 'š', 'z': 's', 'N': 'ng', 'J': 'j'}
BACK = 'aāoōuū'


def wear(r):
    t = tokens(r)
    nsyl = len(syl(r))
    closed = {}
    for si in range(nsyl):
        st = [x for x in t if x[2] == si]
        closed[si] = bool(st) and st[-1][0] == 'C'
    out = []
    for i, (k, v, si, st) in enumerate(t):
        prev = t[i - 1] if i else None
        nxt = t[i + 1] if i + 1 < len(t) else None
        if k == 'V':
            if v == 'R' and prev and prev[0] == 'V':
                out.append('r'); continue                         # fire > pēru
            txt = SV[v] if st else UV[v]
            if st and v in ('a', 'e', 'i', 'o', 'u', 'U') and not closed[si]:
                txt = LENGTHEN.get(txt, txt)                      # Ṭūmasu
            if nxt and nxt[0] == 'C' and i + 2 < len(t) and t[i + 2][0] == 'C' and t[i + 2][2] == si:
                txt = SHORTEN.get(txt, txt)                       # gold > guldu
            out.append(txt)
            continue
        txt = C.get(v, v)
        if v in 'ptk' and prev and prev[0] == 'V' and prev[3] and prev[1] in ('a', 'e', 'i', 'o', 'u', 'U') and closed[si] \
                and (nxt is None or nxt[2] != si):
            txt += txt                                            # ship > šippu
        out.append(txt)
    w = ''.join(out)
    if w.startswith('s'):
        w = 'ṣ' + w[1:]                                           # sun > ṣunu
    w = re.sub(r'(?<=ṣ)t', 'ṭ', w)                               # star > ṣṭāru
    w = re.sub(r'(?<=[%s])t|t(?=[%s])' % (BACK, BACK), 'ṭ', w)
    w = re.sub(r'(?<=ṭ)t', 'ṭ', w)
    w = re.sub(r't(?=ṭ)', 'ṭ', w)
    w = re.sub(r'(?<=[%s])k|k(?=[%s])' % (BACK, BACK), 'q', w)
    w = re.sub(r'(?<=q)k|k(?=q)', 'q', w)
    if w and w[-1] not in 'aeiouāēīōū':
        w += 'u'                                                  # the old nominative
    return w


CANON = {}

TABLE = [
    ('sUn', 'ṣunu', 'sun, the page (Old Nazari)'), ('staar', 'ṣṭāru', 'star, the page'), ('Sip', 'šippu', 'ship, the page'),
    ('waar', 'wāru', 'war, the page: the Nazari said waar'), ('gould', 'guldu', 'gold, the page'), ('fai.R', 'pēru', 'fire, the page'),
    ('stoun', 'ṣṭōnu', 'stone, the page'), ('waa.tR', 'wāṭaru', 'water, the page'),
    ('pii.tR', 'pīṭaru', 'Peter, the demo'), ('to.mUs', 'ṭūmasu', 'Thomas, the demo'), ('sea.rU', 'ṣāra', 'Sarah, the demo'),
    ('suu.zUn', 'ṣūsanu', 'Susan, the demo'), ('ruuT', 'rūšu', 'Ruth, the demo (th > š)'),
]

OUTPUTS = [{'culture': 'nazari', 'slot': 'given', 'source': 'given'}]
