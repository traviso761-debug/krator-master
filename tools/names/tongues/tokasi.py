"""Tok Asi, the tongue of the Arch Tribes (Ol Asi): core/names/PROPOSAL-HILL-ARCH.md section 1 (the owner approved, 2026-12-04:
"the Arch Tribes go towards Papua New Guinea").

English worn the way Tok Pisin wore it, said with a Highland mouth (the general sound of Enga and Huli: open syllables, few clusters,
voiced stops with a nasal before them). The river clans (Ol Rimba) and the crest clans (Ol Ontop) speak it alike. In order:
  1. f > p, v > b, th > t / d, sh ch zh z > s, j kept, ng kept, y kept.
  2. Five vowels: cup and schwa > a, ei > e, ou > o, ur > e, aa > a, ii > i, uu > u, the unstressed -er > a (Peter > Pita).
  3. An r after a vowel, before a consonant or at the end, is lost (dark > dak, war > wo).
  4. At the end: b d g > p t k, j > s, and the d of nd, ld falls (hand > han, gold > gol, bridge > biris, red > ret).
  5. Between vowels the voiced stops take the Highland nasal: b > mb, d > nd, g > ngg (river > rimba, eagle > inggal).
  6. A cluster breaks with the next vowel (an echo vowel); s before a consonant at the start takes i (stone > siton, black > balak).
     A nasal or l before a consonant, and a consonant before y or w, are not broken.
Names: a given name, the father's given name, and the clan, a word with -lain (from line; Tok Pisin's lain is a kin group). A big-man
adds Bikman, earned at the exchange festival; others give an epithet in -pela (from fellow, Tok Pisin's adjective ending).
All plain ASCII: nothing to type.

Some forms come out as real Tok Pisin words (pik, han, gol, sip): the same road gives the same results, as Kulaneva's Finnish names.
Not reproduced: none.
"""
ID = 'tokasi'

import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'ai',
     'oi': 'oi', 'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'o', 'Ur': 'e', 'R': 'a'}
C = {'f': 'p', 'v': 'b', 'T': 't', 'D': 'd', 'S': 's', 'C': 's', 'J': 'j', 'Z': 's', 'z': 's', 'N': 'ng'}
SONOR = ('m', 'n', 'ng', 'l', 'mb', 'nd', 'ngg')


def wear(r, **opt):
    seq = [['V' if k == 'V' else 'C', V[v] if k == 'V' else C.get(v, v)] for k, v, _, _ in tokens(r)]
    # 3. r after a vowel, before a consonant or at the end
    out = []
    for i, (k, v) in enumerate(seq):
        nxt = seq[i + 1] if i + 1 < len(seq) else None
        if k == 'C' and v == 'r' and out and out[-1][0] == 'V' and (nxt is None or nxt[0] == 'C'):
            continue
        out.append([k, v])
    seq = out
    # 4. the end
    if len(seq) > 1 and seq[-1][0] == 'C':
        if seq[-1][1] == 'd' and seq[-2][1] in ('n', 'l'):
            seq.pop()
        elif seq[-1][1] in ('b', 'd', 'g', 'j'):
            seq[-1][1] = {'b': 'p', 'd': 't', 'g': 'k', 'j': 's'}[seq[-1][1]]
    # 5. the Highland nasal between vowels
    for i in range(1, len(seq) - 1):
        if seq[i][0] == 'C' and seq[i][1] in ('b', 'd', 'g') and seq[i - 1][0] == 'V' and seq[i + 1][0] == 'V':
            seq[i][1] = {'b': 'mb', 'd': 'nd', 'g': 'ngg'}[seq[i][1]]
    # 6. clusters
    res = []
    for i, (k, v) in enumerate(seq):
        res.append(v)
        if k == 'C' and i + 1 < len(seq) and seq[i + 1][0] == 'C' and v not in SONOR and seq[i + 1][1] not in ('y', 'w'):
            if v == 's' and i == 0:
                res.append('i')
            else:
                res.append(next((x[1] for x in seq[i + 1:] if x[0] == 'V'), 'a')[0])
    w = ''.join(res)
    for a, b in (('ngng', 'ng'), ('nn', 'n'), ('mm', 'm'), ('ll', 'l'), ('ss', 's'), ('tt', 't'), ('pp', 'p'), ('kk', 'k')):
        w = w.replace(a, b)
    return w


def clan(form):
    """a clan: the word with -lain; a word worn to two letters (de, be) names no clan"""
    return form + '-lain' if len(form) > 2 else ''


def pela(form):
    return form + '-pela'


TABLE = [
    ('fai.R', 'paia', 'fire: f > p, the -er > a'), ('feiT', 'pet', 'faith: ei > e, th > t'), ('Sip', 'sip', 'ship: sh > s'),
    ('pii.tR', 'pita', 'Peter'), ('hUn.tR', 'hanta', 'hunter: cup > a'), ('daark', 'dak', 'dark: r lost'), ('woor', 'wo', 'war: r lost'),
    ('hand', 'han', 'hand: nd > n at the end'), ('gould', 'gol', 'gold: ld > l'), ('briJ', 'biris', 'bridge: j > s at the end, br broken'),
    ('red', 'ret', 'red: d > t at the end'), ('ri.vR', 'rimba', 'river: v > b > mb between vowels'), ('ii.gUl', 'inggal', 'eagle: g > ngg'),
    ('rei.vUn', 'remban', 'raven'), ('stoun', 'siton', 'stone: s + stop at the start takes i'), ('blak', 'balak', 'black: echo vowel'),
    ('stroN', 'sitorong', 'strong'), ('spriN', 'sipiring', 'spring'), ('pig', 'pik', 'pig: g > k at the end'),
    ('to.mUs', 'tomas', 'Thomas'), ('fran.sis', 'paransis', 'Francis'), ('baar.nU.bi', 'banambi', 'Barnaby'), ('tris.tUn', 'tirisatan', 'Tristan'),
    ('kwen.tin', 'kwentin', 'Quentin: kw is not broken'), ('wil.yUm', 'wilyam', 'William'), ('do.nUld', 'donal', 'Donald'), ('os.kR', 'osaka', 'Oscar'),
    ('es.tR', 'esata', 'Esther'), ("vik.'too.ri.U", 'bikotoria', 'Victoria'), ('mei.bUl', 'membal', 'Mabel'), ('on.top', 'ontop', 'on top: Ol Ontop'),
    ('sneik', 'sinek', 'snake'),
]

CANON = {}

OUTPUTS = [{'culture': 'archtribes', 'slot': 'given', 'source': 'given'},
           {'culture': 'archtribes', 'slot': 'clan', 'source': 'words', 'kinds': ['beast', 'earth', 'water', 'plant', 'sky'], 'post': clan},
           {'culture': 'archtribes', 'slot': 'epithet', 'source': 'words', 'kinds': ['quality', 'colour'], 'post': pela}]
