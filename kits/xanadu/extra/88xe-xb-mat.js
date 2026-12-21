/* ================================================================= THE BLACK NINTH: the kit-local materials and items (PLAN-BANDITS.md XB1)
   [draw]. The families materials.json names xb* (drawn only by build.py --bandits; the other pages leave them out, XB_ONLY), made
   here so the sheet's library bind (targets/sheet/88y-xasheet-matlib.js, KMAT.bindMat) finds them: this file sorts before it.
   The procedural maps are only ?mat=proc's look. The parts' drawers are 88zf's. */
MAT.xbBasalt=xStd({map:TEX.xRubble,roughness:.97});MAT.xbFlag=xStd({map:TEX.xRock,roughness:.95});MAT.xbTent=xStd({roughness:.96});
MAT.xbFelt=xStd({roughness:.98});MAT.xbDung=xStd({map:TEX.xEarth,roughness:1});MAT.xbGut=xStd({roughness:.7});
MAT.xbJuniper=xStd({roughness:.9});MAT.xbTurf=xStd({map:TEX.xEarth,roughness:1});MAT.xbRug=xStd({roughness:.96});
MAT.xbYak=xStd({roughness:1});MAT.xbLacq=xStd({roughness:.35});
vWorldUV(MAT.xbBasalt,.5);vWorldUV(MAT.xbFlag,.5);vWorldUV(MAT.xbTent,.625);vWorldUV(MAT.xbFelt,.7);vWorldUV(MAT.xbDung,.8);
vWorldUV(MAT.xbGut,1);vWorldUV(MAT.xbJuniper,1);vWorldUV(MAT.xbTurf,.5);vWorldUV(MAT.xbRug,.8);vWorldUV(MAT.xbYak,1);vWorldUV(MAT.xbLacq,1);
kdef('xbBasB',VBOX,MAT.xbBasalt);kdef('xbFlagB',VBOX,MAT.xbFlag);kdef('xbTentB',VBOX,MAT.xbTent);kdef('xbFeltB',VBOX,MAT.xbFelt);
kdef('xbDungB',VBOX,MAT.xbDung);kdef('xbGutB',VBOX,MAT.xbGut);kdef('xbJunB',VBOX,MAT.xbJuniper);kdef('xbTurfB',VBOX,MAT.xbTurf);
kdef('xbRugB',VBOX,MAT.xbRug);kdef('xbYakB',VBOX,MAT.xbYak);kdef('xbLacqB',VBOX,MAT.xbLacq);
kdef('xbBat96',XBAT96,MAT.xbBasalt);kdef('xbBat92',XBAT92,MAT.xbBasalt);kdef('xbBat86',XBAT86,MAT.xbBasalt);kdef('xbBat80',XBAT80,MAT.xbBasalt);
/* a curtain wall's block: battered across its thickness only (71's XBATZ), so a run's ends stand plumb and meet a tower or bastion */
kdef('xbWallZ',XBATZ,MAT.xbBasalt);
/* a juniper pole (six sides, standing on y 0, r 1, h 1) */
kdef('xbPole',new THREE.CylinderGeometry(1,1,1,6).translate(0,.5,0),MAT.xbJuniper);
/* the black tent: a low ridge, the walls hanging plumb to .62 of the height, the ends closed; 1 x 1 x 1 standing on y 0, its long
   side along x, the flap's wall at +z */
const XB_TENT_GEO=(function(){const S=new THREE.Shape();const P=[[-.5,0],[-.5,.62],[-.26,.9],[0,1],[.26,.9],[.5,.62],[.5,0]];
 S.moveTo(P[0][0],P[0][1]);for(let i=1;i<P.length;i++)S.lineTo(P[i][0],P[i][1]);S.lineTo(P[0][0],P[0][1]);
 const g=new THREE.ExtrudeGeometry(S,{depth:1,bevelEnabled:false});g.translate(0,0,-.5);g.rotateY(Math.PI/2);return g;})();
kdef('xbTentG',XB_TENT_GEO,MAT.xbTent);
/* a prayer wheel (twelve sides, standing on y 0, r 1, h 1): the Ninth's, lacquered black, turned the wrong way */
kdef('xbWheel',new THREE.CylinderGeometry(1,1,1,12).translate(0,.5,0),MAT.xPaint);

