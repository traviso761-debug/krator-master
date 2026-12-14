/* ================================================================= ISLANDERS: the modular sheet's rows (89m, build.py --modular)
   [G data]. The modular page lays out the ISMOD houses alone, in place of the sheet's src/89-rows.js: a West village, a
   Kautoan street (rank 1 to 3), the poor of both styles, Hook's strand over the water (boats turned to houses), a mixed
   street, a West house before and after it grows by a bay, and the worn, patched and abandoned. Front +z toward the camera. */
const TITLE=KIT.title+': modular houses';
const ismV=(key,n,o,v0)=>Array.from({length:n},(_,i)=>({key,o:Object.assign({v:(v0||0)+i},o||{})}));
const FAMILIES=[
 {name:'West village: rumah, Batak houses, tongkonan',
  keys:[].concat(ismV('is-mod-west-middle',2,{frame:'rumah',state:'kept'}),ismV('is-mod-west-middle',2,{frame:'batak',state:'kept'},2),
   ismV('is-mod-west-middle',2,{frame:'tongkonan',state:'new',trade:'carver'},4))},
 {name:'West rich: rumah gadang and great tongkonan; a gadang before and after it grows by a bay',
  keys:[].concat(ismV('is-mod-west-rich',2,{frame:'gadang',state:'kept'}),[{key:'is-mod-west-rich',o:{v:3,frame:'tongkonan',state:'new'}}],
   [{key:'is-mod-west-rich',o:{v:5,frame:'gadang',state:'new',bays:5}},{key:'is-mod-west-rich',o:{v:5,frame:'gadang',state:'new',bays:6}}])},
 {name:'Kautoa street: uma, hipped houses, twin peaks, clan houses (rank 1 to 3)',
  keys:[].concat(ismV('is-mod-east-middle',2,{frame:'uma',state:'kept',rank:1}),ismV('is-mod-east-middle',2,{frame:'hipped',state:'kept'},2),
   [{key:'is-mod-east-middle',o:{v:4,frame:'twin',state:'kept',rank:2}},{key:'is-mod-east-middle',o:{v:5,frame:'clan',state:'new',rank:2,trade:'weaver'}}])},
 {name:'Kautoa rich: noble compounds, great clan houses, twin peaks',
  keys:[{key:'is-mod-east-rich',o:{v:0,frame:'compound',state:'new',rank:3}},{key:'is-mod-east-rich',o:{v:1,frame:'clan',state:'kept',rank:3}},{key:'is-mod-east-rich',o:{v:2,frame:'twin',state:'kept',rank:2}}]},
 {name:'The poor of both styles: huts and shared longhuts, scrap on the roofs',
  keys:[].concat(ismV('is-mod-west-poor',2,{frame:'hut',state:'kept'}),ismV('is-mod-west-poor',1,{frame:'longhut',state:'worn',scrap:.8},2),
   ismV('is-mod-east-poor',2,{frame:'hut',state:'kept'}),ismV('is-mod-east-poor',1,{frame:'longhut',state:'patched'},2))},
 {name:'Hook: the Strand over the shallows, boats turned to houses',
  keys:[].concat(ismV('is-mod-west-poor-water',3,{frame:'hull',state:'kept',trade:'fisher'}),ismV('is-mod-west-poor-water',1,{frame:'hut',state:'worn',trade:'fisher'},3),
   [{key:'is-mod-west-middle',o:{v:20,frame:'rumah',setting:'water',state:'kept',trade:'fisher'}}])},
 {name:'A mixed street: West and Kautoan houses side by side (core/modhouse style mixed)',
  keys:[].concat(ismV('is-mod-west-middle',2,{frame:'rumah',setting:'shore'},30),ismV('is-mod-east-middle',2,{frame:'uma',setting:'shore'},30))},
 {name:'The worn, the patched and the abandoned',
  keys:[{key:'is-mod-west-middle',o:{v:40,frame:'rumah',state:'worn'}},{key:'is-mod-east-middle',o:{v:40,frame:'uma',state:'patched'}},
   {key:'is-mod-west-poor',o:{v:40,frame:'hut',state:'abandoned'}},{key:'is-mod-east-poor',o:{v:41,frame:'longhut',state:'abandoned'}},{key:'is-mod-west-middle',o:{v:42,frame:'rumah',state:'abandoned'}}]}
];
