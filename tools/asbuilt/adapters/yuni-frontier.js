// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/yuni-frontier.js: the Yuni frontier homesteads (kits/yuni, dist/yuni-frontier.html; build.py --frontier).
// Each house's interior (59f YFMOD.interior: one kits/interiors body a cell, the cells of a block joined by doorways) is planned
// and furnished at its placement by core/furnish (src/66-yf-frontier-furnish.js: YFF.interior, which calls
// KratorInteriors.sets.furnish: kept by xanadu.init.js in world metres, one set per placed house). Interiors are on by default
// (?interiors=0 turns them off). The walls are 59h's hollow cell walls: every mesh is a wall but furniture, glow cards, the
// ground and the Yuni engine's door leaves and dark reveals (its instanced buckets `leaf|<family>` and `rvl|dark`: 45-kit.js
// names a bucket's shape in userData.shape; the leaves are unlocked doors, as core/door's are).
(function(){
const furnUp=o=>{let p=o;while(p){const u=p.userData||{};if(/furnit/i.test(p.name||'')||u.furniture||u.kind==='furniture'||u['class']==='furniture')return true;p=p.parent;}return false;};
window.ASBUILT_XA={name:'The Yuni frontier homesteads',
 classify(o,f){if(f.furniture||f.probeSkip||f.biome||f.people||f.lodCopy||furnUp(o))return null;if(f.isGround)return 'ground';
  const sh=o.userData&&o.userData.shape;if(sh==='leaf'||sh==='rvl')return null;
  const m=Array.isArray(o.material)?o.material[0]:o.material;if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'||m.type==='PointsMaterial'))return null;return 'arch';},
 snapKeep(o,f){return !(f.probeSkip||f.biome||f.people||f.lodCopy);}};
})();
