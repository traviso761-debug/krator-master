// TARGET: temples — the modular temples' sheet (build.py --temples: dist/xanadu-temples.html; PLAN-MODULAR-TEMPLES.md), laid out
// by kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z) toward the camera. A row an Order (and one for no Order): two
// chapels and three town temples. A column is one seed (o.v), so down a column the eight Orders are siblings: the same draw,
// each Order's predisposition and dress. The bodies are solid (the rooms and their furniture are step T3), every door locked.
const XT_ROW=(order,label)=>({family:label,keys:[0,1].map(v=>({key:'xa_temple_chapel',o:{v,order},label:label+' chapel '+(v+1)}))
 .concat([0,1,2].map(v=>({key:'xa_temple_town',o:{v,order},label:label+' temple '+(v+1)})))});
const SHEET={title:'Xanadu — Modular Temples',build:'xanadu-temples',ground:'xMeadow',groundRepeat:400,haze:.00042,exposure:1.05,gap:5,
 owns:k=>k==='xa_temple_chapel'||k==='xa_temple_town',
 panes:['vWinClear','vWinLit','xStainedB','xFrostedB','xGlass'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[XT_ROW(null,'No Order')].concat(XORDER.list.map(O=>XT_ROW(O.key,O.colour+' Order'))).concat([
  /* the plans and the crowns the rows above happen not to draw, forced, so every part's drawer is on the page */
  {family:'Plans and crowns',keys:[{key:'xa_temple_town',o:{v:3,plan:'axial',crown:'gyaphib3'},label:'Three gilt tiers'},
   {key:'xa_temple_town',o:{v:4,plan:'tower',crown:'conical'},label:'Conical roof'},
   {key:'xa_temple_town',o:{v:5,plan:'stacked',crown:'gyaphib3'},label:'Stacked plan'},
   {key:'xa_temple_chapel',o:{v:3,plan:'tower',crown:'conical',order:'violet'},label:'Chapel tower'},
   {key:'xa_temple_chapel',o:{v:4,plan:'domed',order:'blue',site:'qiblai'},label:'Qiblai domed chapel'}]}])};
