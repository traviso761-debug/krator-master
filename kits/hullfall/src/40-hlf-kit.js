// prefix: hlf
// ================================================================= THE TOOLKIT: Hullfall's own helpers beside kits/tin-skulls' (40-ts-kit.js, read in place:
// tsWallX, tsWallZ, tsVault, tsGable, tsLeaf, tsVent, tsPlates, tsSlabXY, tsSlabZY, tsStencil, tsPlateRack, tsDrift). Here: the doors-cut
// count, the ruin list, a room's dressing, the leaning hull plate (the overhang) and its crater wall, a plate-sheet roof, a frame stub.
/* the doors this page cut for planned rooms (kits/interiors API.md section 7: the harness's doors-cut assert reads it) */
function hlfCut(planned,cut,first){const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),T=K.hullfall||(K.hullfall={planned:0,cut:0,uncut:0,first:[]});
 T.planned+=planned;T.cut+=cut;T.uncut+=planned-cut;if(first&&T.first.length<12)T.first.push(first);}
/* the wreck pieces core/ruins watches (91z clears and watches them per build) */
const HLF_RUINS=[];
function hlfRuin(o){if(typeof CURREC==='undefined'||!CURREC)return;const c=Math.cos(CURREC.ry),s=Math.sin(CURREC.ry),dx=o.dx||0,dz=o.dz||0;
 /* (dx, dz) in the piece's frame: a part watched apart (an overhang of the wall sheet) */
 HLF_RUINS.push({name:CURREC.name+(o.part?' ('+o.part+')':''),x:CURREC.x+dx*c+dz*s,z:CURREC.z-dx*s+dz*c,ry:CURREC.ry+(o.dry||0),y:CURREC.y,w:o.w,d:o.d});}
function hlfNoCut(fn){const keep=CUTC;CUTC=[keep[0],keep[1],keep[2],0];try{fn();}finally{CUTC=keep;}}
/* a room's small dressing when the interiors are off (a mat and a lamp niche), so the sheet reads lived in */
function hlfDressRoom(cx,y,cz){W(cx,y,cz,0,()=>{box('wool',0,0,0,1.6,.02,1.0,P('wool'));cyl('iron',.9,0,-.4,.08,.25,P('iron'),6);});}
/* a plate-sheet roof over a w x d rectangle at height y: the cut sheets (2 x 1 m) laid in courses with their seams, a fall of fall
   metres from back (-z) to front (+z), on poles across */
function hlfSheetRoof(x,y,z,w,d,fall){W(x,y,z,0,()=>{const n=Math.max(2,Math.round(w/1.9));
 for(let i=0;i<4;i++)beam('pole',[-w/2,-.08-fall*(i/3),-d/2+i*d/3],[w/2,-.08-fall*(i/3),-d/2+i*d/3],.07,P('pole'),true,5);
 plane4('plate',[-w/2,0,-d/2],[-w/2,-fall,d/2],[w/2,0,-d/2],.04,P('plate'));
 for(let i=1;i<n;i++){const xs=-w/2+i*w/n;beam('alloy',[xs,.03,-d/2],[xs,.03-fall,d/2],.035,P('alloy'),false,4);}});}
/* a torn ring frame of the Tooth: a 6 x 3 m box section standing from its buried foot at (0, 0) and bending over to (bx, by),
   the section's flanges and its lightening holes (closed with plate: no void) */
function hlfFrame(bx,by,s){const n=10,sw=s.w,sd=s.d,pts=[];for(let i=0;i<=n;i++){const t=i/n;pts.push([bx*t*t,by*Math.sin(t*Math.PI/2)]);}
 for(let i=0;i<n;i++){const a=pts[i],b=pts[i+1];beam('alloy',[a[0],a[1],0],[b[0],b[1],0],sw*.5,P('alloy'),false,4);
  beam('hull',[a[0],a[1],sd/2],[b[0],b[1],sd/2],sw*.55,P('hullEtched'),false,4);
  beam('hull',[a[0],a[1],-sd/2],[b[0],b[1],-sd/2],sw*.55,P('hullEtched'),false,4);}
 return pts[n];}
/* THE OVERHANG: a hull plate leaning off the crater wall. Its frame: x along the wall (chord), z out from it, the wall's foot at
   z = -depth/2. The wall is a cliff of breccia, near upright to above the plate's top edge, then the slope (CRATER.slope); the plate
   rests its top edge in the cliff, leans out concave down to its lip on a debris ridge and props. o: an HLFIX.OVERHANGS record. */
