import re, html, io
R='/home/user/krator-master/godot/longsong/'
OUT='/tmp/claude-0/s/204396838936/scratchpad/longsong-library.html'
books={}
for f in ('order','world','house'):
    t=io.open(R+'ls_books_%s.gd'%f,encoding='utf-8').read()
    for m in re.finditer(r'^"([a-z]+\.[a-z0-9]+)": \{"title": "((?:[^"\\]|\\.)*)", "pages": \[\n(.*?)\],\n"note": "((?:[^"\\]|\\.)*)"\},',t,re.S|re.M):
        pages=re.findall(r'"""(.*?)"""',m[3],re.S)
        un=lambda s: s.replace('\\"','"').replace('\\n','\n')
        books[m[1]]={'title':un(m[2]),'pages':[un(p) for p in pages],'note':un(m[4])}
assert len(books)==85, len(books)
# rooms in the order in which one is let in: (prefix, room, its line, who comes in)
WHO={1:'Open to guests',2:'The household',3:'Monks, past the second rope',4:'Behind the Red Door',5:'The keepers'}
ROOMS=[('wel','The Hall of Welcome','Everything here was given. Not everything was wanted.',1),
('tes','The Hall of Testimony','Seen, said, inferred',1),
('rea','The Reading Room','What the house is willing to be asked about',1),
('deb','The Court of Open and Shut','Take a side. You may change it, but you must walk.',1),
('tab','The Refectory','Three hundred and twenty bowls, and one voice',1),
('gar','The Garden of Days','It is two hundred millimetres deep and eight hundred years long',1),
('sch','The House of Forms (the school)','First lesson: one drop',2),
('doj','The Floor (the dojo)','One place on it is worn. Do not stand there.',2),
('tit','The Tithe Barn','A valley, by weight',2),
('pre','The Printing Hall','The house prints what it is willing to be quoted on',2),
('han','The Hands (the works hall)','A hundred seats. The bread is better here.',2),
('run','The Run (the service passages)','Nobody is to hinder whoever is sweeping',2),
('cat','The Catalogue','Name, book, last night’s dream',3),
('res','The Restoration Halls','Things are returned as nearly as possible to before',3),
('sta','The Stacks: the Peoples and the Ancients','Two floors of what other people said about it',3),
('sti','The Garden of Held Water','It is always a little earlier here',3),
('red','The Red Door','Say one thing you have been wrong about',4),
('chr','The Chronicle','Today is on the table. It is still wet.',4),
('sil','Brother Silence’s corridor, behind the fifth door','The radio, the log, the reports',4),
('abb','The Abbot’s rooms','One waits',4),
('hou','The Hall of Hours and the observatory','None of them is wrong. Each has a card.',4),
('dee','The deep stacks: the Order’s Own, and the Strange','The clock here is slow, and exact',4),
('clo','The Closed Ward','They are guests. They are asked to stay.',5),
('kee','The Keepers’ Round','Leave your watch. It will be looked after.',5)]
STAND={'wel.letter':'A letter (LS-055)','dee.erased':'A book that has been wiped clean'}
def inline(s):
    s=html.escape(s,quote=False)
    return re.sub(r'\*(?!\s)([^*]+?)\*',r'<em>\1</em>',s)
def body(p):
    out=[]
    for para in p.split('\n\n'):
        lines=para.split('\n')
        i=0; buf=[]
        def flush():
            if any(b.strip() for b in buf): out.append('<p>'+'<br>'.join(inline(b) for b in buf)+'</p>')
            buf.clear()
        while i<len(lines):
            if ' |' in lines[i]:
                flush(); rows=[]
                while i<len(lines) and ' |' in lines[i]:
                    rows.append([c.strip() for c in lines[i].split('|')]); i+=1
                n=max(map(len,rows))
                out.append('<div class="t"><table>'+''.join('<tr>'+''.join('<td>%s</td>'%inline(c) for c in r+['']*(n-len(r)))+'</tr>' for r in rows)+'</table></div>')
            else:
                buf.append(lines[i]); i+=1
        flush()
    return '\n'.join(out) if out else '<p class="blank">(left blank)</p>'
left=set(books)
toc=[];main=[]
for pre,room,line,ring in ROOMS:
    ids=[b for b in books if b.startswith(pre+'.')]
    assert ids, pre
    left-=set(ids)
    toc.append('<li><a href="#r-%s">%s</a> <span>%d</span><ul>%s</ul></li>'%(pre,room,len(ids),''.join('<li><a href="#%s">%s</a></li>'%(b,inline(books[b]['title'] or STAND[b])) for b in ids)))
    main.append('<section class="room" id="r-%s"><header><p class="who">%s</p><h2>%s</h2><p class="line">%s</p></header>'%(pre,WHO[ring],room,line))
    for b in ids:
        d=books[b]; n=len(d['pages'])
        title=inline(d['title']) if d['title'] else '<span class="none">%s</span>'%STAND[b]
        main.append('<article id="%s"><h3>%s <code>%s</code></h3>'%(b,title,b))
        for j,p in enumerate(d['pages']):
            main.append('<div class="page"><p class="no">%d of %d</p>%s</div>'%(j+1,n,body(p)))
        if d['note']: main.append('<aside><span>The reader’s note</span>%s</aside>'%inline(d['note']).replace('\n\n','<br><br>'))
        main.append('</article>')
    main.append('</section>')
