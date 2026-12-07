// TARGET: modular — views: the rows, and INSIDE the first two-storey house of each wealth, from the record's own interior (88p
// XMOD.interior, planned as the page's hollow walls plan it: prefix 'local.', seed 0): on the ground floor looking at the street door; upstairs looking at the front
// wall (its windows, bays and balcony doors). The eye stands on a clear spot of the largest room it can: inside the room by 0.5 m,
// off every stair's footprint (and its headroom) by 0.6 m, as far from the target as it can be, and seeing the target past every stair
const VIEWS=xaAutoViews();
(function xmViews(){if(typeof XMOD==='undefined'||typeof KratorInteriors==='undefined')return;
 const area=P=>{let a=0;for(let i=0;i<P.length;i++){const p=P[i],q=P[(i+1)%P.length];a+=p[0]*q[1]-q[0]*p[1];}return Math.abs(a)/2;};
 const inPoly=(P,x,z)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 const segD=(x,z,a,b)=>{const ux=b[0]-a[0],uz=b[1]-a[1],L2=ux*ux+uz*uz||1,t=Math.max(0,Math.min(1,((x-a[0])*ux+(z-a[1])*uz)/L2));return Math.hypot(x-a[0]-ux*t,z-a[1]-uz*t);};
 const edgeD=(P,x,z)=>{let d=1e9;for(let i=0;i<P.length;i++)d=Math.min(d,segD(x,z,P[i],P[(i+1)%P.length]));return d;};
 /* a point inside a stair's footprint grown by g (its rect: centre, along dir by run, across by w) */
 const onStair=(S,x,z,g)=>{if(!S.centre)return false;const dx=x-S.centre[0],dz=z-S.centre[1],u=dx*S.dir[0]+dz*S.dir[1],v=-dx*S.dir[1]+dz*S.dir[0];
  return Math.abs(u)<=S.run/2+g&&Math.abs(v)<=S.w/2+g;};
 const done={};
 for(const S of SITES){const m=/^xa_mod_(poor|middle|rich)$/.exec(S.key),v=(S.o&&S.o.v)|0;if(!m||done[m[1]])continue;
  const w=m[1],wi=['poor','middle','rich'].indexOf(w),H=XMOD.house({wealth:w,seed:KRAND.hash(35201,wi,v),id:'xa_mod_'+w+'#'+v});
  let inst;try{inst=KratorInteriors.sets.instantiate(H.interior,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'});}catch(e){continue;}
  const door=H.interior.bodies[0].doors[0].at,lv=[...new Set(inst.rooms.map(R=>R.y))].sort((a,b)=>a-b);
  if(lv.length<2)continue;done[w]=true;   /* the first house of each wealth with an upper storey: six views in all */
  const stairs=[].concat(...inst.buildings.map(B=>B.stairs||[]));
  lv.slice(0,2).forEach((y,i)=>{const Rs=inst.rooms.filter(R=>Math.abs(R.y-y)<1e-6&&R.setBody==='house').sort((a,b)=>area(b.poly)-area(a.poly));
   const near=stairs.filter(St=>Math.abs(St.y0-y)<1e-6||Math.abs(St.y1-y)<1e-6);
   for(const R of Rs){const P=R.poly,xs=P.map(p=>p[0]),zs=P.map(p=>p[1]),x0=Math.min(...xs),x1=Math.max(...xs),z0=Math.min(...zs),z1=Math.max(...zs);
    const tx=i?(x0+x1)/2:door[0],tz=i?z1+3:door[1];   /* the target: the street door, or the front wall (+z) upstairs */
    let best=null;
    for(let gx=x0+.5;gx<=x1-.5+1e-6;gx+=.25)for(let gz=z0+.5;gz<=z1-.5+1e-6;gz+=.25){
     if(!inPoly(P,gx,gz)||edgeD(P,gx,gz)<.5||near.some(St=>onStair(St,gx,gz,.6)))continue;
     let blocked=false;for(let t=.05;t<.95&&!blocked;t+=.05)blocked=near.some(St=>onStair(St,gx+(tx-gx)*t,gz+(tz-gz)*t,.1));
     const sc=Math.min(Math.hypot(tx-gx,tz-gz),6)-(blocked?100:0);
     if(!best||sc>best.sc)best={sc,x:gx,z:gz};}
    if(!best||best.sc<1)continue;
    VIEWS['Inside '+w+(i?' upstairs':' ground')]=[S.x+best.x,y+1.6,S.z+best.z,S.x+tx,y+1.3,S.z+tz];break;}});}})();
BUDGET.showcase={tris:3000000,calls:600};
