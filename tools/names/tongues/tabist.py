"""Tabist, the abyssal people's tongue: the same English as Dasrī gone Berber (lore/tongues-of-krator.html, the Dasrī and Tabist tab;
core/simulation/PROPOSAL-NAMES.md section 3.4).

Tabist runs Dasrī's engine (tongues/dasri.py: units()) with its own side of each regular difference, then wraps the word for its gender:
  1. Consonants: p > f (ship > ašif, Peter > Afiṭar), v > b (David > Adabid), g kept (gold > aguld), th > t, d (thing > atin), h kept
     plain (horn > ahurn), sh and ch > š, ng > n.
  2. Vowels as Dasrī's but none long: Berber has no length (father, see, food > a, i, u; star > tastart, Peter > Afiṭar, Ruth > Tarutt).
     Bed e stays e (Helen > Tahelent, headman > Ahedman) but is a before a nasal and a consonant (tent > taṭant). Lot o > u (Tom > Aṭum),
     go ou > u (Rose > Taruzt, Hope > Tahuft), day ei > ay in a closed syllable (Kate > Takayt) and a in an open one (David > Adabid).
  3. The emphatics as Dasrī's: s, t before a, o, u turn ṣ, ṭ (sun > aṣan, Peter > Afiṭar), k by a back vowel is q (camel > aqamal).
  4. The gender (Berber-fashion): a man's name, like every masculine noun, takes a- (Afiṭar); a word that already begins with a vowel
     takes nothing (Owen > Awin, Arvo > Tarbut). A woman's is wrapped t-a-...-t (Tagrayst, Grace): the a is left out before a vowel,
     a final a is lost before the -t in a word of four letters or more (Fiona > Tafiyunt; Ada > Tadat), and a final t or d is the -t itself (Kate > Takayt, tent > taṭant, Shade >
     Tašayt). The prefixed vowel stands where Dasrī puts its i before a cluster (star > tastart, Grace > Tagrayst).
  wear(r) is the bare word; wear(r, sex='m' | 'f') the gendered form (VARIANTS 'm', 'f').

Not reproduced:
  Asaymun (Simon): the rules make Asayman; uh is a, as in aqamal (camel).
  Tahelent (Helen): the rules make Tahelant (uh > a, as above).
  Tarutt (Ruth): the rules make Tarut; a final t is the feminine -t (Takayt, taṭant), and Ruth's is th, said t.
  Asarbu (servo, the page): the rules make Aṣarbu; s before the a of ser- turns emphatic (as Dasrī Ṣarfū).
  flīz (please, the page): Tabist keeps no long vowel elsewhere.
  Luqus, Aleṭṭar, Iwarden, Ihurnen (the page's names and plurals): a place name with no gender prefix, the Altar kept whole, and plurals.

Decided here, for the owner: the masculine a- is not added to a word that begins with a vowel; the feminine's final a is dropped; a
final d merges into the -t as a t does (Tašayt); e stays e but for tent.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongues.dasri import stem  # noqa: E402

ID = 'tabist'


def wear(r, sex=None):
    w = stem(r, 'tabist')
    if not sex:
        return w
    vowel_first = w[:1] in 'aeiou'
    if sex == 'm':
        return w if vowel_first else 'a' + w
    if w.endswith('a') and len(w) > 3:
        w = w[:-1]                                               # Fiona > Tafiyunt (but Ada > Tadat)
    if w[-1] in 'td' and len(w) > 2:
        w = w[:-1]                                               # Kate > Takayt, Shade > Tašayt
    return 't' + ('' if vowel_first else 'a') + w + 't'


VARIANTS = {'m': {'sex': 'm'}, 'f': {'sex': 'f'}}

CANON = {}

TABLE = [
    ('sUn', 'aṣan', 'sun, the overview', {'sex': 'm'}), ('staar', 'tastart', 'star, the page', {'sex': 'f'}),
    ('Sip', 'ašif', 'ship, the page', {'sex': 'm'}), ('waar', 'awar', 'war, the overview (said waar, as in Dasrī)', {'sex': 'm'}),
    ('gould', 'aguld', 'gold, the page', {'sex': 'm'}), ('fai.R', 'afayar', 'fire, the overview', {'sex': 'm'}),
    ('TiN', 'atin', 'thing, the page', {'sex': 'm'}), ('ka.mUl', 'aqamal', 'camel, the page', {'sex': 'm'}),
    ('maar.kit', 'amarqit', 'market, the page', {'sex': 'm'}), ('wO.tR', 'awaṭar', 'water, the page', {'sex': 'm'}),
    ('tent', 'taṭant', 'tent, the page', {'sex': 'f'}), ('haus', 'tahawst', 'house, the page', {'sex': 'f'}),
    ('Seid', 'tašayt', 'Shade, the page: places are feminine', {'sex': 'f'}), ('hoorn', 'ahurn', 'horn, the page', {'sex': 'm'}),
    ('hed.man', 'ahedman', 'headman, the page', {'sex': 'm'}), ('gou', 'gu', 'go, the page'),
    ('lab.bou', 'alabbu', "Yuni's Labbo, the page", {'sex': 'm'}), ('ar.vou', 'tarbut', "Yuni's Arvo, the page", {'sex': 'f'}),
    ('dom.mi', 'tadummit', "Yuni's Dommi, the page", {'sex': 'f'}), ('a.gi', 'agi', "Yuni's Aggi, the page", {'sex': 'm'}),
    ('pii.tR', 'afiṭar', 'Peter, the demo', {'sex': 'm'}), ('dei.vid', 'adabid', 'David, the demo', {'sex': 'm'}),
    ('ga.ri', 'agari', 'Gary, the demo', {'sex': 'm'}), ('tom', 'aṭum', 'Tom, the demo', {'sex': 'm'}),
    ('ou.in', 'awin', 'Owen, the demo', {'sex': 'm'}), ('ha.ri', 'ahari', 'Harry, the demo', {'sex': 'm'}), ('pOl', 'afawl', 'Paul, the demo', {'sex': 'm'}),
    ('rouz', 'taruzt', 'Rose, the demo', {'sex': 'f'}), ('mea.ri', 'tamarit', 'Mary, the demo', {'sex': 'f'}),
    ('greis', 'tagrayst', 'Grace, the demo', {'sex': 'f'}), ('keit', 'takayt', 'Kate, the demo', {'sex': 'f'}),
    ('fii.\'ou.nU', 'tafiyunt', 'Fiona, the demo', {'sex': 'f'}), ('houp', 'tahuft', 'Hope, the demo', {'sex': 'f'}),
]

OUTPUTS = [{'culture': 'tabist', 'slot': 'given', 'source': 'given', 'sex': 'm', 'variant': 'm'},
           {'culture': 'tabist', 'slot': 'given', 'source': 'given', 'sex': 'f', 'variant': 'f'}]
