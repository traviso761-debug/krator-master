"""Hajlandsk, the highland English of the Iron Republic and the Free Clans (lore/tongues-of-krator.html, the Hajlandsk tab, "How the
highland English drifted"). English gone Norse and Slavic.

The rules, in order:
1. Vowels by stress. A stressed vowel: short e breaks to je (red > rjet, Edward > Jedvrt); the long a of father, star, heart breaks to ja,
   as Old Norse stjarna, hjarta (star > stjar, hearth > hjart); the vowel of day and of where goes with short e (Grace > Grjes); the long i
   of high, iron > aj (fire > fajr); the vowel of now > u (house > hus-et); the vowel of go, north, lot > o (gold > golt, war > vor); the
   vowel of law > a (water > vatr); the vowel of bird > or (word > vort); uh > u (sun); long ii uu shorten (three > tri).
2. Unstressed vowels after the stress are lost, leaving clusters and a syllabic r (winter > vintr, Thomas > Toms, Gregory > Grjegr);
   an unstressed -er is that r (Peter > Pitr). A final -i stays when it is the word's only unstressed vowel (Wendy > Vjendi, Ivy > Ajvi).
   An unstressed i before a vowel is j. Vowels before the stress stay, shortened; uh there is a.
3. Consonants: w > v; th > t / d; sh, ch > š, č; the s of measure > ž; j > dž, ž after a consonant (salvager > salvžr); ng; y written j;
   kw > kv (queen > kvin).
4. k > č before i and e (kin > čin, Kevin > Čevn); after č š ž j the broken je, ja are plain e, a.
5. A final b d g z ž dž is devoiced to p t k s š č (gold > golt, red > rjet). The page names b d g; the sibilants are decided here,
   Slavic-fashion. Doubled letters are written once.

The Free Clans speak the same Hajlandsk without the Izani layer: the same wear; their word-names (Vulf wolf, Hjart heart, Rjet red) are
the `word` output. The Republic's officer families keep Izani names (tongues/izani.py), not made here.

Not reproduced (page, "How the highland English drifted" and the clans' table):
- the > de: the article, said with a reduced vowel; the rules write the stressed uh as u (sun > sun).
- home > hjem, iron > jern: Norse heim and járn, not the sound changes (the rules give hom, ajrn).
- kitchen > čičen: the page keeps the e of the spelling; by rule 2 the unstressed vowel goes, as in Kevin > Čevn (the rules give čičn).
- Highlandish > Hajlandsk, rocket-stead > Roketstad: -ish > -sk and -stead > -stad are endings of compounds with a second stress, which the
  respelling cannot mark.
- gate > gajt (the doublets table): the page's ei > aj there disagrees with the demo's Grace > Grjes; the rules follow the demo (gjet).
  A question for the owner.
- the demo's Margrjet (Margaret), Jelsbjet (Elizabeth): they follow the spelling (-garet, E-, -beth); the rules give Mjargrt, Ilizbt.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'hajlandsk'
STRESSED = {'a': 'a', 'e': 'je', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'u', 'aa': 'ja', 'ii': 'i', 'uu': 'u', 'ei': 'je', 'ai': 'aj',
            'oi': 'oj', 'au': 'u', 'ou': 'o', 'ea': 'je', 'oo': 'o', 'O': 'a', 'Ur': 'or', 'R': 'r'}
LONG_UNSTRESSED = {'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'aj', 'oi': 'oj', 'au': 'u', 'ou': 'o', 'ea': 'e', 'oo': 'o',
                   'O': 'a', 'Ur': 'or'}
PRE = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a'}
C = {'w': 'v', 'T': 't', 'D': 'd', 'S': 'š', 'C': 'č', 'Z': 'ž', 'J': 'dž', 'N': 'ng', 'y': 'j'}
DEVOICE = {'b': 'p', 'd': 't', 'g': 'k', 'z': 's', 'ž': 'š'}
VOW = 'aeiou'


def wear(r):
    toks = tokens(r)
    sy = syl(r)
    st = next(i for i, (_, s) in enumerate(sy) if s)
    vowels = [i for i, t in enumerate(toks) if t[0] == 'V']
    post_short = [i for i in vowels if toks[i][2] > st and toks[i][1] in PRE]
    out = []
    for i, (k, v, si, s) in enumerate(toks):
        nxt = toks[i + 1] if i + 1 < len(toks) else None
        if k == 'V':
            if s:
                out.append(STRESSED[v])
            elif v == 'R':
                out.append('r')
            elif v in LONG_UNSTRESSED:
                out.append(LONG_UNSTRESSED[v])
            elif v == 'i' and nxt and nxt[0] == 'V':
                out.append('j')                                   # Julia > Džulj
            elif si < st:
                out.append(PRE[v])                                # vowels before the stress stay
            elif v == 'i' and nxt is None and len(post_short) == 1:
                out.append('i')                                   # Wendy > Vjendi
            else:
                out.append('')                                    # winter > vintr
        else:
            if v == 'k' and nxt and nxt[1] == 'w':
                out.append('k')                                   # kw > kv (w > v below)
            elif v == 'J' and out and ''.join(out)[-1:] not in VOW + 'j' and ''.join(out):
                out.append('ž')                                   # salvager > salvžr
            else:
                out.append(C.get(v, v))
    w = ''.join(out)
    w = re.sub(r'k(?=[ie]|je)', 'č', w)                              # kin > čin
    w = re.sub(r'(?<=[čšžj])j(?=[ea])', '', w)                    # Kevin: čje > če
    w = re.sub(r'(.)\1+', r'\1', w)                               # doubled letters once
    m = re.search(r'(dž|[bdgzž])$', w) if not w.endswith('ng') else None
    if m:
        w = w[:m.start()] + ('č' if m.group(1) == 'dž' else DEVOICE[m.group(1)])
    return w


CANON = {}

TABLE = [
    ('woor', 'vor', 'war, page'), ('wulf', 'vulf', 'wolf, page (and the clans\' word-name Vulf)'), ('wO.tR', 'vatr', 'water, page'),
    ('TiN', 'ting', 'thing, page'), ('Trii', 'tri', 'three, page'), ('red', 'rjet', 'red, page (and the clans\' Rjet)'),
    ('bel', 'bjel', 'bell, page'), ('haarT', 'hjart', 'hearth, page: aa breaks to ja, as Norse hjarta'),
    ('haart', 'hjart', 'heart, the clans\' word-name Hjart'), ('kin', 'čin', 'kin, page'), ('kiip', 'čip', 'keep, page'),
    ('win.tR', 'vintr', 'winter, page'), ('ha.mR', 'hamr', 'hammer, page'), ('sal.vU.JR', 'salvžr', 'salvager, page'),
    ('gould', 'golt', 'gold, page'), ('wUrd', 'vort', 'word, page'), ('kwiin', 'kvin', 'queen, page'), ('kwik', 'kvik', 'quick, page'),
    ('Sip', 'šip', 'ship, page'), ('Ciif', 'čif', 'chief, page'), ('hai', 'haj', 'high, page'), ('fai.R', 'fajr', 'fire, page'),
    ('staar', 'stjar', 'star, the page\'s "one word" table'), ('sUn', 'sun', 'sun, the page\'s "one word" table'),
    ('haus', 'hus', 'house, page (huset, with the article -et)'), ('waC', 'vač', 'watch, page (port\'vač; watch said waC)'),
    ('ed.wRd', 'jedvrt', 'Edward, the demo'), ('ro.bRt', 'robrt', 'Robert, the demo'), ('ha.rUld', 'harlt', 'Harold, the demo'),
    ('wil.yUm', 'viljm', 'William, the demo'), ('to.mUs', 'toms', 'Thomas, the demo'), ('pii.tR', 'pitr', 'Peter, the demo'),
    ('ke.vin', 'čevn', 'Kevin, the demo'), ('gre.gU.ri', 'grjegr', 'Gregory, the demo'), ('wOl.tR', 'valtr', 'Walter, the demo'),
    ('dwait', 'dvajt', 'Dwight, the demo'), ('he.lUn', 'hjeln', 'Helen, the demo'), ('ka.TR.in', 'katrn', 'Katherine, the demo'),
    ('ruuT', 'rut', 'Ruth, the demo'), ('wen.di', 'vjendi', 'Wendy, the demo'), ('greis', 'grjes', 'Grace, the demo'),
    ('kim', 'čim', 'Kim, the demo'), ('bri.Jit', 'bridžt', 'Bridget, the demo'), ('ai.vi', 'ajvi', 'Ivy, the demo'),
]

OUTPUTS = [{'culture': 'republic', 'slot': 'given', 'source': 'given'},
           {'culture': 'freeclans', 'slot': 'given', 'source': 'given'},
           {'culture': 'freeclans', 'slot': 'word', 'source': 'words', 'kinds': ['beast', 'body', 'colour', 'earth', 'sky', 'quality', 'arm']}]
