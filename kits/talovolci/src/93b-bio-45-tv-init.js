// ================================================================= SOUTHERN HIGHLANDS CLOUD-FOREST & PARAMO FLORA BAND: INIT
// Reads biomes/shighlands in place (coilbark, volute, crozier tree-fern, screwpine, groundsel, lobelia).
const TV_FLORA=(function(){
 if(typeof BIO==='undefined'||!ROWS.length)return null;
 const last=ROWS[ROWS.length-1];
 const halfW=Math.max(88,last.w*.5+20);
 const x0=-halfW,x1=halfW;
 const z0=last.z-last.d*.5-42;
 const z1=last.z+last.d*.5+6;
 const zMid=last.z-last.d*.5-20;
 const R=Math.ceil(Math.hypot(Math.max(-x0,x1),Math.max(Math.abs(z0),Math.abs(z1))))+18;
 const keep=SITES.map(s=>{
  const d=DEFS[s.key];
  const pad=2.6;
  return [s.x-d.w*.5-pad,s.z-d.d*.5-pad,s.x+d.w*.5+pad,s.z+d.d*.5+pad];
 });
 const mask=(x,z)=>{
  if(x<x0||x>x1||z<z0||z>z1)return 0;
  for(let i=0;i<keep.length;i++){
   const b=keep[i];
   if(x>b[0]&&x<b[2]&&z>b[1]&&z<b[3])return 0;
  }
  return 1;
 };
 const tags=(typeof KTAGS!=='undefined'&&KTAGS.VOCAB)?KTAGS.create({build:'talovolci-flora'}):null;
 const space=typeof KSPACE!=='undefined'?KSPACE.create({cell:16}):null;
 const regs=[];
 return {row:last,box:[x0,z0,x1,z1],zMid,R,mask,tags,space,regs,seed:KRAND.hash(0x7a10,9300)};
})();

function tvFloraZoneAt(x,z){
 if(!TV_FLORA)return {wet:.72,fog:.68,flow:.3,rock:.08,slope:.12,oasis:.1,canyon:.2,cold:.35};
 const u=(x-TV_FLORA.box[0])/Math.max(1,TV_FLORA.box[2]-TV_FLORA.box[0]);
 const fog=u<.55?.78:(u<.80?.42:.18);
 const wet=u<.75?.76:.52;
 return {wet,fog,flow:u<.35?.55:.18,rock:u>.82?.45:.08,slope:.12,oasis:u>.55&&u<.75?.58:.08,canyon:u<.35?.45:.12,cold:.35};
}

const tvFloraFields={
 wet:(x,z)=>tvFloraZoneAt(x,z).wet,
 fog:(x,z)=>tvFloraZoneAt(x,z).fog,
 flow:(x,z)=>tvFloraZoneAt(x,z).flow,
 rock:(x,z)=>tvFloraZoneAt(x,z).rock,
 slope:(x,z)=>tvFloraZoneAt(x,z).slope,
 oasis:(x,z)=>tvFloraZoneAt(x,z).oasis,
 canyon:(x,z)=>tvFloraZoneAt(x,z).canyon,
 cold:(x,z)=>tvFloraZoneAt(x,z).cold
};

if(TV_FLORA){
 BIO.init({
  THREE:THREE,
  scene:scene,
  terrainH:(x,z)=>0,
  waterH:(x,z)=>-1e9,
  mask:TV_FLORA.mask,
  obstacles:[],
  fields:tvFloraFields,
  ticks:fn=>FRAME_HOOKS.push((dt,now)=>fn(dt,now/1000)),
  seed:TV_FLORA.seed,
  origin:[[-60,TV_FLORA.zMid],[0,TV_FLORA.zMid],[60,TV_FLORA.zMid]],
  center:[0,TV_FLORA.zMid],
  tags:TV_FLORA.tags,
  register:o=>{
   TV_FLORA.regs.push(o);
   if(TV_FLORA.space&&o&&isFinite(o.x)&&isFinite(o.z))TV_FLORA.space.insert(o,o.x,o.z,Math.max(.5,o.r==null?1.2:o.r));
  }
 });
}
