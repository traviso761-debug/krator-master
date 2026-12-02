#!/usr/bin/env python3
"""English to Qori (the Guari's tongue, the Principality of Tiguantin), by the "From English" table of
lore/tongues-of-krator.html (the Qori tab), and the names the Guari's places and people are drawn from (kits/guari/PLAN.md).

    python3 tools/names/qori.py            # check the table's examples, print the names
    python3 tools/names/qori.py write      # also write kits/guari/names.json (the list the Godot build draws from)
    python3 tools/names/qori.py word kwori # one word (the respelling below)

The people call themselves and their speech **Qori**, from English *quarry*: the Ancients' terraces they re-clear. The Empire
heard *kwari* and writes **Guari**, as Izani writes every w as gu.

A root goes in as a rough phonemic respelling of its English, the convention of tools/names/sikau.py: a e i o u short (u as in
put; uh is written a: sun = san, pump = pamp), aa ee ii oo uu long, ai au ei oi the diphthongs, ou the long o (home = houm),
ar/er/ur an unstressed final -er (water = watar), th sh ch ng as in English, y as in yard, w as in war, kw for qu.

The drift is English worn to the sounds of the Andes: three vowels, no voiced stops, a uvular q at the back of the mouth, no
clusters but a nasal, a liquid or s before a stop, and a vowel after any ending but n, r, s, y, w, k and q.
"""
import json, os, re, sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
V = 'aiueo'
CODA = 'nrsywkq'          # the endings that need no vowel after them


def qori(w):
    """one root"""
    w = w.lower()
    w = re.sub(r'^h', '', w)                                       # h lost at the start: home > uma
    w = w.replace('kw', 'Q')                                       # qu is the uvular: quarry > qori
    w = w.replace('ch', 'C').replace('zh', 'C').replace('j', 'C')   # ch kept as one sound (C until the end)
    w = w.replace('th', 't').replace('dh', 't').replace('sh', 's').replace('ng', 'n')
    w = w.replace('ck', 'k').replace('c', 'k').replace('x', 's').replace('z', 's').replace('q', 'k').replace('Q', 'q')
    w = w.replace('b', 'p').replace('d', 't').replace('g', 'k').replace('f', 'p').replace('v', 'w')   # voiced stops unvoiced; f > p, v > w
    w = re.sub(r'(?<=[^aeiou])[aeiu]r$', 'a', w)                    # an unstressed final -er: a (water > wata; star keeps its r)
    w = re.sub(r'(?<=[^' + V + '])[ie]t$', 'a', w)                  # an unstressed final -it, -et: a (market > marka)
    w = re.sub(r'^s(?=[ptkq])', '', w)                              # s before a stop at the start lost: star > tar
    w = re.sub(r'^([ptkq])[rl]', r'\1', w)                          # r or l after a first stop lost: three > ti, bread > pita
    # the vowels: three, and the diphthongs as glides
    w = w.replace('aa', 'a').replace('ee', 'i').replace('ii', 'i').replace('oo', 'u').replace('uu', 'u').replace('ou', 'u')
    w = w.replace('ai', 'ay').replace('ei', 'i').replace('au', 'aw').replace('oi', 'uy')
    w = w.replace('e', 'a').replace('o', 'u')                       # short e > a (check > chak), o > u (gold > qulta)
    w = re.sub(r'k(?=u)', 'q', w)                                   # k before u: the uvular (gold > qolta)
    # clusters: a nasal, liquid, s, y or w may stand before a stop; any other cluster keeps its last consonant
    w = re.sub(r'([^' + V + 'mnlrsywC])([^' + V + '])', r'\2', w)
    w = re.sub(r'([^' + V + r'])\1', r'\1', w)                       # doubled consonants single
    if w and w[-1] not in V and w[-1] not in CODA: w += 'a'          # a vowel after any other ending: path > pata, pump > pampa
    w = w.replace('C', 'ch')
    w = re.sub(r'(?<=q)i', 'e', w); w = re.sub(r'(?<=q)u', 'o', w)  # i and u are written e and o by the q, as the Andes write them
    w = re.sub(r'i(?=q)', 'e', w); w = re.sub(r'u(?=q)', 'o', w)
    return w


