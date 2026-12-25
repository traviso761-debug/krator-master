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
