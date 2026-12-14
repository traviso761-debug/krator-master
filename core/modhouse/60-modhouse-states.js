/* ================================================================= CORE: states as an edit layer (KMODHOUSE.states; PROPOSALS.md P6)
   [G data], opt-in. A state is a set of deltas over the record, applied by rule, kept on the record as H.state and redone after
   every edit, so it survives edits and exports. A town's history (a siege, a fire, a boom) is a list of state events by lot id.

     const S = KMODHOUSE.states(E, decl)      a kit's states; decl (every field optional):
       storeyOf(slot)  -> n | null             the storey a slot stands on (default: the n of 'X.<n>.<bay>'; roof/top slots: top)
       roofy(slot)     -> bool                 a roof or top slot (default: /^(roof|top|R)\b/ or '.roof')
       opening(part, slot) -> bool             a window or door part (default: PARTS[part].slot in window, door, shutter)
       ruined(part, slot) -> part | null       what a fallen part draws: null takes it away (default), a part id swaps it
       hole(part, slot) -> part                a hole's part (default: the part stays, listed in H.ruin.holes: no leaf drawn)
       worn   {style: {key: value}, shut: {part: part} | (part, slot, H) -> part, drop: [slot prefix]}   faded palette,
              windows shut, awnings gone
       reclaim {category: [donor part]}       salvage put on the ruin's open slots (graftSlots' categories), by rate
       phaseOf(slot, part) -> 'footing' | 'frame' | 'infill' | 'roof'   the build order (default: storey 0 openings infill,
                                              walls frame, roof slots roof)
     S.apply(H, state)                        a copy in that state; state: 'intact' | 'worn' | 'ruined' | 'reclaimed' | 'building'
                                              or {name, level (ruined: 0..1, the share of storeys fallen; building: progress), seed}
     S.edit(H, d)                             E.edit then the state again (a delta stays a delta under a state)
     S.ruinOf(H)                              H.ruin: {fallen: [slots], holes: [slots], rubble: [{slot, storey}], storeys (left),
                                              sky (the top storey open), watch: {name, ground: true} for KRUINS.watch}
     S.validate(H)                            E.validate on the design (the record under its state) plus the state's own: a ruin keeps a ground storey; a ruin's interior
                                              keeps only standing storeys (a rooms item: its rooms on them) and every one open to
                                              the sky is roof 'open'; a
                                              building's shown slots follow the phases in order
     KMODHOUSE.stateAt(events, lotId, t)     a town's history: the last {lot, state, t} at or before t (null: intact)
   The drawer draws what the record says: a fallen slot nothing, a hole an opening with no leaf, rubble from KRUBBLE heaps, and it
   watches every wreck with KRUINS.watch(root, H.ruin.watch) (the CLAUDE.md rule). Nothing here draws. */
