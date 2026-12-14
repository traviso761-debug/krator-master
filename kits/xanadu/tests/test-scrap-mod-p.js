#!/usr/bin/env node
/* Scrap Xanadu's adoption of core/modhouse P1-P11 (kits/xanadu/scrap-mod-p.js), checked by core/modhouse/kit-p.js: the record digest
   the same with the helpers loaded, the seed menu (P3) as the drawer seeds it and as kit_pack and kit_rooms pack it, and each
   proposal on XSMOD's houses. node kits/xanadu/tests/test-scrap-mod-p.js */
'use strict';
require('../../../core/modhouse/kit-p.js').run(require.resolve('../scrap-mod-p.js'));
