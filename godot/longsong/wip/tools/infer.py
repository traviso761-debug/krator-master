# lines whose := may have no type: an element of an untyped array or dictionary, a .call(, a .get(, a ternary with one of these
import re,sys
bad=re.compile(r':=\s*(.*)$')
for p in sys.argv[1:]:
    for n,l in enumerate(open(p,encoding='utf-8'),1):
        c=l.split('      # ')[0].rstrip()
        m=bad.search(c)
        if not m or c.strip().startswith('#') or 'const ' in c or 'func ' in c.split(':=')[0]: continue
        r=m.group(1)
        if re.match(r'^(float|int|str|bool|String|Vector[234]i?|Color|Basis|Transform3D|absf|absi|maxf|minf|clampf|lerpf|deg_to_rad|rad_to_deg|sqrt|sin|cos|atan2|floor[if]|ceil[if]|round[if]|PackedVector2Array|PackedVector3Array|PackedFloat32Array|PackedInt32Array|range|F\.box|Rect2|AABB|smoothstep|fmod|fposmod)\(',r) and ' if ' not in r and ' else ' not in r: continue
        if re.search(r'\.call\(|\.get\(|\.pop_|\bq\[|\bc\[|\bs\[|\bo\[|\bl\[|\][\s]*\[|\]\[|\b\w+\["',r):
            print('%s:%d: %s'%(p.split('/')[-1],n,c.strip()[:170]))
