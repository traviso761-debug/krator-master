/* ================================================================= THE BLACK NINTH: the Hold in the Dry Hollow, drawn (PLAN-BANDITS.md XB3)
   [draw]. xa_xb_hq draws one HQ record (XBCAMP.hq, 88zi, on core/camp's KCAMP.outlawHQ) as a showcase: the monastery of the Ninth Spoke (88zk) and its tower behind the yard (its bay: the boss, the vault, the store), the sky caves to the west (theirs: the cages), and every slot
   the contract laid in the yard as its fill, at the place it gave: the bazaar (fence), the corral (mounts), the gate and its tally
   post, the wheel house, the cistern, the practice court, the forge and the smoke-pot store downwind beyond their gaps, the
   lhatos (lookouts) on the yard's corners. The beds are the camp round the beds slot: the lieutenants' sworn houses, then the
   raiders' tents, as many as the census sleeps (six a tent, eight a house), each set where it clears every other piece (a
   linear scan of the laid discs; the slot's own area is the contract's 3.5 m2 a bed, which a tent in its ring wall outgrows).
   o.v the world seed, o.stage. The record rides on the group (G.userData.xbhq). Seeds 36491-36499. */
function xbHqDraw(G,o){const v=o.v|0,stage=o.stage||'established',R=XBCAMP.hq({world:v,stage});G.userData.xbhq=R;
 if(R.error){vnReg('Black Ninth HQ (not laid: '+R.error+')',0,0,4,2);return;}
 const S=XBCAMP.SITE,by={},taken=[];R.slots.forEach(s=>{by[s.kind]=s;});
 const put=(key,x,z,ry,oo,r)=>{xnSub(key,x,0,z,ry||0,Object.assign({stage},oo||{}));taken.push({x,z,r:r||4});};
 /* the bays: the tower, the caves */
 /* the tower inside its monastery (88zk: Travis, 2026-12-14, "a proper ninja stronghold/monastery/dojo") */
 const MD=VERN.defs.xa_xb_monastery;put('xa_xb_monastery',S.tower.x,S.tower.z,0,{v:v%3},Math.max(MD.w,MD.d)/2*.85);
 put('xa_xb_raider',S.caves.x,S.caves.z,Math.PI/2,{v:1,frame:'caves'},10);
 /* the yard's pieces, each at its slot */
 const PIECE={fence:'xb_bazaar',mounts:'xb_corral',gate:'xb_gate',tribute:'xb_tally',xb_wheels:'xb_wheelhouse',xb_water:'xb_cistern',xb_training:'xb_court',forge:'xb_forge',xb_smoke:'xb_smoke'};
 for(const k in PIECE){const s=by[k];if(!s||!s.at||s.at.bay)continue;const D=VERN.defs[PIECE[k]];put(PIECE[k],s.at.x,s.at.z,0,{},Math.max(D.w,D.d)/2);}
 /* the lookouts: a lhato on each of the yard's outer corners (the contract leaves their posts to KCAMP.lookout on a road) */
 const nL=(by.lookouts&&by.lookouts.need&&by.lookouts.need.n)||2;for(let i=0;i<nL;i++){const a=-Math.PI*.75+i*Math.PI*1.5/Math.max(1,nL-1);put('xb_lhato',Math.cos(a)*48,Math.sin(a)*48+8,0,{},2.5);}
 /* the beds: the sworn houses of the lieutenants, then the raiders' tents, round the beds slot, each where it clears the rest */
 const B=by.beds,roles=R.census.roles,houses=Math.max(1,roles.lieutenants|0),sleep=Math.max(0,(B?B.need.beds:0)-houses*8),tents=Math.ceil(sleep/6);
 const list=[];for(let i=0;i<houses;i++)list.push(['xa_xb_sworn',{v:i,frame:'house'},7.5]);for(let i=0;i<tents;i++)list.push(['xa_xb_raider',{v:i,frame:'windbreak'},5.6]);
 const c0=B&&B.at?[B.at.x,B.at.z]:[-20,20];let k=0;
 for(const[key,oo,r] of list){for(;k<2000;k++){const ring=Math.floor(Math.sqrt(k)),a=k*2.39996,d=ring*6.2,x=c0[0]+Math.cos(a)*d,z=c0[1]+Math.sin(a)*d;
   if(taken.some(t=>Math.hypot(t.x-x,t.z-z)<t.r+r))continue;put(key,x,z,0,oo,r);k++;break;}}}
function buildXbHq(G,o){reseed(36491+(o.v|0));xbHqDraw(G,o);}
XA.def({key:'xa_xb_hq',name:'the Hold in the Dry Hollow (the Black Ninth HQ)',family:'Black Ninth - the HQ',tags:{type:['military'],wealth:'poor',lit:false},
 w:200,d:380,h:58,fw:199,fd:379,nv:2,build:buildXbHq});
