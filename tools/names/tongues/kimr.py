"""Kimr tog, the keepers' talk (lore/kimr-tongue.md, section 3 "From English: the regular changes", section 5 "Names").

wear() wears a word as the glossary does (old > owld, keep > kiib); wear(r, small=True) wears it short, as a small name is
(VARIANTS['small']: Krag, Darg, Sdorm, Bold, Kol). The taken names, the clans and the mutation stay the record's.

The rules, in order (section 3's own order):
1. Stress and wear: the first syllable is stressed; an unstressed cup vowel inside a word drops (mammoth > Mamth, people > pibl), or
   is y between two of l, r, m, n (melon > Melyn); an unstressed final vowel is -w after o, -y otherwise (hero > Hirw); -ing > -yn
   (telling > telyn); -er, -or (unstressed) > -r (mother > mwddr, river > rifr).
2. A long vowel in an open syllable shortens when a lost vowel brings two consonants after it (keeper > kipr, people > pibl, sabre >
   sebr); ii shortens before r (spear > sbir, hero > Hirw).
3. p or b after a vowel and before r > m (kipr > Kimr, sebr > Semr, copper > komr).
4. Vowels: the cup vowel, u and oo of pool > w (bull > bwl, sun > swn, good > gwd); ee > ii, ai > ai, ay > ei, ow of out > aw,
   o of old > ow before l (old > owld), o elsewhere (stone > sdon); aa > a (father > ffaddr); the thought and north vowels > o (water
   > woʼr, storm > Sdorm); ea > e (bear > Ber); the bird vowel > yr (burn > Byrn, herd > Hyrd).
5. th > th, dd (tooth > twth, father > ffaddr); f > ff, v > f (five > ffaif, brave > breif, vet > Fed); sh, ch, j as written;
   y > i; ng > ng.
6. sl-, fl-, kl-, pl- > ll- (clan > llan, sloth > Lloth, flint > Llint, club > llwb, clown > llawn).
7. sp, st, sk > sb, sd, sg (spear > sbir, stone > sdon, tusk > twsg, mask > masg).
8. A final p, t, k after a vowel, r or l > b, d, g (keep > kiib, gate > geid, heart > hard, elk > Elg, black > blag); a p or k between
   a vowel and l too (people > pibl); a final z > s (rose > Ros).
9. t before n, l or a syllabic r > ʼ (mountain > mawʼn, water > woʼr, winter > winʼr, daughter > doʼr).
A small name (small=True) is worn short: ii > i, uu > w, oo > o, ou > o everywhere (Kol, Bold, Ros), ei > e; ai, aw stay (Ais).

Decided here (the page does not settle it): what "worn short" does to a small name's vowels (from Darg, Sdorm, Kol, Ros, Bold, and
Ais keeping ai); ou > ow only before l (old > owld against stone > sdon); a final z > s; an unstressed full vowel stays (aurochs >
Awrog keeps its o); the thought vowel > o (water > woʼr); the shortening only in an open syllable (ranger > Reinjr keeps ei).

Not reproduced:
- Wynd (wind): y for i only here (flint > Llint, still > Sdil and grim > Grim keep i); the rules give wind.
- aurochs > Awrog: from the au of the spelling, and the -s "heard as a plural"; respelled au.rok in TABLE.
- fern > Ffern: herd > Hyrd and burn > Byrn give yr for the same vowel; fern is respelled fern (the keepers kept its e).
- counter > Kawntr (the t kept before syllabic r, against winter > winʼr), table > Teibl (ei kept, against sabre > sebr), rhino >
  Rhainw (rh from the spelling), glyptodont > Glib: the glossary's forms, not regular.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'kimr'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'w', 'U': 'w', 'aa': 'a', 'ii': 'ii', 'uu': 'w', 'ei': 'ei', 'ai': 'ai', 'oi': 'oi',
     'au': 'aw', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'o', 'Ur': 'yr'}
C = {'T': 'th', 'D': 'dd', 'f': 'ff', 'v': 'f', 'S': 'sh', 'C': 'ch', 'J': 'j', 'Z': 's', 'N': 'ng', 'y': 'i'}
SHORT = {'ii': 'i', 'ei': 'e', 'ow': 'o'}
SMALL = {'ii': 'i', 'ei': 'e'}
SON = set('lrmn')
VOWELS = set('aeiouwy')


def wear(r, small=False):
    toks = tokens(r)
    n = len(toks)
    s = []                                    # [kind, text, open]: open marks a stressed vowel ending its syllable
    lost = False
    for i, (k, v, si, st) in enumerate(toks):
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        if k == 'C':
            s.append(['C', v, False]); continue
        if si == 0:
            t = 'ow' if v == 'ou' and nxt and nxt[1] == 'l' and not small else V[v]
            if small:
                t = SMALL.get(t, t)
            is_open = nxt is None or nxt[2] != si
            s.append(['V', t, is_open]); continue
        # 1. unstressed
        if v == 'R':
            s.append(['C', 'r', False]); lost = True
        elif i == n - 1:
            s.append(['V', 'w' if v == 'ou' else 'y', False])
        elif v == 'i' and nxt and nxt[1] == 'N':
            s.append(['V', 'y', False])
        elif v == 'U':
            if prev and nxt and prev[1] in SON and nxt[1] in SON:
                s.append(['V', 'y', False])
            else:
                lost = True
        else:
            s.append(['V', V[v], False])
    if len(s) > 1 and s[-1][1] == 'N' and s[-2][1] == 'y':
        s[-1][1] = 'n'                                                  # -ing > -yn
    # 2. a long vowel shortens: open syllable before two consonants (after a lost vowel), and ii before r
    for i, x in enumerate(s):
        if x[0] == 'V' and x[1] in SHORT:
            nx = s[i + 1:i + 3]
            two = len(nx) == 2 and all(y[0] == 'C' for y in nx)
            if (lost and x[2] and two) or (x[1] == 'ii' and nx and nx[0][1] == 'r'):
                x[1] = SHORT[x[1]]
    # 6. sl- fl- kl- pl- > ll-
    if len(s) > 1 and s[0][1] in ('s', 'f', 'k', 'p') and s[1][1] == 'l':
        s[0:2] = [['C', 'll', False]]
    for i, x in enumerate(s):
        if x[0] != 'C':
            continue
        prev = s[i - 1] if i else None
        nxt = s[i + 1] if i + 1 < len(s) else None
        pv = prev is not None and (prev[0] == 'V' or prev[1] in ('r', 'l'))
        if x[1] in ('p', 'b') and nxt and nxt[1] == 'r' and prev and prev[0] == 'V':
            x[1] = 'm'                                                  # 3. kipr > Kimr
        elif x[1] in ('p', 't', 'k') and prev and prev[1] == 's':
            x[1] = {'p': 'b', 't': 'd', 'k': 'g'}[x[1]]                 # 7. sb, sd, sg
        elif x[1] == 't' and nxt and nxt[1] in ('n', 'l', 'r') and prev and (prev[0] == 'V' or prev[1] == 'n'):
            x[1] = 'ʼ'                                                  # 9. the catch
            if prev[1] == 'n' and nxt[1] == 'n':
                prev[1] = ''                                            # mountain > mawʼn
        elif x[1] in ('p', 't', 'k') and pv and (nxt is None or (nxt[1] == 'l' and prev[0] == 'V')):
            x[1] = {'p': 'b', 't': 'd', 'k': 'g'}[x[1]]                 # 8. kiib, pibl
        elif x[1] == 'z' and nxt is None:
            x[1] = 's'
        else:
            x[1] = C.get(x[1], x[1])
    return ''.join(x[1] for x in s)


VARIANTS = {'small': {'small': True}}

TABLE = [
    ('ma.mUT', 'mamth', 'mammoth, section 3 (Mamth)'), ('hii.rou', 'hirw', 'hero, section 3 (Hirw)'), ('me.lUn', 'melyn', 'melon, section 3'),
    ('au.rok', 'awrog', 'aurochs, section 3 (Awrog): the au of the spelling, the -s heard as a plural and lost'),
    ('mU.DR', 'mwddr', 'mother, section 3'), ('kle.vR', 'llefr', 'clever, section 3'), ('ri.vR', 'rifr', 'river, section 3'),
    ('kii.pR', 'kimr', 'keeper, section 3 (Kimr)'), ('pii.pUl', 'pibl', 'people, section 3'), ('sei.bR', 'semr', 'sabre, section 3 (Semr)'),
    ('ko.pR', 'komr', 'copper, section 3'), ('bul', 'bwl', 'bull, section 3'), ('blUd', 'blwd', 'blood, section 3'), ('sUn', 'swn', 'sun, section 3'),
    ('gud', 'gwd', 'good, section 3'), ('miit', 'miid', 'meat, section 3'), ('fai.R', 'ffair', 'fire, section 3'), ('geit', 'geid', 'gate, section 3'),
    ('aut', 'awd', 'out, section 3'), ('ould', 'owld', 'old, section 3'), ('tuuT', 'twth', 'tooth, section 3'), ('faa.DR', 'ffaddr', 'father, section 3'),
    ('faiv', 'ffaif', 'five, section 3'), ('breiv', 'breif', 'brave, section 3'), ('vet', 'fed', 'vet, section 3 (Fed)'), ('klan', 'llan', 'clan, section 3'),
    ('sloT', 'lloth', 'sloth, section 3'), ('flint', 'llint', 'flint, section 3'), ('klUb', 'llwb', 'club, section 3'), ('klaun', 'llawn', 'clown, section 3'),
    ('spiir', 'sbir', 'spear, section 3'), ('stoun', 'sdon', 'stone, section 3'), ('tUsk', 'twsg', 'tusk, section 3'), ('mask', 'masg', 'mask, section 3'),
    ('kiip', 'kiib', 'keep, section 3'), ('teik', 'teig', 'take, section 3'), ('haart', 'hard', 'heart, section 3'), ('elk', 'elg', 'elk, section 3'),
    ('blak', 'blag', 'black, section 3'), ('maun.tUn', 'mawʼn', 'mountain, section 3'), ('wO.tR', 'woʼr', 'water, section 3'),
    ('win.tR', 'winʼr', 'winter, section 3'), ('dO.tR', 'doʼr', 'daughter, section 3'), ('o.fR.iN', 'offryn', 'offering, section 3'),
    ('te.liN', 'telyn', 'telling, section 3'), ('tUs.kR', 'twsgr', 'tusker, glossary (Twsgr)'), ('dai.R', 'dair', 'dire (wolf), glossary (Dair)'),
    ('bear', 'ber', 'bear, glossary (Ber)'), ('woor.dUn', 'wordn', 'warden, section 5 (y Wordn)'), ('taun', 'tawn', 'town, section 5'),
    ('rein.JR', 'reinjr', 'ranger, section 5 (y Reinjr)'),
    ('krag', 'krag', 'crag, small name', {'small': True}), ('daark', 'darg', 'dark, small name', {'small': True}),
    ('stoorm', 'sdorm', 'storm, small name', {'small': True}), ('flint', 'llint', 'flint, small name', {'small': True}),
    ('fern', 'ffern', 'fern, small name: the keepers kept its e', {'small': True}), ('bUrn', 'byrn', 'burn, small name', {'small': True}),
    ('koul', 'kol', 'coal, small name', {'small': True}), ('rouz', 'ros', 'rose, small name', {'small': True}),
    ('ais', 'ais', 'ice, small name', {'small': True}), ('grim', 'grim', 'grim, small name', {'small': True}),
    ('bould', 'bold', 'bold, small name', {'small': True}), ('hUrd', 'hyrd', 'herd, small name', {'small': True}),
    ('stil', 'sdil', 'still, small name', {'small': True}),
]

OUTPUTS = [{'culture': 'kimr', 'slot': 'small', 'source': 'words', 'variant': 'small',
            'kinds': ['sky', 'earth', 'plant', 'quality', 'colour', 'place']}]
