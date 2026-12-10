// ================================================================= HOST — Spillway Gorge heat field (`xanaduspill`; PLAN.md sections 2, 7)
const GH_SOIL=STATION_SITE.amb;
const GH_VENTS=[
 {id:'godshearth-spill-east',kind:'line',pts:GH_EAST_LINE,T:90,reach:108,decay:2.3,name:'East spillway bench solfatara fissure (90 degC)'},
 {id:'godshearth-spill-west',kind:'line',pts:GH_WEST_LINE,T:87,reach:104,decay:2.3,name:'West spillway bench solfatara fissure (87 degC)'}
];
const THERM=KTHERM.create({soil:GH_SOIL,vents:GH_VENTS,detail:{amp:1.8,scale:.022,seed:8421},world:'godshearth-xanaduspill'});
const THERM_BOX=[-520,-620,520,620];
const THERM_F=THERM.bake({box:THERM_BOX,cell:4});
const GH_HEAT=(x,z)=>x>THERM_BOX[0]&&x<THERM_BOX[2]&&z>THERM_BOX[1]&&z<THERM_BOX[3]?KTHERM.fieldAt(THERM_F,x,z):GH_SOIL;
const GH_FUM=(function(){
 const out=[],lines=[GH_EAST_LINE,GH_WEST_LINE];let k=0;
 lines.forEach(L=>{for(let i=0;i<L.length-1;i++){const a=L[i],b=L[i+1],len=Math.hypot(b[0]-a[0],b[1]-a[1]),n=Math.max(1,Math.round(len/80));
  for(let j=0;j<n;j++,k++){const t=(j+.5)/n,u=KRAND.unit(KRAND.hash(8422,k,1))-.5,nx=-(b[1]-a[1])/len,nz=(b[0]-a[0])/len;
   out.push({x:a[0]+(b[0]-a[0])*t+nx*u*12,z:a[1]+(b[1]-a[1])*t+nz*u*12});}}});
 return out;
})();
GH_FUM.forEach(f=>REGISTER({name:'A spillway gorge-bench fumarole (87-90 degC)',x:f.x,z:f.z,y:landH(f.x,f.z)-2,r:9,h:6,
 tags:{hazard:{kind:'heat',danger:.55,falloff:'linear',shape:{type:'cyl',r:7,h:4}}}}));
