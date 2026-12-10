// ================================================================= 88y2. THE DESERT TIER'S OWN PACK
// The dz* MAT keys of extra/88t on the pack 'iziz-desert' (desert/materials.json, desert/tex/; build.py --desert inlines it as
// 88x2), kept apart from the kit's pack so the pages that carry that one do not carry the desert's maps. The modular sheet's
// 88y has bound the kit's pack and written the material records; the dz rows are written again here with their library set.
const VSHEET_MATLIB_DZ=KMAT.bindMat('iziz-desert',MAT,{tile:KMAT.ANCIENT_TILES});
(function dzMatRecords(){const recs={};
 for(const k in MAT){if(!/^dz/.test(k))continue;const m=MAT[k];if(!m||!m.isMeshStandardMaterial)continue;const L=m.userData.lib?KMAT.packed('iziz-desert',k):null;if(!L)continue;
  recs[k]={id:'iziz-desert.'+k,family:k,colour:'#'+m.color.getHexString(),scale:L.scale.slice(),tint:true,
   roughness:Math.min(1,m.roughness),metal:Math.min(1,m.metalness),specular:L.specular!=null?L.specular:.5,emissive:null,doubleSided:m.side===THREE.DoubleSide,
   breakup:L.breakup?L.breakup:null,lib:L.lib,bake:false,hook:vsheetMatHook(m,L),note:'library set '+L.lib+', tint keep '+(L.tint&&L.tint.keep)};}
 KMAT.adapter('iziz-desert',recs);const T=window._materials,D=KMAT.table('iziz-desert');   // 88y's table, extended in place (no second window._materials)
 T.records=T.records.filter(r=>!(r.name in recs)).concat(D.records);})();
