"""Fell speech: the Fellgangs' Tungang, worn further (lore/tongues-of-krator.html, the Tungang & Fell tab, "Fell speech").

The rules, in order: every Tungang rule (tools/names/tongues/tungang.py), then
 1. vowels rise: the a of father before r > u (star > stur, Arthur > Urth-); the ah of fire, line > a (fire > fa);
 2. final consonants fall: a final cluster loses its last consonant (Stones > Stuan, Edmund > Edmon), the d of -owd falls with the
    l before it (gowd > gow, Arowd > Arow), and the Tungang catch falls (Albe' > Albe); a single final consonant stays (Jak, Wil, Uan);
 3. a final weak vowel (a, y) falls after a single consonant in a word of two or more syllables (Peera > Peer, Arry > Arr), and stays
    after a cluster (Ilda); a doubled consonant left at the end is written single (Emma > Em, Molly > Mol), rr kept (Arr).
The Kimr loans (kimrgiven, taken, awrog, irra) are hand lists in the record; they are not worn from English.

Not reproduced (demo): Nell (Nell: the rules give Nel, as the demo's own Wil), Mag (Maggie, a pet form). From the page: sold > sowd
in "Stoordz sowd fellz ter Lab" (by rule 2 sow; the page keeps the d there, gowd > gow drops it).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tungang  # noqa: E402

ID = 'fell'
WEAK = ('a', 'y')


def wear(r):
    u = tungang.units(r, fell=True)
    # 2. final consonants fall
    if u and u[-1][1] == 'C':
        if u[-1][0] == "'" or (u[-1][0] == 'd' and len(u) > 1 and u[-2][2] == 'OWD'):
            u = u[:-1]
        elif len(u) > 1 and u[-2][1] == 'C':
            u = u[:-1]
    # 3. a final weak vowel falls after a single consonant
    nv = sum(1 for x in u if x[1] == 'V')
    if nv > 1 and len(u) > 2 and u[-1][1] == 'V' and u[-1][0] in WEAK and not u[-1][3] and u[-2][1] == 'C' and u[-3][1] == 'V':
        u = u[:-1]
        if u[-1][0] in ('bb', 'dd', 'ff', 'gg', 'kk', 'll', 'mm', 'nn', 'pp', 'ss', 'vv', 'zz'):
            u[-1] = [u[-1][0][0]] + u[-1][1:]
    w = ''.join(x[0] for x in u)
    return w


VARIANTS = {}
CANON = {}

TABLE = [
    ('gould', 'gow', 'gold, page (gowd > gow)'), ('fai.R', 'fa', 'fire, page (fah > fa)'), ('staar', 'stur', 'star, page (vowels rise)'),
    ('woor', 'wor', 'war, page'), ('sUn', 'sun', 'sun, page'),
    ('pii.tR', 'peer', 'Peter, demo (the -a fallen too)'), ('ha.ri', 'arr', 'Harry, demo'), ('ha.rUld', 'arow', 'Harold, demo'),
    ('ou.in', 'uan', 'Owen, demo'), ('Jak', 'jak', 'Jack, demo'), ('wil', 'wil', 'Will, demo'), ('hil.dU', 'ilda', 'Hilda, demo'),
    ('rouz', 'ruaz', 'Rose, demo'), ('beT', 'beth', 'Beth, demo'), ('Joun', 'juan', 'Joan, demo'),
    ('al.bRt', 'albe', 'Albert: Tungang Albe\', the catch fallen'), ('stounz', 'stuan', 'Stones: Tungang Stuanz, the cluster cut'), ('e.mU', 'em', 'Emma: Tungang Emma'),
]

OUTPUTS = [{'culture': 'fellgang', 'slot': 'given', 'source': 'given'}]