(function(){
 'use strict';
 const nz=(x,d)=>x==null?d:x;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const K=()=>typeof KRAND!=='undefined'?KRAND:globalThis.KRAND;
 const PHASES=['footing','frame','infill','roof'];
 const NAMES=['intact','worn','ruined','reclaimed','building'];
 function states(E,decl){decl=decl||{};
  const storeyOf=decl.storeyOf||(s=>{const m=/^[A-Za-z]+\.(\d+)(\.|$)/.exec(s);return m?+m[1]:null;});
  const roofy=decl.roofy||(s=>/^(roof|top|R)(\.|$)/.test(s)||/\.roof$/.test(s));
  const opening=decl.opening||((p,s)=>{const P=E.PARTS[p];return!!P&&/^(window|door|shutter|opening)$/.test(String(P.slot||''));});
  const ruinedPart=decl.ruined||(()=>null);
  const phaseOf=decl.phaseOf||((s,p)=>roofy(s)?'roof':opening(p,s)?'infill':storeyOf(s)==null?'footing':'frame');
  function norm(st){if(st==null)return{name:'intact'};if(typeof st==='string')st={name:st};if(NAMES.indexOf(st.name)<0)throw new Error(E.name+'.states: no state '+st.name);return Object.assign({},st);}
  function base(H){/* the record without its state: the state's own deltas undone */
   const N=KMH.clone(H);if(N.stateUndo){for(const s in N.stateUndo){if(N.stateUndo[s]==null)delete N.slots[s];else N.slots[s]=N.stateUndo[s];}}
   if(N.styleUndo)for(const k in N.styleUndo)N.style[k]=N.styleUndo[k];
   if(N.graftUndo){if(N.graftUndo.grafts===undefined)delete N.grafts;else N.grafts=N.graftUndo.grafts;}
   if(N.recUndo){if(N.recUndo.interior!==undefined)N.interior=N.recUndo.interior;N.tris=N.recUndo.tris;}
   delete N.state;delete N.stateUndo;delete N.styleUndo;delete N.graftUndo;delete N.recUndo;delete N.ruin;delete N.build;return N;}
  function setSlot(N,s,p){N.stateUndo=N.stateUndo||{};if(!(s in N.stateUndo))N.stateUndo[s]=s in N.slots?N.slots[s]:null;if(p==null)delete N.slots[s];else N.slots[s]=p;}
  function topOf(H){let t=0;for(const s in H.slots){const n=storeyOf(s);if(n!=null&&n>t)t=n;}return Math.max(t,(nz(H.frame.storeys,1))-1);}
  function ruin(N,st){const seed=K().hash(N.seed>>>0,st.seed|0,0x7275696E),top=topOf(N),level=st.level==null?.5:Math.max(0,Math.min(1,st.level));
   /* storeys fall from the top: keep at least the ground */
   const fall=Math.min(top,Math.round(level*(top+1)));const left=top+1-fall;
   const fallen=[],holes=[],rubble=[];
   for(const s of Object.keys(N.slots).sort()){const n=storeyOf(s),p=N.slots[s];
    if(roofy(s)||(n!=null&&n>=left)){fallen.push(s);rubble.push({slot:s,storey:n==null?top:n});setSlot(N,s,ruinedPart(p,s));continue;}
    /* an opening on a standing storey is a hole (its leaf or pane gone) by a seeded share: the part stays (the kit's rules on
       doors still hold), the drawer leaves its leaf out; decl.hole(part, slot) swaps it for a part of its own */
    if(opening(p,s)&&KMH.u(K().child(seed,s),'hole',0)<.35+.5*level){holes.push(s);if(decl.hole)setSlot(N,s,decl.hole(p,s));}}
   N.ruin={fallen,holes,rubble,storeys:left,sky:true,watch:{name:N.id,ground:true}};
   if(N.interior&&N.interior.bodies){for(const B of N.interior.bodies){B.levels=B.levels.slice(0,Math.max(1,left));
     /* a flat programme (one level's kinds) is one storey: it stands whole */
     if(!(B.program||[]).every(x=>typeof x==='string'))B.program=(B.program||[]).slice(0,B.levels.length);B.roof='open';}
    /* a rooms item (its rooms by level, no bodies): the fallen storeys' rooms go, and a door to one of them with them */
    if(Array.isArray(N.interior.rooms)&&N.interior.rooms.length){const gone=new Set(N.interior.rooms.filter(r=>(r.level|0)>=left).map(r=>r.id));
     N.interior.rooms=N.interior.rooms.filter(r=>!gone.has(r.id)).map(r=>Object.assign({},r,{doors:(r.doors||[]).filter(d=>!gone.has(d.to)),
      roof:(r.level|0)===left-1?'open':r.roof}));}
    N.interior.key+='~ruin'+left;N.interior.roofStair=false;N.interior.ruin=true;}}
  function worn(N){const W=decl.worn||{};N.styleUndo={};
   for(const k in W.style||{}){N.styleUndo[k]=N.style[k];N.style[k]=W.style[k];}
   for(const s of Object.keys(N.slots).sort()){const p=N.slots[s];
    const sh=typeof W.shut==='function'?W.shut(p,s,N):W.shut?W.shut[p]:null;
    if(sh)setSlot(N,s,sh);
    else if((W.drop||[]).some(pre=>s.indexOf(pre)===0))setSlot(N,s,null);}}
  function reclaim(N,st){const R=decl.reclaim||{},rate=st.rate==null?.6:st.rate,seed=K().hash(N.seed>>>0,st.seed|0,0x72656331);
   N.graftUndo={grafts:N.grafts?KMH.clone(N.grafts):undefined};N.grafts=N.grafts||{};
   const cats=Object.keys(R).sort();
   for(const s of N.ruin.holes.concat(N.ruin.fallen.filter(x=>storeyOf(x)===N.ruin.storeys-1))){
    if(!cats.length||KMH.u(K().child(seed,s),'reclaim',0)>=rate)continue;
    const cat=cats[Math.floor(KMH.u(K().child(seed,s),'cat',0)*cats.length)],L=R[cat];if(!L||!L.length)continue;
    N.grafts[s]=L[Math.floor(KMH.u(K().child(seed,s),'part',0)*L.length)];}}
  function building(N,st){const prog=st.level==null?1:Math.max(0,Math.min(1,st.level));
   const order=Object.keys(N.slots).sort().map(s=>[s,phaseOf(s,N.slots[s]),storeyOf(s)==null?-1:storeyOf(s)])
    .sort((a,b)=>(PHASES.indexOf(a[1])-PHASES.indexOf(b[1]))||(a[2]-b[2])||(a[0]<b[0]?-1:a[0]>b[0]?1:0));
   const n=Math.round(prog*order.length),shown=order.slice(0,n).map(e=>e[0]);
   N.build={progress:prog,order:order.map(e=>({slot:e[0],phase:e[1]})),shown,phase:n?order[n-1][1]:'footing',done:n===order.length};}
  function apply(H,state){const st=norm(state),N=base(H);N.recUndo={interior:N.interior===undefined?undefined:KMH.clone(N.interior),tris:N.tris};N.state=st;
   if(st.name==='worn')worn(N);
   else if(st.name==='ruined'||st.name==='reclaimed'){ruin(N,st);if(st.name==='reclaimed')reclaim(N,st);}
   else if(st.name==='building')building(N,st);
   N.tris=E.trisOf(N);return N;}
  function edit(H,d){const st=H.state;const N=E.edit(base(H),d);if(H.edits)N.edits=H.edits.concat([d]);return st?apply(N,st):N;}
  /* the kit's rules judge the design (the record under its state): a ruin has lost what they ask for by definition */
  function validate(H){const out=E.validate(H.state?base(H):H);
   const st=H.state;if(!st)return out;
   if(H.ruin){if(H.ruin.storeys<1)out.push('ruin: no ground storey left');
    if(H.interior&&H.interior.bodies)for(const B of H.interior.bodies){if(B.levels.length>H.ruin.storeys)out.push('ruin: '+B.id+' plans '+B.levels.length+' storeys, '+H.ruin.storeys+' stand');
     if(B.roof!=='open')out.push('ruin: '+B.id+' roof not open to the sky');}
    if(H.interior&&Array.isArray(H.interior.rooms))for(const r of H.interior.rooms)if((r.level|0)>=H.ruin.storeys)out.push('ruin: room '+r.id+' on fallen storey '+(r.level|0));
    for(const s of H.ruin.fallen)if(s in H.slots&&H.slots[s]===(H.stateUndo||{})[s])out.push('ruin: fallen slot '+s+' still drawn');}
   if(H.build){const idx=H.build.order.map(e=>PHASES.indexOf(e.phase));for(let i=1;i<idx.length;i++)if(idx[i]<idx[i-1]){out.push('building: phases out of order at '+H.build.order[i].slot);break;}
    if(H.build.order.slice(0,H.build.shown.length).some((e,i)=>e.slot!==H.build.shown[i]))out.push('building: shown slots not a prefix of the order');}
   return out;}
  return{apply,edit,validate,ruinOf:H=>H.ruin||null,base,PHASES};}
 function stateAt(events,lotId,t){let best=null;for(const e of events||[]){if(e.lot!==lotId)continue;if(t!=null&&e.t>t)continue;if(!best||e.t>=best.t)best=e;}return best?best.state:null;}
 Object.assign(KMH,{states,stateAt,STATES:NAMES.slice()});
 if(typeof module!=='undefined')module.exports=KMH;
})();
