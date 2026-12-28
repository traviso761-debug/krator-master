// prefix: fg
// ================================================================= A BAND'S FELL-FIRE DRAWN (PLAN-FELLBANDS.md FB2: TG.fg.fellFire)
// core/camp/fellgang/53-camp-fellband.js builds a band's fell-fire as KCAMP.outlawHQ's record (slots, each with its fill and
// where it lies, `at`, in metres round the yard's centre); this turns that record into Fellgang pieces and draws them:
//   TG.fg.fellFireRecords(R, o) -> [{id, key, x, z, ry, v, slot}]: every slot's piece at its place, facing the fire; the beds as
//     huts (six sleep in each) round their slot, the mounts as pens (twenty a pen); the lookouts on the rim (o.rim: metres), the
//     token's post by the gate; records pushed apart until none overlaps (by their boxes' half diagonals, deterministic)
//   TG.fg.fellFire(R, o) -> TG.fg.draw's output for those records (o: scene, ground, x, z, rim, label, seed, v (the token's v))
//   TG.fg.fellFireCheck(recs) -> {ok, overlaps, missing}: no two records overlap; every required slot drawn
TG.fg.fellFireRecords=function(R,o){o=o||{};const X=o.x||0,Z=o.z||0,out=[],tv=o.v|0;
 const rad=k=>{const B=TG.fg.BOX[k]||(DEFS[k]&&DEFS[k])||{w:6,d:6};return Math.hypot(B.w,B.d)/2;};
 const face=(x,z)=>Math.atan2(X-x,Z-z);
 /* a key with no TG.fg.BOX entry (the Wildcat round room) carries its def's box, so TG.fg.draw seats it on its corners */
 const dimsOf=k=>TG.fg.BOX[k]?{}:DEFS[k]?{w:DEFS[k].w,d:DEFS[k].d,h:DEFS[k].h}:{};
 const add=(slot,key,x,z,extra)=>{out.push(Object.assign({id:R.id+':'+slot.kind+':'+out.length,key,x,z,ry:face(x,z),slot:slot.kind,r:rad(key)},dimsOf(key),extra||{}));};
 for(const s of R.slots){if(!s.at)continue;const key=s.fill.key||s.fill.house,x=X+s.at.x,z=Z+s.at.z;
  if(s.kind==='beds'){const n=Math.max(1,Math.ceil(s.need.beds/6)),step=8.2,cols=Math.ceil(Math.sqrt(n));
   for(let i=0;i<n;i++){const cx=(i%cols-(cols-1)/2)*step,cz=(Math.floor(i/cols)-(Math.ceil(n/cols)-1)/2)*step;add(s,i%4===3?'fg-mod-small':key,x+cx,z+cz,{v:i});}continue;}
  if(s.kind==='mounts'){const n=Math.max(1,Math.ceil(s.need.mounts/20));for(let i=0;i<n;i++)add(s,key,x+(i-(n-1)/2)*15,z);continue;}
  if(s.kind==='lookouts'){const n=s.need.n||2;for(let i=0;i<n;i++)add(s,key,X,Z);continue;}
  add(s,key,x,z,s.kind==='tribute'?{v:tv}:null);}
 /* push apart: the fire stays, the rest move off each other (and off the fire) */
 const fixed=r=>r.slot==='fgb_fire';
 const yard=out.filter(r=>r.slot!=='lookouts'&&r.slot!=='gate'&&r.slot!=='tribute');
 for(let it=0;it<120;it++){let moved=false;
  for(let i=0;i<yard.length;i++)for(let j=i+1;j<yard.length;j++){const a=yard[i],b=yard[j],dx=b.x-a.x,dz=b.z-a.z,d=Math.hypot(dx,dz),need=a.r+b.r+1.2;
   if(d>=need)continue;moved=true;const push=need-d,fa=fixed(a)?0:fixed(b)?1:.5,fb=1-fa,ux=d>1e-6?dx/d:Math.cos(i+j),uz=d>1e-6?dz/d:Math.sin(i+j);
   a.x-=ux*push*fa;a.z-=uz*push*fa;b.x+=ux*push*fb;b.z+=uz*push*fb;}
  if(!moved)break;}
 /* the floor's edge: past the farthest yard piece; the gate in the notch on it, the token's post outside the gate, the
    lookouts on the rim (o.rimRise metres up the bowl's side) toward the road (o.lookDir, radians; default east) */
 const floorR=Math.max(...yard.map(r=>Math.hypot(r.x-X,r.z-Z)+r.r))+10;out.floorR=floorR;
 const g=out.find(r=>r.slot==='gate'),t=out.find(r=>r.slot==='tribute');
 if(g){const dx=g.x-X,dz=g.z-Z,L=Math.hypot(dx,dz)||1,ga=Math.atan2(dz,dx);g.x=X+dx/L*floorR;g.z=Z+dz/L*floorR;g.ry=Math.atan2(X-g.x,Z-g.z)+PI;out.gateAngle=ga;
  if(t){t.x=X+Math.cos(ga)*(floorR+9)-Math.sin(ga)*4;t.z=Z+Math.sin(ga)*(floorR+9)+Math.cos(ga)*4;t.ry=Math.atan2(t.x-X,t.z-Z);}}
 const look=out.filter(r=>r.slot==='lookouts'),la=o.lookDir==null?0:o.lookDir,rr0=floorR+(o.rimOut==null?34:o.rimOut);
 look.forEach((r,i)=>{const a=la+(i-(look.length-1)/2)*.5;r.x=X+Math.cos(a)*rr0;r.z=Z+Math.sin(a)*rr0;r.ry=Math.atan2(Math.cos(a),Math.sin(a));});
 const keep=r=>r.slot==='lookouts'||r.slot==='gate'||r.slot==='tribute';
 out.forEach(r=>{if(!keep(r))r.ry=face(r.x,r.z);r.x=+r.x.toFixed(2);r.z=+r.z.toFixed(2);r.ry=+r.ry.toFixed(3);});
 return out;};
TG.fg.fellFireCheck=function(recs,R){let ov=0;const bad=[];
 for(let i=0;i<recs.length;i++)for(let j=i+1;j<recs.length;j++){const a=recs[i],b=recs[j],d=Math.hypot(a.x-b.x,a.z-b.z);if(d<a.r+b.r+.5){ov++;if(bad.length<4)bad.push(a.key+'/'+b.key+' '+d.toFixed(1)+' m');}}
 const kinds=new Set(recs.map(r=>r.slot)),missing=(R?R.slots.filter(s=>s.required&&!kinds.has(s.kind)).map(s=>s.kind):[]);
 return {ok:ov===0&&!missing.length,overlaps:ov,bad,missing};};
TG.fg.fellFire=function(R,o){o=o||{};const recs=TG.fg.fellFireRecords(R,o);
 const out=TG.fg.draw({id:R.id,records:recs},{scene:o.scene,ground:o.ground||terrainH,seed:o.seed==null?8520:o.seed,character:'stony',label:o.label||('The fell-fire '+R.id)});
 out.records=recs;out.check=TG.fg.fellFireCheck(recs,R);return out;};
