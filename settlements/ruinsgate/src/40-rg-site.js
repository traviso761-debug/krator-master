// RG_SITE: Ruinsgate's records (settlements/ruinsgate/PLAN.md sections 2 and 4; the owner, 2026-12-21: the severed Arckibuz).
// [G data]: plain records on the baked ground (godot/data/ruinsgate/ground.json), no drawing decided here. A single complex,
// not a core/city town (Parabola's rule): the severed arcology is arckibuz.glb cut in Godot (godot/ruinsgate/rg_sever.gd, from
// the `sever` record here), and on the bench east of it, where the Izani road and the Trans-Bowl highway end:
//   THE POST AND THE SERAI   the Izani customs post (the Iziz post: a watch house and the water board's store) and the
//                            caravanserai where the road from Mantis ends (owner, 2026-11-11: keep them); kit pieces
//   THE DIVERS' CAMP         the salvagers' 180 in a core/camp pitch (KCAMP.tentProgram, KCAMP.pitch) in the post-apoc dress,
//                            at the bench's east end by the bore's portal; their two salvage yards beside it
//   THE CISTERNS             the water board's covered tanks at the foot of each terraced catchment shelf on the flank above
//                            the cut (ground.json cisterns): 200,000 l a day off ~0.6 km2 at 40 % of 314 mm
//   THE OVERLOOK             the ley-line megalith mg_ruinsgate_overlook (openworld/ley_lines_scope.json: three fractured
//                            labyrinth-relief cubes, ruined, amber) at its px 972,1184
//   THE MUSTER               the halt at the flank's foot, 18 km NNE (off these grids): a record, its 80 counted
// The census is the tune's 450 (core/region/data/bowl-tune.js): divers 180 (the camp), the post and the water board 60 (the
// post's pieces), muster hands 80 (the muster), families 130 (the arcology's sound west half, counted with the glb as
// Eidolon's Citadel is).
var RG_SITE = (function(){
 'use strict';
 const CENSUS={divers:180,post:60,muster:80,families:130};
 const SEVER={line_x:28,jag:22,above_y:31,cell:22,wreck_every:3,note:'the core blew: everything east of a jagged line about x = +28 m and more than 3 m over the rim (31 m in the kit\'s frame: the housing crown\'s east half, the NE reservoir tower, the council neck\'s east side) is down'};
 const POST=[['vern_watch_house',300,-150,Math.PI/2,'post'],['vern_warehouse',332,-150,Math.PI/2,'water-board'],['vern_watch_house',400,-170,-Math.PI/2,'post'],
  ['tal_caravanserai',360,-205,0,'serai'],['tal_customs_house',392,-80,-Math.PI/2,'post'],['vern_salvage_yard',275,-70,Math.PI/2,'salvage'],['vern_salvage_yard',275,-15,Math.PI/2,'salvage']];
 const corners=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const crosses=(A,B,pad)=>{const P=[A,B];for(const Q of P)for(let i=0;i<4;i++){const a=Q[i],b=Q[(i+1)%4],nx=-(b[1]-a[1]),nz=b[0]-a[0];
   let a0=1e9,a1=-1e9,b0=1e9,b1=-1e9;for(const p of A){const d=p[0]*nx+p[1]*nz;a0=Math.min(a0,d);a1=Math.max(a1,d);}for(const p of B){const d=p[0]*nx+p[1]*nz;b0=Math.min(b0,d);b1=Math.max(b1,d);}
   const L=Math.hypot(nx,nz)||1;if(a1+pad*L<b0||b1+pad*L<a0)return false;}return true;};
 function make(o){
  const g=o.ground,M=o.meta,D=M.datum_m,B=M.bench,notes=[];
  const lots=POST.map(([key,x,z,ry,role],i)=>{const d=o.dims(key,0);return {id:'rg.lot.'+i,key,v:0,x,z,y:g(x,z),ry,w:d.w,d:d.d,h:d.h,role,civic:true,district:'bench'};});
  // the divers' camps: the salvage crews' households in two crews' rings (the bench east of the ruin is 160 m wide: one ring of
  // 180 does not fit), pitched east of the ruin's blown half, their gates to the highway
  const tents=[],camps=[],short=[];
  {const tdims=KCAMP.tentDims(o.dims);
   [[{x:335,z:40},10,['smith']],[{x:335,z:175},11,['salvage']]].forEach(([site,hh,trades],ci)=>{const id='rg.camp.crew'+ci;
    const pr=KCAMP.tentProgram({id,culture:'postapoc',households:hh,sleeping:2,council:ci===0,trades,supply:1,guard:1,mess:1,stable:0,latrine:1});
    const C=KCAMP.pitch({id,world:20261223,culture:pr.culture,program:pr.program,site,way:[1,0],dims:tdims,
     ground:{ok:(x,z)=>x>244&&x<B.x1-12&&Math.abs(z)<B.hz-12&&Math.abs(g(x,z)-D)<1.5&&!lots.some(r=>Math.hypot(r.x-x,r.z-z)<(r.w+r.d)/2+6)&&
      !tents.some(t=>Math.hypot(t.x-x,t.z-z)<(t.w+t.d)/2+4)}});
    const cen=KCAMP.census({culture:pr.culture,program:pr.program,id,world:20261223});
    const people=cen&&Array.isArray(cen.people)?cen.people.length:0;
    camps.push({id,culture:'postapoc',x:site.x,z:site.z,y:g(site.x,site.z),households:hh,people,tents:(C.records||[]).length});
    for(const r of (C.records||[])){const q=KCAMP.tentParse(r.key);tents.push({id:r.id,key:q.key,v:r.v|0,x:r.x,z:r.z,y:g(r.x,r.z),ry:r.ry,w:r.w,d:r.d,camp:id,role:q.role,kind:r.kind});}
    for(const sid of (C.short||[]))short.push(sid);});
   notes.push('the divers\' camps: '+tents.length+' tents for '+camps.reduce((s,c)=>s+c.people,0));}
  // the cisterns: on each terraced shelf above the cut (ground.json cisterns), a covered tank every 28 m at the shelf's foot
  const cisterns=[];
  {const C=M.cisterns;
   for(let k=1;k<=12;k++){const want=D+C.step*k;
    for(let x=C.x0+16;x<=C.x1-16;x+=28){let z=null;
     for(let zz=B.hz+C.from_cut;zz<B.hz+C.to;zz+=2){const h=g(x,zz),h2=g(x,zz+8);if(Math.abs(h-want)<0.25&&Math.abs(h2-want)<0.25){z=zz+4;break;}if(h>want+1)break;}
     if(z!=null&&[[-8,-3],[8,-3],[8,3],[-8,3]].some(([u,v])=>Math.abs(g(x+u,z+v)-want)>0.35))z=null;
     if(z!=null)cisterns.push({id:'rg.cistern.'+k+'.'+Math.round(x),x,z,y:g(x,z),w:16,d:6,h:3.4,shelf:k,litres:16*6*3.0*1000});}}
   notes.push(cisterns.length+' covered tanks');}
  const lit=cisterns.reduce((s,c)=>s+c.litres,0);
  // the ley-line overlook (openworld/ley_lines_scope.json mg_ruinsgate_overlook), at its px; its elevation is the ground's
  const mx=(972-M.px[0])*M.m_per_px,mz=(1184-M.px[1])*M.m_per_px;
  const megalith={id:'mg_ruinsgate_overlook',x:mx,z:mz,y:g(mx,mz),formation:'solo',sil:'labyrinth_cubes',state:'ruined',glow:'amber',cycle:'random',revered:false,yaw:Math.atan2(-(846.075-972),(1509-1184))};
  const muster={id:'rg.muster',px:[976,1177],people:CENSUS.muster,note:'the halt at the flank\'s foot, 18 km NNE (off these grids): a core/camp halt with its own cistern on the Eidolon road'};
  const census={divers:camps.reduce((s,c)=>s+c.people,0),post:CENSUS.post,muster:CENSUS.muster,families:CENSUS.families,want:CENSUS};
  census.total=census.divers+census.post+census.muster+census.families;
  return {lots,tents,camps,short,cisterns,cistern_litres:lit,megalith,muster,sever:SEVER,census,notes};
 }
 return {make,CENSUS,SEVER,POST,corners,crosses};
})();
if(typeof module!=='undefined')module.exports=RG_SITE;
