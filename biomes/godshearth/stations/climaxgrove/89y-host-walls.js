// ================================================================= HOST — Climax Grove caldera walls (`climaxgrove`; PLAN.md section 1)
const GH_WALLS=(function(){if(new URLSearchParams(location.search).get('walls')==='0')return null;
 const NA=360,D0=14000,D1=110000,DS=2000,ND=Math.floor((D1-D0)/DS)+1,EYE=3,R0=14600,RK=.012;
 const L=a=>a.map(v=>Math.pow(v/255,2.2)),m=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t);
 const TURF=L([104,108,62]),SCREE=L([108,92,72]),BASALT=L([36,34,38]),BEAD=L([218,108,34]),PALAG=L([178,124,54]),ICE=L([236,242,248]),LAKE=L([44,116,124]),HZ=[HAZE.r,HAZE.g,HAZE.b];
 const pos=new Float32Array(NA*ND*3),col=new Float32Array(NA*ND*3),idx=[];
 for(let ia=0;ia<NA;ia++){const a=ia/NA*TAU,ca=Math.cos(a),sa=Math.sin(a);
  for(let k=0;k<ND;k++){const d=D0+k*DS,x=ca*d,z=sa*d,H=GH_MH(x,z),abs=H+GH_DATUM,wet=GH_MWET(x,z),R=R0+RK*(d-D0),o=(ia*ND+k)*3;
   pos[o]=ca*R;pos[o+1]=EYE+(H-EYE)*R/d;pos[o+2]=sa*R;
   const g=Math.abs(GH_MH(x+DS,z)-GH_MH(x-DS,z))+Math.abs(GH_MH(x,z+DS)-GH_MH(x,z-DS)),steep=smooth(260,1250,g);
   let c=wet?LAKE:m(TURF,SCREE,smooth(3950,4600,abs));
   if(!wet){
    c=m(c,BASALT,Math.max(smooth(4450,5300,abs),steep*.86));
    const band1=smooth(.62,.92,Math.abs(Math.sin(abs/135+a*1.5))),band2=smooth(.68,.95,Math.abs(Math.sin(abs/82-a*.8)));
    c=m(c,PALAG,.38*smooth(4200,5100,abs)*band2);
    c=m(c,BEAD,.58*smooth(4400,5800,abs)*band1*(.45+.55*steep));
    c=m(c,ICE,smooth(5850,6420,abs)*(1-.48*steep));
   }
   c=m(c,HZ,clamp(.14+.46*(1-Math.exp(-(d-D0)/52000)),0,.68));
   col[o]=c[0];col[o+1]=c[1];col[o+2]=c[2];}}
 for(let ia=0;ia<NA;ia++){const ib=(ia+1)%NA;for(let k=0;k<ND-1;k++){const a=ia*ND+k,b=ib*ND+k;idx.push(a,b,a+1,b,b+1,a+1);}}
 const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(pos,3));geo.setAttribute('color',new THREE.BufferAttribute(col,3));geo.setIndex(idx);geo.computeVertexNormals();
 const mat=new THREE.MeshLambertMaterial({vertexColors:true,fog:false,side:THREE.DoubleSide});mat.userData.farField=true;mat.userData.noSnow=true;mat.customProgramCacheKey=()=>'godshearth-walls';
 const mesh=new THREE.Mesh(geo,mat);mesh.frustumCulled=false;mesh.userData.host=true;mesh.userData.farField=true;mesh.userData.probeSkip=true;mesh.userData.noSnow=true;
 mesh.userData.inspectLabel='The caldera\'s ring-fault walls (3.6 km west headwall, tibasalt & Pele\'s-Amber horizons)';scene.add(mesh);
 tick(()=>{mesh.position.x=camera.position.x;mesh.position.z=camera.position.z;});
 const top=[0,1,2,3].map(qd=>{let best={H:-1e9};for(let ia=qd*90;ia<qd*90+90;ia++)for(let k=0;k<ND;k++){const a=ia/NA*TAU,d=D0+k*DS,H=GH_MH(Math.cos(a)*d,Math.sin(a)*d);
  if(H>best.H)best={H,d,az:ia};}return{abs:Math.round(best.H+GH_DATUM),km:Math.round(best.d/1000),az:best.az,deg:+(Math.atan2(best.H-EYE,best.d)*180/Math.PI).toFixed(2)};});
 window._walls={tris:idx.length/3,top};
 return{mesh,top,tris:idx.length/3};})();
