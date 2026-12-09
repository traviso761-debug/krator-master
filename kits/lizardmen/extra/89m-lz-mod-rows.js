/* ================================================================= LIZARDMEN: modular showcase rows (89m, --modular)
   [G data]. Prepends three 6-caste modular rows (outer winding, middle winding, and inner winding with both Rift brick-and-
   lacquer and Basilisk/Caiman green polygonal basalt examples) to FAMILIES without touching src/89-rows.js. */
if(typeof FAMILIES!=='undefined'&&Array.isArray(FAMILIES)){
 const LMOD_KEYS=['lz-mod-tender','lz-mod-maker','lz-mod-drover','lz-mod-warrior','lz-mod-seer','lz-mod-bulwark'];
 FAMILIES.unshift(
  {name:'Modular houses — outer winding',
   keys:LMOD_KEYS.map((k,i)=>({key:k,o:{v:i,standing:'outer',site:'gila'}}))},
  {name:'Modular houses — middle winding',
   keys:LMOD_KEYS.map((k,i)=>({key:k,o:{v:i+10,standing:'middle',site:'gila'}}))},
  {name:'Modular houses — inner winding (Rift & Basilisk)',
   keys:LMOD_KEYS.map((k,i)=>({key:k,o:{v:i+20,standing:'inner',site:i>=3?'basilisk':'gila'}}))}
 );
}
