// ================================================================= 88y. BLAKHED'S CHAPTER SHEET: the town's stone on the Tungang pack
// The chapter's rubble (MAT.bkcRubble, extra/87hs-bk-halls.js) takes the Tungang pack's rock.old_stone_wall ('stone', the
// set the Fellgang houses of Blakhed wear) and its slabs (MAT.bkcSlab) the pack's flow-banded basalt ('hewn'); loaded from
// dist/blakhed-chapter.tex.tungang.js by 88x-matlib-pack-tungang.js, those two families alone. Bound on their own, so no other
// MAT key takes a Tungang set; the Vernacular's own bind (kits/iziz-vernacular/targets/sheet/88y-vsheet-matlib.js, read in
// place) binds the rest. ?mat=proc binds nothing.
const BKCH_MATLIB=KMAT.bindMat('tungang',{bkcRubble:MAT.bkcRubble,bkcSlab:MAT.bkcSlab},{alias:{bkcRubble:'stone',bkcSlab:'hewn'}});