assert not left, left
words=sum(len(re.findall(r"[^\W_]+(?:['’][^\W_]+)*",' '.join(b['pages'])+' '+b['note'])) for b in books.values())
END=io.open('/tmp/claude-0/s/204396838936/scratchpad/work/library_end.html',encoding='utf-8').read()
CSS='''
:root{--paper:#f6f1e4;--card:#fdfaf1;--ink:#2a231a;--soft:#756a58;--line:#d9ceb6;--red:#8c2f1f;color-scheme:light dark}
@media(prefers-color-scheme:dark){:root{--paper:#191612;--card:#221e18;--ink:#e9e0cd;--soft:#a39884;--line:#3e372c;--red:#d98a6c}}
*{box-sizing:border-box}
html{scroll-behavior:smooth;-webkit-text-size-adjust:100%}
@media(prefers-reduced-motion:reduce){html{scroll-behavior:auto}}
body{margin:0;background:var(--paper);color:var(--ink);font:18px/1.6 "Iowan Old Style",Palatino,"Palatino Linotype","Book Antiqua",Georgia,"Noto Serif",serif}
.wrap{max-width:39rem;margin:0 auto;padding:2.5rem 1.1rem 5rem}
h1{font-size:2.1rem;line-height:1.15;margin:0 0 .5rem;font-weight:600;text-wrap:balance}
.lead{color:var(--soft);margin:0 0 1.4rem}
.key{border-block:1px solid var(--line);padding:.9rem 0;margin:0 0 2rem;font-size:.94rem}
.key p{margin:0 0 .45rem}.key p:last-child{margin:0}
a{color:inherit;text-decoration-color:var(--line);text-underline-offset:.18em}
a:hover{text-decoration-color:currentColor}
a:focus-visible,summary:focus-visible{outline:2px solid var(--red);outline-offset:3px}
details{margin:0 0 3rem}summary{cursor:pointer;font-weight:600;padding:.4rem 0}
nav>ul{list-style:none;margin:.6rem 0 0;padding:0}
nav>ul>li{padding:.55rem 0;border-top:1px solid var(--line)}
nav>ul>li>a{font-weight:600}nav>ul>li>span{color:var(--soft);font-size:.85rem;margin-left:.3rem}
nav ul ul{list-style:none;padding:0;margin:.25rem 0 0;font-size:.93rem;color:var(--soft)}
nav ul ul li{padding:.16rem 0}
.room>header{margin:4.5rem 0 1.6rem;border-top:3px double var(--red);padding-top:1.1rem}
.who{color:var(--red);font-size:.86rem;margin:0}
h2{font-size:1.6rem;line-height:1.2;margin:.15rem 0 .2rem;font-weight:600;text-wrap:balance}
.line{color:var(--soft);font-style:italic;margin:0}
article{background:var(--card);border:1px solid var(--line);border-radius:3px;padding:1.5rem clamp(1rem,5vw,2.1rem) 1.6rem;margin:0 0 1.6rem;scroll-margin-top:1rem}
h3{font-size:1.2rem;line-height:1.3;margin:0 0 .3rem;text-wrap:balance}
h3 .none{font-weight:400;font-style:italic;color:var(--soft)}
code{font:.72rem/1 ui-monospace,Menlo,Consolas,monospace;color:var(--soft);font-weight:400;white-space:nowrap;margin-left:.35rem}
.page p{margin:0 0 .85rem;overflow-wrap:break-word}
.page .no{text-align:center;color:var(--soft);font-size:.8rem;font-style:italic;margin:1.3rem 0 .8rem;display:flex;gap:.8rem;align-items:center}
.page .no::before,.page .no::after{content:"";flex:1;border-top:1px solid var(--line)}
.blank{color:var(--soft);font-style:italic;text-align:center}
aside{border-left:3px solid var(--line);padding:.1rem 0 .1rem 1rem;margin-top:1.4rem;color:var(--soft);font-size:.95rem}
aside span{display:block;font-size:.8rem}
.t{overflow-x:auto;margin:0 0 .85rem}
table{border-collapse:collapse;font-variant-numeric:tabular-nums;font-size:.95em}
td{padding:.12rem 1.1rem .12rem 0;vertical-align:top}td:last-child{padding-right:0}
.end{margin-top:5rem;border-top:3px double var(--red);padding-top:1.1rem}
.end h3{margin:1.7rem 0 .5rem}.end ul{padding-left:1.1rem;margin:0}.end li{margin:0 0 .5rem}
'''
doc='''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Longsong: the library</title><style>%s</style></head><body><div class="wrap">
<h1>Longsong: the library</h1>
<p class="lead">All %d books, about %s words, first draft. Sorted by room, in the order in which one is let in: guests first, the keepers last.</p>
<div class="key">
<p>◉ seen &nbsp; ◌ said &nbsp; △ inferred. The Order puts one of these in front of what it writes down.</p>
<p><em>The reader’s note</em> stands under the last page in the game. It is what the player’s character notices.</p>
<p>To flag something, quote the small label beside a title, for example <code>sta.heirs</code> page 5.</p>
</div>
<details><summary>Contents</summary><nav><ul>%s<li><a href="#end">After reading: what these texts decide</a></li></ul></nav></details>
%s
%s
</div></body></html>'''%(CSS,len(books),format(round(words,-2),','),'\n'.join(toc),'\n'.join(main),END)
io.open(OUT,'w',encoding='utf-8',newline='\n').write(doc)
print(OUT,len(doc)//1024,'KB',words,'words',len(books),'books')
