// ================================================================= GREENSTEP / SOUTHERN HIGHLAND KIN FLORA BAND: INIT
// Places spiral tree-ferns (crozier), screwpines, coilbark & paramo tussocks north of the Tallwalls showcase rows.
const VR_FLORA=(function(){
 if(typeof BIO==='undefined'||!ROWS.length)return null;
 const last=ROWS[ROWS.length-1];
 const halfW=Math.max(92,last.w*.5+20);
 const x0=-halfW,x1=halfW;
 const z0=last.z-last.d*.5-42;
 const z1=last.z+last.d*.5+6;
 const zMid=last.z-last.d*.5-20;
 const R=Math.ceil(Math.hypot(Math.max(-x0,x1),Math.max(Math.abs(z0),Math.abs(z1))))+18;
 const keep=SITES.map(s=>{
  const d=DEFS[s.key];
  const pad=2.8;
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
 const tags=(typeof KTAGS!=='undefined'&&KTAGS.VOCAB)?KTAGS.create({build:'vrivolci-flora'}):null;
 const space=typeof KSPACE!=='undefined'?KSPACE.create({cell:16}):null;
 const regs=[];
 return {row:last,box:[x0,z0,x1,z1],zMid,R,mask,tags,space,regs,seed:KRAND.hash(0x8b21,9500)};
})();

function vrFloraZoneAt(x,z){
 if(!VR_FLORA)return {wet:.76,fog:.72,flow:.4,rock:.12,slope:.12,oasis:.1,canyon:.3,cold:.25};
 const u=(x-VR_FLORA.box[0])/Math.max(1,VR_FLORA.box[2]-VR_FLORA.box[0]);
 return {wet:.78,fog:u<.65?.76:.45,flow:u<.45?.65:.25,rock:u>.80?.48:.12,slope:.12,oasis:u>.55&&u<.72?.55:.08,canyon:.35,cold:.25};
}

const vrFloraFields={
 wet:(x,z)=>vrFloraZoneAt(x,z).wet,
 fog:(x,z)=>vrFloraZoneAt(x,z).fog,
 flow:(x,z)=>vrFloraZoneAt(x,z).flow,
 rock:(x,z)=>vrFloraZoneAt(x,z).rock,
 slope:(x,z)=>vrFloraZoneAt(x,z).slope,
 oasis:(x,z)=>vrFloraZoneAt(x,z).oasis,
 canyon:(x,z)=>vrFloraZoneAt(x,z).canyon,
 cold:(x,z)=>vrFloraZoneAt(x,z).cold
};

if(VR_FLORA){
 BIO.init({
  THREE:THREE,
  scene:scene,
  terrainH:(x,z)=>0,
  waterH:(x,z)=>-1e9,
  mask:VR_FLORA.mask,
  obstacles:[],
  fields:vrFloraFields,
  ticks:fn=>FRAME_HOOKS.push((dt,now)=>fn(dt,now/1000)),
  seed:VR_FLORA.seed,
  origin:[[-60,VR_FLORA.zMid],[0,VR_FLORA.zMid],[60,VR_FLORA.zMid]],
  center:[0,VR_FLORA.zMid],
  tags:VR_FLORA.tags,
  register:o=>{
   VR_FLORA.regs.push(o);
   if(VR_FLORA.space&&o&&isFinite(o.x)&&isFinite(o.z))VR_FLORA.space.insert(o,o.x,o.z,Math.max(.5,o.r==null?1.2:o.r));
  }
 });
}
