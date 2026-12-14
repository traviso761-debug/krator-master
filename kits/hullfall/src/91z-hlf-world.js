// prefix: hlf
// ================================================================= HOST WORLD HOOK: core/ruins watches the Tooth's wreck pieces
// Runs after 91f-furnish.js and 91i-interiors.js wrap buildWorld (and before 92-world.js's first build), so the opening build and
// every rebuild clear the list, draw, then watch each ruin (45 pushes HLF_RUINS as it draws) over its lot.
(function(){
 const hlfPrevBuild=buildWorld;
 buildWorld=function(){
  HLF_RUINS.length=0;HLK.drawn.length=0;if(globalThis.KDOORCUT)delete globalThis.KDOORCUT.hullfall;
  if(typeof KRUINS!=='undefined'&&KRUINS.watched)KRUINS.watched.length=0;
  const W0=hlfPrevBuild();
  if(typeof KRUINS!=='undefined')for(const q of HLF_RUINS){const c=Math.cos(q.ry),s=Math.sin(q.ry),hw=q.w/2,hd=q.d/2;
   KRUINS.watch(W0,{name:q.name,ground:()=>q.y,inside:(x,z)=>{const dx=x-q.x,dz=z-q.z;return Math.abs(dx*c-dz*s)<=hw&&Math.abs(dx*s+dz*c)<=hd;}});}
  return W0;};
})();
