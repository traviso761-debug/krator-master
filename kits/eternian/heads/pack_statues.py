# Packs the kit's Deco statues (make_statue.py --kit --body 1600) into one [G data] fragment, 43b-et-statue-cast.js, as
# pack_cast.py packs the heads: per statue an indexed mesh, positions int16 (q = 20000 per crown height) and indices
# uint16, both base64; the statue's head frame, so the kit's headdresses sit on its own head. The plinths are left
# out (etFigure draws its own). The kit's frame: y up, the face toward +z, the soles at y 0, the crown at y 1.
#   python kits/eternian/heads/pack_statues.py [<statue dir>] [<out .js>]
import base64, json, os, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'statues', 'kit')
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, '..', 'src', '43b-et-statue-cast.js')
Q = 20000
ORDER = sorted(f[:-5] for f in os.listdir(SRC) if f.endswith('.json'))

def kit(p): return (p[0], p[2], -p[1])          # Blender (z up, face -y) to the kit (y up, face +z)

statues, total = [], 0
for name in ORDER:
    D = json.load(open(os.path.join(SRC, name + '.json'), encoding='utf-8'))
    hd = D['head']; O, U = hd['O'], hd['U']
    crown = O[2] + U[2] * hd['H']                   # the crown's height: the statue's 1
    n = (D['parts']['body'] + D['parts']['robe']) * 9
    pos = D['pos'][:n]
    vs, idx = {}, []
    for i in range(0, len(pos), 3):
        k = tuple(int(round(c / crown * Q)) for c in kit(pos[i:i + 3]))
        idx.append(vs.setdefault(k, len(vs)))
    assert len(vs) < 65536 and max(abs(c) for k in vs for c in k) < 32767
    r = lambda v: [round(c, 4) for c in v]
    head = {'O': r([c / crown for c in kit(O)]), 'X': r(kit(hd['X'])), 'U': r(kit(U)), 'F': r(kit(hd['Fw'])),
            'H': round(hd['H'] / crown, 4), 'seat': {k: round(v, 4) for k, v in hd['seat'].items()}}
    key, pose = name.split('-')[:2]
    v = base64.b64encode(struct.pack('<%dh' % (3 * len(vs)), *[c for p in vs for c in p])).decode()
    i = base64.b64encode(struct.pack('<%dH' % len(idx), *idx)).decode()
    statues.append({'id': key + '-' + pose, 'person': key, 'sex': key[0], 'pose': pose, 'n': len(idx) // 3,
                    'head': head, 'v': v, 'i': i})
    total += len(v) + len(i)

lines = ['// prefix: et',
         '// ================================================================= THE CAST STATUES (heads/HEADS.md, "Statues": the Deco robe)',
         '// The cast people (MakeHuman / MPFB2 bodies) posed and robed in large planes by heads/make_statue.py --kit and packed by',
         '// heads/pack_statues.py: do not edit the data by hand. Eyes closed (the dead); never striding, never armed. The frame:',
         '// y up, the face toward +z, the soles at y 0, the crown at 1 (raised hands reach above it). `head` is the head\'s own',
         '// frame (origin O at the chin on the head\'s axis, axes X, U up and F the face, height H; `seat` in head heights), so a',
         '// headdress drawn for a cast head sits on a statue\'s head, bowed or not. The plinth is etFigure\'s.',
         '//   etStatueGeo(k)            -> {pos, uv, eyes}: a non-indexed triangle list, as etFigureGeo returns',
         '//   etStatuePick(seed, o)     -> an index for o.pose (the statue poses: ET_STATUE_POSES), o.sex \'m\' | \'w\'; -1 if none',
         '// Needs etB64 (42b-et-head-cast.js). [G data]: arrays of numbers only, no three.js, no DOM.',
         'const ET_STATUE_Q=%d;' % Q,
         'const ET_STATUES=[']
for s in statues:
    lines.append(' ' + json.dumps(s, separators=(',', ':')) + ',')
lines += ['];',
          'const ET_STATUE_POSES=%s;' % json.dumps(sorted({s['pose'] for s in statues}), separators=(',', ':')),
          'const ET_STATUE_CACHE={};',
          'function etStatueGeo(k){const s=ET_STATUES[k];if(!s)return null;',
          ' if(!ET_STATUE_CACHE[k]){const vb=etB64(s.v),ib=etB64(s.i),dv=new DataView(vb.buffer),di=new DataView(ib.buffer);',
          '  const V=new Float32Array(vb.length/2);for(let i=0;i<V.length;i++)V[i]=dv.getInt16(i*2,true)/ET_STATUE_Q;',
          '  const I=new Uint16Array(ib.length/2);for(let i=0;i<I.length;i++)I[i]=di.getUint16(i*2,true);ET_STATUE_CACHE[k]={V:V,I:I};}',
          ' const C=ET_STATUE_CACHE[k],G={pos:new Array(C.I.length*3),uv:new Array(C.I.length*2),eyes:\'closed\'};',
          ' for(let t=0;t<C.I.length;t++){const j=C.I[t]*3,x=C.V[j],y=C.V[j+1],z=C.V[j+2];G.pos[t*3]=x;G.pos[t*3+1]=y;G.pos[t*3+2]=z;G.uv[t*2]=x+.5;G.uv[t*2+1]=y;}',
          ' return G;}',
          'function etStatuePick(seed,o){o=o||{};const pool=ET_STATUES.map((s,i)=>i).filter(i=>ET_STATUES[i].pose===o.pose&&(!o.sex||ET_STATUES[i].sex===o.sex));',
          ' if(!pool.length)return -1;return pool[Math.floor(KRAND.unit(KRAND.hash(seed>>>0,0x57a7,1))*pool.length)%pool.length];}',
          'globalThis.ET_STATUE_Q=ET_STATUE_Q;globalThis.ET_STATUES=ET_STATUES;globalThis.ET_STATUE_POSES=ET_STATUE_POSES;globalThis.etStatueGeo=etStatueGeo;globalThis.etStatuePick=etStatuePick;',
          '']
open(OUT, 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
print('PACK %d statues, %.1f KB of base64, %.1f KB file' % (len(statues), total / 1024, os.path.getsize(OUT) / 1024))
