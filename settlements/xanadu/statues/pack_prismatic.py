# Packs the Prismatic Orders' statues (make_prismatic.py's out/*.json) into one [G data] fragment,
# kits/xanadu/extra/77a-xa-statue-cast.js (settlements/xanadu/src/ until 2026-12-07): per statue an indexed mesh, positions int16 (q = 2000 per metre) and indices uint16, both
# base64, the triangles grouped by material in a fixed order. The kit's frame: y up, the face toward +z, the throne's
# foot at y 0, metres.
#   python settlements/xanadu/statues/pack_prismatic.py [<statue dir>] [<out .js>]
import base64, json, os, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'out')
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, '..', '..', '..', 'kits', 'xanadu', 'extra', '77a-xa-statue-cast.js')
Q = 2000
ORDER = ['flashing-eye', 'history-monks', 'beacon', 'viridian-thought', 'iridescent', 'azure-dream', 'violet-storm', 'white-lily']
PARTS = ['skin', 'robe', 'stone', 'accent', 'gem', 'gold']

statues, total = [], 0
for name in ORDER:
    D = json.load(open(os.path.join(SRC, name + '.json'), encoding='utf-8'))
    vs, idx, groups = {}, [], []
    for pi, part in enumerate(PARTS):
        P = D['parts'].get(part, []); t0 = len(idx) // 3
        for i in range(0, len(P), 9):
            tri = [vs.setdefault((pi,) + tuple(int(round(c * Q)) for c in (P[j], P[j + 2], -P[j + 1])), len(vs)) for j in (i, i + 3, i + 6)]
            if len(set(tri)) == 3: idx += tri
        groups.append([t0, len(idx) // 3 - t0])
    assert len(vs) < 65536 and max(abs(c) for k in vs for c in k[1:]) < 32767
    v = base64.b64encode(struct.pack('<%dh' % (3 * len(vs)), *[c for k in vs for c in k[1:]])).decode()
    pv = [0] * (len(PARTS) + 1)                    # the vertices are in part order: where each part's begin
    for k in vs: pv[k[0] + 1] += 1
    for i in range(len(PARTS)): pv[i + 1] += pv[i]
    i = base64.b64encode(struct.pack('<%dH' % len(idx), *idx)).decode()
    r = lambda c: [round(x, 3) for x in c]
    statues.append({'id': name, 'name': D['name'], 'seated': D['seated'], 'h': round(D['height'], 3), 'n': len(idx) // 3,
                    'colour': r(D['colour']), 'accent': r(D['accent']), 'gem': r(D['gem']), 'tri': groups, 'vert': pv, 'v': v, 'i': i})
    total += len(v) + len(i)

lines = ['// prefix: xa',
         '// ================================================================= THE PRISMATIC ORDERS\' STATUES (statues/STATUES.md)',
         '// One cult image for each of Qiblai\'s eight monasteries, made by statues/make_prismatic.py (MakeHuman / MPFB2 bodies,',
         '// the Deco robe, haloes, thrones) and packed by statues/pack_prismatic.py: do not edit the data by hand. The frame: y up,',
         '// the face toward +z, the throne\'s foot at y 0, metres. Triangles and vertices are grouped by material in the order',
         '// XA_STATUE_PARTS: `tri` [first triangle, count] and `vert` (where each part\'s vertices begin) per part. `colour`, `accent`',
         '// and `gem` are the Order\'s robe, enamel and stones (linear rgb).',
         '//   xaStatueGeo(k) -> {pos: Float32Array, idx: Uint16Array} (indexed; cached)',
         '// [G data]: arrays of numbers only, no three.js, no DOM.',
         'const XA_STATUE_Q=%d;' % Q,
         'const XA_STATUE_PARTS=%s;' % json.dumps(PARTS, separators=(',', ':')),
         'const XA_STATUES=[']
for s in statues:
    lines.append(' ' + json.dumps(s, separators=(',', ':')) + ',')
lines += ['];',
          'const XA_STATUE_CACHE={};',
          "function xaB64(s){const A='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/',T=xaB64.T||(xaB64.T=(()=>{const t={};for(let i=0;i<64;i++)t[A[i]]=i;return t;})());",
          " let n=s.length;while(n&&s[n-1]==='=')n--;const out=new Uint8Array(Math.floor(n*3/4));let o=0;",
          ' for(let i=0;i<n;i+=4){const a=T[s[i]],b=T[s[i+1]],c=i+2<n?T[s[i+2]]:0,d=i+3<n?T[s[i+3]]:0;out[o++]=a<<2|b>>4;if(i+2<n)out[o++]=(b&15)<<4|c>>2;if(i+3<n)out[o++]=(c&3)<<6|d;}',
          ' return out;}',
          'function xaStatueGeo(k){const s=XA_STATUES[k];if(!s)return null;',
          ' if(!XA_STATUE_CACHE[k]){const vb=xaB64(s.v),ib=xaB64(s.i),dv=new DataView(vb.buffer),di=new DataView(ib.buffer);',
          '  const V=new Float32Array(vb.length/2);for(let i=0;i<V.length;i++)V[i]=dv.getInt16(i*2,true)/XA_STATUE_Q;',
          '  const I=new Uint16Array(ib.length/2);for(let i=0;i<I.length;i++)I[i]=di.getUint16(i*2,true);XA_STATUE_CACHE[k]={pos:V,idx:I};}',
          ' return XA_STATUE_CACHE[k];}',
          'globalThis.XA_STATUES=XA_STATUES;globalThis.XA_STATUE_PARTS=XA_STATUE_PARTS;globalThis.xaStatueGeo=xaStatueGeo;',
          '']
open(OUT, 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
print('PACK %d statues, %.1f KB of base64, %.1f KB file' % (len(statues), total / 1024, os.path.getsize(OUT) / 1024))
for s in statues: print('  %-18s %5d tris %5d verts' % (s['id'], s['n'], s['vert'][-1]))
