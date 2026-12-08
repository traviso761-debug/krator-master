// asbuilt-query: ?interiors=1
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/drum.js: Drum (settlements/drum, dist/drum.html), Voth's vassal city in the Ancients' drum. Two kinds of
// interior: (1) the Post-Apoc and SW-Arcology buildings, planned by kits/interiors with ?interiors=1 (src/8bi-drum-vernacular.js,
// kits/post-apoc 91f: KratorInteriors.sets.furnish, kept by xanadu.init.js in world metres); (2) the stage-4 hand plans
// (DRUM_STAGE4: the arcology's levels, the Garrison and Ordinator fortresses, the arena, the landmarks), which have slabs, walls,
// doors and furniture but no room records: their cutaway units (DRUM_CUTAWAY_UNITS) are read storey by storey for the drawn
// volume alone, so every enclosed space there is "unclaimed" (the rooms the hand plans draw), and the pieces are counted per
// space afterwards from DRUM_FURN.placed (REVIEW.md).
window.ASBUILT_XA=(function(){
 // the land (K5): the stage's terrain (userData.ground, flagged probeSkip for the page's own probe), the city earth, the
 // lot plinths, the terrace benches, roads and lanes: indexed as ground, so a dome on the terrain stands on a floor
 const GROUND_NAME=/lot_plinths|terrace_(loam|pasture|orchard_soil|grain_tilth|built_aprons|roads)|farm_lanes/;
 const isGround=(o,f)=>{if(f.ground||f.isGround)return true;let p=o;while(p){if(GROUND_NAME.test(p.name||''))return true;p=p.parent;}
  const D=typeof DRUM_DRAW!=='undefined'?DRUM_DRAW:typeof TORUS_DRAW!=='undefined'?TORUS_DRAW:null,M=D&&D.MATS,m=Array.isArray(o.material)?o.material[0]:o.material;
  return !!(M&&m&&(m===M.cityEarth||m===M.plazaPave));};
 const ex=o=>{let p=o;while(p){if(/furniture|doors_root|lot_plinths/i.test(p.name||''))return true;p=p.parent;}return false;};
 const unitOf=U=>{let r;if(U.r)r={x0:U.x-U.r,x1:U.x+U.r,z0:U.z-U.r,z1:U.z+U.r};else{const e=Math.hypot(U.w||20,U.d||20)/2+2;r={x0:U.x-e,x1:U.x+e,z0:U.z-e,z1:U.z+e};}
  return {id:U.id,name:U.name||U.id,rect:r,levels:(U.levels||[]).map(L=>({y:L.y!=null?L.y:L.y0,name:L.name||''})).filter(L=>L.y!=null)};};
 return {name:'Drum (Voth\'s vassal city)',
  extraUnits:()=>(typeof DRUM_CUTAWAY_UNITS!=='undefined'?DRUM_CUTAWAY_UNITS:[]).map(unitOf),
  unitName:u=>u,
  classify(o,f){if(f.furniture||f.biome||f.people||f.lodCopy)return null;if(isGround(o,f))return 'ground';if(f.probeSkip||ex(o))return null;
   const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'))return null;return 'arch';},
  snapKeep(o,f){return !(f.probeSkip||f.biome||f.people||f.lodCopy);}};})();
