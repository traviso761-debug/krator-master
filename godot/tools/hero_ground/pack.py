"""The binary files Godot reads: a JSON header line, then deflated arrays (hero_ground.gd `_blob`)."""
import json
import os
import zlib

import numpy as np


def write(path, meta, arrays):
    """arrays: {name: ndarray}; the reader gets raw little-endian bytes back by name"""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    head, body, off = dict(meta), [], 0
    head['arrays'] = {}
    for k, a in arrays.items():
        raw = np.ascontiguousarray(a).tobytes()
        z = zlib.compress(raw, 9)
        head['arrays'][k] = dict(dtype=str(a.dtype), shape=list(a.shape), at=off, z=len(z), raw=len(raw))
        body.append(z)
        off += len(z)
    h = json.dumps(head, separators=(',', ':')).encode()
    tmp = path + '.tmp'
    with open(tmp, 'wb') as f:
        f.write(b'KHG1' + np.uint32(len(h)).tobytes() + h + b''.join(body))
    os.replace(tmp, path)
    return os.path.getsize(path)
