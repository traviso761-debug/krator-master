"""Izani: English opened out, Romance-sounding (lore/tongues-of-krator.html, the Izani tab, "From English").

The rules, in order: h lost; w > gu; th > t / d; -ng > ñ; sh, ks > x; kw > q; the court (since the civil war) drops an unstressed first
vowel (commander > kmandar); initial r trilled (rr); s + consonant at the start > is-; s between vowels > z; p t k voiced between vowels and
after a nasal; a final stop or cluster takes -a (Edward > Edguarda). Vowels: uh > o, -er > -ar. Dilihan keeps the old, pre-court Izani
(VARIANTS['dilihan']). The worked example for every other tongue script: tools/names/tongue.py says what a module provides.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'izani'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'o', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'a', 'Ur': 'ar', 'R': 'ar'}
C = {'h': '', 'w': 'gu', 'T': 't', 'D': 'd', 'N': 'ñ', 'S': 'x', 'Z': 'j', 'C': 'ch', 'J': 'j'}
VOICE = {'t': 'd', 'k': 'g', 'p': 'b'}


def wear(r, court=True):
    toks = tokens(r)
    sy = syl(r)
    if court and len(sy) > 1 and not sy[0][1]:                 # the court drops an unstressed first vowel: kmandar
        first = [t for t in toks if t[2] == 0]
        vs = [t for t in first if t[0] == 'V']
        if len(vs) == 1 and vs[0][1] in ('U', 'i', 'e', 'a', 'o'):
            toks = [t for t in toks if t is not vs[0]]
    out, i = [], 0
    while i < len(toks):
        k, v = toks[i][0], toks[i][1]
        nxt = toks[i + 1][1] if i + 1 < len(toks) else None
        if k == 'V':
            out.append(V[v])
        elif v == 'k' and nxt == 'w':
            out.append('q'); i += 1                              # kw > q
        elif v == 'k' and nxt == 's':
            out.append('x'); i += 1                              # ks > x
        else:
            out.append(C.get(v, v))
        i += 1
    w = ''.join(out)
    w = re.sub(r'^r', 'rr', w)                                   # road > rroda
    w = re.sub(r'^s(?=[ptkmnlbdg])', 'is', w)                    # star > istar
    w = re.sub(r'(?<=[aeiou])s(?=[aeiou])', 'z', w)              # rose > rroza
    w = re.sub(r'(?<=[aeiou])([tkp])(?=[aeiou])', lambda m: VOICE[m.group(1)], w)     # city > sidi
    w = re.sub(r'(?<=[mnñ])([tkp])(?=[aeiou])', lambda m: VOICE[m.group(1)], w)      # lamp > lamba
    if re.search(r'[ptkbdg]$', w) or (re.search(r'[^aeiouy][^aeiouy]$', w) and not re.search(r'(ch|rr|gu)$', w)):
        w += 'a'                                                 # gold > golda
        w = re.sub(r'(?<=[mnñ])([tkp])(?=a$)', lambda m: VOICE[m.group(1)], w)       # Vincent > -enda
    return w


VARIANTS = {'dilihan': {'court': False}}

# canon names the rules do not make (LORE.md 6.2): Vinzenda IX, Queen Mav
CANON = {'Vincent': 'vinzenda', 'Maeve': 'mav'}

TABLE = [
    ('sUn', 'son', 'sun, page'), ('staar', 'istar', 'star, page'), ('Sip', 'xipa', 'ship, page'), ('gould', 'golda', 'gold, page'),
    ('si.ti', 'sidi', 'city, page'), ('lamp', 'lamba', 'lamp, page'), ('kiN', 'kiñ', 'king, page'), ('poort', 'porta', 'port, page'),
    ('sOlt', 'salta', 'salt, page'), ('Tri', 'tri', 'three, page'), ('hand', 'anda', 'hand, page'), ('kwiin', 'qin', 'queen, page'),
    ('roud', 'rroda', 'road, page'), ('kU.\'man.dR', 'kmandar', 'commander, page (the court drops the first vowel)'),
    ('ed.wRd', 'edguarda', 'Edward, canon Edguarda'), ('wOl.tR', 'gualtar', 'Walter, canon Gualtar'),
    ('pii.tR', 'pidar', 'Peter, the demo'), ('stii.vUn', 'istivon', 'Stephen, the demo'), ('ri.CRd', 'rricharda', 'Richard, the demo'),
    ('luu.si', 'luzi', 'Lucy, the demo'),
    ('kU.\'man.dR', 'komandar', 'commander in Dilihan, the old Izani', {'court': False}),
]

OUTPUTS = [{'culture': 'izani', 'slot': 'given', 'source': 'given'},
           {'culture': 'dilihan', 'slot': 'given', 'source': 'given', 'variant': 'dilihan'}]
