import re,sys
for z in sys.argv[1:]:
    s=open(f'godot/longsong/ls_z_{z}.gd',encoding='utf-8').read()
    print('=====',z)
    for m in re.finditer(r'"id": "([a-z0-9_]+)"',s):
        seg=s[m.start():m.start()+2600]
        nxt=re.search(r'\{"kind"',seg)
        if nxt: seg=seg[:nxt.start()]
        t=re.search(r'"text": "((?:[^"\\]|\\.)*)"',seg)
        n=re.search(r'"title": "((?:[^"\\]|\\.)*)"',seg)
        if t: print(m.group(1)+' | '+(n.group(1) if n else '')+' | '+t.group(1).replace('\\n\\n',' / ').replace('\\n',' / '))
