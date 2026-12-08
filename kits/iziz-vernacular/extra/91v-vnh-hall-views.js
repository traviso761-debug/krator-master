/* The halls' views, for every kit sheet that draws its halls with vnhDraw (87ha-vnh-hall-draw.js): added to the sheet's VIEWS
   (90-vsheet-scene.js) after its rows are laid out. Each hall from its front corner ('<label> portrait'), each cut from above
   its front ('<label> above'), a row whole ('<row> three quarter') and all of them ('All halls'). A hall's extent is its
   record's (VNH_SITES, in the sites' order). No apostrophe or colon in a view's name. */
(function(){let X0=Infinity,X1=-Infinity,Z0=Infinity,Z1=-Infinity;
 for(const row of SHEET_ROWS){const S=SITES.filter(s=>Math.abs(s.z-row.z)<1);if(!S.length)continue;let x0=Infinity,x1=-Infinity,h=0;
  for(const s of S){const D=VERN.defs[s.key];x0=Math.min(x0,s.x-D.w/2);x1=Math.max(x1,s.x+D.w/2);h=Math.max(h,D.h);}
  const cx=(x0+x1)/2,span=x1-x0;VIEWS[row.family+' three quarter']=[cx-span*.3,h*.75+span*.16,row.z+span*.5,cx+span*.04,h*.3,row.z-10];
  X0=Math.min(X0,x0);X1=Math.max(X1,x1);Z0=Math.min(Z0,row.z-50);Z1=Math.max(Z1,row.z+40);}
 const HS=typeof VNH_SITES!=='undefined'?VNH_SITES:[];
 SITES.forEach((s,i)=>{const q=HS[i];if(!s.label||!q)return;const F=q.H.frame,zf=Math.max.apply(null,F.ranges.map(g=>g.z1).concat([F.court.z1])),zb=zf-F.depth,w=F.span,d=F.depth,m=Math.max(w,Math.min(d,w*1.6));
  if(q.cut)VIEWS[s.label+' above']=F.shell?[s.x+w*.12,m*.62+6,s.z+zf+m*.2,s.x,0,s.z+(zf-w*.5)]:[s.x+w*.2,m*.85+6,s.z+zf+m*.42,s.x,0,s.z+(zf+Math.max(zb,zf-w*1.8))/2];
  else VIEWS[s.label+' portrait']=[s.x-m*.85,m*.42+4,s.z+zf+m*.8,s.x+m*.04,3,s.z+zf-m*.45];});
 const cx=(X0+X1)/2,cz=(Z0+Z1)/2,span=Math.max(X1-X0,Z1-Z0);VIEWS['All halls']=[cx+span*.42,span*.42,Z1+span*.12,cx,0,cz+span*.04];})();
