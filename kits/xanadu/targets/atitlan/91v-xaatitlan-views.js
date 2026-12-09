/* TARGET: atitlan - views over the stone houses' rows (added to the sheet's VIEWS, 90-vsheet-scene.js, after its rows are laid out):
   each row whole ('<row> three quarter'), each house from its front corner ('<label> portrait'), the slope from the lane below and
   from above ('<label> lane', '<label> above'), and one over every row ('All Atitlan'). */
(function(){let X0=Infinity,X1=-Infinity,Z0=Infinity,Z1=-Infinity;
 for(const row of SHEET_ROWS){const S=SITES.filter(s=>Math.abs(s.z-row.z)<1);if(!S.length)continue;let x0=Infinity,x1=-Infinity,h=0;
  for(const s of S){const D=VERN.defs[s.key];x0=Math.min(x0,s.x-D.w/2);x1=Math.max(x1,s.x+D.w/2);h=Math.max(h,D.h);}
  const cx=(x0+x1)/2,span=x1-x0;VIEWS[row.family+' three quarter']=[cx-span*.28,h*.7+span*.12,row.z+span*.42,cx+span*.04,h*.3,row.z-4];
  X0=Math.min(X0,x0);X1=Math.max(X1,x1);Z0=Math.min(Z0,row.z-30);Z1=Math.max(Z1,row.z+30);}
 for(const s of SITES){if(!s.label)continue;const D=VERN.defs[s.key];
  if(s.key==='xa_atl_hill'){VIEWS[s.label+' from the lake']=[s.x-10,6,s.z+44,s.x+2,10,s.z-4];VIEWS[s.label+' side']=[s.x+34,12,s.z+30,s.x+4,9,s.z-4];VIEWS[s.label+' above']=[s.x+26,40,s.z+40,s.x,8,s.z-6];continue;}
  if(s.key==='xa_atl_street'){VIEWS[s.label+' lane']=[s.x-6,3.2,s.z+24,s.x+2,7,s.z];VIEWS[s.label+' above']=[s.x+22,30,s.z+34,s.x,4,s.z];continue;}
  const m=Math.max(D.w,D.h*.8);VIEWS[s.label+' portrait']=[s.x-m*.9,D.h*.45,s.z+D.d/2+m*1.25,s.x+m*.05,D.h*.38,s.z];
  VIEWS[s.label+' back']=[s.x+m*.8,D.h*.55,s.z-D.d/2-m*1.1,s.x,D.h*.42,s.z-D.d/2+1];
  /* inside (the interiors on): at eye height in the street floor, by the back wall, looking at the street door */
  const W=/^xa_atl_(poor|middle|rich)$/.exec(s.key);
  /* the roof stair's foot: behind the house's west corner, at eye height, looking at the back door off the foot's landing */
  if(W&&!(s.o&&s.o.frame)){const H=XATMOD.forDef(W[1],s.o?s.o.v|0:0),F=H.frame;if(F.stair){const xw=s.x+F.cx-F.W/2,zb=s.z+F.cz-F.D/2;
   VIEWS[s.label+' stair foot']=[xw-1.2,F.plinth+2.2,zb-5.5,xw+1.2,F.plinth+1.2,zb];}}
  if(W&&VERN.interiors&&s.o&&!s.o.frame&&(s.o.v|0)<2){const H=XATMOD.forDef(W[1],s.o.v|0),F=H.frame,y=F.plinth+1.6,zb=F.cz-F.D/2+.55;
   VIEWS[s.label+' inside']=[s.x+F.cx+F.W/2-.7,y,s.z+zb,s.x+F.cx-.3,F.plinth+1.1,s.z+F.cz+F.D/2];}}
 const cx=(X0+X1)/2,cz=(Z0+Z1)/2,span=Math.max(X1-X0,Z1-Z0);VIEWS['All Atitlan']=[cx+span*.42,span*.42,Z1+span*.12,cx,0,cz+span*.04];})();
