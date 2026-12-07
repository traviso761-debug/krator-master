// ================================================================= 88y. THE MODULAR SHEET'S MATERIAL LIBRARY
const VSHEET_MATLIB=KMAT.bindMat('iziz-vernacular',MAT,{tile:KMAT.ANCIENT_TILES});
function vsheetMatHook(m,L){const h=[];if(m.userData.uvK)h.push('world-uv');if(m.userData.lib&&L&&L.breakup)h.push('breakup');
 if(MAT.glass&&(m===MAT.glass||m.onBeforeCompile===MAT.glass.onBeforeCompile))h.push('glass');return h.length?h.join('+'):null;}
(function vsheetMatRecords(){const recs={};
 for(const k in MAT){const m=MAT[k];if(!m||!m.isMeshStandardMaterial)continue;const L=m.userData.lib?KMAT.packed('iziz-vernacular',k):null,K=m.userData.uvK||0;
  recs[k]={id:'iziz-vernacular.'+k,family:k,colour:'#'+m.color.getHexString(),scale:L?L.scale.slice():(K?[1/K,1/K]:[1,1]),tint:true,
   roughness:Math.min(1,m.roughness),metal:Math.min(1,m.metalness),specular:L&&L.specular!=null?L.specular:.5,
   emissive:m.emissive&&m.emissiveIntensity>0&&m.emissive.getHex()?'#'+m.emissive.getHexString():null,doubleSided:m.side===THREE.DoubleSide,
   breakup:L&&L.breakup?L.breakup:null,lib:L?L.lib:null,bake:!L&&!!m.map,hook:vsheetMatHook(m,L),
   note:L?'library set '+L.lib+', tint keep '+(L.tint&&L.tint.keep):(m.map?'procedural map':'untextured')};}
 KMAT.adapter('iziz-vernacular',recs);window._materials=KMAT.table('iziz-vernacular');})();
