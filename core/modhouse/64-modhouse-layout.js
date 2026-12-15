/* ================================================================= CORE: part layout, instancing and far impostors (KMODHOUSE.layout; PROPOSALS.md P4)
   [G data], opt-in. A modular town repeats parts, not houses. A kit that opts in says where each slot stands (its frame, which
   the spec already computes), and the record's parts become a list of placed parts in the house's frame: the data a drawer needs
   to emit one InstancedMesh (or a Godot MultiMeshInstance3D) per part and material, and that a native Godot drawer (P7) reads.

   The frame of a house: origin at the lot's centre on the ground, +y up, +z the front (the street), metres. A slot frame is
   {o: [x, y, z] (the part's base centre), ry (radians about +y; 0 faces +z), w, h, d (the box the part fills)}.

     KMODHOUSE.layout(E, H, L)       {id, key, entries: [{slot, part, kind: 'part' | 'graft', storey, face, frame, material}], boxes}
       L.slotFrame(slot, H) -> {o, ry, w, h, d, storey?, face?} | null   (null: a slot the kit does not place as a part)
       L.boxes(H) -> [{id, frame, material}]   the frame's own masses (storey blocks, plinth), parametric: stretched, not instanced
       L.material(part, slot, H) -> key        the part's material key (default: the part's own `mat`, else the style's palette)
     KMODHOUSE.layoutCheck(H, lay)   what is wrong: a slot with a part and no frame, a frame outside the lot (0.05 m), a part
                                     whose frame is degenerate: [] when sound
     KMODHOUSE.instances(items, o)   [{part, material, n, size: [w, h, d], xf: [[x, y, z, ry, sx, sy, sz, houseIndex]]}]
       items: [{lay, at: [x, y, z], ry}] (each house placed in the town); one group a part x material; size is the part's nominal
       box (E.PARTS[part].size, else the first frame seen) and sx, sy, sz scale it to each frame. Sorted by part then material.
     KMODHOUSE.impostorClass(H, o)  the far card's class: wealth, palette, storeys and a footprint bucket (o.bucket, 2 m)
     KMODHOUSE.impostors(houses, o) {classes: {cls: {n, w, d, h, wealth, palette, storeys, sample}}, of: {houseId: cls}}: thousands
                                     of far houses as a few dozen cards (a box with a baked facade a class)
   The inspector still names the part: a drawer that instances keeps (house id, slot) per instance, as core/lod's instanced
   path raycasts the originals. */
(function(){
 'use strict';
 const nz=(x,d)=>x==null?d:x;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const{r3}=KMH;
 const paletteOf=H=>H.style&&(H.style.palette||H.style.wash||H.style.pal)||'default';
 function layout(E,H,L){const entries=[],mat=L.material||((p,s,H)=>{const P=E.PARTS[p];return P&&P.mat?P.mat:paletteOf(H);});
  const push=(slot,part,kind)=>{const f=L.slotFrame(slot,H);if(!f){entries.push({slot,part,kind,frame:null});return;}
   entries.push({slot,part,kind,storey:f.storey==null?null:f.storey,face:f.face||null,
    frame:{o:f.o.map(r3),ry:r3(nz(f.ry,0)),w:r3(f.w),h:r3(f.h),d:r3(f.d)},material:mat(part,slot,H)});};
  for(const s of Object.keys(H.slots).sort())push(s,H.slots[s],'part');
  if(H.grafts)for(const s of Object.keys(H.grafts).sort())push(s,H.grafts[s],'graft');
  const boxes=L.boxes?L.boxes(H).map(b=>({id:b.id,frame:{o:b.frame.o.map(r3),ry:r3(nz(b.frame.ry,0)),w:r3(b.frame.w),h:r3(b.frame.h),d:r3(b.frame.d)},material:b.material||paletteOf(H)})):[];
  return{id:H.id,key:H.interior?H.interior.key:null,wealth:H.wealth,lot:{w:H.lot.w,d:H.lot.d},entries,boxes};}
 function layoutCheck(H,lay){const bad=[],hw=(nz(H.lot.w,0))/2+.05,hd=(nz(H.lot.d,0))/2+.05;
  for(const e of lay.entries){if(e.kind==='part'&&!e.frame){bad.push(e.slot+': '+e.part+' has no frame');continue;}if(!e.frame)continue;
   const f=e.frame,c=Math.abs(Math.cos(f.ry)),s=Math.abs(Math.sin(f.ry)),ex=(f.w*c+f.d*s)/2,ez=(f.w*s+f.d*c)/2;
   if(!(f.w>0&&f.h>0&&f.d>=0))bad.push(e.slot+': a degenerate frame');
   if(H.lot.w&&(Math.abs(f.o[0])+ex>hw||Math.abs(f.o[2])+ez>hd))bad.push(e.slot+': outside the lot');}
  return bad;}
 function instances(items,o){o=o||{};const E=o.E||null,G=new Map();
  items.forEach((it,hi)=>{const c=Math.cos(nz(it.ry,0)),s=Math.sin(nz(it.ry,0)),at=it.at||[0,0,0];
   for(const e of it.lay.entries){if(!e.frame)continue;const k=e.part+'|'+e.material;let g=G.get(k);
    if(!g){const P=E&&E.PARTS[e.part],sz=P&&P.size?P.size:[e.frame.w,e.frame.h,e.frame.d];g={part:e.part,material:e.material,size:sz.map(r3),xf:[]};G.set(k,g);}
    const f=e.frame,x=at[0]+f.o[0]*c+f.o[2]*s,z=at[2]-f.o[0]*s+f.o[2]*c;
    g.xf.push([r3(x),r3(at[1]+f.o[1]),r3(z),r3((nz(it.ry,0))+f.ry),r3(f.w/(nz(g.size[0],1))),r3(f.h/(nz(g.size[1],1))),r3(g.size[2]?f.d/g.size[2]:1),hi]);}});
  return[...G.values()].map(g=>Object.assign(g,{n:g.xf.length})).sort((a,b)=>(a.part<b.part?-1:a.part>b.part?1:0)||(a.material<b.material?-1:a.material>b.material?1:0));}
 function heightOf(H){if(H.frame.hs)return H.frame.hs.reduce((a,b)=>a+b,0);return(nz(H.frame.storeys,1))*3;}
 function impostorClass(H,o){const b=nz(o&&o.bucket,2),q=x=>Math.max(1,Math.round((nz(x,0))/b))*b;
  return[H.wealth,paletteOf(H),nz(H.frame.storeys,1),q(H.lot.w)+'x'+q(H.lot.d)].join('|');}
 function impostors(houses,o){const classes={},of={};
  for(const H of houses){const c=impostorClass(H,o);of[H.id]=c;const C=classes[c]||(classes[c]={n:0,w:0,d:0,h:0,wealth:H.wealth,palette:paletteOf(H),storeys:nz(H.frame.storeys,1),sample:H.id});
   C.n++;C.w=Math.max(C.w,nz(H.lot.w,0));C.d=Math.max(C.d,nz(H.lot.d,0));C.h=Math.max(C.h,r3(heightOf(H)));}
  return{classes,of};}
 Object.assign(KMH,{layout,layoutCheck,instances,impostorClass,impostors});
 if(typeof module!=='undefined')module.exports=KMH;
})();
