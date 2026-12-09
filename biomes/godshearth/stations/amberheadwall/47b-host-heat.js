// ================================================================= HOST — Amber Headwall heat field (`amberheadwall`; PLAN.md sections 2, 7)
const GH_SOIL=STATION_SITE.amb;
const GH_VENTS=[
 {id:'godshearth-ringfault-line',kind:'line',pts:GH_RING_LINE,T:88,reach:118,decay:2.3,name:'Northern ring-fault cliff-foot solfatara fissure (88 degC)'},
 {id:'godshearth-plunge-vent',kind:'point',x:-12,z:-205,T:86,reach:85,decay:2.4,name:'Cliff-foot plunge cauldron hot vent (86 degC)'}
];
const THERM=KTHERM.create({soil:GH_SOIL,vents:GH_VENTS,detail:{amp:1.8,scale:.022,seed:8321},world:'godshearth-amberheadwall'});
const THERM_BOX=[-850,-520,850,320];
const THERM_F=THERM.bake({box:THERM_BOX,cell:4});
const GH_HEAT=(x,z)=>x>THERM_BOX[0]&&x<THERM_BOX[2]&&z>THERM_BOX[1]&&z<THERM_BOX[3]?KTHERM.fieldAt(THERM_F,x,z):GH_SOIL;
const GH_FUM=(function(){
 const out=[];let k=0;
 for(let i=0;i<GH_RING_LINE.length-1;i++){const a=GH_RING_LINE[i],b=GH_RING_LINE[i+1],L=Math.hypot(b[0]-a[0],b[1]-a[1]),n=Math.max(1,Math.round(L/80));
  for(let j=0;j<n;j++,k++){const t=(j+.5)/n,u=KRAND.unit(KRAND.hash(8322,k,1))-.5,nx=-(b[1]-a[1])/L,nz=(b[0]-a[0])/L;
   out.push({x:a[0]+(b[0]-a[0])*t+nx*u*14,z:a[1]+(b[1]-a[1])*t+nz*u*14});}}
 return out;
})();
GH_FUM.forEach(f=>REGISTER({name:'A ring-fault cliff-foot fumarole (88 degC)',x:f.x,z:f.z,y:landH(f.x,f.z)-2,r:9,h:6,
 tags:{hazard:{kind:'heat',danger:.55,falloff:'linear',shape:{type:'cyl',r:7,h:4}}}}));
