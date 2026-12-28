#!/usr/bin/env python3
"""Headless audit verifying every prop registered in godot_native_props.json exists on disk."""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT_DIR = os.path.dirname(HERE)
CHAR_DIR = os.path.join(GODOT_DIR, 'data', 'characters')
REGISTRY_PATH = os.path.join(CHAR_DIR, 'godot_native_props.json')


def resolve_glb_path(glb_ref):
    ref = str(glb_ref or '').replace('\\', '/').strip()
    if ref.startswith('res://'):
        return os.path.join(GODOT_DIR, *ref[len('res://'):].split('/'))
    cand = os.path.join(CHAR_DIR, *ref.split('/'))
    if os.path.isfile(cand):
        return cand
    return os.path.join(GODOT_DIR, *ref.split('/'))


def main():
    with open(REGISTRY_PATH, encoding='utf-8') as fh:
        doc = json.load(fh)
    props = doc['props'] if isinstance(doc, dict) and 'props' in doc else doc
    missing = []
    for entry in props:
        pid = entry.get('id', '<unknown>')
        glb_ref = entry.get('glb', '')
        path = resolve_glb_path(glb_ref)
        if not os.path.isfile(path):
            missing.append('%s (missing: %s)' % (pid, glb_ref))
        else:
            sz = os.path.getsize(path)
            if sz <= 100:
                missing.append('%s (too small %dB: %s)' % (pid, sz, glb_ref))
    total = len(props)
    present = total - len(missing)
    if missing:
        print('FAIL: %d/%d registered prop GLBs missing or invalid:' % (len(missing), total))
        for m in missing:
            print('  - ' + m)
        sys.exit(1)
    print('OK: %d/%d registered prop GLBs present' % (present, total))
    sys.exit(0)


if __name__ == '__main__':
    main()
