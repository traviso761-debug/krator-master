"""Khaayken, the Yetis' tongue: English gone Siberian (lore/tongues-of-krator.html, the Khaayken tab, "From English").

The rules, in order:
1. Vowels: every diphthong a long vowel (and a glide): ai > aay (high > khaay, ice > aays), ei > ee (lake > lheek), ou > oo (cold >
   qoold), au > uu (council > quunsul), oi > ooy; ea > ee (where > beer); oo and the thought vowel > oo (war > boor, hall > khool);
   aa, ii, uu stay long; the cup vowel stressed > u (sun > suŋ), unstressed > the high vowel in harmony (frozen > pïroozïn), u after
   u or uu (council > quunsul), where an inserted vowel is always ï / i (musk > musïq); -er > ar / er in harmony (fire > paayar); the bird vowel > ör.
2. Consonants: h > kh (high > khaay); f, v > p, b (fire > paayar, chief > chiip); w > b (war > boor); th (both) > t (thing > tiŋ);
   sh > s, ch > ch, ng > ŋ; y at the start > s (you > suu); l at the start > lh (lake > lheek); a final z > s (please > piliis).
3. At the end: -nd and -st lose the stop and lengthen the vowel (land > lhaan, frost > pïroos); -nk > ŋ (thank > taŋ).
4. A final n after a short stressed vowel > ŋ (sun > suŋ, Leng > Lheŋ; but stone > ïstoon, frozen > pïroozïn).
5. Clusters at the edges of a word: s + consonant at the start takes ï- / i- before it (star > ïstaar, snow > ïsnoo); any other
   cluster at the start or the end whose first sound is not l, r, m, n takes ï / i between (please > piliis, three > tiri, musk > musïq,
   ox > oqïs); gold, cold keep -ld.
6. k next to a back vowel > q (cold > qoold, caribou > qaribuu, ox > oqïs), but not after s (sky > ïskaay); t between vowels > a
   catch (water > baa'ar).
Harmony: back a o u ï, front e ö i; an inserted vowel follows the nearest vowel of the word. The clan's -ken (outside the harmony) is
the record's.

Decided here (the page does not settle it): v > b with w; a final z > s; the cup vowel's u (sun > suŋ, musk > musïq) over country's a;
only the edges of a word are broken (gold-root > gooldruut keeps dr); rule 4 reads the page's stone > ïstoon and land > lhaan (n kept
after a long vowel) against sun > suŋ.

Not reproduced:
- the demo's Muuŋ (moon) and Biiŋ (wind): the page keeps n after a long vowel (stone > ïstoon, land > lhaan); the rules give muun, biin.
- clan > kileŋ: the a fronted to e (and harmony then gives the i); the rules give qïlaŋ.
- country > qantïr: the final -y lost and the cup vowel a; Seti (Yeti) keeps both its -i and its t, a joke loan.
- potato > pa'a, sweet > isiit, pykrete > pikiriit, Isteetler: worn further than the rules go.
- three: said Tri (short, as Izani's table has it) to give tiri.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'khaayken'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'aa': 'aa', 'ii': 'ii', 'uu': 'uu', 'ei': 'ee', 'ai': 'aay', 'oi': 'ooy',
     'au': 'uu', 'ou': 'oo', 'ea': 'ee', 'oo': 'oo', 'O': 'oo', 'Ur': 'ör'}
C = {'h': 'kh', 'f': 'p', 'v': 'b', 'w': 'b', 'T': 't', 'D': 't', 'S': 's', 'C': 'ch', 'J': 'j', 'Z': 'z', 'N': 'ŋ'}
BACK = set('aouï')
FRONT = set('eöi')
SON = set('lrmnŋ')
LONG = {'a': 'aa', 'e': 'ee', 'i': 'ii', 'o': 'oo', 'u': 'uu'}


def back(v):
    return v[0] in BACK


def wear(r):
    toks = tokens(r)
    s = []                                     # [kind, text, stressed]; kind V, C, or H (high vowel, set by harmony)
    for i, (k, v, si, st) in enumerate(toks):
        if k == 'V':
            if v == 'R':
                s += [['A', '', 0], ['C', 'r', 0]]
            elif v == 'U':
                s.append(['V', 'u', st] if st else ['H', '', 0])
            else:
                s.append(['V', V[v], st])
        else:
            c = C.get(v, v)
            if i == 0 and v == 'y':
                c = 's'
            s.append(['C', c, st])
    # 3. the end
    if len(s) > 2 and s[-1][0] == 'C' and s[-2][0] == 'C':
        if (s[-2][1], s[-1][1]) in (('n', 'd'), ('s', 't')):
            s.pop()
            if s[-2][0] == 'V' and s[-2][1] in LONG:
                s[-2][1] = LONG[s[-2][1]]
        elif (s[-2][1], s[-1][1]) == ('ŋ', 'k'):
            s.pop()
    if s[-1][1] == 'z':
        s[-1][1] = 's'
    # 4. final n after a short stressed vowel
    if len(s) > 1 and s[-1][1] == 'n' and s[-2][0] == 'V' and s[-2][2] and s[-2][1] in LONG:
        s[-1][1] = 'ŋ'
    # 5. clusters at the edges
    if len(s) > 1 and s[0][1] == 's' and s[1][0] == 'C':
        s.insert(0, ['I', '', 0])
    elif len(s) > 1 and s[0][0] == 'C' and s[1][0] == 'C' and s[0][1] not in SON:
        s.insert(1, ['I', '', 0])
    if len(s) > 2 and s[-1][0] == 'C' and s[-2][0] == 'C' and s[-2][1] not in SON:
        s.insert(len(s) - 1, ['I', '', 0])
    # harmony: the nearest vowel (after, for an inserted vowel at the start)
    for i, x in enumerate(s):
        if x[0] not in ('H', 'A', 'I'):
            continue
        before = [y for y in reversed(s[:i]) if y[0] == 'V']
        after = [y for y in s[i + 1:] if y[0] == 'V']
        near = (before or after)[0][1] if x[0] == 'A' or before else after[0][1] if after else 'a'
        if x[0] == 'A':
            x[1] = 'a' if back(near) else 'e'
        else:
            x[1] = ('u' if x[0] == 'H' and near in ('u', 'uu') else 'ï') if back(near) else 'i'
        x[0] = 'V'
    # 6. q by back vowels, not after s; t between vowels a catch; lh at the start
    for i, x in enumerate(s):
        if x[1] in ('k', 't') and x[0] == 'C':
            prev = s[i - 1] if i else None
            nxt = s[i + 1] if i + 1 < len(s) else None
            if x[1] == 'k' and not (prev and prev[1] == 's') and any(y and y[0] == 'V' and back(y[1]) for y in (prev, nxt)):
                x[1] = 'q'
            elif x[1] == 't' and prev and nxt and prev[0] == 'V' and nxt[0] == 'V':
                x[1] = "'"
    if s[0][1] == 'l':
        s[0][1] = 'lh'
    return ''.join(x[1] for x in s)


TABLE = [
    ('hai', 'khaay', 'high, page'), ('hiir', 'khiir', 'here, page'), ('hould', 'khoold', 'hold, page'), ('hOl', 'khool', 'hall, page'),
    ('kould', 'qoold', 'cold, page'), ('leik', 'lheek', 'lake, page'), ('ais', 'aays', 'ice, page'), ('kaun.sUl', 'quunsul', 'council, page'),
    ('ka.ri.buu', 'qaribuu', 'caribou, page: the i as the spelling has it'), ('pliiz', 'piliis', 'please, page'),
    ('frou.zUn', 'pïroozïn', 'frozen, page'), ('staar', 'ïstaar', 'star, page'), ('snou', 'ïsnoo', 'snow, page'), ('stoun', 'ïstoon', 'stone, page'),
    ('skai', 'ïskaay', 'sky, page'), ('yuu', 'suu', 'you, page'), ('yiir', 'siir', 'year, page'), ('yes', 'ses', 'yes, page'),
    ('land', 'lhaan', 'land, page'), ('fai.R', 'paayar', 'fire, page'), ('Ciif', 'chiip', 'chief, page'),
    ('waa.tR', "baa'ar", 'water, page: said with the a of father'), ('woor', 'boor', 'war, page'), ('wear', 'beer', 'where, page'),
    ('Tri', 'tiri', 'three, page: said short, as in Izani'), ('TaNk', 'taŋ', 'thank, page'), ('TiN', 'tiŋ', 'thing, page'),
    ('riN', 'riŋ', 'ring, page'), ('sUn', 'suŋ', 'sun, page'), ('leN', 'lheŋ', 'Leng, page'), ('mUsk', 'musïq', 'musk, page (musïq-oqïs)'),
    ('oks', 'oqïs', 'ox, page'), ('gould', 'goold', 'gold, page'), ('gould.ruut', 'gooldruut', 'goldroot, page'),
    ('frost', 'pïroos', 'frost, the demo'), ('ruut', 'ruut', 'root, the demo'), ('bear', 'beer', 'bear, the demo'),
]

OUTPUTS = [{'culture': 'khaayken', 'slot': 'word', 'source': 'words', 'kinds': ['sky', 'earth', 'water', 'beast', 'quality', 'place']}]
