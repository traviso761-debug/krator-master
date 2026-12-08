# Krator: port index

*Written by `tools/audit_port.py`. Do not edit; rerun it. The plan is `GODOT-PLAN.md`; each build's tags are in its `PORT.md`.*

KB of source per tag. `[G data]` is what crosses over as it is; `[web]` is what `core/host/` absorbs; `[draw]` crosses over as meshes through the exporter; `[G shader]` is rewritten once; `[G native]` is not ported. "split" counts the fragments whose note says they mix data with drawing or host code. Exporter, probe and assert say what the port can test against today.

| Build | Frags | KB | [G data] | [G shader] | [G native] | [web] | [draw] | split | exporter | probe | assert |
|---|---|---|---|---|---|---|---|---|---|---|---|
| [`core`](core/PORT.md) | 587 | 8352 | 5081 | 588 | 128 | 1426 | 1128 | 41 | atmos, biome |  |  |
| [`settlements/arcodiga`](settlements/arcodiga/PORT.md) | 18 | 261 | 149 | 0 | 0 | 49 | 62 | 1 | biome, atmos |  | yes |
| [`settlements/ardent`](settlements/ardent/PORT.md) | 11 | 142 | 91 | 0 | 0 | 39 | 12 | 0 | atmos |  | yes |
| [`settlements/azure-dream`](settlements/azure-dream/PORT.md) | 28 | 138 | 46 | 0 | 0 | 50 | 42 | 3 |  | yes | yes |
| [`settlements/basilisk`](settlements/basilisk/PORT.md) | 5 | 115 | 49 | 0 | 0 | 7 | 58 | 0 |  | yes | yes |
| [`settlements/battered-port`](settlements/battered-port/PORT.md) | 16 | 168 | 96 | 0 | 0 | 47 | 25 | 1 | biome, atmos |  | yes |
| [`settlements/beacon`](settlements/beacon/PORT.md) | 14 | 105 | 57 | 0 | 0 | 38 | 10 | 2 |  |  | yes |
| [`settlements/blakhed`](settlements/blakhed/PORT.md) | 13 | 164 | 112 | 0 | 0 | 49 | 3 | 1 | atmos | yes | yes |
| [`settlements/dalab`](settlements/dalab/PORT.md) | 46 | 416 | 44 | 27 | 10 | 36 | 300 | 7 | atmos | yes | yes |
| [`settlements/dhelv`](settlements/dhelv/PORT.md) | 18 | 230 | 72 | 0 | 0 | 152 | 6 | 2 | atmos | yes | yes |
| [`settlements/dilihan`](settlements/dilihan/PORT.md) | 11 | 257 | 142 | 0 | 0 | 30 | 85 | 0 | atmos |  | yes |
| [`settlements/drum`](settlements/drum/PORT.md) | 22 | 388 | 184 | 0 | 1 | 72 | 131 | 3 | atmos |  | yes |
| [`settlements/eternian-canal`](settlements/eternian-canal/PORT.md) | 9 | 129 | 104 | 0 | 0 | 1 | 24 | 0 | atmos | yes | yes |
| [`settlements/flashing-eye`](settlements/flashing-eye/PORT.md) | 19 | 275 | 144 | 0 | 0 | 74 | 58 | 2 |  | yes | yes |
| [`settlements/fleetborn-cove`](settlements/fleetborn-cove/PORT.md) | 14 | 248 | 133 | 0 | 0 | 31 | 83 | 0 | biome, atmos |  | yes |
| [`settlements/floating-city`](settlements/floating-city/PORT.md) | 18 | 337 | 140 | 0 | 0 | 53 | 143 | 1 | biome, atmos |  | yes |
| [`settlements/fulcrum`](settlements/fulcrum/PORT.md) | 6 | 28 | 13 | 0 | 0 | 1 | 14 | 0 | atmos | yes | yes |
| [`settlements/gihon`](settlements/gihon/PORT.md) | 11 | 167 | 131 | 0 | 0 | 25 | 11 | 1 |  |  | yes |
| [`settlements/gila`](settlements/gila/PORT.md) | 6 | 88 | 49 | 0 | 0 | 4 | 35 | 0 |  | yes | yes |
| [`settlements/girder`](settlements/girder/PORT.md) | 41 | 573 | 138 | 7 | 37 | 39 | 352 | 14 | atmos | yes | yes |
| [`settlements/highlands`](settlements/highlands/PORT.md) | 43 | 322 | 46 | 6 | 13 | 75 | 182 | 4 |  | yes | yes |
| [`settlements/hook`](settlements/hook/PORT.md) | 19 | 208 | 108 | 0 | 0 | 78 | 21 | 1 |  |  | yes |
| [`settlements/iguana`](settlements/iguana/PORT.md) | 4 | 16 | 15 | 0 | 0 | 0 | 1 | 0 |  |  |  |
| [`settlements/isle-demo`](settlements/isle-demo/PORT.md) | 24 | 376 | 281 | 0 | 0 | 84 | 11 | 2 |  |  | yes |
| [`settlements/iziz`](settlements/iziz/PORT.md) | 94 | 1022 | 217 | 6 | 45 | 129 | 626 | 6 | fixtures, atmos | yes | yes |
| [`settlements/jimjam`](settlements/jimjam/PORT.md) | 56 | 979 | 238 | 26 | 10 | 82 | 624 | 7 | atmos | yes | yes |
| [`settlements/kirstabal`](settlements/kirstabal/PORT.md) | 11 | 116 | 82 | 0 | 0 | 33 | 1 | 0 |  |  | yes |
| [`settlements/komodo`](settlements/komodo/PORT.md) | 4 | 15 | 14 | 0 | 0 | 0 | 1 | 0 |  |  |  |
| [`settlements/ledge`](settlements/ledge/PORT.md) | 14 | 67 | 48 | 0 | 0 | 11 | 8 | 0 | atmos |  | yes |
| [`settlements/lightwall`](settlements/lightwall/PORT.md) | 10 | 77 | 30 | 0 | 0 | 40 | 6 | 0 |  |  | yes |
| [`settlements/locus`](settlements/locus/PORT.md) | 46 | 431 | 107 | 5 | 19 | 117 | 183 | 7 | atmos | yes | yes |
| [`settlements/loj-twenny`](settlements/loj-twenny/PORT.md) | 13 | 84 | 42 | 0 | 0 | 27 | 15 | 2 |  | yes | yes |
| [`settlements/longsong`](settlements/longsong/PORT.md) | 32 | 652 | 199 | 0 | 0 | 115 | 339 | 1 | biome, atmos | yes | yes |
| [`settlements/marches`](settlements/marches/PORT.md) | 6 | 14 | 7 | 0 | 0 | 2 | 4 | 0 |  |  | yes |
| [`settlements/mavs-refuge`](settlements/mavs-refuge/PORT.md) | 41 | 677 | 64 | 0 | 17 | 271 | 325 | 3 | atmos | yes | yes |
| [`settlements/mirabilis`](settlements/mirabilis/PORT.md) | 9 | 188 | 51 | 0 | 0 | 1 | 136 | 0 | atmos | yes | yes |
| [`settlements/mungo`](settlements/mungo/PORT.md) | 22 | 212 | 118 | 0 | 5 | 48 | 41 | 4 | atmos | yes | yes |
| [`settlements/noahs-regret`](settlements/noahs-regret/PORT.md) | 34 | 251 | 36 | 13 | 0 | 67 | 135 | 4 | atmos | yes | yes |
| [`settlements/nulab`](settlements/nulab/PORT.md) | 13 | 165 | 111 | 0 | 0 | 52 | 2 | 0 |  |  | yes |
| [`settlements/opal-ford`](settlements/opal-ford/PORT.md) | 8 | 79 | 33 | 0 | 0 | 37 | 9 | 1 |  |  | yes |
| [`settlements/pher`](settlements/pher/PORT.md) | 6 | 68 | 42 | 0 | 0 | 23 | 3 | 0 |  |  | yes |
| [`settlements/pinnacle-rock`](settlements/pinnacle-rock/PORT.md) | 33 | 373 | 191 | 0 | 0 | 26 | 155 | 1 | biome, atmos | yes | yes |
| [`settlements/qiblai`](settlements/qiblai/PORT.md) | 11 | 120 | 35 | 0 | 0 | 71 | 14 | 3 |  | yes | yes |
| [`settlements/reedlake`](settlements/reedlake/PORT.md) | 43 | 360 | 61 | 31 | 0 | 19 | 249 | 4 | atmos | yes | yes |
| [`settlements/screamers`](settlements/screamers/PORT.md) | 81 | 581 | 32 | 19 | 27 | 34 | 469 | 6 |  | yes | yes |
| [`settlements/shade`](settlements/shade/PORT.md) | 19 | 164 | 51 | 0 | 0 | 65 | 48 | 1 | atmos | yes | yes |
| [`settlements/shelf`](settlements/shelf/PORT.md) | 12 | 53 | 41 | 0 | 0 | 9 | 3 | 0 | atmos |  | yes |
| [`settlements/shumar`](settlements/shumar/PORT.md) | 13 | 159 | 114 | 0 | 0 | 8 | 38 | 1 | atmos | yes | yes |
| [`settlements/skink`](settlements/skink/PORT.md) | 3 | 11 | 11 | 0 | 0 | 0 | 0 | 0 |  |  |  |
| [`settlements/skywatch`](settlements/skywatch/PORT.md) | 11 | 177 | 101 | 0 | 0 | 25 | 50 | 0 | atmos |  | yes |
| [`settlements/span`](settlements/span/PORT.md) | 9 | 108 | 74 | 0 | 0 | 16 | 19 | 0 | atmos |  | yes |
| [`settlements/strongwall`](settlements/strongwall/PORT.md) | 6 | 14 | 6 | 0 | 0 | 8 | 0 | 0 |  |  | yes |
| [`settlements/tallwalls`](settlements/tallwalls/PORT.md) | 14 | 125 | 60 | 0 | 0 | 7 | 57 | 1 | atmos | yes | yes |
| [`settlements/tempest`](settlements/tempest/PORT.md) | 16 | 82 | 42 | 0 | 0 | 11 | 29 | 1 |  |  | yes |
| [`settlements/thalaba`](settlements/thalaba/PORT.md) | 13 | 86 | 60 | 0 | 0 | 16 | 10 | 1 |  |  | yes |
| [`settlements/torus`](settlements/torus/PORT.md) | 23 | 520 | 237 | 0 | 1 | 93 | 189 | 3 | atmos |  | yes |
| [`settlements/tuatara`](settlements/tuatara/PORT.md) | 3 | 13 | 13 | 0 | 0 | 0 | 0 | 0 |  |  |  |
| [`settlements/urundashi`](settlements/urundashi/PORT.md) | 13 | 119 | 84 | 0 | 0 | 8 | 27 | 1 | atmos | yes | yes |
| [`settlements/verge`](settlements/verge/PORT.md) | 20 | 286 | 108 | 12 | 6 | 110 | 49 | 1 | biome | yes | yes |
| [`settlements/viridian`](settlements/viridian/PORT.md) | 11 | 73 | 27 | 0 | 0 | 17 | 29 | 0 |  |  | yes |
| [`settlements/voth`](settlements/voth/PORT.md) | 111 | 2986 | 1195 | 0 | 106 | 470 | 1216 | 38 | own | yes | yes |
| [`settlements/xanadu`](settlements/xanadu/PORT.md) | 55 | 1536 | 1148 | 20 | 10 | 80 | 279 | 5 | atmos | yes | yes |
| [`settlements/xanadu-lake`](settlements/xanadu-lake/PORT.md) | 12 | 2283 | 2255 | 0 | 0 | 20 | 8 | 1 |  |  | yes |
| [`settlements/xanadu-works`](settlements/xanadu-works/PORT.md) | 5 | 25 | 10 | 0 | 0 | 15 | 0 | 0 |  |  | yes |
| [`settlements/ys`](settlements/ys/PORT.md) | 82 | 1194 | 257 | 18 | 96 | 106 | 717 | 2 | atmos | yes | yes |
| [`settlements/yuni`](settlements/yuni/PORT.md) | 55 | 868 | 131 | 13 | 18 | 170 | 535 | 11 | fixtures | yes | yes |
| [`kits/ancient-transit`](kits/ancient-transit/PORT.md) | 25 | 331 | 155 | 0 | 0 | 42 | 134 | 1 | biome, atmos |  | yes |
| [`kits/ancients`](kits/ancients/PORT.md) | 336 | 3970 | 830 | 39 | 176 | 49 | 2877 | 13 | atmos | yes | yes |
| [`kits/ancients-interiors`](kits/ancients-interiors/PORT.md) | 13 | 123 | 107 | 0 | 0 | 16 | 0 | 0 |  |  | yes |
| [`kits/arcoforte`](kits/arcoforte/PORT.md) | 12 | 219 | 123 | 0 | 0 | 13 | 83 | 0 | atmos |  | yes |
| [`kits/ash-nomads`](kits/ash-nomads/PORT.md) | 13 | 91 | 34 | 0 | 0 | 1 | 55 | 0 | atmos |  | yes |
| [`kits/beast-riders`](kits/beast-riders/PORT.md) | 18 | 449 | 15 | 0 | 0 | 14 | 420 | 3 |  |  | yes |
| [`kits/cascade`](kits/cascade/PORT.md) | 16 | 237 | 82 | 0 | 0 | 30 | 125 | 0 | biome |  | yes |
| [`kits/catalog`](kits/catalog/PORT.md) | 68 | 3872 | 32 | 0 | 0 | 28 | 3813 | 3 | atmos |  | yes |
| [`kits/chichani`](kits/chichani/PORT.md) | 12 | 166 | 44 | 0 | 0 | 1 | 121 | 1 | atmos |  | yes |
| [`kits/construction`](kits/construction/PORT.md) | 5 | 35 | 0 | 0 | 0 | 20 | 15 | 0 | atmos | yes | yes |
| [`kits/coyote`](kits/coyote/PORT.md) | 21 | 175 | 17 | 0 | 0 | 9 | 149 | 0 | atmos | yes | yes |
| [`kits/crops`](kits/crops/PORT.md) | 9 | 87 | 80 | 0 | 0 | 7 | 0 | 0 |  | yes | yes |
| [`kits/dasri`](kits/dasri/PORT.md) | 16 | 170 | 19 | 0 | 0 | 20 | 132 | 0 | atmos | yes | yes |
| [`kits/desert-nomads`](kits/desert-nomads/PORT.md) | 15 | 123 | 38 | 0 | 0 | 1 | 84 | 0 | atmos |  | yes |
| [`kits/dilihan`](kits/dilihan/PORT.md) | 13 | 145 | 17 | 0 | 0 | 4 | 124 | 0 |  |  | yes |
| [`kits/dzagh-vardzi`](kits/dzagh-vardzi/PORT.md) | 22 | 208 | 30 | 12 | 0 | 1 | 166 | 1 | atmos | yes | yes |
| [`kits/eastern-abyssal`](kits/eastern-abyssal/PORT.md) | 10 | 182 | 0 | 0 | 0 | 0 | 182 | 1 |  |  | yes |
| [`kits/eternian`](kits/eternian/PORT.md) | 35 | 1084 | 851 | 0 | 0 | 1 | 232 | 1 | atmos |  | yes |
| [`kits/extraplanar`](kits/extraplanar/PORT.md) | 8 | 18 | 0 | 0 | 1 | 17 | 0 | 0 | atmos |  | yes |
| [`kits/fauna`](kits/fauna/PORT.md) | 5 | 24 | 0 | 0 | 0 | 24 | 0 | 0 | atmos |  | yes |
| [`kits/hayrant`](kits/hayrant/PORT.md) | 20 | 312 | 22 | 12 | 0 | 29 | 249 | 0 | atmos | yes | yes |
| [`kits/highlands`](kits/highlands/PORT.md) | 35 | 778 | 290 | 0 | 0 | 0 | 488 | 2 |  |  | yes |
| [`kits/hueru-kuran`](kits/hueru-kuran/PORT.md) | 17 | 215 | 16 | 12 | 0 | 21 | 165 | 0 | atmos | yes | yes |
| [`kits/hush-kin`](kits/hush-kin/PORT.md) | 18 | 171 | 21 | 12 | 0 | 22 | 115 | 0 | atmos | yes | yes |
| [`kits/interiors`](kits/interiors/PORT.md) | 22 | 309 | 181 | 0 | 0 | 83 | 45 | 1 | atmos |  | yes |
| [`kits/islanders`](kits/islanders/PORT.md) | 27 | 352 | 29 | 0 | 0 | 1 | 322 | 1 | atmos |  | yes |
| [`kits/iziz-ancient`](kits/iziz-ancient/PORT.md) | 5 | 80 | 32 | 0 | 0 | 0 | 48 | 0 |  |  | yes |
| [`kits/iziz-vernacular`](kits/iziz-vernacular/PORT.md) | 31 | 455 | 313 | 3 | 0 | 15 | 124 | 1 | fixtures | yes | yes |
| [`kits/kimr`](kits/kimr/PORT.md) | 6 | 33 | 11 | 0 | 0 | 1 | 21 | 0 | atmos |  | yes |
| [`kits/korona`](kits/korona/PORT.md) | 9 | 122 | 13 | 0 | 0 | 9 | 100 | 0 |  |  | yes |
| [`kits/kulanewa`](kits/kulanewa/PORT.md) | 26 | 358 | 25 | 9 | 0 | 32 | 292 | 0 | atmos | yes | yes |
| [`kits/lizardmen`](kits/lizardmen/PORT.md) | 22 | 310 | 19 | 0 | 9 | 1 | 280 | 1 | atmos |  | yes |
| [`kits/locus`](kits/locus/PORT.md) | 8 | 112 | 0 | 0 | 0 | 0 | 112 | 1 |  |  | yes |
| [`kits/marr`](kits/marr/PORT.md) | 25 | 307 | 208 | 0 | 0 | 28 | 70 | 0 |  | yes | yes |
| [`kits/mechs`](kits/mechs/PORT.md) | 5 | 28 | 0 | 0 | 0 | 28 | 0 | 0 | atmos |  | yes |
| [`kits/metropolis`](kits/metropolis/PORT.md) | 36 | 594 | 251 | 4 | 0 | 46 | 293 | 3 | biome, atmos | yes | yes |
| [`kits/molu-che`](kits/molu-che/PORT.md) | 21 | 204 | 17 | 9 | 0 | 31 | 147 | 0 | atmos | yes | yes |
| [`kits/motor-vehicles`](kits/motor-vehicles/PORT.md) | 16 | 290 | 0 | 10 | 0 | 23 | 257 | 6 | atmos |  | yes |
| [`kits/painted-men`](kits/painted-men/PORT.md) | 16 | 192 | 22 | 12 | 0 | 27 | 131 | 0 | atmos | yes | yes |
| [`kits/port`](kits/port/PORT.md) | 116 | 772 | 49 | 4 | 0 | 35 | 685 | 4 | atmos | yes | yes |
| [`kits/post-apoc`](kits/post-apoc/PORT.md) | 29 | 402 | 2 | 8 | 0 | 37 | 354 | 2 |  | yes | yes |
| [`kits/pylon`](kits/pylon/PORT.md) | 14 | 121 | 66 | 0 | 0 | 0 | 55 | 0 |  |  | yes |
| [`kits/qiblai`](kits/qiblai/PORT.md) | 19 | 238 | 166 | 0 | 0 | 30 | 42 | 3 |  |  | yes |
| [`kits/resources`](kits/resources/PORT.md) | 15 | 153 | 59 | 0 | 0 | 9 | 85 | 0 | atmos |  | yes |
| [`kits/ria`](kits/ria/PORT.md) | 27 | 434 | 18 | 9 | 0 | 34 | 373 | 0 | atmos | yes | yes |
| [`kits/ringsea`](kits/ringsea/PORT.md) | 58 | 453 | 1 | 6 | 0 | 48 | 397 | 1 | atmos | yes | yes |
| [`kits/ringsea-pirates`](kits/ringsea-pirates/PORT.md) | 12 | 141 | 42 | 0 | 0 | 1 | 97 | 1 | atmos |  | yes |
| [`kits/scyvoi`](kits/scyvoi/PORT.md) | 14 | 106 | 11 | 0 | 0 | 1 | 94 | 0 | atmos |  | yes |
| [`kits/shell`](kits/shell/PORT.md) | 8 | 79 | 23 | 0 | 0 | 0 | 56 | 0 |  |  |  |
| [`kits/shore-kin`](kits/shore-kin/PORT.md) | 16 | 172 | 31 | 9 | 0 | 35 | 97 | 0 | atmos | yes | yes |
| [`kits/shumari`](kits/shumari/PORT.md) | 23 | 260 | 26 | 0 | 0 | 6 | 228 | 2 | atmos |  | yes |
| [`kits/spider-lake`](kits/spider-lake/PORT.md) | 16 | 183 | 13 | 12 | 0 | 20 | 137 | 0 | atmos | yes | yes |
| [`kits/sw-arcology`](kits/sw-arcology/PORT.md) | 6 | 70 | 2 | 0 | 0 | 0 | 68 | 1 |  |  |  |
| [`kits/tabisti`](kits/tabisti/PORT.md) | 24 | 256 | 15 | 9 | 0 | 31 | 200 | 0 | atmos | yes | yes |
| [`kits/talia`](kits/talia/PORT.md) | 12 | 224 | 212 | 0 | 0 | 0 | 12 | 0 |  |  | yes |
| [`kits/talovolci`](kits/talovolci/PORT.md) | 24 | 164 | 32 | 0 | 0 | 5 | 127 | 0 | atmos |  | yes |
| [`kits/tents`](kits/tents/PORT.md) | 13 | 99 | 34 | 0 | 0 | 12 | 53 | 1 | atmos | yes | yes |
| [`kits/timpar-kuran`](kits/timpar-kuran/PORT.md) | 18 | 207 | 22 | 12 | 0 | 22 | 151 | 0 | atmos | yes | yes |
| [`kits/transit`](kits/transit/PORT.md) | 9 | 156 | 71 | 0 | 0 | 23 | 61 | 0 | atmos |  | yes |
| [`kits/tungang`](kits/tungang/PORT.md) | 39 | 424 | 38 | 8 | 0 | 24 | 353 | 3 | atmos |  | yes |
| [`kits/vrivolci`](kits/vrivolci/PORT.md) | 27 | 189 | 34 | 0 | 0 | 5 | 150 | 0 | atmos |  | yes |
| [`kits/warden-cliff`](kits/warden-cliff/PORT.md) | 12 | 58 | 18 | 0 | 0 | 1 | 39 | 0 | atmos |  | yes |
| [`kits/xanadu`](kits/xanadu/PORT.md) | 53 | 800 | 426 | 0 | 0 | 42 | 332 | 1 |  |  | yes |
| [`kits/yeti`](kits/yeti/PORT.md) | 31 | 184 | 30 | 0 | 0 | 8 | 146 | 3 | atmos |  | yes |
| [`kits/yonni`](kits/yonni/PORT.md) | 27 | 278 | 27 | 12 | 0 | 1 | 238 | 1 | atmos | yes | yes |
| [`kits/yuni`](kits/yuni/PORT.md) | 20 | 290 | 22 | 0 | 0 | 19 | 249 | 0 |  |  | yes |
| [`kits/yusar`](kits/yusar/PORT.md) | 12 | 154 | 47 | 0 | 0 | 1 | 105 | 1 | atmos |  | yes |
| [`kits/zeijani`](kits/zeijani/PORT.md) | 31 | 259 | 10 | 33 | 0 | 66 | 150 | 3 | atmos | yes | yes |
| [`biomes/abyssal-savannah`](biomes/abyssal-savannah/PORT.md) | 31 | 189 | 43 | 0 | 3 | 59 | 83 | 7 | biome, atmos | yes | yes |
| [`biomes/ancientsvalley`](biomes/ancientsvalley/PORT.md) | 32 | 395 | 93 | 0 | 4 | 234 | 64 | 4 | biome, atmos | yes | yes |
| [`biomes/arachnoids`](biomes/arachnoids/PORT.md) | 20 | 205 | 36 | 0 | 1 | 30 | 137 | 3 | biome, atmos |  | yes |
| [`biomes/arcflow`](biomes/arcflow/PORT.md) | 19 | 170 | 49 | 0 | 1 | 24 | 96 | 2 | biome, atmos |  | yes |
| [`biomes/arch`](biomes/arch/PORT.md) | 19 | 283 | 29 | 21 | 1 | 62 | 170 | 1 | biome, atmos |  | yes |
| [`biomes/batteredisle`](biomes/batteredisle/PORT.md) | 20 | 177 | 55 | 0 | 4 | 45 | 73 | 0 | biome, atmos |  | yes |
| [`biomes/catch`](biomes/catch/PORT.md) | 21 | 107 | 1 | 0 | 0 | 58 | 49 | 4 | biome, atmos | yes | yes |
| [`biomes/clivobredos`](biomes/clivobredos/PORT.md) | 17 | 139 | 50 | 0 | 2 | 52 | 35 | 0 | biome, atmos | yes | yes |
| [`biomes/compasshills`](biomes/compasshills/PORT.md) | 20 | 170 | 50 | 10 | 1 | 46 | 63 | 2 | biome, atmos |  | yes |
| [`biomes/copperglacier`](biomes/copperglacier/PORT.md) | 15 | 88 | 12 | 11 | 1 | 30 | 34 | 0 | biome, atmos |  | yes |
| [`biomes/crater-drylands`](biomes/crater-drylands/PORT.md) | 16 | 192 | 25 | 21 | 2 | 53 | 90 | 3 | biome, atmos | yes | yes |
| [`biomes/crook`](biomes/crook/PORT.md) | 20 | 187 | 55 | 10 | 1 | 31 | 90 | 2 | biome, atmos | yes | yes |
| [`biomes/cut`](biomes/cut/PORT.md) | 19 | 135 | 14 | 0 | 2 | 50 | 69 | 4 | biome, atmos | yes | yes |
| [`biomes/dambasins`](biomes/dambasins/PORT.md) | 25 | 119 | 33 | 0 | 2 | 25 | 60 | 4 | atmos | yes | yes |
| [`biomes/doubledelta`](biomes/doubledelta/PORT.md) | 20 | 171 | 51 | 11 | 1 | 29 | 79 | 2 | biome, atmos |  | yes |
| [`biomes/drownlands`](biomes/drownlands/PORT.md) | 20 | 181 | 52 | 11 | 1 | 31 | 87 | 2 | biome, atmos |  | yes |
| [`biomes/eastabyss`](biomes/eastabyss/PORT.md) | 18 | 229 | 7 | 11 | 2 | 41 | 168 | 5 | biome, atmos | yes | yes |
| [`biomes/ebadlands`](biomes/ebadlands/PORT.md) | 19 | 259 | 64 | 0 | 2 | 76 | 117 | 1 | biome, atmos | yes | yes |
| [`biomes/ehighlands`](biomes/ehighlands/PORT.md) | 20 | 206 | 49 | 22 | 7 | 28 | 100 | 2 | biome, atmos | yes | yes |
| [`biomes/farside`](biomes/farside/PORT.md) | 18 | 161 | 1 | 0 | 0 | 41 | 119 | 5 | biome, atmos | yes | yes |
| [`biomes/firebliss`](biomes/firebliss/PORT.md) | 18 | 120 | 25 | 11 | 2 | 41 | 40 | 1 | biome, atmos |  | yes |
| [`biomes/galvanic`](biomes/galvanic/PORT.md) | 19 | 152 | 24 | 10 | 2 | 31 | 85 | 2 | biome, atmos |  | yes |
| [`biomes/geyser`](biomes/geyser/PORT.md) | 20 | 184 | 42 | 38 | 4 | 47 | 53 | 2 | biome, atmos | yes | yes |
| [`biomes/godshearth`](biomes/godshearth/PORT.md) | 1 | 4 | 4 | 0 | 0 | 0 | 0 | 0 | biome, atmos |  | yes |
| [`biomes/godstep`](biomes/godstep/PORT.md) | 21 | 109 | 18 | 0 | 6 | 45 | 40 | 5 | biome, atmos | yes | yes |
| [`biomes/godthrone`](biomes/godthrone/PORT.md) | 21 | 132 | 16 | 0 | 7 | 53 | 56 | 5 | biome, atmos | yes | yes |
| [`biomes/greatchasm`](biomes/greatchasm/PORT.md) | 16 | 98 | 11 | 0 | 2 | 43 | 42 | 1 | biome, atmos | yes | yes |
| [`biomes/greenstep`](biomes/greenstep/PORT.md) | 16 | 109 | 22 | 0 | 2 | 40 | 46 | 2 | biome, atmos | yes | yes |
| [`biomes/guilin`](biomes/guilin/PORT.md) | 14 | 113 | 40 | 0 | 2 | 11 | 60 | 3 | biome, atmos | yes | yes |
| [`biomes/hearths`](biomes/hearths/PORT.md) | 3 | 27 | 27 | 0 | 0 | 0 | 0 | 0 | biome, atmos |  | yes |
| [`biomes/highrift`](biomes/highrift/PORT.md) | 17 | 112 | 13 | 11 | 2 | 30 | 57 | 1 | biome, atmos |  | yes |
| [`biomes/hyperjungle`](biomes/hyperjungle/PORT.md) | 22 | 241 | 7 | 0 | 14 | 28 | 192 | 6 | biome, atmos | yes | yes |
| [`biomes/k-guilin`](biomes/k-guilin/PORT.md) | 17 | 153 | 49 | 0 | 0 | 23 | 81 | 3 | biome, atmos | yes | yes |
| [`biomes/korona`](biomes/korona/PORT.md) | 16 | 164 | 17 | 0 | 1 | 31 | 114 | 3 | biome, atmos | yes | yes |
| [`biomes/labyrinth`](biomes/labyrinth/PORT.md) | 20 | 127 | 22 | 5 | 1 | 30 | 69 | 3 | biome, atmos |  | yes |
| [`biomes/loom-chasms`](biomes/loom-chasms/PORT.md) | 19 | 151 | 33 | 0 | 2 | 45 | 72 | 1 | biome, atmos | yes | yes |
| [`biomes/matronscoast`](biomes/matronscoast/PORT.md) | 20 | 176 | 26 | 10 | 5 | 38 | 98 | 2 | biome, atmos |  | yes |
| [`biomes/necanyons`](biomes/necanyons/PORT.md) | 18 | 155 | 38 | 0 | 2 | 21 | 94 | 3 | biome, atmos | yes | yes |
| [`biomes/neouterwall`](biomes/neouterwall/PORT.md) | 15 | 134 | 24 | 0 | 4 | 35 | 70 | 3 | biome, atmos | yes | yes |
| [`biomes/nhighlands`](biomes/nhighlands/PORT.md) | 19 | 269 | 3 | 0 | 15 | 46 | 205 | 6 | biome, atmos | yes | yes |
| [`biomes/nsemiarid`](biomes/nsemiarid/PORT.md) | 18 | 252 | 33 | 16 | 2 | 58 | 144 | 2 | biome, atmos | yes | yes |
| [`biomes/nwbay`](biomes/nwbay/PORT.md) | 20 | 329 | 9 | 0 | 2 | 88 | 230 | 7 | biome, atmos | yes | yes |
| [`biomes/nwlowlands`](biomes/nwlowlands/PORT.md) | 20 | 223 | 9 | 0 | 2 | 45 | 167 | 7 | biome, atmos | yes | yes |
| [`biomes/nwouterwall`](biomes/nwouterwall/PORT.md) | 15 | 139 | 23 | 0 | 0 | 35 | 81 | 3 | biome, atmos | yes | yes |
| [`biomes/oidong`](biomes/oidong/PORT.md) | 15 | 233 | 4 | 0 | 14 | 23 | 192 | 1 | biome, atmos | yes | yes |
| [`biomes/opalvalley`](biomes/opalvalley/PORT.md) | 19 | 152 | 20 | 13 | 2 | 36 | 81 | 3 | biome, atmos |  | yes |
| [`biomes/outlands`](biomes/outlands/PORT.md) | 15 | 109 | 7 | 0 | 1 | 42 | 59 | 3 | biome, atmos |  | yes |
| [`biomes/paintedhighlands`](biomes/paintedhighlands/PORT.md) | 19 | 116 | 18 | 16 | 2 | 28 | 53 | 3 | biome, atmos |  | yes |
| [`biomes/rheolith`](biomes/rheolith/PORT.md) | 18 | 109 | 16 | 9 | 1 | 20 | 64 | 2 | biome, atmos |  | yes |
| [`biomes/ricochetpeaks`](biomes/ricochetpeaks/PORT.md) | 19 | 172 | 55 | 16 | 1 | 29 | 71 | 1 | biome, atmos |  | yes |
| [`biomes/rift`](biomes/rift/PORT.md) | 19 | 242 | 12 | 21 | 2 | 13 | 193 | 5 | biome, atmos | yes | yes |
| [`biomes/riftrim`](biomes/riftrim/PORT.md) | 16 | 152 | 20 | 0 | 2 | 56 | 74 | 1 | biome, atmos | yes | yes |
| [`biomes/ringisles`](biomes/ringisles/PORT.md) | 23 | 204 | 71 | 18 | 2 | 47 | 65 | 2 | biome, atmos | yes | yes |
| [`biomes/scablands`](biomes/scablands/PORT.md) | 7 | 70 | 41 | 0 | 0 | 16 | 13 | 0 |  |  | yes |
| [`biomes/sedesert`](biomes/sedesert/PORT.md) | 17 | 247 | 9 | 0 | 2 | 77 | 159 | 6 | biome, atmos | yes | yes |
| [`biomes/seouterwall`](biomes/seouterwall/PORT.md) | 14 | 134 | 41 | 0 | 0 | 46 | 47 | 2 | biome, atmos | yes | yes |
| [`biomes/shighlands`](biomes/shighlands/PORT.md) | 14 | 171 | 15 | 0 | 2 | 47 | 107 | 1 | biome, atmos | yes | yes |
| [`biomes/shroudhills`](biomes/shroudhills/PORT.md) | 21 | 192 | 31 | 0 | 0 | 34 | 128 | 0 | biome, atmos |  | yes |
| [`biomes/siphon-pits`](biomes/siphon-pits/PORT.md) | 20 | 155 | 19 | 12 | 3 | 31 | 88 | 1 | biome, atmos |  | yes |
| [`biomes/slabfields`](biomes/slabfields/PORT.md) | 17 | 79 | 8 | 9 | 2 | 27 | 33 | 1 | biome, atmos |  | yes |
| [`biomes/spiderlake`](biomes/spiderlake/PORT.md) | 20 | 227 | 68 | 5 | 1 | 36 | 117 | 2 | biome, atmos |  | yes |
| [`biomes/springhollows`](biomes/springhollows/PORT.md) | 19 | 193 | 50 | 4 | 1 | 24 | 113 | 2 | biome, atmos |  | yes |
| [`biomes/swbay`](biomes/swbay/PORT.md) | 22 | 272 | 11 | 0 | 4 | 48 | 208 | 7 | biome, atmos | yes | yes |
| [`biomes/swhighlands`](biomes/swhighlands/PORT.md) | 20 | 206 | 0 | 0 | 1 | 67 | 138 | 8 | biome, atmos | yes | yes |
| [`biomes/swlowlands`](biomes/swlowlands/PORT.md) | 18 | 248 | 5 | 3 | 2 | 55 | 184 | 5 | biome, atmos | yes | yes |
| [`biomes/swouterwall`](biomes/swouterwall/PORT.md) | 20 | 168 | 45 | 0 | 2 | 25 | 96 | 2 | biome, atmos |  | yes |
| [`biomes/thedome`](biomes/thedome/PORT.md) | 21 | 218 | 75 | 5 | 1 | 61 | 76 | 2 | biome, atmos |  | yes |
| [`biomes/throne`](biomes/throne/PORT.md) | 23 | 334 | 59 | 22 | 3 | 55 | 195 | 2 | biome, atmos | yes | yes |
| [`biomes/tiers`](biomes/tiers/PORT.md) | 21 | 178 | 21 | 0 | 1 | 72 | 84 | 2 | biome, atmos | yes | yes |
| [`biomes/twins`](biomes/twins/PORT.md) | 18 | 128 | 8 | 0 | 6 | 37 | 76 | 5 | biome, atmos | yes | yes |
| [`biomes/veiledmountains`](biomes/veiledmountains/PORT.md) | 19 | 175 | 50 | 0 | 1 | 27 | 97 | 2 | biome, atmos |  | yes |
| [`biomes/wouterwall`](biomes/wouterwall/PORT.md) | 16 | 126 | 35 | 0 | 0 | 35 | 56 | 3 | biome, atmos | yes | yes |
| [`biomes/xanadu`](biomes/xanadu/PORT.md) | 22 | 264 | 27 | 0 | 2 | 28 | 207 | 5 | biome, atmos | yes | yes |
| [`openworld/east-abyss`](openworld/east-abyss/PORT.md) | 3 | 9 | 9 | 0 | 0 | 0 | 0 | 0 |  |  | yes |
| [`openworld/isle-demo`](openworld/isle-demo/PORT.md) | 19 | 208 | 98 | 10 | 0 | 93 | 7 | 1 |  |  | yes |
| [`openworld/iziz-cluster`](openworld/iziz-cluster/PORT.md) | 4 | 10 | 10 | 0 | 0 | 0 | 0 | 0 |  |  | yes |
| [`openworld/oidong-highrift`](openworld/oidong-highrift/PORT.md) | 6 | 34 | 30 | 0 | 0 | 0 | 4 | 1 |  |  | yes |
| [`openworld/pinnacle`](openworld/pinnacle/PORT.md) | 5 | 20 | 20 | 0 | 0 | 0 | 0 | 0 |  |  | yes |
| [`openworld/xanadu-lake-shore`](openworld/xanadu-lake-shore/PORT.md) | 3 | 12 | 12 | 0 | 0 | 0 | 0 | 0 |  |  | yes |
| [`openworld/xanadu-north-shore`](openworld/xanadu-north-shore/PORT.md) | 3 | 8 | 8 | 0 | 0 | 0 | 0 | 0 |  |  | yes |
| [`openworld/xanadu-oidong-highrift`](openworld/xanadu-oidong-highrift/PORT.md) | 9 | 259 | 259 | 0 | 0 | 0 | 0 | 0 |  |  | yes |
| [`core/charactermodels`](core/charactermodels/PORT.md) | 13 | 1099 | 27 | 183 | 0 | 527 | 363 | 0 |  |  | yes |
| **all** | 5263 | 69509 | 23307 (34%) | 1623 (2%) | 912 (1%) | 9800 (14%) | 33867 (49%) | 474 | | | |

