/* ================================================================= JIMJAM: the sheet's group transform, kept round the Vernacular's helpers
   [draw] The kit sheet takes the Iziz Vernacular's helpers (69c-vern-helpers.js, read in place) for the Order's chapterhouse on core/hall
   (87hs-jj-halls.js). 69c turns useGroupXF / endGroupXF into a stack that composes a child group onto its parent and wraps kput for a
   scaled group; Jimjam's accessories (jjPlaceAccessory: the braziers, lamps and pieces a building sets down) open a group of their own
   in the world's frame inside a building's, which the stack would compose twice. So the sheet keeps its own three here, before 69c,
   and 69c5-jj-xf-restore.js puts them back after it: the chapter opens no nested group and is never scaled, so it draws the same. */
const JJ_XF0={use:useGroupXF,end:endGroupXF,kput:kput};
