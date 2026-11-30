"""Tungang: Northern English worn in the dark (lore/tongues-of-krator.html, the Tungang & Fell tab, "From English").

The rules, in order (the page's, taken as far as a name needs; the page's spelling is English eye-dialect):
 1. h is lost everywhere (house > oos, Harry > Arry, Heaton > Eeron).
 2. An unstressed vowel straight after another vowel is lost (Owen > Uan); an -er straight after a vowel is lost (fire > fah, Howard > Ood).
 3. -old > -owd: a long o, an unstressed uh or the vowel of all before l + d (old > owd, Harold > Arowd, Holden > Owd-).
 4. -ing > -in (morning > mornin).
 5. t between vowels > r, written rr after a short vowel and r after a long one (water > warra, Peter > Peera, Heaton > Eeron);
    not before the -in of -ing (meeting > meetin). A plain r between a short stressed vowel and a weak one is written rr too
    (Harry > Arry), not before -owd (Harold > Arowd); so is any other consonant English doubles (lizard > Lizzad, as the page's
    frozzen, sekketri, divvna; Billy, Molly).
 6. A final t after a vowel is a catch, written ' (out > oo', street > stree', Albert > Albe').
 7. Vowels: ow, ou > oo (house > oos); long o > ua (stone > stuan, Rose > Ruaz); i before -ght (any i + t) > ee (light > lee');
    i elsewhere > ah (fire > fah, line > lahn), a before k (strike > strak); ee > ee, oo > oo; the a of day > a in an open
    syllable or before k (Ada, lake > lak), ay at the end, e in a closed syllable (danger > denja); the u of up stays u (sun, us);
    an unstressed uh > o before n or m (Heaton > Eeron), e before l, a elsewhere; a final -er, -or, -a > a (water > warra);
    -er before a final t > e (Albert > Albe'); the bird vowel > ur stressed, u unstressed (Butterworth > Burrawuth);
    the a of father > a (ar before r: star, Artha); the vowel of north > o (or before r); the vowel of law > o, aw before a final l
    (wall > waw: the page's Twaw); oy as written. An r after a vowel is lost, except after the a of father, the o of north and
    the e of where (star, mornin, wear); ee + r > ia (clear > klia).
 8. A final unstressed i is written y (Harry > Arry, Betty > Berry).
Consonants are written as English writes them: th, sh, ch, j, ng, k (never c).

Not reproduced (demo forms, hand lists keep them): Sutcliff (Sutcliffe: the demo spells c and ff, the page writes k: rules give
Sutklif); Aworth (Haworth: rules give Oowuth); Owden (Holden: the unstressed uh before n is o by rule 7, so Owdon); Edie, Nellie,
Aggie (pet forms, not worn ones). From the page: banner > bana (the doubling of rule 5 gives banna, as the page's own Lizzad,
frozzen and sekketri double); night > neet, light > leet, right > reet (the catch row writes the same light as
lee'; the rules give nee', lee', ree'); what is it > worrizit (the rules put the catch on the final t: worrizi'); the quick-speech
sentence and the t' article (not name rules).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'tungang'
SHORT = ('a', 'e', 'i', 'o', 'u', 'U')
DOUBLE = ('b', 'd', 'f', 'g', 'k', 'l', 'm', 'n', 'p', 'r', 's', 'v', 'z')
CONS = {'T': 'th', 'D': 'th', 'S': 'sh', 'C': 'ch', 'J': 'j', 'Z': 'zh'}


def units(r, fell=False):
    """the name as units [text, kind 'V'/'C', source value, stressed]: Fell speech and Glazier speech work on these"""
    toks = [t for t in tokens(r) if not (t[0] == 'C' and t[1] == 'h')]                      # 1. h lost
    out = []
    for t in toks:                                                                          # 2. hiatus
        if t[0] == 'V' and out and out[-1][0] == 'V':
            if (not t[3] and t[1] in SHORT) or t[1] == 'R':
                continue
        out.append(t)
    toks = out
    for i in range(len(toks) - 2):                                                         # 3. -old > -owd
        if toks[i] and toks[i + 1] and toks[i + 2] and toks[i][0] == 'V' and toks[i][1] in ('ou', 'U', 'O') and toks[i + 1][1] == 'l' and toks[i + 2][1] == 'd':
            toks[i] = ('V', 'OWD', toks[i][2], toks[i][3]); toks[i + 1] = None
    toks = [t for t in toks if t]
    n = len(toks)

    def at(j):
        return toks[j] if 0 <= j < n else (None, None, None, None)

    def ing(j):                                        # the -ing ending starts at token j
        return j == n - 2 and toks[j] == ('V', 'i', toks[j][2], False) and toks[j + 1][1] == 'N'

    res = []
    for i, (k, v, si, st) in enumerate(toks):
        pk, pv, psi, pst = at(i - 1)
        nk, nv, nsi, nst = at(i + 1)
        last = i == n - 1
        if k == 'V':
            closed = nk == 'C' and nsi == si
            if v == 'OWD':
                s = 'ow'
            elif v == 'i' and last and not st:
                s = 'y'
            elif v == 'U':
                s = 'u' if st else ('a' if last else 'o' if nv in ('n', 'm') else 'e' if nv == 'l' else 'a')
            elif v == 'aa':
                s = 'u' if (fell and nv == 'r') else 'a'
            elif v == 'ii':
                s = 'ia' if (nv == 'r' and (i + 2 >= n or toks[i + 2][0] == 'C')) else 'ee'
            elif v == 'uu':
                s = 'oo'
            elif v == 'ei':
                s = 'a' if nv == 'k' else 'ay' if last else 'e' if closed else 'a'
            elif v == 'ai':
                s = 'a' if nv == 'k' else 'ee' if nv == 't' else ('a' if fell else 'ah')
            elif v == 'oi':
                s = 'oy'
            elif v == 'au':
                s = 'oo'
            elif v == 'ou':
                s = 'ua'
            elif v == 'oo':
                s = 'o'
            elif v == 'O':
                s = 'aw' if (nv == 'l' and i + 1 == n - 1) else 'o'
            elif v == 'Ur':
                s = 'ur' if st else 'u'
            elif v == 'R':
                s = 'e' if (nv == 't' and i + 1 == n - 1) else 'a'
            else:
                s = v
            res.append([s, 'V', v, st])
            continue
        if v == 'l' and pv == 'O' and last:                    # wall > waw: the l went into the vowel
            continue
        if v == 'r' and pk == 'V' and (nk == 'C' or last):     # an r after a vowel
            if pv not in ('aa', 'oo', 'ea'):
                continue
        if v == 't' and pk == 'V' and nk == 'V' and not ing(i + 1):
            s = 'rr' if pv in SHORT else 'r'
        elif v == 't' and last and pk == 'V':
            s = "'"
        elif v in DOUBLE and pk == 'V' and nk == 'V' and pv in SHORT and pst and not nst and nv != 'OWD':
            s = v + v
        elif v == 'N':
            s = 'n' if ing(i - 1) else 'ng'
        else:
            s = CONS.get(v, v)
        res.append([s, 'C', v, st])
    return res


def wear(r):
    return ''.join(u[0] for u in units(r))


VARIANTS = {}
CANON = {}

TABLE = [
    ('haus', 'oos', 'house, page'), ('help', 'elp', 'help, page'), ('houm', 'uam', 'home, page'),
    ("ge.'tUp", 'gerrup', 'get up, page (t between vowels across words)'), ('wa.tR', 'warra', 'water, page: the north said watter'),
    ("'SU.'tUp", 'shurrup', 'shut up, page (two stressed words)'), ('aut', "oo'", 'out, page (the catch)'), ('striit', "stree'", 'street, page'),
    ('lait', "lee'", 'light, page (the catch row)'), ('mii.tiN', 'meetin', 'meeting, page (-ing > -in; no r before it)'),
    ('moor.niN', 'mornin', 'morning, page'), ('daun', 'doon', 'down, page'), ('nau', 'noo', 'now, page'),
    ('fai.R', 'fah', 'fire, page'), ('lain', 'lahn', 'line, page'), ('taim', 'tahm', 'time, page'), ('straik', 'strak', 'strike, page'),
    ('stoun', 'stuan', 'stone, page'), ('koul', 'kual', 'coal, page'), ('roud', 'ruad', 'road, page'),
    ('ould', 'owd', 'old, page'), ('kould', 'kowd', 'cold, page'), ('gould', 'gowd', 'gold, page'),
    ('sUn', 'sun', 'sun, page (the short northern u)'), ('dein.JR', 'denja', 'danger, page'), ('li.zRd', 'lizzad', 'lizard, page (Lizzadz)'),
    ('kliir', 'klia', 'clear, page (lahnklia)'), ('wOl', 'waw', 'wall, page (Twaw)'), ('leik', 'lak', 'lake, page (Tgreelak)'),
    ('pii.tR', 'peera', 'Peter, demo'), ('ha.ri', 'arry', 'Harry, demo'), ('wOl.tR', 'wolta', 'Walter, demo'),
    ('ha.rUld', 'arowd', 'Harold, demo'), ('ro.nUld', 'ronowd', 'Ronald, demo'), ('al.bRt', "albe'", 'Albert, demo'),
    ('ou.in', 'uan', 'Owen, demo'), ('Jou', 'jua', 'Joe, demo'), ('aar.TR', 'artha', 'Arthur, demo'), ('be.ti', 'berry', 'Betty, demo'),
    ('ki.ti', 'kirry', 'Kitty, demo'), ('hil.dU', 'ilda', 'Hilda, demo'), ('rouz', 'ruaz', 'Rose, demo'), ('Joun', 'juan', 'Joan, demo'),
    ('ei.dU', 'ada', 'Ada, demo'),
    ('ak.roid', 'akroyd', 'Ackroyd, demo'), ('hol.roid', 'olroyd', 'Holroyd, demo'), ('bU.tR.wUrT', 'burrawuth', 'Butterworth, demo'),
    ('haar.griivz', 'argreevz', 'Hargreaves, demo'), ('hii.tUn', 'eeron', 'Heaton, demo'), ('wi.tU.kR', 'wirraka', 'Whittaker, demo'),
    ('ramz.bo.tUm', 'ramzborrom', 'Ramsbottom, demo'), ('stounz', 'stuanz', 'Stones, demo'),
]

OUTPUTS = [{'culture': 'tungang', 'slot': 'given', 'source': 'given'},
           {'culture': 'tungang', 'slot': 'fam', 'source': 'surnames'}]