function hlfOverhang(o){const D=o.depth,C=o.chord,yTop=o.lip+6+D*.25,cliffH=yTop+4,lean=.18,zf=-D/2,back=o.back==null?26:o.back;
 /* the cliff and the slope above it (one convex outline extruded across the chord and 4 m past each end) */
 const s=Math.tan(HLFIX.CRATER.slope*Math.PI/180),zb=zf-lean*cliffH,zc=zb-back;
 /* in buttresses of breccia about 7 m wide, each its own height and lean (a hash of its index), the slope behind; fallen blocks at the foot */
 const nb=Math.max(3,Math.round((C+8)/7)),bw=(C+8)/nb;
 for(let i=0;i<nb;i++){const j=((i*37+11)%9)/8,k=((i*53+5)%7)/6,h=cliffH+(j-.4)*5,lz=lean*(.6+k*.8),fz=zf+(k-.5)*1.6,x0=-C/2-4+i*bw;
  tsSlabZY('rock',P('rock'),x0,x0+bw+.05,[[fz,-.2],[fz-lz*h,h],[zc,h+back*s*(.7+j*.4)],[zc,-.2]]);}
 for(const sx of[-1,1])ellip('rock',sx*(C/2+3),3.0,zf-2,4,3.2,5,P('rock'),.4*sx,8);
 for(let i=0;i<5;i++){const x=-C/2+4+i*(C-8)/4+((i*29)%5-2),r=1+((i*17)%5)*.3;ellip('rock',x,r*.8,zf+r*.6,r*1.3,r,r,P('rock'),i,7);}
 /* the plate: strips along the arc from the cliff (seated 0.4 m into it) to the lip, 0.6 m thick, the tube's stiffeners under it */
 const n=14,Y=t=>{const z=zf+D*t;return HLFIX.plateY(o,z);};
 const pts=[];for(let i=0;i<=n;i++){const t=i/n;pts.push([i===0?zf-lean*yTop+.4:zf+D*t,i===0?yTop:Y(t)]);}
 /* one smooth skin, top and underside 0.6 m apart (two surfaces, the underside's normals down), the side edges closed by strips */
 const at=v=>{const f=v*n,i=Math.min(n-1,Math.floor(f)),t=f-i;return[pts[i][0]+(pts[i+1][0]-pts[i][0])*t,pts[i][1]+(pts[i+1][1]-pts[i][1])*t];};
 psurf('hull',(u,v)=>{const q=at(v);return[-C/2+u*C,q[1]+.6,q[0]];},Math.max(4,Math.round(C/4)),n*2,P('hull'),{up:true});
 psurf('hull',(u,v)=>{const q=at(v);return[-C/2+u*C,q[1],q[0]];},Math.max(4,Math.round(C/4)),n*2,P('hull'),{flip:true,up:false});
 for(const ex of[-C/2,C/2])for(let i=0;i<n;i++)plane4('hull',[ex,pts[i][1],pts[i][0]],[ex,pts[i+1][1],pts[i+1][0]],[ex,pts[i][1]+.6,pts[i][0]],.04,P('hullEtched'));
 for(let x=-C/2+3;x<C/2-1;x+=6)for(let i=0;i<n;i++)beam('alloy',[x,pts[i][1]+.05,pts[i][0]],[x,pts[i+1][1]+.05,pts[i+1][0]],.3,P('alloy'),false,4);
 /* the torn edges: a ragged lip of short tongues, the plate's top face etched */
 for(let x=-C/2+1;x<C/2;x+=2.4){const L=.6+((x*7)%3+3)%3*.4;box('hull',x,pts[n][1]+.2,pts[n][0]+L/2,1.6,.5,L,P('hullEtched'));}
 /* the lip's ridge of debris and the cutters' props: frame stubs from the ground to the plate's underside */
 const lz=pts[n][0];ellip('rock',0,1.2,lz,C/2,1.4,3.2,P('rock'),0,12);
 for(let x=-C/2+4;x<=C/2-4;x+=Math.max(8,(C-8)/5)){const yU=HLFIX.plateY(o,lz-1.5);box('alloy',x,0,lz-1.5,1.2,yU+.35,1.0,P('alloy'));}
 return{yTop,lipY:pts[n][1],zLip:lz};}
/* a shell of revolution with door gaps (the haulers' domes): the Dust-Devils kit's ddvShell (kits/dust-devils/src/40-ddv-kit.js),
   copied under this kit's prefix; a gap {b (bearing, 0 = +z), w, h} draws only the shell above the opening */
const hlfA=b=>PI/2-b;
function hlfProfFrom(prof,y0){const out=[];for(let i=0;i<prof.length;i++){const p=prof[i];
  if(p[1]>=y0){if(!out.length&&i>0){const q=prof[i-1],t=(y0-q[1])/((p[1]-q[1])||1);out.push([q[0]+(p[0]-q[0])*t,y0]);}out.push(p);}}
 return out.length>1?out:null;}
function hlfGapsA(gaps,R){return(gaps||[]).map(g=>{const hw=Math.min(PI*.45,(g.w/2)/Math.max(.3,R)),a=hlfA(g.b);return{a0:a-hw,a1:a+hw,h:g.h};}).sort((p,q)=>p.a0-q.a0);}
function hlfSpans(G){if(!G.length)return[[0,TAU]];const out=[];for(let i=0;i<G.length;i++){const a=G[i].a1,b=i+1<G.length?G[i+1].a0:G[0].a0+TAU;if(b-a>1e-3)out.push([a,b]);}return out;}
function hlfShell(mk,prof,seg,col,gaps,t,o){o=o||{};const R=prof[0][0],G=hlfGapsA(gaps,R);
 const lin=t>0?prof.map(p=>[Math.max(0,p[0]-t),p[1]]):null;
 for(const s of hlfSpans(G)){const n=Math.max(3,Math.round(seg*(s[1]-s[0])/TAU));lathe(mk,0,0,prof,n,col,{a0:s[0],a1:s[1]});
  if(lin)lathe(o.inMk||mk,0,0,lin,n,o.inCol||col,{a0:s[0],a1:s[1],inward:true});}
 for(const g of G){const gy=prof[0][1]+g.h,up=hlfProfFrom(prof,gy);if(!up)continue;lathe(mk,0,0,up,3,col,{a0:g.a0,a1:g.a1});
  if(lin){const ui=hlfProfFrom(lin,gy);if(ui)lathe(o.inMk||mk,0,0,ui,3,o.inCol||col,{a0:g.a0,a1:g.a1,inward:true});}}}
