/* TARGET: temples — views over the modular temples' rows (added to the sheet's VIEWS, 90-vsheet-scene.js, after its rows are laid
   out): for each row its town temples and its chapels from in front and to one side ('<row> temples', '<row> chapels'), the
   whole row ('<row> three quarter'), each temple alone ('<label> portrait'), and one over every row ('All Orders'). */
(function(){let X0=Infinity,X1=-Infinity,Z0=Infinity,Z1=-Infinity;
 const over=(S,name,k)=>{if(!S.length)return;let x0=Infinity,x1=-Infinity,h=0;const z=S[0].z;
  for(const s of S){const D=VERN.defs[s.key];x0=Math.min(x0,s.x-D.w/2);x1=Math.max(x1,s.x+D.w/2);h=Math.max(h,D.h);}
  const cx=(x0+x1)/2,span=x1-x0;VIEWS[name]=[cx-span*k[0],h*k[1]+span*k[2],z+span*k[3],cx+span*.04,h*.26,z-6];return[x0,x1,z];};
 for(const row of SHEET_ROWS){const S=SITES.filter(s=>Math.abs(s.z-row.z)<1);
  const b=over(S,row.family+' three quarter',[.30,.75,.10,.42]);if(b){X0=Math.min(X0,b[0]);X1=Math.max(X1,b[1]);Z0=Math.min(Z0,b[2]-30);Z1=Math.max(Z1,b[2]+30);}
  over(S.filter(s=>s.key==='xa_temple_town'),row.family+' temples',[.22,.5,.13,.66]);
  over(S.filter(s=>s.key==='xa_temple_chapel'),row.family+' chapels',[.5,.55,.2,.8]);}
 /* one temple, from its front corner and above the door: '<label> portrait' */
 for(const s of SITES){const T=VERN.defs[s.key],H=T.h,W=s.key==='xa_temple_town'?24:15;if(s.label)VIEWS[s.label+' portrait']=[s.x-W*1.05,H*.42,s.z+W*1.5,s.x+W*.05,H*.26,s.z-W*.25];}
 const cx=(X0+X1)/2,cz=(Z0+Z1)/2,span=Math.max(X1-X0,Z1-Z0);VIEWS['All Orders']=[cx+span*.42,span*.42,Z1+span*.12,cx,0,cz+span*.04];})();
