"""Jamṭōkku, the tongue of Jimjam: English with Dravidian sounds and Maya habits (lore/tongues-of-krator.html, the Jimjam tab, "From
English", "The days", "The Thirteen's numbers"; core/simulation/PROPOSAL-NAMES.md section 3.3, with the Maya layer the owner approved).

The rules, in order:
  1. t, d > ṭ, ḍ (retroflex: ten > ṭen, day > ḍē); th > t, d (dental: three > tirī, the > da).
  2. t after a vowel and before an unstressed one is the catch ' (water > va'ar, beetle > bī'al, Saturday > Sa'arḍē).
  3. The Maya ejective (the owner, 2026-11-30): a z, or a t + s, closing a short stressed syllable is tz' (Lizzie > Litz'i, Betsy >
     Betz'i, Ozzy > Otz'i). Elsewhere z is s (Rose > Rōsu, Tuesday > Ṭyūsḍē).
  4. w > v (week > vīkku, William > Viliyam); y after a consonant of the syllable before is iy (William > Viliyam; but Tuesday > Ṭyūsḍē); sh, ch, j kept; ng > ṅ (thing > tiṅ).
  5. l before n, t, d or s is ḷ (kiln > kiḷnu, gold > goḷḍu); elsewhere l (twelve > ṭuvelvu, eagle > Īgal).
  6. A cluster in an onset is split by an echo of the vowel after it: a short vowel echoes itself (brick > birikku, flood > fala-,
     Fred > Fereḍḍu), a long or double one its close short (ē, ī, ai > i: snake > Sinēkku, Friday > Firaiḍē; ō, ū > u: smoke >
     Sumōkku; ā > a: star > saṭār); before w the echo is u (twelve > ṭuvelvu).
  7. A final consonant takes -u, but n, m, l, r and ṅ do not (moon > mūn, nine > nain) unless they close a cluster (kiln > kiḷnu); a
     final stop (and th, ch) after a vowel doubles (brick > birikku, eight > ēṭṭu, much > macchu, tooth > Ṭūttu); after a consonant it
     does not (flint > Filinṭu, six > siksu).
  Vowels: uh > a (Sunday > Sanḍē); -er and bird > ar (Thursday > Tarsḍē, Robert > Robarṭṭu); the long vowels long: ā ī ū (father,
  see, food), day ei and where ea > ē (day > ḍē, Mary > Mēri), go ou and north oo and law O > ō (Rose > Rōsu, four > fōr, talk > ṭōkku),
  but ou before l > o (gold > goḷḍu); cat a in a closed syllable > ā (bat > Bāṭṭu, jaguar > Jāgvār), a elsewhere (Patrick > Paṭirikku);
  ai before a vowel > aiy (fire > faiyar, Brian > Biraiyan).
  OUTPUTS: given names; the beast-names of the lords' calendar names (kinds beast, earth, sky) and the parts (body, arm) the record
  joins to them (Sumōkku-Ṭūttu, Smoke-Tooth).

Not reproduced:
  falaḍu (flood; canon Falaḍu, the Flood): the rules make falaḍḍu; every other final stop after a vowel doubles (heḍḍu, Fereḍḍu).
  li'il (little): the rules make li'al (uh > a, as in bī'al).
  Gerēsu (Grace): the rules make Girēsu; the demo's own Sinēkku (snake) echoes ē as i.
  Jān (John) and Pōli (Polly): the rules make Jon and Poli; lot o stays o (Robarṭṭu).
  Ānu (Ann) and Rēnu (rain): the rules make Ān and Rēn; a final n takes no -u on the page (mūn, nain, tarṭīn, van).
  Kilā (claw): the rules make Kilō; law O is ō on the page (talk > ṭōkku).
  Vingu (wing): the rules make Viṅ; the page's thing is tiṅ.
  Haṭṭu (heart): the rules make Hārṭu; the r stays elsewhere on the page (Tarsḍē, fōr, yēr).
  Bilḍu (build, the grammar): the rules make Biḷḍu, as gold > goḷḍu.
  kaunṭavan (count-man): a compound with -man > -van, not a single word.

Decided here, for the owner: which vowel the echo copies (the page and the demo disagree: Gerēsu, Sinēkku); ḷ only before n t d s (the
table says before any consonant or at the end, but its own twelve, temple, beetle and eagle keep l); the ejective needs a short stressed
vowel before it (so the days keep their s); short a is long when its syllable is closed (from Bāṭṭu, Jāgvār; Ānu); war, water and
year are taken as said waar, wa-ter (the cat vowel) and yair.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'jamtokku'
V = {'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'ē', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'ō', 'ea': 'ē', 'oo': 'ō', 'O': 'ō', 'Ur': 'a', 'R': 'a'}
ECHO = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'ā': 'a', 'ē': 'i', 'ī': 'i', 'ō': 'u', 'ū': 'u', 'ai': 'i', 'au': 'a', 'oi': 'o'}
C = {'t': 'ṭ', 'd': 'ḍ', 'T': 't', 'D': 'd', 'w': 'v', 'S': 'sh', 'C': 'ch', 'J': 'j', 'Z': 's', 'z': 's', 'N': 'ṅ'}
STOPS = set('ptkbdgTDC')
OPEN_END = set('nmlrN')


def _vkey(s):
    return 'ai' if s.startswith('ai') else ('a' if s == 'ar' else s)


def wear(r):
    toks = tokens(r)
    n = len(toks)
    vout = {}
    for i, (k, v, si, st) in enumerate(toks):
        if k != 'V':
            continue
        nxt = toks[i + 1] if i + 1 < n else None
        if v == 'a':
            closed = nxt is not None and nxt[0] == 'C' and nxt[2] == si
            s = 'ā' if closed else 'a'
        elif v == 'ou' and nxt and nxt[1] == 'l':
            s = 'o'                                              # gold > goḷḍu
        else:
            s = V[v]
        if v in ('Ur', 'R'):
            s = 'ar'
        if v == 'ai' and nxt and nxt[0] == 'V':
            s = 'aiy'                                            # fire > faiyar
        vout[i] = s
    out = []
    for i, (k, v, si, st) in enumerate(toks):
        if k == 'V':
            out.append(vout[i]); continue
        if v == '':
            continue
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        nxt2 = toks[i + 2] if i + 2 < n else None
        # the onset cluster: an echo vowel after this consonant if the next consonant is in the same syllable's onset
        echo = ''
        if nxt and nxt[0] == 'C' and nxt[2] == si and nxt[1] != 'y' and v not in 'yr' and not (prev and prev[0] == 'V' and prev[2] == si):
            j = i + 1
            while j < n and toks[j][0] == 'C':
                j += 1
            if j < n:
                echo = 'u' if nxt[1] == 'w' else ECHO.get(_vkey(vout[j]), 'i')
        # the Maya ejective: z or t+s closing a short stressed syllable
        short_stressed = prev and prev[0] == 'V' and prev[3] and prev[1] in ('a', 'e', 'i', 'o', 'u', 'U')
        if short_stressed and v == 'z' and nxt and nxt[0] == 'V':
            out.append("tz'"); continue
        if short_stressed and v == 't' and nxt and nxt[1] == 's' and nxt2 and nxt2[0] == 'V':
            out.append("tz'"); toks[i + 1] = ('C', '', nxt[2], nxt[3]); continue
        if v == 't' and prev and prev[0] == 'V' and nxt and nxt[0] == 'V' and not nxt[3]:
            out.append("'"); continue                            # water > va'ar
        if v == 'y' and prev and prev[0] == 'C' and prev[2] != si:
            out.append('iy'); continue                           # William > Viliyam
        if v == 'l' and nxt and nxt[0] == 'C' and nxt[1] in 'ntds':
            s = 'ḷ'
        elif v == 'N' and nxt and nxt[0] == 'C' and nxt[1] in 'kg':
            s = 'ṅ'
        else:
            s = C.get(v, v)
        if i == n - 1:
            after_vowel = prev is not None and prev[0] == 'V'
            if v in OPEN_END and after_vowel:
                pass                                             # moon > mūn
            elif v in STOPS and after_vowel:
                s = (s * 2 if len(s) == 1 else s[0] + s) + 'u'  # eight > ēṭṭu, much > macchu
            else:
                s += 'u'                                         # five > faivu, kiln > kiḷnu
        out.append(s + echo)
    return ''.join(out)


CANON = {}

TABLE = [
    ('ten', 'ṭen', 'ten, the page'), ('dei', 'ḍē', 'day, the page'), ('tyuuz.dei', 'ṭyūsḍē', 'Tuesday, the page'),
    ('Trii', 'tirī', 'three, the page'), ('DU', 'da', 'the, the page'), ('TUrz.dei', 'tarsḍē', 'Thursday, the page'),
    ('wa.tR', "va'ar", 'water, the page: said with the cat vowel'), ('bii.tUl', "bī'al", 'beetle, the page'),
    ('sa.tR.dei', "sa'arḍē", 'Saturday, the page'), ('brik', 'birikku', 'brick, the page'), ('frai.dei', 'firaiḍē', 'Friday, the page'),
    ('wiik', 'vīkku', 'week, the page'), ('eit', 'ēṭṭu', 'eight, the page'), ('mUC', 'macchu', 'much, the page'), ('faiv', 'faivu', 'five, the page'),
    ('kiln', 'kiḷnu', 'kiln, the page'), ('gould', 'goḷḍu', 'gold, the page'), ('wenz.dei', 'vensḍē', 'Wednesday, the page'),
    ('sUn.dei', 'sanḍē', 'Sunday, the page'), ('mUn.dei', 'manḍē', 'Monday, the page'), ('muun', 'mūn', 'moon, the page'),
    ('tOk', 'ṭōkku', 'talk, the page'), ('year', 'yēr', 'year, the page: said yair'), ('wUn', 'van', 'one, the page'), ('tuu', 'ṭū', 'two, the page'),
    ('foor', 'fōr', 'four, the page'), ('siks', 'siksu', 'six, the page'), ('se.vUn', 'sevan', 'seven, the page'), ('nain', 'nain', 'nine, the page'),
    ('i.\'le.vUn', 'ilevan', 'eleven, the page'), ('twelv', 'ṭuvelvu', 'twelve, the page'), ('TUr.\'tiin', 'tarṭīn', 'thirteen, the page'),
    ('hed', 'heḍḍu', 'head, the page'), ('piis', 'pīsu', 'piece, the page'), ('tem.pUl', 'ṭempal', 'temple, the page'),
    ('Sip', 'shippu', 'ship, the overview'), ('sUn', 'san', 'sun, the overview'), ('staar', 'saṭār', 'star, the overview'),
    ('waar', 'vār', 'war, the page: said waar'), ('fai.R', 'faiyar', 'fire, the overview'), ('TiN', 'tiṅ', 'thing, the overview'),
    ('ro.bRt', 'robarṭṭu', 'Robert, the demo'), ('pa.trik', 'paṭirikku', 'Patrick, the demo'), ('brai.Un', 'biraiyan', 'Brian, the demo'),
    ('vik.tR', 'vikṭar', 'Victor, the demo'), ('wil.yUm', 'viliyam', 'William, the demo'), ('fred', 'fereḍḍu', 'Fred, the demo'),
    ('deiv', 'ḍēvu', 'Dave, the demo'), ('o.zi', "otz'i", 'Ozzy, the demo'), ('mea.ri', 'mēri', 'Mary, the demo'), ('keit', 'kēṭṭu', 'Kate, the demo'),
    ('rouz', 'rōsu', 'Rose, the demo'), ('li.li', 'lili', 'Lily, the demo'), ('dei.zi', 'ḍēsi', 'Daisy, the demo'), ('li.zi', "litz'i", 'Lizzie, the demo'),
    ('bet.si', "betz'i", 'Betsy, the demo'),
    ('Jag.waar', 'jāgvār', 'jaguar, the demo'), ('ii.gUl', 'īgal', 'eagle, the demo'), ('sneik', 'sinēkku', 'snake, the demo'), ('aul', 'aul', 'owl, the demo'),
    ('diir', 'ḍīr', 'deer, the demo'), ('bat', 'bāṭṭu', 'bat, the demo'), ('flint', 'filinṭu', 'flint, the demo'), ('smouk', 'sumōkku', 'smoke, the demo'),
    ('tuuT', 'ṭūttu', 'tooth, the demo'), ('ai', 'ai', 'eye, the demo'),
]

OUTPUTS = [{'culture': 'jimjam', 'slot': 'given', 'source': 'given'},
           {'culture': 'jimjam', 'slot': 'beast', 'source': 'words', 'kinds': ['beast', 'earth', 'sky']},
           {'culture': 'jimjam', 'slot': 'part', 'source': 'words', 'kinds': ['body', 'arm']}]
