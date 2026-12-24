/* ================================================================= CORE: vertical stacking, houses on houses (KMODHOUSE.stack; PROPOSALS.md P11)
   [G data], opt-in. A frame may name a host and a host deck: a house's roof, a pueblo block's terrace (core/pueblo), a shell
   cell (kits/metropolis KSHELL). The child record's ground storey stands on the deck, its door opens onto the deck's walk
   floor, and its interior joins the host's reach graph through the deck's access (the host's roof stair, an outside stair, a
   pueblo ladder). Everything is in the host's frame (origin at the host lot's centre on the ground, +z its front).

     a deck   {id, box: [x0, z0, x1, z1], y, load (kg/m2 it bears, 2500 a slab), access: [{kind: 'stair' | 'hut' | 'ladder' |
              'ramp' | 'street', at: [x, z], from: 'street' | <deck id>}]}
     KMODHOUSE.stack.decks(item, o)          the decks of a planned house: each body's roof (its top level's poly box, at the
                                             top of its levels), access from the item's roof stair hut (when planned) or o.stair
                                             (an outside stair at a point); a body with roof 'open' (a ruin) has no deck
     KMODHOUSE.stack.place(E, host, deck, o) the child on the deck: {host, deck, H, at: [x, y, z], ry, item} or null when no seed
                                             fits; o: wealth, seed (tried seed, seed+1, ... up to o.tries, 8), margin (0.6 m),
                                             id (default '<host id>/<deck id>'); the child's footprint (H.need, else its lot) must fit the deck
                                             less the margin
     KMODHOUSE.stack.join(hostItem, kids, o) one reach graph over the host and its children: {nodes, edges, unreached}: nodes
                                             'street', '<house>' and '<house>/<deck>'; a child is reached when its deck is reached
                                             (by an access from the street or from a reached deck); o.decks: the host's decks as
                                             given (check passes the stack's own when o.access is not given: a kit's
                                             decks with their ladders and doors), else decks(hostItem, o)
     KMODHOUSE.stack.check(stack, o)          what is wrong: a child off its deck, a child's mass over the deck's load (o.kgM2:
                                             600 kg per m2 a storey), the stack's triangles over o.cap, a child unreached: [] */
(function(){
 'use strict';
 const nz=(x,d)=>x==null?d:x;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const{r3}=KMH;
 function boxOf(poly){const xs=poly.map(p=>p[0]),zs=poly.map(p=>p[1]);return[Math.min(...xs),Math.min(...zs),Math.max(...xs),Math.max(...zs)];}
 function decks(it,o){o=o||{};const out=[];
  for(const B of it.bodies||[]){if(B.roof==='open')continue;const L=B.levels||[];let y=B.y;
   for(let i=0;i<L.length;i++)y+=L[i].h+(i+1<L.length?(nz(B.slab,0)):0);
   const top=L[L.length-1]||{},box=boxOf(top.poly||B.poly),access=[];
   if(it.hut&&!it.hut.closed&&it.roofStair!==false&&B===it.bodies[0])access.push({kind:'hut',at:it.hut.door||[it.hut.cx,it.hut.cz],from:'street'});
   if(o.stair&&(o.stair.body==null||o.stair.body===B.id))access.push({kind:'stair',at:o.stair.at,from:'street'});
   out.push({id:B.id+'.roof',box:box.map(r3),y:r3(y+(nz(B.slab,.25))),load:nz(o.load,2500),access});}
  return out;}
 function place(E,host,deck,o){o=o||{};const m=o.margin==null?.6:o.margin,W=deck.box[2]-deck.box[0]-2*m,D=deck.box[3]-deck.box[1]-2*m;
  for(let t=0;t<(nz(o.tries,8));t++){const H=E.house({wealth:o.wealth,seed:((o.seed>>>0)+t)>>>0,id:o.id||String(host.id)+'/'+deck.id,world:host.world});
   /* on a deck the house's own footprint counts (its need), not the yard its ground lot would have */
   const w=H.need&&H.need.w!=null?H.need.w:H.lot.w,d=H.need&&H.need.d!=null?H.need.d:H.lot.d;
   if(w<=W&&d<=D){H.host={id:host.id,deck:deck.id,y:deck.y};
    const at=[r3((deck.box[0]+deck.box[2])/2),deck.y,r3((deck.box[1]+deck.box[3])/2)];
    return{host:host.id,deck:deck.id,H,at,ry:0,w,d};}}
  return null;}
 function join(hostItem,kids,o){const host=String(hostItem.house||hostItem.key),D=(o&&o.decks)||decks(hostItem,o),nodes=['street',host],edges=[{a:'street',b:host,via:'door'}];
  const reached=new Set(['street',host]);
  for(const d of D){const id=host+'/'+d.id;nodes.push(id);for(const a of d.access){const from=a.from==='street'?(a.kind==='hut'?host:'street'):host+'/'+a.from;edges.push({a:from,b:id,via:a.kind});}}
  /* reach: a deck from a reached node; a child from its deck */
  for(const k of kids){nodes.push(String(k.H.id));edges.push({a:host+'/'+k.deck,b:String(k.H.id),via:'door'});
   for(const d2 of k.decks||[]){const id=String(k.H.id)+'/'+d2.id;nodes.push(id);for(const a of d2.access)edges.push({a:String(k.H.id),b:id,via:a.kind});}}
  let grew=true;while(grew){grew=false;for(const e of edges)if(reached.has(e.a)&&!reached.has(e.b)){reached.add(e.b);grew=true;}}
  return{nodes,edges,unreached:nodes.filter(n=>!reached.has(n))};}
 function check(S,o){o=o||{};const bad=[],kg=o.kgM2==null?600:o.kgM2;let tris=nz(S.host.tris,0);
  const D={};for(const d of S.decks)D[d.id]=d;
  for(const k of S.kids){const d=D[k.deck];if(!d){bad.push(k.H.id+': no deck '+k.deck);continue;}tris+=nz(k.H.tris,0);
   const x0=k.at[0]-k.w/2,x1=k.at[0]+k.w/2,z0=k.at[2]-k.d/2,z1=k.at[2]+k.d/2;
   if(x0<d.box[0]-1e-6||x1>d.box[2]+1e-6||z0<d.box[1]-1e-6||z1>d.box[3]+1e-6)bad.push(k.H.id+': off its deck '+k.deck);
   if(Math.abs(k.at[1]-d.y)>1e-6)bad.push(k.H.id+': not on the deck floor');
   const mass=(nz(k.H.frame.storeys,1))*kg*k.w*k.d,cap=d.load*(d.box[2]-d.box[0])*(d.box[3]-d.box[1]);
   if(mass>cap)bad.push(k.H.id+': '+Math.round(mass)+' kg on a deck that bears '+Math.round(cap));}
  if(o.cap&&tris>o.cap)bad.push('the stack draws '+tris+' triangles, the cap is '+o.cap);
  const J=join(S.hostItem,S.kids,o.access||{decks:S.decks});for(const n of J.unreached)bad.push(n+': unreached');
  return bad;}
 KMH.stack={decks,place,join,check};
 if(typeof module!=='undefined')module.exports=KMH;
})();