## Host-shell copies

The fragment families `core/host/` (Phase 1) and the `core/atmos` sky preset replace. "versions" is the number of byte-distinct copies: the drift to reconcile.

| Family | Builds | Versions | KB total |
|---|---|---|---|
| `host-sky` | 89 | 86 | 197 |
| `host-stage` | 83 | 83 | 1398 |
| `host-build` | 68 | 67 | 311 |
| `camera` | 19 | 15 | 137 |
| `start` | 18 | 18 | 78 |
| `probe` | 17 | 15 | 80 |
| `stats` | 10 | 1 | 12 |
| `sky` | 9 | 6 | 162 |
| `host-tower` | 9 | 9 | 49 |
| `pathviz` | 6 | 5 | 39 |
| `daynight` | 5 | 5 | 59 |
| `inspect` | 5 | 5 | 30 |
| `hover` | 5 | 5 | 18 |
| `polygon` | 4 | 4 | 19 |
| `walk` | 2 | 2 | 32 |
| `sheetui` | 2 | 2 | 8 |
| `host-camera` | 1 | 1 | 20 |
| `host-polytool` | 1 | 1 | 6 |
| `host-probe` | 1 | 1 | 7 |
| `underview` | 1 | 1 | 3 |
| `polytool` | 1 | 1 | 3 |
