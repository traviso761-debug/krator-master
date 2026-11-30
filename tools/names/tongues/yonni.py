"""Yonni-Zāg, the tongue of the Spear-Queens of Yonni (Sfīra-Kandētæ): mixed Kushitic and Sarmatian (core/region/CROOK-RIA-SCOPE.md
section 4: nn / dd, sp / p > sf / f, w > v, h > kh, plural -tæ; core/simulation/PROPOSAL-NAMES.md section 3.5, scoped; the demo record in
core/names/32-names-cultures-thin.js).

The rules, in order:
  1. p > f (so sp > sf: spear > Sfīra); w > v (Wendy > Vend-); h > kh (Hope > Khōf-, hearth > Khārth); f, v, th kept; sh > sh, zh > zh,
     ch > ch, j > j, ng > ng; y is lost after a consonant (William > Vilam).
  2. Vowels keep their English length: ee > ī, oo > ū, ay > ē (break > Brēk-, Helena > Khelēna), oh and or > ō, ah and the vowel of law
     > ā, the vowel of Mary > ē; short ones stay short; the schwa and the cup vowel > a, -er > ar (Peter > Fītar), the bird vowel > ār;
     ai before a vowel > ī, with a glide y (Diana > Dīyanna).
  3. A consonant between a short stressed vowel and another vowel doubles: the record's nn, dd (Diana > Dīyanna, Philippa > Filiffa).
VARIANTS: 'root' is a woman's name as twin root, the name without its final vowel(s), so the record adds the elder's -a and the
younger's -ē (Dīyann-a, Dīyann-ē; Viktōr-a); 'rian' is a Rian given name (Low-Ria, tools/names/tongues/ria.py) said Yonni: h > kh,
p > f, w > v (Hāna > Khāna, Pīta > Fīta), for the trade towns.

Not reproduced (the demo's forms follow the English spelling or another language's stress):
  Tāmar (Tamara): English stresses the second syllable (ta-MAR-a), so Tamār.
  Fenēlof (Penelope): the schwa is a and the stressed e short, so Fanell-af-.
  Kassandr, Aleksandr (Cassandra, Alexandra): the ss and the a of the spelling; Kasandr, Aligzandr.
  Dāvid (David): ay > ē, Dēvid.  Kharold (Harold): the schwa is a and the r doubles, Kharrald.  Fīlip (Philip): p > f, Fillif.
  Tvīn (twin), Khorsa (horse): the i of twin is short (Tvin), the or of horse long (Khōrs).
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
sys.path.insert(0, HERE)
from tongue import tokens  # noqa: E402
import ria as R  # noqa: E402

ID = 'yonni'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'ē', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'ō', 'ea': 'ē', 'oo': 'ō', 'O': 'ā', 'Ur': 'ār', 'R': 'ar'}
C = {'p': 'f', 'w': 'v', 'h': 'kh', 'T': 'th', 'D': 'th', 'S': 'sh', 'Z': 'zh', 'C': 'ch', 'J': 'j', 'N': 'ng'}
SHORT = ('a', 'e', 'i', 'o', 'u', 'U')
VOW = 'aeiouāēīōū'


def _segs(r):
    t = tokens(r)
    segs = []
    for i, (k, v, si, st) in enumerate(t):
        prev = t[i - 1] if i else None
        nxt = t[i + 1] if i + 1 < len(t) else None
        if k == 'V':
            txt = 'ī' if v == 'ai' and nxt and nxt[0] == 'V' else V[v]
            if segs and segs[-1][0] == 'V' and segs[-1][1][-1] in 'iī':
                segs.append(('G', 'y'))                           # Dīyanna
            segs.append(('V', txt))
            continue
        if v == 'y' and prev and prev[0] == 'C':
            continue                                              # William > Vilam
        txt = C.get(v, v)
        if prev and prev[0] == 'V' and prev[3] and prev[1] in SHORT and nxt and nxt[0] == 'V' and nxt[2] != prev[2]:
            txt = txt + txt[-1] if len(txt) == 1 else txt         # Dīyanna, Filiffa
        segs.append(('C', txt))
    return segs


def yonnify(w):
    """a Rian name said Yonni"""
    return w.replace('h', 'kh').replace('p', 'f').replace('w', 'v')


def wear(r, root=False, rian=False):
    if rian:
        return yonnify(R.wear(r))
    segs = _segs(r)
    if root:
        while len(segs) > 1 and segs[-1][0] in 'VG' and any(s[0] == 'V' for s in segs[:-1]):
            segs.pop()
    return ''.join(s[1] for s in segs)


VARIANTS = {'root': {'root': True}, 'rian': {'rian': True}}

RO = {'root': True}
RI = {'rian': True}
TABLE = [
    ('dai.\'a.nU', 'dīyann', 'Diana, root, the demo (nn)', RO), ('houp', 'khōf', 'Hope, root, the demo', RO),
    ('wen.di', 'vend', 'Wendy, root, the demo', RO), ('vik.\'too.ri.U', 'viktōr', 'Victoria, root, the demo', RO),
    ('he.\'lei.nU', 'khelēn', 'Helena, root, the demo (said hel-AY-na)', RO), ('se.\'lei.nU', 'selēn', 'Selena, root, the demo (se-LAY-na)', RO),
    ('zaa.rU', 'zār', 'Zara, root, the demo', RO), ('fi.\'li.pU', 'filiff', 'Philippa, root, the demo', RO),
    ('haarT', 'khārth', 'hearth, canon Khārth-Kandē', RO), ('fiild', 'fīld', 'field, canon Fīld-Kandē', RO),
    ('spiir', 'sfīr', 'spear, canon Sfīra', RO), ('breik', 'brēk', 'break, the demo Sfīra-Brēka', RO),
    ('prins', 'frins', 'prince, the demo Vāriya-Frinsa', RO), ('stoorm', 'stōrm', 'storm, the demo Stōrm-Bōrna', RO),
    ('boorn', 'bōrn', 'born, the demo Stōrm-Bōrna, canon Lōni-Bōrna', RO),
    ('pii.tR', 'fītar', 'Peter, a man, the demo'), ('wil.yUm', 'vilam', 'William, a man, the demo'),
    ('ha.nU', 'khāna', 'Hannah, Rian Hāna said Yonni, the demo', RI), ('pii.tR', 'fīta', 'Peter, Rian Pīta said Yonni, the demo', RI),
    ('floo.rU', 'fulōra', 'Flora, Rian, the demo', RI), ('mea.ri', 'māri', 'Mary, Rian, the demo', RI),
]

OUTPUTS = [{'culture': 'yonni', 'slot': 'root', 'source': 'given', 'sex': 'f', 'variant': 'root'},
           {'culture': 'yonni', 'slot': 'men', 'source': 'given', 'sex': 'm'},
           {'culture': 'yonni', 'slot': 'rian', 'source': 'given', 'variant': 'rian'}]
