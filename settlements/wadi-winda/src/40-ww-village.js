// WW_VILLAGE: W5, the Winda Riba oasis ("Wadi Winda", a working name: the owner has not ruled it), a Dasri farming village of
// 450 in Iziz land (settlements/wadi-winda/PLAN.md sections 1-3; the owner, 2026-11-15: W5 stays a Dasri oasis village).
// [G data]: records only, on the baked ground (godot/data/wadi-winda/ground.json). The village is core/hamlet's
// (KHAMLET.village on the Dasri row, core/hamlet/ext/24-hamlet-dasri.js, `farming` focus; its census the tune's 450 through
// spec.share), its well-head the frame's origin on the river's terrace. Round it, as records for Godot:
//   THE GARDENS    date gardens and fodder beds, 30 x 22 m, on the floodplain between the village and the river, watered by
//                  the leat (ground.json leat): each bed within 160 m of the leat and below its water, out of the river's
//                  channel (the floodplain is the gardens': it is the village's houses that stand over the flood line), clear of the lots and lanes (Esper's gardens draw them: palms in the date beds)
//   THE WINTER PITCH  the bands' winter camp line outside the village (PLAN.md section 3: a core/camp halt line, empty of a band
//                  in this pass): a record of its ground, not drawn
// WW_VILLAGE.make({dims, ground, meta}) -> {lots, lanes, fields, pitch, census, notes}
var WW_VILLAGE = (function(){
 'use strict';
 const ID='ww.village',SEED=20261224,POP=450;
 const hypot=Math.hypot;
 const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hypot(x-a[0]-t*dx,z-a[1]-t*dz);};
 const toLine=(x,z,P)=>{let d=1e9;for(let i=1;i<P.length;i++)d=Math.min(d,segD(x,z,P[i-1],P[i]));return d;};
 const cornersOf=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const hj=(i,k,s)=>{let h=(i*73856093^k*19349663^s*83492791)>>>0;h=Math.imul(h^(h>>>13),1274126177)>>>0;return ((h^(h>>>16))&0xffff)/65535;};
 const ROLE={civic:'watch',religious:'call-tower',general:'stalls',food:'cookhouse',warehouse:'granary'};
 function make(o){
  const M=o.meta,g=o.ground,D=M.datum_m,river=M.streams_lines[0].pts,leat=M.leat_line.pts,row=KHAMLET.CULTURES.dasri,notes=[];
  const bedAt=(x,z)=>{let best=1e9,y=0;for(let i=1;i<river.length;i++){const d=segD(x,z,river[i-1],river[i]);if(d<best){best=d;y=river[i][2];}}return {d:best,y};};
  const slope=(x,z)=>{const e=6;return hypot((g(x+e,z)-g(x-e,z))/(2*e),(g(x,z+e)-g(x,z-e))/(2*e));};
  const dry=(x,z)=>{const b=bedAt(x,z);return b.d>40&&g(x,z)>b.y+M.flood_m+1.5&&toLine(x,z,leat)>8;};
  const near=bedAt(0,0);
  // the gardens' side: from the well-head toward the river's nearest point
  let rx=0,rz=0;{let best=1e9;for(const p of river){const d=hypot(p[0],p[1]);if(d<best){best=d;rx=p[0];rz=p[1];}}}
  const ul=hypot(rx,rz)||1,ux=rx/ul,uz=rz/ul;
  const link=M.tracks.pin[0];
  // the roads out (the bake's least-cost tracks) cross the village: its buildings keep 9 m off each track's first 400 m, the
  // green excepted (the tracks meet there)
  const roads=Object.values(M.tracks).map(t=>t.slice(0,13));
  const onRoad=(x,z)=>hypot(x,z)>30&&roads.some(t=>toLine(x,z,t)<9);
  const spec={id:ID,name:'the village',world:SEED,culture:row,focus:'farming',site:{x:0,z:0},link:{x:link[0],z:link[1]},
   resource:{x:ux*Math.min(ul*0.6,180),z:uz*Math.min(ul*0.6,180)},share:{pop:POP,parts:[1],i:0},dims:k=>o.dims(k)||row.boxes[k]||null,
   ground:{ok:(x,z)=>slope(x,z)<row.slopeMax&&dry(x,z)&&!onRoad(x,z)&&hypot(x,z)<380},siteReach:150,reach:340};
  const V=KHAMLET.village(spec);
  if(V.error)throw new Error('W5: '+V.error);
  const C=V.census,houses=V.records.filter(r=>r.role==='house'),hh=houses.reduce((s,r)=>s+(r.households==null?1:r.households),0);
  const per=Math.floor(C.pop/hh);let extra=C.pop-per*hh;
  const lots=V.records.map(r=>{let people=0;if(r.role==='house'){const n=r.households==null?1:r.households;people=per*n+Math.min(extra,n);extra-=Math.min(extra,n);}
   return Object.assign({id:r.id,key:r.key,v:0,cls:r.role,civic:r.role!=='house',x:r.x,z:r.z,y:g(r.x,r.z),ry:r.ry,w:r.w,d:r.d,h:r.h,people,district:'village'},
    r.head?{role:'elder'}:r.role==='works'?{role:r.key==='ds_vil_saqiya_well'?'saqiya':r.key==='ds_vil_granary'?'granary':'farmstead'}:ROLE[r.role]?{role:ROLE[r.role]}:{},r.vacant?{vacant:true}:{});});
  const lanes=V.lanes.map(l=>({id:l.id,cls:'main',w:l.w,tag:l.main?'the lane to the caravan track':'',pts:l.pts}));
  notes.push('the village: '+lots.length+' buildings, '+C.pop+' people in '+C.households+' households');
  // the gardens: a grid of beds along the river's direction, between the village and the river
  const fields=[],FW=30,FD=22;
  {const vx=-uz,vz=ux,LS=[];for(const l of lanes)LS.push(l);
   const lc=lots.map(cornersOf);let fi=0;
   for(let j=0;j<16;j++)for(let i=-16;i<=16;i++){const along=60+j*(FD+3),side=i*(FW+3),x=ux*along+vx*side,z=uz*along+vz*side;
    const f={x,z,ry:Math.atan2(ux,uz),w:FW,d:FD},Cn=cornersOf(f);
    const b=bedAt(x,z);if(b.d<34)continue;
    if(Cn.some(c=>{const bb=bedAt(c[0],c[1]);return bb.d<30||g(c[0],c[1])<bb.y+0.8;}))continue;
    const dl=toLine(x,z,leat);if(dl>160||dl<6)continue;
    let ly=1e9;{let best=1e9;for(let k=1;k<leat.length;k++){const d=segD(x,z,leat[k-1],leat[k]);if(d<best){best=d;ly=leat[k][2];}}}
    if(Math.max(...Cn.map(c=>g(c[0],c[1])))>ly-0.2)continue;
    if(Cn.some(c=>toLine(c[0],c[1],leat)<3))continue;
    if(lanes.some(l=>Cn.concat([[x,z]]).some(c=>toLine(c[0],c[1],l.pts)<l.w/2+2)))continue;
    if(lots.some((L,k)=>hypot(L.x-x,L.z-z)<(L.w+L.d+FW+FD)/2+2))continue;
    const u=hj(Math.floor((i+20)/3),Math.floor(j/2),41);
    fields.push({id:'ww.field.'+(fi++),x,z,y:g(x,z),ry:f.ry,w:FW,d:FD,crop:u<.66?'dates':u<.88?'fodder':'grain',burnt:false});}
   notes.push(fields.length+' garden beds');}
  // the bands' winter pitch: a strip of dry ground 220 m past the village on the side away from the river (a record only)
  const pitch={id:'ww.pitch.winter',x:-ux*330,z:-uz*330,y:g(-ux*330,-uz*330),w:180,d:70,ry:Math.atan2(ux,uz),note:'the bands\' winter halt line (core/camp), empty of a band in this pass'};
  const census={people:C.pop,households:C.households,workers:C.workers,focusJobs:C.focusJobs,buildings:lots.length,want:POP};
  return {lots,lanes,fields,pitch,census,notes,village:V,river:{near:near.d}};
 }
 return {make,POP,cornersOf,segD,toLine};
})();
if(typeof module!=='undefined')module.exports=WW_VILLAGE;
