/* TARGET: sheet — views over the opt-in pieces of 2026-12-05 (extra/88m-xa-homes-shrines.js, extra/88n-xa-garden-pieces.js), added
   to the sheet's VIEWS (90-vsheet-scene.js) after its rows are laid out: one per def, '<name> (new)', from in front (+z) and above,
   over all its variants side by side. A def with no site on the page (?only=) gets no view. */
(function(){const KEYS=['xa_poor_d','xa_mid_d','xa_rich_d','xa_lhakhang','xa_stupa','xa_wheel_house','xa_garden_walk','xa_garden_beds',
  'xa_planters','xa_garden_gate','xa_screen_wall','xa_baradari','xa_stepped_tank','xa_lacquer_works'];
 for(const key of KEYS){const S=SITES.filter(s=>s.key===key),D=VERN.defs[key];if(!S.length||!D)continue;
  let x0=Infinity,x1=-Infinity,z0=Infinity,z1=-Infinity;const h=D.h==null?6:D.h;
  for(const s of S){x0=Math.min(x0,s.x-D.w/2);x1=Math.max(x1,s.x+D.w/2);z0=Math.min(z0,s.z-D.d/2);z1=Math.max(z1,s.z+D.d/2);}
  const cx=(x0+x1)/2,cz=(z0+z1)/2,span=Math.max(x1-x0,h*2);
  VIEWS[D.name+' (new)']=[cx+span*.06,h*.9+span*.36,z1+span*.62,cx,h*.3,cz];}})();
/* the modular houses (extra/88p-88r, PLAN-MODULAR-HOUSES.md): one view over the three wealth rows together, from in front and above */
(function(){const S=SITES.filter(s=>/^xa_mod_/.test(s.key));if(!S.length)return;let x0=Infinity,x1=-Infinity,z0=Infinity,z1=-Infinity;
 for(const s of S){const D=VERN.defs[s.key];x0=Math.min(x0,s.x-D.w/2);x1=Math.max(x1,s.x+D.w/2);z0=Math.min(z0,s.z-D.d/2);z1=Math.max(z1,s.z+D.d/2);}
 const cx=(x0+x1)/2,cz=(z0+z1)/2,span=Math.max(x1-x0,z1-z0);VIEWS['Modular houses (new)']=[cx+span*.05,span*.32,z1+span*.42,cx,3,cz];})();
