// ================================================================= WATER - the water-ground contract as one check, and placement from the ground
// [G data]: no THREE, no DOM. Adds to WATER (20-core-water.js, 22-core-water-flow.js; load after them, and after ext/55 when a page has
// confluences). Opt-in by path, in the SUBFOLDER core/water/ext/ (README "Taking it into a build"). PRACTICE.md section 2, items 1 and 3.
//
// PLACEMENT FROM THE GROUND (a line is a WATER.flow record, KRELIEF.river's [{x, z, y}] or [[x, z, y], ...], run downstream; ground (x, z) -> y):
//   WATER.lipAt(line, ground, {from, to, step, drop, near})  where the ground first falls away along the line: the first s (m along it) with
//        ground(s) - ground(s + step) > drop * step (1 m in 1 m); with `near` (m) the start of the drop nearest it instead of the first.
//        That step's edge is then found to within a few mm (the last point within `edge`, .1 m, of the ground at its start).
//        -> {x, z, y (the ground there), s, i (segment), dir [dx, dz]} or null
//   WATER.toeAt(line, ground, lip, {to, step, flat, hold})  where the ground levels off below a lip (a lipAt record or an s): the first s past it
//        from which the ground falls less than `flat` (.15) m a metre for `hold` (3) m. -> the same record shape, or null
//   WATER.levelFromDownstream(line, ground, {over, end})  each level the higher of ground + over (.6) and the level below it (the last: of ground
//        + over and `end`, the water it runs into): never rising downstream, never under the ground at the centreline. -> [[x, z, y], ...]
//   WATER.fallsOf(F, {ground}) places its lips and feet by these (this fragment wraps 22's; without ground it is 22's). It also wraps
//   drawFlow and drawFall to record what the audit reads (S.keepAt, D.plungeR); their drawings are unchanged.
// THE AUDIT: WATER.audit({ground, surfaces, joins, keep, plungeR, allow, extent, tol, step, scan}) -> findings [{rule, surface, id, x, z, by, other?}]:
//   flow-rise    a flow's level rises downstream (by: m)                     flow-under   its water under the ground at the centreline (m)
//   flow-slab    its ribbon's outer edge (half width + margin) more than tol.slab (.3 m) over the ground (m over)
//   flow-pocket  the ground under its level runs on past that edge, tol.pocket (1 m) or more, out to `scan` (m past the edge)
//   flow-graze   (opt-in, o.graze: true or {tol: .12, w: 2}) the ground within tol m of the ribbon's level (over or under it) for w m or more across, from 2 m
//                inside its edge out to the margin's end: the ribbon and the bank are near coplanar there and z-fight at range (m of it). A bank must cross the
//                level, not lie along it (2026-11-03: nwlowlands' hill river, the owner's flickering ponds)
//   still-rim    a still's level over its rim's ground (m)                   still-floor  its level not over its floor anywhere (m short)
//   open-edge    an open surface's mask edge (or its bounds' edge inside o.extent) across ground under its level, no other surface owning it (m under)
//   fall-lip     a fall's lip more than tol.lip (1 m) from where the ground first drops along its direction (m; 1e9: no drop found)
//   fall-lip-y   its lip off its flow's surface there (m)                    fall-curtain its curtain under the ground (m)
//   fall-plunge  a point of its plunge disc (at .75 of the radius, and the centre) over no water (by: its distance from the centre)
//   overlap      two surfaces' water in one place, unless a confluence (ext/55, its disc's weight over .5), a keep fade (drawFlow({keep}): the
//                record's keepAt, or o.keep[name]), a join (o.joins: [[name or record, ...], ...]) or o.allow(A, B, x, z) says so (other: B's name)
//   A surface's water is where it holds the point (S.contains) and its level is over the ground. Exemptions read the whole of W.surfaces,
//   the rules run on o.surfaces (default all). Faded water (keep under .5, inside a confluence) is not checked for slabs, pockets, depth.
// WATER.auditSummary(findings) -> [{rule, surface, n, by (the worst), x, z (there)}], worst first.
(function(){const W=WATER,cl=(x,a,b)=>x<a?a:x>b?b:x;
 // ---- a line as arcs: points [x, z, y], the metres along it, a point at s, the direction there
 const lineOf=L=>{const src=L&&L.pts?L.pts:L,P=src.map(p=>Array.isArray(p)?[p[0],p[1],p[2]]:[p.x,p.z,p.y]),A=[0];
  for(let i=1;i<P.length;i++)A.push(A[i-1]+Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]));
  const W8=src.map(p=>Array.isArray(p)?null:p.w==null?null:p.w);
  const seg=s=>{let i=0;while(i+2<P.length&&A[i+1]<s)i++;return i;};
  const at=s=>{s=cl(s,0,A[A.length-1]);const i=seg(s),a=P[i],b=P[i+1]||a,L0=(A[i+1]==null?A[i]:A[i+1])-A[i],u=L0>0?(s-A[i])/L0:0,dx=b[0]-a[0],dz=b[1]-a[1],l=Math.hypot(dx,dz)||1;
   const y=a[2]==null?null:a[2]+((b[2]==null?a[2]:b[2])-a[2])*u,w=W8[i]==null?null:W8[i]+((W8[i+1]==null?W8[i]:W8[i+1])-W8[i])*u;
   return{x:a[0]+dx*u,z:a[1]+dz*u,y,w,i,u,dir:[dx/l,dz/l]};};
  return{P,A,len:A[A.length-1],at};};
 const rec=(Q,s,ground)=>{const p=Q.at(s);return{x:p.x,z:p.z,y:ground(p.x,p.z),s,i:p.i,dir:p.dir};};
 W.lipAt=(line,ground,o)=>{o=o||{};const Q=lineOf(line),st=o.step==null?1:o.step,dr=(o.drop==null?1:o.drop)*st,s0=Math.max(0,o.from==null?0:o.from),s1=Math.min(Q.len,o.to==null?Q.len:o.to);
  let best=null,prev=false;
  for(let s=s0;s+st<=s1+1e-9;s+=st){const a=Q.at(s),b=Q.at(s+st),dn=ground(a.x,a.z)-ground(b.x,b.z)>dr;
   if(dn&&!prev){if(o.near==null)return rec(Q,s,ground);if(!best||Math.abs(s-o.near)<Math.abs(best-o.near))best=s;}prev=dn;}
  if(best==null)return null;
  /* the edge inside that step: the last point whose ground is within `edge` (.1 m) of the step's start (a bisection), so a sheer face is
     found at the face, not up to a step back from it */
  const g0=(p=>ground(p.x,p.z))(Q.at(best)),ed=o.edge==null?.1:o.edge;let lo=best,hi=best+st;
  for(let k=0;k<14;k++){const m=(lo+hi)/2,p=Q.at(m);if(ground(p.x,p.z)>g0-ed)lo=m;else hi=m;}
  return rec(Q,lo,ground);};
 W.toeAt=(line,ground,lip,o)=>{o=o||{};const Q=lineOf(line),st=o.step==null?1:o.step,fl=(o.flat==null?.15:o.flat)*st,hold=o.hold==null?3:o.hold,
   s0=typeof lip==='number'?lip:lip.s,s1=Math.min(Q.len,o.to==null?Q.len:o.to);let run=0,start=null;
  for(let s=s0;s+st<=s1+1e-9;s+=st){const a=Q.at(s),b=Q.at(s+st);if(ground(a.x,a.z)-ground(b.x,b.z)<fl){if(start==null)start=s;run+=st;if(run>=hold-1e-9)return rec(Q,start,ground);}else{run=0;start=null;}}
  return null;};
 W.levelFromDownstream=(line,ground,o)=>{o=o||{};const P=lineOf(line).P,ov=o.over==null?.6:o.over,out=P.map(p=>[p[0],p[1],0]);
  for(let i=P.length-1;i>=0;i--){const b=ground(P[i][0],P[i][1])+ov,below=i===P.length-1?(o.end==null?-1e18:o.end):out[i+1][2];out[i][2]=Math.max(b,below);}
  return out;};
 // used by fallsOf({ground}): the run i..j of F's points steeper than its threshold, placed on the ground
 W.fallOnGround=(F,i,j,ground,o)=>{const Q=lineOf(F),sr=o.search==null?20:o.search,a=Q.A[i],b=Q.A[j];
  const lip=W.lipAt(F,ground,{from:a-sr,to:b+sr,near:a,step:o.lipStep,drop:o.lipDrop});if(!lip)return null;
  const toe=W.toeAt(F,ground,lip,{to:b+sr,step:o.lipStep,flat:o.flat,hold:o.hold});
  /* a vertex of the line within `snap` (.25 m) is the lip or the foot: the edge is found a few mm down the face, where the line's level is already falling */
  const sn=o.snap==null?.25:o.snap,snap=s=>{let k=-1,d=sn;for(let m=0;m<Q.A.length;m++){const e=Math.abs(Q.A[m]-s);if(e<=d){d=e;k=m;}}return k<0?s:Q.A[k];};
  const ls=snap(lip.s),fs=toe?snap(toe.s):b;return{lip:Q.at(ls),foot:Q.at(fs),lipS:ls,footS:fs};};

 // fallsOf({ground}): each lip and foot on the ground (fallOnGround) at the line's surface there; without ground, 22's own
 const fallsOf0=W.fallsOf;
 W.fallsOf=(F,o)=>{if(!o||!o.ground)return fallsOf0(F,o);const P=F.pts,out=[],steep=o.steep==null?.35:o.steep,minDrop=o.minDrop==null?3:o.minDrop;let i=0;
  while(i+1<P.length){if(P[i].slope<steep){i++;continue;}let j=i;while(j+1<P.length&&P[j].slope>=steep)j++;
   const a=P[i],b=P[j];if(a.y-b.y>=minDrop){const Gd=W.fallOnGround(F,i,j,o.ground,o);
    if(!Gd)out.push(...fallsOf0({name:F.name,pts:P.slice(i,j+1)},Object.assign({},o,{ground:null})).map(f=>Object.assign(f,{name:(F.name||'flow')+' fall '+out.length})));
    else{const l=Gd.lip,t=Gd.foot,dx=l.dir[0],dz=l.dir[1],h=(l.w==null?a.w:l.w)/2;
     out.push(Object.assign({name:(F.name||'flow')+' fall '+out.length,lip:[[l.x+dz*h,l.z-dx*h,l.y],[l.x-dz*h,l.z+dx*h,l.y]],dir:[dx,dz],speed:Math.max(.5,a.v),drop:l.y-t.y,
      foot:[t.x,t.z,t.y],run:(t.x-l.x)*dx+(t.z-l.z)*dz},o.fit?{fit:true}:{}));}}
   i=j;}return out;};
 // what the audit reads from a drawing, recorded once this fragment is loaded: a ribbon's keep function (S.keepAt; not exported) and the
 // plunge disc's radius (D.plungeR). The drawings themselves are unchanged
 if(W.drawFlow){const df0=W.drawFlow;W.drawFlow=(S,o)=>{const D=df0(S,o);if(o&&o.keep)S.keepAt=o.keep;return D;};}
 if(W.drawFall){const dl0=W.drawFall;W.drawFall=(S,o)=>{const D=dl0(S,o);if(D&&D.plunge)D.plungeR=o&&o.plungeR!=null?o.plungeR:W.plunge(S).r*2.4;return D;};}

 // ---- the audit
 const TOL={rise:.001,under:.05,slab:.3,pocket:1,rim:.05,floor:0,edge:.05,lip:1,lipY:.15,curtain:.5};
 const polyOf=S=>S.poly?S.poly.map(p=>[p[0],p[1]]):S.bounds?[[S.bounds[0],S.bounds[1]],[S.bounds[2],S.bounds[1]],[S.bounds[2],S.bounds[3]],[S.bounds[0],S.bounds[3]]]:null;
 /* B5 = TODO T22 (2026-11-23): with core/drawn on the page and a ground registered (KDRAWN.add), the audit reads the ground AS
    DRAWN (KDRAWN.h; o.ground off every source), so a ribbon over a 16 m cell that bridges an 11 m channel is measured against
    what the eye sees. o.drawn false: the ground as given. Without KDRAWN sources nothing changes */
 const drawnOver=(g,o)=>{const K=typeof KDRAWN!=='undefined'?KDRAWN:null;if(o.drawn===false||!K||!K.sources||!K.sources.length||typeof K.h!=='function')return g;
  return (x,z)=>{const y=K.h(x,z);return y!=null&&isFinite(y)?y:g(x,z);};};
 W.audit=o=>{o=o||{};if(typeof o.ground!=='function')throw new Error('WATER.audit: ground (x, z) -> y is required');const ground=drawnOver(o.ground,o);
  const GZ=o.graze?Object.assign({tol:.12,w:2},o.graze===true?{}:o.graze):null;
  const tol=Object.assign({},TOL,o.tol||{}),step=o.step==null?4:o.step,ALL=W.surfaces.filter(S=>S.kind!=='shore'),RUN=(o.surfaces||W.surfaces).filter(S=>S.kind!=='shore'),out=[];
  const named=v=>typeof v==='string'?ALL.find(S=>S.name===v):v;
  const JOIN=(o.joins||[]).map(g=>g.map(named).filter(Boolean)),CF=(W.groups||[]).filter(g=>g.kind==='confluence');
  const keepOf=S=>(o.keep&&o.keep[S.name])||S.keepAt||null,keepBlind=S=>!keepOf(S)&&S.ribbonOpt&&S.ribbonOpt.keep;
  const lvl=S=>S.kind==='open'?S.levelAt(0):S.kind==='still'?S.level:null;
  // a box round each surface's water, so a point far off it is not asked (a flow's contains walks its whole line)
  const BOX=new Map();for(const S of ALL){let b=null;
   if(S.kind==='flow'){const mw=Math.max(...S.pts.map(p=>p.w||0));b=[1e18,1e18,-1e18,-1e18];for(const p of S.pts){b[0]=Math.min(b[0],p.x-mw);b[1]=Math.min(b[1],p.z-mw);b[2]=Math.max(b[2],p.x+mw);b[3]=Math.max(b[3],p.z+mw);}}
   else if(S.kind==='still'){const P=polyOf(S);if(P)b=[Math.min(...P.map(p=>p[0])),Math.min(...P.map(p=>p[1])),Math.max(...P.map(p=>p[0])),Math.max(...P.map(p=>p[1]))];}
   else if(S.kind==='open'){b=S.bounds||(S.mask?[S.mask.x0,S.mask.z0,S.mask.x0+S.mask.cell*S.mask.nx,S.mask.z0+S.mask.cellZ*S.mask.nz]:null);}
   BOX.set(S,b);}
  const near=(S,x,z)=>{const b=BOX.get(S);return!b||(x>=b[0]&&z>=b[1]&&x<=b[2]&&z<=b[3]);};
  // S's water at (x, z): it holds the point and its level there is over the ground (g: the ground, if known)
  const wet=(S,x,z,g)=>{if(S.kind==='fall'||!near(S,x,z)||!S.contains(x,z))return false;const y=S.kind==='flow'?S.heightAt(x,z):lvl(S);return y>(g==null?ground(x,z):g);};
  const faded=(S,x,z)=>{const k=keepOf(S);if(k&&k(x,z)<.5)return true;for(const C of CF)if(C.flows.indexOf(S)>=0&&C.fadeAt(x,z)>.5)return true;return false;};
  /* inside a keep fade (under 1) the ribbon cross-fades over the other water by design: allowed, though checked for slabs and depth until under .5 */
  const fading=(S,x,z)=>{const k=keepOf(S);return!!k&&k(x,z)<1-1e-6;};
  const allowed=(A,B,x,z)=>{if(faded(A,x,z)||faded(B,x,z)||fading(A,x,z)||fading(B,x,z)||keepBlind(A)||keepBlind(B))return true;
   for(const C of CF)if(C.flows.indexOf(A)>=0&&C.flows.indexOf(B)>=0&&C.fadeAt(x,z)>0)return true;
   for(const g of JOIN)if(g.indexOf(A)>=0&&g.indexOf(B)>=0)return true;return!!(o.allow&&o.allow(A,B,x,z));};
  // another surface whose water is at (x, z): the first, or the first not allowed beside A there (strict)
  const owner=(A,x,z,g,strict)=>{for(const B of ALL)if(B!==A&&wet(B,x,z,g)&&(!strict||!allowed(A,B,x,z)))return B;return null;};
  const add=(rule,S,x,z,by,other)=>{const f={rule,surface:S.name,id:S.id,x:+x.toFixed(2),z:+z.toFixed(2),by:+(+by).toFixed(3)};if(other)f.other=other.name;out.push(f);};
  const seen=new Set(),pair=(A,B)=>{const k=Math.min(A.id,B.id)+':'+Math.max(A.id,B.id);return k;};
  const overlapAt=(A,x,z,g)=>{if(!wet(A,x,z,g))return;for(const B of ALL){if(B===A||!wet(B,x,z,g)||allowed(A,B,x,z))continue;const k=pair(A,B)+':'+Math.round(x/step)+','+Math.round(z/step);
    if(seen.has(k))continue;seen.add(k);add('overlap',A,x,z,Math.min(A.kind==='flow'?A.heightAt(x,z):lvl(A),B.kind==='flow'?B.heightAt(x,z):lvl(B))-g,B);}};

  for(const S of(o.only==='junctions'?[]:RUN)){
   if(S.kind==='flow'){const P=S.pts,mg=S.ribbonOpt&&S.ribbonOpt.margin!=null?S.ribbonOpt.margin:W.PRESETS.flow?W.PRESETS.flow.margin:1.5;
    for(let i=1;i<P.length;i++)if(P[i].y>P[i-1].y+tol.rise)add('flow-rise',S,P[i].x,P[i].z,P[i].y-P[i-1].y);
    for(let i=0;i+1<P.length;i++){const a=P[i],b=P[i+1],L=Math.hypot(b.x-a.x,b.z-a.z),n=Math.max(1,Math.ceil(L/step)),nx=L>0?-(b.z-a.z)/L:0,nz=L>0?(b.x-a.x)/L:0;
     for(let k=0;k<(i+2===P.length?n+1:n);k++){const u=k/n,x=a.x+(b.x-a.x)*u,z=a.z+(b.z-a.z)*u,y=a.y+(b.y-a.y)*u,w=a.w+(b.w-a.w)*u,g=ground(x,z);
      if(faded(S,x,z))continue;
      if(g>y+tol.under)add('flow-under',S,x,z,g-y);
      const sc=o.scan==null?Math.max(w,20):o.scan;
      for(const sd of[-1,1]){const e=w/2+mg,ex=x+nx*sd*e,ez=z+nz*sd*e,ge=ground(ex,ez),B0=owner(S,ex,ez,ge,false);
       /* a slab only where no other water lies at the edge; a pocket unless that water is allowed beside this one (a flood beside a ribbon is the fault) */
       if(!B0&&y-ge>tol.slab)add('flow-slab',S,ex,ez,y-ge);
       if(GZ){let run=0,best=0,bx=ex,bz=ez;for(let d=w/2-2;d<=w/2+mg+1e-6;d+=.5){if(d<0)continue;const px=x+nx*sd*d,pz=z+nz*sd*d,gp=ground(px,pz);
         if(Math.abs(gp-y)<GZ.tol&&!owner(S,px,pz,gp,false)){run+=.5;if(run>best){best=run;bx=px;bz=pz;}}else run=0;}
        if(best>=GZ.w)add('flow-graze',S,bx,bz,best);}
       if(ge<y-tol.under&&!(B0&&allowed(S,B0,ex,ez))){let d=0;while(d<sc){const px=ex+nx*sd*(d+1),pz=ez+nz*sd*(d+1),gp=ground(px,pz);if(gp>=y-tol.under)break;const B=owner(S,px,pz,gp,false);if(B&&allowed(S,B,px,pz))break;d+=1;}
        if(d>=tol.pocket)add('flow-pocket',S,ex,ez,d);}}
      for(const q of[-.45,-.2,0,.2,.45])overlapAt(S,x+nx*q*w,z+nz*q*w,q?ground(x+nx*q*w,z+nz*q*w):g);}}}
   else if(S.kind==='still'){const P=polyOf(S);if(!P)continue;const n=P.length,ar=P.reduce((s,p,i)=>{const q=P[(i+1)%n];return s+p[0]*q[1]-q[0]*p[1];},0),sg=ar>0?1:-1;
    const rs=o.rimStep==null?Math.min(2,Math.max(.25,Math.sqrt(Math.abs(ar)/2)/8)):o.rimStep;
    for(let i=0;i<n;i++){const a=P[i],b=P[(i+1)%n],L=Math.hypot(b[0]-a[0],b[1]-a[1]),m=Math.max(1,Math.ceil(L/rs)),ox=sg*(b[1]-a[1])/(L||1),oz=-sg*(b[0]-a[0])/(L||1);
     for(let k=0;k<m;k++){const u=k/m,x=a[0]+(b[0]-a[0])*u,z=a[1]+(b[1]-a[1])*u,g=ground(x,z);if(S.level-g<=tol.rim)continue;
      if(owner(S,x+ox*.5,z+oz*.5,null,false))continue;add('still-rim',S,x,z,S.level-g);}}
    const b=BOX.get(S),N=o.floorN==null?16:o.floorN;let lo=1e18,lx=0,lz=0;
    for(let j=0;j<N;j++)for(let i=0;i<N;i++){const x=b[0]+(b[2]-b[0])*(i+.5)/N,z=b[1]+(b[3]-b[1])*(j+.5)/N;if(!S.contains(x,z))continue;const g=ground(x,z);if(g<lo){lo=g;lx=x;lz=z;}overlapAt(S,x,z,g);}
    if(lo<1e18&&lo>=S.level-tol.floor)add('still-floor',S,lx,lz,lo-S.level);}
   else if(S.kind==='open'){const b=BOX.get(S);if(!b)continue;const lv=S.levelAt(0),h=o.edgeStep==null?(S.mask?Math.max(1,Math.min(S.mask.cell,S.mask.cellZ)/2):step):o.edgeStep;
    const nx=Math.ceil((b[2]-b[0])/h),nz=Math.ceil((b[3]-b[1])/h);let prow=null;
    const edge=(qx,qz)=>{const g=ground(qx,qz);if(g>=lv-tol.edge)return;if(owner(S,qx,qz,g,false))return;add('open-edge',S,qx,qz,lv-g);};
    for(let j=0;j<=nz;j++){const z=Math.min(b[3],b[1]+j*h),row=new Uint8Array(nx+1);
     for(let i=0;i<=nx;i++){const x=Math.min(b[2],b[0]+i*h);row[i]=S.contains(x,z)?1:0;
      if(i&&row[i]!==row[i-1]){const qx=row[i]?x-h:x;edge(qx,z);}
      if(prow&&row[i]!==prow[i]){const qz=row[i]?z-h:z;edge(x,qz);}}
     /* the bounds' own edges, where the water reaches them, only inside o.extent [x0, z0, x1, z1] (the ground the page has): a box that
        ends at the map's edge is not a cut */
     const X=o.extent,inX=(x,z)=>!!X&&x>X[0]&&z>X[1]&&x<X[2]&&z<X[3],be=(x,z)=>{if(inX(x,z))edge(x,z);};
     if(X){if(j===0||j===nz)for(let i=0;i<=nx;i++)if(row[i])be(Math.min(b[2],b[0]+i*h),j===0?b[1]-h*.5:b[3]+h*.5);
      if(row[0])be(b[0]-h*.5,z);if(row[nx])be(b[2]+h*.5,z);}prow=row;}
    for(const B of ALL)if(B.kind==='open'&&B.id>S.id&&BOX.get(B)){const c=BOX.get(B),x0=Math.max(b[0],c[0]),z0=Math.max(b[1],c[1]),x1=Math.min(b[2],c[2]),z1=Math.min(b[3],c[3]);
     for(let z=z0;z<=z1;z+=h)for(let x=x0;x<=x1;x+=h)if(S.contains(x,z)&&B.contains(x,z)){const g=ground(x,z);if(lv>g&&B.levelAt(0)>g&&!allowed(S,B,x,z))overlapAt(S,x,z,g);}}}
   else if(S.kind==='fall'){const la=S.lip[0],lb=S.lip[S.lip.length-1],mx=(la[0]+lb[0])/2,mz=(la[1]+lb[1])/2,my=(la[2]+lb[2])/2,d=S.dir,sr=o.lipSearch==null?40:o.lipSearch;
    const L=[[mx-d[0]*sr,mz-d[1]*sr],[mx+d[0]*sr,mz+d[1]*sr]],lip=W.lipAt(L,ground,{near:sr});
    if(!lip)add('fall-lip',S,mx,mz,1e9);else if(Math.abs(lip.s-sr)>tol.lip)add('fall-lip',S,mx,mz,Math.abs(lip.s-sr));
    const ux=mx-d[0]*.5,uz=mz-d[1]*.5;for(const F of ALL)if(F.kind==='flow'&&near(F,ux,uz)&&F.contains(ux,uz)){const fy=F.heightAt(ux,uz);if(Math.abs(fy-my)>tol.lipY)add('fall-lip-y',S,mx,mz,Math.abs(fy-my),F);break;}
    const NF=o.curtainN==null?24:o.curtainN;let worst=0,wx=0,wz=0;
    for(let k=1;k<=NF;k++)for(const u of[.25,.5,.75]){const p=S.curtainAt(u,k/NF),g=ground(p[0],p[2]);if(g-p[1]>worst){worst=g-p[1];wx=p[0];wz=p[2];}}
    if(worst>tol.curtain)add('fall-curtain',S,wx,wz,worst);
    if(S.plunge!==false&&W.plunge){const Pp=W.plunge(S),D=(W.drawn||[]).find(D=>D.S===S),r=o.plungeR&&o.plungeR[S.name]!=null?o.plungeR[S.name]:D&&D.plungeR!=null?D.plungeR:D&&!D.plunge?null:Pp.r*2.4;
     if(r!=null)for(let k=-1;k<8;k++){const a=k*Math.PI/4,x=Pp.x+(k<0?0:Math.cos(a)*.75*r),z=Pp.z+(k<0?0:Math.sin(a)*.75*r);if(!owner(S,x,z,null,false))add('fall-plunge',S,x,z,k<0?0:.75*r);}}}}
  if(o.junctions)W.junctionRules(o,{ground,allowed,run:o.only==='junctions'?RUN:RUN.filter(S=>S.kind==='flow'),add});
  return out;};
 W.auditJunctions=o=>W.audit(Object.assign({},o,{junctions:o&&o.junctions||true,only:'junctions'}));

 // ---- river-water junctions (2026-12-04; opt-in: WATER.audit({junctions: true or {tol...}}), or WATER.auditJunctions(o) for these rules alone).
 // From the owner's ranked trial of 50 raw junctions (20 biomes never water-tuned; 46 of 50 scored 5/10 or under): the faults that made a
 // junction read wrong, measured from the records alone. A JUNCTION is where a flow's water meets another surface's (wet: it holds the point
 // and its level is over the ground): its MOUTH (the flow's end inside it), its SOURCE (its start inside it) or a CROSSING (a run of its
 // middle inside it); and a flow end with no water but another surface's within `reach` m (a near miss).
 //   junction-gap      a flow's end stops short of water that lies within tol.reach (30 m), no fall drawn there (by: the gap, m; other)
 //   junction-step     at the meeting line the flow's level is off the other water's by more than tol.step (1 m), no fall within
 //                     tol.fallNear (10 m) + the flow's width (by: |the step|, m); and at a near miss, an end that stops over the water
 //                     (a mouth above its level, a source below it) by more than tol.step: a drop with no fall
 //   junction-overrun  the flow's ribbon runs on inside the other water, outside a keep fade, confluence or join, for more than
 //                     max(tol.overrunMin 4 m, tol.overrun (4) x the wider ribbon) (by: m of it)
 //   (tolerances from the trial's 50 pages, 2026-12-04: steps under 1 m and overruns under 4 widths were not seen as faults)
 //   junction-shore    the other water's edge (a still or open surface) round the mouth is stepped: WATER.shoreSteps out to
 //                     max(2 widths, tol.shoreR 30 m), window tol.shoreWindow (8 m); its largest step over tol.shore (.3 m; by: that, m).
 //                     On the trial's pages: 12 of 14 stepped shores caught, 3 false of 15 (every lake drawn from a mask of 4-10 m cells
 //                     read stepped). o.junctions.shore: false leaves it out. (WATER.edgeRoughness, one parabola over the edge, is kept
 //                     as a measure, not a rule: it scored small round pools over stepped shores.)
 //   junction-mask     the cause behind most stepped shores, read from the record alone: a flow meets an open surface drawn from a
 //                     mask whose cells are tol.maskCell (4 m) or coarser (by: the cell, m). Remake the mask finer (2 m or under)
 //                     round the mouth. On the trial: 11 of 14 stepped shores were at such masks, 2 of 15 smooth ones
 // o.junctions.filter(S): which surfaces take part (a page passes the ones it draws: a hidden flood is no junction). o.junctions.step: the
 // sampling along a flow (2 m). WATER.junctions(o) -> the junction records themselves [{flow, other, kind, at, s, x, z, y, w, dir, level,
 // inside, gap?}] (flow and other are the surfaces), for a tool that frames or lists them.
 const JTOL={reach:30,step:1,overrun:4,overrunMin:4,shore:.3,shoreWindow:8,shoreR:30,maskCell:4,fallNear:10};
 const jLevel=(S,x,z)=>S.kind==='flow'?S.heightAt(x,z):S.kind==='open'?S.levelAt(0):S.level;
 const jBox=S=>{if(S._jbox)return S._jbox;let b=null;
  if(S.kind==='flow'){const mw=Math.max(...S.pts.map(p=>p.w||0));b=[1e18,1e18,-1e18,-1e18];for(const p of S.pts){b[0]=Math.min(b[0],p.x-mw);b[1]=Math.min(b[1],p.z-mw);b[2]=Math.max(b[2],p.x+mw);b[3]=Math.max(b[3],p.z+mw);}}
  else if(S.kind==='still'){const P=polyOf(S);if(P)b=[Math.min(...P.map(p=>p[0])),Math.min(...P.map(p=>p[1])),Math.max(...P.map(p=>p[0])),Math.max(...P.map(p=>p[1]))];}
  else if(S.kind==='open')b=S.bounds||(S.mask?[S.mask.x0,S.mask.z0,S.mask.x0+S.mask.cell*S.mask.nx,S.mask.z0+S.mask.cellZ*S.mask.nz]:null);
  Object.defineProperty(S,'_jbox',{value:b,enumerable:false,writable:true,configurable:true});return b;};
 const jWet=(S,x,z,ground)=>{const b=jBox(S);if(b&&(x<b[0]||z<b[1]||x>b[2]||z>b[3]))return false;if(!S.contains(x,z))return false;return!ground||jLevel(S,x,z)>ground(x,z);};
 W.junctions=o=>{o=o||{};const J=o.junctions&&typeof o.junctions==='object'?o.junctions:{},ground=o.ground||null,tol=Object.assign({},JTOL,J.tol||{}),ds=J.step||2,
   keep=J.filter||(()=>true),ALL=W.surfaces.filter(S=>(S.kind==='flow'||S.kind==='still'||S.kind==='open')&&keep(S)),flows=ALL.filter(S=>S.kind==='flow'&&S.pts.length>1),out=[];
  const wet=(S,x,z)=>jWet(S,x,z,ground);
  for(const F of flows){const Q=lineOf(F),n=Math.max(1,Math.ceil(Q.len/ds)),sam=[];
   for(let k=0;k<=n;k++){const s=Q.len*k/n,p=Q.at(s);sam.push({s,x:p.x,z:p.z,y:p.y,w:p.w==null?4:p.w,dir:p.dir});}
   const ends={start:false,end:false};
   for(const B of ALL){if(B===F)continue;let i=0;
    while(i<sam.length){if(!wet(B,sam[i].x,sam[i].z)){i++;continue;}let j=i;while(j+1<sam.length&&wet(B,sam[j+1].x,sam[j+1].z))j++;
     /* the meeting line: bisect between the last dry sample and the first wet one (or the reverse at a source) */
     const edgeS=(sa,sb)=>{let lo=sa,hi=sb;const inA=wet(B,Q.at(sa).x,Q.at(sa).z);for(let k=0;k<12;k++){const m=(lo+hi)/2,p=Q.at(m);if(wet(B,p.x,p.z)===inA)lo=m;else hi=m;}return(lo+hi)/2;};
     const at=i===0&&j===sam.length-1?'inside':j===sam.length-1?'mouth':i===0?'source':'crossing';
     const s=at==='mouth'||at==='crossing'?edgeS(sam[i-1].s,sam[i].s):at==='source'?edgeS(sam[j+1].s,sam[j].s):0;
     const p=Q.at(s),w=p.w==null?4:p.w,inS=at==='source'?Math.max(0,s-ds*.5):Math.min(Q.len,s+Math.min(ds*.5,Math.max(.5,w/4)));const pi=Q.at(at==='inside'?0:inS);
     out.push({flow:F,other:B,kind:B.kind,at,s,x:p.x,z:p.z,y:p.y,w,dir:p.dir,level:jLevel(B,pi.x,pi.z),i0:i,i1:j,
      inside:at==='mouth'?Q.len-s:at==='source'?s:at==='crossing'?edgeS(sam[j].s,sam[j+1].s)-s:Q.len});
     if(i===0)ends.start=true;if(j===sam.length-1)ends.end=true;i=j+1;}}
   const mine=out.filter(j=>j.flow===F);
   for(const e of['start','end']){if(ends[e])continue;const q=e==='start'?sam[0]:sam[sam.length-1];let hit=null;
    /* an end past water the flow already crosses is an overrun, not a near miss */
    if(mine.some(j=>Math.hypot(j.x-q.x,j.z-q.z)<=tol.reach+j.w))continue;
    for(let r=1;r<=tol.reach&&!hit;r+=1)for(let a=0;a<24&&!hit;a++){const x=q.x+Math.cos(a/24*TAU0)*r,z=q.z+Math.sin(a/24*TAU0)*r;for(const B of ALL)if(B!==F&&wet(B,x,z)){hit={B,r,x,z};break;}}
    if(hit)out.push({flow:F,other:hit.B,kind:hit.B.kind,at:e==='start'?'source':'mouth',near:true,gap:hit.r,s:e==='start'?0:Q.len,x:q.x,z:q.z,y:q.y,w:q.w,dir:q.dir,level:jLevel(hit.B,hit.x,hit.z),inside:0});}}
  /* a tributary's mouth in its river is also a short crossing of the river through the tributary's end: keep the mouth */
  return out.filter(j=>!(j.at==='crossing'&&j.kind==='flow'&&out.some(k=>k!==j&&k.flow===j.other&&k.other===j.flow&&k.at!=='crossing'&&Math.hypot(k.x-j.x,k.z-j.z)<Math.max(25,k.w*2))));};
 const TAU0=Math.PI*2;
 /* the stepped or faceted edge of B round (cx, cz): its exact crossings of a grid's edges (bisection) within R (2 widths, 12 m at least).
    F's ribbon (and 1 m past it) is left out: the notch it makes is the mouth */
 W.edgeRoughness=(B,F,cx,cz,w,ground,o)=>{o=o||{};const R=o.R||Math.max(2*w,12),h=Math.min(1.5,Math.max(.25,w/6)),n=Math.ceil(2*R/h),x0=cx-R,z0=cz-R,wet=(x,z)=>jWet(B,x,z,ground);
  const inF=(x,z)=>{if(!F)return false;const q=F.nearest(x,z);return!!q&&q.d<=(q.a.w+(q.b.w-q.a.w)*q.u)/2+1;};
  const G=new Uint8Array((n+1)*(n+1)),X=new Uint8Array((n+1)*(n+1));
  for(let j=0;j<=n;j++)for(let i=0;i<=n;i++){const x=x0+i*h,z=z0+j*h;G[j*(n+1)+i]=wet(x,z)?1:0;X[j*(n+1)+i]=inF(x,z)?1:0;}
  const P=[],bis=(ax,az,bx,bz,va)=>{let lo=0,hi=1;for(let k=0;k<10;k++){const m=(lo+hi)/2;if((wet(ax+(bx-ax)*m,az+(bz-az)*m)?1:0)===va)lo=m;else hi=m;}const m=(lo+hi)/2;return[ax+(bx-ax)*m,az+(bz-az)*m];};
  for(let j=0;j<=n;j++)for(let i=0;i<=n;i++){const k=j*(n+1)+i,x=x0+i*h,z=z0+j*h;if(Math.hypot(x-cx,z-cz)>R)continue;
   if(i<n&&G[k]!==G[k+1]&&!X[k]&&!X[k+1])P.push(bis(x,z,x+h,z,G[k]));
   if(j<n&&G[k]!==G[k+n+1]&&!X[k]&&!X[k+n+1])P.push(bis(x,z,x,z+h,G[k]));}
  if(P.length<8)return null;
  /* one parabola through the whole edge near the mouth, in the edge's own frame: a shore smooth at the ribbon's scale fits it to a few cm,
     a staircase of cells or a polygon's corner does not. -> the RMS residual (m) */
  let mx=0,mz=0;for(const q of P){mx+=q[0];mz+=q[1];}mx/=P.length;mz/=P.length;let sxx=0,sxz=0,szz=0;for(const q of P){const a=q[0]-mx,b=q[1]-mz;sxx+=a*a;sxz+=a*b;szz+=b*b;}
  const th=.5*Math.atan2(2*sxz,sxx-szz),tx=Math.cos(th),tz=Math.sin(th);
  const S=[0,0,0,0,0],T=[0,0,0];for(const q of P){const a=q[0]-mx,b=q[1]-mz,u=a*tx+b*tz,v=-a*tz+b*tx;let up=1;for(let e=0;e<5;e++){S[e]+=up;if(e<3)T[e]+=v*up;up*=u;}}
  const M=[[S[0],S[1],S[2]],[S[1],S[2],S[3]],[S[2],S[3],S[4]]],det=m=>m[0][0]*(m[1][1]*m[2][2]-m[1][2]*m[2][1])-m[0][1]*(m[1][0]*m[2][2]-m[1][2]*m[2][0])+m[0][2]*(m[1][0]*m[2][1]-m[1][1]*m[2][0]),D=det(M);
  if(Math.abs(D)<1e-9)return null;const c=[0,1,2].map(e=>det(M.map((row,ri)=>row.map((v,ci)=>ci===e?T[ri]:v)))/D);
  let ss=0;for(const q of P){const a=q[0]-mx,b=q[1]-mz,u=a*tx+b*tz,v=-a*tz+b*tx,d=v-(c[0]+c[1]*u+c[2]*u*u);ss+=d*d;}return Math.sqrt(ss/P.length);};
 /* the steps in B's edge round (cx, cz), in metres: the edge traced as ordered lines (marching squares on a grid of h, its crossings found by
    bisection, F's ribbon and 1 m past it left out), resampled every h, and each point set against a local quadratic along the line over
    o.window m (Savitzky-Golay: a curve's bend fits it, so a small round pool reads smooth; a staircase of cells, or a polygon's corner,
    does not). -> {rms, p90, max (m), n (points measured), len (m of edge)}, or null with under 8 points. o.R (2 widths, 16 m at least),
    o.h (w/8, .2 to 1 m), o.window (8 m) */
 W.shoreSteps=(B,F,cx,cz,w,ground,o)=>{o=o||{};const R=o.R||Math.max(2*w,16),h=o.h||Math.min(1,Math.max(.2,w/8)),win=o.window||8,n=Math.ceil(2*R/h),N=n+1,x0=cx-R,z0=cz-R,
   wet=(x,z)=>jWet(B,x,z,ground),inF=(x,z)=>{if(!F)return false;const q=F.nearest(x,z);return!!q&&q.d<=(q.a.w+(q.b.w-q.a.w)*q.u)/2+1;};
  const G=new Uint8Array(N*N),X=new Uint8Array(N*N);
  for(let j=0;j<N;j++)for(let i=0;i<N;i++){const x=x0+i*h,z=z0+j*h;G[j*N+i]=wet(x,z)?1:0;X[j*N+i]=inF(x,z)?1:0;}
  /* an edge's crossing: edge id 2k (k to k+1, along x) or 2k+1 (k to k+N, along z) */
  const PT=new Map(),pt=id=>{let p=PT.get(id);if(p)return p;const k=id>>1,i=k%N,j=(k-i)/N,ax=x0+i*h,az=z0+j*h,bx=id&1?ax:ax+h,bz=id&1?az+h:az,va=G[k];
   let lo=0,hi=1;for(let e=0;e<12;e++){const m=(lo+hi)/2;if((wet(ax+(bx-ax)*m,az+(bz-az)*m)?1:0)===va)lo=m;else hi=m;}const m=(lo+hi)/2;p=[ax+(bx-ax)*m,az+(bz-az)*m];PT.set(id,p);return p;};
  const ADJ=new Map(),link=(a,b)=>{(ADJ.get(a)||ADJ.set(a,[]).get(a)).push(b);(ADJ.get(b)||ADJ.set(b,[]).get(b)).push(a);};
  for(let j=0;j<n;j++)for(let i=0;i<n;i++){const k=j*N+i,c=[k,k+1,k+N+1,k+N];if(c.some(q=>X[q])||Math.hypot(x0+(i+.5)*h-cx,z0+(j+.5)*h-cz)>R)continue;
   const E=[2*k,2*(k+1)+1,2*(k+N),2*k+1],cut=[G[c[0]]!==G[c[1]],G[c[1]]!==G[c[2]],G[c[3]]!==G[c[2]],G[c[0]]!==G[c[3]]],on=[0,1,2,3].filter(e=>cut[e]);
   if(on.length===2)link(E[on[0]],E[on[1]]);else if(on.length===4){link(E[0],E[1]);link(E[2],E[3]);}}
  /* chains: open ones from their ends first, then loops */
  const seen=new Set(),chains=[],walk=s=>{const C=[s];seen.add(s);let cur=s;for(;;){const nx=(ADJ.get(cur)||[]).find(q=>!seen.has(q));if(nx==null)break;seen.add(nx);C.push(nx);cur=nx;}return C.map(pt);};
  for(const [id,a] of ADJ)if(a.length===1&&!seen.has(id))chains.push(walk(id));
  for(const id of ADJ.keys())if(!seen.has(id))chains.push(walk(id));
  const res=[];let len=0;const m=Math.max(2,Math.round(win/2/h));
  for(const C of chains){
   /* resample every h along the chain */
   const P=[C[0]];let carry=0;for(let i=1;i<C.length;i++){const a=C[i-1],b=C[i],L=Math.hypot(b[0]-a[0],b[1]-a[1]);len+=L;let t=h-carry;
    while(t<=L){P.push([a[0]+(b[0]-a[0])*t/L,a[1]+(b[1]-a[1])*t/L]);t+=h;}carry=L-(t-h);}
   if(P.length<2*m+1)continue;
   /* symmetric window: the quadratic's value at the centre is (S4 T0 - S2 T2) / (S0 S4 - S2^2) */
   let S0=2*m+1,S2=0,S4=0;for(let k=-m;k<=m;k++){S2+=k*k;S4+=k*k*k*k;}const D=S0*S4-S2*S2;
   for(let i=m;i<P.length-m;i++){let tx0=0,tx2=0,tz0=0,tz2=0;for(let k=-m;k<=m;k++){const p=P[i+k];tx0+=p[0];tx2+=k*k*p[0];tz0+=p[1];tz2+=k*k*p[1];}
    const fx=(S4*tx0-S2*tx2)/D,fz=(S4*tz0-S2*tz2)/D;res.push(Math.hypot(P[i][0]-fx,P[i][1]-fz));}}
  if(res.length<8)return null;const srt=res.slice().sort((a,b)=>a-b);
  return{rms:Math.sqrt(res.reduce((s,v)=>s+v*v,0)/res.length),p90:srt[Math.floor(.9*(srt.length-1))],max:srt[srt.length-1],n:res.length,len};};
 W.junctionRules=(o,C)=>{const J=o.junctions&&typeof o.junctions==='object'?o.junctions:{},tol=Object.assign({},JTOL,J.tol||{}),ground=C.ground,run=new Set(C.run);
  const L=W.junctions(Object.assign({},o,{ground,junctions:J})).filter(j=>run.has(j.flow)||run.has(j.other));
  const falls=W.surfaces.filter(S=>S.kind==='fall').map(S=>{const a=S.lip[0],b=S.lip[S.lip.length-1],pts=[[(a[0]+b[0])/2,(a[1]+b[1])/2]];if(W.plunge){const P=W.plunge(S);pts.push([P.x,P.z]);}if(S.foot)pts.push([S.foot[0],S.foot[1]]);return pts;});
  const fallNear=(x,z,w)=>falls.some(P=>P.some(p=>Math.hypot(p[0]-x,p[1]-z)<=tol.fallNear+w));
  for(const j of L){const F=j.flow,B=j.other,add=(rule,by)=>C.add(rule,F,j.x,j.z,by,B);
   if(j.near){if(fallNear(j.x,j.z,j.w))continue;add('junction-gap',j.gap);
    /* an end over the water it stops short of (a mouth above its level, a source below it): a drop with no fall either */
    const d=j.at==='mouth'?j.y-j.level:j.level-j.y;if(d>tol.step)add('junction-step',d);continue;}
   if(j.at!=='inside'&&Math.abs(j.y-j.level)>tol.step&&!fallNear(j.x,j.z,j.w))add('junction-step',Math.abs(j.y-j.level));
   /* the ribbon's run inside B, its allowed part left out (a keep fade, a confluence, a join) */
   const Q=lineOf(F),s0=j.at==='source'||j.at==='inside'?0:j.s,s1=j.at==='source'?j.s:j.at==='crossing'?j.s+j.inside:Q.len;let len=0;
   for(let s=s0;s<s1;s+=1){const p=Q.at(Math.min(s1,s+.5));if(!C.allowed(F,B,p.x,p.z))len+=Math.min(1,s1-s);}
   const bw=B.kind==='flow'?Math.max(...B.pts.map(p=>p.w||0)):0,lim=Math.max(tol.overrunMin,tol.overrun*Math.max(j.w,bw/2+j.w/2));
   if(len>lim)add('junction-overrun',len);
   if(B.kind==='open'&&B.mask){const c=Math.max(B.mask.cell,B.mask.cellZ==null?B.mask.cell:B.mask.cellZ);if(c>=tol.maskCell)add('junction-mask',c);}
   if(J.shore!==false&&(B.kind==='still'||B.kind==='open')){const r=W.shoreSteps(B,F,j.x,j.z,j.w,ground,{window:tol.shoreWindow,R:Math.max(2*j.w,tol.shoreR)});
    if(r&&r.max>tol.shore)add('junction-shore',r.max);}}};
 W.auditSummary=F=>{const M=new Map();for(const f of F){const k=f.rule+'|'+f.surface;let m=M.get(k);if(!m){m={rule:f.rule,surface:f.surface,n:0,by:-1e18,x:0,z:0};M.set(k,m);}m.n++;if(f.by>m.by){m.by=f.by;m.x=f.x;m.z=f.z;}}
  return[...M.values()].sort((a,b)=>b.by-a.by);};
})();
