// ================================================================= HOST — the flora library's views, its negatives' points (from station 5's)
const VIEWS={
 'The stand':(function(){const x=-120,z=WF.zs(-120)+160;return[x,gh(x,z,3),z,x+GX*160,gh(x+GX*160,z+GZ*160,12),z+GZ*160];})(),
 'The library at the origin':[26,gh(0,0,9),26,0,gh(0,0,4),0],
 'From afar':look(-500,-500,160,0,0,40),
};
/* the sheet (94f): a view down each row, the heroes first, from in front of its first plant */
{const L=FLORALIB,Y=STAGE.datum+400;
 L.rows.forEach((key,r)=>{if(!key)return;const z=L.SZ+r*L.GAP,S=key==='floor'?null:EHIGH.byKey[key],h=S?S.H[1]:2;
  VIEWS['Sheet '+(S?S.key:'floor row '+r)]=[L.SX-1.2*h-12,Y+.55*h+2,z-.9*h-10,L.SX+1.5*L.GAP,Y+.4*h,z];});}
const NEG={wet:(function(){const x=-300,z=WF.zs(x);return[x,WF.bedH(x)-1.2,z];})(),
 cliff:(function(){let bx=0,bz=0,bs=-1;for(let z=-560;z<=560;z+=8)for(let x=-560;x<=560;x+=8){const s=FIELD.slope(x,z)*FIELD.rock(x,z);if(s>bs){bs=s;bx=x;bz=z;}}return[bx,bz];})(),
 env:[[0,0],[-300,WF.zs(-300)+100],[300,WF.zs(300)-100]]};
STAGE.checks=[];
STAGE.negatives=[];
