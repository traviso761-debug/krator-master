#!/usr/bin/env python3
"""English to Hill Talei (the old Talei tongue the hill clans kept), by the "From English" table of
lore/tongues-of-krator.html (the Hill Talei tab), and the names their places and people are drawn from (kits/hill-talei/PLAN.md).

    python3 tools/names/talei.py            # check the table's examples, print the names
    python3 tools/names/talei.py write      # also write kits/hill-talei/names.json (the list the Godot build draws from)
    python3 tools/names/talei.py word stoun # one word (the respelling below)

The Talei, the Izani's sister people, founded Talia and gave up their tongue for Izani; the hill clans kept it. It drifted the
other way from Izani: where Izani voices and opens English, Hill Talei unvoices and closes it (no b, d, g; no o; unstressed
vowels lost in the middle of a long word, as Etruscan did), and puts an e before an r or an s-cluster at the start, says sh as
x and ch as tx, and ends a noun in the article -a, a plural in -ak and a people in -ari, as Basque does.

A root goes in as a rough phonemic respelling of its English, the convention of tools/names/sikau.py: a e i o u short (uh is
written a: sun = san), aa ee ii oo uu long, ai au ei oi the diphthongs, ou the long o (stone = stoun), th dh sh ch ng, y, w.
A NAMES root that starts with + is a suffix taken as it is (+a the article, +ak the plural, +ari a people).
"""
import json, os, re, sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
V = 'aeiu'


def talei(w):
    """one root"""
    w = w.lower()
    w = re.sub(r'^h', '', w).replace('wh', 'w')                    # h lost at the start, as in Izani: house > aus
    w = w.replace('ch', 'T').replace('zh', 'T').replace('j', 'T')   # ch said tx
    w = w.replace('sh', 'X').replace('th', 'z').replace('dh', 'z').replace('ng', 'n')
    w = w.replace('ck', 'k').replace('c', 'k').replace('q', 'k').replace('x', 'ks').replace('X', 'x')
    w = w.replace('b', 'p').replace('d', 't').replace('g', 'k').replace('v', 'f')   # unvoiced, as Etruscan
    w = w.replace('aa', 'a').replace('ee', 'i').replace('ii', 'i').replace('oo', 'u').replace('uu', 'u').replace('ou', 'u')
    w = w.replace('oi', 'ui').replace('o', 'u').replace('ea', 'e')   # no o: stone > estun; the ea of fear: fer
    w = re.sub(r'^w(?=[' + V + '])', 'u', w).replace('w', 'u')      # w a vowel: winter > uintar
    w = re.sub(r'^r', 'err', w)                                     # an e before r at the start: red > errett, ring > errin
    w = re.sub(r'^s(?=[^' + V + '])', 'es', w)                      # and before an s-cluster: stone > estun, star > estar
    # unstressed vowels lost in the middle of a long word: the second of three or more, between single consonants
    vs = [m for m in re.finditer(r'[' + V + ']+', w)]
    if len(vs) >= 3:
        m = vs[1]
        if len(m.group(0)) == 1 and m.start() > 0 and m.end() < len(w) and w[m.start() - 1] not in V and w[m.end()] not in V:
            w = w[:m.start()] + w[m.end():]
    w = re.sub(r'([^' + V + r'r])\1', r'\1', w)                     # doubled consonants single (rr stays)
    return w.replace('T', 'tx')


TABLE = {'aus': 'haus', 'estun': 'stoun', 'erret': 'red', 'errin': 'ring', 'estar': 'staar', 'san': 'san', 'mun': 'muun',
         'airun': 'airun', 'furtx': 'foorj', 'tum': 'tuum', 'uintar': 'wintar', 'samar': 'samar', 'nurz': 'noorth',
         'keit': 'geit', 'lurt': 'loord', 'siar': 'siiar', 'xip': 'shiip', 'kut': 'gud', 'uatar': 'watar', 'fer': 'fear',
         'klaut': 'klaud', 'mazar': 'madhar'}


def check():
    bad = [(t, e, talei(e)) for t, e in TABLE.items() if talei(e) != t]
    for t, e, got in bad: print('TABLE: %-10s from %-10s gives %s' % (t, e, got))
    return not bad


NAMES = [
 ['the house-folk (their own name)', ['haus', '+ari']], ['the iron (the town)', ['airun', '+a']],
 ['the forge (the crest\'s iron works)', ['foorj', '+a']], ['the tombs (the painted cliffs)', ['tuum', '+ak']],
 ['the summer fair', ['samar', 'fear', '+a']], ['the winter fair', ['wintar', 'fear', '+a']], ['the north gate', ['noorth', 'geit', '+a']],
 ['the lord (of the year)', ['loord', '+a']], ['the seers', ['siiar', '+ak']], ['the stone ring', ['stoun', 'ring', '+a']],
 ['the sun-flower (the door charm)', ['san', 'flauar', '+a']], ['Mary (the Mother of the heights)', ['meari']],
 ['the warrior stone (a stele)', ['worior', 'stoun', '+a']], ['the old tongue', ['ould', 'tang', '+a']],
 ['the high pasture', ['hai', 'paastyar', '+a']], ['the cold spring', ['kould', 'spring', '+a']], ['the black wood', ['blak', 'wud', '+a']],
 ['the long ridge', ['long', 'rij', '+a']], ['the white rock', ['wait', 'rok', '+a']], ['the deep valley', ['diip', 'vali', '+a']],
 ['the iron hill', ['airun', 'hil', '+a']], ['the windy pass', ['windi', 'paas', '+a']], ['the shepherd\'s hut', ['shepard', 'hat', '+a']],
 ['the red cliff', ['red', 'klif', '+a']], ['the sheep fold', ['shiip', 'fould', '+a']], ['the goat track', ['gout', 'trak', '+a']],
 ['the lightning', ['laitning', '+a']], ['the storm cave', ['stoorm', 'keiv', '+a']], ['the charcoal pit', ['chaarkoul', 'pit', '+a']],
 ['the ore heap', ['oor', 'hiip', '+a']], ['the bell', ['bel', '+a']], ['the dog', ['dog', '+a']], ['the pony road', ['pouni', 'roud', '+a']],
 ['the dancing floor', ['daansing', 'floor', '+a']], ['the banquet', ['bankwit', '+a']], ['the mirror', ['miror', '+a']],
]


def names():
    out, seen = [], set()
    for gloss, roots in NAMES:
        n = ''.join(r[1:] if r.startswith('+') else talei(r) for r in roots)
        n = re.sub(r'([^aeiur])\1', r'\1', n)                        # a doubled consonant at a join single
        n = re.sub(r'([' + V + r'])\1', r'\1', n)                     # and a doubled vowel
        n = n[0].upper() + n[1:]
        if n in seen: continue
        seen.add(n); out.append({'name': n, 'gloss': gloss, 'from': roots})
    return out


if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == 'word':
        print(talei(sys.argv[2])); sys.exit(0)
    ok = check()
    N = names()
    for n in N: print('%-18s %s' % (n['name'], n['gloss']))
    if len(sys.argv) > 1 and sys.argv[1] == 'write':
        p = os.path.join(ROOT, 'kits', 'hill-talei', 'names.json')
        with open(p, 'w', encoding='utf-8', newline='\n') as f:
            json.dump({'tongue': 'Hill Talei', 'source': 'tools/names/talei.py', 'names': N}, f, ensure_ascii=False, indent=1); f.write('\n')
        print('wrote', os.path.relpath(p, ROOT).replace(os.sep, '/'))
    sys.exit(0 if ok else 1)
