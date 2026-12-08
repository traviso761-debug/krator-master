// asbuilt-init: xanadu
// asbuilt-base: xanadu
// asbuilt-keep: governor_palace
// tools/asbuilt/adapters/vassal-palace.js: the governor's palaces of Iziz's vassal kits on their kit sheets (settlements/iziz
// build.py and its --kit targets): the Iziz Vernacular's `vern_governor_palace` (settlements/iziz/dist/iziz-vernacular.html),
// Pylon's `pyl_governor_palace` (kits/pylon/dist/pylon.html), Talia's `tal_governor_palace` (kits/talia/dist/talia.html) and
// Marr's `mar_governor_palace` (kits/marr/dist/marr-kit.html), each planned on the shared vassal palace blueprint
// (settlements/iziz/VASSAL-KITS.md section 3) by kits/interiors (`kits/interiors/sets/<kit>.js`). The page plans each hollow
// building (69e vnIxStructure, VHOLLOW.jobs) and furnishes it room by room in 95i-iziz-interiors.js (IX.furnishRoom, three
// tries against the residence audit: the last kept), which xanadu.init.js records; only the palaces are kept (asbuilt-keep).
// The walls are every mesh of the page that is not furniture, a door leaf, a glow card or the ground.
window.ASBUILT_XA=(function(){
 const furn=o=>{let p=o;while(p){const u=p.userData||{};if(/furnit|ixf/i.test(p.name||'')||u.furniture||u.kind==='furniture'||u['class']==='furniture'||/^Furniture/.test(u.inspectLabel||''))return true;p=p.parent;}return false;};
 /* the kit's items are unnamed instanced meshes (settlements/iziz 30-kit.js kbake: KIT.meshes[item]); a door is a shut leaf, the
    item vDoorLeaf.<style> (69e5), which a walker opens: left out, as core/door's leaves are on Xanadu's pages. The first run read
    the leaves as walls (Talia: 80 inner doors "not opened" at a 0.08 m plate on the door line). Each kit mesh is named by its
    item so a finding says what it met. */
 let KN=null;const kitName=o=>{if(!KN){KN=new Map();if(typeof KIT!=='undefined'&&KIT.meshes)Object.keys(KIT.meshes).forEach(k=>KN.set(KIT.meshes[k],k));}return KN.get(o)||null;};
 return {name:'The vassal kits\' governor\'s palaces',
  unitName:u=>u.replace(/^iziz\./,'').replace(/\.\d+$/,''),
  classify(o,f){if(f.furniture||f.probeSkip||f.biome||f.people||f.lodCopy||furn(o))return null;if(f.isGround)return 'ground';
   const kn=kitName(o);if(kn&&!o.name)o.name='kit '+kn;if(/^door leaves/.test(o.name||'')||(kn&&/^vDoorLeaf/.test(kn)))return null;
   const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;return 'arch';},
  snapKeep(o,f){return !(f.probeSkip||f.biome||f.people||f.lodCopy);}};})();
