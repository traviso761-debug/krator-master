// ================================================================= HOST WORLD HOOK: core/ruins watches the abandoned modular houses (91z, --modular)
// Runs after 91f-furnish.js and 91i-interiors.js wrap buildWorld (and before 92-world.js's first build), so the opening build and
// every rebuild clear the lists, draw, then watch each abandoned house (88r pushes ISM_RUINS as it draws) over its lot.
(function(){
 const ismPrevBuild=buildWorld;
 buildWorld=function(){
  ISM_RUINS.length=0;ISMK.drawn.length=0;if(globalThis.KDOORCUT)delete globalThis.KDOORCUT.islanders;
  if(typeof KRUINS!=='undefined'&&KRUINS.watched)KRUINS.watched.length=0;
  const W0=ismPrevBuild();
  if(typeof KRUINS!=='undefined')for(const q of ISM_RUINS){const c=Math.cos(q.ry),s=Math.sin(q.ry),hw=q.w/2,hd=q.d/2;
   KRUINS.watch(W0,{name:q.name,ground:()=>q.y,inside:(x,z)=>{const dx=x-q.x,dz=z-q.z;return Math.abs(dx*c-dz*s)<=hw&&Math.abs(dx*s+dz*c)<=hd;}});}
  return W0;};
})();
