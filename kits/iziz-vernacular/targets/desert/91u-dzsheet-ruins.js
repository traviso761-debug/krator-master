// TARGET: desert — the failing houses with a fallen roof, watched by core/ruins (the owner, 2026-11-10: every ruined structure is
// watched). After the sheet's bake (90-vsheet-scene.js: SITE_GROUPS), each desert house whose record has a fallen cell
// (IZDMOD.collapsed: failing wear, abandoned sites only) is watched as the scene within its lot; the verify harness then asserts
// nothing floats and the roof's mudbrick lies on the floor.
if(typeof KRUINS!=='undefined'&&typeof IZDMOD!=='undefined')for(const SG of SITE_GROUPS){const S=SG.S,H=SG.G&&SG.G.userData.xmod,D=VERN.defs[S.key];
 if(!H||!D||!H.frame||!IZDMOD.collapsed(H))continue;
 const hw=D.w/2,hd=D.d/2;KRUINS.watch(scene,{name:D.name+' — '+IZDMOD.collapsed(H)+' fallen in',inside:(x,z)=>Math.abs(x-S.x)<hw&&Math.abs(z-S.z)<hd,ground:()=>0});}
