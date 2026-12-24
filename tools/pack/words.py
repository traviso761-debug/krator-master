#!/usr/bin/env python3
"""tools/pack/words.py: the words no shipped name may carry (tools/pack/krator_words.txt).

  bad(name) -> [word]     the listed words a name carries, as whole tokens
  strip(name) -> name     the name without those tokens (joined by _), '' when nothing is left
"""
import os
import re

_HERE = os.path.dirname(os.path.abspath(__file__))
_EXACT = None
_PREFIX = None


def _load():
    global _EXACT, _PREFIX
    if _EXACT is not None:
        return
    _EXACT = set()
    _PREFIX = []
    with open(os.path.join(_HERE, 'krator_words.txt'), encoding='utf-8') as f:
        for line in f:
            w = line.strip().lower()
            if not w or w.startswith('#'):
                continue
            if w.endswith('*'):
                _PREFIX.append(w[:-1])
            else:
                _EXACT.add(w)


def tokens(name):
    s = re.sub(r'([a-z0-9])([A-Z])', r'\1 \2', name or '')
    return [t.lower() for t in re.split(r'[^A-Za-z0-9]+', s) if t]


def _is_bad(tok):
    return tok in _EXACT or any(tok.startswith(p) for p in _PREFIX)


def bad(name):
    _load()
    return [t for t in tokens(name) if _is_bad(t)]


def strip(name):
    _load()
    return '_'.join(t for t in tokens(name) if not _is_bad(t))
