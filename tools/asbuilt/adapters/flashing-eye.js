// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/flashing-eye.js: the Red Monastery, the Order of the Flashing Eye's head house (settlements/flashing-eye,
// dist/flashing-eye.html). Every building FE_ROOMS lists (src/32-fe-rooms.js) is a Qiblai kit type planned on its shell
// (targets/cone/90fk-fe-interiors.js): some at load, the rest as the camera comes near; FE_IX.buildAll() builds them all (as
// verify.py does). FE_IX.T holds each (its plan, its group 'interior:<id>').
window.ASBUILT_XA={name:'The Red Monastery (the Order of the Flashing Eye)',
 trigger:()=>{if(typeof FE_IX!=='undefined'&&FE_IX.buildAll)FE_IX.buildAll();},
 lots:()=>{const T=(typeof FE_IX!=='undefined'&&FE_IX.T)||{};return Object.keys(T).filter(id=>T[id]&&T[id].plan&&T[id].G).map(id=>({unit:id,key:'fe.'+id,plan:T[id].plan,G:T[id].G}));},
 unitName:u=>{const B=(typeof FE_IX!=='undefined'&&FE_IX.buildings||[]).find(b=>b.id===u);return B&&B.name?B.name:u;}};
