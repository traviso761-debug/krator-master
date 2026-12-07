# Packs the twelve cast heads (make_head.py --set cast) into one [G data] fragment, 42b-et-head-cast.js: per head
# and level an indexed mesh, positions as int16 (q = 20000 per head height) and indices as uint16, both base64; the
# head's crown seat measured on its planar level. The fragment decodes them back into what etHeadGeo returns.
#   python kits/eternian/heads/pack_cast.py [<cast dir>] [<out .js>]
# The fragment is the kit's src/42b-et-head-cast.js; 42-et-head.js draws from it (style 'cast').
import base64, json, os, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
CAST = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'cast')
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, '..', 'src', '42b-et-head-cast.js')
Q = 20000
LEVELS = [('planar', 'planar'), ('lo', '400')]   # the fragment's name, make_head.py's


def indexed(pos):
    """the triangle list as unique quantised vertices and indices"""
    vs, idx = {}, []
    for i in range(0, len(pos), 3):
        k = tuple(int(round(v * Q)) for v in pos[i:i + 3])
        idx.append(vs.setdefault(k, len(vs)))
    assert len(vs) < 65536
    return list(vs), idx


def section(pos, y):
    """the points where the mesh's edges cross the level y (the head's outline there)"""
    out = []
    for t in range(0, len(pos), 9):
        T = [pos[t + k * 3:t + k * 3 + 3] for k in range(3)]
        for a, b in ((T[0], T[1]), (T[1], T[2]), (T[2], T[0])):
            if (a[1] - y) * (b[1] - y) < 0:
                f = (y - a[1]) / (b[1] - a[1]); out.append([a[k] + (b[k] - a[k]) * f for k in range(3)])
    return out


def seat(pos):
    """where a headdress sits (head heights, the generator's frame): the head's outline at y .84 (half-width, front,
    back), the brow's front (the outline at y .62, within .1 of the midline) and the cranium's top"""
    band, brow = section(pos, .84), [p for p in section(pos, .62) if abs(p[0]) < .1]
    r = lambda v: round(v, 4)
    return {'y': .84, 'w': r(max(abs(p[0]) for p in band)), 'zf': r(max(p[2] for p in band)),
            'zb': r(min(p[2] for p in band)), 'brow': r(max(p[2] for p in brow)), 'top': r(max(pos[1::3]))}


report = json.load(open(os.path.join(CAST, 'heads.json'), encoding='utf-8'))
heads, total = [], 0
for key, info in report.items():
    h = {'id': key, 'note': info['note'], 'sex': key[0], 'age': int(key[1:])}
    for name, lv in LEVELS:
        pos = json.load(open(os.path.join(CAST, 'mpfb-head-%s-%s.json' % (key, lv)), encoding='utf-8'))['pos']
        verts, idx = indexed(pos)
        if name == 'planar':
            h['seat'] = seat(pos)
        v = base64.b64encode(struct.pack('<%dh' % (3 * len(verts)), *[c for p in verts for c in p])).decode()
        i = base64.b64encode(struct.pack('<%dH' % len(idx), *idx)).decode()
        h[name] = {'n': len(idx) // 3, 'top': round(max(pos[1::3]), 4), 'v': v, 'i': i}
        total += len(v) + len(i)
    heads.append(h)

lines = ['// prefix: et',
         '// ================================================================= THE CAST HEADS (heads/HEADS.md: MPFB heads for the statuary)',
         '// Twelve heads cut from MakeHuman (MPFB2) bodies by heads/make_head.py --set cast and packed by heads/pack_cast.py: do not',
         '// edit the data by hand. Eyes closed (the dead), the mouth closed, the neck tapered; the generator\'s frame (chin at y 0,',
         '// crown at 1, the neck\'s foot at -0.16, the face toward +z). Two levels: `planar` (~1300 triangles, the Deco-cubist',
         '// planes: heads, busts, colossi) and `lo` (400: the figures\' heads, the far ones). `seat` is where a headdress sits.',
         '// The meshes are MakeHuman\'s base mesh and targets: CC0.',
         '//   etCastHeadGeo(k, level)   -> {pos, uv, eyes}: a non-indexed triangle list as etHeadGeo returns; k an index or an id',
         '//   etCastPick(seed, o)       -> an index from a seed (core/rand), o.sex \'m\' | \'w\' to hold to one',
         '// [G data]: arrays of numbers only, no three.js, no DOM.',
         'const ET_CAST_Q=%d;' % Q,
         'const ET_CAST_HEADS=[']
for h in heads:
    lines.append(' ' + json.dumps(h, separators=(',', ':')) + ',')
lines += ['];',
          '/* base64 to bytes, without atob (a Godot port reads the same strings with Marshalls) */',
          'const ET_B64=(()=>{const t=new Int16Array(128).fill(-1),a=\'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/\';for(let i=0;i<64;i++)t[a.charCodeAt(i)]=i;return t;})();',
          'function etB64(s){let n=s.length;while(n&&s[n-1]===\'=\')n--;const out=new Uint8Array(n*3>>2);let o=0,acc=0,bits=0;',
          ' for(let i=0;i<n;i++){acc=(acc<<6)|ET_B64[s.charCodeAt(i)];bits+=6;if(bits>=8){bits-=8;out[o++]=(acc>>bits)&255;}}return out;}',
          'const ET_CAST_CACHE={};',
          'function etCastHeadGeo(k,level){const h=typeof k===\'number\'?ET_CAST_HEADS[k]:ET_CAST_HEADS.find(x=>x.id===k);if(!h)return null;',
          ' const lv=level===\'lo\'?\'lo\':\'planar\',key=h.id+\':\'+lv;',
          ' if(!ET_CAST_CACHE[key]){const vb=etB64(h[lv].v),ib=etB64(h[lv].i),dv=new DataView(vb.buffer),di=new DataView(ib.buffer);',
          '  const V=new Float32Array(vb.length/2);for(let i=0;i<V.length;i++)V[i]=dv.getInt16(i*2,true)/ET_CAST_Q;',
          '  const I=new Uint16Array(ib.length/2);for(let i=0;i<I.length;i++)I[i]=di.getUint16(i*2,true);ET_CAST_CACHE[key]={V:V,I:I};}',
          ' const C=ET_CAST_CACHE[key],G={pos:new Array(C.I.length*3),uv:new Array(C.I.length*2),eyes:\'closed\'};',
          ' for(let t=0;t<C.I.length;t++){const j=C.I[t]*3,x=C.V[j],y=C.V[j+1],z=C.V[j+2];G.pos[t*3]=x;G.pos[t*3+1]=y;G.pos[t*3+2]=z;G.uv[t*2]=x+.5;G.uv[t*2+1]=y;}',
          ' return G;}',
          'function etCastPick(seed,o){o=o||{};const pool=ET_CAST_HEADS.map((h,i)=>i).filter(i=>!o.sex||ET_CAST_HEADS[i].sex===o.sex);',
          ' return pool[Math.floor(KRAND.unit(KRAND.hash(seed>>>0,0xca57,1))*pool.length)%pool.length];}',
          'globalThis.ET_CAST_Q=ET_CAST_Q;globalThis.ET_CAST_HEADS=ET_CAST_HEADS;globalThis.etCastHeadGeo=etCastHeadGeo;globalThis.etCastPick=etCastPick;',
          '']
open(OUT, 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
print('PACK %d heads, %.1f KB of base64, %.1f KB file' % (len(heads), total / 1024, os.path.getsize(OUT) / 1024))
