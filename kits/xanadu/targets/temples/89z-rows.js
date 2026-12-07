// TARGET: temples — the modular temples' sheet (build.py --temples: dist/xanadu-temples.html; PLAN-MODULAR-TEMPLES.md), laid out
// by kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z) toward the camera. A row an Order (and one for no Order): two
// chapels and three town temples. A column is one seed (o.v), so down a column the eight Orders are siblings: the same draw,
// each Order's predisposition and dress. The bodies are solid (the rooms and their furniture are step T3), every door locked.
const XT_ROW=(order,label)=>({family:label,keys:[0,1].map(v=>({key:'xa_temple_chapel',o:{v,order},label:label+' chapel '+(v+1)}))
 .concat([0,1,2].map(v=>({key:'xa_temple_town',o:{v,order},label:label+' temple '+(v+1)})))});
const SHEET={title:'Xanadu — Modular Temples',build:'xanadu-temples',ground:'xMeadow',groundRepeat:400,haze:.00042,exposure:1.05,gap:5,
 owns:k=>k==='xa_temple_chapel'||k==='xa_temple_town'||k==='xa_temple_grand'||k==='xa_temple_hall'||k==='xa_temple_grand_hall'||k==='xa_order_house'||k==='xa_order_house_hall',
 panes:['vWinClear','vWinLit','xStainedB','xFrostedB','xGlass'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[XT_ROW(null,'No Order')].concat(XORDER.list.map(O=>XT_ROW(O.key,O.colour+' Order'))).concat([
  /* the plans and the crowns the rows above happen not to draw, forced, so every part's drawer is on the page */
  {family:'Plans and crowns',keys:[{key:'xa_temple_town',o:{v:3,plan:'axial',crown:'gyaphib3'},label:'Three gilt tiers'},
   {key:'xa_temple_town',o:{v:4,plan:'tower',crown:'conical'},label:'Conical roof'},
   {key:'xa_temple_town',o:{v:5,plan:'stacked',crown:'gyaphib3'},label:'Stacked plan'},
   {key:'xa_temple_chapel',o:{v:3,plan:'tower',crown:'conical',order:'violet'},label:'Chapel tower'},
   /* in Qiblai no dome: the Azure Dream's chapel there takes its second choice (the plan asked for is refused) */
   {key:'xa_temple_chapel',o:{v:4,plan:'domed',order:'blue',site:'qiblai'},label:'Qiblai chapel'}]},
  /* the halls: the nave and the sanctum of each row's first town temple (the same record: o.v 0), closed and furnished, and
     again with the ceilings and the front wall left off; then two chapels' */
  /* the eight grand chapels of Qiblai (extra/88wc: fixed records of the great tier, in the Qiblai kit's grammar), and their halls */
  {family:'Grand chapels of Qiblai',keys:XORDER.list.map(O=>({key:'xa_temple_grand',o:{v:O.spoke,order:O.key},label:O.colour+' grand chapel'}))},
  /* the History Monks' own houses (88we): the Grand Library of Longsong, the Singing Gjar's temple and field chapterhouse */
  {family:'Houses of the Order',keys:[{key:'xa_order_house',o:{v:0},label:'Grand Library of Longsong'},{key:'xa_order_house',o:{v:1},label:'Singing Gjar chapterhouse'},
   {key:'xa_order_house_hall',o:{v:0},label:'Grand Library hall'},{key:'xa_order_house_hall',o:{v:1},label:'Gjar chapterhouse hall'},
   {key:'xa_order_house_hall',o:{v:0,open:true},label:'Grand Library hall open'},{key:'xa_order_house_hall',o:{v:1,open:true},label:'Gjar chapterhouse hall open'}]},
  {family:'Grand halls',keys:XORDER.list.map(O=>({key:'xa_temple_grand_hall',o:{v:O.spoke},label:O.colour+' grand hall'}))},
  {family:'Grand halls open',keys:XORDER.list.map(O=>({key:'xa_temple_grand_hall',o:{v:O.spoke,open:true},label:O.colour+' grand hall open'}))},
  {family:'Halls',keys:[null].concat(XORDER.keys).map(order=>({key:'xa_temple_hall',o:{v:0,order},label:(order?XORDER.get(order).colour:'No Order')+' hall'}))},
  {family:'Halls open',keys:[null].concat(XORDER.keys).map(order=>({key:'xa_temple_hall',o:{v:0,order,open:true},label:(order?XORDER.get(order).colour:'No Order')+' hall open'}))},
  {family:'Chapel halls',keys:['crimson','blue','white','green'].map(order=>({key:'xa_temple_hall',o:{v:0,order,tier:'chapel'},label:XORDER.get(order).colour+' chapel hall'}))}])};
