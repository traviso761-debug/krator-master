// ================================================================= 88y. VERGE'S CHAPTER SHEET: the banco on the Locus pack
// The chapter's banco (MAT.vgBanco, extra/87hs-vg-halls.js) takes the Locus pack's earth.banco set (settlements/locus/tex
// 'adobe', the set the Yuni and Locus buildings wear on Verge's page; loaded from dist/verge-chapter.tex.locus.js by
// 88x-matlib-pack-locus.js, that family alone). Bound on its own, so no other MAT key takes a Locus set; the Vernacular's
// own bind (kits/iziz-vernacular/targets/sheet/88y-vsheet-matlib.js, read in place) binds the rest. ?mat=proc binds nothing.
// The scarp's laterite (MAT.vgRock) takes the Vernacular pack's rock (rubbleK: rock.rocks013) the same way.
const VGCH_MATLIB=Object.assign(KMAT.bindMat('locus',{vgBanco:MAT.vgBanco},{alias:{vgBanco:'adobe'}}),
 KMAT.bindMat('iziz-vernacular',{vgRock:MAT.vgRock},{alias:{vgRock:'rubbleK'}}));
