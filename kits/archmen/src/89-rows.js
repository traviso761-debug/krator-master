// ================================================================= THE SHEET: the kit's rows (front +z toward the camera)
// One row a ground: the strand's cone houses, the plateau's compounds, tower houses and shell domes, the lakes' platform houses,
// commoner to chief; then a row of the poor (beehive huts on each ground), the struggling and the abandoned.
const TITLE=KIT.title;
const amV=(key,n,o)=>Array.from({length:n},(_,v)=>({key,o:Object.assign({v},o||{})}));
const FAMILIES=[
 {name:'Strand: cone houses under tall thatch, the carved spire through the peak (Kanak)',
  keys:[].concat(amV('am-strand-commoner',3,{frame:'cone',state:'thriving'}),amV('am-strand-lineage',2,{state:'thriving'}),amV('am-strand-chief',2))},
 {name:'Laterite plateau: red compounds, tower houses and ribbed shell domes (West Africa)',
  keys:[].concat(amV('am-laterite-commoner',2,{frame:'compound',state:'thriving'}),[{key:'am-laterite-commoner',o:{v:2,frame:'dome',state:'thriving'}}],
   amV('am-laterite-lineage',2,{frame:'compound',state:'thriving'}),[{key:'am-laterite-lineage',o:{v:2,frame:'tower',state:'thriving',work:'herder'}}],amV('am-laterite-chief',2))},
 {name:'Rift lakes: oval na on rubble platforms faced with travertine, round a patio (Maya)',
  keys:[].concat(amV('am-lake-commoner',3,{frame:'apse',state:'thriving'}),amV('am-lake-lineage',2,{state:'thriving'}),amV('am-lake-chief',2))},
 {name:'The poor, the struggling and the abandoned: beehive huts, patched thatch, fallen roofs',
  keys:[{key:'am-strand-commoner',o:{v:10,frame:'beehive',state:'thriving'}},{key:'am-laterite-commoner',o:{v:10,frame:'beehive',state:'thriving'}},
   {key:'am-lake-commoner',o:{v:10,frame:'beehive',state:'thriving'}},{key:'am-strand-commoner',o:{v:11,frame:'cone',state:'struggling'}},
   {key:'am-lake-commoner',o:{v:11,frame:'apse',state:'struggling'}},{key:'am-strand-commoner',o:{v:12,frame:'cone',state:'abandoned'}},
   {key:'am-laterite-commoner',o:{v:12,frame:'compound',state:'abandoned'}},{key:'am-lake-commoner',o:{v:12,frame:'apse',state:'abandoned'}}]},
 {name:'The shared buildings: the great house and its avenue, the council shade, granaries, shrines, the canoe shed, the greenstone workshop, the refuge mound',
  keys:AMF_DEFS.map(key=>({key,o:{}}))}
];
