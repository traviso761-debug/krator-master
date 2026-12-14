// ================================================================= THE FELL-FIRES' VIEWS (before 99-host-take.js hands VIEWS to core/host)
// The eyes are worked out from the laid records (91f-ff-sheet.js), so they follow the layout.
{const F=(typeof KCAMP!=='undefined'&&KCAMP.fellBand)?KCAMP:null;
 if(F){const at=(id,w)=>{const R=KCAMP.fellBand(id,{world:FG_FF.world}),A=FG_FF.at[id],sp=R.hq.spine,ax=sp?sp.axis:[1,0],L=sp?sp.length:0,X=sp?A.x-ax[0]*L/2:A.x,Z=sp?A.z-ax[1]*L/2:A.z;
   const recs=TG.fg.fellFireRecords(R.hq,{x:X,z:Z,lookDir:0}),f=k=>recs.find(r=>r.slot===k)||{x:X,z:Z};return {R,recs,f,X,Z,ax,L};};
  const P=at('fb-wildcat'),fi=P.f('fgb_fire'),g=P.f('gate'),pen=P.f('cages'),dd=P.f('fgb_deeds'),fr=P.recs.floorR||60;
  const H=at('fb-skalphorn'),K=at('fb-kraghoul');
  /* an eye d metres in front of a piece (toward the fire), at height y */
  const front=(r,d,y,ty)=>{const dx=fi.x-r.x,dz=fi.z-r.z,L=Math.hypot(dx,dz)||1;return [r.x+dx/L*d+dz/L*d*.35,y,r.z+dz/L*d-dx/L*d*.35,r.x,ty,r.z];};
  Object.assign(VIEWS,{
   'Fell-fires - Wildcats Pack in the Cats Bowl from the rim':[fi.x-fr*.9,44,fi.z+fr*1.25,fi.x,2,fi.z],
   'Fell-fires - the Cats Bowl fire and its benches':[fi.x+9,3.4,fi.z+11,fi.x,1.6,fi.z],
   'Fell-fires - the gate in the notch and the Feather post':[g.x+(g.x-fi.x)*.35,5,g.z+(g.z-fi.z)*.35,g.x,3,g.z],
   'Fell-fires - the captives pen with its bars and brazier':front(pen,8,2.6,1.4),
   'Fell-fires - the Deeds wall':front(dd,7,2.2,1.5),
   'Fell-fires - the Hornbairns in the Neck':[H.X-H.ax[0]*30+H.ax[1]*40,40,H.Z-H.ax[1]*30-H.ax[0]*40,H.X+H.ax[0]*H.L*.5,2,H.Z+H.ax[1]*H.L*.5],
   'Fell-fires - the sledge-road sub-camp, its ridge and road':(()=>{const q=FG_FF.subList().find(s=>s.sub==='sledge-road');return [q.X-25,34,q.Z-75,q.X-5,3,q.Z+25];})(),
   'Fell-fires - the Crag Drove in the Notch':[K.X-K.ax[0]*30+K.ax[1]*40,40,K.Z-K.ax[1]*30-K.ax[0]*40,K.X+K.ax[0]*K.L*.5,2,K.Z+K.ax[1]*K.L*.5]});}}
