// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/azure-dream.js: Grēṭ-Āil, the Order of the Azure Dream's head monastery (settlements/azure-dream,
// dist/azure-dream.html: the isle). Its buildings are walked into on demand (targets/isle/90ai-ad-interiors.js): each building
// type planned once in its own frame and cloned to its lots as the camera comes within 40 m. The trigger builds every type
// and places every lot (AD_IX.buildType, AD_IX.place: what the frame hook does near the camera), and the great monastery's
// own rooms (90aj: window._adGreat.buildAll(), recorded rooms in world metres, kept by the furnishRoom hook).
window.ASBUILT_XA={name:'Grēṭ-Āil (the Order of the Azure Dream\'s head monastery)',
 trigger:()=>{if(typeof AD_IX!=='undefined'){Object.values(AD_IX.types).forEach(t=>AD_IX.buildType(t));AD_IX.lots.forEach(L=>{if(!L.G)AD_IX.place(L);});}
  if(window._adGreat&&window._adGreat.buildAll)window._adGreat.buildAll();},
 lots:()=>typeof AD_IX==='undefined'?[]:AD_IX.lots.filter(L=>L.G&&AD_IX.types[L.tk]&&AD_IX.types[L.tk].T).map(L=>({unit:L.id,key:L.p.key,plan:AD_IX.types[L.tk].T.plan,G:L.G})),
 unitName:u=>u};
