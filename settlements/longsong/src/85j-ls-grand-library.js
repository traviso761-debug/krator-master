// ================================================================= LONGSONG — the Grand Library (PLAN.md P7)
// [draw] The Order's new library (the owner, 2026-12-07; kits/qiblai/PLAN-GRAND-CHAPELS.md section 11): the Xanadu kit's
// temple record in the Order's grammar, XTEMPLE.orderHouse('library') (kits/xanadu/extra/88we), drawn by the kit as its
// def xa_order_house (variant 0, the library) and flattened to one geometry per material (isleFlatten, as 85h draws the
// villages' houses). It stands where the plan's record puts it (40: 'grand-library', registered in core/tags by 64), on
// the lowest terrace (its pad: 45), turned by the record's ry so its door faces east; the kit's drawing is centred on the
// record's lot. The kit's temples are still solid (the kit's step T3 marries a temple to its hall), so the walker goes
// round it and the lay scholars go in at its door (40: the place 'grand-library'). Its meshes are exported with the
// monastery's (94: userData.orderhouse).
const LSGRANDLIB=(function(){const O={drawn:false,errors:[],meshes:0,tris:0,box:null};
 const B=LS.BUILDINGS.find(b=>b.id==='grand-library');
 if(!B||typeof XAK==='undefined'||typeof isleFlatten==='undefined'){if(B)O.errors.push('the Xanadu kit (XAK) or isleFlatten is missing');return O;}
 let G=null;
 try{G=XAK.proto('xa_order_house',0,{drop:1,footC:0x8f8676,lit:true});}catch(e){O.errors.push('the kit could not build xa_order_house: '+e.message);}
 if(!G){if(!O.errors.length)O.errors.push('the kit has no xa_order_house');return O;}
 const parts=isleFlatten(G);
 // the drawing's own box at the origin, to centre it on the record's lot
 const bb=new THREE.Box3();for(const p of parts){p.geo.computeBoundingBox();bb.union(p.geo.boundingBox);}
 // (the record's w is its body, back to the door; apron the approach before the door, east: the drawing spans both)
 const cx=(bb.min.x+bb.max.x)/2,cz=(bb.min.z+bb.max.z)/2,y=LS.baseY(B),ry=B.ry||0,ap=B.apron||0;
 const M=new THREE.Matrix4().compose(new THREE.Vector3(B.x+ap/2,y,B.z),new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(0,1,0),ry),new THREE.Vector3(1,1,1))
  .multiply(new THREE.Matrix4().makeTranslation(-cx,0,-cz));
 const grp=new THREE.Group();grp.name='longsong:grand-library';
 for(const p of parts){const g=p.geo.clone();g.applyMatrix4(M);g.computeBoundingSphere();
  const mesh=new THREE.Mesh(g,p.mat);mesh.name='longsong:grand-library-'+(p.mat.userData.kdef||'piece');mesh.userData.orderhouse=true;mesh.matrixAutoUpdate=false;
  grp.add(mesh);O.meshes++;O.tris+=(g.index?g.index.count:g.attributes.position.count)/3;}
 scene.add(grp);
 // its box in the world: the walker goes round it, the flora keeps off it
 const wb=new THREE.Box3().setFromObject(grp);O.box=[wb.min.x,wb.min.y,wb.min.z,wb.max.x,wb.max.y,wb.max.z].map(v=>Math.round(v*100)/100);
 if(wb.max.x-wb.min.x>B.w+ap+1||wb.max.z-wb.min.z>B.d+1)O.errors.push('the drawing ('+(wb.max.x-wb.min.x).toFixed(1)+' x '+(wb.max.z-wb.min.z).toFixed(1)+' m) overruns its lot ('+(B.w+ap)+' x '+B.d+' m)');
 // its door (the record's entry, at the porch) in the world: the place 'grand-library' (40) must stand at it
 let T=null;G.traverse(o=>{if(!T&&o.userData&&o.userData.xtemple)T=o.userData.xtemple;});
 if(T&&T.frame){const d=new THREE.Vector3(0,0,T.frame.entry).applyMatrix4(M);O.door=[Math.round(d.x*100)/100,Math.round(d.y*100)/100,Math.round(d.z*100)/100];
  const pl=LS.PLACES.find(p=>p.id==='grand-library');if(pl&&Math.hypot(pl.x-d.x,pl.z-d.z)>4)O.errors.push('the place grand-library ('+pl.x+', '+pl.z+') is not at the door ('+O.door[0]+', '+O.door[2]+')');}
 else O.errors.push('the kit\'s drawing carries no temple record (userData.xtemple)');
 // the walker is kept off its body (back to the door); the approach (its steps, the wheel rows) is walked up to the door
 KWALK.block([B.x-B.w/2,B.x+B.w/2,wb.min.z,wb.max.z,y-1,wb.max.y],'grand-library');
 OBSTACLES.push({x:B.x,z:B.z,r:Math.hypot(wb.max.x-wb.min.x,wb.max.z-wb.min.z)/2+1});
 O.drawn=true;
 window._grandLibrary=O;
 return O;})();
