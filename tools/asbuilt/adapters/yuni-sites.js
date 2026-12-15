// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/yuni-sites.js: Ranger HQ and Lasso (kits/yuni, dist/yuni-sites.html; build.py --sites).
// Each building's rooms (extra/59u YSROOMS.interior: one kits/interiors body a cell, joined by the doorways extra/59v cuts) are planned
// and furnished at its placement by core/furnish (extra/66-yu-sites-furnish.js: YSF.interior, which calls
// KratorInteriors.sets.furnish: kept by xanadu.init.js in world metres, one set per placed building). Interiors are on by default
// (?interiors=0 turns them off). The walls are 59v's hollow cell walls: every mesh is a wall but furniture, glow cards, the
// ground and the Yuni engine's door leaves and dark reveals (its instanced buckets `leaf|<family>` and `rvl|dark`: 45-kit.js
// names a bucket's shape in userData.shape; the leaves are unlocked doors, as core/door's are).
(function(){
const furnUp=o=>{let p=o;while(p){const u=p.userData||{};if(/furnit/i.test(p.name||'')||u.furniture||u.kind==='furniture'||u['class']==='furniture')return true;p=p.parent;}return false;};
/* onlyLevels: the towers' and the gate piers' upper masses are solid banco over their guard rooms (59v), drawn as a skin, so a plane
   over the ground room would read their inside as enclosed space (xanadu.base.js passes it to the units) */
window.ASBUILT_XA={name:'Ranger HQ and Lasso (the Yuni sites)',onlyLevels:true,
 classify(o,f){if(f.furniture||f.probeSkip||f.biome||f.people||f.lodCopy||furnUp(o))return null;if(f.isGround)return 'ground';
  const sh=o.userData&&o.userData.shape;if(sh==='leaf'||sh==='rvl')return null;
  /* the shades (the barracks' gallery, the ramadas, the awnings: thatch, brush, sheet iron and canvas) roof no room: open air */
  const fam=o.userData&&o.userData.fam;if(fam==='thatch'||fam==='rust'||fam==='cloth')return null;
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;return 'arch';},
 snapKeep(o,f){return !(f.probeSkip||f.biome||f.people||f.lodCopy);}};
})();
