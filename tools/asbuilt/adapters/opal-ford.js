// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/opal-ford.js: Ōpal-Phōrḍ, the Iridescent Order's house (settlements/opal-ford, dist/opal-ford.html). Its
// buildings are walked into on demand (targets/town/90s-of-interiors.js, OF_IX), as Grēṭ-Āil's are (azure-dream.js): each building
// type planned once in its own frame (kits/qiblai qnIxType: planBuilding, furnishRoom) and cloned to its lots as the camera comes
// near. The trigger builds every type and places every lot. The blueprint's room plan (iridescent/BLUEPRINT.md) is not followed
// room by room: the kit's planner lays each building's rooms from its programme, so this reads what the planner laid.
window.ASBUILT_XA={name:'Ōpal-Phōrḍ (the Iridescent Order\'s house)',
 trigger:()=>{if(typeof OF_IX!=='undefined'){Object.values(OF_IX.types).forEach(t=>OF_IX.buildType(t));OF_IX.lots.forEach(L=>{if(!L.G)OF_IX.place(L);});}},
 lots:()=>typeof OF_IX==='undefined'?[]:OF_IX.lots.filter(L=>L.G&&OF_IX.types[L.tk]&&OF_IX.types[L.tk].T).map(L=>({unit:L.id,key:L.p.key,plan:OF_IX.types[L.tk].T.plan,G:L.G})),
 unitName:u=>u,
 // the town's walls stand in Xanadu's chunk groups (chunk:order:4, :5) and are hidden until the camera comes near them:
 // read them hidden or not (the first run, 2026-12-08, indexed the ground alone and called every room floorless)
 indexHidden:true};
