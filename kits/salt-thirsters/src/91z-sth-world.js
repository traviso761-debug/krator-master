// ================================================================= HOST WORLD HOOK: core/ruins watches the failing shacks and the shattered HQ
// Runs after 91f-furnish.js and 91i-interiors.js wrap buildWorld (and before 92-world.js's first build), so the opening build and
// every rebuild clear the list, draw, then watch each failing piece (88r and 88s push STH_RUINS as they draw) over its lot.
(function(){
 const sthPrevBuild=buildWorld;
 buildWorld=function(){
  STH_RUINS.length=0;STHK.drawn.length=0;STHK.fixed.length=0;if(globalThis.KDOORCUT)delete globalThis.KDOORCUT['salt-thirsters'];
  if(typeof KRUINS!=='undefined'&&KRUINS.watched)KRUINS.watched.length=0;
  const W0=sthPrevBuild();
  if(typeof KRUINS!=='undefined')for(const q of STH_RUINS){const c=Math.cos(q.ry),s=Math.sin(q.ry),hw=q.w/2,hd=q.d/2;
   KRUINS.watch(W0,{name:q.name,ground:()=>q.y,inside:(x,z)=>{const dx=x-q.x,dz=z-q.z;return Math.abs(dx*c-dz*s)<=hw&&Math.abs(dx*s+dz*c)<=hd;}});}
  return W0;};
})();
