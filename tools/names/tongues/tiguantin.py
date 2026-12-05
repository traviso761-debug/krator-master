"""Tiguantin, the tongue of the Guari highlanders: THIN, flagged (core/simulation/PROPOSAL-NAMES.md section 3.6: named from a few rules now,
redone when the tongue is written; the demo record in core/names/34-names-more.js). Quechua-shaped: three vowels, no voiced stops.

The rules, in order:
  1. h is lost (Henry > Inri); b d g > p t k; f > p; v > w; th > t; sh, zh > sh; ch, j > ch; z > s; ng > n.
  2. Three vowels: e > i, o > u (Peter > Pitir, Polly > Puli); ee and ay > i (Kate > Kiti), oo and oh and or > u (Rose > Rus-), ah, the
     vowel of law and the vowel of Mary > a (Mary > Mari), my > ay, boy > uy, now > aw; the schwa > a, -er and the bird vowel > ir.
  3. A cluster inside a syllable is broken by i (Clara > Kilara, Frank > Pirank), except a nasal before a stop; consonants across a
     syllable boundary stay (Henry > Inri).
  4. A final consonant other than n r s k y w takes an echo of the vowel before it (Kate > Kiti).

Not reproduced (the demo ends them three ways; the echo rule is one of them):
  Rupirtu (Robert): the echo gives Rupirti.  Tawit (David): Tawiti.  Rusa (Rose): a final s stays, Rus.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'tiguantin'
V = {'a': 'a', 'e': 'i', 'i': 'i', 'o': 'u', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'i', 'ai': 'ay', 'oi': 'uy',
     'au': 'aw', 'ou': 'u', 'ea': 'a', 'oo': 'u', 'O': 'a', 'Ur': 'ir', 'R': 'ir'}
C = {'b': 'p', 'd': 't', 'g': 'k', 'f': 'p', 'v': 'w', 'T': 't', 'D': 't', 'S': 'sh', 'Z': 'sh', 'C': 'ch', 'J': 'ch', 'z': 's', 'N': 'n'}
FINAL_OK = 'nrskyw'


def wear(r):
    t = [x for x in tokens(r) if not (x[0] == 'C' and x[1] == 'h')]
    out = []
    for i, (k, v, si, st) in enumerate(t):
        if k == 'V':
            out.append(V[v])
            continue
        prev = t[i - 1] if i else None
        if prev and prev[0] == 'C' and prev[2] == si and not (prev[1] in 'mnN' and v in 'ptkbdg'):
            out.append('i')                                       # Kilara, Pirank
        out.append(C.get(v, v))
    w = ''.join(out)
    if w and w[-1] not in 'aiu' + FINAL_OK:
        vs = [c for c in w if c in 'aiu']
        w += vs[-1] if vs else 'a'                                # Kiti
    return w


TABLE = [
    ('pii.tR', 'pitir', 'Peter, the demo'), ('hen.ri', 'inri', 'Henry, the demo'), ('fraNk', 'pirank', 'Frank, the demo'),
    ('mea.ri', 'mari', 'Mary, the demo'), ('kla.rU', 'kilara', 'Clara, the demo'), ('po.li', 'puli', 'Polly, the demo'),
    ('keit', 'kiti', 'Kate, the demo'), ('ro.bRt', 'rupirti', 'Robert (the demo has Rupirtu)'),
]

# superseded 2026-12-03 by Qori (tools/names/tongues/qori.py), the tongue written since: kept for its TABLE, it makes no list now
OUTPUTS = []
