/* ================================================================= PF-02 TEI LETE: the rovers' sheet rows (89k, build.py --rovers)
   [G data]. The rovers' page lays out KRMOD alone, in place of the sheet's src/89-rows.js: the cove's pieces, the houses by
   standing and stage, and the whole cove (established; a foothold and a shattered cove beside it). Front +z toward the camera. */
const TITLE=KIT.title+': Tei Lete, the Red Tails\' cove (PF-02)';
const krV=(key,n,o,v0)=>Array.from({length:n},(_,i)=>({key,o:Object.assign({v:(v0||0)+i},o||{})}));
const FAMILIES=[
 {name:'The cove\'s pieces: chart house, pile store, ransom cage, tar works, ancestor shrine',
  keys:['kr-chart-house','kr-store','kr-cage','kr-tar-works','kr-ancestor']},
 {name:'On the water: the root berth, the pass boom, the offering raft; the mast tree; the careening spit',
  keys:['kr-root-berth','kr-pass-boom','kr-offering-raft','kr-mast-tree','kr-careen']},
 {name:'The houses: oars (huts, longhuts), hands (uma, twin), the kapitan (clan house, rank 3)',
  keys:[].concat(krV('kr-mod-oar',2,{frame:'hut'}),krV('kr-mod-oar',1,{frame:'longhut'},2),krV('kr-mod-hand',1,{frame:'uma'}),krV('kr-mod-hand',1,{frame:'twin'},1),
   [{key:'kr-mod-kapitan',o:{v:0}}])},
 {name:'By stage: a foothold\'s new huts, a surge\'s patched longhut, a shattered band\'s abandoned houses',
  keys:[{key:'kr-mod-oar',o:{v:10,stage:'foothold',frame:'hut',state:'new'}},{key:'kr-mod-oar',o:{v:11,stage:'surge',frame:'longhut',state:'patched'}},
   {key:'kr-mod-hand',o:{v:12,stage:'shattered'}},{key:'kr-mod-oar',o:{v:13,stage:'shattered',frame:'longhut'}}]},
 {name:'The whole cove, laid from one KCAMP.pirateCove record (established)',keys:['kr-cove']}
];
