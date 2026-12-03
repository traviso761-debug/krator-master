"""The Vinvolk and the Rinkvolk (Drum and Torus): THIN, flagged (core/simulation/PROPOSAL-NAMES.md section 3.6: named from a few rules now,
redone when the tongue is written; the demo record in core/names/34-names-more.js). The rules are read off the two canon names
(wind > Vin-, ring > Rink-, folk > -volk) and made German-shaped.

The rules, in order:
  1. w, f > v (Walter > Valter, Freda > Vreda; v kept); th (both) > d; sh, zh > sch; ch > tsch; j > j; y > j.
  2. A final voiced consonant is unvoiced: b d g v z > p t k f s, ng > nk (wind > Vint-, ring > Rink-, Edward > Edvert).
  3. Vowels, German-spelled: ee and ay > e (Peter > Peter, Freda > Vreda), ah > a, oh and or > o, oo > u, the vowel of law > a
     (Walter > Valter), my > ei, boy > eu, now > au, the bird vowel and -er > er; the stressed cup vowel > u, the schwa > e, and a final
     schwa > a (Hilda, Vreda).
  4. A single consonant between a short stressed vowel and another vowel doubles (Robert > Robbert).

Not reproduced:
  Edvart (Edward): the -er is er, as in Valter and Robbert: Edvert.
  Hennrik (Henry): the k and the nn are German Heinrich's, not the English: Henri.
  Margret (Margaret): the unstressed i stays i, Margrit (a German name too).  Gert (Gertrude): a clipping; the rules give Gertrut.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'drumtorus'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'e', 'aa': 'a', 'ii': 'e', 'uu': 'u', 'ei': 'e', 'ai': 'ei', 'oi': 'eu',
     'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'a', 'Ur': 'er', 'R': 'er'}
C = {'w': 'v', 'f': 'v', 'T': 'd', 'D': 'd', 'S': 'sch', 'Z': 'sch', 'C': 'tsch', 'J': 'j', 'y': 'j', 'N': 'ng'}
DEVOICE = {'b': 'p', 'd': 't', 'g': 'k', 'v': 'f', 'z': 's', 'ng': 'nk', 'j': 'tsch'}
SHORT = ('a', 'e', 'i', 'o', 'u', 'U')


def wear(r):
    t = tokens(r)
    out = []
    for i, (k, v, si, st) in enumerate(t):
        prev = t[i - 1] if i else None
        nxt = t[i + 1] if i + 1 < len(t) else None
        if k == 'V':
            if v == 'U':
                txt = 'u' if st else ('a' if nxt is None else 'e')   # Hilda, Vreda
            else:
                txt = V[v]
            out.append(txt)
            continue
        txt = C.get(v, v)
        if prev and prev[0] == 'V' and prev[3] and prev[1] in SHORT and nxt and nxt[0] == 'V' and len(txt) == 1:
            txt += txt                                            # Robbert
        if nxt is None:
            txt = DEVOICE.get(txt, txt)                           # Vint-, Rink-
        out.append(txt)
    return ''.join(out)


TABLE = [
    ('wOl.tR', 'valter', 'Walter, the demo (w > v)'), ('fre.drik', 'vredrik', 'Frederick, the demo (f > v)'),
    ('ro.bRt', 'robbert', 'Robert, the demo'), ('frii.dU', 'vreda', 'Freda, the demo'), ('hil.dU', 'hilda', 'Hilda, the demo'),
    ('wen.di', 'vendi', 'Wendy, the demo'), ('pii.tR', 'peter', 'Peter, as German Peter'),
    ('wind', 'vint', 'wind, canon Vin- (the demo house Vintmann)'), ('riN', 'rink', 'ring, canon Rink-'),
    ('foulk', 'volk', 'folk, canon -volk (said with its l, as the spelling)'), ('dek', 'dek', 'deck, the demo house Dekmann'),
    ('ten.dR', 'tender', 'tender, the demo house Tendermann'),
]

OUTPUTS = [{'culture': 'drumtorus', 'slot': 'given', 'source': 'given'}]
