// TARGET: modular — views: the rows, and INSIDE the first two-storey house of each wealth, from the record's own interior (88p
// XMOD.interior, planned here as the page plans it): on the ground floor in the largest room, looking at the street door; upstairs in
// the largest room of the first upper storey, looking at the front wall (its windows, bays and balcony doors)
const VIEWS=xaAutoViews();
(function xmViews(){if(typeof XMOD==='undefined'||typeof KratorInteriors==='undefined')return;
 const area=P=>{let a=0;for(let i=0;i<P.length;i++){const p=P[i],q=P[(i+1)%P.length];a+=p[0]*q[1]-q[0]*p[1];}return Math.abs(a)/2;};
 const mid=P=>[P.reduce((s,p)=>s+p[0],0)/P.length,P.reduce((s,p)=>s+p[1],0)/P.length];
 const done={};
 for(const S of SITES){const m=/^xa_mod_(poor|middle|rich)$/.exec(S.key),v=(S.o&&S.o.v)|0;if(!m||done[m[1]])continue;
  const w=m[1],wi=['poor','middle','rich'].indexOf(w),H=XMOD.house({wealth:w,seed:KRAND.hash(35201,wi,v),id:'xa_mod_'+w+'#'+v});
  let inst;try{inst=KratorInteriors.sets.instantiate(H.interior,0,0,0,{register:false,prefix:'view.'});}catch(e){continue;}
  const door=H.interior.bodies[0].doors[0].at,lv=[...new Set(inst.rooms.map(R=>R.y))].sort((a,b)=>a-b);
  if(lv.length<2)continue;done[w]=true;   /* the first house of each wealth with an upper storey: six views in all */
  lv.slice(0,2).forEach((y,i)=>{const Rs=inst.rooms.filter(R=>R.y===y&&R.setBody==='house');if(!Rs.length)return;
   const R=Rs.reduce((a,b)=>area(a.poly)>=area(b.poly)?a:b),c=mid(R.poly),fz=i?c[1]+3:door[1],fx=i?c[0]:door[0];
   const dx=c[0]-fx,dz=c[1]-fz,L=Math.hypot(dx,dz)||1,back=Math.min(1.6,area(R.poly)/10);
   VIEWS['Inside '+w+(i?' upstairs':' ground')]=[S.x+c[0]+dx/L*back,y+1.6,S.z+c[1]+dz/L*back,S.x+fx,y+1.3,S.z+fz];});}})();
BUDGET.showcase={tris:3000000,calls:600};
