// US_VILLAGE: Upsprings, the Yuni Emirate's muster ground where the valley meets the Stalker Range (settlements/upsprings/PLAN.md;
// openworld/PLAN-YUNI-SITES.md section 3.2), 380 people (the owner, 2026-11-25). [G data]: records on the baked ground
// (godot/data/upsprings/ground.json). The layout engine is core/hamlet's (PLAN-YUNI-SITES.md section 1: KHAMLET.village for
// the valley's small towns), on the Yuni row (core/hamlet/ext/21-hamlet-yuni.js) given the muster ground's trades as its
// `ranch` works and only the Yuni kit's own pieces (the row's pending keys swapped for kit keys); its census the 380 through
// spec.share. Set by hand before it, on ground held from it:
//   THE MUSTER YARD   the caravanserai (trade_caravanserai, 96 x 72 m) straddling the range road, its gate the frame's origin
//                     facing down the fan; the trains wait in it for a Ranger escort; the GATE GUN on its post beside the gate
//                     (LORE 6.11: the Rangers' gate guns stand at important places; drawn native in Godot)
//   THE SPRING        the Order's well-house at the spring head (prop_fountain_kiosk), the roundel basin below it
//                     (park_fountain_roundel) and two wells (prop_well) beside the pool
// US_VILLAGE.make({dims, ground, meta}) -> {lots, lanes, extras, census, notes}
var US_VILLAGE = (function(){
 'use strict';
 const ID='us.village',SEED=20261225,POP=380;
 const hypot=Math.hypot;
 const cornersOf=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const inRect=(x,z,r,pad)=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),dx=x-r.x,dz=z-r.z,u=dx*c-dz*s,v=dx*s+dz*c;return Math.abs(u)<r.w/2+pad&&Math.abs(v)<r.d/2+pad;};
 const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hypot(x-a[0]-t*dx,z-a[1]-t*dz);};
 const toLine=(x,z,P)=>{let d=1e9;for(let i=1;i<P.length;i++)d=Math.min(d,segD(x,z,P[i-1],P[i]));return d;};
 function row(){
  const Y=KHAMLET.CULTURES.yuni;
  return Object.assign({},Y,{
   religious:'civic_sankore_spire',civic:'civic_bell_tower',general:'trade_shop_house',food:'trade_tavern',warehouse:'trade_craft_shed',
   houses:{poor:[['poor_musgum',1,3],['poor_mud_house',1,3],['poor_compound',3,1],['poor_egg_hut',1,2]],
    middling:[['mid_courtyard_house',2,2],['mid_djenne_house',2,1],['mid_stacked_cubes',1,2]],head:[['rich_tower_house',1,1]],middlingShare:0.35},
   /* the muster ground's trades: farrier and harness, the cask and water-skin makers, the pens for the trains' beasts */
   works:Object.assign({},Y.works,{ranch:[{key:'trade_smithy',jobs:6,share:.25},{key:'trade_craft_shed',jobs:6,share:.2},{key:'trade_potter_yard',jobs:6,share:.15},
    {key:'trade_dyer_yard',jobs:6,share:.1},{key:'prop_animal_pen',jobs:2,share:.3}]})});
 }
 function make(o){
  const M=o.meta,g=o.ground,up=M.fan_up,ax=-up[1],az=up[0],R=row(),notes=[];
  const piece=(id,key,x,z,ry,role)=>{const d=o.dims(key);return {id,key,v:0,cls:'civic',civic:true,x,z,y:g(x,z),ry,w:d.w,d:d.d,h:d.h,people:0,district:'muster',role};};
  const ryUp=Math.atan2(up[0],up[1]);
  // the kit's one gate is on its local +z face: turned half round, it faces down the fan to the valley road (the frame's origin)
  const serai=piece('us.lot.serai','trade_caravanserai',up[0]*37,up[1]*37,ryUp+Math.PI,'muster-yard');
  const S=M.spring,sx=S.x,sz=S.z;
  const hand=[serai,
   piece('us.lot.wellhouse','prop_fountain_kiosk',sx-ax*16,sz-az*16,ryUp,'well-house'),
   piece('us.lot.roundel','park_fountain_roundel',sx-ax*17-up[0]*16,sz-az*17-up[1]*16,ryUp,'basin'),
   piece('us.lot.well.0','prop_well',sx+ax*15,sz+az*15,ryUp,'well'),
   piece('us.lot.well.1','prop_well',sx+ax*15+up[0]*8,sz+az*15+up[1]*8,ryUp,'well')];
  const runnel=M.runnel,range=M.tracks.range,valley=M.tracks.valley;
  const held=(x,z)=>hand.some(h=>inRect(x,z,h,8))||hypot(x-sx,z-sz)<S.pool_r+10||toLine(x,z,runnel)<6||toLine(x,z,range.slice(0,6))<10||toLine(x,z,valley.slice(0,8))<9;
  const slope=(x,z)=>{const e=6;return hypot((g(x+e,z)-g(x-e,z))/(2*e),(g(x,z+e)-g(x,z-e))/(2*e));};
  // the village 200 m down the fan from the yard's gate; its main lane up the valley road to the gate (the road's first point)
  const site={x:-up[0]*200,z:-up[1]*200},link=valley[0];
  const spec={id:ID,name:'the village',world:SEED,culture:R,focus:'ranch',site,link:{x:link[0],z:link[1]},resource:{x:up[0]*10+ax*80,z:up[1]*10+az*80},
   share:{pop:POP,parts:[1],i:0},dims:k=>o.dims(k)||R.pending[k]||null,
   ground:{ok:(x,z)=>slope(x,z)<R.slopeMax&&!held(x,z)&&hypot(x,z)<420},siteReach:150,reach:340};
  const V=KHAMLET.village(spec);
  if(V.error)throw new Error('Upsprings: '+V.error);
  const C=V.census,hh=V.records.filter(r=>r.role==='house').reduce((s,r)=>s+(r.households==null?1:r.households),0);
  const per=Math.floor(C.pop/hh);let extra=C.pop-per*hh;
  const ROLE={civic:'bell-tower',religious:'spire',general:'chandler',food:'tavern',warehouse:'store'};
  const WORK={trade_smithy:'farrier',trade_craft_shed:'harness',trade_potter_yard:'casks',trade_dyer_yard:'water-skins',prop_animal_pen:'pens'};
  const lots=hand.concat(V.records.map(r=>{let people=0;if(r.role==='house'){const n=r.households==null?1:r.households;people=per*n+Math.min(extra,n);extra-=Math.min(extra,n);}
   return Object.assign({id:r.id,key:r.key,v:0,cls:r.role,civic:r.role!=='house',x:r.x,z:r.z,y:g(r.x,r.z),ry:r.ry,w:r.w,d:r.d,h:r.h,people,
    district:hypot(r.x-sx,r.z-sz)<hypot(r.x,r.z)?'spring':'fan'},r.head?{role:'headman'}:r.role==='works'?{role:WORK[r.key]}:ROLE[r.role]?{role:ROLE[r.role]}:{},r.vacant?{vacant:true}:{});}));
  const lanes=V.lanes.map(l=>({id:l.id,cls:'side',w:l.w,tag:l.main?'the valley road':'',pts:l.pts}));
  // the gate gun: on its post beside the yard's gate, its muzzle down the fan (a native piece in Godot)
  const gun={id:'us.gun',kind:'gate-gun',x:ax*14-up[0]*6,z:az*14-up[1]*6,y:g(ax*14-up[0]*6,az*14-up[1]*6),ry:ryUp+Math.PI};
  notes.push('the village: '+V.records.length+' buildings for '+C.pop+'; the yard, the well-house and the gate gun by hand');
  const census={people:C.pop,households:C.households,workers:C.workers,buildings:lots.length,want:POP};
  return {lots,lanes,extras:[gun],census,notes,spring:{x:sx,z:sz,y:S.y}};
 }
 return {make,POP,cornersOf,toLine,segD};
})();
if(typeof module!=='undefined')module.exports=US_VILLAGE;
