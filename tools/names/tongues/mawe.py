"""Mã-wè, the Eternian subjects' speech, as the owner revised it (core/simulation/PROPOSAL-NAMES.md section 3.3, "The Eternal State":
worn as Latin wore to French, one or two syllables a word). VARIANTS['farside'] adds Farside's clicks.

The rules, in order:
 1. The stressed syllable stays; every syllable before it is lost (Elizabeth > Li-, Rebecca > Be-).
 2. One syllable after it stays as a quiet -e: its vowel and its closing consonants go (paper > pèpe, water > wòte, Peter > Pite);
    the rest of the word is lost. If no consonant stands before that syllable's vowel, the -e goes too (giant > za, Owen > Ò).
 3. Between the stressed vowel and the quiet -e one consonant stays, or a cluster with l or r (Catherine > Katre): an r after the
    vowel goes (Parker > Pake); l + y > y and n + y > n (William > Wiye, Daniel > Dane); a w or y after a consonant goes
    (Edward > Ède); an l before another consonant > u (Albert > Aube), a nasal before one nasalises the vowel (Johnson > Zõse);
    of what is left the last consonant stays.
 4. With no syllable after it, the final consonants go (ship > si, good > gu, Smith > Èmi), an r with them (war > wò); but a final l
    > u (gold > gou, Hall > Hòu, sail > sèu; the long o before l is a close o: gold > gou, not gòu), a final n, m, ng > a nasal vowel (sun > sõ, man > mã, King > Kĩ), and a single final
    z or v stays before a quiet -e (Rose > Ròze).
 5. s + a consonant at the start > è- (star > èta, Smith > Èmi, Stephen > Ètive); other onset clusters with l and r stay
    (Brown > Brã); a y after an onset consonant goes.
 6. th > t, d; sh, ch > s; j > z (thing > tĩ, Richard > Rise, Joseph > Zòze).
 7. Vowels: day, bed, word, where > è; sky, high, eye, now > a; sun, son > o; go, home, all, war, lot > ò; see, sit > i;
    you, good > u. A nasal vowel: ã ẽ ĩ õ ũ.
Farside (VARIANTS['farside']; the tongues page, "Farside", and the demo): cl, tl > x (the lateral click); t > c (the dental click),
k > q (the palatal click), anywhere in the word as the demo has it (Pice, Wòqe); b, d at the start of a word drawn inward, ɓ ɗ.

Not reproduced: Lise (Elizabeth: the rules give Lize, as Ròze and Zòze keep their z); Marge (Margaret: rule 3 gives Magre) and
marke (market, section 3.3: rule 3 drops the r after the vowel, as Pake and Kate do; the rules give make); Robe (Robert: the lot vowel
is ò by rule 7, as Tòme; the rules give Ròbe; Farside Robe too); Ane (Anne: one syllable, so ã by rule 4); Ète (State: rule 7 gives
ètè); every word of the page's old "Worn to the bone" table that the revision changed (market > ma, star > ta, sky > ka).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import syl, tokens  # noqa: E402

ID = 'mawe'
V = {'a': 'a', 'e': 'è', 'i': 'i', 'o': 'ò', 'u': 'u', 'U': 'o', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'è', 'ai': 'a', 'oi': 'ò',
     'au': 'a', 'ou': 'ò', 'ea': 'è', 'oo': 'ò', 'O': 'ò', 'Ur': 'è', 'R': 'è'}
C = {'T': 't', 'D': 'd', 'S': 's', 'C': 's', 'J': 'z', 'Z': 'z', 'N': 'N'}
NASAL = {'a': 'ã', 'è': 'ẽ', 'e': 'ẽ', 'i': 'ĩ', 'o': 'õ', 'ò': 'õ', 'u': 'ũ'}
NAS = ('n', 'm', 'N')


def parts(toks, si):
    """(onset, vowel, coda) of syllable si"""
    on, v, co = [], None, []
    for k, val, s, _ in toks:
        if s != si:
            continue
        if k == 'V':
            v = val
        elif v is None:
            on.append(C.get(val, val))
        else:
            co.append(C.get(val, val))
    return on, v, co


def wear(r, farside=False):
    toks = tokens(r)
    sy = syl(r)
    s = next(i for i, p in enumerate(sy) if p[1])
    on, v, co = parts(toks, s)
    pre = ''
    if len(on) > 1 and on[0] == 's':                                  # 5. star > èta
        pre, on = 'è', on[1:]
    on = [c for j, c in enumerate(on) if not (c == 'y' and j > 0)]
    vow = 'o' if (v == 'ou' and co[:1] == ['l']) else V[v]
    if s + 1 < len(sy):                                               # 2.-3. the quiet -e
        on2, _, _ = parts(toks, s + 1)
        co = [c for c in co if c != 'r']
        if not co and not on2:
            mid, tail = [], ''
        else:
            if co and on2 and co[-1] == 'l' and on2[0] == 'y':
                co = co[:-1]
            if co and on2 and co[-1] == 'n' and on2[0] == 'y':
                on2 = on2[1:]
            on2 = [c for j, c in enumerate(on2) if not (j > 0 and c in ('w', 'y'))]
            if co and on2 and on2[0] in ('w', 'y'):
                on2 = on2[1:]
            mid = co + on2
            while len(mid) > 1 and mid[0] in ('l',) + NAS and len(co) > 0:
                vow = vow + 'u' if mid[0] == 'l' else NASAL.get(vow, vow)
                co = co[1:]
                mid = mid[1:]
            if len(mid) >= 2 and mid[-1] in ('l', 'r'):
                mid = mid[-2:]
            else:
                mid = mid[-1:]
            tail = 'e' if mid or on2 else ''
        w = pre + ''.join(on) + vow + ''.join(mid) + tail
    else:                                                             # 4. no syllable after it
        co = [c for c in co if c != 'r']
        if len(co) == 1 and co[0] in ('z', 'v'):
            w = pre + ''.join(on) + vow + co[0] + 'e'
        elif co and co[0] == 'l':
            w = pre + ''.join(on) + vow + 'u'
        elif co and co[0] in NAS:
            w = pre + ''.join(on) + NASAL.get(vow, vow)
        else:
            w = pre + ''.join(on) + vow
    w = w.replace('N', 'n')
    if farside:
        w = w.replace('kl', 'x').replace('tl', 'x').replace('t', 'c').replace('k', 'q')
        if w[:1] == 'b':
            w = 'ɓ' + w[1:]
        elif w[:1] == 'd':
            w = 'ɗ' + w[1:]
    return w


VARIANTS = {'farside': {'farside': True}}
CANON = {}

F = {'farside': True}
TABLE = [
    ('wO.tR', 'wòte', 'water, section 3.3'), ('pei.pR', 'pèpe', 'paper, section 3.3'), ('staar', 'èta', 'star, section 3.3'),
    ('man', 'mã', 'man, page'), ('sUn', 'sõ', 'sun, page'), ('siN', 'sĩ', 'sing, page'), ('ten', 'tẽ', 'ten, page'), ('Sip', 'si', 'ship, page'),
    ('gud', 'gu', 'good, page'), ('gould', 'gou', 'gold, page'), ('wel', 'wèu', 'well, page'), ('seil', 'sèu', 'sail, page'),
    ('woor', 'wò', 'war, page'), ('door', 'dò', 'door, page'), ('TiN', 'tĩ', 'thing, page'), ('Ciif', 'si', 'chief, page'),
    ('Jai.Unt', 'za', 'giant, page'), ('dei', 'dè', 'day, page'), ('wUrd', 'wè', 'word, page'), ('wear', 'wè', 'where, page'),
    ('hai', 'ha', 'high, page'), ('gou', 'gò', 'go, page'), ('sii', 'si', 'see, page'), ('yuu', 'yu', 'you, page'),
    ('smiT', 'èmi', 'Smith, demo'), ('wud', 'wu', 'Wood, demo'), ('lii', 'li', 'Lee, demo'), ('kiN', 'kĩ', 'King, demo'), ('yUN', 'yõ', 'Young, demo'),
    ('tei.lR', 'tèle', 'Taylor, demo'), ('braun', 'brã', 'Brown, demo'), ('griin', 'grĩ', 'Green, demo'), ('wait', 'wa', 'White, demo'),
    ('hOl', 'hòu', 'Hall, demo'), ('moor', 'mò', 'Moore, demo'), ('paar.kR', 'pake', 'Parker, demo'), ('wO.kR', 'wòke', 'Walker, demo'),
    ('kaar.tR', 'kate', 'Carter, demo'), ('bei.kR', 'bèke', 'Baker, demo'), ('fi.SR', 'fise', 'Fisher, demo'),
    ('pii.tR', 'pite', 'Peter, demo'), ('ed.wRd', 'ède', 'Edward, demo'), ('to.mUs', 'tòme', 'Thomas, demo'), ('dan.yUl', 'dane', 'Daniel, demo'),
    ('ri.CRd', 'rise', 'Richard, demo'), ('wil.yUm', 'wiye', 'William, demo'), ('Jou.zUf', 'zòze', 'Joseph, demo'),
    ('stii.vUn', 'ètive', 'Stephen, demo'), ('kaT.rin', 'katre', 'Catherine, demo'), ('he.lUn', 'hèle', 'Helen, demo'),
    ('mea.ri', 'mère', 'Mary, demo'), ('rouz', 'ròze', 'Rose, demo'), ('Joun', 'zõ', 'Joan, demo'),
    ('TaNk', 'cã', 'thank, Farside (cã-yu)', F), ('klan', 'xã', 'clan, Farside', F), ('tuu', 'cu', 'two, Farside', F),
    ('kiN', 'qĩ', 'King, Farside demo', F), ('tei.lR', 'cèle', 'Taylor, Farside demo', F), ('braun', 'ɓrã', 'Brown, Farside demo', F),
    ('kaar.tR', 'qace', 'Carter, Farside demo', F), ('wO.kR', 'wòqe', 'Walker, Farside demo', F), ('pii.tR', 'pice', 'Peter, Farside demo', F),
    ('to.mUs', 'còme', 'Thomas, Farside demo', F), ('dan.yUl', 'ɗane', 'Daniel, Farside demo', F), ('kaT.rin', 'qacre', 'Catherine, Farside demo', F),
    ('seil', 'sèu', 'sail, Farside (sèu qõ)', F), ('taid', 'ca', 'tide, Farside (ca cè)', F),
]

OUTPUTS = [{'culture': 'eternian', 'slot': 'given', 'source': 'given'},
           {'culture': 'eternian', 'slot': 'fam', 'source': 'surnames'},
           {'culture': 'farside', 'slot': 'given', 'source': 'given', 'variant': 'farside'},
           {'culture': 'farside', 'slot': 'fam', 'source': 'surnames', 'variant': 'farside'}]
