// TARGET: halls — the page's views: the chapter from the street, from above, its forecourt, its court and drum, the tower and
// its signal mast; each cut from above. All found from the sites the rows laid. No apostrophe or colon in a view's name.
const VIEWS={};
{const S0=SITES[0],z=S0.z;
 VIEWS['Opening']=[-34,16,z+44,0,5,z-6];
 VIEWS['Overview']=[-70,80,z+60,0,0,ROWZ[ROWZ.length-1]/2];
 VIEWS['The gate from the street']=[3,1.7,z+34,0,4.5,z+10];
 VIEWS['The forecourt and the front gallery']=[-6,1.7,z+15,3,4.8,z+6];
 VIEWS['The court and the drum']=[9,12,z+2,-2,5,z-14];
 VIEWS['The tower and the signal mast']=[-40,14,z-50,-15,12,z-27];
 VIEWS['The tower from the court']=[8,5,z-19,-15,11,z-27];
 VIEWS['The chapterhouse from above']=[24,46,z+22,0,0,z-10];
 for(const S of SITES){if(!S.cut)continue;VIEWS['The '+S.cut+' cut from above']=[14,44,S.z+24,0,0,S.z-10];}}
