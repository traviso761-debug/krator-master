// prefix: ts
// ================================================================= HOST WORLD HOOK: core/ruins watches the wreck and the shattered shanties
// Runs after 91f-furnish.js and 91i-interiors.js wrap buildWorld (and before 92-world.js's first build), so the opening build and
// every rebuild clear the list, draw, then watch each ruin (88r and 88s push TS_RUINS as they draw) over its lot.
(function(){
 const tsPrevBuild=buildWorld;
 buildWorld=function(){
  TS_RUINS.length=0;TSK.drawn.length=0;TSK.fixed.length=0;if(globalThis.KDOORCUT)delete globalThis.KDOORCUT.tinskull;
  if(typeof KRUINS!=='undefined'&&KRUINS.watched)KRUINS.watched.length=0;
  const W0=tsPrevBuild();
  if(typeof KRUINS!=='undefined')for(const q of TS_RUINS){const c=Math.cos(q.ry),s=Math.sin(q.ry),hw=q.w/2,hd=q.d/2;
   KRUINS.watch(W0,{name:q.name,ground:()=>q.y,inside:(x,z)=>{const dx=x-q.x,dz=z-q.z;return Math.abs(dx*c-dz*s)<=hw&&Math.abs(dx*s+dz*c)<=hd;}});}
  return W0;};
})();
