// tools/asbuilt/adapters/longsong.js: the as-built probe's view of settlements/longsong (tools/asbuilt/README.md, "An adapter").
// The rooms are LS.ROOMS (40c), the units and their floors the cutaway's (87: LSIXD.UNITS), the pieces the furnisher's records
// (57a: LSIX.record), the walls 64's architecture (userData.arch), 66's Vault and 87's interior shells; the ground is the land.
window.ASBUILT_ADAPTER={name:'Longsong',
 units(){return LSIXD.UNITS.map(u=>{const m=3,rect=u.r!=null?{x0:u.x-u.r-m,x1:u.x+u.r+m,z0:u.z-u.r-m,z1:u.z+u.r+m}:{x0:u.x-u.w/2-m,x1:u.x+u.w/2+m,z0:u.z-u.d/2-m,z1:u.z+u.d/2+m};
  return {id:u.id,name:u.name,rect,levels:u.levels.map(l=>({y:l.y,name:l.name}))};});},
 rooms(){return LS.ROOMS.list.map(r=>({id:r.id,name:r.name,use:r.use,building:r.building,unit:LSIXD.UNIT_OF[r.building]||null,drawn:!!LSIXD.drawn(r),
  y:r.y,h:r.h,poly:r.poly,circle:r.circle?{x:r.circle.x,z:r.circle.z,r:r.circle.r}:null,box:r.circle?null:[r.x0,r.x1,r.z0,r.z1],doors:r.doors,area:r.area,
  furnish:r.furnish,outdoor:!!r.outdoor,roof:!!r.roof,stair:!!r.stair,sheet:r.sheet,storey:r.storey,tier:r.tier,ix:r.ix,layout:r.layout||null,feature:r.feature||null}));},
 pieces(id){const R=LSIX.on?LSIX.record(id):null;return R?R.pieces.map(p=>({key:p.key,x:p.x,y:p.y,z:p.z,ry:p.ry})):null;},
 // the rooms the furnisher places pieces in (57a: placed), less the stairs and the open-air rooms
 shouldFurnish(r){return r.furnish===true&&!r.stair;},
 // m2 of floor per piece a room of this kind should not exceed (settlements/longsong/FURNISH-PLAN.md section 4); null: kept
 // empty on purpose (the Hall of Stillness, the Room of Slow Water, the courts) or set by its own hand layout
 sparseTarget(r){const k=r.ix||'';if(r.outdoor||r.feature||/^(ls-stillness|ls-court|ls-roofwalk|ls-loggia|ls-drill|lv-)/.test(k)||!k||k==='none')return null;
  if(/^(ls-founders|ls-chapel|ls-assembly|ls-chronicle|ls-refectory|ls-stacks|ls-lamps|ls-pillars|shrine)$/.test(k))return 14;
  if(/^(ls-store|ls-cold|ls-cistern)$/.test(k))return r.layout?12:6;
  if(/^(corridor|ls-stair|ls-kora)$/.test(k))return 12;
  if(/^(ls-study|ls-clerks|ls-workshop|ls-kitchen|ls-library|ls-infirmary|ls-restoration|ls-bindery|ls-catalogue|ls-archivist|ls-scriptorium|ls-tea|ls-laundry|ls-lecture|smithy|shop)$/.test(k))return 7;
  return 9;},
 // one storey of one unit as the cutaway shows it (the floors whose rooms reach the cut)
 showFloor(uid,y){const u=LSIXD.UNITS.find(q=>q.id===uid),i=u?u.levels.findIndex(l=>Math.abs(l.y-y)<.01):-1;if(i>=0)LSIXD.cut(u,i);else LSIXD.cut(null,null);},
 // every floor's shells at once (87's export path): the probe needs them all, not the six the page keeps
 prepare(){return LSIXD.buildShellsForExport();},
 classify(o,f){if(f.ground&&!f.lodCopy)return 'ground';   // the land is probeSkip (the probe's own ground is its field), but it is drawn
  if(f.probeSkip||f.lodCopy||f.people||f.biome||f.hamlet)return null;
  // 87 draws the rugs and the book cases into the shells' buckets (interiors:rug, interiors:books): pieces, not walls
  if(f.interiors)return /^The rooms' walls/.test(o.userData.inspectLabel||'')&&!/^interiors:(rug|books)$/.test(o.name)?'shell':null;
  if(f.arch||f.vault){const L=o.userData.inspectLabel||f.inspectLabel||'';return /flag|pennant|valance|cloth|lamplight|lamps|thangka|banner|plaque|\(ban:|\(em:/i.test(L)?null:'arch';}
  return null;},
 snapKeep(o,f){if(f.ground&&!f.lodCopy)return true;if(f.probeSkip||f.lodCopy||f.people||f.biome||f.hamlet)return false;return !!(f.arch||f.vault||f.interiors);},
 // the rooms lit as a plan is: 87's indoor ambient up for the picture, then back
 beforeSnap(){const U=LSIXD.INDOOR_UNI;this._amb=U.uRoomAmb.value.clone();U.uRoomAmb.value.set(.85,.85,.85);},
 afterSnap(){if(this._amb)LSIXD.INDOOR_UNI.uRoomAmb.value.copy(this._amb);}};
