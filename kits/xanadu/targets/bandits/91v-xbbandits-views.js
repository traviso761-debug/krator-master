/* TARGET: bandits - views over the Black Ninth's rows (added to the sheet's VIEWS, 90-vsheet-scene.js, after its rows are laid out):
   each row whole ('<row> three quarter'), each house from its front corner ('<label> portrait'), the towers from below and afar
   ('<label> from the yard', '<label> afar'), each house's ground storey from inside ('<label> inside'), and one over every row ('All Black Ninth'). */
(function(){let X0=Infinity,X1=-Infinity,Z0=Infinity,Z1=-Infinity;
 for(const row of SHEET_ROWS){const S=SITES.filter(s=>Math.abs(s.z-row.z)<1);if(!S.length)continue;let x0=Infinity,x1=-Infinity,h=0;
  for(const s of S){const D=VERN.defs[s.key];x0=Math.min(x0,s.x-D.w/2);x1=Math.max(x1,s.x+D.w/2);h=Math.max(h,D.h);}
  const cx=(x0+x1)/2,span=x1-x0;VIEWS[row.family+' three quarter']=[cx-span*.28,h*.7+span*.12,row.z+span*.42,cx+span*.04,h*.3,row.z-4];
  X0=Math.min(X0,x0);X1=Math.max(X1,x1);Z0=Math.min(Z0,row.z-30);Z1=Math.max(Z1,row.z+30);}
 for(const s of SITES){if(!s.label)continue;const D=VERN.defs[s.key];
  if(s.key==='xa_xb_monastery'){VIEWS[s.label+' from the gate']=[s.x+6,3,s.z+D.d/2+26,s.x,12,s.z];VIEWS[s.label+' court']=[s.x-20,9,s.z+40,s.x+14,6,s.z+10];VIEWS[s.label+' above']=[s.x+90,80,s.z+120,s.x,0,s.z];continue;}
  if(s.key==='xa_xb_hq'){VIEWS[s.label+' from the gate']=[s.x+10,4,s.z+60,s.x-10,10,s.z-40];VIEWS[s.label+' above']=[s.x+70,90,s.z+110,s.x,0,s.z-20];continue;}
  if(s.key==='xa_xb_tower'){VIEWS[s.label+' from the yard']=[s.x-8,1.7,s.z+D.d/2+6,s.x,16,s.z];VIEWS[s.label+' afar']=[s.x-40,14,s.z+D.d/2+46,s.x,14,s.z];
   /* hollow (88xd): the nave from its door, the shaft's foot, the Abbot's hall at the top (the plinth 2.23 m, the top storey 35.8 m over it) */
   VIEWS[s.label+' nave']=[s.x+5,3.9,s.z+16,s.x-2,4.6,s.z-14];VIEWS[s.label+' foot']=[s.x+5,3.9,s.z-17.5,s.x-3,4.5,s.z-30];
   VIEWS[s.label+' top']=[s.x+4,39.7,s.z-19.6,s.x-3,38.9,s.z-28];continue;}
  const m=Math.max(D.w*.7,D.h*.8);VIEWS[s.label+' portrait']=[s.x-m*.8,D.h*.45,s.z+D.d/2+m*1.1,s.x+m*.05,D.h*.3,s.z];
  VIEWS[s.label+' inside']=[s.x+.4,1.75,s.z+1.0,s.x-.6,.9,s.z-3];}   /* the ground storey from just inside its front wall (the interiors, XB4) */
 const cx=(X0+X1)/2,cz=(Z0+Z1)/2,span=Math.max(X1-X0,Z1-Z0);VIEWS['All Black Ninth']=[cx+span*.42,span*.42,Z1+span*.12,cx,0,cz+span*.04];})();
