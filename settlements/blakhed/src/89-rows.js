/* ================================================================= BLAKHED SETTLEMENT PAGE HEADER
   [G data] Standalone core/engine settlement header for Blakhed: disables the kit-sheet FAMILIES grid and enables
   default-ON interiors (`KIT.interiorsDefaultOn = true`; `?interiors=0` disables). */

const TITLE = 'BLAKHED — MARKET PEACE OF THE FELLGANGS';
const FAMILIES = [];
if (typeof KIT !== 'undefined') KIT.interiorsDefaultOn = true;
