// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/beacon.js: the Beacon, the Order of the Beacon's head house (settlements/beacon, dist/beacon.html). Its
// buildings' interiors are the Qiblai kit's types (90w-bc-interiors.js, B8), each planned on its building's shell at load and
// placed as the group 'interior:<id>': BC_IX.T holds each (its plan, its group).
window.ASBUILT_XA={name:'The Beacon (the Order of the Beacon\'s head house)',
 lots:()=>{const T=(typeof BC_IX!=='undefined'&&BC_IX.T)||{};return Object.keys(T).filter(id=>T[id]&&T[id].plan&&T[id].G).map(id=>({unit:id,key:'bc.'+id,plan:T[id].plan,G:T[id].G}));},
 unitName:u=>{const B=(typeof BC_IX!=='undefined'&&BC_IX.buildings||[]).find(b=>b.id===u);return B?(B.kind?u+' ('+B.kind+')':u):u;}};
