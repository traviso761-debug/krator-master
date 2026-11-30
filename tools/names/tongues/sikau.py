"""Sikau, the Islanders' tongue (lore/tongues-of-krator.html, the Islander tab). East shore by default; VARIANTS['west'] is Hikau.

The rules are tools/names/sikau.py's (which writes the hamlets' names), run on the shared respelling: the respelling is turned into that
script's convention (uh written a, ee / ii long i, ar for an unstressed -er) and its sikau() does the rest. The west shore keeps h and k,
turns every s into h and every l into r, and has no catch.
"""
import os, re, sys
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, HERE)
from tongue import tokens  # noqa: E402
import sikau as _sk  # noqa: E402  tools/names/sikau.py

ID = 'sikau'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'aa', 'ii': 'ee', 'uu': 'uu', 'ei': 'ei', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'ou', 'ea': 'ea', 'oo': 'oo', 'O': 'o', 'Ur': 'aa', 'R': 'ar'}
C = {'T': 'th', 'D': 'th', 'S': 'sh', 'Z': 'zh', 'C': 'ch', 'J': 'j', 'N': 'ng'}


def respell(r):
    """the shared respelling in tools/names/sikau.py's own convention"""
    return ''.join(V[v] if k == 'V' else C.get(v, v) for k, v, _, _ in tokens(r))


def wear(r, west=False):
    w = respell(r)
    if not west:
        return _sk.sikau(w)
    # the west shore: h kept (protected from sikau()'s h loss), k kept between vowels, s > h, l > r, ng > n
    w = w.replace('h', 'H')
    out = _sk.sikau(w.replace('H', 'ħ'))                     # a stand-in letter sikau() leaves alone
    out = out.replace('ħ', 'h').replace('ʻ', 'k').replace('s', 'h').replace('l', 'r').replace('ñ', 'n')
    return out


VARIANTS = {'west': {'west': True}}

TABLE = [
    ('gud', 'kutu', 'good, page'), ('boun', 'pono', 'bone, page'), ('gould', 'kolo', 'gold, page'), ('staar', 'tā', 'star, page'),
    ('stoun', 'tono', 'stone, page'), ('skai', 'kai', 'sky, page'), ('Trii', 'tī', 'three, page'), 
    ('ai.lUnd', 'ailana', 'island, page'), ('hand', 'ana', 'hand, page'), ('sUn', 'sana', 'sun, page'), ('Sip', 'sipi', 'ship, page'),
    ('muun', 'mūnu', 'moon, page'), ('taid', 'tai', 'tide, page'), ('nait', 'nai', 'night, page'), ('seil', 'sei', 'sail, page'),
    ('kiN', 'kiñi', 'king, page'), ('maar.kit', 'māʻiti', 'market, page'), ('waar', 'vā', 'war, page: the Islanders said waar'),
    ('sii', 'hī', 'sea, west', {'west': True}), ('gould', 'koro', 'gold, west', {'west': True}), ('kiN', 'kini', 'king, west', {'west': True}),
    ('maar.kit', 'mākiti', 'market, west', {'west': True}),
]

OUTPUTS = [{'culture': 'islanders', 'slot': 'word', 'source': 'words', 'kinds': ['sky', 'earth', 'water', 'plant', 'beast', 'quality', 'colour', 'virtue']},
           {'culture': 'islanders_w', 'slot': 'word', 'source': 'words', 'variant': 'west', 'kinds': ['sky', 'earth', 'water', 'plant', 'beast', 'quality', 'colour', 'virtue']}]
