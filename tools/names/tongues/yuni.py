"""Yuni speech: Australian a thousand years on (lore/tongues-of-krator.html, "Yuni speech" and the overview's "One word, twenty-eight
roads"; core/simulation/PROPOSAL-NAMES.md section 3.4).

The sound changes, in order (wear(r) with no clip: a word said whole):
  1. Vowels slide: day ei > ai, high ai > oi, no ou > au (but ou before l > o: gold > gol'), now au > au; uh U > a, -er R > a,
     father aa > a, see ii > i, food uu > u, law O > o, north oo > o, where ea > e, bird Ur > e.
  2. r is lost after a vowel (star > sta, war > wo); an r between vowels stays.
  3. th (T, D) is t, d at the start of a word (thing > ting); elsewhere it is written th, as on the walls (Smith > Smitho).
     sh ch j ng are written sh ch j ng.
  4. A diphthong in i before a vowel ends in y (fire > foya), one in u ends in w.
  5. t between vowels is d (Kate > Kaidi); a final t is lost (mate > mai) and a final d is a catch, written ' (gold > gol').

The clip (wear(r, clip='o' | 'i' | 'sur')): a name is clipped the Australian way and given -o or -i.
  1. The clip starts at the first syllable, unless that syllable is unstressed and weak (open, with the vowel U or i, or open onto
     another vowel): then at the stressed one (Michelle > Shelli, Belinda > Linni, Elizabeth > Lizzi; but Victoria > Vikki).
  2. It keeps that syllable's onset and vowel and the one consonant right after the vowel. An l before a stop or f, v takes that
     consonant too (Wilkinson > Wilko, Albert > Albo); ng before k is nk.
  3. An r between vowels or at the end makes the whole ending -zza, for either sex (Darren > Dazza, Sharon > Shazza, Gary > Gazza,
     Moore > Mozza); an r lost before a consonant (Martin) is skipped and the consonant after it taken. An s or z is -zz- (Bruce > Bruzzo, Oscar > Ozzo).
  4. After a short vowel (a e i o u, uh) a plain consonant doubles (Robbo, Kevvo, Kello); after a long vowel or diphthong it does not
     (Stivo, Kaidi, Jaini). sh ch th ng j never double.
  5. The ending goes by sound, not sex (the owner, 2026-11-30): -i after a front stressed vowel (i, ii, e, ei), -o otherwise
     (VARIANTS 'sound'); a surname -o (VARIANTS 'sur'). The by-sex variants 'm' and 'f' remain.
     With no consonant to keep, the ending follows the vowel with a glide (Guy > Goyo).
  Then the sound changes above run on the clip (Kate > kait + i > Kaidi).

Not reproduced (the demo's hand forms, core/names/30-names-cultures.js):
  Mikki (Michael): the rules make Moiko; Mikki is the Ancients' own pet form Mick, with -i on a man.
  Wainno (Wayne): the rules make Waino; no consonant doubles after a diphthong (Jaini, Kaidi, Daivo).
  Shilo (Sheila): the rules make Shili; a woman's clip takes -i.
  Traici (Tracy): the rules make Traizzi; the c is the English spelling.
  Belli (Belinda): the rules make Linni (the weak first syllable is skipped, as in Shelli); Belli is the English spelling's Bel-.
  Thommo, Johnno, Jonesy, Brownie, Davo, Macca (surnames): the rules make Tommo, Jonno, Jauno, Brauno, Daivo, Makko. The demo spells
  them the English way (Th-, -ohn-, -ones-, -own-), and Davo keeps the English a where the demo's own given Daivo (Dave) slides it.
  Servo, Arvo, Dommi (dormitory), Gdai (the page's Yuni layer): Australian slang, not sound changes (the r of Servo and Arvo should be
  lost; Dommi doubles after the long vowel of dorm).

Decided here, for the owner: the -o / -i choice goes by sex (the demo's men take -o, its women -i, but for Mikki and Shilo); th is
t / d only at a word's start (the page has thing > ting; the demo has Smitho); a final t is lost but a final d is a catch (the page
has mai, Vol and gol'); s and z double to -zz- as r makes -zza.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'yuni'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'ai', 'ai': 'oi', 'oi': 'oi',
     'au': 'au', 'ou': 'au', 'ea': 'e', 'oo': 'o', 'O': 'o', 'Ur': 'e', 'R': 'a'}
SHORT = {'a', 'e', 'i', 'o', 'u', 'U'}
C = {'S': 'sh', 'Z': 'zh', 'C': 'ch', 'J': 'j', 'N': 'ng'}
DOUBLE = set('bdfgklmnptvz')


def _cons(v, first):
    if v in 'TD':
        return ('t' if v == 'T' else 'd') if first else 'th'
    return C.get(v, v)


def _say(toks, start_word=True):
    """the sound changes on a run of tokens: [(kind, value)] -> spelled string"""
    out = []
    n = len(toks)
    for i, (k, v) in enumerate(toks):
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        if k == 'V':
            s = V[v]
            if v == 'ou' and nxt and nxt[1] == 'l':
                s = 'o'                                          # gold > gol'
            if nxt and nxt[0] == 'V':
                if s.endswith('i') and len(s) > 1:
                    s = s[:-1] + 'y'                             # fire > foya
                elif s.endswith('u') and len(s) > 1:
                    s = s[:-1] + 'w'
                elif s in ('i', 'u'):
                    s += 'y' if s == 'i' else 'w'
            out.append(s)
        elif v == 'r' and prev and prev[0] == 'V' and not (nxt and nxt[0] == 'V'):
            continue                                             # star > sta
        else:
            out.append(_cons(v, start_word and i == 0))
    w = ''.join(out)
    return w


def _vowelish(ch):
    return ch in 'aeiouy'


def _finish(w):
    # t between vowels > d; final t lost; final d a catch
    w = ''.join('d' if c == 't' and 0 < j < len(w) - 1 and _vowelish(w[j - 1]) and _vowelish(w[j + 1]) else c for j, c in enumerate(w))
    w = w.replace('tti', 'ddi').replace('tto', 'ddo')
    if w.endswith('t') and not w.endswith('th'):
        w = w[:-1]
    elif w.endswith('d') and len(w) > 1:
        w = w[:-1] + "'"
    return w


def _plain(r):
    return _finish(_say([(k, v) for k, v, _, _ in tokens(r)]))


def _clip(r, end):
    toks = tokens(r)
    sy = syl(r)
    start = 0
    if len(sy) > 1 and not sy[0][1]:
        first = [t for t in toks if t[2] == 0]
        vs = [t for t in first if t[0] == 'V']
        is_open = first[-1][0] == 'V'
        open_to_vowel = is_open and toks[len(first)][0] == 'V'
        if vs and ((is_open and vs[0][1] in ('U', 'i')) or open_to_vowel):
            start = next(i for i, (_, st) in enumerate(sy) if st)
    seq = [t for t in toks if t[2] >= start]
    vi = next(i for i, t in enumerate(seq) if t[0] == 'V')
    head = [(k, v) for k, v, _, _ in seq[:vi + 1]]
    vowel = seq[vi][1]
    rest = seq[vi + 1:]
    keep, zz = [], None
    if rest and rest[0][0] == 'C':
        c = rest[0][1]
        after = rest[1] if len(rest) > 1 else None
        if c == 'r':
            if not after or after[0] == 'V':
                zz = 'zza'
            elif after and after[0] == 'C':
                c = after[1]; after = rest[2] if len(rest) > 2 else None
                keep = [c]
            else:
                keep = []
        else:
            keep = [c]
        if keep and keep[0] == 'l' and after and after[0] == 'C' and after[1] in 'kpbgtdfv':
            keep.append(after[1])                                # Wilko, Albo
        if keep == ['N'] and after and after[0] == 'C' and after[1] == 'k':
            keep = ['n', 'k']                                    # Franko
    stem = _say(head)
    if zz:
        return stem + zz
    if not keep:
        if stem[-1] in 'i' and len(stem) > 1 and stem[-2] in 'aeo':
            return stem[:-1] + 'y' + end                         # Guy > Goyo
        if stem[-1] == 'u' and len(stem) > 1 and stem[-2] == 'a':
            return stem[:-1] + 'w' + end                         # Owen > Awo
        if stem[-1] == 'o':
            return stem + 'w' + end                              # Shaw > Showo
        if stem[-1] in 'iu':
            return stem + ('y' if stem[-1] == 'i' else 'w') + end
        return stem + end
    if len(keep) == 1 and keep[0] in 'sz':
        return stem + 'zz' + end                                 # Bruzzo
    body = ''.join(_cons(k, False) for k in keep)
    if len(keep) == 1 and keep[0] in DOUBLE and vowel in SHORT:
        body = body * 2                                          # Robbo
    w = stem + body + end
    if len(keep) == 1 and keep[0] == 't':
        w = w.replace('tt' + end, 'dd' + end) if body == 'tt' else w[:-2] + 'd' + end   # Kaidi, Paddo
    return w


FRONT = ('i', 'ii', 'e', 'ei', 'ea')


def _by_sound(r):
    """the owner, 2026-11-30: a given name's ending goes by its sound, not its sex: -i after a front stressed vowel, -o otherwise"""
    toks = tokens(r)
    sy = syl(r)
    start = 0                                    # the syllable the clip keeps (as _clip: a weak unstressed first one is skipped)
    if len(sy) > 1 and not sy[0][1]:
        first = [t for t in toks if t[2] == 0]
        vs = [t for t in first if t[0] == 'V']
        is_open = first[-1][0] == 'V'
        if vs and ((is_open and vs[0][1] in ('U', 'i')) or (is_open and toks[len(first)][0] == 'V')):
            start = next(i for i, (_, x) in enumerate(sy) if x)
    v = next((t[1] for t in toks if t[0] == 'V' and t[2] >= start), 'U')
    return 'i' if v in FRONT else 'o'


