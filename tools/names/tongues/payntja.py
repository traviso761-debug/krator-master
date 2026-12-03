"""Payntja-Tuka, the Painted Men's tongue: English gone Pama-Nyungan and lowland Amazonian (lore/tongues-of-krator.html, the
Payntja-Tuka tab, "From English: zero fricatives, retroflex tongue, open echo" and "Three vowels, Amazonian nasalization").

The rules, in order:
1. Three vowels: e > i (red > rrita), but a before a nasal (men > mãna); o, ou and oo > u (stone > tjũna, gold > kurlta, horn > yurna);
   the cup vowel > a (blood > pulata, come > kãma), u after tj (sun > tjũna); the thought vowel > u before k, g (talk > tuka, walk >
   wuka), a elsewhere (salt > tjarlta, water > watjarra); aa > a; ea > a; ei > iy (lake > liyka), i before n or m (rain > rrĩna);
   ai > ay (high > yay, fire > payarra); au > aw (how > yawu); oi > uy; -er > arr (fire > payarra); the bird vowel > ur. A long ii, uu
   stays (please > puliitja) but shortens before r and at the end (here > yirra, tree > tirri).
2. No fricatives: s, sh, z, zh, th (thin), ch, j > tj (sun > tjun-, ship > tjipa, thing > tjinga, please > puliitja); st- at the start
   > tj (star > tjarra, stone > tjũna); th (this) > t; f > p (fire > payarra, cliff > kulipa); v > w between vowels, p elsewhere;
   one stop series: b, d, g > p, t, k (gold > kurlta, good > kuta); h at the start > y (high > yay, hand > yanta), lost elsewhere;
   r > rr (red > rrita, war > warra); ng > ng; t before -er > tj (water > watjarra).
3. Clusters at the start split: a consonant + l takes u (cliff > kulipa, blood > pulata, please > puliitja), + r takes i (tree > tirri),
   tj + another consonant takes i.
4. l or r before t, d, n: rlt, rt, rn (gold > kurlta, salt > tjarlta, horn > yurna); -nd > -nt (hand > yanta, wind > winta); -nk > ngk
   (thank > tjangka); a final -st > tj; nasal + stop clusters stay (camp > kampa).
5. A stressed vowel before a final n or m is nasal (stone > tjũna, men > mãna, come > kãma, rain > rrĩna).
6. Every word ends in a vowel: a final consonant takes an echo -a (cliff > kulipa, red > rrita), -u after w (how > yawu); y ends a word
   as it is (high > yay).

Decided here (the page does not settle it): the echo is a everywhere but after w (the page writes -a / -i / -u and shows only a and
how > yawu); the thought vowel split by a following k; u for the cup vowel after tj only (sun, against come, one, blood); t before -er
> tj (from water > watjarra); other clusters at the start split with i after tj, u otherwise; o > u.

Not reproduced:
- sun > tjun (the page gives tjũna too, and the demo has Tjun): the rules give tjũna, the stressed -n nasalised.
- river > rriwa: -er gives arr everywhere else (fire, water); the rules give rriwarra.
- farewell > parrawila: an a slipped in after rr (market > marrkita has none); the rules give parrwila.
- paint > payntja: ei > ay and nt > ntj only here; the tongue's own name, coined.
- stranger > tjirranja: the j > nj; the rules give tjirrantjarra.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'payntja'
V = {'a': 'a', 'e': 'i', 'i': 'i', 'o': 'u', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'ii', 'uu': 'uu', 'ei': 'iy', 'ai': 'ay',
     'oi': 'uy', 'au': 'aw', 'ou': 'u', 'ea': 'a', 'oo': 'u', 'O': 'a', 'Ur': 'ur'}
C = {'s': 'tj', 'S': 'tj', 'z': 'tj', 'Z': 'tj', 'T': 'tj', 'C': 'tj', 'J': 'tj', 'D': 't', 'f': 'p', 'b': 'p', 'd': 't', 'g': 'k',
     'r': 'rr', 'N': 'ng'}
NASAL = {'a': 'ã', 'i': 'ĩ', 'u': 'ũ'}
STOPS = set(['p', 't', 'k', 'tj'])


def wear(r):
    toks = tokens(r)
    n = len(toks)
    s = []                                        # [kind, text, stressed]
    for i, (k, v, si, st) in enumerate(toks):
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        if k == 'V':
            if v == 'R':
                s += [['V', 'a', st], ['C', 'rr', 0]]
            elif v == 'Ur':
                s += [['V', 'u', st], ['C', 'r', 0]]
            elif v == 'U' and s and s[-1][1] == 'tj':
                s.append(['V', 'u', st])
            elif v == 'e' and nxt and nxt[1] in ('m', 'n'):
                s.append(['V', 'a', st])
            elif v == 'ei' and nxt and nxt[1] in ('m', 'n'):
                s.append(['V', 'i', st])
            elif v == 'O':
                s.append(['V', 'u' if nxt and nxt[1] in ('k', 'g') else 'a', st])
            elif v in ('ii', 'uu') and (nxt is None or nxt[1] == 'r' or nxt[1] == 'R'):
                s.append(['V', v[0], st])
            else:
                s.append(['V', V[v], st])
        else:
            if v == 'h':
                if i == 0:
                    s.append(['C', 'y', st])
                continue
            if v == 't' and nxt and nxt[1] == 'R':
                s.append(['C', 'tj', st]); continue
            if v == 'v':
                between = prev and prev[0] == 'V' and nxt and nxt[0] == 'V'
                s.append(['C', 'w' if between else 'p', st]); continue
            if v == 't' and i == 1 and toks[0][1] == 's':
                continue                                              # st- > tj
            if v == 'r' and nxt and nxt[1] in ('t', 'd', 'n'):
                s.append(['C', 'r', st]); continue
            if v == 'l' and nxt and nxt[1] in ('t', 'd'):
                s.append(['C', 'rl', st]); continue
            if v == 'k' and prev and prev[1] == 'N':
                s[-1][1] = 'ng'; s.append(['C', 'k', st]); continue
            s.append(['C', C.get(v, v), st])
    # a final -st > tj
    if len(s) > 2 and s[-1][1] == 't' and s[-2][1] == 'tj':
        s.pop()
    # 3. clusters at the start
    if len(s) > 1 and s[0][0] == 'C' and s[1][0] == 'C':
        sec = s[1][1]
        vow = 'u' if sec == 'l' else 'i' if sec in ('rr', 'r') or s[0][1] == 'tj' else 'u'
        s.insert(1, ['V', vow, 0])
        if len(s) > 3 and s[2][0] == 'C' and s[3][0] == 'C':             # str-, spr-: the second pair splits too
            s.insert(3, ['V', 'i' if s[3][1] == 'rr' else 'u', 0])
    # 5. a stressed vowel before a final n or m
    if len(s) > 1 and s[-1][1] in ('n', 'm') and s[-2][0] == 'V' and s[-2][2] and s[-2][1] in NASAL:
        s[-2][1] = NASAL[s[-2][1]]
    # 6. the echo vowel
    w = ''.join(x[1] for x in s)
    if w.endswith('w'):
        w += 'u'
    elif s[-1][0] == 'C' and not w.endswith('y'):
        w += 'a'
    return w


TABLE = [
    ('staar', 'tjarra', 'star, page'), ('Sip', 'tjipa', 'ship, page'), ('stoun', 'tjũna', 'stone, page'), ('TiN', 'tjinga', 'thing, page'),
    ('pliiz', 'puliitja', 'please, page'), ('fai.R', 'payarra', 'fire, page'), ('klif', 'kulipa', 'cliff, page'), ('tOk', 'tuka', 'talk, page'),
    ('gould', 'kurlta', 'gold, page'), ('gud', 'kuta', 'good, page'), ('blUd', 'pulata', 'blood, page'), ('hai', 'yay', 'high, page'),
    ('hand', 'yanta', 'hand, page'), ('hiir', 'yirra', 'here, page'), ('hau', 'yawu', 'how, page'),
    ('waar', 'warra', 'war, page: said waar, as the spelling has it'), ('wO.tR', 'watjarra', 'water, page'), ('trii', 'tirri', 'tree, page'),
    ('sOlt', 'tjarlta', 'salt, page'), ('maar.kit', 'marrkita', 'market, page'), ('hoorn', 'yurna', 'horn, page'), ('men', 'mãna', 'men, page'),
    ('kUm', 'kãma', 'come, page'), ('wUn', 'wãna', 'one, page'), ('rein', 'rrĩna', 'rain, page'), ('sUn', 'tjũna', 'sun, page'),
    ('TaNk', 'tjangka', 'thank, page'), ('kamp', 'kampa', 'camp, page'), ('wind', 'winta', 'wind, page'), ('wOk', 'wuka', 'walk, page'),
    ('leik', 'liyka', 'lake, page'), ('red', 'rrita', 'red, page'), ('lab', 'lapa', 'the lab, page overview (ta lapa)'),
]

OUTPUTS = [{'culture': 'paintedmen', 'slot': 'word', 'source': 'words',
            'kinds': ['sky', 'earth', 'water', 'plant', 'beast', 'body', 'quality', 'colour']}]
