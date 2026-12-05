"""Qori, the Guari's tongue (the Principality of Tiguantin): the Qori tab of lore/tongues-of-krator.html, written since the thin
Tiguantin rules (tools/names/tongues/tiguantin.py, PROPOSAL-NAMES.md section 3.6: "redone when the tongue is written").

The rules are tools/names/qori.py's `qori()`, which the tab's "From English" table checks (that file also writes kits/guari/names.json);
this module only carries the shared respelling (tools/names/source/README.md) into that file's convention and calls it, so the rules
live in one place. In order (qori.py):
  1. h lost at the start; qu (kw) is the uvular q; ch, zh, j are ch; th, dh > t; sh > s; ng > n; c, k > k; z > s.
  2. Voiced stops unvoiced, f > p, v > w.
  3. An unstressed final -er (-ar) is a; an unstressed final -it, -et is a; s before a stop at the start lost; r or l after a first stop lost.
  4. Three vowels: aa > a, ee ii > i, oo uu ou > u, ai > ay, ei > i, au > aw, oi > uy; short e > a, o > u.
  5. k before u is q; any cluster but a nasal, liquid, s, y or w before a stop keeps its last consonant; doubles single.
  6. A word ending in anything but n r s y w k q takes an a; i and u are written e and o beside the q.
All of it plain ASCII: Qori has no special letter to type.

Not reproduced: none of the tab's rows (the respelling of each is chosen as qori.py's TABLE has it: American water, iron).
"""
import importlib.util, os, re

_here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_spec = importlib.util.spec_from_file_location('qori_rules', os.path.join(_here, 'qori.py'))
Q = importlib.util.module_from_spec(_spec); _spec.loader.exec_module(Q)

ID = 'qori'
# the shared respelling into qori.py's (the sikau convention: th sh ch ng zh j written out, uh written a, an unstressed -er as ar)
TO = [('Ur', 'er'), ('T', 'th'), ('D', 'dh'), ('S', 'sh'), ('Z', 'zh'), ('C', 'ch'), ('J', 'j'), ('N', 'ng'), ('U', 'a'),
      ('O', 'o'), ('R', 'ar'), ('ea', 'e')]


def respell(r):
    w = r.replace('.', '').replace("'", '')
    for a, b in TO:
        w = w.replace(a, b)
    return w


def wear(r, **opt):
    return Q.qori(respell(r))


TABLE = [
    ('kwo.ri', 'qori', 'quarry: the people, the tongue, the capital (the tab)'), ('paaT', 'pata', 'path (the tab)'),
    ('houm', 'uma', 'home: h lost (the tab)'), ('pUmp', 'pampa', 'pump: a vowel after p (the tab)'),
    ('maar.kit', 'marka', 'market: final -it a (the tab)'), ('Cek', 'chak', 'check (the tab)'), ('DU', 'ta', 'the (the tab)'),
    ('staar', 'tar', 'star: s before a stop lost (the tab)'), ('sUn', 'san', 'sun (the tab)'), ('muun', 'mun', 'moon (the tab)'),
    ('stoun', 'tun', 'stone (the tab)'), ('waa.tR', 'wata', 'water, the American vowel (the tab)'), ('gould', 'qolta', 'gold: k before u is q (the tab)'),
    ('biin', 'pin', 'bean (the tab)'), ('fai.R', 'payar', 'fire (the tab)'), ('roud', 'ruta', 'road (the tab)'), ('rU.nR', 'rana', 'runner (the tab)'),
    ('maun.tin', 'mawntin', 'mountain (the tab)'), ('kiN', 'kin', 'king (the tab)'), ('haus', 'aws', 'house (the tab)'),
    ('nait', 'nayta', 'night (the tab)'), ('ai', 'ay', 'I (the tab)'),
]

OUTPUTS = [{'culture': 'tiguantin', 'slot': 'given', 'source': 'given'}]