def wear(r, clip=None):
    if clip is None:
        return _plain(r)
    if clip == 'sound':
        return _clip(r, _by_sound(r))
    return _clip(r, {'m': 'o', 'f': 'i', 'sur': 'o', 'o': 'o', 'i': 'i'}[clip])


VARIANTS = {'sound': {'clip': 'sound'}, 'm': {'clip': 'm'}, 'f': {'clip': 'f'}, 'sur': {'clip': 'sur'}}

CANON = {}

TABLE = [
    # the page: words said whole
    ('sUn', 'san', 'sun, the overview'), ('staar', 'sta', 'star, the overview'), ('woor', 'wo', 'war, the overview'),
    ('gould', "gol'", 'gold, the overview: ou before l > o, final d a catch'), ('fai.R', 'foya', 'fire, the overview'),
    ('TiN', 'ting', 'thing, the overview'), ('dei', 'dai', 'day, the page'), ('hai', 'hoi', 'high, the page'), ('nou', 'nau', 'no, the page'),
    ('meit', 'mai', 'mate, the page: Mai'), ('vOlt', 'vol', 'the Vault, the page: da Vol'),
    # the page: clipped words
    ('Sip', 'shippo', 'ship, the overview', {'clip': 'o'}), ('la.bU.rU.tri', 'labbo', 'laboratory, the page', {'clip': 'o'}),
    ('a.gi', 'aggi', 'Aggie, the page', {'clip': 'i'}),
    ('e.me.ri.tUs', 'emmo', 'Emeritus, the page: read off the oldest office doors as spelled', {'clip': 'o'}),
    # the demo's given names
    ('ro.bRt', 'robbo', 'Robert, the demo', {'clip': 'sound'}), ('da.rUn', 'dazza', 'Darren, the demo', {'clip': 'sound'}),
    ('ke.vin', 'kevvi', 'Kevin: the demo Kevvo; a front vowel takes -i (the owner, 2026-11-30)', {'clip': 'sound'}), ('stii.vUn', 'stivi', 'Stephen: the demo Stivo; by sound', {'clip': 'sound'}),
    ('ga.ri', 'gazza', 'Gary, the demo', {'clip': 'sound'}), ('bruus', 'bruzzo', 'Bruce, the demo', {'clip': 'sound'}),
    ('dei.vid', 'daivi', 'David: the demo Daivo; by sound', {'clip': 'sound'}),
    ('Sa.rUn', 'shazza', 'Sharon, the demo', {'clip': 'sound'}), ('ka.rUn', 'kazza', 'Karen, the demo', {'clip': 'sound'}),
    ('keit', 'kaidi', 'Kate, the demo', {'clip': 'sound'}), ('Jein', 'jaini', 'Jane, the demo', {'clip': 'sound'}),
    ('mi.\'Sel', 'shelli', 'Michelle, the demo: the weak first syllable skipped', {'clip': 'sound'}),
    ('do.mi.\'niik', 'dommo', 'Dominique: the demo Dommi; by sound', {'clip': 'sound'}),
    # the demo's surnames
    ('smiT', 'smitho', 'Smith, the demo', {'clip': 'sur'}), ('wil.kin.sUn', 'wilko', 'Wilkinson, the demo', {'clip': 'sur'}),
    ('ke.li', 'kello', 'Kelly, the demo', {'clip': 'sur'}), ('ro.bRt.sUn', 'robbo', 'Robertson, the demo', {'clip': 'sur'}),
    ('ho.gUn', 'hoggo', 'Hogan, the demo: read off a door as spelled (Hog-), not said hou.gUn', {'clip': 'sur'}),
]

OUTPUTS = [{'culture': 'yuni', 'slot': 'given', 'source': 'given', 'variant': 'sound'},
           {'culture': 'yuni', 'slot': 'sur', 'source': 'surnames', 'variant': 'sur'}]
