// ================================================================= HOST — Climax Grove heat field (core/terrain 47, KTHERM; PLAN.md sections 4, 7)
// Merging thermal discs along the scale model's station-2 grove vent line (`[[-1200,-1200],[0,0],[1400,1400]]`, 92 degC, reach 140 m) plus two intersecting
// ring-fracture solfatara spurs so the 25-60 degC zones coalesce into a continuous Climax Cathedral Hearth Forest across the central valley floor.
const GH_SOIL=STATION_SITE.amb;
const GH_SPUR_A=[[-340,110],[-40,20],[290,-180]];
const GH_SPUR_B=[[-180,-310],[90,-60],[410,160]];
const GH_VENTS=[
 {id:'godshearth-grove-main',kind:'line',pts:GH_VLINE_CLIP,T:GH_LINE_V.T,reach:155,decay:2.2,name:'The climax grove fault fissure ('+GH_LINE_V.T+' degC)'},
 {id:'godshearth-grove-spur-a',kind:'line',pts:GH_SPUR_A,T:86,reach:135,decay:2.3,name:'Western obsidian-contact solfatara spur (86 degC)'},
 {id:'godshearth-grove-spur-b',kind:'line',pts:GH_SPUR_B,T:84,reach:130,decay:2.3,name:'Eastern cauldron-fissure spur (84 degC)'}
];
const THERM=KTHERM.create({soil:GH_SOIL,vents:GH_VENTS,detail:{amp:2.2,scale:.022,seed:8221},world:'godshearth-climaxgrove'});
const THERM_BOX=[-1150,-1150,1150,1150];
const THERM_F=THERM.bake({box:THERM_BOX,cell:4});
const GH_HEAT=(x,z)=>x>THERM_BOX[0]&&x<THERM_BOX[2]&&z>THERM_BOX[1]&&z<THERM_BOX[3]?KTHERM.fieldAt(THERM_F,x,z):GH_SOIL;
const GH_FUM=(function(){
 const out=[],lines=[GH_VLINE_CLIP,GH_SPUR_A,GH_SPUR_B];let k=0;
 lines.forEach(L=>{for(let i=0;i<L.length-1;i++){const a=L[i],b=L[i+1],len=Math.hypot(b[0]-a[0],b[1]-a[1]),n=Math.max(1,Math.round(len/85));
  for(let j=0;j<n;j++,k++){const t=(j+.5)/n,u=KRAND.unit(KRAND.hash(8222,k,1))-.5,nx=-(b[1]-a[1])/len,nz=(b[0]-a[0])/len;
   out.push({x:a[0]+(b[0]-a[0])*t+nx*u*16,z:a[1]+(b[1]-a[1])*t+nz*u*16});}}});
 return out;
})();
GH_FUM.forEach(f=>REGISTER({name:'A solfatara fumarole in the climax grove (86-92 degC)',x:f.x,z:f.z,y:landH(f.x,f.z)-2,r:9,h:6,
 tags:{hazard:{kind:'heat',danger:.58,falloff:'linear',shape:{type:'cyl',r:7,h:4}}}}));