# the tongues page's own examples: Qori and the respelling it comes from
TABLE = {'qori': 'kwori', 'pata': 'path', 'uma': 'houm', 'pampa': 'pamp', 'marka': 'maarkit', 'chak': 'chek', 'ta': 'the',
         'tar': 'staar', 'san': 'san', 'mun': 'muun', 'tun': 'stoun', 'wata': 'watar', 'qolta': 'gould', 'pin': 'biin',
         'payar': 'faiar', 'ruta': 'roud', 'rana': 'ranar', 'mawntin': 'mauntin', 'pila': 'piipl', 'tar': 'terr',
         'kin': 'king', 'aws': 'haus', 'nayta': 'nait', 'ay': 'ai'}


def check():
    bad = [(q, e, qori(e)) for q, e in TABLE.items() if qori(e) != q]
    for q, e, got in bad: print('TABLE: %-10s from %-10s gives %s' % (q, e, got))
    return not bad


# the names: [gloss, [respelled roots]]; a Qori name is its roots run together (Qori compounds as Quechua does: Qoripata)
NAMES = [
 ['the quarry (the people, the tongue, the capital)', ['kwori']], ['the quarry path (the silver town)', ['kwori', 'path']],
 ['home pump (the herders\' town on the puna)', ['houm', 'pamp']], ['the market', ['maarkit']],
 ['the mountain', ['mauntin']], ['the high mountain (the Apu)', ['hai', 'mauntin']], ['the owl', ['aul']],
 ['the knot-runner (who carries the khipus)', ['not', 'ranar']], ['the knots (a khipu, a message)', ['nots']], ['the double dark', ['dabl', 'daark']], ['the two nights', ['tuu', 'naits']],
 ['white clay', ['wait', 'klei']], ['the gold', ['gould']], ['the silver', ['silvar']], ['the sweat', ['swet']],
 ['the llama', ['laama']], ['the herd', ['herd']], ['the terrace', ['teras']], ['the bench (a lineage, a province)', ['bench']],
 ['the bench-lord', ['bench', 'loord']], ['the club', ['klab']], ['the shield', ['shiild']], ['the gourd', ['goord']],
 ['the honey jar', ['hani', 'jaar']], ['the platform', ['platform']], ['the ramp', ['ramp']], ['the frost', ['frost']],
 ['the cloud', ['klaud']], ['the rain', ['rein']], ['the stone house', ['stoun', 'haus']], ['the red cloth', ['red', 'kloth']],
 ['the high meadow', ['hai', 'medou']], ['the cold spring', ['kould', 'spring']], ['the broad field', ['brood', 'fiild']],
 ['the black rock', ['blak', 'rok']], ['the lake', ['leik']], ['the far road', ['faar', 'roud']], ['the old wall', ['ould', 'wool']],
 ['the bright sun', ['brait', 'san']], ['the moon\'s shadow', ['muunz', 'shadou']], ['the condor\'s nest', ['kondor', 'nest']],
]


def names():
    out, seen = [], set()
    for gloss, roots in NAMES:
        n = re.sub(r'([^aiueo])\1', r'\1', ''.join(qori(r) for r in roots))   # a doubled consonant at a join single
        n = n[0].upper() + n[1:]
        if n in seen: continue
        seen.add(n); out.append({'name': n, 'gloss': gloss, 'from': roots})
    return out


if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == 'word':
        print(qori(sys.argv[2])); sys.exit(0)
    ok = check()
    N = names()
    for n in N: print('%-16s %s' % (n['name'], n['gloss']))
    if len(sys.argv) > 1 and sys.argv[1] == 'write':
        p = os.path.join(ROOT, 'kits', 'guari', 'names.json')
        with open(p, 'w', encoding='utf-8', newline='\n') as f:
            json.dump({'tongue': 'Qori', 'source': 'tools/names/qori.py', 'names': N}, f, ensure_ascii=False, indent=1); f.write('\n')
        print('wrote', os.path.relpath(p, ROOT).replace(os.sep, '/'))
    sys.exit(0 if ok else 1)
