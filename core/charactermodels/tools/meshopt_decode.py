#!/usr/bin/env python3
"""A .glb packed with EXT_meshopt_compression unpacked to a plain one (glbio and Godot read neither the extension).

  python3 tools/meshopt_decode.py <in.glb> [<out.glb>]      # in place when no out is given; a plain file is left alone

Mesh2Motion's CC0 clips (donors/anims/m2m) come packed. This reads meshoptimizer's vertex codec, version 0, in ATTRIBUTES
mode, with its filters NONE, QUATERNION and EXPONENTIAL (the three an animation uses); anything else stops with a message.
"""
import json, struct, sys
import numpy as np


def _bytes_group(data, o, bits, out, at):
    if bits == 0:
        return o
    if bits == 3:
        out[at:at + 16] = data[o:o + 16]
        return o + 16
    nb, per, sent, sh = (4, 4, 3, 2) if bits == 1 else (8, 2, 15, 4)
    var = o + nb
    k = at
    for i in range(nb):
        byte = data[o + i]
        for _ in range(per):
            enc = (byte >> (8 - sh)) & sent
            byte = (byte << sh) & 0xFF
            if enc == sent:
                out[k] = data[var]
                var += 1
            else:
                out[k] = enc
            k += 1
    return var


def decode_vertices(data, count, size):
    if data[0] != 0xA0:
        sys.exit('meshopt_decode: vertex codec version %#x is not read here' % data[0])
    o = 1
    last = bytearray(data[len(data) - size:])
    block_max = min((8192 // size) & ~15, 256)
    dst = bytearray(count * size)
    done = 0
    while done < count:
        n = min(block_max, count - done)
        aligned = (n + 15) & ~15
        buf = bytearray(aligned)
        for k in range(size):
            hs = (aligned // 16 + 3) // 4
            head = data[o:o + hs]
            o += hs
            for g in range(aligned // 16):
                bits = (head[g // 4] >> ((g % 4) * 2)) & 3
                if bits == 0:
                    buf[g * 16:g * 16 + 16] = bytes(16)
                o = _bytes_group(data, o, bits, buf, g * 16)
            p = last[k]
            for i in range(n):
                v = buf[i]
                p = (((-(v & 1)) ^ (v >> 1)) + p) & 0xFF
                dst[(done + i) * size + k] = p
            last[k] = p
        done += n
    return bytes(dst)


def _filter(raw, name, count, size):
    if name in (None, 'NONE'):
        return raw
    if name == 'QUATERNION' and size == 8:
        d = np.frombuffer(raw, np.int16).reshape(count, 4).astype(np.float64)
        sf = (d[:, 3].astype(np.int64) | 3).astype(np.float64)
        ss = (1.0 / np.sqrt(2.0)) / sf
        x, y, z = d[:, 0] * ss, d[:, 1] * ss, d[:, 2] * ss
        w = np.sqrt(np.maximum(0.0, 1.0 - x * x - y * y - z * z))
        qc = d[:, 3].astype(np.int64) & 3
        out = np.zeros((count, 4))
        r = np.arange(count)
        out[r, (qc + 1) & 3], out[r, (qc + 2) & 3], out[r, (qc + 3) & 3], out[r, qc] = x, y, z, w
        return np.round(out * 32767.0).astype(np.int16).tobytes()
    if name == 'EXPONENTIAL' and size % 4 == 0:
        v = np.frombuffer(raw, np.int32)
        return (np.ldexp(((v << 8) >> 8).astype(np.float64), (v >> 24))).astype(np.float32).tobytes()
    sys.exit('meshopt_decode: filter %s on a stride of %d is not read here' % (name, size))


def decode_glb(data):
    jl = struct.unpack('<I', data[12:16])[0]
    j = json.loads(data[20:20 + jl])
    if 'EXT_meshopt_compression' not in j.get('extensionsUsed', []) + j.get('extensionsRequired', []):
        return None
    o = 20 + jl
    bl = struct.unpack('<I', data[o:o + 4])[0]
    blob = data[o + 8:o + 8 + bl]
    out = bytearray()
    for v in j['bufferViews']:
        e = (v.get('extensions') or {}).get('EXT_meshopt_compression')
        if e:
            if e['mode'] != 'ATTRIBUTES':
                sys.exit('meshopt_decode: mode %s is not read here' % e['mode'])
            src = blob[e.get('byteOffset', 0):e.get('byteOffset', 0) + e['byteLength']]
            raw = _filter(decode_vertices(src, e['count'], e['byteStride']), e.get('filter'), e['count'], e['byteStride'])
        else:
            raw = blob[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']]
        while len(out) % 4:
            out.append(0)
        v.pop('extensions', None)
        v['buffer'], v['byteOffset'], v['byteLength'] = 0, len(out), len(raw)
        out += raw
    while len(out) % 4:
        out.append(0)
    j['buffers'] = [{'byteLength': len(out)}]
    for k in ('extensionsUsed', 'extensionsRequired'):
        if k in j:
            j[k] = [x for x in j[k] if x != 'EXT_meshopt_compression']
            if not j[k]:
                del j[k]
    js = json.dumps(j, separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4)
    body = struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(out), 0x004E4942) + bytes(out)
    return b'glTF' + struct.pack('<II', 2, 12 + len(body)) + body


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    got = decode_glb(open(sys.argv[1], 'rb').read())
    if got is None:
        print(sys.argv[1], 'is plain already')
    else:
        open(sys.argv[2] if len(sys.argv) > 2 else sys.argv[1], 'wb').write(got)
        print(sys.argv[1], '->', len(got) // 1024, 'KB')
