// TARGET: keepwell — the page's views: the house from the street, from above, from the pass road; each part from its front; the
// cuts from above; the Command from the core's court. No apostrophe or colon in a view's name.
const VIEWS={};
{const P=KW_PLAN,pc=P.precinct,cx=(pc.x0+pc.x1)/2,cz=(pc.z0+pc.z1)/2,W=pc.x1-pc.x0;
 VIEWS['Opening']=[cx-W*.35,W*.28,pc.z1+W*.42,cx,6,cz];
 VIEWS['Overview']=[cx+W*.05,W*.75,pc.z1+W*.55,cx,0,cz-10];
 VIEWS['From the street']=[0,1.7,pc.z1+30,0,8,pc.z1-20];
 VIEWS['From the pass road']=[pc.x1+60,14,cz+20,cx,8,cz];
 const cm=P.parts.command;VIEWS['The Command from the court']=[cm.x+6,1.7,P.parts.core.H.frame.chapter.inner.cz,cm.x,14,cm.z];
 VIEWS['The Assembly Drum']=[0,2,P.parts.core.H.frame.chapter.inner.z1-2,0,9,P.parts.core.H.frame.chapter.drum.z];
 for(const S of SITES){if(!S.part)continue;const b=P.boxes[S.part],w=b.x1-b.x0,d=b.z1-b.z0,m=Math.max(w,d),x=(b.x0+b.x1)/2,dz=S.z-P.parts[S.part].z,z=(b.z0+b.z1)/2+dz;
  if(S.cut)VIEWS[S.label+' above']=[x+w*.1,m*.85+8,z+d*.55,x,0,z];else VIEWS[S.label+' portrait']=[x-m*.6,m*.35+6,z+d/2+m*.75,x,4,z];}}
