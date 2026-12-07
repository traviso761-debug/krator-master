#!/usr/bin/env python3
"""One Ancients target's builders for another world's page, READ IN PLACE and sealed in one closure (as
kits/tents/tents_bundle.py seals TNK and kits/xanadu/kit_bundle.py seals XAK), so the kit's globals (MAT, KIT, REG, TAU,
clamp, rng, terrainH, ...) meet neither the page's nor another kit's:

    bundle(target='hill', key='ANCHILL') -> (js, files)

The fragments are the target's own page's, pruned as build.py prunes them (build.py target_sources), less the page
shell and the kit's host (00-head, the scene, probe, camera, views, the auto LOD, the rows, the generated pack and the
material record the host page already carries: core/materials/record 23 and 25, so the kit binds onto the PAGE's KMAT
and the page's packs). The closure returns:

    ANCHILL.build(root, d, name)   runs the target's builder (EXTRA_BUILDERS, then the kit's own by row key) into the
                                   Group `root` at the kit's origin, decay d, and bakes the kit's instanced items into
                                   it (kbake): {root, reg (the kit's registered volumes, in the kit's frame), site
                                   (HILL_SITE's entry for d, when the target has one), tris}
    ANCHILL.C, .MAT, .KIT, .REG, .errors, .fn (the target's named functions the host wants: hillNat, hillFloorR, HILLC)

The host places `root` (position, rotation) and registers `reg` in its own frame with core/tags. Nothing in the
closure registers with the page or adds to its scene."""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))

# the page shell and the kit's host; and core/materials/record 23 and 25, which the host page carries (one KMAT per page)
SKIP = ('00-head.html', '99-tail.html', '88x-matlib-pack.js', '89z-rows.js', '23-mat-record.js', '25-matlib-host.js',
        '90-core-door-host.js', '90-scene.js', '91-probe.js', '91z-views.js', '92-camera.js', '97-lod-auto.js')
# the functions and constants a host reads by name (absent ones are left out)
EXPORTS = {'hill': ['HILLC', 'hillNat', 'hillFloorR', 'hillRad', 'hillAng', 'HILL_SITE', 'HILLROOMS', 'HILL_ROOMS', 'hillPaveY']}   # the rooms: targets/hill/8ay0, 8ay1


def files(target):
    sys.path.insert(0, HERE)
    import importlib
    os.environ.setdefault('KRATOR_ALLOW_PLAIN_BUILD', '1')
    kb = importlib.import_module('build')          # kits/ancients/build.py (its main() is guarded)
    order, bodies, paths, late = kb.target_sources(target)
    out = [(f, paths.get(f)) for f in order if f not in SKIP and f in paths]
    return out, bodies


def rel(p):
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def safe(js):
    """Inline text may hold no literal script tag, not even in a comment."""
    return js.replace('</script', '<\\/script').replace('<script', '<\\x73cript')


HEAD = r'''
var KB_ERRS_ = [], KB_WIN_ = { addEventListener: function () {} };
var window = new Proxy(globalThis.window || globalThis, {
  get: function (t, k) {
    if (Object.prototype.hasOwnProperty.call(KB_WIN_, k)) return KB_WIN_[k];
    var v = t[k];
    return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v;
  },
  set: function (t, k, v) {
    if (k === 'onerror') return true;
    KB_WIN_[k] = v;
    return true;
  }
});
var self = window;
'''


def tail(target):
    ex = EXPORTS.get(target, [])
    fn = ', '.join("%s: typeof %s !== 'undefined' ? %s : null" % (n, n, n) for n in ex)
    return r'''
reportErr = function (m) { KB_ERRS_.push(String(m).slice(0, 600)); if (typeof console !== 'undefined') console.error('ANC: ' + m); };
function ancBuild(root, d, name) {
  var B = (typeof EXTRA_BUILDERS !== 'undefined' && EXTRA_BUILDERS[name]) || null;
  if (!B) { KB_ERRS_.push('no builder ' + name); return null; }
  var r0 = REG.length, G = null;
  try { G = B(root, 0, 0, d); } catch (e) { KB_ERRS_.push(name + ' d=' + d + ': ' + String(e && e.stack || e).slice(0, 800)); return null; }
  var tris = 0;
  try { kbake(root); } catch (e) { KB_ERRS_.push('kbake: ' + String(e && e.stack || e).slice(0, 800)); }
  root.updateMatrixWorld(true);
  root.traverse(function (o) { if (o.geometry && o.geometry.index) tris += (o.isInstancedMesh ? o.count : 1) * o.geometry.index.count / 3;
    else if (o.geometry && o.geometry.attributes.position) tris += (o.isInstancedMesh ? o.count : 1) * o.geometry.attributes.position.count / 3; });
  var site = typeof HILL_SITE !== 'undefined' ? HILL_SITE.filter(function (s) { return s && s.d === d; })[0] || HILL_SITE[HILL_SITE.length - 1] || null : null;
  return { root: root, group: G, reg: REG.slice(r0), site: site, tris: Math.round(tris) };
}
return { build: ancBuild, MAT: MAT, KIT: KIT, REG: REG, errors: KB_ERRS_, fn: { ''' + fn + r''' } };
'''


# the target's own builder, by name, for ancBuild (a target's 89z-rows.js declares EXTRA_BUILDERS; it is skipped above
# because it also declares the showcase's rows)
BUILDER = {'hill': 'var EXTRA_BUILDERS = { hill: hillAndRooms };'}   # the Hill and its rooms (targets/hill/8ay1)


def bundle(target='hill', key='ANCHILL'):
    fs, bodies = files(target)
    body = ''.join('/* ---- %s ---- */\n%s\n;\n' % (rel(p) if p else f, bodies[f]) for f, p in fs)
    js = ('/* %s: the Ancients kit\'s %s target in one closure (kits/ancients/kit_bundle.py). GENERATED: edit kits/ancients/src '
          'or targets/%s. */\n' % (key, target, target) +
          'var %s = (function(){\n' % key + HEAD + body + BUILDER.get(target, '') + '\n' + tail(target) + '})();\n')
    return safe(js), [rel(p) for f, p in fs if p]


if __name__ == '__main__':
    t = sys.argv[1] if len(sys.argv) > 1 else 'hill'
    js, fs = bundle(t)
    print('%d files, %d KB' % (len(fs), len(js) // 1024))
    for f in fs:
        print('  ' + f)
