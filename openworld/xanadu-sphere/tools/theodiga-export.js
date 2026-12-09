/* Theodiga's ruined dam as a piece of the Xanadu sphere (the owner, 2026-12-08: "a formerly functional dam now broken with
   water pouring through, ... visible from qiblai"; placed at scale-model edit 52's axis in the Alph's gorge by
   godot/xanadu/xa_dam.gd). Injected into kits/ancients' theodiga page by tools/harness.py export, after core/export 07, 09, 10:
     python tools/harness.py export kits/ancients/dist/theodiga-today.html --query ?thworld=1 --out godot/data/theodiga/dam --box=330,-760,1970,660
     (the real port, settlements/theodiga/world/README.md; the plain theodiga page was the stand-in, godot/data/theodiga-dam, retired)
       --sections items,buckets,materials,textures,water --inject core/export/10-core-export-scene.js
       --inject openworld/xanadu-sphere/tools/theodiga-export.js
       --before "(async()=>{await new Promise(r=>setTimeout(r,3000));return window._thExport;})()"
     items, buckets, materials, textures   EXPORT.sceneReader over the page's scene, less the hidden meshes, the sky and the
       page's ground plane (a mesh over 3 km across: the sphere's ground stands there) and the water's own meshes (core/water
       draws them: the `water` section carries their records, and Godot's water_import draws them from those)
   The case's box is the ruin's (ROWS.dam: the ruin at x = s, z = 0); its meshes are written about the ruin's foot (the
   canyon floor at the dam's axis), which world.json gives as `origin`; `frame` says which way the page's canyon runs (+z
   downstream). The page has no core/tags registry, so its pieces name no records. [web] */
(function(){'use strict';
const E=window.EXPORT;
if(!E||!E.sceneReader||typeof ROWS==='undefined'||typeof THEOWATER==='undefined')throw new Error('theodiga-export: needs core/export 07, 09 and 10 and the theodiga page');
const R=ROWS.dam,ANCHOR=[R.s,0,R.z];
/* theodiga-today with ?thworld=1 (TH_WORLD): the real port's dam (settlements/theodiga/world/README.md), its shells and rooms drawn by Godot */
const THW=typeof TH_WORLD!=='undefined'&&TH_WORLD;
const up=(m,f)=>{for(let p=m;p;p=p.parent)if(f(p))return true;return false;};
const hidden=m=>up(m,p=>p.visible===false);
const huge=m=>{const g=m.geometry;if(!g.boundingSphere)g.computeBoundingSphere();const s=m.getWorldScale(new THREE.Vector3());
 return !!g.boundingSphere&&g.boundingSphere.radius*Math.max(s.x,s.y,s.z)>3000;};
const water=m=>{const ms=Array.isArray(m.material)?m.material:[m.material];return ms.some(x=>x&&x.isShaderMaterial);};
const read=ctx=>ctx.memo('theodiga',()=>{
 ctx.out.origin=ANCHOR.slice();
 ctx.out.frame={anchor:ANCHOR.slice(),flows:'+z',H:400,span:640,canyon:440,canyonZ:[-700,600],
  note:'the page\'s ruin about its foot: the dam across the canyon at z 0, the lake upstream (-z) at the Notch\'s sill, the canyon floor at y 0, its rims at y 440. The sphere places the anchor on the site and turns the page so +z runs down its river'};
 return E.sceneReader({name:'theodiga',source:THW?'kits/ancients theodiga-today ?thworld=1 (the ruin and the Dome today, without the shells and rooms of the clergy or the town: settlements/theodiga/world)':'kits/ancients theodiga (targets/theodiga, the ruin)',scene,tags:null,origin:ANCHOR,
  skipInstanced:m=>hidden(m)?'hidden':null,
  skipMesh:m=>hidden(m)?'hidden':huge(m)?'the sky or the page\'s ground (the sphere\'s ground stands there)':
   water(m)?'core/water\'s own mesh (the water section carries its record)':null}).assemble(ctx);});
['items','buckets','materials','textures'].forEach(s=>E.register(s,ctx=>read(ctx)[s],{by:'theodiga'}));
window._thExport={anchor:ANCHOR,ruin:R.s,world:THW};
})();
