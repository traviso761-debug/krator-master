"""Sumi-Tōka: the Lower Ria / Külaneva mixed tongue of Mo-Veche, and the trade tongue of the bilingual Skeleton Ikki
(core/simulation/PROPOSAL-NAMES.md section 3.5, scoped; the demo record in core/names/32-names-cultures-thin.js).

Külaneva words said the Low-Ria way, as the kit's estuary terms already are (tooka-vanemad > toka-wanema). The Külaneva form is made by
tools/names/tongues/kulaneva.py; then, in order:
  1. Doubled consonants single (Roopertti > Ropeti, Ruukki > Ruki-).
  2. Long vowels short, and uo > u (Toomas > Toma, Roosi > Rosi).
  3. ä ö ü y > a o u u; v > w (Viljami > Wilami).
  4. r is lost before a consonant, as in Low-Ria (Roopertti > Ropeti); j is lost after a consonant (Viljami > Wilami).
  5. A final consonant is dropped (Raijan > Raija, Toomas > Toma).
VARIANTS: 'kgiven' is the Külaneva form unchanged (the Skeleton Ikki's name at home); 'house' is the Külaneva farmstead stem with its -la,
said Rian (Toonila > Tonila, Ruukkila > Rukila); 'rian' is a Low-Ria given name (tools/names/tongues/ria.py), which Mo-Veche uses
side by side with the Finnic ones (Pīta, Māła).

Not reproduced:
  Kēti (Kate): long vowels are short everywhere else (Rosi, Tonila), so Keti.
  Tuma (Thomas): Külaneva gives Toomas (see kulaneva.py), so Toma.
  Taweti, Rita, Lisu: their Külaneva forms are not reproduced (kulaneva.py); the rules here give Tewiti, Risiti, Lisi.
  Pilila (field-land): Külaneva Veelti, so Weltila.
"""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
sys.path.insert(0, HERE)
import kulaneva as K  # noqa: E402
import ria as R  # noqa: E402

ID = 'sumitoka'
CONS = 'bcdfghjklmnpqrstvwxzł'


def sumi(w):
    """a Külaneva form said the Low-Ria way"""
    w = re.sub(r'([%s])\1' % CONS, r'\1', w)                    # tt > t
    w = w.replace('uo', 'u')
    w = re.sub(r'([aeiouäöy])\1', r'\1', w)                      # aa > a
    w = w.translate(str.maketrans('äöüyv', 'aouuw'))
    w = re.sub(r'r(?=[%s])' % CONS, '', w)                      # Ropeti
    w = re.sub(r'(?<=[%s])j' % CONS, '', w)                     # Wilami
    w = re.sub(r'[%s]+$' % CONS, '', w)                         # Raija
    return w


def wear(r, kgiven=False, house=False, rian=False):
    if rian:
        return R.wear(r)
    if kgiven:
        return K.wear(r)
    if house:
        return sumi(K.wear(r, stead=True) + 'la')
    return sumi(K.wear(r))


VARIANTS = {'kgiven': {'kgiven': True}, 'house': {'house': True}, 'rian': {'rian': True}}

HO = {'house': True}
TABLE = [
    ('wil.yUm', 'wilami', 'William (Külaneva Viljami), the demo'), ('ro.bRt', 'ropeti', 'Robert (Roopertti), the demo'),
    ('rouz', 'rosi', 'Rose (Roosi), the demo'), ('to.mUs', 'toma', 'Thomas (Toomas; the demo has Tuma from Tuomas)'),
    ('brai.Un', 'raija', 'Brian (Raijan): the final n dropped'), ('maark', 'maku', 'Mark (Markku): r lost, kk single'),
    ('pii.tR', 'pīta', 'Peter, a Rian name, the demo', {'rian': True}), ('maar.TU', 'māła', 'Martha, a Rian name, the demo', {'rian': True}),
    ('wil.yUm', 'viljami', 'William, Külaneva, the demo (kgiven)', {'kgiven': True}),
    ('maark', 'markku', 'Mark, Külaneva, the demo (kgiven)', {'kgiven': True}),
    ('he.\'lii.nU', 'heleena', 'Helena, Külaneva, the demo (kgiven)', {'kgiven': True}),
    ('stoun', 'tonila', 'stone-land (Toonila), the demo', HO), ('bruk', 'rukila', 'brook-land (Ruukkila), the demo', HO),
    ('mil', 'milila', 'mill-land (Millilä), the demo', HO), ('wud', 'wutila', 'wood-land (Vutila), the demo', HO),
]

OUTPUTS = [{'culture': 'sumitoka', 'slot': 'given', 'source': 'given'},
           {'culture': 'sumitoka', 'slot': 'given', 'source': 'given', 'variant': 'rian'},
           {'culture': 'sumitoka', 'slot': 'kgiven', 'source': 'given', 'variant': 'kgiven'},
           {'culture': 'sumitoka', 'slot': 'house', 'source': 'words', 'variant': 'house', 'kinds': ['place', 'earth', 'plant', 'water']}]
