/* ==================== kits/abyss-salvage 65y: Yuni's shapes in scrap (the owner, 2026-12-22: "the abyss scrap kit, which can be
   extended with some yuni style buildings made of scrap") ====================
   Darling's own set (openworld/kyrene-fall/PLAN-DARLING.md), standing beside the 14 swamp pieces on the same ASSET frame and families.
   What makes them Yuni: parabolas (egg houses, catenary vaults, arches), battered walls with pinnacles and rows of torons, the hyperboloid
   that is the Emir's sign. What makes them scrap: every surface is hull plate in patches, the torons are pipe, the ribs are Kyrene's.
   Front is +z; every opening is a door, a pane or a dark card. Only tools/kit_pack.py loads it (it names this file): Locus's and
   Mungo's pages read 65s alone and are unchanged. */
reseed(659221);
(function(){
  var PI=Math.PI, T2=PI*2;
  /* Kyrene's own colours (godot/kyrene_fall/kf_steel.gdshader), not the swamp's: red rust, bare grey steel, a scab of the old white enamel */
  var RUSTC=[0xb4683e,0xc47a48,0x9e5834,0xd08e5a,0x84452a], STEELDC=[0x6c645c,0x7c736a,0x90867c,0x4e4842], ENAMEL=0xcfc4ae;
  function plate(F,i,j){ var k=Math.abs(i*7+j*13+i*j*3+(((F.seed==null?1:F.seed))%11)+F.variant*5)%11;
    return [RUSTC[0],RUSTC[2],RUSTC[3],RUSTC[0],STEELDC[2],RUSTC[4],RUSTC[1],RUSTC[0],RUSTC[2],STEELDC[1],ENAMEL][k]; }
  var mud=function(F,i){ return ADOBEC[(F.variant+((i==null?0:i)))%ADOBEC.length]; };

  /* a surface of revolution in lapped plates: r = fn(t) and y = H t for t 0..1, ribs every `rib` segments */
  function shell(F, cx,y,cz, rfn, H, rings, segs, o){
    o=o||{};
    function pt(t,b,k){ var r=rfn(t)*k; return [cx+Math.cos(b)*r, y+H*t, cz+Math.sin(b)*r]; }
    function hint(p){ return [p[0]-cx, 0.35, p[2]-cz]; }
    for(var r=0;r<rings;r++) for(var s=0;s<segs;s++){
      var k=1+0.018*((r+s)%2), P=[], U=[], h=(r*5+s*3)%2;
      for(var i=0;i<=2;i++){ var a=[], u=[]; for(var j=0;j<=1;j++){ a.push(pt((r+i/2)/rings, T2*(s+j)/segs, k)); u.push([0.5*h+0.5*j, 0.25*i]); } P.push(a); U.push(u); }
      ABYSS.grid(F, 'rust', P, plate(F,r,s), { uv:U, hint:hint, under:STEELDC[0] }); }
    var rib=o.rib==null?3:o.rib;
    if(rib) for(var m=0;m<segs;m+=rib) for(var q=0;q<rings;q++){ var A=pt(q/rings,T2*m/segs,1.03), B=pt((q+1)/rings,T2*m/segs,1.03);
      F.rod(A[0],A[1],A[2],B[0],B[1],B[2], (o.ribR==null?0.06:o.ribR), STEELDC[0], 'rust'); }
  }
  function egg(R){ return function(t){ return R*Math.sqrt(Math.max(0.012, 1-t*0.985)); }; }                     /* a paraboloid: Musgum's own curve */

  /* torons of cut pipe: a ring of stubs round a shell */
  function pipesRound(F, cx,y,cz, r, n, len, a0){ for(var i=0;i<n;i++){ var a=((a0==null?0:a0))+T2*i/n, c=Math.cos(a), s=Math.sin(a);
    if(s>0.88 && y<3.2) continue;                                                                    /* clear of the door */
    F.rod(cx+c*(r-0.15),y,cz+s*(r-0.15), cx+c*(r+len),y+0.06,cz+s*(r+len), 0.07, i%3?RUSTC[2]:BRASSC[0], 'rust'); } }
  function pipesRow(F, x0,x1,y,z,nz,n,len){ for(var i=0;i<n;i++){ var x=x0+(x1-x0)*(i+0.5)/n; F.rod(x,y,z, x,y+0.05,z+nz*len, 0.075, i%3?RUSTC[2]:BRASSC[0], 'rust'); } }

  /* a parabolic hood round a door in a curved wall */
  function hood(F, x,y,z, w,h, dep, col){
    F.archwall('rust', x,y,z-dep/2, 0, w+1.0,h+0.9,dep, w+0.35,h+0.5, col, { noBack:true });
    F.door(x, z-dep*0.45, 0,1, w*0.72, h*0.86, PLANKC[3], y); }

  /* the hyperboloid: two families of straight pipe between two rings, the lattice Yuni's sign is drawn from */
  function hyper(F, cx,y,cz, rb,rt,H, n, tw, r0, col){
    for(var i=0;i<n;i++) [1,-1].forEach(function(d){ var a=T2*i/n, b=a+d*tw;
      F.rod(cx+rb*Math.cos(a),y,cz+rb*Math.sin(a), cx+rt*Math.cos(b),y+H,cz+rt*Math.sin(b), r0, d>0?col:STEELDC[1], 'rust'); });
    [0,0.33,0.66,1].forEach(function(t){ var A=[rb*(1-t)+rt*Math.cos(tw)*t, rt*Math.sin(tw)*t], R=Math.hypot(A[0],A[1]);
      for(var j=0;j<16;j++){ var p=T2*j/16, q=T2*(j+1)/16; F.rod(cx+R*Math.cos(p),y+H*t,cz+R*Math.sin(p), cx+R*Math.cos(q),y+H*t,cz+R*Math.sin(q), r0*0.8, STEELDC[0], 'rust'); } }); }
  function lantern(F, cx,y,cz, s){                                                                  /* the sign, lit: a small hyperboloid, painted Yuni yellow */
    hyper(F, cx,y,cz, 0.75*s,0.75*s,1.9*s, 9, 1.9, 0.035*s, PAL.paintYellow[0]);
    F.cyl(cx,y+0.55*s,cz, 0.2*s,0.8*s, 0, PAL.glowWarm, 'glowmat'); F.lamp(cx,y+s,cz, 0.9, 13); }

  /* a catenary vault running along z: plates, ribs outside, both ends closed; a door or an open front */
  function vault(F, cx,cz, W,L,H, o){
    o=o||{}; var y0=(o.y==null?0:o.y), nx=(o.nx==null?10:o.nx), nz=Math.max(2,Math.round(L/2.2)), z0=cz-L/2;
    function P2(u,k){ var q=2*u-1; return [cx+q*W/2*k, y0-0.3+(H*k+0.3)*(1-Math.pow(Math.abs(q),2.3))]; }
    for(var i=0;i<nx;i++) for(var j=0;j<nz;j++){ var k=1+0.014*((i+j)%2), A=P2(i/nx,k), M=P2((i+0.5)/nx,k), B=P2((i+1)/nx,k), a=z0+L*j/nz, b=z0+L*(j+1)/nz+0.05, h=(i+j)%2;
      ABYSS.grid(F, (i*3+j*5+F.variant)%4===0?'corrugate':'rust', [[[A[0],A[1],a],[A[0],A[1],b]],[[M[0],M[1],a],[M[0],M[1],b]],[[B[0],B[1],a],[B[0],B[1],b]]], plate(F,i,j),
        { uv:[[[0.5*h,0],[0.5*h+0.5,0]],[[0.5*h,0.25],[0.5*h+0.5,0.25]],[[0.5*h,0.5],[0.5*h+0.5,0.5]]], hint:function(p){ return [(p[0]-cx)/W, 0.6, 0]; }, under:STEELDC[0] }); }
    var ribs=o.ribs||Math.max(2,Math.round(L/4.4)), rr=(o.ribR==null?0.16:o.ribR);
    for(var r=0;r<=ribs;r++) for(var s=0;s<14;s++){ var C=P2(s/14,1.045), D=P2((s+1)/14,1.045), z=z0+L*r/ribs; F.beam(C[0],C[1],z, D[0],D[1],z, rr,rr*1.7, RUSTC[(r+s)%2], 'rust'); }
    function end(z, nz2, dw, dh){ var n=16; for(var e=0;e<n;e++){ var p=P2(e/n,1), q=P2((e+1)/n,1), xm=(p[0]+q[0])/2-cx;
        var lo=Math.abs(xm)<dw/2 ? y0+dh*(1-Math.pow(Math.abs(2*xm/dw),2)*0.75) : y0-0.3;
        if(Math.max(p[1],q[1])<=lo) continue;
        F.quad(e%3?'corrugate':'rust', [p[0],lo,z],[q[0],lo,z],[q[0],Math.max(lo,q[1]),z],[p[0],Math.max(lo,p[1]),z], plate(F,e,3), [0,0,nz2]);
        F.quad('rust', [q[0],lo,z-nz2*0.08],[p[0],lo,z-nz2*0.08],[p[0],Math.max(lo,p[1]),z-nz2*0.08],[q[0],Math.max(lo,q[1]),z-nz2*0.08], STEELDC[0], [0,0,-nz2]); } }
    end(z0+0.12, -1, 0, 0);
    if(o.open) return; 
    end(z0+L-0.12, 1, (o.dw==null?0:o.dw), (o.dh==null?0:o.dh));
    if(o.dw) F.door(cx, z0+L-0.16, 0,1, o.dw*0.92, o.dh*0.94, PLANKC[1], y0, o.dw>2?{style:'double'}:{}); }

  /* a battered Sahel block: mud below, plate above, pinnacles at the corners, a broken parapet of cut sheet */
  function block(F, cx,y,cz, W,H,D, o){
    o=o||{}; var c=o.col!=null?o.col:plate(F,1,2), m=mud(F,(o.mud==null?0:o.mud)), hm=o.mudH==null?H*0.42:o.mudH, k=0.05;
    F.fr8(cx,y-0.4,cz, W,H+0.4,D, 0, c, o.fam||'corrugate');
    if(hm>0) F.fr8(cx,y-0.46,cz, W+0.28,hm+0.46,D+0.28, 0, m, 'adobe');
    [[-1,-1],[1,-1],[1,1],[-1,1]].forEach(function(s,i){ var x=cx+s[0]*W*0.485, z=cz+s[1]*D*0.485;
      F.fr5(x,y-0.43,z, 0.95,H+1.03,0.95, 0, i%2?m:RUSTC[0], i%2?'adobe':'rust'); F.cone(x,y+H+0.45,z, 0.36,1.0, 0, i%2?m:RUSTC[2], i%2?'adobe':'rust'); });
    var n=Math.max(3,Math.round(W/1.25)); for(var i=0;i<n;i++){ var x=cx-W*0.43+W*0.86*(i+0.5)/n, h=0.55+0.5*F.rnd(); [1,-1].forEach(function(s){ F.box(x,y+H-0.15,cz+s*D*0.40, W*0.86/n*0.92,h,0.09, 0, plate(F,i,s+2), 'rust'); }); }
    var nd=Math.max(2,Math.round(D/1.3)); for(var j=0;j<nd;j++){ var z=cz-D*0.40+D*0.8*(j+0.5)/nd, h2=0.5+0.5*F.rnd(); [1,-1].forEach(function(s){ F.box(cx+s*W*0.43,y+H-0.15,z, 0.09,h2,D*0.8/nd*0.92, 0, plate(F,j,s+4), 'rust'); }); }
    for(var t=0;t<((o.rows==null?2:o.rows));t++){ var ty=y+H*(o.rows===1?0.8:0.56+0.27*t), zz=D/2*(1-0.12*ty/H); pipesRow(F, cx-W*0.4,cx+W*0.4,ty,cz+zz-0.35,1,Math.round(W/1.7),0.95); pipesRow(F, cx-W*0.4,cx+W*0.4,ty,cz-zz+0.35,-1,Math.round(W/1.7),0.95); } }
  function shade4(F, x0,x1,z0,z1,y,yl){                                                             /* a hull sheet on four posts */
    [[x0,z0,y],[x1,z0,y],[x1,z1,yl],[x0,z1,yl]].forEach(function(p){ F.cyl(p[0],0,p[1], 0.07,p[2], 0, STEELDC[0], 'rust'); });
    F.quad('corrugate',[x0-0.3,y+0.06,z0-0.3],[x1+0.3,y+0.06,z0-0.3],[x1+0.3,yl+0.06,z1+0.3],[x0-0.3,yl+0.06,z1+0.3], plate(F,2,5), [0,1,0]);
    F.quad('corrugate',[x0-0.3,y,z0-0.3],[x0-0.3,yl,z1+0.3],[x1+0.3,yl,z1+0.3],[x1+0.3,y,z0-0.3], STEELDC[0], [0,-1,0]); }
  function gun(F, x,y,z){ F.cyl(x,y,z, 0.28,0.9, 0, STEELDC[1], 'rust'); F.beam(x,y+1.25,z-0.9, x,y+1.5,z+2.4, 0.24,0.24, PAL.paintBlack[1], 'rust'); F.box(x,y+1.05,z-0.95, 0.5,0.45,0.7, 0, PAL.paintYellow[0], 'rust'); }

  function A(key,name,types,wealth,w,d,h,variants,build){ ASSET({ key:key, name:name, family:'abyss', kit:'abyss', group:'Yuni Scrap', culture:'yuni', types:types, wealth:wealth, w:w, d:d, h:h, variants:variants, build:build }); }
  var HOME=['single-family dwelling'];

  /* ---- homes ---- */
  A('ysc_egg_hut','Plate egg house',HOME,[0,0.3], 8,8,7.2,3, function(F){ var R=3.1, H=[6.2,5.4,6.8][F.variant];
    F.cyl(0,-0.4,0, R+0.22,0.95, 0, mud(F), 'adobe'); shell(F, 0,0.1,0, egg(R), H, 7,14,{rib:2});
    [0.28,0.46,0.63].forEach(function(t,i){ pipesRound(F, 0,0.1+H*t,0, egg(R)(t), 10-i*2, 0.45, i*0.3); });
    hood(F, 0,0.55,R+0.35, 1.5,2.4, 1.0, RUSTC[1]); F.box(0,-0.3,R+0.72, 1.7,0.58,1.1, 0, mud(F,1), 'adobe'); F.cyl(0,H-0.1,0, 0.42,0.5, 0, STEELDC[0], 'rust'); F.cyl(1.0,H*0.55,-0.9, 0.13,H*0.52, 0, RUSTC[2], 'rust');
    F.lamp(1.2,2.4,R+0.6, 0.6,8); });
  A('ysc_egg_cluster','Three eggs round a yard',HOME,[0,0.35], 12,11,7.4,3, function(F){ var s=F.variant===1?-1:1;
    [[-2.6*s,-1.7,2.9,6.4],[2.7*s,-2.3,2.4,5.2],[3.4*s,2.0,1.8,3.9]].forEach(function(e,i){ F.cyl(e[0],-0.4,e[1], e[2]+0.2,0.85, 0, mud(F,i), 'adobe'); shell(F, e[0],0.1,e[1], egg(e[2]), e[3], 6,12,{rib:3});
      pipesRound(F, e[0],0.1+e[3]*0.42,e[1], egg(e[2])(0.42), 8, 0.42, 0.2*i); F.cyl(e[0],e[3]-0.1,e[1], 0.34,0.4, 0, STEELDC[0], 'rust'); });
    F.door(-2.6*s,1.28, 0,1, 1.05,2.05, PLANKC[2], 0.45); F.box(-2.6*s,-0.3,1.75, 1.6,0.52,0.8, 0, mud(F,1), 'adobe');
    for(var i=0;i<6;i++) F.box(-5.4*s+i*1.2*s,-0.3,4.9, 1.16,1.7+0.6*F.rnd(),0.1, 0, plate(F,i,1), i%2?'corrugate':'rust');
    shade4(F, Math.min(-4.6*s,-1.2*s),Math.max(-4.6*s,-1.2*s), 2.0,4.4, 2.8,2.4); F.lamp(-2.6*s,2.3,1.9, 0.6,8); });
  A('ysc_plate_house','Plate and mud house',HOME,[0.25,0.65], 11,10,9,3, function(F){ var H=[6.2,5.2,6.6][F.variant], W=8.4, D=7.4;
    block(F, 0,0,-0.4, W,H,D, {});
    hood(F, F.variant===1?-1.6:0,0,3.7, 1.6,2.6, 0.9, RUSTC[0]);
    [[-2.6,H*0.68],[2.6,H*0.68]].forEach(function(p){ F.window(p[0],p[1],3.05, 0,1, 0.7,1.1); }); F.window(2.6,1.6,3.36, 0,1, 0.7,0.9);
    [[-2.6,-2.4],[2.4,-2.4],[2.4,1.2],[-2.6,1.2]].forEach(function(p,i){ F.cyl(p[0],H-0.2,p[1], 0.06,i<2?2.4:2.0, 0, STEELDC[0], 'rust'); });
    F.quad('corrugate',[-3,H+2.25,-2.8],[2.8,H+2.25,-2.8],[2.8,H+1.85,1.6],[-3,H+1.85,1.6], plate(F,4,4),[0,1,0]); F.quad('corrugate',[-3,H+2.2,-2.8],[-3,H+1.8,1.6],[2.8,H+1.8,1.6],[2.8,H+2.2,-2.8], STEELDC[0],[0,-1,0]);
    F.lamp(1.4,2.7,4.4, 0.7,9); });
  A('ysc_drum_house','Hull drum town house',HOME,[0.6,1], 15,13,17,2, function(F){
    block(F, 3.0,0,-0.4, 7.6,6.4,8.6, {mud:1});
    var wave=function(t){ return 3.5-0.75*Math.sin(PI*Math.min(1,t*1.05))+0.25*t; };                 /* a waisted tower, Gaudi's in hull plate */
    F.cyl(-3.4,-0.4,0.6, 3.8,1.5, 0, mud(F), 'adobe'); shell(F, -3.4,0.4,0.6, wave, 11.6, 10,16,{rib:2,ribR:0.09}); shell(F, -3.4,12.0,0.6, egg(3.3), 2.6, 4,16,{rib:4});
    [3.6,6.4,9.2].forEach(function(y,i){ pipesRound(F, -3.4,y,0.6, wave((y-0.4)/11.6), 12, 0.6, i*0.25); });
    [[4.6],[7.6],[10.4]].forEach(function(q){ F.roundWindow(-3.4,q[0],0.6+wave((q[0]-0.4)/11.6)+0.05, 0,1, 0.6, BRASSC[0], 6); });
    lantern(F, -3.4,14.5,0.6, 1.0); hood(F, 2.4,0,4.4, 1.9,3.0, 1.1, BRASSC[0]); F.window(5.0,3.9,3.7, 0,1, 0.9,1.4); F.window(0.6,4.6,3.6, 0,1, 0.8,1.2); });

  /* ---- trade ---- */
  A('ysc_arcade_shop','Arcade shop',['market/shop'],[0.2,0.7], 12,10,6.8,3, function(F){
    vault(F, 0,-1.2, 10.4,6.4,5.4, {ribs:3, dw:1.8, dh:2.6});
    F.arcade('rust', 0,0,4.0, 0, 3,3.3, 3.5,0.35, 0, F.variant===1?BRASSC[0]:RUSTC[1], { ow:2.6, oh:2.9 });
    F.quad('corrugate',[-5.2,3.5,4.3],[5.2,3.5,4.3],[5.0,4.0,1.6],[-5.0,4.0,1.6], plate(F,3,1),[0,1,0]); F.quad('corrugate',[5.2,3.44,4.3],[-5.2,3.44,4.3],[-5.0,3.94,1.6],[5.0,3.94,1.6], STEELDC[0],[0,-1,0]);
    F.box(-3.3,0,3.2, 2.2,0.9,0.7, 0, PLANKC[1], 'plank'); F.box(3.3,0,3.2, 2.2,0.9,0.7, 0, PLANKC[2], 'plank');
    [0,1,2,3].forEach(function(i){ F.box(-4.0+i*0.45,0.9,3.2, 0.32,0.2+0.1*i,0.4, 0.2*i, plate(F,i,9), 'rust'); LOCUS.drum(F, 2.6+i*0.5,0.9,3.2, plate(F,i,2), true, 0.3); });
    lantern(F, 0,4.05,4.0, 0.7); });
  A('ysc_vault_hall','Rib vault hall',['market/shop','tavern/inn'],[0.3,0.9], 20.4,26.4,13.7,2, function(F){
    vault(F, 0,-0.5, 17,23,11, {nx:14, ribs:6, ribR:0.42, dw:5.0, dh:5.4});
    [-6.6,6.6].forEach(function(x){ F.cyl(x,-0.4,11.8, 1.0,7.4, 0, mud(F), 'adobe'); F.cone(x,6.9,11.8, 1.1,2.2, 0, RUSTC[2], 'rust'); pipesRound(F, x,4.4,11.8, 0.95,7,0.5,0.2); });
    for(var i=0;i<4;i++) F.roundWindow([-4.2,4.2,-1.8,1.8][i], i<2?5.4:8.0, 10.95, 0,1, 0.7, BRASSC[0], 6);
    lantern(F, 0,11.1,8.0, 1.3); });
  A('ysc_breakers_shed','Breakers\' shed',['industry'],[0,0.6], 18,14,10.5,2, function(F){
    vault(F, 0,-1.4, 14,10,7.6, {nx:12, ribs:3, ribR:0.3, open:true}); F.card(0,0,-5.9, 12.0,3.4,0.2, 0);
    F.cyl(5.4,-0.2,-4.4, 0.8,10.2, 0, mud(F,1), 'adobe'); F.cyl(5.4,9.8,-4.4, 0.95,0.35, 0, STEELDC[0], 'rust'); F.box(5.2,0,-2.7, 2.2,1.3,1.8, 0, mud(F), 'adobe'); F.box(5.2,0.7,-1.78, 1.0,0.5,0.06, 0, PAL.flare, 'glowmat'); F.lamp(5.2,1.4,-1.2, 1.4,14);
    [-7.6,7.6].forEach(function(x){ F.beam(x,-0.3,6.0, x*0.9,8.6,4.2, 0.28,0.28, STEELDC[0], 'rust'); }); F.beam(-7.2,8.5,4.3, 7.2,8.5,4.3, 0.3,0.5, RUSTC[0], 'rust'); F.rod(-1.5,8.4,4.3, -1.5,3.6,4.3, 0.03, STEELDC[0], 'rust'); F.box(-1.5,1.9,4.3, 2.8,1.7,0.12, 0.5, RUSTC[2], 'rust');
    [[-5,-3],[-2.6,-3.4],[0.4,-2.6]].forEach(function(p,i){ F.box(p[0],0,p[1], 2.0,0.85,1.0, 0.1*i, PLANKC[i], 'plank'); F.box(p[0],0.85,p[1], 1.5,0.12,0.7, 0.3*i, plate(F,i,6), 'rust'); }); });
  A('ysc_sorting_yard','Sorting yard',['industry','market/shop'],[0,0.5], 18,14,4.5,2, function(F){
    var i; for(i=0;i<14;i++){ var x=-8.4+i*1.29; if(i!==6&&i!==7) F.box(x,-0.3,6.6, 1.2,1.6+0.7*F.rnd(),0.09, 0, plate(F,i,1), i%2?'corrugate':'rust'); F.box(x,-0.3,-6.6, 1.2,1.9+0.7*F.rnd(),0.09, 0, plate(F,i,2), i%3?'corrugate':'rust'); }
    for(i=0;i<10;i++) [-8.8,8.8].forEach(function(x,s){ F.box(x,-0.3,-5.9+i*1.31, 0.09,1.7+0.7*F.rnd(),1.22, 0, plate(F,i,s+3), 'rust'); });
    for(i=0;i<9;i++) F.box(-6.2+0.12*F.rnd(),0.09*i,-3.8, 2.6,0.07,2.0, 0.12*(F.rnd()-0.5), plate(F,i,4), 'rust');                                  /* plate, flat */
    for(i=0;i<9;i++) F.rod(-3.4,0.18+0.3*Math.floor(i/3),-5.0+0.34*(i%3), 1.6,0.18+0.3*Math.floor(i/3),-5.0+0.34*(i%3), 0.14, RUSTC[i%3], 'rust');   /* pipe and frame */
    for(i=0;i<5;i++) F.cyl(3.6+0.95*(i%3),0,-4.6+1.0*Math.floor(i/3), 0.42,0.7, 0, BRASSC[i%2], 'rust');                                             /* wire, in coils */
    for(i=0;i<7;i++) LOCUS.drum(F, 5.8+0.7*(i%3),0.0,1.0+0.7*Math.floor(i/3), plate(F,i,7), false, 0);
    shade4(F, -6.6,-0.6, 1.0,4.4, 3.4,2.8); F.box(-3.6,0,2.6, 4.2,0.9,1.1, 0, PLANKC[1], 'plank'); F.lamp(-3.6,2.6,2.6, 0.7,10); });

  /* ---- the town's own ---- */
  A('ysc_waypost','The waypost and assay house',['civic'],[0.5,1], 20.4,20.4,21,1, function(F){
    F.cyl(0,-0.4,0, 8.6,1.6, 0, mud(F), 'adobe'); shell(F, 0,1.0,0, egg(6.9), 13.4, 11,22,{rib:2,ribR:0.12});
    [0.2,0.36,0.52,0.68].forEach(function(t,i){ pipesRound(F, 0,1.0+13.4*t,0, egg(6.9)(t), 18-i*3, 0.8, 0.15*i); });
    [[-1,-1],[1,-1],[1,1],[-1,1]].forEach(function(s,i){ var x=s[0]*6.6,z=s[1]*6.6; F.cyl(x,-0.4,z, 2.3,1.6, 0, mud(F,i), 'adobe'); shell(F, x,1.0,z, egg(2.1), 6.4, 6,12,{rib:3}); pipesRound(F, x,4.0,z, egg(2.1)(0.47), 8,0.5,0.3); F.cyl(x,7.2,z, 0.3,0.7, 0, BRASSC[0], 'rust'); });
    F.archwall('rust', 0,1.2,7.2, 0, 5.2,6.0,2.2, 3.2,4.4, BRASSC[0], {}); F.door(0,6.9, 0,1, 2.6,3.7, PLANKC[0], 1.2, {style:'double'});
    LOCUS.stair(F, 0, 8.55+1.2*1.15, 0,-1, 1.2, 4.2, PLANKC[1]);
    lantern(F, 0,14.3,0, 2.3); [-3.1,3.1].forEach(function(x){ F.lamp(x,4.6,8.35, 1.0,14); }); });
  A('ysc_granary','Egg granaries on legs',['farm','civic'],[0,1], 12,12,10,1, function(F){
    [[-2.8,-2.8],[2.8,-2.8],[2.8,2.8],[-2.8,2.8]].forEach(function(p,i){ for(var k=0;k<6;k++){ var a=T2*k/6; F.cyl(p[0]+2.0*Math.cos(a),-0.4,p[1]+2.0*Math.sin(a), 0.2,1.8, 0, k%2?mud(F):RUSTC[0], k%2?'adobe':'rust'); }
      F.cyl(p[0],1.35,p[1], 2.5,0.25, 0, STEELDC[0], 'rust'); shell(F, p[0],1.55,p[1], egg(2.3), 6.6, 7,12,{rib:3}); F.cyl(p[0],8.0,p[1], 0.5,0.35, 0, BRASSC[0], 'rust'); LOCUS.ladder(F, p[0],0,p[1]+(p[1]>0?2.6:-2.6), 0,p[1]>0?1:-1, 3.4, TIMBERC[1]); }); });
  A('ysc_cistern','Roof-water cistern',['infrastructure'],[0,1], 13,13,8,1, function(F){
    F.cyl(0,-0.4,0, 5.6,1.0, 0, mud(F), 'adobe'); LOCUS.tank(F, 0,0, 5.0,6.0, STEELDC[1], { bands:4 }); pipesRound(F, 0,1.4,0, 5.0, 6, 0.5, 0.4);
    F.rod(-6.2,7.2,-2, -4.0,6.6,-1.2, 0.22, RUSTC[0], 'rust'); F.cyl(-6.2,-0.3,-2, 0.22,7.5, 0, RUSTC[0], 'rust'); F.box(0,0,5.9, 3.4,0.75,1.0, 0, STONEC[1], 'adobe'); F.box(0,0.68,5.9, 3.0,0.05,0.7, 0, 0x3e6a7a, 'glass'); });

  /* ---- the ranger post ---- */
  A('ysc_rangers_hall','The Rangers\' hall',['military','civic'],[0.4,1], 24,17,17,1, function(F){
    var cz=-0.80, N1=24, N2=20, NC=16, GLASSM=0x2e5850, CUPG=0x6a5842, i, r, s;
    function concretePatch(k, darkBias){
      var m=Math.abs(k*7+3)%9;
      if(darkBias && m<5) return m%2===0?STEELDC[3]:RUSTC[4];
      return [mud(F,0),STONEC[1],STONEC[2],mud(F,1),RUSTC[0],STEELDC[3],RUSTC[2],STONEC[1],RUSTC[4]][m];
    }
    function isPatchMetal(k, darkBias){ var m=Math.abs(k*7+3)%9; return (darkBias && m<5) || m===4 || m===5 || m===6 || m===8; }
    function ringRail(yc, rad, segs, skipFront){
      for(var k=0;k<segs;k++){
        var a0=T2*k/segs, a1=T2*(k+1)/segs, am=(a0+a1)*0.5;
        var x0=Math.cos(a0)*rad, z0=cz+Math.sin(a0)*rad, x1=Math.cos(a1)*rad, z1=cz+Math.sin(a1)*rad;
        if(skipFront && cz+Math.sin(am)*rad>5.75 && Math.abs(Math.cos(am)*rad)<2.45) continue;
        F.cyl(x0,yc,z0, 0.045,0.90, 0, STEELDC[3], 'rust');
        F.rod(x0,yc+0.88,z0, x1,yc+0.88,z1, 0.036, STEELDC[3], 'rust');
        F.rod(x0,yc+0.46,z0, x1,yc+0.46,z1, 0.028, STEELDC[3], 'rust');
      }
    }
    function walkRing(yTop, rIn, rOut, segs, skipFront){
      for(var k=0;k<segs;k++){
        var a0=T2*k/segs, a1=T2*(k+1)/segs, am=(a0+a1)*0.5, c0=Math.cos(a0), s0=Math.sin(a0), c1=Math.cos(a1), s1=Math.sin(a1);
        if(skipFront && cz+Math.sin(am)*rOut>6.35 && Math.abs(Math.cos(am)*rOut)<2.25) continue;
        F.quad('plaster', [c0*rIn,yTop,cz+s0*rIn],[c1*rIn,yTop,cz+s1*rIn],[c1*rOut,yTop,cz+s1*rOut],[c0*rOut,yTop,cz+s0*rOut], WHITEC[k%2?2:1], [0,1,0]);
        F.rod(c0*rIn,yTop+0.008,cz+s0*rIn, c0*rOut,yTop+0.008,cz+s0*rOut, 0.024, STEELDC[2], 'rust');
      }
    }
    /* Tier 0: radial stub piers, circular cantilevered concrete deck (y = 0.84 m, R = 7.45 m), rusted rim fascia & double-track entry ramp */
    F.cyl(0,-0.45,cz, 5.55,0.91, 0, STONEC[1], 'adobe');
    F.cyl(0,0.44,cz, 7.45,0.40, 0, STONEC[2], 'plaster');
    for(i=0;i<12;i++){
      var ap=T2*(i+0.5)/12, px=Math.cos(ap)*6.55, pz=cz+Math.sin(ap)*6.55;
      if(pz>5.4 && Math.abs(px)<2.8) continue;
      F.box(px,-0.45,pz, 0.85,0.92,1.15, -ap+PI*0.5, i%3===0?RUSTC[2]:STONEC[1], i%3===0?'rust':'adobe');
    }
    for(i=0;i<28;i++){
      var b0=T2*i/28, b1=T2*(i+1)/28, bm=(b0+b1)*0.5, cb0=Math.cos(b0), sb0=Math.sin(b0), cb1=Math.cos(b1), sb1=Math.sin(b1);
      if(cz+Math.sin(bm)*7.46>6.25 && Math.abs(Math.cos(bm)*7.46)<2.35) continue;
      var rc0=i%5===0?STEELDC[3]:(i%2===0?RUSTC[0]:RUSTC[2]);
      F.quad('rust', [cb0*7.47,0.42,cz+sb0*7.47],[cb1*7.47,0.42,cz+sb1*7.47],[cb1*7.47,0.86,cz+sb1*7.47],[cb0*7.47,0.86,cz+sb0*7.47], rc0, [Math.cos(bm),0,Math.sin(bm)]);
    }
    walkRing(0.862, 5.76, 7.06, 28, true);
    ringRail(0.84, 7.30, 28, true);
    [-2.22,2.22].forEach(function(rx){ F.cyl(rx,0.84,6.32, 0.05,0.90, 0, STEELDC[3], 'rust'); });
    /* Landing apron & flared double-track concrete/steel entry ramp (backed by LOCUS.stair for smooth CharacterBody3D ascent) */
    F.box(0,0.44,6.56, 4.55,0.40,0.44, 0, STONEC[2], 'plaster');
    LOCUS.stair(F, 0, 6.72+0.84*1.15, 0,-1, 0.84, 4.3, STONEC[1]);
    [-1.12,1.12].forEach(function(tx){
      F.quad('plaster', [tx-0.68,0.865,6.68],[tx+0.68,0.865,6.68],[tx+0.72,0.05,7.72],[tx-0.72,0.05,7.72], WHITEC[1], [0,0.8,0.6]);
      F.quad('rust', [tx-0.46,0.25,7.44],[tx+0.46,0.25,7.44],[tx+0.56,0.05,7.76],[tx-0.56,0.05,7.76], STEELDC[3], [0,0.8,0.6]);
    });
    F.quad('rust', [-0.16,0.87,6.68],[0.16,0.87,6.68],[0.18,0.055,7.72],[-0.18,0.055,7.72], RUSTC[2], [0,0.8,0.6]);
    [-1,1].forEach(function(sg){
      F.quad('rust', [sg*1.90,0.85,6.56],[sg*2.28,0.85,6.36],[sg*2.76,0.02,7.58],[sg*1.98,0.02,7.74], RUSTC[0], [sg*0.35,0.8,0.5]);
      F.tri('rust', [sg*2.28,0.85,6.36],[sg*2.28,0.42,6.36],[sg*2.76,0.02,7.58], RUSTC[2], [sg,0,0]);
    });

    /* Tier 1: hollow 24-segment patched concrete & hull-plate cylindrical drum (y = 0.84..4.42 m, R_in = 5.10, R_out = 5.52) */
    for(s=0;s<N1;s++){
      if(s===5 || s===6) continue; /* front (+z) blast-door portal at a = 75..105 deg */
      var a0=T2*s/N1, a1=T2*(s+1)/N1, am=(a0+a1)*0.5, c0=Math.cos(a0), s0=Math.sin(a0), c1=Math.cos(a1), s1=Math.sin(a1);
      var darkSide=(Math.cos(am)<-0.15 && Math.sin(am)>-0.25) || s===7 || s===8 || s===14 || s===15;
      var colLow=concretePatch(s, darkSide), famLow=isPatchMetal(s, darkSide)?'rust':'adobe';
      var colUp=concretePatch(s+5, darkSide), famUp=isPatchMetal(s+5, darkSide)?'rust':'plaster';
      var hasWin=(s>=0 && s<=4) || s===7 || s===8 || s===13 || s===14 || s===19 || s===20;
      /* Inner curved room wall (clean headroom inside oct(0,-0.80,4.70)) */
      F.quad('plaster', [c1*5.10,0.84,cz+s1*5.10],[c0*5.10,0.84,cz+s0*5.10],[c0*5.10,4.30,cz+s0*5.10],[c1*5.10,4.30,cz+s1*5.10], s%3===0?STEELDC[1]:STONEC[1], [-Math.cos(am),0,-Math.sin(am)]);
      if(hasWin){
        F.quad(famLow, [c0*5.52,0.84,cz+s0*5.52],[c1*5.52,0.84,cz+s1*5.52],[c1*5.50,2.02,cz+s1*5.50],[c0*5.50,2.02,cz+s0*5.50], colLow, [Math.cos(am),0,Math.sin(am)]);
        F.quad(famUp,  [c0*5.48,2.68,cz+s0*5.48],[c1*5.48,2.68,cz+s1*5.48],[c1*5.45,4.42,cz+s1*5.45],[c0*5.45,4.42,cz+s0*5.45], colUp,  [Math.cos(am),0,Math.sin(am)]);
        /* Recessed wire-mesh green-teal strip window */
        F.quad('dark',  [c0*5.34,2.03,cz+s0*5.34],[c1*5.34,2.03,cz+s1*5.34],[c1*5.34,2.67,cz+s1*5.34],[c0*5.34,2.67,cz+s0*5.34], ROOMC, [Math.cos(am),0,Math.sin(am)]);
        F.quad('glass', [c0*5.45,2.04,cz+s0*5.45],[c1*5.45,2.04,cz+s1*5.45],[c1*5.45,2.66,cz+s1*5.45],[c0*5.45,2.66,cz+s0*5.45], GLASSM, [Math.cos(am),0,Math.sin(am)]);
        F.rod(c0*5.50,2.02,cz+s0*5.50, c1*5.50,2.02,cz+s1*5.50, 0.035, STEELDC[3], 'rust');
        F.rod(c0*5.49,2.68,cz+s0*5.49, c1*5.49,2.68,cz+s1*5.49, 0.035, STEELDC[3], 'rust');
        F.rod(c0*5.49,2.02,cz+s0*5.49, c0*5.49,2.68,cz+s0*5.49, 0.038, STEELDC[3], 'rust');
        var cm=Math.cos(am), sm=Math.sin(am);
        F.rod(cm*5.48,2.03,cz+sm*5.48, cm*5.48,2.67,cz+sm*5.48, 0.025, STEELDC[3], 'rust');
        F.rod(c0*5.48,2.16,cz+s0*5.48, c1*5.48,2.54,cz+s1*5.48, 0.014, STEELDC[2], 'rust');
        F.rod(c0*5.48,2.54,cz+s0*5.48, c1*5.48,2.16,cz+s1*5.48, 0.014, STEELDC[2], 'rust');
      } else {
        F.quad(famLow, [c0*5.52,0.84,cz+s0*5.52],[c1*5.52,0.84,cz+s1*5.52],[c1*5.49,2.68,cz+s1*5.49],[c0*5.49,2.68,cz+s0*5.49], colLow, [Math.cos(am),0,Math.sin(am)]);
        F.quad(famUp,  [c0*5.49,2.68,cz+s0*5.49],[c1*5.49,2.68,cz+s1*5.49],[c1*5.45,4.42,cz+s1*5.45],[c0*5.45,4.42,cz+s0*5.45], colUp,  [Math.cos(am),0,Math.sin(am)]);
      }
      F.rod(c0*5.51,2.68,cz+s0*5.51, c1*5.51,2.68,cz+s1*5.51, 0.026, STEELDC[3], 'rust');
    }
    /* Recessed dark-steel double blast door + Yuni geometric script lintel plaque (0 Latin text) + solid ceiling soffit */
    [-1.46,1.46].forEach(function(jx){ F.box(jx,0.85,4.48, 0.28,3.42,0.72, 0, STEELDC[3], 'rust'); });
    F.box(0,3.78,4.50, 3.20,0.50,0.70, 0, STEELDC[3], 'rust');
    F.door(0,4.55, 0,1, 2.40,2.86, STEELDC[3], 0.85, {style:'double'});
    F.box(0,3.80,4.88, 2.42,0.38,0.06, 0, STEELDC[3], 'rust');
    for(i=0;i<11;i++){
      var gx=-1.00+i*0.20, gh=0.14+0.06*((i*3)%3);
      F.box(gx,3.88,4.93, 0.032,gh,0.02, (i%3-1)*0.18, ENAMEL, 'plaster');
      if(i%2===0) F.box(gx+0.04,3.88+gh*0.72,4.93, 0.09,0.028,0.02, 0, ENAMEL, 'plaster');
    }
    F.cyl(0,4.28,cz, 5.08,0.14, 0, STEELDC[1], 'plaster');

    /* Tier 2: 360-deg 2nd-storey balcony catwalk (R = 5.82, y = 4.56), upper battered drum, panoramic mesh windows & glowing louvered clerestory */
    F.cyl(0,4.43,cz, 5.82,0.13, 0, STONEC[2], 'plaster');
    for(i=0;i<24;i++){
      var d0=T2*i/24, d1=T2*(i+1)/24, dm=(d0+d1)*0.5;
      F.quad('rust', [Math.cos(d0)*5.85,4.28,cz+Math.sin(d0)*5.85],[Math.cos(d1)*5.85,4.28,cz+Math.sin(d1)*5.85],
        [Math.cos(d1)*5.85,4.58,cz+Math.sin(d1)*5.85],[Math.cos(d0)*5.85,4.58,cz+Math.sin(d0)*5.85], i%4===0?STEELDC[3]:RUSTC[0], [Math.cos(dm),0,Math.sin(dm)]);
    }
    walkRing(4.582, 4.34, 5.50, 24, false);
    ringRail(4.56, 5.70, 24, false);
    for(s=0;s<N2;s++){
      var u0=T2*s/N2, u1=T2*(s+1)/N2, um=(u0+u1)*0.5, cu0=Math.cos(u0), su0=Math.sin(u0), cu1=Math.cos(u1), su1=Math.sin(u1);
      var darkU=(Math.cos(um)<-0.05 && Math.sin(um)>-0.2) || s===6 || s===7 || s===12;
      var colU=concretePatch(s+3, darkU), famU=isPatchMetal(s+3, darkU)?'rust':'adobe';
      if(s===3){
        /* Front-right recessed upper terrace doorway opening onto the 2nd-storey circular catwalk */
        F.quad('plaster', [cu0*3.86,4.56,cz+su0*3.86],[cu1*3.86,4.56,cz+su1*3.86],[cu1*3.80,6.22,cz+su1*3.80],[cu0*3.80,6.22,cz+su0*3.80], WHITEC[2], [Math.cos(um),0,Math.sin(um)]);
        F.quad('plaster', [cu0*4.26,4.56,cz+su0*4.26],[cu0*3.86,4.56,cz+su0*3.86],[cu0*3.80,6.22,cz+su0*3.80],[cu0*4.00,6.22,cz+su0*4.00], STONEC[1], [-Math.sin(u0),0,Math.cos(u0)]);
        F.quad('plaster', [cu1*3.86,4.56,cz+su1*3.86],[cu1*4.26,4.56,cz+su1*4.26],[cu1*4.00,6.22,cz+su1*4.00],[cu1*3.80,6.22,cz+su1*3.80], STONEC[1], [Math.sin(u1),0,-Math.cos(u1)]);
        F.quad(famU, [cu0*4.00,6.22,cz+su0*4.00],[cu1*4.00,6.22,cz+su1*4.00],[cu1*3.92,6.56,cz+su1*3.92],[cu0*3.92,6.56,cz+su0*3.92], colU, [Math.cos(um),0,Math.sin(um)]);
      } else {
        F.quad(famU, [cu0*4.28,4.57,cz+su0*4.28],[cu1*4.28,4.57,cz+su1*4.28],[cu1*4.14,5.20,cz+su1*4.14],[cu0*4.14,5.20,cz+su0*4.14], colU, [Math.cos(um),0.15,Math.sin(um)]);
        F.quad('dark',  [cu0*3.96,5.21,cz+su0*3.96],[cu1*3.96,5.21,cz+su1*3.96],[cu1*3.86,5.89,cz+su1*3.86],[cu0*3.86,5.89,cz+su0*3.86], ROOMC, [Math.cos(um),0.15,Math.sin(um)]);
        F.quad('glass', [cu0*4.11,5.22,cz+su0*4.11],[cu1*4.11,5.22,cz+su1*4.11],[cu1*4.01,5.88,cz+su1*4.01],[cu0*4.01,5.88,cz+su0*4.01], GLASSM, [Math.cos(um),0.15,Math.sin(um)]);
        F.quad(famU, [cu0*4.02,5.90,cz+su0*4.02],[cu1*4.02,5.90,cz+su1*4.02],[cu1*3.92,6.56,cz+su1*3.92],[cu0*3.92,6.56,cz+su0*3.92], colU, [Math.cos(um),0.15,Math.sin(um)]);
        F.rod(cu0*4.13,5.20,cz+su0*4.13, cu0*4.03,5.90,cz+su0*4.03, 0.036, STEELDC[3], 'rust');
        F.rod(cu0*4.12,5.32,cz+su0*4.12, cu1*4.02,5.78,cz+su1*4.02, 0.014, STEELDC[2], 'rust');
        F.rod(cu0*4.02,5.78,cz+su0*4.02, cu1*4.12,5.32,cz+su1*4.12, 0.014, STEELDC[2], 'rust');
      }
    }
    /* Illuminated vertical-louvered clerestory grille band (y = 6.56..7.20 m) */
    F.cyl(0,6.56,cz, 3.84,0.62, 0, PAL.glowWarm, 'glowmat');
    for(i=0;i<52;i++){
      var al=T2*i/52, lx=Math.cos(al)*3.93, lz=cz+Math.sin(al)*3.93;
      F.box(lx,6.55,lz, 0.05,0.64,0.12, -al+PI*0.5, i%7===0?RUSTC[2]:STEELDC[3], 'rust');
    }
    [[0,4.2],[4.2,0],[0,-4.2],[-4.2,0]].forEach(function(lp){ F.lamp(lp[0],6.85,cz+lp[1], 0.9, 13); });

    /* Tier 3: overhanging mottled rust/charcoal saucer dome with 20 exhaust vent slots, half-patched ribbed cupola & 3 whip masts */
    F.cyl(0,7.18,cz, 4.30,0.18, 0, RUSTC[0], 'rust');
    for(s=0;s<N2;s++){
      var v0=T2*s/N2, v1=T2*(s+1)/N2, vm=(v0+v1)*0.5, cv0=Math.cos(v0), sv0=Math.sin(v0), cv1=Math.cos(v1), sv1=Math.sin(v1);
      var skCol=(s>=3 && s<=9)?(s%2?STONEC[2]:mud(F,0)):(s%3===0?STEELDC[3]:RUSTC[1]);
      F.quad(s>=3&&s<=9?'adobe':'rust', [cv0*4.26,7.36,cz+sv0*4.26],[cv1*4.26,7.36,cz+sv1*4.26],[cv1*3.96,7.90,cz+sv1*3.96],[cv0*3.96,7.90,cz+sv0*3.96], skCol, [Math.cos(vm),0.5,Math.sin(vm)]);
      /* Recessed dark exhaust vent slot + rust divider ribs (y = 7.90..8.32 m) */
      F.quad('dark', [cv0*3.80,7.94,cz+sv0*3.80],[cv1*3.80,7.94,cz+sv1*3.80],[cv1*3.48,8.28,cz+sv1*3.48],[cv0*3.48,8.28,cz+sv0*3.48], ROOMC, [Math.cos(vm),0.6,Math.sin(vm)]);
      F.rod(cv0*3.97,7.90,cz+sv0*3.97, cv0*3.61,8.32,cz+sv0*3.61, 0.085, s%4===0?STEELDC[3]:RUSTC[0], 'rust');
      F.rod(cv0*3.97,7.92,cz+sv0*3.97, cv1*3.97,7.92,cz+sv1*3.97, 0.055, RUSTC[2], 'rust');
      F.rod(cv0*3.61,8.31,cz+sv0*3.61, cv1*3.61,8.31,cz+sv1*3.61, 0.055, RUSTC[0], 'rust');
    }
    var saucerR=[3.62,3.16,2.62,2.02], saucerY=[8.32,8.88,9.40,9.86];
    for(r=0;r<3;r++) for(s=0;s<N2;s++){
      var w0=T2*s/N2, w1=T2*(s+1)/N2, wm=(w0+w1)*0.5;
      var sc=((r*5+s*3)%7<2)?STEELDC[3]:[RUSTC[0],RUSTC[1],RUSTC[2],RUSTC[3],RUSTC[4]][(r+s)%5];
      var r0s=saucerR[r], r1s=saucerR[r+1], rm=(r0s+r1s)*0.5, y0s=saucerY[r], y1s=saucerY[r+1], ym=(y0s+y1s)*0.5;
      ABYSS.grid(F, 'rust', [
        [[Math.cos(w0)*r0s,y0s,cz+Math.sin(w0)*r0s],[Math.cos(w1)*r0s,y0s,cz+Math.sin(w1)*r0s]],
        [[Math.cos(w0)*rm, ym, cz+Math.sin(w0)*rm], [Math.cos(w1)*rm, ym, cz+Math.sin(w1)*rm]],
        [[Math.cos(w0)*r1s,y1s,cz+Math.sin(w0)*r1s],[Math.cos(w1)*r1s,y1s,cz+Math.sin(w1)*r1s]]
      ], sc, { uv:[[[0,0],[0.5,0]],[[0,0.25],[0.5,0.25]],[[0,0.5],[0.5,0.5]]], hint:function(p){ return [p[0],0.85,p[2]-cz]; }, under:STEELDC[0] });
    }
    F.cyl(0,9.84,cz, 2.04,0.18, 0, RUSTC[2], 'rust');
    /* Half-glazed, half-patched bronze-ribbed observation cupola (y = 10.00..11.88 m, R = 1.84 -> 0.34 m) */
    for(r=0;r<5;r++){
      var t0c=r/5, t1c=(r+1)/5, rcA=1.84*Math.cos(t0c*1.38), rcB=1.84*Math.cos(t1c*1.38), ycA=10.00+1.88*Math.sin(t0c*1.38), ycB=10.00+1.88*Math.sin(t1c*1.38);
      for(s=0;s<NC;s++){
        var k0=T2*s/NC, k1=T2*(s+1)/NC, km=(k0+k1)*0.5;
        var patched=(s>=5 && s<=9) || (r===0 && s%3===0) || (r===3 && s===12);
        F.quad(patched?'rust':'glass',
          [Math.cos(k0)*rcA,ycA,cz+Math.sin(k0)*rcA],[Math.cos(k1)*rcA,ycA,cz+Math.sin(k1)*rcA],
          [Math.cos(k1)*rcB,ycB,cz+Math.sin(k1)*rcB],[Math.cos(k0)*rcB,ycB,cz+Math.sin(k0)*rcB],
          patched?(s%2?STEELDC[3]:RUSTC[2]):CUPG, [Math.cos(km),0.6,Math.sin(km)]);
        F.rod(Math.cos(k0)*rcA*1.015,ycA,cz+Math.sin(k0)*rcA*1.015, Math.cos(k0)*rcB*1.015,ycB,cz+Math.sin(k0)*rcB*1.015, 0.032, RUSTC[1], 'rust');
        F.rod(Math.cos(k0)*rcB*1.015,ycB,cz+Math.sin(k0)*rcB*1.015, Math.cos(k1)*rcB*1.015,ycB,cz+Math.sin(k1)*rcB*1.015, 0.026, RUSTC[1], 'rust');
      }
    }
    F.cyl(0,11.82,cz, 0.44,0.16, 0, STEELDC[3], 'rust');
    /* 3 vertical scrap-steel comms whip antenna masts (apex 16.55 m, rear-left collar 15.25 m, front-right saucer bracket 14.15 m) */
    F.mcone('rust', 0,11.96,cz, 0.30,0.12,0.58, STEELDC[3], 10, {});
    F.cyl(0,12.50,cz, 0.065,2.10, 0, STEELDC[3], 'rust'); F.cyl(0,14.55,cz, 0.038,2.00, 0, STEELDC[3], 'rust'); F.cyl(0,16.15,cz, 0.075,0.40, 0, STEELDC[3], 'rust');
    F.cyl(-0.56,9.94,cz-1.72, 0.16,0.48, 0, STEELDC[3], 'rust'); F.cyl(-0.56,10.40,cz-1.72, 0.048,2.60, 0, STEELDC[3], 'rust'); F.cyl(-0.56,12.95,cz-1.72, 0.028,2.30, 0, STEELDC[3], 'rust'); F.cyl(-0.56,14.95,cz-1.72, 0.06,0.32, 0, STEELDC[3], 'rust');
    F.box(0.58,8.42,cz+2.88, 0.40,0.68,0.46, 0, STEELDC[3], 'rust'); F.cyl(0.58,9.06,cz+2.88, 0.055,2.75, 0, STEELDC[3], 'rust'); F.cyl(0.58,11.78,cz+2.88, 0.032,2.38, 0, STEELDC[3], 'rust'); F.cyl(0.58,13.84,cz+2.88, 0.065,0.34, 0, STEELDC[3], 'rust');
  });
  A('ysc_barracks','Rangers\' barracks',['military'],[0.2,0.7], 11,25,6.5,1, function(F){ vault(F, 0,0, 8.6,22,5.2, {nx:10, ribs:7, ribR:0.22, dw:2.2, dh:2.8}); F.box(0,3.7,10.95, 1.6,0.9,0.08, 0, PAL.paintYellow[0], 'rust'); F.cyl(2.2,3.4,-6, 0.18,3.0, 0, RUSTC[0], 'rust'); F.lamp(0,3.4,11.6, 0.8,11); });
  A('ysc_watch_tower','Hyperboloid watch tower',['military'],[0.2,1], 9,9,25,1, function(F){
    F.cyl(0,-0.4,0, 4.2,0.8, 0, mud(F), 'adobe'); hyper(F, 0,0.2,0, 3.7,2.7,17, 12, 1.75, 0.10, RUSTC[0]); F.cyl(0,17.1,0, 3.4,0.25, 0, STEELDC[0], 'rust'); F.cyl(0,17.3,0, 2.0,2.7, 0, plate(F,1,1), 'rust'); F.mcone('rust', 0,20.6,0, 3.6,0.3,1.5, RUSTC[2], 14, {});
    for(var i=0;i<8;i++){ var a=T2*i/8, b=T2*(i+1)/8; F.cyl(3.2*Math.cos(a),17.3,3.2*Math.sin(a), 0.06,3.4, 0, STEELDC[0], 'rust'); F.rod(3.2*Math.cos(a),18.4,3.2*Math.sin(a), 3.2*Math.cos(b),18.4,3.2*Math.sin(b), 0.04, STEELDC[0], 'rust'); }
    F.door(0,2.02, 0,1, 0.9,2.0, PLANKC[2], 17.35); F.cyl(0,0,0, 0.35,17.1, 0, RUSTC[1], 'rust'); LOCUS.ladder(F, 0,0.3,0.42, 0,1, 16.8, STEELDC[1]); gun(F, 0,17.35,2.35-0.9); lantern(F, 0,22.0,0, 1.0); });
  A('ysc_bounty_board','The Rangers\' bounty board',['military'],[0,1], 4,2,3.4,1, function(F){
    [-1.6,1.6].forEach(function(x){ F.cyl(x,-0.4,0, 0.1,3.4, 0, RUSTC[0], 'rust'); }); F.box(0,0.9,0, 3.3,1.8,0.1, 0, PLANKC[1], 'plank'); F.quad('corrugate',[-2,3.1,-0.9],[2,3.1,-0.9],[2,2.8,0.9],[-2,2.8,0.9], RUSTC[2],[0,1,0]); F.quad('corrugate',[-2,3.05,-0.9],[-2,2.75,0.9],[2,2.75,0.9],[2,3.05,-0.9], STEELDC[0],[0,-1,0]);
    [[-1.1,1.9],[-0.3,2.0],[0.6,1.85],[-0.8,1.15],[0.3,1.2],[1.15,1.2]].forEach(function(b,i){ F.box(b[0],b[1],0.07, 0.55,0.6,0.02, 0, i===2?PAL.paintYellow[0]:WHITEC[i%4], 'plaster'); }); F.lamp(1.2,2.5,0.6, 0.6,8); });
  A('ysc_wall','Hull plate wall',['military'],[0,1], 12,3,7.5,3, function(F){
    F.fr8(0,-0.6,0, 12.1,2.6,2.4, 0, mud(F), 'adobe'); for(var i=0;i<6;i++){ var h=4.4+1.1*F.rnd(), x=-5+i*2; F.box(x,1.5,0.18, 1.96,h,0.12, 0, plate(F,i,1), i%2?'corrugate':'rust'); F.box(x,1.5,-0.02, 1.96,h-0.1,0.1, 0, STEELDC[0], 'rust'); }
    [-5.6,-1.9,1.9,5.6].forEach(function(x){ F.cyl(x,-0.5,-0.25, 0.17,7.4, 0, RUSTC[0], 'rust'); F.beam(x,4.8,-0.3, x,0.2,-1.35, 0.14,0.14, STEELDC[0], 'rust'); }); F.beam(-6,4.6,-0.22, 6,4.6,-0.22, 0.16,0.22, RUSTC[2], 'rust'); pipesRow(F, -5.6,5.6,3.4,0.2,1,7,0.8); });
  A('ysc_gate','Rib gate',['military'],[0,1], 18.8,7,15,1, function(F){
    [-6.4,6.4].forEach(function(x,i){ block(F, x,0,0, 5.0,9.4,5.4, {rows:2,mud:i,mudH:4.0}); gun(F, x,9.4,0); });
    [-1.6,0,1.6].forEach(function(z){ F.archband('rust', 0,0,z, 0, 7.6,9.6, 0.7,0.5, RUSTC[0], {}); }); F.archwall('rust', 0,0,-0.4, 0, 8.2,10.2,0.5, 5.6,6.6, plate(F,2,2), {});
    [-1,1].forEach(function(s){ F.box(s*4.1,0,2.0, 0.18,5.6,2.9, 0.25*s, PLANKC[0], 'plank'); }); lantern(F, 0,10.3,0, 2.0); F.lamp(-3.2,4.4,3.0, 1.0,14); F.lamp(3.2,4.4,3.0, 1.0,14); });
})();
