# what the last pictures cost: seen, and shadows drawn anew, frame by frame
import re,sys
S='/tmp/claude-0/s/204396838936/scratchpad/shots/B'
for z,s in (('readers','f_r'),('testimony','f_t'),('school','f_s')):
    seen=[];last=[];first=[];rows=[]
    for l in open(f'{S}/{s}/_log.txt',errors='replace'):
        m=re.match(r'SPLIT (\S+)\s+seen\s+(\d+)\s+shadows, frame by frame: (.*)',l)
        if not m: continue
        f=[int(q) for q in m[3].split()][:-1]      # (the last belongs to the next view)
        seen.append(int(m[2])); first.append(max(f) if f else 0); last.append(f[-1] if f else 0); rows.append((m[1],int(m[2]),max(f) if f else 0,f[-1] if f else 0,sum(1 for q in f if q)))
    if not seen: continue
    print(z,'views',len(seen),'seen mean',sum(seen)//len(seen),'least',min(seen),'most',max(seen),max(rows,key=lambda r:r[1])[0],'| shadows at rest: none in',sum(1 for q in last if q==0),'of',len(last),'; else',[(r[0],r[3]) for r in rows if r[3]],'| on arriving, mean of the most',sum(first)//len(first),'most',max(first),max(rows,key=lambda r:r[2])[0])
