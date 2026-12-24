"""The citadel's ornament drawn (tools/art.js) into godot/citadel/data/art: glass, inlay masks, pictures, carpets.
    python3 godot/citadel/tools/make_art.py [name ...]
Needs node with playwright. Masks are PNG and a little blurred (their shader finds the edge again, sharp at any distance); the rest JPEG."""
import base64, io, json, os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'data', 'art')
os.makedirs(OUT, exist_ok=True)
JS = r'''
const {chromium}=require('playwright'),fs=require('fs');(async()=>{const [src,want,out]=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));
const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>{console.error(String(e));process.exitCode=1});await p.setContent('<body></body>');await p.addScriptTag({content:fs.readFileSync(src,'utf8')});
const names=(await p.evaluate(()=>Object.keys(ART))).filter(n=>!want.length||want.includes(n));
for(const n of names){const d=await p.evaluate(n=>{const [w,h,f]=ART[n];const c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d');g.lineJoin='round';g.lineCap='round';f(g,w,h);return c.toDataURL('image/png')},n);fs.writeFileSync(out+'/'+n+'.png',Buffer.from(d.split(',')[1],'base64'));console.log(n)}
await b.close()})().catch(e=>{console.error(e);process.exit(1)})'''
with tempfile.TemporaryDirectory() as t:
    js, arg = os.path.join(t, 'r.js'), os.path.join(t, 'a.json')
    io.open(js, 'w', encoding='utf-8').write(JS)
    io.open(arg, 'w', encoding='utf-8').write(json.dumps([os.path.join(HERE, 'art.js'), sys.argv[1:], t]))
    r = subprocess.run(['node', js, arg], capture_output=True, text=True, cwd=HERE)
    if r.returncode:
        sys.exit((r.stderr or r.stdout)[-1500:])
    from PIL import Image, ImageFilter
    for n in r.stdout.split():
        im = Image.open(os.path.join(t, n + '.png')).convert('RGB')
        if n == 'pi_lantern':      # two lines of the Song go round it, each letter in the colour of its own side of the house
            song = json.load(io.open(os.path.join(HERE, '..', 'data', 'song.json'), encoding='utf-8'))['lines']
            sheet = Image.open(os.path.join(HERE, '..', 'data', 'song.png')).convert('L')
            W, H = im.size
            y0, h = int(H * .468), int(H * .138)
            hues = [(255, 90, 74), (255, 154, 58), (255, 210, 74), (99, 224, 122), (79, 224, 220), (90, 140, 255), (178, 120, 255), (255, 244, 214)]
            total = sum(song[q]['long'] for q in ('revive', 'symphony')) * h
            gap = (W - total) / 2.0
            x = gap * .5
            for q in ('revive', 'symphony'):
                c = song[q]
                box = (int(c['x'] * sheet.width), int(c['y'] * sheet.height), int((c['x'] + c['w']) * sheet.width), int((c['y'] + c['h']) * sheet.height))
                w = int(c['long'] * h)
                m = sheet.crop(box).resize((w, h), Image.LANCZOS).point(lambda v: max(0, min(255, int((v - 96) * 3.2))))
                ink = Image.new('RGB', (w, h))
                for i in range(w):
                    k = (x + i) / W * 8.0
                    ink.paste(hues[int(k) % 8], (i, 0, i + 1, h))
                im.paste(ink, (int(x), y0), m)
                x += w + gap
        if n == 'pi_progress':      # over the walking citadel, the two lines about its walls and towers
            song = json.load(io.open(os.path.join(HERE, '..', 'data', 'song.json'), encoding='utf-8'))['lines']
            sheet = Image.open(os.path.join(HERE, '..', 'data', 'song.png')).convert('L')
            h, gap, x = 100, 70, 742
            for q in ('miles', 'girdled'):
                c = song[q]
                box = (int(c['x'] * sheet.width), int(c['y'] * sheet.height), int((c['x'] + c['w']) * sheet.width), int((c['y'] + c['h']) * sheet.height))
                w = int(c['long'] * h)
                m = sheet.crop(box).resize((w, h), Image.LANCZOS).point(lambda v: max(0, min(255, int((v - 96) * 3.2))))
                big = m.filter(ImageFilter.MaxFilter(9))
                im.paste((23, 20, 24), (x, 72), big)
                im.paste((251, 236, 196), (x, 72), m)
                x += w + gap
        if n.startswith('fl_'):
            w, h = im.size      # (blurred as something that repeats: its edges run on)
            big = Image.new('RGB', (w + 32, h + 32))
            for x in (-w + 16, 16, w + 16):
                for y in (-h + 16, 16, h + 16):
                    big.paste(im, (x, y))
            im = big.filter(ImageFilter.GaussianBlur(2.2)).crop((16, 16, w + 16, h + 16))
            im.save(os.path.join(OUT, n + '.png'), optimize=True)
            f = n + '.png'
        else:
            im.save(os.path.join(OUT, n + '.jpg'), quality=91, subsampling=0)
            f = n + '.jpg'
        print('%-14s %s %d KB' % (n, im.size, os.path.getsize(os.path.join(OUT, f)) // 1024))
