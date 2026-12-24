#!/usr/bin/env node
/* Scrap Voth's adoption of core/modhouse P1-P11 (settlements/voth/catalog/mod/voth-scrap-mod-p.js), checked by
   core/modhouse/kit-p.js: the record digest the same with the helpers loaded, the seed menu (P3) as the drawer seeds it and as
   kit_pack and kit_rooms pack it, and each proposal on VSMOD's houses. node settlements/voth/catalog/tests/test-voth-scrap-mod-p.js */
'use strict';
require('../../../../core/modhouse/kit-p.js').run(require.resolve('../mod/voth-scrap-mod-p.js'));
