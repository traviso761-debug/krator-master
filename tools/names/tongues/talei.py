"""Hill Talei, the old Talei tongue the hill clans kept (the Ausari, the house-folk): the Hill Talei tab of lore/tongues-of-krator.html.

The rules are tools/names/talei.py's `talei()`, which the tab's "From English" table checks (that file also writes
kits/hill-talei/names.json); this module carries the shared respelling (tools/names/source/README.md) into that file's convention
and calls it, so the rules live in one place. In order (talei.py):
  1. h lost at the start; ch, zh, j are tx; sh is x; th, dh are z; ng > n; c, q > k.
  2. Unvoiced, as Etruscan: b d g > p t k, v > f.
  3. No o: oo uu ou > u, o > u, oi > ui; aa > a, ee ii > i; the ea of fear > e; w before a vowel is u.
  4. An e before an r at the start (red > errett) and before an s-cluster (stone > estun).
  5. The second vowel of three or more, between single consonants, is lost; doubles single (rr stays).
Names (kits/hill-talei/PLAN.md, the Basque etxe): a person is a given name and the stone house that outlives the family, the house a noun
with the article -a (the tab). All plain ASCII: x, tx, rr, z are letters of their own written with plain ones, so nothing to type.

Not reproduced: none of the tab's rows (iron respelled ai.run, as talei.py's TABLE has it).
"""
import importlib.util, os

_here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_spec = importlib.util.spec_from_file_location('talei_rules', os.path.join(_here, 'talei.py'))
H = importlib.util.module_from_spec(_spec); _spec.loader.exec_module(H)

ID = 'talei'
TO = [('Ur', 'er'), ('T', 'th'), ('D', 'dh'), ('S', 'sh'), ('Z', 'zh'), ('C', 'ch'), ('J', 'j'), ('N', 'ng'), ('U', 'a'),
      ('O', 'o'), ('R', 'ar'), ('ea', 'ea')]


def respell(r):
    w = r.replace('.', '').replace("'", '')
    for a, b in TO:
        w = w.replace(a, b)
    return w


def wear(r, **opt):
    return H.talei(respell(r))


def house(form):
    """a house name: the noun with the article -a (a final a is not doubled)"""
    return form if form.endswith('a') else form + 'a'


TABLE = [
    ('haus', 'aus', 'house: h lost (the tab)'), ('stoun', 'estun', 'stone: e before an s-cluster, no o (the tab)'),
    ('red', 'erret', 'red: e before r (the tab, errett before the doubling)'), ('riN', 'errin', 'ring (the tab)'),
    ('staar', 'estar', 'star (the tab)'), ('sUn', 'san', 'sun (the tab)'), ('muun', 'mun', 'moon (the tab)'),
    ('ai.run', 'airun', 'iron (the tab)'), ('foorJ', 'furtx', 'forge: j is tx (the tab)'), ('tuum', 'tum', 'tomb (the tab)'),
    ('win.tR', 'uintar', 'winter: w a vowel (the tab)'), ('sa.mR', 'samar', 'summer (the tab)'), ('noorT', 'nurz', 'north: th is z (the tab)'),
    ('geit', 'keit', 'gate: unvoiced (the tab)'), ('loord', 'lurt', 'lord (the tab)'), ('sii.R', 'siar', 'seer (the tab)'),
    ('Siip', 'xip', 'sheep: sh is x (the tab)'), ('gud', 'kut', 'good (the tab)'), ('waa.tR', 'uatar', 'water (the tab)'),
    ('fear', 'fer', 'fear (the tab)'), ('klaud', 'klaut', 'cloud (the tab)'), ('maa.DR', 'mazar', 'mother (the tab)'),
]

OUTPUTS = [{'culture': 'hilltalei', 'slot': 'given', 'source': 'given'},
           {'culture': 'hilltalei', 'slot': 'house', 'source': 'words', 'kinds': ['sky', 'earth', 'water', 'plant', 'beast', 'place', 'colour'],
            'post': house}]
