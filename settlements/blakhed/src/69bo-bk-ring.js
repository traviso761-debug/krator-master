// ================================================================= BLAKHED — the steadings, the Stairhead and the hamlet network on core/hamlet (records)
// [G data] PLAN.md sections 0, 3.2 and 3.2a (scaled-up modular rebuild). Every village is core/hamlet's (KHAMLET.village) on the Fellgang
// row, extended here (BK_ROW) with modular FGMOD houses (`fg-mod-small`, `fg-mod-common`, `fg-mod-welloff`) mixed alongside fixed Fellgang
// dwellings, plus dugout ice-houses on Blakhed's bench ice ponds:
//   the steadings     five of ~200 on the river within 10 km (~1,000 total, part of the 8,500 core: drawn)
//   the Stairhead     ~300 at the falls' lip, 24 km down the river, on the right bank (the stair road's side): the Stairmen's
//                     hamlet; Dalab's 6-building toll post beside the stair's head (~48 people: watchtower, toll store, cryo-ice
//                     seed bank, genepriest's house, modular clerk's house, and Giant guard hall); 3 gin wheels; gorge switchbacks
//   the hamlets       twelve of ~220 (~2,640 total), 13-24 km out (PLAN.md 3.2a): records for the open world; those inside country drawn
//   BK_RING.make({dims, world}) -> {steadings, stairhead, hamlets, toll, hoists, stair, row}
var BK_RING=(function(){
 const G=BK_GROUND,R=G.river,D0=(x,d)=>x==null?d:x;
 function hash(s){let h=2166136261;for(let i=0;i<s.length;i++)h=Math.imul(h^s.charCodeAt(i),16777619)>>>0;return h;}
 const fg=()=>KHAMLET.CULTURES.fellgang;
 /* the Fellgang row from core/hamlet/fellgang/22-hamlet-fellgang.js, mixing FGMOD modular houses + scaled focusJobs */
 const ROW=()=>{const X=fg();return Object.assign({},X,{
  houses:{
   poor:[['fg-mod-small',1,3],['fg-hut',1,2],['fg-mod-common',2,2],['fg-house',2,2]],
   middling:[['fg-mod-common',3,3],['fg-longhouse',3,2],['fg-mod-welloff',2,2],['fg-house',2,1]],
   head:[['fg-headhouse',1,1],['fg-mod-welloff',1,1]],
   middlingShare:.34},
  focusJobs:Object.assign({},X.focusJobs,{fowling:68,ice:90,farming:96,ranch:88,quarry:86,stair:138}),
  works:Object.assign({},X.works,{
   ice:[{key:'fg-icehouse',jobs:6,share:.55},{key:'fg-dugout-icehouse',jobs:5,share:.25},{key:'fg-sledgeshed',jobs:4,share:.2}]})});};
 const STEADINGS=[['bk.stead.upriver','Upbeck (the upper steading)',-4300,300,'farming'],['bk.stead.millrace','Millrace',-2300,260,'farming'],
  ['bk.stead.beckturn','Beckturn',-1050,-310,'ranch'],['bk.stead.lowbeck','Lowbeck',3200,320,'ranch'],['bk.stead.benchend','Benchend',5600,280,'farming']];
 const HAMLETS=[['bk.h.highgarth','Highgarth',439,1392,'farming'],['bk.h.beckfoot','Beckfoot',443,1393,'farming'],['bk.h.pondhead','Pondhead',451,1397,'ice'],
  ['bk.h.fallsfield','Fallsfield',450,1398,'farming'],['bk.h.cragfold','Cragfold',449,1404,'ranch'],['bk.h.hayfell','Hayfell',445,1411,'ranch'],
  ['bk.h.slatebank','Slatebank',443,1409,'quarry'],['bk.h.highbyre','Highbyre',438,1406,'ranch'],['bk.h.peatmoss','Peatmoss',434,1403,'farming'],
  ['bk.h.coldwater','Coldwater',430,1398,'ice'],['bk.h.drovers-rest','Drovers\' Rest',432,1392,'ranch'],['bk.h.tarnside','Tarnside',434,1391,'farming']];
 const okOn=h=>(x,z)=>{const e=6,gx=(h(x+e,z)-h(x-e,z))/(2*e),gz=(h(x,z+e)-h(x,z-e))/(2*e);if(gx*gx+gz*gz>=.2*.2)return false;const n=R.near(x,z);return!n||n.d>n.w/2+25;};
 /* the country the page draws (90b: the country mesh) */
 const C=G.grids.country,inCountry=(x,z)=>x>C.x0+200&&x<C.x1-200&&z>C.z0+200&&z<C.z1-200;
 function village(id,name,focus,site,link,people,o,extra){
  const V=KHAMLET.village(Object.assign({id,world:o.world,culture:ROW(),focus,site,link,popMax:Math.min(people,KHAMLET.POP_MAX),dims:o.dims,ground:{ok:okOn(G.h)}},extra||{}));
  const placeTag=focus==='ice'?'icecutters':'blakhed';
  return Object.assign({id,name,focus,people,px:G.toPx(site.x,site.z).map(v=>+v.toFixed(2))},V,
   {records:(V.records||[]).map((r,ri)=>Object.assign({},r,{y:G.h(r.x,r.z),place:/^fg-mod-/.test(r.key)?placeTag:null,seed:/^fg-mod-/.test(r.key)?hash(id+':'+ri+':'+r.key):undefined}))});}
 function make(o){o=o||{};o.world=o.world==null?44160:o.world;const out={row:ROW()};
  out.steadings=STEADINGS.map(([id,name,ds,off,focus])=>{const a=R.along(R.sPin+ds,off),b=R.along(R.sPin+ds,off>0?off-120:off+120);
   return Object.assign(village(id,name,focus,{x:a.x,z:a.z},{x:b.x,z:b.z},200,o),{kind:'steading',drawn:true});});
  // ---- the Stairhead (~300 Stairmen + 3 gin wheels + 6-building Dalab Toll Post of 48 people)
  const sH=R.sLip-720,hc=R.along(sH,320),hl=R.along(sH+140,130);
  out.stairhead=Object.assign(village('bk.stairhead','The Stairhead (the Stairmen\'s hamlet)','stair',{x:hc.x,z:hc.z},{x:hl.x,z:hl.z},300,o),{kind:'stairhead',drawn:true});
  /* Dalab's toll post: on the stair road where it reaches the head, between the hamlet and the edge; each piece's front to the road */
  const road=R.along(R.sLip-210,175),tx=road.tx,tz=road.tz,nx=road.nx,nz=road.nz,at=(a,b)=>[road.x+tx*a+nx*b,road.z+tz*a+nz*b],face=Math.atan2(-nx,-nz);
  const tollSpec=[
   {key:'dalab_watchtower',at:at(-52,48),ry:face,people:4,name:'Dalab\'s toll post: the watch tower'},
   {key:'dalab_warehouse',at:at(0,56),ry:face,people:0,name:'Dalab\'s toll post: the toll store (a tenth of what goes down)'},
   {key:'dalab_seed_bank',at:at(52,52),ry:face,people:6,name:'Dalab\'s toll post: the genepriests\' cryo-ice assay bank'},
   {key:'dalab_priest_house',at:at(-62,-54),ry:face+Math.PI,people:6,name:'Dalab\'s toll post: the genepriest\'s house (who judges the ice for the gene stores)'},
   {key:'dalab_mod_middle',at:at(-18,-58),ry:face+Math.PI,people:12,seed:88201,name:'Dalab\'s toll post: the senior toll-clerk\'s house'},
   {key:'dalab_giant_hall',at:at(38,-62),ry:face+Math.PI,people:20,name:'Dalab\'s toll post: the Giant guard hall over the gorge stair'}];
  out.toll=tollSpec.map((t,i)=>({id:'bk.toll.'+i,key:t.key,set:'dalab',x:t.at[0],z:t.at[1],ry:t.ry,seed:t.seed,name:t.name,kind:'toll',quarter:'stairhead',people:t.people}));
  /* the stair: from the head down the face on the right bank, switchbacks every 90 m of the river, 70 m across; 3 gin wheels at the lip */
  const S=[];let k=0;for(let s=R.sLip-260;s<=R.sLip+2400;s+=45,k++){const off=150+((k>>1)&1?70:0)+(k&1?35:0)*((k>>1)&1?-1:1);const a=R.along(s,off);S.push([a.x,a.z]);}
  out.stair={pts:S.map(p=>[p[0],p[1],G.h(p[0],p[1])]),w:2.8,name:'The gorge stair (a switchback beast path with roped pitches: PLAN.md question 3)'};
  out.hoists=[0,1,2].map(i=>{const a=R.along(R.sLip+16+i*52,92+i*12);return{id:'bk.hoist.'+i,key:'fg-stair-hoist',set:'piece',x:a.x,z:a.z,y:G.h(a.x,a.z),ry:Math.atan2(a.nx,a.nz),v:i,quarter:'stairhead',name:'A gin wheel and lowering frame over the falls\' first pitch (fg-stair-hoist)'};});
  /* the toll post's pieces stay off the hamlet's buildings */
  const hr=out.stairhead.records||[];out.toll=out.toll.filter(t=>!hr.some(r=>Math.hypot(r.x-t.x,r.z-t.z)<Math.hypot(D0(r.w,10),D0(r.d,10))/2+16));
  // ---- the twelve bench hamlets (~220 each = ~2,640 total)
  out.hamlets=HAMLETS.map(([id,name,px,py,focus])=>{const [x,z]=G.fromPx(px,py);return Object.assign(village(id,name,focus,{x,z},{x:x*.98,z:z*.98},220,o,focus==='ice'?{resource:{x:x+150,z,workers:60}}:{}),{kind:'hamlet',drawn:inCountry(x,z)});});
  return out;}
 return{make,STEADINGS,HAMLETS,ROW};
})();
