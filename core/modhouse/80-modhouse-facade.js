/* ================================================================= CORE: shared facade helpers (KMODHOUSE.facade; PROPOSALS.md P10)
   [G data], opt-in, for new kits: no existing kit is migrated (each kept its own; a kit that wants these changes its digest on
   purpose and checks it). Culture-neutral rules that Xanadu wrote first and Qiblai, Yuni and Talia wrote again. Slots are named
   '<face>.<storey>.<bay>' (F.1.2: the front, storey 1, bay 2), as every facade grammar on the engine names them.

     KMODHOUSE.facade.rhythm(seed, bays, kind)     ['A' | 'B' ...] one letter a bay; kind:
       'even' every bay A; 'ABA' mirror-symmetric, B at the middle (one bay when bays is odd, two when even); 'AABB' pairs;
       'ABAB' alternating; 'feature' one B at a seeded bay; an array [[kind, w]...] picks one order-free by seed
     KMODHOUSE.facade.family(seed, storey, menu)   one window family for a whole storey: menu [[family, w]], keyed by storey
     KMODHOUSE.facade.fill(seed, face, storey, bays, o)   {slot: part} for one storey: its rhythm, its family, and per letter
       the family's parts (o.families {family: {A: [[part, w]], B: [[part, w]]}}, o.family the storey's menu, o.rhythm the kind,
       o.door (bay index for a ground door part o.doorPart), each slot's pick keyed by the slot id
     KMODHOUSE.facade.bands(storeys, o)            [{storey, y, kind: 'plinth' | 'string' | 'cornice'}]: a plinth under the
       ground, a string course between storeys (o.every: 1), a cornice on top; storeys [{y, h}]
     KMODHOUSE.facade.clearance(H, PARTS, o)       the projection rules as a rule function's list: two projecting bays side by
       side (o.gap: 1 bay), a part projecting over the street on the ground storey (o.groundProj: 0.4 m), a projection under
       another's span ('span': 2 storeys); [] when clear. Use it as spec.rules['projection clearance'] = H => facade.clearance(H, PARTS) */
(function(){
 'use strict';
 const nz=(x,d)=>x==null?d:x;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const K=()=>typeof KRAND!=='undefined'?KRAND:globalThis.KRAND;
 function rhythm(seed,bays,kind){if(Array.isArray(kind))kind=KMH.pickW(seed,'rhythm',kind);const out=[];
  for(let b=0;b<bays;b++){let L='A';
   if(kind==='ABA'){const m=(bays-1)/2;L=Math.abs(b-m)<.6?'B':'A';}
   else if(kind==='AABB')L=Math.floor(b/2)%2?'B':'A';
   else if(kind==='ABAB')L=b%2?'B':'A';
   else if(kind==='feature')L=b===Math.floor(KMH.u(seed,'feature',bays)*bays)?'B':'A';
   out.push(L);}
  return out;}
 function family(seed,storey,menu){return KMH.pickW(K().child(seed>>>0,'family.'+storey),'pick',menu);}
 function fill(seed,face,storey,bays,o){const r=rhythm(K().child(seed>>>0,'rhythm.'+face+'.'+storey),bays,o.rhythm||'even'),
   fam=family(seed,storey,o.family),F=o.families[fam],out={};
  for(let b=0;b<bays;b++){const id=face+'.'+storey+'.'+b;
   if(storey===0&&o.door!=null&&b===o.door&&o.doorPart){out[id]=o.doorPart;continue;}
   const L=F[r[b]]||F.A;out[id]=KMH.pickW(K().child(seed>>>0,id),'part',L);}
  return out;}
 function bands(st,o){o=o||{};const every=nz(o.every,1),out=[{storey:0,y:st[0].y,kind:'plinth'}];
  for(let i=1;i<st.length;i++)if(i%every===0)out.push({storey:i,y:st[i].y,kind:'string'});
  const t=st[st.length-1];out.push({storey:st.length-1,y:KMH.r3(t.y+t.h),kind:'cornice'});return out;}
 function parse(s){const m=/^([A-Za-z]+)\.(\d+)\.(\d+)$/.exec(s);return m?{face:m[1],st:+m[2],b:+m[3]}:null;}
 function clearance(H,PARTS,o){o=o||{};const gap=o.gap==null?1:o.gap,gp=o.groundProj==null?.4:o.groundProj,bad=[],proj={};
  for(const s of Object.keys(H.slots).sort()){const q=parse(s),P=PARTS[H.slots[s]];if(!q||!P)continue;
   if((nz(P.proj,0))>gp&&q.st===0)bad.push(s+': '+H.slots[s]+' projects '+P.proj+' m over the street from the ground');
   if(P.bay||(nz(P.proj,0))>gp)(proj[q.face+'.'+q.st]=proj[q.face+'.'+q.st]||[]).push([q.b,s,P]);}
  for(const k of Object.keys(proj).sort()){const L=proj[k].sort((a,b)=>a[0]-b[0]);
   for(let i=1;i<L.length;i++)if(L[i][0]-L[i-1][0]<=gap)bad.push(L[i][1]+': projects beside '+L[i-1][1]);}
  /* a span over storeys: nothing projecting in the storeys it covers above */
  for(const k of Object.keys(proj))for(const[b,s,P]of proj[k]){const n=P.span==='storey'?1:typeof P.span==='number'?P.span:1;if(n<2)continue;
   const q=parse(s);for(let d=1;d<n;d++){const up=proj[q.face+'.'+(q.st+d)];if(up&&up.some(e=>e[0]===b))bad.push(q.face+'.'+(q.st+d)+'.'+b+': under the span of '+s);}}
  return bad;}
 KMH.facade={rhythm,family,fill,bands,clearance};
 if(typeof module!=='undefined')module.exports=KMH;
})();
