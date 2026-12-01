// ================================================================= GUARI: the roads out and the hamlets (records; draws nothing)
// [G data] Stage G6c (settlements/guari/PLAN.md section 4): the capital's four roads out to the towns of the Four Benches'
// country, routed on the land by core/world's ROADS (42-world-roads.js: least cost at a held grade, two passes), and its hamlets
// laid by core/hamlet (KHAMLET.village, the Guari's row core/hamlet/ext/21-hamlet-guari.js) beside the roads. Run in node by
// gu-load.js (which gives ROADS its WORLD: the baked ground's three rings and the lagunas) and baked into guari-laid.json.
//
// THE ROADS   from each road's end at the town's edge (GU_TOWN's roads) toward its town, in the seat's frame (kits/guari/PLAN.md
//             section 7, the scale model's 2 km a pixel): south to Qoripata (16 km, inside the bake: the road reaches it),
//             north to Kallpamarca, east to Chakipunku, west and north to Tiguantin Viejo (100-170 km: their roads end where
//             the bake does, 36 km out, on the line to their town). Each a carriageway 6 m wide at 10 % (a llama road)
// THE HAMLETS four, beside the roads (kits/guari/PLAN.md section 7: herding, chuño, wool): a herders' hamlet at the first
//             bofedal within 450 m of the north, west and east roads, 2-12 km out, hamlets 1.5 km apart (the llamas' pasture), and a chuño
//             hamlet on dry flat ground beside the south road toward Qoripata; each joined to its road
//
// GU_COUNTRY.make({ground, wet, roads (GU_TOWN's road ends), lakes}) -> {roads, hamlets, census}; every record keyed 'gu.*'.
var GU_COUNTRY=(function(){
 const hypot=Math.hypot;
 /* the towns, in the seat's frame (px - 1095,911, x 2000 m) */
 const TOWNS={'Qoripata':[4000,16000],'Kallpamarca':[4000,-158000],'Chakipunku':[150000,-88000],'Tiguantin Viejo':[-4000,-102000]};
 const EDGE=36000,QR=320;   /* the bake's edge the far roads end at; Qoripata's ground (its own streets, later) */
 const KIND={hw:3,grade:.10};
 const FOCI={'gu.road.north':'ranch','gu.road.west':'ranch','gu.road.east':'ranch','gu.road.south':'farming'};
 /* the point a road heads for: its town, or where the line to it leaves the bake */
 const goal=t=>{const p=TOWNS[t],L=hypot(p[0],p[1]);return L<=EDGE?{x:p[0],z:p[1],r:QR,inside:true}:{x:p[0]/L*EDGE,z:p[1]/L*EDGE,r:0,inside:false};};
 function make(o){
  const G=o.ground,roads=[],hamlets=[],census={people:0,byFocus:{}};
  const kd=ROADS.kind('guari-road',KIND);
  for(const R of o.roads){const g=goal(R.to);
   const r=ROADS.route({name:'Guari',x:R.x,z:R.z,r:0},{name:R.to,x:g.x,z:g.z,r:g.r},{kind:'guari-road'});
   if(r.error){roads.push({id:R.id.replace('gu.road','gu.roadout'),from:R.id,to:R.to,error:r.error});continue;}
   /* the line from the road's own end at the town's edge (the router starts on its 200 m grid) */
   const pts=[[R.x,R.z,G(R.x,R.z)]].concat(r.pts.filter((p,i)=>i>0||hypot(p[0]-R.x,p[1]-R.z)>4));
   roads.push({id:R.id.replace('gu.road','gu.roadout'),from:R.id,to:R.to,reaches:g.inside,w:2*KIND.hw,grade:KIND.grade,pts,
    length_m:r.length_m,climb_m:r.climb_m,maxGrade:r.maxGrade});}
  /* THE HAMLETS: walk each road from 2 to 9 km out; a herders' hamlet's site is the first bofedal (wet over 0.6) within 450 m
     of the road, its houses on the dry ground beside it (the village finds it); the chuño hamlet's the first dry flat place */
  const wetAt=(x,z)=>o.wet(x,z);
  const flatAt=(x,z,m)=>{const e=12,s=hypot(G(x+e,z)-G(x-e,z),G(x,z+e)-G(x,z-e))/(2*e);return s<m;};
  const lakeAt=(x,z)=>(o.lakes||[]).some(L=>x>L.box[0]&&x<L.box[2]&&z>L.box[1]&&z<L.box[3]);
  const nearRoad=(x,z)=>{let best=1e9;for(const R of roads)if(R.pts)for(let i=1;i<R.pts.length;i++){const a=R.pts[i-1],b=R.pts[i],dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,
   t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));best=Math.min(best,hypot(x-a[0]-t*dx,z-a[1]-t*dz));}return best;};
  const dims=k=>{const b=KHAMLET.CULTURES.guari.boxes[k];return b?{key:k,w:b.w,d:b.d,h:b.h}:null;};
  let hi=0;
  const okGround=(x,z)=>!lakeAt(x,z)&&wetAt(x,z)<0.5&&flatAt(x,z,0.12)&&nearRoad(x,z)>8;
  for(const R of roads){if(!R.pts)continue;const focus=FOCI[R.from];if(!focus)continue;
   /* the candidate sites along the road in order, each tried until a village lays (a site whose ground will not take one is
      passed, the next taken) */
   const cands=[];let walked=0;
   for(let i=1;i<R.pts.length;i++){const a=R.pts[i-1],b=R.pts[i],L=hypot(b[0]-a[0],b[1]-a[1]);
    for(let t=0;t<L;t+=40){walked+=Math.min(40,L-t);if(walked<2000)continue;if(walked>12000)break;
     const p=[a[0]+(b[0]-a[0])*t/L,a[1]+(b[1]-a[1])*t/L],n=[-(b[1]-a[1])/L,(b[0]-a[0])/L];
     for(const off of [180,-180,300,-300,450,-450]){const q=[p[0]+n[0]*off,p[1]+n[1]*off];
      if(lakeAt(q[0],q[1]))continue;
      if(focus==='ranch'?wetAt(q[0],q[1])>0.6:(wetAt(q[0],q[1])<0.2&&flatAt(q[0],q[1],0.08))){cands.push([q,p]);break;}}}}
   const id='gu.hamlet.'+hi;let v=null,tried=0,site=null,link=null;
   for(const [q,p] of cands){if(tried>=16)break;
    /* hamlets 1.5 km apart: two roads that share a corridor would put theirs together */
    if(hamlets.some(h=>h.site&&hypot(q[0]-h.site.x,q[1]-h.site.z)<1500))continue;
    /* candidates at least 600 m apart: a failed site's neighbours fail the same way */
    if(site&&hypot(q[0]-site[0],q[1]-site[1])<600)continue;
    tried++;site=q;link=p;
    v=KHAMLET.village({id,world:20261201,culture:'guari',focus,site:{x:q[0],z:q[1]},link:{x:p[0],z:p[1]},popMax:focus==='ranch'?110:160,dims,siteReach:500,ground:{ok:okGround}});
    if(!v.error)break;}
   if(!v||v.error){hamlets.push({id,road:R.id,focus,error:v?v.error:'no site',tried});continue;}
   hi++;
   const recs=v.records.map(r=>({id:r.id,key:r.key,role:r.role,x:r.x,z:r.z,y:G(r.x,r.z),ry:r.ry,w:r.w,d:r.d}));
   hamlets.push({id,road:R.id,focus,site:{x:v.site.x,z:v.site.z},link:{x:link[0],z:link[1]},people:v.census.pop,records:recs,tried,
    lanes:(v.lanes||[]).map(l=>({pts:(l.pts||[]).map(q=>[q[0],q[1]]),w:l.w||KHAMLET.TUNE.laneW})).concat([{pts:[[v.site.x,v.site.z],[link[0],link[1]]],w:4,spur:true}])});
   census.people+=v.census.pop;census.byFocus[focus]=(census.byFocus[focus]||0)+1;}
  return {roads,hamlets,census};
 }
 return {make,TOWNS,EDGE};
})();
