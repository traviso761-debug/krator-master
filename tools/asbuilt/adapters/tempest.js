// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/tempest.js: the House of the Tempest, the Order of the Violet Storm's mother house (settlements/tempest,
// dist/tempest.html: the house target). Its wards' buildings are the interiors set `xanadu-tempest` (src/80v-tp-interiors.js:
// items xa_tempest_*), planned and furnished by Xanadu's interiors (89y), which this page turns on by default (targets/house
// 89xs); kept from KratorInteriors.sets.furnish in world metres. The violet monastery's own rooms are the Qiblai kit's
// (KNOWN_ISSUES.md): any it furnishes are kept by the furnishRoom hook.
// The page draws the house as one group, 'The House of the Tempest' (its furniture the child 'catalog-furniture'), not in chunk
// groups: the walls are that group's meshes; the herds, the far land and the signal fires are not.
window.ASBUILT_XA={name:'The House of the Tempest (the Order of the Violet Storm)',unitName:u=>u.replace(/^tempest_/,'the Tempest\'s '),
 classify(o,f){if(f.furniture||f.lodCopy||f.family||f.people||f.biome)return null;if(f.isGround)return 'ground';if(f.probeSkip)return null;
  let p=o,inHouse=false;while(p){if(/^catalog-furniture|^furniture/.test(p.name||''))return null;if(p.name==='The House of the Tempest')inHouse=true;p=p.parent;}
  if(!inHouse||/^door leaves/.test(o.name||''))return null;const m=Array.isArray(o.material)?o.material[0]:o.material;
  if(m&&(m.type==='MeshBasicMaterial'||m.type==='SpriteMaterial'))return null;return 'arch';},
 snapKeep(o,f){return !(f.lodCopy||f.family||f.people)&&(f.isGround||!f.probeSkip);}};
