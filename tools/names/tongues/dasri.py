"""Dasri, the desert nomads' tongue: English gone Arabic (lore/tongues-of-krator.html, the Dasri and Tabist tab: "Regular differences",
"From English, together", "The Yuni layer", "Names on the record"; core/simulation/PROPOSAL-NAMES.md section 3.4).

The rules, in order (wear(r)); Tabist (tongues/tabist.py) runs the same engine with its own side of each difference:
  1. Consonants: p > b (ship > sib), v > f (Dave > Dafid), g > j (gold > juld), th kept, written th / dh, h > the throaty h-dot
     (horn > hurn), sh and ch > s-caron (much > mas), j kept, ng > nj (thing > thinj) but n before k, g.
  2. Vowels: uh > a (sun > san), -er and the vowel of bird > ar (water > watar, church > sars); lot o > u (dormitory > Dummi), north oo
     > u (horn); the long vowels long: father aa > a-macron (star > istar), see ii > i-macron, food uu and go ou > u-macron (go > ju),
     where ea > a-macron (Sarah); a final i is long (Gary > Jari). Bed e is i in an open syllable (Kevin > Kifin), a in a closed one
     (tent > tant). Diphthongs flatten to ay and aw (house > haws, Shade > Sayd); day ei is ay in a closed syllable and at the end
     (Kate, Grace), a-macron in an open one before a consonant (David > Dafid); law O is aw before l (Paul > Bawl), a-macron elsewhere
     (water). Before another vowel: ai > a-macron + y (fire > fayar), ou > aw (Owen > Awin), ii > iy (Fiona > Fiyuna). An unstressed
     full a in a closed syllable after the first is long (headman > Hadman).
  3. Emphatics by the back vowels: s and t right before a, o, u (long or short; not the diphthongs ay, aw) turn emphatic (sun > s-dot an,
     tent > t-dot ant, water > wa-t-dot-ar), but not t after s (star > istar); k next to a back vowel on either side, or across an r from
     one, is q (camel > qamal, market > marqit, aquifer > aqwifar). d stays plain (Dummi, Dafid, Sayd: the page shows no d-dot).
  4. Two consonants at the start take a vowel before them when the first is s or the second is r (star > istar, Grace > Ijrays); an
     l-cluster stays (please > bliz).

Not reproduced:
  Thumas (Thomas, demo Thūmās): the rules make Thumas; the long u and the long a of -mas are not by these rules (Locus keeps -qus, camel
  -mal short).
  Saymun (Simon, demo Ṣaymūn): the rules make Sayman, uh > a (camel > qamal); and s before ay stays plain (Kayt, Tabist Asaymun).
  Hanna (Hannah, demo Ḥanna): the rules make Ḥana; the double n is the English spelling.
  Bamila (Pamela, demo Bamīla): the rules make Bamala.
  Ijrant (Grant, demo Ijrānṭ) and Kayt (Kate, demo Kayṭ): the rules make Ijrānt and Kayt; the page's tant (tent) keeps a final t plain.
  Luqus (Locus, the page): the rules make Lūqas (uh > a).
  Sarfu (servo, the page): the rules make Ṣarfū; s before the a of ser- turns emphatic by rule 3.
  drink > darnaq (the page, as a verb with yi-): its cluster is broken inside, not before; names take the vowel before (Ijrays).

Decided here, for the owner: d never turns emphatic; ay and aw are not back vowels for the emphatics; e splits i / a by the syllable;
which clusters take a vowel before them (s + consonant and consonant + r; not l-clusters, from blīz).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'dasri'
BACK = ('a', 'ā', 'o', 'u', 'ū')
CONS = {
    'dasri': {'p': 'b', 'v': 'f', 'g': 'j', 'T': 'th', 'D': 'dh', 'h': 'ḥ', 'S': 'š', 'C': 'š', 'J': 'j', 'Z': 'j', 'N': 'nj'},
    'tabist': {'p': 'f', 'v': 'b', 'g': 'g', 'T': 't', 'D': 'd', 'h': 'h', 'S': 'š', 'C': 'š', 'J': 'j', 'Z': 'j', 'N': 'n'},
}
EMPH = {'s': 'ṣ', 't': 'ṭ'}


def _vowel(toks, i, tongue):
    k, v, si, st = toks[i]
    nxt = toks[i + 1] if i + 1 < len(toks) else None
    before_v = nxt is not None and nxt[0] == 'V'
    closed = nxt is not None and nxt[0] == 'C' and nxt[2] == si
    last = nxt is None
    if v == 'a':
        if not st and closed and si > 0:
            return 'ā'                                           # headman > Ḥadmān
        return 'a'
    if v == 'e':
        if tongue == 'tabist':
            nn = toks[i + 2] if i + 2 < len(toks) else None
            return 'a' if (nxt and nxt[1] in 'nm' and nn and nn[0] == 'C') else 'e'      # tent > taṭant, Helen > Tahelent
        return 'a' if closed or last else 'i'                   # tent > ṭant, Kevin > Kifin
    if v == 'i':
        return 'iy' if before_v else ('ī' if last else 'i')
    if v == 'ii':
        return 'iy' if before_v else 'ī'
    if v == 'uu':
        return 'uw' if before_v else 'ū'
    if v == 'ei':
        if before_v:
            return 'āy'
        return 'ay' if (closed or last) else 'ā'                # Kate > Kayṭ, David > Dāfid
    if v == 'ai':
        return 'āy' if before_v else 'ay'                       # fire > fāyar
    if v == 'ou':
        return 'aw' if before_v else 'ū'                        # Owen > Awin, go > jū
    if v == 'O':
        return 'aw' if (nxt and nxt[1] == 'l') else 'ā'          # Paul > Bawl, water > wāṭar
    return {'o': 'u', 'u': 'u', 'U': 'a', 'aa': 'ā', 'oi': 'uy', 'au': 'aw', 'ea': 'ā', 'oo': 'u', 'Ur': 'ar', 'R': 'ar'}[v]


def units(r, tongue='dasri'):
    """the respelling as output units [(kind, text, source)]"""
    toks = tokens(r)
    out = []
    for i, (k, v, si, st) in enumerate(toks):
        if k == 'V':
            s = _vowel(toks, i, tongue)
            if tongue == 'tabist':
                s = s.replace('ā', 'a').replace('ī', 'i').replace('ū', 'u')
            if s.endswith('r') and len(s) == 2:
                out.append(('V', s[0], v)); out.append(('C', 'r', 'r'))
            elif len(s) == 2 and s[1] in 'yw':
                out.append(('D', s, v))                          # a diphthong: never a back vowel
            else:
                out.append(('V', s, v))
        elif v == 'N' and i + 1 < len(toks) and toks[i + 1][1] in ('k', 'g'):
            out.append(('C', 'n', 'n'))                          # Frank, Duncan: n before a velar
        else:
            out.append(('C', CONS[tongue].get(v, v), v))
    # emphatics by the back vowels
    def back(j):
        return 0 <= j < len(out) and out[j][0] == 'V' and out[j][1] in BACK
    res = []
    for j, (k, s, src) in enumerate(out):
        if k == 'C' and src in EMPH and back(j + 1) and not (src == 't' and j > 0 and out[j - 1][2] == 's'):
            s = EMPH[src]
        elif k == 'C' and src == 'k':
            near = back(j - 1) or back(j + 1)
            across = (j > 1 and out[j - 1][1] == 'r' and back(j - 2)) or (j + 2 < len(out) and out[j + 1][1] == 'r' and back(j + 2))
            if near or across:
                s = 'q'
        res.append((k, s, src))
    return res


def stem(r, tongue='dasri'):
    u = units(r, tongue)
    w = ''.join(s for _, s, _ in u)
    if tongue == 'dasri' and len(u) > 1 and u[0][0] == 'C' and u[1][0] == 'C' and (u[0][2] == 's' or u[1][2] == 'r'):
        w = 'i' + w                                              # star > istār, Grace > Ijrays
    return w


NASAL = {'a': 'ą', 'e': 'ę', 'i': 'į', 'o': 'ǫ', 'u': 'ų'}


def free(w):
    """the Free Dasri dialect of Nomad Country (LORE.md 6.8, lore/PLAN-DASRI-SPLIT.md section 2): seven rules worn after the
    Bowl's. 1 the emphatics turn ejective (ṣ ts', ṭ t', q k'); 2 ḥ is a plain h, dh is d (š stays, written sh on the tongues
    page); 3 long vowels are written double; 4 a vowel before a final n is nasal (a long one doubled); 5 l before a consonant
    or at the end is ł; 6 a final t is t'; 7 the Bowl's vowel before a cluster is dropped, but kept before j (Ijrays)."""
    import re
    if len(w) > 2 and w[0] == 'i' and w[1] not in 'aeiouyāīūj' and w[2] not in 'aeiouyāīū':
        w = w[1:]                                                # istār > stār, iqrā > qrā (rule 7)
    w = w.replace('ṣ', "ts'").replace('ṭ', "t'").replace('q', "k'").replace('ḥ', 'h').replace('dh', 'd')
    w = w.replace('ā', 'aa').replace('ī', 'ii').replace('ū', 'uu')
    w = re.sub(r"([aeiou])\1n$", lambda m: NASAL[m.group(1)] * 2, w)
    w = re.sub(r"([aeiou])n$", lambda m: NASAL[m.group(1)], w)
    w = re.sub(r"l(?=[^aeiouy']|$)", 'ł', w)
    w = re.sub(r"t$", "t'", w)
    return w


def wear(r, dialect='bowl'):
    w = stem(r, 'dasri')
    return free(w) if dialect == 'free' else w


TABLE = [
    ('sUn', 'ṣan', 'sun, the page'), ('tent', 'ṭant', 'tent, the page'), ('wO.tR', 'wāṭar', 'water, the page'),
    ('ka.mUl', 'qamal', 'camel, the page'), ('maar.kit', 'mārqit', 'market, the page'), ('Seid', 'šayd', 'Shade, the page'),
    ('haus', 'ḥaws', 'house, the page'), ('hau', 'ḥaw', 'how, the page'), ('mUC', 'maš', 'much, the page'), ('CUrC', 'šarš', 'church, the page'),
    ('staar', 'istār', 'star, the page'), ('Sip', 'šib', 'ship, the page'), ('gould', 'jūld', 'gold, the page'), ('fai.R', 'fāyar', 'fire, the page'),
    ('TiN', 'thinj', 'thing, the page'), ('pliiz', 'blīz', 'please, the page'), ('gou', 'jū', 'go, the page'), ('hoorn', 'ḥurn', 'horn, the page'),
    ('diip', 'dīb', 'deep, the page'), ('hed.man', 'ḥadmān', 'headman, the page'), ('a.kwi.fR', 'aqwifar', 'aquifer, the page writes Aqwīfar (said here with a short i)'),
    ('waar', 'wār', 'war, the overview: the desert said waar, as the Islanders did'),
    ('dom.mi', 'dummī', "Yuni's Dommi, the page: taken with Yuni's double m"), ('lab.bou', 'labbū', "Yuni's Labbo, the page"),
    ('ar.vou', 'arfū', "Yuni's Arvo, the page"), ('ag.gi', 'ajjī', "Yuni's Aggi, the page"),
    ('dei.vid', 'dāfid', 'David, the demo'), ('pii.tR', 'bīṭar', 'Peter, the demo'), ('ga.ri', 'jarī', 'Gary, the demo'),
    ('ha.ri', 'ḥarī', 'Harry, the demo'), ('ou.in', 'awin', 'Owen, the demo'), ('pOl', 'bawl', 'Paul, the demo'), ('ke.vin', 'kifin', 'Kevin, the demo'),
    ('sea.rU', 'ṣāra', 'Sarah, the demo'), ('greis', 'ijrays', 'Grace, the demo'), ('fii.\'ou.nU', 'fiyūna', 'Fiona, the demo'),
    ('ruuT', 'rūth', 'Ruth, the demo'), ('vii.rU', 'fīra', 'Vera, the demo'), ('geil', 'jayl', 'Gail, the demo'), ('houp', 'ḥūb', 'Hope, the demo'),
    # Free Dasri (lore/PLAN-DASRI-SPLIT.md section 2, the proposal's table; Travis, 2026-12-14)
    ('sUn', "ts'ą", 'sun, Free Dasri', {'dialect': 'free'}), ('wO.tR', "waat'ar", 'water, Free Dasri', {'dialect': 'free'}),
    ('ka.mUl', "k'amał", 'camel, Free Dasri', {'dialect': 'free'}), ('tent', "t'ant'", 'tent, Free Dasri', {'dialect': 'free'}),
    ('hed.man', 'hadmąą', 'headman, Free Dasri', {'dialect': 'free'}), ('kraa', "k'raa", 'crow, Free Dasri', {'dialect': 'free'}),
    ('sOft', "ts'aaft'", 'soft, Free Dasri', {'dialect': 'free'}), ('brou.kUn', "bruuk'ą", 'broken, Free Dasri', {'dialect': 'free'}),
    ('staar', 'staar', 'star, Free Dasri', {'dialect': 'free'}), ('greis', 'ijrays', 'Grace, Free Dasri (the vowel kept before j)', {'dialect': 'free'}),
    ('pii.tR', "biit'ar", 'Peter, Free Dasri', {'dialect': 'free'}), ('dei.vid', 'daafid', 'David, Free Dasri', {'dialect': 'free'}),
]

CANON = {}

VARIANTS = {'free': {'dialect': 'free'}}

OUTPUTS = [{'culture': 'dasri', 'slot': 'given', 'source': 'given'},
           {'culture': 'dasri_free', 'slot': 'given', 'source': 'given', 'variant': 'free'}]
