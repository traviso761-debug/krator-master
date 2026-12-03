"""Vardzi-Ena, the tongue of Dzagh-Vardzi (the gorge kingdoms): thin, Kartvelian dress (core/region/CROOK-RIA-SCOPE.md section 4:
Kartvelian / Svan / Vainakh ejectives, -eti land, -i nominative; core/simulation/PROPOSAL-NAMES.md section 3.5; the demo record in
core/names/32-names-cultures-thin.js). Canon words: Khāi-Gēti (High-Gate), Tīn-Flītsi (Tin-Fleece), Mep'e, Ashugh-Gmiri.

The rules, in order (all proposed, from the canon words and the demo):
  1. p and t opening a syllable are ejective, p' t' (Peter > P'īt'eri, Thomas > T'omasi), but not after s; k opening a syllable is
     aspirated kh (Kate > Khēti); a stop closing a syllable is plain (Kate > Khēti).
  2. j > dz everywhere (George > Dzordzi, Jane > Dzēni); z > dz at the start of a word (Rose keeps Rōzi); h > kh (high > Khāi);
     w > v; th > t, the voiced th > d; sh, zh, ch > sh, zh, ch; ng > ng; r always kept.
  3. Vowels keep their English length: ee > ī, oo > ū, ay > ē, oh > ō, ah > ā, my > āi (Khāi); the or of George and the vowel of law > o;
     the schwa > a, -er and the bird vowel > er; short vowels short.
  4. The nominative -i: a final consonant takes -i (Dzordzi, Grēsi, Gēti); a name ending in a vowel keeps it.

Not reproduced:
  Rōbērti (Robert): the o is short and the -er is er, as in P'īt'eri: Roberti.  Dāvidi (David): ay > ē, Dēvidi.
  Ēleni (Helen): h > kh (canon Khāi) and the schwa is a, Khelani.
  Tīn (tin): the i of tin is short, and t opens it, T'ini.  Flītsi (fleece): Flīsi; the ts is the canon word's own.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'dzagh'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'ē', 'ai': 'āi', 'oi': 'oi',
     'au': 'au', 'ou': 'ō', 'ea': 'ē', 'oo': 'o', 'O': 'o', 'Ur': 'er', 'R': 'er'}
C = {'J': 'dz', 'h': 'kh', 'w': 'v', 'T': 't', 'D': 'd', 'S': 'sh', 'Z': 'zh', 'C': 'ch', 'N': 'ng'}


def wear(r):
    t = tokens(r)
    out = []
    for i, (k, v, si, st) in enumerate(t):
        if k == 'V':
            out.append(V[v])
            continue
        prev = t[i - 1] if i else None
        onset = any(x[0] == 'V' and x[2] == si for x in t[i + 1:]) and not any(x[0] == 'V' and x[2] == si for x in t[:i])
        after_s = prev is not None and prev[1] == 's' and prev[2] == si
        if v in 'pt' and onset and not after_s:
            out.append(v + "'")                                   # P'īt'eri
        elif v == 'k' and onset and not after_s:
            out.append('kh')                                      # Khēti
        elif v == 'z' and i == 0:
            out.append('dz')
        else:
            out.append(C.get(v, v))
    w = ''.join(out)
    if w and w[-1] not in 'aeiouāēīōū':
        w += 'i'                                                  # the nominative: Dzordzi, P'īt'eri
    return w


TABLE = [
    ('JoorJ', 'dzordzi', 'George, the demo'), ('pii.tR', "p'īt'eri", 'Peter, the demo (ejectives)'), ('to.mUs', "t'omasi", 'Thomas, the demo'),
    ('keit', 'khēti', 'Kate, the demo (k > kh)'), ('rouz', 'rōzi', 'Rose, the demo'), ('Jein', 'dzēni', 'Jane, the demo'),
    ('greis', 'grēsi', 'Grace, the demo'), ('hai', 'khāi', 'high, canon Khāi-Gēti'), ('geit', 'gēti', 'gate, canon Khāi-Gēti'),
]

OUTPUTS = [{'culture': 'dzagh', 'slot': 'given', 'source': 'given'}]
