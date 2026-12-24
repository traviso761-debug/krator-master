"""The Song's letters: every line of cd_song.gd written in Xanadui by the hand of lore/tongues-of-krator.html (its own KR.xanadui), one row
a line, white on black, into godot/citadel/data/song.png, and where each line stands into song.json.
    python3 godot/citadel/tools/make_song.py
Needs node with playwright (as every verify.py here). The page itself is only read."""
import io, json, os, re, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(HERE, '..', 'data')
src = io.open(os.path.join(HERE, '..', 'cd_song.gd'), encoding='utf-8').read()
lines = re.findall(r'"id": "(\w+)", "say": "([^"]+)"', src)
JS = r'''
const {chromium} = require('playwright');
(async () => {
  const [page_, lines, out] = JSON.parse(require('fs').readFileSync(process.argv[2], 'utf8'));
  const b = await chromium.launch();
  const p = await b.newPage({viewport: {width: 4096, height: 600}, deviceScaleFactor: 1.8});
  await p.goto('file://' + page_);
  const got = await p.evaluate((lines) => {
    document.body.innerHTML = '<div id="all" data-tongue="xanadui" style="background:#000;padding:0;position:absolute;left:0;top:0;width:2100px"></div>';
    const st = document.createElement('style');
    st.textContent = 'html,body{background:#000!important} #all .ink,#all .mk{stroke:#fff!important;stroke-width:3.8!important} #all .dotf{fill:#fff!important} #all .wh{stroke:#fff!important;stroke-width:3.8!important}'
      + ' #all .row_{display:flex;gap:18px;align-items:flex-start;height:70px;position:relative;overflow:hidden;width:max-content;padding:2px 4px;background:#000} #all .word{display:flex;gap:1px} #all svg{display:block}';
    document.head.appendChild(st);
    const all = document.getElementById('all'), rows = [];
    for (const [id, say] of lines) {
      const d = document.createElement('div'); d.className = 'row_ plain'; all.appendChild(d);
      KR.xanadui(say, d);
      // one height for all: a syllable block is 96 units, 122 with a letter under it; the row takes 113 units in 70 px (nothing stands lower)
      d.querySelectorAll('svg').forEach(s => { const v = s.getAttribute('viewBox').split(' ').map(Number); s.setAttribute('width', v[2] * 0.62); s.setAttribute('height', v[3] * 0.62); });
      const unk = d.querySelectorAll('.unk').length;
      rows.push([id, d.getBoundingClientRect().width, unk]);
    }
    return rows;
  }, lines);
  const n = Math.ceil(lines.length / 2);
  await p.evaluate((n) => { [...document.querySelectorAll('.row_')].forEach((d, i) => { d.style.position = 'absolute'; d.style.left = (i < n ? 0 : 1100) + 'px'; d.style.top = (i % n) * 74 + 'px'; }); }, n);
  await p.setViewportSize({width: 2200, height: n * 74});
  await p.screenshot({path: out, clip: {x: 0, y: 0, width: 2200, height: n * 74}});
  console.log(JSON.stringify(got));
  await b.close();
})();
'''
with tempfile.TemporaryDirectory() as t:
    js, arg, png = (os.path.join(t, n) for n in ('w.js', 'a.json', 'song.png'))
    io.open(js, 'w', encoding='utf-8').write(JS)
    io.open(arg, 'w', encoding='utf-8').write(json.dumps([os.path.join(ROOT, 'lore', 'tongues-of-krator.html'), lines, png]))
    r = subprocess.run(['node', js, arg], capture_output=True, text=True, cwd=ROOT)
    if r.returncode:
        sys.exit(r.stderr[-1500:])
    got = json.loads(r.stdout.strip().splitlines()[-1])
    from PIL import Image
    im = Image.open(png).convert('L')
    a = {}
    for i, (rid, w, unk) in enumerate(got):
        if unk:
            sys.exit('%s: %d letters the script does not have' % (rid, unk))
        if w > 1096:
            sys.exit('%s: %d px long' % (rid, w))
        n = (len(got) + 1) // 2
        a[rid] = {'x': (i // n) * 0.5, 'y': round((i % n) / n, 6), 'w': round(w / 2200, 6), 'h': round(1 / n, 6), 'long': round(w / 74, 3)}
    im.save(os.path.join(OUT, 'song.png'), optimize=True)
    io.open(os.path.join(OUT, 'song.json'), 'w', encoding='utf-8', newline='\n').write(json.dumps({'made_by': 'godot/citadel/tools/make_song.py', 'lines': a}, ensure_ascii=False, indent=1) + '\n')
    print(len(a), 'lines', im.size, os.path.getsize(os.path.join(OUT, 'song.png')) // 1024, 'KB; longest', max(v['long'] for v in a.values()))
