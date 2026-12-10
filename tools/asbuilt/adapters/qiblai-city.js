// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/qiblai-city.js: Qiblai, the city (settlements/qiblai, dist/qiblai.html). Every lot building's interior is
// walked into on demand (targets/city/90u-qc-lot-interiors.js, QC_LIX), as Grēṭ-Āil's are (azure-dream.js): each building type
// planned once in its own frame (kits/qiblai qnIxType) and cloned to its lots near the camera. The trigger builds every type and
// places every lot, and opens the four walk-in rooms of 90t (QC_IX: a monastery's hall, the Hall of the Decree, a hostel), whose
// rooms the furnishRoom hook keeps in world metres. A large page: run with --index-per-unit.
window.ASBUILT_XA={name:'Qiblai (the city)',
 trigger:()=>{if(typeof QC_LIX!=='undefined'){Object.values(QC_LIX.types).forEach(t=>QC_LIX.buildType(t));QC_LIX.lots.forEach(L=>{if(!L.G)QC_LIX.place(L);});}
  if(typeof QC_IX!=='undefined'&&QC_IX.buildAll)QC_IX.buildAll();},
 lots:()=>typeof QC_LIX==='undefined'?[]:QC_LIX.lots.filter(L=>L.G&&QC_LIX.types[L.tk]&&QC_LIX.types[L.tk].T).map(L=>({unit:L.id,key:L.p.key,plan:QC_LIX.types[L.tk].T.plan,G:L.G})),
 unitName:u=>u,
 // the city's chunk groups are hidden away from the camera, as Opal Ford's: read them anyway (xanadu.base.js indexHidden; the
 // first runs read 196 lots as unbuilt, 2026-12-08)
 indexHidden:true};
