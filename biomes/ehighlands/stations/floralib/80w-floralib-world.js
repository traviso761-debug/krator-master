// ================================================================= HOST — the flora library's world (the nursery's registry and stage; 2026-12-02)
// core/world's nursery (84n, core/world/84-world-nursery.js, read in place) grows each species of a kit alone at the origin of a flat,
// neutral stage and gathers what the kit wrote into one mesh per material: a prototype (biomes/WORLD.md: trees as variants). An open
// world gives it WORLD_KITS and HOST; this page gives it the same two for the one kit it carries, so the kit's own builders (EHIGH.make,
// EHIGH.grow, EHIGH.buildFloor) grow the library and nothing is copied:
//   WORLD_KITS  the kit as the nursery names it: 'ehigh' (its BIO registry, 50-biome-ehigh-species.js), its API the global EHIGH, and
//               its floor profiles (the fields that make EHIGH.zones give each floor zone)
//   HOST        the stage: nursery(profile, origin) turns the kit's host (BIO.host) to flat ground at y 0 with no water and the
//               profile's fields everywhere; world() turns it back to this page's land
var WORLD_KITS=[{name:'ehigh',global:'EHIGH',lod:{hero:[16,130,420],mid:[60,480,1400],far:[220,1200,3200]},
 floor:{profiles:{
  cloud:{forest:1,wet:.9,flow:.1,cold:.1},
  mixed:{mixed:1,wet:.8,cold:.15},
  taiga:{taiga:1,wet:.6,cold:.5},
  gully:{gully:1,wet:.5,cold:.3},
  puna:{wet:.3,cold:.3},
  turf:{wet:.5,cold:.3},
  fell:{wet:.3,cold:.52},
  bog:{bog:1,wet:.9,cold:.3},
  tor:{rock:.6,cold:.3},
  dry:{sun:.6,cold:.2,wet:.15}}}}];
WORLD_KITS.api=k=>k._api||(k._api=(0,eval)(k.global));
var HOST=(function(){
 const KEYS=['terrainH','placeH','waterH','mask','fields','origin','center'],saved={on:false};
 return{
  get scene(){return scene;},get camera(){return camera;},shade:null,
  nursery(profile,origin){const H=BIO.host;
   if(!saved.on){saved.on=true;KEYS.forEach(k=>saved[k]=H[k]);}
   const f={};Object.keys(saved.fields||{}).concat(Object.keys(profile||{})).forEach(n=>{const v=(profile&&profile[n])||0;f[n]=()=>v;});
   H.terrainH=()=>0;H.placeH=null;H.waterH=()=>-1e9;H.mask=()=>1;H.fields=f;H.origin=[origin||[0,0]];H.center=origin||[0,0];},
  world(){if(!saved.on)return;const H=BIO.host;KEYS.forEach(k=>H[k]=saved[k]);saved.on=false;}};})();
