#!/usr/bin/env python3
"""
godot/tools/build_native_trades_kimr_tungang_dasri.py -- the `trades-kimr-tungang-dasri` native building pack: the
everyday trade and civic buildings KIT-RIDE-ALONG-BUILDINGS.md owes the Kimr (s4 Wave 2 no. 4), the Tungang (s4 Wave 2
no. 5) and the Dasri / Shade (s5 Wave 3 no. 2), built Godot-native on the kernel (`_native_building_kit.py`), 1K PBR,
enterable, each working interior laid out in process order.

KIMR (kits/kimr: raised pueblo cells, adobe on a 0.75 m stone course, flat earth roofs on larch / mammoth-bone vigas with
horn caps, mammoth-rib parapets, T-doors with hide screens, ladders with horn caps, twin-tusk arches, ochre hand-prints,
glyptodont-shell domes; no glass, no metal):
  km-hero-hall        chapterhouse   the hero society's hall (Pibl y Hol): kaolin hall, dung hearth with deflector, wall
                                     benches, the hero dais and skull throne; the Mask House behind (mask racks, ivory
                                     greatsword stand, tally-hide frame). The canon Hall of Heroes is a ruined necropolis
                                     the living avoid (LORE.md 6.24); this is the village's living hall of the society.
  km-kiva             shrine         round glyptodont-shell shrine: half-buried stone ring in an earth berm, T-door
                                     passage, bench ring with pilasters, sipapu, hearth, deflector, kaolin mural band,
                                     4-tier corbelled shell dome with osteoderm rosettes, the oculus under a smoke cowl
  km-corral-smoke     workshop       korl and smokehouse: stone-and-bone pen (twin-tusk gate, hide lean-to, shell trough)
                                     -> work yard (butchering slab, flaying frame, meat racks, fat over hot stones) ->
                                     smokehouse (dung smudge pit, meat racks)
  km-craft-yard       workshop       Painters' and carvers' yard: raw ochre / kaolin / bone -> metates -> bone-black
                                     charring pit -> paint gourds (grinding room); tusks -> carving bench -> finished
                                     ivory (carving room); hide frames and brain-tan tub in the dung-walled yard
  km-granary-terrace  warehouse      the Kimr have no grain (KIMR-SITES.md): a stepped store terrace for melons, fat and
                                     dung fuel, melinbru brewing and melon-strip drying; stair up to the set-back cells
  km-watch-gate       watch_gate     the Hall's east watch and trading ground: gate passage under a bridge storey,
                                     guardrooms (stair, spear racks), lookout hall, rib parapet and signal fire,
                                     twin-tusk crest, a hide trading shade
TUNGANG (kits/tungang: rooms cut in the rock; riveted plate door frames, rose stencil plates, the lamp code (amber works,
green civic), click-ribs, white plaster and cream-over-red livery; no clay: riveted scrap-steel tanks, imported
stoneware). Each piece carries its own rock (a hewn outcrop with the rooms cut into it), placeable against a cliff:
  tg-nitre-works      workshop       saltpeter works (WEST-RIFT site s4i2tk5zvf, 492,1255; rulings #42, #72): nitre-earth
                                     gallery and adit -> four leaching tanks -> liquor gutter and rock cistern -> boiling
                                     pan over the firebox (flue up through the rock) -> crystallising troughs -> drying
                                     racks -> kegs and sacks at the store door
  tg-rare-earth-leach workshop       the Fixers' batch room (TU1/TU2 rare-earth chain): ore bins -> roller crusher and
                                     sieve -> sulphur and acid -> stoneware carboys under the fume fan -> settling tanks
                                     -> alkali precipitation -> filter press -> drying oven -> balance and batch chest
  tg-bookman-hall     archive        the Union Bookmen's hall: foyer, reading hall with the Book on its lectern, the
                                     count wall, enamel minutes, banners; minute-chest vault (the Great Strike chest);
                                     copying room (stencil bench, enamel plates)
DASRI / JABAL (kits/dasri: ashlar ground storey on a basalt socle, red-brick upper storeys, white juss bands, pierced
parapets with horned shurfat, qamariya windows with stained lunettes, mashrabiya boxes, ablaq alfiz frames, studded cedar
doors, striped awnings, qadad roofs). DS_TRADES (kits/dasri/src/68-ds-trades.js) maps these trades to stand-ins (souq
row, drover compound, brazier, bazaar gate, call tower, hammam); SHADE_TRADES lists them as gaps:
  ds_jabal_butcher        workshop        livestock gate -> pen -> killing room (gambrel, blood gutter) -> hooks ->
                                          blocks -> counter at the shop arch; qadid drying upstairs
  ds_jabal_smithy         workshop        nahhas and blade-smith: charcoal -> forge -> anvils -> beating stumps ->
                                          tinning hearth -> polishing bench -> display; ware store upstairs
  ds_jabal_tannery        workshop        hides -> soak / lime pits -> beam house -> bating -> tan pits -> honeycomb dye
                                          pits -> drying racks and the roof terrace -> leather store
  ds_jabal_mezcal_still   workshop        agave pinas -> roasting pit -> tahona crushing basin -> fermenting vats ->
                                          copper alembics -> cask loft (bagasse back to the fireboxes)
  ds_jabal_customs_gate   customs_gate    caravan toll gate: gate passage with the steelyard, toll office (grilled
                                          counter, strongbox, tallies), guardroom, bridge room with machicolation
  ds_jabal_barracks       barracks        the Train's barracks: armoury, mess with the coffee hearth, dormitory upstairs;
                                          camel lines
  ds_jabal_school         school          kuttab (mats, rahl lecterns, lawh boards, sand reckoning table); star room
                                          (armillary, charts); roof mafraj for star sighting
  ds_jabal_funerary_court funerary_court  qubba (cenotaph under the dome), ghusl washing room, the Wardens' sabil
                                          cistern, the walled court of graves
  ds_jabal_date_orchard   workshop        walled date garden on saqiya runnels -> packing shed -> madbasa (date-syrup
                                          press room)
  ds_jabal_dairy          workshop        camel-couching yard -> milk room (skin churns, laban jars in the cooling
                                          channel, sale sill) -> samn room (clarifying hearth) -> jar store
  ds_salt_pan_works       workshop        Solta / Salt al-Ban: saqiya brine well -> concentrating pond -> crystallising
                                          pans -> salt ricks -> halite shed (block cutting) -> tally office (steelyard)

Already pieces, skipped: none of these keys or trades has a GLB prototype in godot/data/kits (kimr: km-house and km-mod-*;
tungang: fg-*, gz-*, tg-* with no works for nitre / rare earths / Bookmen; dasri: ds_jabal_* / ds_vil_* stand-ins) or in
godot/data/buildings. godot/kimr/km_arch.gd draws a round_kiva and a tusk_pen for the Kimr scene, not as kit pieces.

Run:  python godot/tools/build_native_trades_kimr_tungang_dasri.py         (writes the pack + manifest entry)
      python godot/tools/build_native_trades_kimr_tungang_dasri.py --dry   (compile only)
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style, rot_y, rot_x, rot_z  # noqa: E402

PI = math.pi
PACK = "trades-kimr-tungang-dasri"
KRA = "KIT-RIDE-ALONG-BUILDINGS.md"
KM_SRC = (f"{KRA} s4 Wave 2 no. 4 (kits/kimr); kits/kimr/src/46-km-draw.js, 45-km-kiva.js forms; LORE.md s6.24; "
          "KIMR-SITES.md")
TG_SRC = (f"{KRA} s4 Wave 2 no. 5 (kits/tungang); kits/tungang/src/44-tg-kit.js, 48-tg-civic.js, 56-tg-works.js forms; "
          "kits/tungang PLAN.md")
DS_SRC = (f"{KRA} s5 Wave 3 no. 2 (kits/dasri, settlements/shade); kits/dasri/src/40-ds-kit.js, 42-ds-ornament.js, "
          "54-ds-jabal-trade.js forms; DS_TRADES kits/dasri/src/68-ds-trades.js; SHADE_TRADES settlements/shade/src/"
          "89s-shade-trades.js")
CENSUS = "tools/trades_census.json (44-trade Voth census)"


# ----------------------------------------------------------------------------------------------------------------------
# styles and materials (every piece of a culture gets the same extra roles: one spec per material name)
# ----------------------------------------------------------------------------------------------------------------------
def kst():
    return style("kimr", roof="flat", parapet_h=0.45, wall_t=0.46, storey_h=2.75, upper_h=2.6, plinth_h=0.12,
                 door_w=1.2, window=(0.45, 0.4, 2.0, False), cornice=False, ornament="", batter=0.0)


def tst():
    return style("tungang", wall_t=1.2, storey_h=4.0, upper_h=3.0, door_h=2.25, door_w=1.3, roof="flat",
                 parapet_h=0.0, plinth_h=0.1, window=(0.6, 0.5, 1.6, False), cornice=False, ornament="",
                 arch_doors=False, batter=0.0, pitch_deg=0.0, overhang=0.0)


def dst():
    return style("dasri", wall_t=0.44, storey_h=3.6, upper_h=3.05, door_h=2.3, door_w=1.15, roof="flat",
                 parapet_h=0.0, plinth_h=0.2, cornice=False, ornament="", window=(0.82, 1.05, 1.3, True),
                 arch_doors=True, batter=0.0)


def _hex(h):
    return K._hex(h)


MATS = {
    "kimr": {
        "wall": ("earth.adobe", _hex("B48552"), 0.6, 2.4), "wall_in": ("earth.adobe.pale", (0.86, 0.76, 0.62), 0.6, 2.0),
        "plinth": ("rock.old_stone_wall", _hex("8A7A66"), 0.8, 2.4), "stonec": ("rock.old_stone_wall", _hex("8A7A66"), 0.8, 2.4),
        "trim": ("rock.old_stone_wall", _hex("5E5446"), 0.8, 2.0), "kaolin": ("plaster.white_stucco_02", _hex("ECE5D3"), 0.55, 2.0),
        "roof": ("earth.rammed", _hex("7A6248"), 0.6, 2.4), "timber": ("wood.beam", _hex("8E7A5C"), 0.65, 1.6),
        "plank": ("wood.log.carved", (0.52, 0.42, 0.32), 0.65, 1.6), "floor": ("earth.floor.packed", (0.56, 0.47, 0.38), 0.7, 2.0),
        "paving": ("stone.flag.basalt", (0.62, 0.58, 0.54), 0.75, 2.0),
        "metal": ("bone.horn", _hex("4A3524"), 0.7, 0.8), "bronze": ("bone.ivory", _hex("E3D6B4"), 0.7, 0.8),
        "glaze": ("organic.gourd", (0.80, 0.66, 0.44), 0.7, 0.8), "cloth": ("hide.panels.sewn", (0.70, 0.56, 0.40), 0.7, 1.4),
        "hide": ("hide.pachyderm", _hex("8B6A48"), 0.7, 1.4), "fabric": ("fur.muskox", (0.62, 0.48, 0.36), 0.7, 1.0),
        "felt": ("fur.yak", (0.66, 0.56, 0.44), 0.7, 1.0),
        "ivory": ("bone.ivory", _hex("E3D6B4"), 0.7, 0.8), "horn": ("bone.horn", _hex("4A3524"), 0.7, 0.8),
        "skull": ("bone.skull", _hex("D8CCB0"), 0.7, 0.6), "dung": ("earth.dung.stack", _hex("5A4A36"), 0.7, 1.4),
        "shell": ("shell.glyptodont", _hex("6E5C42"), 0.75, 1.6), "ochre": ("plaster.limewash.red", _hex("9C3B23"), 0.5, 1.2),
        "melon": ("surface.melon.rind", (0.80, 0.86, 0.60), 0.8, 0.6), "flesh": ("fruit.flesh", (0.70, 0.30, 0.22), 0.7, 0.6),
        "ash": ("ash.hearth", (0.80, 0.78, 0.76), 0.7, 1.2), "sand": ("ground.park_sand", (0.80, 0.72, 0.58), 0.7, 1.4),
    },
    "tungang": {
        "wall": ("rock.basalt.flowbanded", _hex("7A7064"), 0.75, 3.0), "plinth": ("rock.basalt.flowbanded", _hex("6A6258"), 0.75, 3.0),
        "roof": ("rock.basalt.flowbanded", _hex("7A7064"), 0.75, 3.0), "wall_in": ("plaster.white_stucco_02", _hex("E6E0D2"), 0.5, 2.0),
        "floor": ("stone.flag.basalt", (0.66, 0.63, 0.58), 0.75, 2.0), "paving": ("stone.flag.basalt", (0.60, 0.58, 0.54), 0.75, 2.0),
        "trim": ("metal.ancient.white", _hex("8E8A80"), 0.7, 1.2), "band": ("metal.painted.chipped", _hex("D8CFB0"), 0.6, 1.2),
        "timber": ("metal.rust.plate", _hex("8A5A3A"), 0.7, 1.2), "plank": ("wood.weathered_brown_planks", (0.50, 0.42, 0.34), 0.7, 1.6),
        "metal": ("metal.iron", _hex("5C5E5A"), 0.6, 1.0), "bronze": ("metal.brass.burnished", _hex("B08A48"), 0.8, 0.8),
        "glaze": ("ceramic.glaze", (0.48, 0.36, 0.26), 0.6, 1.0), "earth": ("ground.ash.soil", (0.50, 0.44, 0.38), 0.7, 1.4),
        "cloth": ("cloth.canvas", _hex("8A8264"), 0.65, 1.4), "felt": ("cloth.felt", _hex("6A5A48"), 0.6, 1.4),
        "hide": ("hide.leather009", _hex("B59A72"), 0.7, 1.2), "fabric": ("cloth.felt", _hex("C8783E"), 0.6, 1.2),
        "plate": ("metal.ancient.white", _hex("8E8A80"), 0.7, 1.2), "plateg": ("metal.plate.riveted.painted", _hex("3F5A43"), 0.35, 1.4),
        "plater": ("metal.plate.riveted.painted", _hex("A8382C"), 0.35, 1.4), "rust": ("metal.rust.plate", _hex("8A5A3A"), 0.7, 1.4),
        "scrap": ("metal.scrap", (0.62, 0.58, 0.52), 0.7, 1.2), "enamel": ("metal.enamel.scoured", _hex("E2D8BC"), 0.7, 0.8),
        "rose": ("metal.painted.chipped", _hex("C88478"), 0.6, 0.8), "lamb": ("glass.frosted", _hex("F0A63A"), 0.6, 0.6),
        "lgreen": ("glass.frosted", _hex("46C27A"), 0.6, 0.6), "nitre": ("ground.salt", (0.94, 0.93, 0.90), 0.7, 1.0),
        "nearth": ("ground.brown_mud_02", (0.52, 0.44, 0.36), 0.7, 1.4), "ore": ("rock.basalt.oxidised", (0.62, 0.50, 0.42), 0.75, 1.0),
        "sulphur": ("ground.sulfur.crust", (0.90, 0.82, 0.42), 0.7, 1.0), "wax": ("plaster.white_stucco_02", _hex("E8D8A8"), 0.5, 0.6),
        "bannerr": ("cloth.canvas", _hex("A8382C"), 0.5, 1.2), "bannerg": ("cloth.canvas", _hex("3F5A43"), 0.5, 1.2),
    },
    "dasri": {
        "wall": ("stone.sandstone.ashlar", _hex("D4BC96"), 0.75, 2.4), "brick": ("brick.red", _hex("A86044"), 0.75, 1.6),
        "basalt": ("rock.basalt.flowbanded", _hex("504A46"), 0.8, 2.0), "ablaq": ("masonry.ablaq.basalt", (1.0, 1.0, 1.0), 0.85, 1.6),
        "qadad": ("plaster.white_stucco_02", _hex("FAF8F2"), 0.5, 2.0),
        "trim": ("plaster.ganch.carved", _hex("F4F0E6"), 0.6, 1.0),
        "timber": ("wood.timber", _hex("8A6A4C"), 0.65, 1.6), "ceil": ("wood.cedar.moorish", (1.0, 1.0, 1.0), 0.85, 2.0),
        "rubble": ("rock.old_stone_wall", _hex("948470"), 0.8, 2.4),
        "banco": ("earth.banco", _hex("C69A6B"), 0.6, 2.4), "roof": ("earth.rammed", _hex("DCC8A8"), 0.6, 2.4),
        "plank": ("wood.silver", _hex("9C866A"), 0.65, 1.6), "floor": ("earth.floor.packed", _hex("CAB696"), 0.7, 2.0),
        "paving": ("stone.sandstone.ashlar", (0.72, 0.62, 0.50), 0.75, 2.4), "awning": ("cloth.canvas.striped", (1.0, 1.0, 1.0), 0.8, 1.6),
        "bronze": ("metal.bronze", _hex("B88C46"), 0.6, 1.0), "copper": ("metal.copper.weathered.streaked", (1.0, 0.86, 0.74), 0.75, 1.0),
        "halite": ("rock.halite.cut", _hex("F4F1EA"), 0.8, 1.2), "salt": ("ground.salt", (0.96, 0.95, 0.92), 0.75, 1.6),
        "brine": ("ice.lake.saltrim", (0.70, 0.78, 0.80), 0.6, 2.0), "pool": ("ice.lake.saltrim", (0.42, 0.56, 0.60), 0.5, 2.0),
        "rope": ("fibre.rope", (0.80, 0.70, 0.52), 0.7, 0.8), "palm": ("bark.palm", (0.62, 0.52, 0.40), 0.7, 1.6),
        "frond": ("leaf.palm.thatch", (0.62, 0.70, 0.40), 0.75, 1.6), "date": ("fruit.skin.amber", (0.70, 0.36, 0.16), 0.7, 0.5),
        "agave": ("fruit.scale", (0.80, 0.84, 0.62), 0.75, 0.8), "mat": ("weave.matting.palm", (0.86, 0.76, 0.56), 0.7, 1.2),
        "pot": ("ceramic.terracotta", (0.86, 0.58, 0.42), 0.7, 1.0), "lunette": ("glass.moonglass.leaded", (0.86, 0.62, 0.40), 0.7, 0.8),
        "dyeb": ("ceramic.glaze", _hex("24487A"), 0.5, 1.0), "dyer": ("ceramic.glaze", _hex("B23228"), 0.5, 1.0),
        "dyey": ("ceramic.glaze", _hex("D49224"), 0.5, 1.0), "dyeg": ("ceramic.glaze", _hex("2A6E64"), 0.5, 1.0),
        "lime": ("plaster.white_stucco_02", (0.92, 0.92, 0.88), 0.5, 1.2), "ash": ("ash.hearth", (0.80, 0.78, 0.76), 0.7, 1.2),
        "flesh": ("fruit.flesh", (0.66, 0.26, 0.20), 0.7, 0.6), "sand": ("ground.park_sand", (0.90, 0.80, 0.64), 0.7, 1.4),
    },
}
METALLIC = {"tungang": {"trim": 0.5, "metal": 0.75, "bronze": 0.85, "plate": 0.5, "plateg": 0.3, "plater": 0.3,
                        "rust": 0.3, "scrap": 0.4, "timber": 0.3},
            "dasri": {"bronze": 0.85, "copper": 0.8}}


def dress(p: Piece) -> None:
    for role, (lib, tint, keep, tile) in MATS[p.culture].items():
        met = METALLIC.get(p.culture, {}).get(role, 0.0)
        p.add_mat(role, K.PBRMatSpec(name=f"{p.culture}.{role}", lib_id=lib, tint=tuple(tint), keep=keep,
                                     rough_bias=0.0, metallic=met, tile_m=tile, wrap_repeat=True, double_sided=True,
                                     out_res=512 if role not in ("wall", "roof", "brick", "wall_in", "floor") else 1024))


def io_rec(culture, trade, inputs, outputs, station, ruling=CENSUS, process=None, **extra) -> dict:
    io = {"ruling": ruling, "trade": trade, "inputs": list(inputs), "outputs": list(outputs), "station": station}
    row = K.trades_row(culture, trade)
    if culture == "dasri":
        assert row, f"no DS_TRADES row for {trade}"
    if row:
        io["tradesTable"] = row["table"]
        io["tradesKeys"] = row["keys"]
        if row["note"]:
            io["tradesNote"] = row["note"]
        if row.get("gap"):
            io["tradesGap"] = row["gap"]
    else:
        io["tradesTable"] = None
        io["tradesGap"] = f"no {culture} *_TRADES table yet ({KRA} s6 item 2 owes one)"
    if process:
        io["process"] = list(process)
    io.update(extra)
    return io


def new(key, culture, venue, name, family, src, io=None, wealth=0.5, plan=None) -> Piece:
    st = {"kimr": kst, "tungang": tst, "dasri": dst}[culture]()
    p = Piece(key, st, venue, src, name=name, family=family, types=[venue, family], wealth=wealth)
    p.meta["planKey"] = plan or key
    p.io = io
    dress(p)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# geometry helpers (builder-local; the kernel is not edited)
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, rect, h, sides=None, skip=(), y0=None, t=None, probe=True, role="wall"):
    """rect_walls on the OUTER rectangle; returns the inner faces."""
    ox0, oz0, ox1, oz1 = rect
    t = p.style.wall_t if t is None else t
    p.rect_walls(ox0 + t / 2, oz0 + t / 2, ox1 - t / 2, oz1 - t / 2, h, t=t, sides=sides or {}, skip=skip, y0=y0,
                 probe=probe, batter=0.0, role=role)
    return ox0 + t, oz0 + t, ox1 - t, oz1 - t


def face(rect, side, pos):
    """A frame on the OUTER face of a rect side at `pos` (x on front/back, z on left/right): at(du, y, dn) with du along
    the wall's run (front +x, back -x, right -z, left +z) and dn outward; ry turns a box's local x onto the run."""
    ox0, oz0, ox1, oz1 = rect
    P, T, N = {"front": ((pos, oz1), (1, 0), (0, 1)), "back": ((pos, oz0), (-1, 0), (0, -1)),
               "right": ((ox1, pos), (0, -1), (1, 0)), "left": ((ox0, pos), (0, 1), (-1, 0))}[side]
    ry = K._yaw_of(T[0], T[1])

    def at(du, y, dn):
        return (P[0] + T[0] * du + N[0] * dn, y, P[1] + T[1] * du + N[1] * dn)
    return at, ry


def side_u(rect, side, pos):
    ox0, oz0, ox1, oz1 = rect
    cx, cz = (ox0 + ox1) / 2, (oz0 + oz1) / 2
    return {"front": pos - cx, "back": cx - pos, "right": cz - pos, "left": pos - cz}[side]


def sides_from(p: Piece, rect, specs):
    """specs: [(side, pos, Opening kwargs)] -> (sides dict of Openings, cuts {side: [(a, b)]} in u for skirts)."""
    sides, cuts = {}, {}
    for side, pos, kw in specs:
        o = Opening(side_u(rect, side, pos), **kw)
        sides.setdefault(side, []).append(o)
        if o.kind != "window" and o.sill < 0.3:
            w = o.w or (p.style.door_w if o.kind != "gate" else max(2.2, p.style.door_w * 1.8))
            cuts.setdefault(side, []).append((o.u - w / 2 - 0.12, o.u + w / 2 + 0.12))
    return sides, cuts


def skirt(p: Piece, rect, h, role, cuts=None, proud=0.05, sides=("front", "back", "left", "right")):
    """A base course (stone course / basalt socle) on the outer faces, proud by `proud`, broken at the door cuts (u)."""
    ox0, oz0, ox1, oz1 = rect
    cuts = cuts or {}
    W, D = ox1 - ox0, oz1 - oz0
    for side in sides:
        if side in ("front", "back"):
            L = W + 2 * proud
            mid = (ox0 + ox1) / 2
        else:
            L = D - 0.06
            mid = (oz0 + oz1) / 2
        runs, cur = [], -L / 2
        for a, b in sorted(cuts.get(side, [])):
            runs.append((cur, a))
            cur = b
        runs.append((cur, L / 2))
        at, ry = face(rect, side, mid)
        for a, b in runs:
            if b - a < 0.05:
                continue
            p.box(role, at((a + b) / 2, h / 2, proud / 2 - 0.015), (b - a, h, proud + 0.03), ry=ry, collide=False)


def part_x(p: Piece, z, xa, xb, h, doors=(), y0=None, t=0.25, role="wall_in"):
    """Partition along +x at z (its n, the `out` side, is +z). doors: [(x, Opening kwargs)]."""
    mid = (xa + xb) / 2
    p.wall((xa, z), (xb, z), h, t=t, y0=y0, openings=[Opening(x - mid, **kw) for x, kw in doors], role=role, probe=False)


def part_z(p: Piece, x, za, zb, h, doors=(), y0=None, t=0.25, role="wall_in"):
    """Partition along +z at x (its n, the `out` side, is -x). doors: [(z, Opening kwargs)]."""
    mid = (za + zb) / 2
    p.wall((x, za), (x, zb), h, t=t, y0=y0, openings=[Opening(z - mid, **kw) for z, kw in doors], role=role, probe=False)


def register_gate(p: Piece, a, b, u, w, h, y0=0.0, approach=2.4, inside=1.8, out=1, style_="banded"):
    """A swinging gate portal in a builder-drawn wall run a->b (n = right of a->b, as for wall())."""
    L = math.hypot(b[0] - a[0], b[1] - a[1])
    d = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
    n = (-d[1] * out, d[0] * out)
    c = ((a[0] + b[0]) / 2 + d[0] * u, (a[1] + b[1]) / 2 + d[1] * u)
    p.portals.append({
        "id": f"{p.key}.d{p._door_id}", "pos": [round(c[0], 4), round(y0, 4), round(c[1], 4)],
        "yaw": round(math.atan2(n[0], n[1]), 6), "sign": 1, "w": round(w, 4), "h": round(h, 4), "t": 0.09,
        "doorKind": "swing", "pair": w >= 1.75, "style": style_, "archway": False, "explicit": True, "kind": "door",
        "walkFrom": [round(c[0] + n[0] * approach, 4), round(y0, 4), round(c[1] + n[1] * approach, 4)],
        "walkTo": [round(c[0] - n[0] * inside, 4), round(y0, 4), round(c[1] - n[1] * inside, 4)]})
    p._door_id += 1


def stair(p: Piece, x, z, direction, w, y0, y1, inner, role="paving", **kw):
    """p.stairs, asserting the flight stays inside the room's inner faces; its well (the kernel's, 0.3 m wider than the
    flight each side and over its foot) is clipped to them."""
    st = p.stairs(x, z, direction, w, y0, y1, role=role, **kw)
    ix0, iz0, ix1, iz1 = inner
    ex, ez = st["top"]
    side = w / 2
    fx0, fx1 = (min(x, ex), max(x, ex)) if direction[1] == "x" else (x - side, x + side)
    fz0, fz1 = (min(z, ez), max(z, ez)) if direction[1] == "z" else (z - side, z + side)
    assert fx0 >= ix0 - 0.06 and fx1 <= ix1 + 0.06 and fz0 >= iz0 - 0.06 and fz1 <= iz1 + 0.06, \
        f"{p.key}: stair flight {(fx0, fz0, fx1, fz1)} leaves the room {inner}"
    hx0, hz0, hx1, hz1 = st["hole"]
    st["hole"] = (max(hx0, ix0), max(hz0, iz0), min(hx1, ix1), min(hz1, iz1))
    return st


def opening_top(p: Piece, kw, base, top):
    """Where an opening's head (with its archivolt or lintel trim) reaches, as the kernel's wall() draws it."""
    st = p.style
    kind = kw.get("kind", "door")
    if kind == "window":
        w = kw.get("w") or st.window[0]
        hh = kw.get("h") or st.window[1]
        sill = kw.get("sill") or st.window[2]
        arch = kw.get("arch") if kw.get("arch") is not None else ("round" if st.window[3] else "flat")
    else:
        w = kw.get("w") or (st.door_w if kind != "gate" else max(2.2, st.door_w * 1.8))
        hh = kw.get("h") or (st.door_h if kind != "gate" else max(st.door_h, 2.6))
        sill = kw.get("sill", 0.0)
        arch = kw.get("arch") if kw.get("arch") is not None else ("round" if st.arch_doors and kind != "hole" else "flat")
    yt = base + sill + hh
    rise = 0.0
    if arch in ("round", "pointed"):
        rise = min(w / 2 if arch == "round" else w * 0.62, max(0.0, top - yt - 0.15))
        if rise < 0.12:
            rise = 0.0
    return yt, rise, w, yt + rise + (0.16 if rise > 0 else 0.1)


def yard(p: Piece, rect, abut, h=2.8, t=0.4, gate=None, role="rubble", coping="trim"):
    """A walled yard on y=0: rect = the walls' OUTER faces; `abut` = the side a building closes (left open, the side
    walls run up to it); gate = (side, pos, w, h). Coping courses meet end to end (no overlapping coplanar tops).
    Returns the yard's inner rectangle."""
    x0, z0, x1, z1 = rect
    c = [x0 + t / 2, z0 + t / 2, x1 - t / 2, z1 - t / 2]
    if abut == "front":
        c[3] = z1 + t / 2
    if abut == "back":
        c[1] = z0 - t / 2
    gates, gh = {}, 0.0
    if gate:
        side, pos, w, gh = gate
        gates[side] = [Opening(side_u(tuple(c), side, pos), kind="gate", w=w, h=gh, style="banded")]
    H = max(h, gh + 0.45)
    p.compound_wall(*c, h=H, t=t, gates=gates, role=role, coping=False, skip=(abut,))
    if coping:
        for side, zz in (("front", z1 - t / 2), ("back", z0 + t / 2)):
            if side != abut:
                p.box(coping, ((x0 + x1) / 2, H + 0.05, zz), (x1 - x0 + 0.06, 0.1, t + 0.06), collide=False)
        za = z0 if abut == "back" else z0 + t + 0.03
        zb = z1 if abut == "front" else z1 - t - 0.03
        for xx in (x0 + t / 2, x1 - t / 2):
            p.box(coping, (xx, H + 0.05, (za + zb) / 2), (t + 0.06, 0.1, zb - za), collide=False)
    return (x0 + t, z0 if abut == "back" else z0 + t, x1 - t, z1 if abut == "front" else z1 - t)


def heap(p: Piece, role, x, z, r, n, y=None, seed=1, flat=0.7):
    """A pile of lumps (spheres) on y."""
    y = p.y0 if y is None else y
    import random
    rnd = random.Random(seed)
    with p.fitting("heap"):
        for i in range(n):
            a = rnd.random() * 2 * PI
            rr = r * math.sqrt(rnd.random()) * 0.8
            s = r * (0.28 + 0.18 * rnd.random())
            lev = 0.0 if i < n * 0.6 else s * 0.9
            p.sphere(role, (x + rr * math.sin(a), y + s * flat + lev, z + rr * math.cos(a)), s, scale=(1.0, flat, 1.0), n=7)
        p._collide_box((x, y + r * 0.35, z), (2 * r, r * 0.7, 2 * r), None)


def crank_wheel(p: Piece, role, c, r, axis="x", tr=0.04, n=16):
    p.mb.add_torus(role, r, tr, n_maj=n, n_min=5, axis=axis, offset=c)


# ======================================================================================================================
# KIMR
# ======================================================================================================================
def km_tdoor(side, pos, **kw):
    """The Kimr T-door: an open portal 1.8 m wide at the head bar, its lower slot narrowed to 1.2 m by adobe infill."""
    o = dict(kind="arch", w=1.8, h=2.35, arch="flat")
    o.update(kw)
    return (side, pos, o)


def km_tinfill(p: Piece, rect, side, pos, y0, t=None, role="wall", w_bar=1.8, w_slot=1.2, h_low=1.55):
    t = p.style.wall_t if t is None else t
    at, ry = face(rect, side, pos)
    side_w = (w_bar - w_slot) / 2
    for s in (-1, 1):
        p.box(role, at(s * (w_slot / 2 + side_w / 2), y0 + h_low / 2, -t / 2), (side_w, h_low, t), ry=ry)
        # pole jamb of the lower slot
        p.box("timber", at(s * (w_slot / 2 + 0.04), y0 + h_low / 2, -t / 2), (0.08, h_low, t + 0.05), ry=ry, collide=False)
    # pole lintel over the head bar, the rolled hide screen on it (both clear of the walker's head over the door)
    p.tube("timber", at(-w_bar / 2 - 0.35, y0 + 2.55, 0.12), at(w_bar / 2 + 0.35, y0 + 2.55, 0.12), 0.07, n=6)
    p.mb.add_cylinder("hide", 0.09, 0.09, w_slot, n_seg=8, center=at(0, y0 + 2.71, 0.12), rot=rot_y(ry) @ rot_z(PI / 2))
    p.box("ochre", at(0, y0 + 2.71, 0.22), (0.5, 0.06, 0.02), ry=ry, collide=False)


def km_block(p: Piece, rect, h, specs, y0=None, role="wall", parapet=0.45, ribs=("front", "left", "right"),
             vigas="z", skirt_h=0.75, probe=True, parapet_sides=("front", "back", "left", "right")):
    """A Kimr pueblo cell block: adobe (or kaolin) walls, stone course, flat earth roof with parapet, vigas, rib
    parapet. Returns (ix0, iz0, ix1, iz1, top, roof_top)."""
    sides, cuts = sides_from(p, rect, specs)
    ix = walls(p, rect, h, sides=sides, y0=y0, role=role, probe=probe)
    base = p.y0 if y0 is None else y0
    top = base + h
    if y0 is None and skirt_h:
        skirt(p, rect, skirt_h, "stonec", cuts)
    for side, pos, kw in specs:
        if kw.get("kind") == "arch" and abs(kw.get("w", 0) - 1.8) < 1e-6:
            km_tinfill(p, rect, side, pos, base, role=role)
    ox0, oz0, ox1, oz1 = rect
    p.roof_flat(ox0, oz0, ox1, oz1, top, t=0.25, parapet=parapet, role="roof", parapet_role=role,
                ceiling_role="timber", parapet_sides=parapet_sides)
    km_vigas(p, rect, top - 0.12, vigas)
    if ribs and parapet:
        km_ribs(p, rect, top + 0.25 + parapet, ribs)
    return ix + (top, top + 0.25)


def km_vigas(p: Piece, rect, y, axis="z", step=0.85, proj=0.45, skip=()):
    """Vigas (larch, every seventh a mammoth bone) projecting both faces, every other one horn-capped; `skip` =
    (a, b) ranges of the stepping coordinate left clear (stair wells)."""
    ox0, oz0, ox1, oz1 = rect

    def clear(v):
        return all(not (a - 0.1 <= v <= b + 0.1) for a, b in skip)
    if axis == "z":
        xs = [ox0 + 0.55 + k * step for k in range(int((ox1 - ox0 - 1.1) / step) + 1)]
        for k, x in enumerate(xs):
            if not clear(x):
                continue
            role = "ivory" if k % 7 == 3 else "timber"
            if role == "ivory":
                p.mb.add_cylinder("ivory", 0.1, 0.1, oz1 - oz0 + 2 * proj, n_seg=8, center=(x, y, (oz0 + oz1) / 2),
                                  rot=rot_x(PI / 2))
            else:
                p.box("timber", (x, y, (oz0 + oz1) / 2), (0.16, 0.16, oz1 - oz0 + 2 * proj), collide=False)
            if k % 2 == 0:
                for s, zz in ((1, oz1 + proj), (-1, oz0 - proj)):
                    p.mb.add_cylinder("horn", 0.1, 0.02, 0.22, n_seg=7, center=(x, y, zz + s * 0.1), rot=rot_x(s * PI / 2))
    else:
        zs = [oz0 + 0.55 + k * step for k in range(int((oz1 - oz0 - 1.1) / step) + 1)]
        for k, z in enumerate(zs):
            if not clear(z):
                continue
            p.box("timber", ((ox0 + ox1) / 2, y, z), (ox1 - ox0 + 2 * proj, 0.16, 0.16), collide=False)
            if k % 2 == 0:
                for s, xx in ((1, ox1 + proj), (-1, ox0 - proj)):
                    p.mb.add_cylinder("horn", 0.1, 0.02, 0.22, n_seg=7, center=(xx + s * 0.1, y, z), rot=rot_z(-s * PI / 2))


def km_ribs(p: Piece, rect, y, sides=("front", "left", "right"), step=1.1, h=0.95):
    """Mammoth ribs standing in the parapet top (curving outward), a pole rail through them."""
    ox0, oz0, ox1, oz1 = rect
    for side in sides:
        L = (ox1 - ox0) if side in ("front", "back") else (oz1 - oz0)
        mid = (ox0 + ox1) / 2 if side in ("front", "back") else (oz0 + oz1) / 2
        at, ry = face(rect, side, mid)
        n = int((L - 0.6) / step)
        for k in range(n + 1):
            u = -L / 2 + 0.3 + k * (L - 0.6) / max(1, n)
            pts = [at(u, y - 0.05, -0.12), at(u, y + h * 0.45, 0.02), at(u, y + h * 0.8, 0.12), at(u, y + h, 0.06)]
            for a, b in zip(pts[:-1], pts[1:]):
                p.tube("ivory", a, b, 0.055, n=6)
        p.tube("timber", at(-L / 2 + 0.3, y + h * 0.55, 0.02), at(L / 2 - 0.3, y + h * 0.55, 0.02), 0.04, n=5)


def km_tusk_arch(p: Piece, cx, cz, half, h, along="x", y=0.0):
    """Two mammoth tusks rising from stone sockets either side and meeting over the middle."""
    for s in (-1, 1):
        pts = []
        for i in range(7):
            f = i / 6
            a = f * PI / 2
            off = s * half * math.cos(a)
            yy = y + 0.35 + (h - 0.35) * math.sin(a) ** 0.9
            pts.append((cx + off, yy, cz) if along == "x" else (cx, yy, cz + off))
        for i, (a, b) in enumerate(zip(pts[:-1], pts[1:])):
            p.tube("ivory", a, b, 0.17 - 0.018 * i, n=8)
        bx, bz = (cx + s * half, cz) if along == "x" else (cx, cz + s * half)
        p.box("stonec", (bx, y + 0.2, bz), (0.6, 0.4, 0.6), chamfer=True)


def km_skull(p: Piece, x, y, z, ry=0.0, s=1.0, horns=True):
    p.sphere("skull", (x, y, z), 0.28 * s, scale=(1.0, 0.8, 1.25), n=9)
    p.sphere("skull", (x + math.sin(ry) * 0.28 * s, y - 0.12 * s, z + math.cos(ry) * 0.28 * s), 0.15 * s,
             scale=(1.0, 0.8, 1.3), n=7)
    if horns:
        for sd in (-1, 1):
            c = rot_y(ry) @ [sd * 0.22 * s, 0, 0]
            tip = rot_y(ry) @ [sd * 0.62 * s, 0.32 * s, -0.08 * s]
            p.tube("horn", (x + c[0], y + 0.05, z + c[2]), (x + tip[0], y + tip[1], z + tip[2]), 0.06 * s, n=6)


def km_hands(p: Piece, rect, side, pos, y, n=3):
    at, ry = face(rect, side, pos)
    for k in range(n):
        p.box("ochre", at(-0.5 + k * 0.42, y + 0.13 * (k % 2), 0.012), (0.17, 0.2, 0.012), ry=ry + 0.2 * (k - 1), collide=False)


def km_ladder(p: Piece, x, z, y0, y1, ry=0.0, w=0.56):
    with p.fitting("ladder"):
        p.ladder(x, z, y0, y1, ry=ry, w=w)
        c = rot_y(ry) @ [w / 2, 0, 0]
        for s in (-1, 1):
            p.mb.add_cylinder("horn", 0.05, 0.01, 0.2, n_seg=6, center=(x + s * c[0], y1 + 0.1, z + s * c[2]))


def km_hearth(p: Piece, x, z, r=0.68, y=None):
    y = p.y0 if y is None else y
    with p.fitting("dung hearth"):
        p.lathe("stonec", [(r, 0.0), (r, 0.22), (r - 0.16, 0.22), (r - 0.16, 0.02), (0.0, 0.02)], x, y, z, n=14)
        p.cyl("ash", x, y + 0.02, z, r - 0.17, 0.05, n=12, collide=False)
        for k in range(5):
            a = k * 1.3
            p.cyl("dung", x + 0.25 * math.sin(a), y + 0.07, z + 0.25 * math.cos(a), 0.12, 0.05, n=8, collide=False)
        p._collide_box((x, y + 0.11, z), (2 * r, 0.22, 2 * r), None)
    p.fixture((x, y + 0.5, z), kind="hearth", floor_y=y, ceil_y=y + 2.6, rng=6.0, amp=0.9)


def km_cowl(p: Piece, x, z, y, s=1.2):
    """A roof hatch with its smoke cowl (a hide on four poles, horn-capped) over it."""
    for dx, dz, sx, sz in ((0, s / 2, s + 0.16, 0.16), (0, -s / 2, s + 0.16, 0.16), (s / 2, 0, 0.16, s), (-s / 2, 0, 0.16, s)):
        p.box("timber", (x + dx, y + 0.08, z + dz), (sx, 0.16, sz), collide=False)
    for dx in (-s / 2, s / 2):
        for dz in (-s / 2, s / 2):
            p.cyl("timber", x + dx, y, z + dz, 0.05, 0.75, n=6, collide=False)
    p.box("hide", (x, y + 0.78, z), (s + 0.3, 0.05, s + 0.3), collide=False)


def km_shell_tub(p: Piece, x, z, r=0.55, y=None, liquid=True):
    y = p.y0 if y is None else y
    with p.fitting("shell tub"):
        k = 6
        prof = [(r * math.sin(0.5 * PI * i / k) * 1.0, r * 0.75 * (1 - math.cos(0.5 * PI * i / k))) for i in range(k + 1)]
        p.lathe("shell", prof, x, y, z, n=14)
        if liquid:
            p.cyl("ash" if not liquid else "liquid", x, y + r * 0.5, z, r * 0.9, 0.02, n=12, collide=False)
        p._collide_box((x, y + r * 0.38, z), (2 * r, r * 0.75, 2 * r), None)


def km_hero_hall() -> Piece:
    io = io_rec("kimr", "temple priests and servants", ["masks", "ochre", "fat", "dung_fuel"], ["rites", "hero_tellings"],
                "hero_dais", ruling="LORE.md s6.24 (the masked hero society, Pibl y Hol); KIMR-SITES.md")
    p = new("km-hero-hall", "kimr", "chapterhouse", "Hall of the hero society", "hero_hall", KM_SRC + "; km-hero-hall",
            io, wealth=0.7)
    R = (-6.5, -5.0, 6.5, 5.0)
    p.ground_slab(-6.6, -5.1, 6.6, 5.1, h=0.12)
    y = p.y0
    H = 3.4
    win = dict(kind="window", w=0.45, h=0.4, sill=2.3)
    specs = [km_tdoor("front", 0.0), ("left", -2.5, win), ("left", 1.8, win), ("right", -2.5, win), ("right", 1.8, win),
             ("back", -3.0, win), ("back", 3.0, win)]
    ix0, iz0, ix1, iz1, top, rt = km_block(p, R, H, specs, role="kaolin")
    zp = -2.0
    part_x(p, zp, ix0, ix1, H, doors=[(-4.0, dict(kind="arch", w=1.2, h=2.3, arch="flat", approach=1.3, inside=1.2))],
           t=0.3, role="kaolin")
    # ---- the hall: hearth and deflector, built-in benches, hero dais with the skull throne
    km_hearth(p, 0.0, 0.9)
    with p.fitting("deflector"):
        p.box("stonec", (0.0, y + 0.45, 2.25), (1.2, 0.9, 0.12))
    for sx in (-1, 1):
        with p.fitting("wall bench"):
            p.box("wall_in", (sx * (ix1 - 0.3), y + 0.22, 1.3), (0.6, 0.44, 5.2))
            p.box("fabric", (sx * (ix1 - 0.3), y + 0.46, 1.3), (0.5, 0.05, 4.6), chamfer=True, collide=False)
    p.dais(0.0, -1.2, 3.4, 1.2, h=0.4, role="stonec", step_role="stonec")
    with p.fitting("skull throne"):
        yt = y + 0.4
        p.box("stonec", (0.0, yt + 0.25, -1.4), (1.1, 0.5, 0.7))
        p.box("fabric", (0.0, yt + 0.52, -1.35), (0.95, 0.06, 0.6), chamfer=True, collide=False)
        p.box("timber", (0.0, yt + 1.0, -1.72), (1.0, 1.5, 0.12), collide=False)
        km_skull(p, 0.0, yt + 1.95, -1.72, ry=0.0, s=1.5)
        for s in (-1, 1):
            p.tube("ivory", (s * 0.6, yt + 0.1, -1.6), (s * 0.85, yt + 1.3, -1.45), 0.08, n=6)
            p.tube("ivory", (s * 0.85, yt + 1.3, -1.45), (s * 0.55, yt + 2.0, -1.3), 0.06, n=6)
    p.room("hall", ix0, zp + 0.15, ix1, iz1, y, top - 0.02, fixtures=2)
    # ---- the Mask House: mask racks, the ivory greatsword stand, the tally hide
    p.rack(0.8, iz0 + 0.35, 3.4, 2.1, hangs=None, n=3)
    with p.fitting("masks"):
        for k in range(8):
            mx = 0.8 - 1.4 + (k % 4) * 0.93
            my = y + 1.25 + (k // 4) * 0.62
            role = ("ivory", "hide", "kaolin", "skull")[k % 4]
            p.sphere(role, (mx, my, iz0 + 0.42), 0.2, scale=(0.85, 1.25, 0.35), n=8)
            p.box("ochre", (mx, my + 0.05, iz0 + 0.5), (0.26, 0.05, 0.02), collide=False)
    with p.fitting("greatsword stand"):
        p.box("stonec", (4.6, y + 0.25, iz0 + 0.7), (0.7, 0.5, 0.5))
        p.tube("ivory", (4.45, y + 0.5, iz0 + 0.7), (4.45, y + 2.4, iz0 + 0.62), 0.07, n=6)
        p.tube("ivory", (4.75, y + 0.5, iz0 + 0.7), (4.75, y + 2.2, iz0 + 0.62), 0.07, n=6)
        p.box("horn", (4.6, y + 1.05, iz0 + 0.7), (0.6, 0.06, 0.12), collide=False)
    p.rack(ix1 - 0.3, (iz0 + zp) / 2, 1.6, 2.0, ry=PI / 2, hangs="hide", n=2)
    p.chest(-4.6, iz0 + 0.6)
    p.room("mask_house", ix0, iz0, ix1, zp - 0.15, y, top - 0.02, fixtures=1)
    # ---- outside: tusk porch, skull over the door, tusk standards, hand-prints, ladder to the roof, roof hatch
    km_tusk_arch(p, 0.0, 5.75, 1.35, 3.6, along="x")
    km_skull(p, 0.0, y + 2.95, 5.0 + 0.2, s=1.1)
    for sx in (-1, 1):
        p.cyl("timber", sx * 2.9, 0.0, 5.9, 0.09, 3.3, n=8)
        for k in range(3):
            p.cyl("ochre", sx * 2.9, 0.6 + k * 0.7, 5.9, 0.1, 0.12, n=8, collide=False)
        km_skull(p, sx * 2.9, 3.45, 5.9, s=0.8)
    km_hands(p, R, "front", -2.0, y + 1.4)
    km_hands(p, R, "front", 2.2, y + 1.3)
    km_ladder(p, 6.85, 1.2, 0.0, rt + 0.45 + 1.8, ry=PI / 2)
    km_cowl(p, 0.0, 0.9, rt)
    return p


def km_kiva() -> Piece:
    p = new("km-kiva", "kimr", "shrine", "Kiva (glyptodont-shell round shrine)", "kiva", KM_SRC + "; km-kiva",
            None, wealth=0.6)
    p.y0 = 0.0
    r, t, H = 4.5, 0.6, 2.9
    ri = r - t / 2
    door = Opening(kind="arch", w=1.8, h=2.35, arch="flat", inside=2.2)
    p.ring_wall(0.0, 0.0, r, H, t=t, gaps=[(0.0, 1.8, door)], n=28, role="stonec")
    zc = r * math.cos((0.9 + 0.25) / r)
    # T-door infill on the chord panel
    for s in (-1, 1):
        p.box("stonec", (s * 0.75, 0.775, zc), (0.3, 1.55, t))
        p.box("timber", (s * 0.64, 0.775, zc), (0.08, 1.55, t + 0.05), collide=False)
    p.tube("timber", (-1.3, 2.43, zc + 0.36), (1.3, 2.43, zc + 0.36), 0.07, n=6)
    p.mb.add_cylinder("hide", 0.09, 0.09, 1.2, n_seg=8, center=(0.0, 2.2, zc + 0.36), rot=rot_z(PI / 2))
    # floor, earth berm (the kiva is half buried), entry passage walls
    p.cyl("floor", 0.0, 0.0, 0.0, ri + 0.05, 0.02, n=28, collide=False)
    gap = 0.42
    p.lathe("roof", [(6.9, 0.0), (r + t / 2 + 0.02, 1.7), (r + t / 2 + 0.02, 0.0), (6.9, 0.0)], 0.0, 0.0, 0.0, n=26,
            theta0=gap, theta1=2 * PI - gap, smooth=True)
    for th in (gap, 2 * PI - gap):
        sa, ca = math.sin(th), math.cos(th)
        ro = r + t / 2 + 0.02
        p.quad("roof", [(ro * sa, 0.0, ro * ca), (6.9 * sa, 0.0, 6.9 * ca), (ro * sa, 1.7, ro * ca)])
    for s in (-1, 1):
        p.box("stonec", (s * 1.3, 0.85, 5.8), (0.35, 1.7, 2.4))
    # inside: bench ring with pilasters, kaolin mural band with hand-prints, sipapu, hearth, deflector, ventilator
    bg = 0.36
    p.lathe("wall_in", [(ri - 0.7, 0.0), (ri - 0.7, 0.52), (ri + 0.01, 0.52)], 0.0, 0.0, 0.0, n=26, theta0=bg,
            theta1=2 * PI - bg)
    for th in (bg, 2 * PI - bg):
        sa, ca = math.sin(th), math.cos(th)
        p.quad("wall_in", [((ri - 0.7) * sa, 0.0, (ri - 0.7) * ca), (ri * sa, 0.0, ri * ca), (ri * sa, 0.52, ri * ca),
                           ((ri - 0.7) * sa, 0.52, (ri - 0.7) * ca)])
    for k in range(6):
        a = PI / 6 + k * PI / 3
        if abs(math.remainder(a, 2 * PI)) < 0.5:
            continue
        p.box("stonec", ((ri - 0.35) * math.sin(a), 1.2, (ri - 0.35) * math.cos(a)), (0.6, 1.4, 0.7), ry=a)
        p.box("timber", ((ri - 0.35) * math.sin(a), 1.95, (ri - 0.35) * math.cos(a)), (0.75, 0.14, 0.8), ry=a, collide=False)
    p.lathe("kaolin", [(ri - 0.025, 0.95), (ri - 0.025, 1.6)], 0.0, 0.0, 0.0, n=26, theta0=0.4, theta1=2 * PI - 0.4)
    for k in range(9):
        a = 0.7 + k * 0.6
        p.box("ochre", ((ri - 0.035) * math.sin(a), 1.2 + 0.15 * (k % 2), (ri - 0.035) * math.cos(a)), (0.17, 0.2, 0.012),
              ry=a, collide=False)
        if k % 3 == 1:
            p.box("ochre", ((ri - 0.035) * math.sin(a + 0.15), 1.45, (ri - 0.035) * math.cos(a + 0.15)), (0.6, 0.05, 0.012),
                  ry=a + 0.15, collide=False)
    p.cyl("liquid", -1.3, 0.0, -0.6, 0.11, 0.025, n=8, collide=False)
    km_hearth(p, 0.0, 0.0, r=0.68)
    with p.fitting("deflector"):
        p.box("stonec", (0.0, 0.5, 1.35), (1.1, 1.0, 0.14))
    with p.fitting("ventilator"):
        p.box("stonec", (0.0, 0.45, -(ri - 0.2)), (0.6, 0.9, 0.4))
        p.box("liquid", (0.0, 0.4, -(ri - 0.42)), (0.4, 0.5, 0.02), collide=False)
    p.box("stonec", (0.0, 0.9, -(r + t / 2 + 0.3)), (0.8, 1.8, 0.6))
    # the corbelled shell dome (4 tiers stepping in), osteoderm rosettes, oculus with its smoke cowl and ladder
    tiers = [(r + t / 2, 4.35), (4.22, 3.55), (3.42, 2.45), (2.32, 0.95)]
    yb = H
    th = 0.38
    for k, (rb, rt) in enumerate(tiers):
        yt = yb + 0.6
        p.lathe("shell", [(rb, yb), (rt, yt), (rt - th, yt), (rb - th - (0.3 if k == 0 else 0.0), yb), (rb, yb)],
                0.0, 0.0, 0.0, n=26)
        p._collide_box((0.0, yb + 0.3, 0.0), (rb * 1.3, 0.6, rb * 1.3), None)
        nr = 9 + 3 * (3 - k)
        for i in range(nr):
            a = (i + 0.5 * k) * 2 * PI / nr
            rm = (rb + rt) / 2 + 0.03
            p.mb.add_cylinder("ivory" if (i + k) % 4 == 0 else "skull", 0.13, 0.13, 0.05, n_seg=6,
                              center=(rm * math.sin(a), (yb + yt) / 2, rm * math.cos(a)),
                              rot=rot_y(a) @ rot_x(math.atan2(0.6, rb - rt)))
        yb = yt - 0.05
    ytop = yb + 0.05
    km_cowl(p, 0.0, 0.0, ytop, s=1.4)
    km_ladder(p, 0.35, -0.25, 0.0, ytop + 0.55, ry=0.0)
    # outside: skull over the entry, tusks flanking it, hand-prints
    km_skull(p, 0.0, 3.2, zc + 0.5, s=1.0)
    for s in (-1, 1):
        p.tube("ivory", (s * 1.3, 0.3, 7.3), (s * 1.5, 1.8, 7.4), 0.13, n=7)
        p.tube("ivory", (s * 1.5, 1.8, 7.4), (s * 1.05, 2.7, 7.5), 0.1, n=7)
        p.box("stonec", (s * 1.3, 0.2, 7.3), (0.5, 0.4, 0.5), chamfer=True)
    p.room("kiva", -ri * 0.72, -ri * 0.72, ri * 0.72, ri * 0.72, 0.0, H - 0.02, fixtures=1)
    return p


def km_pen_run(p: Piece, a, b, gates=(), h_stone=1.2, h_bone=1.95):
    """A korl wall run: stone footing to 1.2 m, three courses of stacked mammoth bone above, ivory posts; gates are
    (u, w, h) cut through it (registered as swinging gate portals)."""
    L = math.hypot(b[0] - a[0], b[1] - a[1])
    d = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
    ry = K._yaw_of(*d)
    runs, cur = [], -L / 2
    for u, w, h in sorted(gates):
        runs.append((cur, u - w / 2 - 0.2))
        cur = u + w / 2 + 0.2
    runs.append((cur, L / 2))
    mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)

    def at(u):
        return (mid[0] + d[0] * u, mid[1] + d[1] * u)
    for u0, u1 in runs:
        if u1 - u0 < 0.1:
            continue
        c = at((u0 + u1) / 2)
        p.box("stonec", (c[0], h_stone / 2, c[1]), (u1 - u0, h_stone, 0.55), ry=ry)
        for k in range(3):
            yy = h_stone + 0.13 + k * 0.24
            off = 0.12 * (k % 2)
            for s in (-1, 1):
                pa, pb = at(u0 + 0.05 + off), at(u1 - 0.05 - off)
                nn = (-d[1] * s * 0.1, d[0] * s * 0.1)
                p.tube("ivory", (pa[0] + nn[0], yy, pa[1] + nn[1]), (pb[0] + nn[0], yy, pb[1] + nn[1]), 0.12, n=6)
        p._collide_box((c[0], (h_stone + h_bone) / 2, c[1]), (u1 - u0, h_bone - h_stone, 0.4), rot_y(ry))
        np_ = max(1, int((u1 - u0) / 1.7))
        for k in range(np_ + 1):
            q = at(u0 + 0.1 + (u1 - u0 - 0.2) * k / np_)
            p.cyl("ivory", q[0], 0.0, q[1], 0.09, h_bone + 0.45, r_top=0.05, n=7, collide=False)
    for u, w, h in gates:
        for s in (-1, 1):
            q = at(u + s * (w / 2 + 0.12))
            p.cyl("timber", q[0], 0.0, q[1], 0.13, h + 0.3, n=8)
        register_gate(p, a, b, u, w, h)


def km_corral_smoke() -> Piece:
    io = io_rec("kimr", "butchers", ["tusker_carcass", "dung_fuel", "salt"],
                ["smoked_meat", "hides", "fat", "marrow_bone", "ivory"], "smudge_pit",
                ruling="KIMR-SITES.md (meat, marrow and melons; ivory, tusker hide, fat out); kimr-tongue.md 'korl'",
                process=["pen", "butchering_slab", "flaying_frame", "meat_racks", "smokehouse", "fat_stones"])
    p = new("km-corral-smoke", "kimr", "workshop", "Korl and smokehouse", "corral_smokehouse",
            KM_SRC + "; km-corral-smoke", io)
    p.ground_slab(3.3, -4.7, 8.3, 1.5, h=0.12)
    y = p.y0
    S = (3.4, -4.6, 8.2, 1.4)
    ix0, iz0, ix1, iz1, top, rt = km_block(p, S, 2.75, [km_tdoor("front", 5.8)], ribs=("front", "right"), vigas="x")
    # smokehouse: dung smudge pit, meat racks along both walls, the smoke vent under its cowl
    with p.fitting("smudge pit"):
        p.lathe("stonec", [(0.6, 0.0), (0.6, 0.3), (0.45, 0.3), (0.45, 0.02), (0.0, 0.02)], 5.8, y, -2.9, n=12)
        heap(p, "dung", 5.8, -2.9, 0.4, 7, y=y + 0.02, seed=3, flat=0.4)
        p.cyl("ash", 5.8, y + 0.03, -2.9, 0.44, 0.04, n=10, collide=False)
    p.fixture((5.8, y + 0.5, -2.9), kind="hearth", floor_y=y, ceil_y=top, rng=5.0, amp=0.6)
    for x in (ix0 + 0.35, ix1 - 0.35):
        p.rack(x, (iz0 + iz1) / 2 - 0.3, 3.6, 2.1, ry=PI / 2, hangs="flesh", n=3)
    p.room("smokehouse", ix0, iz0, ix1, iz1, y, top - 0.02, fixtures=1)
    km_cowl(p, 5.8, -2.9, rt, s=0.9)
    # the korl: stone footing and stacked bone, twin-tusk gate to the grazing, side gate to the work yard
    x0, z0, x1, z1 = -8.2, -4.4, 2.9, 4.4
    km_pen_run(p, (x0, z1), (x1, z1), gates=[(-3.0 - (x0 + x1) / 2, 2.6, 2.9)])
    km_pen_run(p, (x1, z0 + 0.3), (x0, z0 + 0.3))
    km_pen_run(p, (x0 + 0.27, z0 + 0.55), (x0 + 0.27, z1 - 0.28))
    km_pen_run(p, (x1 - 0.27, z1 - 0.28), (x1 - 0.27, z0 + 0.55), gates=[((z1 + z0) / 2 - 2.6, 1.7, 2.3)])
    km_tusk_arch(p, -3.0, z1 + 0.55, 1.75, 3.7, along="x")
    for (cx, cz) in ((x0, z1), (x1, z1), (x0, z0 + 0.3), (x1, z0 + 0.3)):
        km_skull(p, cx, 2.25, cz, ry=0.0, s=0.9)
    # inside the pen: hide lean-to, shell trough, fodder, dung cakes drying on the wall
    for xx in (-6.6, -4.2, -1.8):
        p.cyl("timber", xx, 0.0, -2.2, 0.08, 2.0, n=6)
    p.awning(-7.4, -3.9, -1.0, -2.15, 1.95, 2.4, role="hide", posts=False)
    km_shell_tub(p, -0.8, -0.2, r=0.7, y=0.0)
    heap(p, "dung", -6.9, 2.4, 0.7, 10, y=0.0, seed=5, flat=0.35)
    heap(p, "fabric", -6.4, -3.2, 0.8, 8, y=0.0, seed=7, flat=0.5)
    p.room("pen", x0, z0, x1, z1, 0.0, 2.6, enclosed=False, fixtures=0)
    # the work yard (z 1.5..4.6 beside the smokehouse): slab, flaying frame, meat racks, fat over hot stones
    with p.fitting("butchering slab"):
        p.box("stonec", (7.6, 0.45, 3.4), (1.0, 0.9, 2.0))
        p.box("liquid", (7.6, 0.905, 3.4), (0.1, 0.01, 1.8), collide=False)
        p.box("flesh", (7.6, 0.98, 3.0), (0.5, 0.15, 0.6), chamfer=True, collide=False)
    p.rack(4.3, 4.3, 1.8, 2.0, hangs="flesh", n=3, y=0.0)
    p.rack(4.2, 2.2, 1.4, 2.0, ry=PI / 2, hangs="hide", n=1, y=0.0)
    with p.fitting("fat stones"):
        p.lathe("stonec", [(0.5, 0.0), (0.5, 0.25), (0.0, 0.25)], 7.5, 0.0, 1.95, n=10)
        km_shell_tub(p, 7.5, 1.95, r=0.42, y=0.25)
        heap(p, "stonec", 6.85, 1.95, 0.25, 5, y=0.0, seed=2)
    heap(p, "ivory", 8.6, -0.8, 0.5, 6, y=0.0, seed=9, flat=0.4)
    p.room("work_yard", 3.4, 1.5, 8.4, 4.6, 0.0, 2.6, enclosed=False, fixtures=0)
    return p


def km_craft_yard() -> Piece:
    io = io_rec("kimr", "smiths and craftsmen", ["ochre", "kaolin", "bone", "ivory", "horn", "raw_hides", "dung_fuel"],
                ["paint", "bone_black", "ivory_goods", "horn_goods", "brain_tanned_hide"], "mealing_metate",
                ruling="KIMR-SITES.md (the Painters' workshops: ochre, kaolin, bone black); CONTINENTAL-SCOPE.md "
                       "(brain-tan / alum-taw)",
                process=["raw_store", "metates", "charring_pit", "paint_gourds", "tusk_stack", "carving_bench",
                         "hide_frames", "brain_tan_tub"])
    p = new("km-craft-yard", "kimr", "workshop", "Painters' and carvers' yard", "craft_yard", KM_SRC + "; km-craft-yard", io)
    p.ground_slab(-7.1, -6.1, 7.1, -0.9, h=0.12)
    y = p.y0
    B = (-7.0, -6.0, 7.0, -1.0)
    win = dict(kind="window", w=0.45, h=0.4, sill=1.9)
    ix0, iz0, ix1, iz1, top, rt = km_block(p, B, 2.75, [km_tdoor("front", -3.5), km_tdoor("front", 3.5),
                                                        ("back", -3.5, win), ("back", 3.5, win)], ribs=("front",))
    part_z(p, 0.0, iz0, iz1, 2.75, t=0.3, role="wall")
    # grinding room: raw ochre and kaolin -> three metates -> bone-black gourds and paint gourds
    heap(p, "ochre", ix0 + 0.6, iz1 - 0.8, 0.45, 8, seed=11)
    heap(p, "kaolin", ix0 + 0.6, iz1 - 2.0, 0.4, 7, seed=12)
    for k in range(3):
        mx = -5.4 + k * 1.05
        with p.fitting("metate"):
            p.box("stonec", (mx, y + 0.18, iz0 + 0.55), (0.6, 0.36, 0.9))
            p.box("trim", (mx, y + 0.42, iz0 + 0.55), (0.42, 0.1, 0.7), rot=rot_x(-0.18), collide=False)
            p.box("trim", (mx, y + 0.53, iz0 + 0.7), (0.38, 0.08, 0.12), chamfer=True, collide=False)
            p.box(("ochre", "kaolin", "liquid")[k], (mx, y + 0.49, iz0 + 0.35), (0.3, 0.02, 0.25), collide=False)
    p.shelves(-1.0, iz0 + 0.3, 1.4, 0.35, 1.6, goods="jars", n=4)
    with p.fitting("paint gourds"):
        p.box("plank", (-1.2, y + 0.2, -3.0), (0.6, 0.4, 1.4))
        for k in range(5):
            p.sphere("glaze", (-1.2 + 0.12 * (k % 2), y + 0.52, -3.55 + k * 0.28), 0.12, scale=(1, 0.8, 1), n=8)
    p.box("hide", (-5.6, y + 0.01, -2.4), (1.2, 0.02, 0.9), collide=False)
    for k in range(6):
        p.box(("ochre", "kaolin", "liquid")[k % 3], (-5.95 + (k % 3) * 0.35, y + 0.04, -2.6 + (k // 3) * 0.4),
              (0.22, 0.04, 0.22), collide=False)
    p.room("grinding_room", ix0, iz0, -0.15, iz1, y, top - 0.02, fixtures=1)
    # carving room: tusks -> carving bench -> finished ivory and horn
    with p.fitting("tusk stack"):
        for k in range(4):
            p.tube("ivory", (ix1 - 0.4, y + 0.15 + k * 0.22, iz0 + 0.4), (ix1 - 0.55, y + 0.3 + k * 0.22, iz1 - 0.6), 0.12, n=7)
        p._collide_box((ix1 - 0.45, y + 0.5, (iz0 + iz1) / 2), (0.4, 1.0, iz1 - iz0 - 1.0), None)
    p.table(5.0, iz0 + 0.65, 1.8, 0.8, 0.8)
    with p.fitting("carving tools"):
        for k in range(4):
            p.box("horn", (4.4 + k * 0.32, y + 0.82, iz0 + 0.5), (0.04, 0.03, 0.26), collide=False)
        p.tube("ivory", (4.5, y + 0.85, iz0 + 0.8), (5.6, y + 0.88, iz0 + 0.7), 0.09, n=6)
    p.shelves(1.6, iz0 + 0.3, 1.8, 0.35, 1.7, goods="none", n=4)
    heap(p, "horn", 1.2, -2.6, 0.45, 7, seed=21, flat=0.6)
    p.room("carving_room", 0.15, iz0, ix1, iz1, y, top - 0.02, fixtures=1)
    # the yard: dung walls, a pole gate; hide frames, brain-tan tub, bone-black charring pit, bone heap
    yard(p, (-7.0, -1.0, 7.0, 6.0), "back", h=2.4, t=0.4, gate=("front", 0.0, 2.2, 2.3), role="dung", coping=None)
    for zz in (1.9, 4.0):
        p.rack(-5.3, zz, 1.6, 2.1, ry=PI / 2, hangs="hide", n=2, y=0.0)
    km_shell_tub(p, 5.2, 1.4, r=0.75, y=0.0)
    with p.fitting("charring pit"):
        p.lathe("stonec", [(0.7, 0.0), (0.7, 0.35), (0.52, 0.35), (0.52, 0.03), (0.0, 0.03)], 4.8, 0.0, 4.0, n=12)
        p.cyl("ash", 4.8, 0.03, 4.0, 0.52, 0.06, n=10, collide=False)
        heap(p, "liquid", 4.8, 4.0, 0.35, 5, y=0.05, seed=4, flat=0.4)
    p.fixture((4.8, 0.6, 4.0), kind="hearth", floor_y=0.0, ceil_y=3.0, rng=5.0, amp=0.6, interior=False)
    heap(p, "skull", -2.4, 2.0, 0.6, 9, y=0.0, seed=8, flat=0.5)
    km_ladder(p, 6.0, -0.75, 0.0, rt + 0.45 + 1.6, ry=0.0)
    p.room("yard", -6.6, -1.0, 6.6, 5.6, 0.0, 2.6, enclosed=False, fixtures=0)
    km_hands(p, B, "front", -0.9, y + 1.3)
    km_tusk_arch(p, 0.0, 6.55, 1.75, 3.6, along="x")
    return p


def km_granary_terrace() -> Piece:
    io = io_rec("kimr", "granary keepers and millers", ["melons", "fat", "dung_fuel", "marrow_bone"],
                ["stored_melons", "dried_melon", "rendered_fat", "melinbru", "dung_fuel"], "store_cell",
                ruling="KIMR-SITES.md (meat, marrow and melons; no grain; melinbru melon beer; dung fuel)",
                process=["melon_store", "fat_store", "dung_store", "brew_cell", "drying_cell", "terrace_racks"])
    p = new("km-granary-terrace", "kimr", "warehouse", "Melon, fat and dung store terrace", "store_terrace",
            KM_SRC + "; km-granary-terrace (a granary in the plan; the Kimr grow no grain, so this keeps melons, fat "
            "and dung fuel)", io)
    R = (-6.0, -4.5, 6.0, 4.5)
    p.ground_slab(-6.1, -4.6, 6.1, 4.6, h=0.12)
    y = p.y0
    H1, H2 = 2.6, 2.6
    y1 = y + H1
    sides, cuts = sides_from(p, R, [km_tdoor("front", -4.0), km_tdoor("front", 0.0), km_tdoor("front", 4.0)])
    ix0, iz0, ix1, iz1 = walls(p, R, H1, sides=sides)
    skirt(p, R, 0.75, "stonec", cuts)
    for xx in (-4.0, 0.0, 4.0):
        km_tinfill(p, R, "front", xx, y)
    for xx in (-2.0, 2.0):
        part_z(p, xx, iz0, iz1, H1 - 0.25, t=0.3, role="wall")
    st = stair(p, 1.1, 0.1, "+z", 0.9, y, y1, (ix0, iz0, ix1, iz1), role="stonec", tread=0.25)
    p.floor(ix0, iz0, ix1, iz1, y1, t=0.25, holes=[st["hole"]], role="roof", under_role="timber")
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx0, hz0), (hx0, hz1), y1, role="timber")
    p.balustrade((hx1, hz0), (hx1, hz1 - 1.1), y1, role="timber") # open at the head: a wall ahead, one steps off sideways
    p.balustrade((hx0 + 0.05, hz0), (hx1 - 0.05, hz0), y1, role="timber")
    km_vigas(p, R, y1 - 0.38, "z", skip=[(hx0, hx1), (-5.0, -3.0), (-1.0, 1.0), (3.0, 5.0)])  # clear of the T-door heads
    # ground cells: melons on sand beds | dung cakes + the stair | fat in shell tubs, bladders on pegs
    with p.fitting("sand bed"):
        p.box("sand", (-4.0, y + 0.06, -2.4), (2.8, 0.12, 2.6))
    import random
    rnd = random.Random(31)
    with p.fitting("melons"):
        for k in range(18):
            mx = -5.1 + (k % 6) * 0.42 + rnd.uniform(-0.05, 0.05)
            mz = -3.4 + (k // 6) * 0.62
            p.sphere("melon", (mx, y + 0.12 + 0.17, mz), 0.2, scale=(1.0, 0.85, 1.2), n=8)
        p._collide_box((-4.0, y + 0.3, -2.6), (2.6, 0.6, 2.2), None)
    heap(p, "melon", -5.1, 1.2, 0.45, 7, seed=33)
    for k in range(3):
        with p.fitting("dung stack"):
            for j in range(9):
                p.cyl("dung", -1.4, y + 0.02 + j * 0.12, -3.3 + k * 0.85, 0.3, 0.11, n=10, collide=(j == 0))
            p._collide_box((-1.4, y + 0.55, -3.3 + k * 0.85), (0.6, 1.1, 0.6), None)
    for zz in (-3.1, -1.6):
        km_shell_tub(p, 4.6, zz, r=0.6)
    km_shell_tub(p, 3.1, -3.2, r=0.5)
    with p.fitting("bladders"):
        p.tube("timber", (ix1 - 0.1, y + 1.9, -0.6), (ix1 - 0.1, y + 1.9, 1.6), 0.04, n=5)
        for k in range(4):
            p.sphere("hide", (ix1 - 0.22, y + 1.55, -0.4 + k * 0.6), 0.2, scale=(0.8, 1.2, 0.8), n=8)
    heap(p, "skull", 3.0, 1.2, 0.45, 6, seed=35, flat=0.5)
    for nm, xa, xb in (("melon_store", ix0, -2.15), ("dung_store", -1.85, 1.85), ("fat_store", 2.15, ix1)):
        p.room(nm, xa, iz0, xb, iz1, y, y1 - 0.27, fixtures=1)
    # upper cells (set back 4.5 m) behind the terrace
    U = (-6.0, -4.5, 6.0, 0.0)
    sides2, _ = sides_from(p, U, [km_tdoor("front", -4.0), km_tdoor("front", 0.0), km_tdoor("front", 4.0),
                                  ("back", -4.0, dict(kind="window", w=0.45, h=0.4, sill=1.6)),
                                  ("back", 4.0, dict(kind="window", w=0.45, h=0.4, sill=1.6))])
    uix0, uiz0, uix1, uiz1 = walls(p, U, H2, sides=sides2, y0=y1, probe=False)
    for xx in (-4.0, 0.0, 4.0):
        km_tinfill(p, U, "front", xx, y1)
    for xx in (-2.0, 2.0):
        part_z(p, xx, uiz0, uiz1, H2, y0=y1, t=0.3, role="wall")
    y2 = y1 + H2
    p.roof_flat(U[0], U[1], U[2], U[3], y2, t=0.25, parapet=0.45, role="roof", parapet_role="wall", ceiling_role="timber")
    km_vigas(p, U, y2 - 0.12, "z")
    km_ribs(p, U, y2 + 0.7, ("front",))
    # terrace parapet (front and sides of the terrace, on the ground storey's wall tops) with ribs
    for (cx, cz, sx, sz) in ((0.0, 4.27, 12.0, 0.46), (-5.77, 2.02, 0.46, 4.04), (5.77, 2.02, 0.46, 4.04)):
        p.box("wall", (cx, y1 + 0.225, cz), (sx, 0.45, sz))
    p.box("trim", (0.0, y1 + 0.5, 4.27), (12.06, 0.1, 0.52), collide=False)
    for sx in (-1, 1):
        p.box("trim", (sx * 5.77, y1 + 0.5, 2.0), (0.52, 0.1, 4.0), collide=False)
    km_ribs(p, (-6.0, 0.0, 6.0, 4.5), y1 + 0.45, ("front",))
    # upper: melinbru gourds and vat | keeper's tally cell | melon strips drying
    km_shell_tub(p, -4.6, -3.4, r=0.55, y=y1)
    with p.fitting("melinbru gourds"):
        for k in range(8):
            p.sphere("glaze", (-5.6 + (k % 2) * 0.36, y1 + 0.2, -2.5 + (k // 2) * 0.36), 0.16, scale=(1, 1.2, 1), n=8)
        p._collide_box((-5.42, y1 + 0.2, -1.96), (0.7, 0.4, 1.4), None)
    p.rack(-0.8, uiz0 + 0.3, 1.4, 1.9, hangs="hide", n=2, y=y1)
    p.bed(-1.2, -1.5, y=y1, w=0.9, l=1.9)
    p.rack(4.0, uiz0 + 0.4, 2.4, 2.0, hangs="flesh", n=3, y=y1)
    p.rack(4.7, -1.6, 1.6, 2.0, ry=PI / 2, hangs="melon", n=2, y=y1)
    for nm, xa, xb in (("brew_cell", uix0, -2.15), ("keeper_cell", -1.85, 1.85), ("drying_cell", 2.15, uix1)):
        p.room(nm, xa, uiz0, xb, uiz1, y1, y2 - 0.02, fixtures=1)
    # terrace racks, ladder to the upper roof, hand-prints
    p.rack(-3.0, 3.5, 2.0, 1.8, hangs="flesh", n=2, y=y1)
    p.rack(3.6, 3.5, 2.0, 1.8, hangs="melon", n=2, y=y1)          # clear of the stair's head (x 1.1, z 3.4)
    km_ladder(p, -2.9, 0.3, y1, y2 + 0.7 + 1.6, ry=0.0)
    km_hands(p, R, "front", -2.0, y + 1.3)
    p.room("terrace", -5.5, 0.05, 5.5, 4.0, y1, y1 + 2.4, enclosed=False, fixtures=0)
    return p


def km_watch_gate() -> Piece:
    io = io_rec("kimr", "town guard", ["food", "spears", "dung_fuel"], ["watch", "herd_count", "trade_ground"],
                "lookout", ruling="KIMR-SITES.md (the Hall's watch: 150 warriors at the east watch, also the trading "
                                  "ground with Wildcat); kimr rule 3 (ladders drawn up at night)")
    p = new("km-watch-gate", "kimr", "watch_gate", "East watch gate and trading ground", "watch_gate",
            KM_SRC + "; km-watch-gate", io, wealth=0.6)
    R = (-6.5, -3.5, 6.5, 3.5)
    p.ground_slab(-6.6, -3.6, 6.6, 3.6, h=0.12)
    y = p.y0
    H1, H2 = 3.4, 2.75
    y1 = y + H1
    slit = dict(kind="window", w=0.3, h=0.6, sill=1.6)
    gate = dict(kind="gate", w=2.6, h=2.9)
    sides, cuts = sides_from(p, R, [("front", 0.0, gate), ("back", 0.0, dict(gate, inside=1.6)),
                                    ("front", -4.2, slit), ("front", 4.2, slit), ("left", 0.0, slit), ("right", 0.0, slit)])
    ix0, iz0, ix1, iz1 = walls(p, R, H1, sides=sides)
    skirt(p, R, 0.75, "stonec", cuts)
    part_z(p, -1.75, iz0, iz1, H1 - 0.25, doors=[(0.6, dict(kind="arch", w=1.2, h=2.3, arch="flat", out=-1,
                                                             approach=1.3, inside=1.6))], t=0.4, role="wall")
    part_z(p, 1.75, iz0, iz1, H1 - 0.25, doors=[(0.6, dict(kind="arch", w=1.2, h=2.3, arch="flat", out=1,
                                                            approach=1.3, inside=1.6))], t=0.4, role="wall")
    st = stair(p, -5.45, 2.75, "-z", 1.0, y, y1, (ix0, iz0, -1.95, iz1), role="stonec")
    p.floor(ix0, iz0, ix1, iz1, y1, t=0.25, holes=[st["hole"]], role="roof", under_role="timber")
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx1, hz0 + 0.6), (hx1, hz1), y1, role="timber")
    km_vigas(p, R, y1 - 0.38, "z", skip=[(st["hole"][0], st["hole"][2])])
    # passage
    p.room("passage", -1.55, iz0, 1.55, iz1, y, y1 - 0.27, fixtures=1)
    # left guardroom: the stair, spear rack, bench
    p.rack(-3.2, iz0 + 0.3, 1.6, 2.0, n=2)
    with p.fitting("spears"):
        for k in range(6):
            p.tube("timber", (-3.85 + k * 0.26, y + 0.05, iz0 + 0.42), (-3.85 + k * 0.26, y + 2.3, iz0 + 0.3), 0.02, n=4)
            p.cyl("stonec", -3.85 + k * 0.26, y + 2.3, iz0 + 0.3, 0.035, 0.18, r_top=0.0, n=5, collide=False)
    p.bench(-3.2, iz1 - 0.35, 1.8, 0.45, 0.45)
    p.room("guard_left", ix0, iz0, -1.95, iz1, y, y1 - 0.27, fixtures=1)
    # right guardroom: furs, horn trumpet, water shell
    p.bed(4.6, iz0 + 1.1, ry=PI / 2, w=0.9, l=2.0)
    p.bed(4.6, iz1 - 1.1, ry=PI / 2, w=0.9, l=2.0)
    km_shell_tub(p, 2.7, iz0 + 0.7, r=0.45)
    with p.fitting("horn trumpet"):
        p.box("timber", (ix1 - 0.2, y + 1.6, 0.0), (0.1, 0.1, 1.0), collide=False)
        p.tube("horn", (ix1 - 0.3, y + 1.7, -0.45), (ix1 - 0.3, y + 1.85, 0.45), 0.06, n=6)
    p.room("guard_right", 1.95, iz0, ix1, iz1, y, y1 - 0.27, fixtures=1)
    # upper: the lookout hall with openings all round
    look = dict(kind="window", w=0.7, h=0.6, sill=1.0)
    sides2, _ = sides_from(p, R, [("front", -3.6, look), ("front", 0.0, look), ("front", 3.6, look), ("back", -3.6, look),
                                  ("back", 3.6, look), ("left", -1.6, look), ("left", 1.6, look), ("right", -1.6, look),
                                  ("right", 1.6, look)])
    walls(p, R, H2, sides=sides2, y0=y1, probe=False)
    y2 = y1 + H2
    p.roof_flat(R[0], R[1], R[2], R[3], y2, t=0.25, parapet=0.45, role="roof", parapet_role="wall", ceiling_role="timber")
    km_vigas(p, R, y2 - 0.12, "z")
    km_ribs(p, R, y2 + 0.7, ("front", "back", "left", "right"))
    p.rack(2.6, iz0 + 0.3, 2.0, 2.0, n=2, y=y1)
    p.bed(4.6, 1.4, ry=PI / 2, y=y1, w=0.9, l=1.9)
    km_hearth(p, 2.0, 1.2, r=0.5, y=y1)
    p.room("lookout_hall", ix0, iz0, ix1, iz1, y1, y2 - 0.02, fixtures=2)
    km_cowl(p, 2.0, 1.2, y2 + 0.25, s=0.9)
    # roof: signal fire basket, ladder up from the ground at the back
    with p.fitting("signal fire"):
        for k in range(3):
            a = k * 2 * PI / 3
            p.tube("timber", (-3.0 + 0.6 * math.sin(a), y2 + 0.27, 0.6 * math.cos(a)), (-3.0, y2 + 1.8, 0.0), 0.05, n=5)
        p.lathe("horn", [(0.25, 0.0), (0.42, 0.35), (0.38, 0.35), (0.0, 0.02)], -3.0, y2 + 1.6, 0.0, n=10)
        heap(p, "dung", -3.0, 0.0, 0.3, 4, y=y2 + 1.7, seed=6, flat=0.5)
    km_ladder(p, 5.2, -3.85, 0.0, y2 + 0.7 + 1.6, ry=0.0)
    # the gate: twin-tusk crest, skulls, hand-prints
    km_tusk_arch(p, 0.0, 4.15, 1.75, 4.2, along="x")
    km_skull(p, 0.0, y1 + 1.6, 3.7, s=1.3)
    for sx in (-1, 1):
        km_skull(p, sx * 6.5, y2 + 1.0, 3.5, s=0.9)
    km_hands(p, R, "front", -2.8, y + 1.3)
    # the trading shade by the gate: hide awning on poles, trade mats with ivory and hides
    p.awning(7.1, 0.0, 10.3, 3.2, 2.0, 2.5, role="hide", posts=True)
    for xx in (7.15, 10.25):
        p.box("timber", (xx, 1.25, 0.05), (0.08, 2.5, 0.08))
    p.box("fabric", (8.7, 0.006, 1.6), (2.6, 0.012, 2.4), collide=False)
    heap(p, "ivory", 8.1, 1.2, 0.4, 4, y=0.0, seed=13, flat=0.35)
    with p.fitting("hide bales"):
        p.box("hide", (9.4, 0.2, 1.0), (0.9, 0.4, 0.7), chamfer=True)
        p.box("hide", (9.4, 0.55, 1.0), (0.8, 0.3, 0.6), chamfer=True)
    return p


# ======================================================================================================================
# TUNGANG
# ======================================================================================================================
def tg_mass(p: Piece, rect, h, specs, seed=1):
    """The rock: hewn walls 1.2 m thick, a 1.0 m rock roof, an outcrop on top and a brow over the front."""
    sides, _ = sides_from(p, rect, specs)
    ix = walls(p, rect, h, sides=sides)
    ox0, oz0, ox1, oz1 = rect
    top = p.y0 + h
    p.roof_flat(ox0, oz0, ox1, oz1, top, t=1.0, parapet=0.0, role="roof", ceiling_role=None)
    rt = top + 1.0
    p.box("roof", ((ox0 + ox1) / 2, rt + 0.35, oz1 - 0.45), (ox1 - ox0 + 0.6, 0.9, 1.5), chamfer=True)
    import random
    rnd = random.Random(seed)
    W, D = ox1 - ox0, oz1 - oz0
    for k in range(7):
        sx, sz = rnd.uniform(2.2, 4.5), rnd.uniform(2.0, 4.0)
        hh = rnd.uniform(0.7, 1.8)
        cx = ox0 + 1.5 + rnd.random() * (W - 3.0)
        cz = oz0 + 1.5 + rnd.random() * (D - 4.0)
        p.box("roof", (cx, rt + hh / 2 - 0.15, cz), (sx, hh, sz), ry=rnd.uniform(-0.6, 0.6), chamfer=True, collide=False)
    return ix + (top, rt)


def tg_door(p: Piece, rect, side, pos, w, h, lamp="lamb", plaster=False):
    """The Tungang door dress on the outer face: riveted plate jambs and lintel, a blank rose stencil plate, click-ribs,
    the code lamp on its bracket (an exterior fixture)."""
    at, ry = face(rect, side, pos)
    y = p.y0
    if plaster:
        for s in (-1, 1):
            p.box("wall_in", at(s * (w / 2 + 0.35), y + (h + 0.9) / 2, 0.012), (0.7, h + 0.9, 0.025), ry=ry, collide=False)
        p.box("wall_in", at(0, y + h + 0.45, 0.012), (w, 0.9, 0.025), ry=ry, collide=False)
    for s in (-1, 1):
        p.box("plate", at(s * (w / 2 + 0.2), y + (h + 0.2) / 2, 0.035), (0.2, h + 0.2, 0.07), ry=ry, collide=False)
        for k in range(5):
            p.box("metal", at(s * (w / 2 + 0.2), y + 0.25 + k * (h - 0.2) / 4, 0.075), (0.05, 0.05, 0.02), ry=ry, collide=False)
    p.box("plate", at(0, y + h + 0.2, 0.035), (w + 0.6, 0.2, 0.07), ry=ry, collide=False)
    p.box("rose", at(0, y + h + 0.55, 0.02), (0.56, 0.3, 0.04), ry=ry, collide=False)
    for k in range(5):
        p.box("metal", at(w / 2 + 0.2, y + 1.0 + k * 0.1, 0.08), (0.16, 0.025, 0.025), ry=ry, collide=False)
    p.tube("metal", at(w / 2 + 0.55, y + h + 0.45, 0.0), at(w / 2 + 0.55, y + h + 0.45, 0.35), 0.02, n=5)
    p.box("metal", at(w / 2 + 0.55, y + h + 0.42, 0.38), (0.18, 0.06, 0.18), ry=ry, collide=False)
    p.box(lamp, at(w / 2 + 0.55, y + h + 0.3, 0.38), (0.13, 0.18, 0.13), ry=ry, collide=False)
    p.fixture(at(w / 2 + 0.55, y + h + 0.25, 0.5), kind="lamp", floor_y=0.0, ceil_y=y + h + 0.6, rng=5.0, amp=0.7,
              interior=False, has_mesh=True)          # its lantern is drawn above


def tg_band(p: Piece, a, b, y, role="band", red="plater", inset=0.02):
    """The livery band on an inner wall face from a to b (x, z on the face), cream over red, waist high."""
    L = math.hypot(b[0] - a[0], b[1] - a[1])
    ry = K._yaw_of((b[0] - a[0]) / L, (b[1] - a[1]) / L)
    c = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    p.box(red, (c[0], y + 0.45, c[1]), (L, 0.9, 0.02), ry=ry, collide=False)
    p.box(role, (c[0], y + 1.0, c[1]), (L, 0.2, 0.024), ry=ry, collide=False)


def tg_tank(p: Piece, x, z, r=0.5, h=1.2, y=None, role="rust", liquid="nearth"):
    """A riveted scrap-steel tank (no clay among the Tungang): plate shell with rivet bands, its charge on top."""
    y = p.y0 if y is None else y
    with p.fitting("tank"):
        p.lathe(role, [(r, 0.0), (r, h), (r - 0.04, h), (r - 0.04, 0.05), (0.0, 0.05)], x, y, z, n=12)
        for hh in (0.08, h * 0.5, h - 0.06):
            p.lathe("metal", [(r + 0.015, hh - 0.03), (r + 0.015, hh + 0.03)], x, y, z, n=12)
        if liquid:
            p.cyl(liquid, x, y + h - 0.12, z, r - 0.05, 0.03, n=12, collide=False)
        p._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)


def tg_nitre_works() -> Piece:
    io = io_rec("tungang", "industrial workers", ["nitre_earth", "wood_ash", "water", "fuel"], ["saltpeter"],
                "leaching_tank",
                ruling="core/region/CONTINENTAL-SCOPE.md ruling #42 (hypogene nitre cave, layer subterranean) and #72 "
                       "(gunpowder 3 saltpeter : 1 sulphur : 1 charcoal); core/region/WEST-RIFT-SCOPE.md site "
                       "s4i2tk5zvf 'Tungang saltpeter works' (492,1255; outpost of 150, buys food)",
                process=["earth_gallery", "leaching_tanks", "liquor_gutter", "cistern", "boiling_pan",
                         "crystallising_troughs", "drying_racks", "store_door"])
    p = new("tg-nitre-works", "tungang", "workshop", "Saltpeter works", "nitre_works", TG_SRC + "; tg-nitre-works", io)
    R = (-9.0, -7.0, 9.0, 7.0)
    p.ground_slab(-9.0, -7.0, 9.0, 7.0, h=0.1, role="plinth", top_role="floor")
    y = p.y0
    H = 4.6
    d1 = dict(kind="door", w=1.4, h=2.3, style="iron")
    ix0, iz0, ix1, iz1, top, rt = tg_mass(p, R, H, [("front", 0.0, d1), ("front", 5.6, dict(d1, w=1.6)),
                                                    ("left", 0.0, dict(kind="gate", w=1.9, h=2.4, style="iron"))], seed=4)
    tg_door(p, R, "front", 0.0, 1.4, 2.3)
    tg_door(p, R, "front", 5.6, 1.6, 2.3)
    tg_door(p, R, "left", 0.0, 1.9, 2.4)
    arch = dict(kind="arch", w=1.8, h=2.4, arch="flat", approach=1.6, inside=1.6)
    part_z(p, -3.0, iz0, iz1, H, doors=[(-1.5, arch)], t=0.5, role="wall_in")
    part_z(p, 3.6, iz0, iz1, H, doors=[(-1.5, arch)], t=0.5, role="wall_in")
    # earth gallery: the adit into the nitre cave, scraped earth heaps, tubs, the ore cart
    with p.fitting("adit"):
        p.box("liquid", (-5.4, y + 1.2, iz0 + 0.012), (1.8, 2.4, 0.02), collide=False)
        for s in (-1, 1):
            p.box("plate", (-5.4 + s * 1.0, y + 1.25, iz0 + 0.05), (0.2, 2.5, 0.1), collide=False)
        p.box("plate", (-5.4, y + 2.55, iz0 + 0.05), (2.2, 0.2, 0.1), collide=False)
    heap(p, "nearth", -7.0, -3.9, 0.9, 10, seed=41, flat=0.5)
    heap(p, "nearth", -3.9, -4.0, 0.7, 8, seed=42, flat=0.5)
    for k in range(3):
        tg_tank(p, -7.2 + k * 0.9, 3.6, r=0.35, h=0.55, role="scrap", liquid="nearth")
    with p.fitting("ore cart"):
        p.box("rust", (-4.2, y + 0.65, 2.6), (1.0, 0.6, 1.5))
        p.box("nearth", (-4.2, y + 0.96, 2.6), (0.9, 0.04, 1.4), collide=False)
        for s in (-1, 1):
            for zz in (2.1, 3.1):
                p.mb.add_cylinder("metal", 0.2, 0.2, 0.08, n_seg=10, center=(-4.2 + s * 0.55, y + 0.2, zz), rot=rot_z(PI / 2))
        p._collide_box((-4.2, y + 0.5, 2.6), (1.2, 1.0, 1.5), None)
    p.rack(-7.6, 0.0 + 2.0, 1.6, 2.0, ry=PI / 2, n=2)
    p.room("earth_gallery", ix0, iz0, -3.25, iz1, y, top - 0.05, fixtures=2)
    # leaching hall: four tanks on a stand -> gutter -> rock cistern; ash sacks, water butt
    with p.fitting("tank stand"):
        p.box("plate", (-0.3, y + 0.3, -4.7), (5.0, 0.6, 1.4))
    for k in range(4):
        tg_tank(p, -2.0 + k * 1.15, -4.7, r=0.5, h=1.15, y=y + 0.6, liquid="nearth")
        p.tube("metal", (-2.0 + k * 1.15, y + 0.7, -4.2), (-2.0 + k * 1.15, y + 0.4, -3.85), 0.03, n=5)
    with p.fitting("gutter"):
        p.box("plate", (-0.3, y + 0.15, -3.75), (5.0, 0.3, 0.3))
        p.box("liquid", (-0.3, y + 0.29, -3.75), (4.9, 0.02, 0.2), collide=False)
    p.pit(2.4, -2.5, 1.4, 1.2, 0.6, role="wall")
    p.sacks(-2.4, 1.4, 6)
    p.barrel(2.6, 3.8, r=0.4, h=1.0)
    with p.fitting("rota board"):
        p.box("plate", (-2.72, y + 1.6, 3.0), (0.04, 1.0, 1.4), collide=False)
        for k in range(12):
            p.box("rose" if k % 3 else "lamb", (-2.69, y + 1.25 + (k // 4) * 0.3, 2.5 + (k % 4) * 0.3), (0.03, 0.08, 0.08),
                  collide=False)
    p.room("leaching_hall", -2.75, iz0, 3.35, iz1, y, top - 0.05, fixtures=2)
    # boiling room: pan over the firebox, hood and flue through the rock, troughs, drying racks, kegs and sacks
    with p.fitting("boiling pan"):
        p.box("wall", (6.0, y + 0.45, -4.6), (2.2, 0.9, 1.6))
        p.box("liquid", (6.0, y + 0.35, -3.79), (0.6, 0.4, 0.02), collide=False)
        p.lathe("rust", [(0.0, 0.0), (0.85, 0.0), (0.95, 0.3), (0.9, 0.3), (0.8, 0.05), (0.0, 0.05)], 6.0, y + 0.9, -4.6, n=14)
        p.cyl("nitre", 6.0, y + 1.1, -4.6, 0.85, 0.02, n=14, collide=False)
        p.box("plate", (6.0, y + 2.6, -4.7), (2.4, 0.5, 1.8), collide=False)
        p.box("plate", (6.0, (y + 2.85 + rt + 1.4) / 2, -5.0), (0.6, rt + 1.4 - y - 2.85, 0.6), collide=False)
        p.box("metal", (6.0, rt + 1.45, -5.0), (0.9, 0.1, 0.9), collide=False)
    p.fixture((6.0, y + 0.6, -3.5), kind="hearth", floor_y=y, ceil_y=top, rng=6.0, amp=0.9)
    for k in range(2):
        with p.fitting("crystallising trough"):
            p.box("rust", (4.9 + k * 1.6, y + 0.35, -1.8), (1.2, 0.7, 0.6))
            p.box("nitre", (4.9 + k * 1.6, y + 0.71, -1.8), (1.1, 0.02, 0.5), collide=False)
    p.rack(7.3, 0.6, 2.2, 2.0, ry=PI / 2, hangs="nitre", n=3)
    for k in range(3):
        p.barrel(7.2, 2.8 + k * 0.85, r=0.36, h=0.85)
    p.sacks(4.2, 4.2, 4)
    p.desk(4.6, 1.8, 1.2, 0.6)
    p.room("boiling_room", 3.85, iz0, ix1, iz1, y, top - 0.05, fixtures=2)
    tg_band(p, (-2.7, iz0 + 0.02), (3.3, iz0 + 0.02), y)
    return p


def tg_carboy(p: Piece, x, z, y, s=1.0):
    p.lathe("glaze", [(0.0, 0.0), (0.2 * s, 0.0), (0.26 * s, 0.2 * s), (0.24 * s, 0.48 * s), (0.1 * s, 0.6 * s),
                      (0.07 * s, 0.72 * s), (0.0, 0.72 * s)], x, y, z, n=12)


def tg_rare_earth_leach() -> Piece:
    io = io_rec("tungang", "industrial workers", ["rare_earth_ore", "sulphur", "acid", "alkali", "water", "fuel"],
                ["refined_rare_earths"], "leaching_carboy",
                ruling="core/region/CONTINENTAL-SCOPE.md (rare-earth ore + sulphur/acid + alkali in stoneware leaching "
                       "carboys; Tungang source TU1 Loj Tuu / TU2 Loj Fower); kits/tungang PLAN.md tg_refinery, the "
                       "Fixers' rare-earth batch room (generator magnets)",
                process=["ore_bins", "roller_crusher", "sieve", "carboys", "fume_fan", "settling_tanks",
                         "precipitation_tubs", "filter_press", "drying_oven", "balance", "batch_chest"])
    p = new("tg-rare-earth-leach", "tungang", "workshop", "Rare-earth batch room", "rare_earth_leach",
            TG_SRC + "; tg-rare-earth-leach", io, wealth=0.7)
    R = (-7.5, -6.5, 7.5, 6.5)
    p.ground_slab(-7.5, -6.5, 7.5, 6.5, h=0.1, role="plinth", top_role="floor")
    y = p.y0
    H = 4.2
    d1 = dict(kind="door", w=1.3, h=2.3, style="iron")
    ix0, iz0, ix1, iz1, top, rt = tg_mass(p, R, H, [("front", -3.6, d1), ("front", 3.6, d1)], seed=7)
    tg_door(p, R, "front", -3.6, 1.3, 2.3)
    tg_door(p, R, "front", 3.6, 1.3, 2.3)
    zp = -0.6
    part_x(p, zp, ix0, ix1, H, doors=[(-3.6, dict(kind="door", w=1.2, h=2.3, style="iron", approach=1.8, inside=1.8)),
                                       (3.6, dict(kind="door", w=1.2, h=2.3, style="iron", out=-1, approach=1.8, inside=1.6))],
           t=0.5, role="wall_in")
    part_z(p, 0.0, zp + 0.25, iz1, H, t=0.5, role="wall_in")
    # ore room: bins, roller crusher, sieve table, ore tubs
    for zz in (1.2, 2.9):
        with p.fitting("ore bin"):
            p.box("plate", (ix0 + 0.6, y + 0.45, zz), (1.0, 0.9, 1.4))
            heap(p, "ore", ix0 + 0.6, zz, 0.45, 6, y=y + 0.8, seed=int(zz * 10))
    with p.fitting("roller crusher"):
        for s in (-1, 1):
            p.box("rust", (-1.4 + s * 0.6, y + 0.7, 1.4), (0.12, 1.4, 0.9))
        for dz in (-0.17, 0.17):
            p.mb.add_cylinder("metal", 0.17, 0.17, 1.1, n_seg=12, center=(-1.4, y + 0.95, 1.4 + dz), rot=rot_z(PI / 2))
        p.box("plate", (-1.4, y + 1.45, 1.4), (1.0, 0.3, 0.8), collide=False)
        crank_wheel(p, "metal", (-0.7, y + 0.95, 1.4), 0.45, axis="x")
        p.box("rust", (-1.4, y + 0.25, 1.4), (1.0, 0.5, 0.8))
        p._collide_box((-1.4, y + 0.8, 1.4), (1.4, 1.6, 1.0), None)
    with p.fitting("sieve table"):
        p.table(-1.6, 3.6, 1.6, 0.9, 0.85)
        p.box("metal", (-1.6, y + 0.9, 3.6), (1.2, 0.03, 0.7), collide=False)
        heap(p, "ore", -1.9, 3.5, 0.25, 4, y=y + 0.88, seed=3, flat=0.4)
    p.room("ore_room", ix0, zp + 0.25, -0.25, iz1, y, top - 0.05, fixtures=1)
    # leach cell: sulphur bins, carboys on their rack under the fume fan, settling tanks
    with p.fitting("carboy rack"):
        p.box("plate", (-2.0, y + 0.3, iz0 + 0.55), (5.2, 0.6, 0.9))
        for k in range(7):
            tg_carboy(p, -4.3 + k * 0.76, iz0 + 0.55, y + 0.6, s=1.0)
            p.tube("glaze", (-4.3 + k * 0.76, y + 1.3, iz0 + 0.55), (-4.3 + k * 0.76, y + 1.6, iz0 + 0.9), 0.025, n=4)
        p.tube("metal", (-4.5, y + 1.6, iz0 + 0.9), (0.4, y + 1.6, iz0 + 0.9), 0.04, n=6)
    with p.fitting("sulphur bins"):
        for k in range(2):
            p.box("plate", (ix0 + 0.5, y + 0.4, -2.6 - k * 1.0), (0.8, 0.8, 0.8))
            p.box("sulphur", (ix0 + 0.5, y + 0.81, -2.6 - k * 1.0), (0.7, 0.02, 0.7), collide=False)
    with p.fitting("fume fan"):
        cx, cy = 4.6, y + 2.9
        crank_wheel(p, "plate", (cx, cy, iz0 + 0.12), 0.85, axis="z", tr=0.08, n=20)
        p.box("liquid", (cx, cy, iz0 + 0.02), (1.6, 1.6, 0.02), collide=False)
        p.cyl("metal", cx, cy - 0.12, iz0 + 0.2, 0.12, 0.24, n=8, collide=False)
        for k in range(6):
            a = k * PI / 3
            p.box("rust", (cx + 0.42 * math.cos(a), cy + 0.42 * math.sin(a), iz0 + 0.18), (0.62, 0.2, 0.03),
                  rot=rot_z(a) @ rot_x(0.35), collide=False)
    for xx in (2.6, 4.6):
        with p.fitting("settling tank"):
            p.box("rust", (xx, y + 0.4, -4.3), (1.4, 0.8, 1.0))
            p.box("liquid", (xx, y + 0.78, -4.3), (1.3, 0.02, 0.9), collide=False)
    p.room("leach_cell", ix0, iz0, ix1, zp - 0.25, y, top - 0.05, fixtures=2)
    # finishing room: precipitation tubs, filter press, drying oven with its flue, the Fixers' bench and chest
    for zz in (0.9, 2.1):
        tg_tank(p, 1.2, zz, r=0.45, h=0.9, role="scrap", liquid="nitre")
    with p.fitting("filter press"):
        for s in (-1, 1):
            p.box("rust", (5.3, y + 0.6, 0.7 + s * 0.9), (0.5, 1.2, 0.12))
        for k in range(9):
            p.box("plate" if k % 2 else "felt", (5.3, y + 0.75, 0.0 + k * 0.17), (0.7, 0.7, 0.06), collide=False)
        p.tube("metal", (5.3, y + 0.75, -0.3), (5.3, y + 0.75, 1.65), 0.04, n=6)
        crank_wheel(p, "metal", (5.3, y + 0.75, 1.7), 0.28, axis="z")
        p._collide_box((5.3, y + 0.6, 0.7), (0.8, 1.2, 1.9), None)
    with p.fitting("drying oven"):
        p.box("wall", (5.4, y + 0.7, 3.0), (1.4, 1.4, 1.2))
        p.box("plate", (5.4, y + 0.6, 2.39), (0.6, 0.4, 0.02), collide=False)
        p.box("plate", (5.4, (y + 1.4 + rt + 1.2) / 2, 2.8), (0.4, rt + 1.2 - y - 1.4, 0.4), collide=False)
        p.box("metal", (5.4, rt + 1.25, 2.8), (0.7, 0.1, 0.7), collide=False)
    p.fixture((5.4, y + 0.6, 2.0), kind="hearth", floor_y=y, ceil_y=top, rng=5.0, amp=0.6)
    with p.fitting("fixers bench"):
        p.table(1.5, 4.3, 1.8, 0.8, 0.85)
        p.box("bronze", (1.2, y + 0.9, 4.3), (0.5, 0.04, 0.04), collide=False)
        for s in (-1, 1):
            p.cyl("bronze", 1.2 + s * 0.24, y + 0.82, 4.3, 0.08, 0.02, n=10, collide=False)
        for k in range(4):
            p.cyl("metal", 1.9 + k * 0.12, y + 0.88, 4.2, 0.04, 0.08, n=8, collide=False)
    p.strongbox(ix1 - 0.6, iz1 - 0.6, s=0.7)
    p.shelves(ix1 - 0.25, 1.9, 1.2, 0.35, 1.8, ry=-PI / 2, goods="jars", n=4)
    p.room("finishing_room", 0.25, zp + 0.25, ix1, iz1, y, top - 0.05, fixtures=1)
    tg_band(p, (-6.2, zp + 0.27), (-0.3, zp + 0.27), y)
    return p


def tg_bookman_hall() -> Piece:
    io = io_rec("tungang", "teachers and scholars", ["paper", "enamel_plates", "ink", "wax"],
                ["minutes", "readings_of_the_Book", "union_records"], "book_lectern",
                ruling="kits/tungang PLAN.md (the Book is law, not scripture; Bookmen read it; the minute chest back to "
                       "the Great Strike; minutes on enamel when paper runs short)")
    p = new("tg-bookman-hall", "tungang", "archive", "Bookmen's hall", "bookman_hall", TG_SRC + "; tg-bookman-hall", io,
            wealth=0.7)
    R = (-7.0, -8.0, 7.0, 8.0)
    p.ground_slab(-7.0, -8.0, 7.0, 8.0, h=0.1, role="plinth", top_role="floor")
    y = p.y0
    H = 5.0
    ix0, iz0, ix1, iz1, top, rt = tg_mass(p, R, H, [("front", 0.0, dict(kind="door", w=1.6, h=2.4, style="iron"))], seed=9)
    tg_door(p, R, "front", 0.0, 1.6, 2.4, lamp="lgreen", plaster=True)
    part_x(p, 3.6, ix0, ix1, H, doors=[(0.0, dict(kind="arch", w=2.2, h=2.5, arch="flat", approach=1.4, inside=1.8))],
           t=0.4, role="wall_in")
    dd = dict(kind="door", w=1.2, h=2.3, style="iron", approach=1.6, inside=1.4)
    part_x(p, -3.4, ix0, ix1, H, doors=[(-3.2, dd), (3.2, dd)], t=0.4, role="wall_in")
    part_z(p, 0.0, iz0, -3.6, H, t=0.4, role="wall_in")
    # foyer: benches, coat pegs, the enamel sign
    for sx in (-1, 1):
        p.bench(sx * 4.4, 5.6, 2.0, 0.45, 0.45, ry=sx * PI / 2)
    with p.fitting("pegs"):
        p.box("plate", (-3.0, y + 1.7, 3.83), (2.2, 0.12, 0.04), collide=False)
        for k in range(6):
            p.tube("metal", (-3.9 + k * 0.36, y + 1.7, 3.85), (-3.9 + k * 0.36, y + 1.78, 4.0), 0.015, n=4)
    p.box("enamel", (3.0, y + 2.0, 3.83), (1.2, 0.8, 0.03), collide=False)
    p.room("foyer", ix0, 3.8, ix1, iz1, y, top - 0.05, fixtures=1)
    # hall: the Book on its lectern on the dais, the count wall, benches, enamel minutes, banners, sconces
    p.dais(0.0, -2.35, 3.2, 1.2, h=0.4, role="plate", step_role="plate")
    with p.fitting("lectern"):
        yd = y + 0.4
        p.box("rust", (0.0, yd + 0.55, -2.4), (0.3, 1.1, 0.3))
        p.box("plank", (0.0, yd + 1.15, -2.35), (0.8, 0.06, 0.55), rot=rot_x(0.3))
        p.box("hide", (0.0, yd + 1.24, -2.33), (0.6, 0.12, 0.42), rot=rot_x(0.3), collide=False)
        p.box("bannerr", (0.0, yd + 1.22, -2.1), (0.04, 0.02, 0.25), collide=False)
    with p.fitting("count wall"):
        zc = -3.4 + 0.2 + 0.015
        p.box("wall_in", (0.0, y + 2.6, zc), (4.4, 4.0, 0.03), collide=False)
        for k in range(5):
            p.box("plate", (-2.2 + k * 1.1, y + 2.6, zc + 0.02), (0.02, 4.0, 0.01), collide=False)
            p.box("plate", (0.0, y + 0.6 + k * 1.0, zc + 0.02), (4.4, 0.02, 0.01), collide=False)
    for row in range(3):
        zz = 0.3 + row * 1.0
        for sx in (-1, 1):
            p.bench(sx * 3.1, zz, 3.6, 0.42, 0.45, back=True)
    with p.fitting("enamel minutes"):
        for r_ in range(3):
            for c in range(6):
                p.box("enamel", (ix1 - 0.02, y + 1.5 + r_ * 0.55, -2.5 + c * 0.95), (0.03, 0.42, 0.75), collide=False)
    with p.fitting("banners"):
        for k in range(3):
            p.box("bannerr" if k % 2 == 0 else "bannerg", (ix0 + 0.03, y + 2.6, -2.2 + k * 2.0), (0.02, 2.4, 1.0),
                  collide=False)
            p.tube("metal", (ix0 + 0.06, y + 3.85, -2.75 + k * 2.0), (ix0 + 0.06, y + 3.85, -1.65 + k * 2.0), 0.02, n=4)
    for (xx, zz) in ((ix0 + 0.1, 0.5), (ix1 - 0.1, 0.5), (ix0 + 0.1, 2.6), (ix1 - 0.1, 2.6)):
        p.box("metal", (xx, y + 3.2, zz), (0.12, 0.06, 0.2), collide=False)
        p.cyl("wax", xx, y + 3.23, zz, 0.04, 0.2, n=6, collide=False)
    p.room("hall", ix0, -3.2, ix1, 3.4, y, top - 0.05, fixtures=3)
    # vault: the Great Strike chest on its plinth, minute chests, plate shelves of minute books
    with p.fitting("great strike chest"):
        p.box("plate", (-4.2, y + 0.2, -5.8), (1.4, 0.4, 1.0))
        p.strongbox(-4.2, -5.8, y=y + 0.4, s=0.95)
    for k in range(3):
        p.strongbox(-0.75, -4.3 - k * 0.75, ry=PI / 2, s=0.6)
    p.shelves(-1.2, iz0 + 0.25, 1.6, 0.4, 2.2, goods="ledgers")
    p.shelves(-4.8, iz0 + 0.25, 1.6, 0.4, 2.2, goods="ledgers")
    p.room("vault", ix0, iz0, -0.2, -3.6, y, top - 0.05, fixtures=1)
    # copy room: Bookmen's desks, the stencil bench, enamel plate rack, paper bales, ink
    p.desk(1.8, -5.6, 1.4, 0.7, ry=PI)
    p.desk(4.6, -5.6, 1.4, 0.7, ry=PI)
    with p.fitting("stencil bench"):
        p.table(5.0, -4.0, 1.4, 0.8, 0.9, ry=PI / 2)
        for k in range(3):
            p.box("plate", (5.0, y + 0.92 + k * 0.012, -4.2 + k * 0.15), (0.5, 0.01, 0.4), collide=False)
    p.rack(1.0, -4.1, 1.4, 1.8, ry=PI / 2, hangs="enamel", n=2)
    p.crates(1.0, -6.3, 2, s=0.5)
    p.barrel(ix1 - 0.4, -6.3, r=0.3, h=0.8)
    p.room("copy_room", 0.2, iz0, ix1, -3.6, y, top - 0.05, fixtures=1)
    tg_band(p, (ix0 + 0.02, -3.0), (ix0 + 0.02, 3.2), y, red="plateg")
    return p


# ======================================================================================================================
# DASRI / JABAL
# ======================================================================================================================
def jb_storey(p: Piece, rect, h, specs, y0=None, role="wall", probe=True, socle=True, band=True, lunettes=True):
    """One Jabal storey: walls with the openings, the basalt socle (ground), the white juss band under its top (on
    every side whose opening heads clear it), stained qamariya lunettes in the round window heads. Returns
    (inner rect, top)."""
    sides, cuts = sides_from(p, rect, specs)
    ix = walls(p, rect, h, sides=sides, y0=y0, role=role, probe=probe)
    base = p.y0 if y0 is None else y0
    top = base + h
    t = p.style.wall_t
    if y0 is None and socle:
        skirt(p, rect, 0.55, "basalt", cuts)
    if band:
        by = top - 0.36
        ok = [sd for sd in ("front", "back", "left", "right")
              if all(opening_top(p, kw, base, top)[3] <= by - 0.02 for s_, _, kw in specs if s_ == sd)]
        p.band(*rect, by, 0.3, role="trim", proj=0.03, sides=ok)
    if lunettes:
        for side, pos, kw in specs:
            if kw.get("kind") != "window":
                continue
            yt, rise, w, _ = opening_top(p, kw, base, top)
            if rise <= 0:
                continue
            at, ry = face(rect, side, pos)
            pts = [((w / 2 - 0.01) * math.cos(PI * i / 8), (rise - 0.01) * math.sin(PI * i / 8)) for i in range(9)]
            o = at(0.0, yt, -t / 2 - 0.02)
            T = at(1.0, yt, -t / 2 - 0.02)
            p.prism("lunette", pts, o, (T[0] - o[0], 0.0, T[2] - o[2]), (0, 1, 0), 0.04)
            p.box("timber", at(0.0, yt - 0.025, -t / 2), (w, 0.05, 0.08), ry=ry, collide=False)
    return ix, top


def jb_roof(p: Piece, rect, top, holes=(), kerb_role="brick", shurfat=True, spouts=True):
    """The qadad roof slab over the walls (holes for stair wells) and the Jabal parapet: a 0.42 m kerb, a pierced
    screen, a juss coping, horned shurfat at the corners and every ~4.4 m on wide fronts, cedar mizab spouts."""
    ox0, oz0, ox1, oz1 = rect
    ys = top + 0.25
    p.floor(ox0, oz0, ox1, oz1, ys, t=0.25, holes=holes, role="roof", under_role="wall_in")
    pt = 0.26
    W, D = ox1 - ox0, oz1 - oz0
    runs = [((ox0 + ox1) / 2, oz1 - pt / 2, W, "x"), ((ox0 + ox1) / 2, oz0 + pt / 2, W, "x"),
            (ox0 + pt / 2, (oz0 + oz1) / 2, D - 2 * pt, "z"), (ox1 - pt / 2, (oz0 + oz1) / 2, D - 2 * pt, "z")]
    for cx, cz, L, ax in runs:
        size = (L, 0.42, pt) if ax == "x" else (pt, 0.42, L)
        p.box(kerb_role, (cx, ys + 0.21, cz), size)
        n = int(L / 0.26)
        for k in range(n):
            u = -L / 2 + (k + 0.5) * L / n
            c = (cx + u, ys + 0.56, cz) if ax == "x" else (cx, ys + 0.56, cz + u)
            p.box(kerb_role, c, (0.09, 0.28, 0.16) if ax == "x" else (0.16, 0.28, 0.09), collide=False)
    p.box("trim", ((ox0 + ox1) / 2, ys + 0.75, oz1 - pt / 2), (W + 0.06, 0.1, pt + 0.06), collide=False)
    p.box("trim", ((ox0 + ox1) / 2, ys + 0.75, oz0 + pt / 2), (W + 0.06, 0.1, pt + 0.06), collide=False)
    p.box("trim", (ox0 + pt / 2, ys + 0.75, (oz0 + oz1) / 2), (pt + 0.06, 0.1, D - 2 * pt - 0.06), collide=False)
    p.box("trim", (ox1 - pt / 2, ys + 0.75, (oz0 + oz1) / 2), (pt + 0.06, 0.1, D - 2 * pt - 0.06), collide=False)
    if shurfat:
        pts = [(ox0 + 0.18, oz0 + 0.18), (ox1 - 0.18, oz0 + 0.18), (ox0 + 0.18, oz1 - 0.18), (ox1 - 0.18, oz1 - 0.18)]
        if W >= 8.2:
            n = int(W / 4.4)
            for k in range(1, n + 1):
                x = ox0 + W * k / (n + 1)
                pts += [(x, oz1 - 0.13), (x, oz0 + 0.13)]
        for (x, z) in pts:
            yb = ys + 0.8
            p.box("qadad", (x, yb + 0.15, z), (0.46, 0.3, 0.32), collide=False)
            p.box("qadad", (x, yb + 0.41, z), (0.28, 0.22, 0.26), collide=False)
            for s in (-1, 1):
                p.mb.add_cylinder("qadad", 0.05, 0.008, 0.34, n_seg=6, center=(x + s * 0.12, yb + 0.66, z),
                                  rot=rot_z(-s * 0.35))
    if spouts:
        for x in (ox0 + W * 0.3, ox0 + W * 0.7):
            p.box("timber", (x, ys + 0.1, oz0 - 0.3), (0.16, 0.12, 0.6), collide=False)
    return ys


def jb_floor(p: Piece, inner, y1, holes=()):
    ix0, iz0, ix1, iz1 = inner
    p.floor(ix0, iz0, ix1, iz1, y1, t=0.22, holes=holes, role="floor", under_role="ceil")


def jb_alfiz(p: Piece, rect, side, pos, kw, top, role="ablaq"):
    """The ablaq alfiz frame round a door or shop arch: piers either side and, where the wall above the archivolt
    leaves room under the juss band, a band over the arch head."""
    at, ry = face(rect, side, pos)
    y0 = p.y0
    yt, rise, w, head = opening_top(p, kw, y0, top)
    cap = top - 0.36 - 0.03
    for s in (-1, 1):
        p.box(role, at(s * (w / 2 + 0.32), (y0 + cap) / 2, 0.025), (0.3, cap - y0, 0.06), ry=ry, collide=False)
    if cap - (head + 0.02) >= 0.1:
        p.box(role, at(0.0, (head + 0.02 + cap) / 2, 0.025), (w + 0.34, cap - head - 0.02, 0.06), ry=ry, collide=False)


def jb_mashrabiya(p: Piece, rect, side, pos, y_bot, w=1.25, h=1.55, dep=0.42):
    """A cedar mashrabiya box on corbels over a window: floor board, hood, slatted sides and front lattice."""
    at, ry = face(rect, side, pos)
    with p.fitting("mashrabiya"):
        p.box("timber", at(0.0, y_bot - 0.04, dep / 2), (w + 0.1, 0.08, dep + 0.04), ry=ry, collide=False)
        p.box("timber", at(0.0, y_bot + h + 0.05, dep / 2 + 0.02), (w + 0.2, 0.1, dep + 0.12), ry=ry, collide=False)
        for k in range(2):
            p.box("timber", at(0.0, y_bot - 0.2 - k * 0.14, 0.1 + k * 0.05), (w * (0.8 - 0.2 * k), 0.14, 0.2), ry=ry,
                  collide=False)
        nv = int(w / 0.09)
        for k in range(nv + 1):
            p.box("timber", at(-w / 2 + w * k / nv, y_bot + h / 2, dep), (0.025, h, 0.025), ry=ry, collide=False)
        for k in range(1, int(h / 0.12)):
            p.box("timber", at(0.0, y_bot + k * 0.12, dep + 0.003), (w, 0.02, 0.02), ry=ry, collide=False)
        for s in (-1, 1):
            for k in range(4):
                p.box("timber", at(s * w / 2, y_bot + h / 2, 0.06 + k * 0.11), (0.02, h, 0.03), ry=ry, collide=False)


def jb_awning(p: Piece, rect, side, pos, w, y, dep=1.3):
    at, ry = face(rect, side, pos)
    a, b = at(-w / 2, y, 0.02), at(w / 2, y, 0.02)
    c, d = at(w / 2, y - 0.45, dep), at(-w / 2, y - 0.45, dep)
    p.quad("awning", [a, b, c, d])
    for u in (-w / 2, w / 2):
        p.tube("timber", at(u, y - 0.45, dep), at(u, y - 0.1, 0.03), 0.025, n=4)


def jb_jar(p: Piece, x, z, y=None, s=1.0, role="pot"):
    y = p.y0 if y is None else y
    prof = [(0.0, 0.0), (0.12 * s, 0.0), (0.27 * s, 0.22 * s), (0.28 * s, 0.45 * s), (0.18 * s, 0.68 * s),
            (0.1 * s, 0.75 * s), (0.12 * s, 0.82 * s), (0.0, 0.82 * s)]
    p.lathe(role, prof, x, y, z, n=12)


def jb_jars(p: Piece, x, z, n=3, along="x", y=None, s=1.0, role="pot", step=0.62):
    with p.fitting("jars"):
        for i in range(n):
            jb_jar(p, x + (i * step * s if along == "x" else 0.0), z + (i * step * s if along == "z" else 0.0), y=y,
                   s=s * (1.0 if i % 2 == 0 else 0.86), role=role)
        L = (n - 1) * step * s
        cx, cz = (x + L / 2, z) if along == "x" else (x, z + L / 2)
        sx, sz = (abs(L) + 0.6 * s, 0.6 * s) if along == "x" else (0.6 * s, abs(L) + 0.6 * s)
        p._collide_box((cx, (p.y0 if y is None else y) + 0.4 * s, cz), (sx, 0.8 * s, sz), None)


def jb_brazier(p: Piece, x, z, y=None, pot=True):
    y = p.y0 if y is None else y
    with p.fitting("brazier"):
        p.lathe("bronze", [(0.0, 0.0), (0.18, 0.0), (0.1, 0.25), (0.3, 0.42), (0.28, 0.48), (0.0, 0.46)], x, y, z, n=12)
        p.cyl("ash", x, y + 0.44, z, 0.24, 0.03, n=10, collide=False)
        if pot:
            p.lathe("copper", [(0.0, 0.0), (0.15, 0.02), (0.18, 0.14), (0.1, 0.28), (0.12, 0.33), (0.0, 0.33)],
                    x, y + 0.48, z, n=10)
    p.fixture((x, y + 0.7, z), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=4.5, amp=0.6)


def jb_palm(p: Piece, x, z, h=6.5, lean=(0.3, 0.1), fronds=11, seed=1, dates=True):
    """A date palm: tapering trunk, a drooping crown of fronds and date clusters."""
    import random
    rnd = random.Random(seed)
    n = 5
    pts = []
    for i in range(n + 1):
        f = i / n
        pts.append((x + lean[0] * f * f * h * 0.15, f * h, z + lean[1] * f * f * h * 0.15))
    for i, (a, b) in enumerate(zip(pts[:-1], pts[1:])):
        p.tube("palm", a, b, 0.24 - 0.025 * i, n=8)
    tx, ty, tz = pts[-1]
    p.sphere("palm", (tx, ty, tz), 0.3, scale=(1, 0.8, 1), n=8)
    for k in range(fronds):
        a = k * 2 * PI / fronds + rnd.uniform(-0.15, 0.15)
        L = rnd.uniform(2.4, 3.0)
        droop = rnd.uniform(0.2, 0.9)
        dx, dz = math.sin(a), math.cos(a)
        mid = (tx + dx * L * 0.5, ty + 0.55 - droop * 0.2, tz + dz * L * 0.5)
        tip = (tx + dx * L, ty + 0.2 - droop, tz + dz * L)
        px, pz = -dz * 0.32, dx * 0.32
        p.quad("frond", [(tx + px * 0.3, ty + 0.1, tz + pz * 0.3), (mid[0] + px, mid[1], mid[2] + pz),
                         (mid[0] - px, mid[1], mid[2] - pz), (tx - px * 0.3, ty + 0.1, tz - pz * 0.3)])
        p.quad("frond", [(mid[0] + px, mid[1], mid[2] + pz), (tip[0], tip[1], tip[2]), (mid[0] - px, mid[1], mid[2] - pz)])
        p.tube("palm", (tx, ty + 0.1, tz), mid, 0.03, n=4)
    if dates:
        for k in range(4):
            a = k * PI / 2 + 0.4
            p.sphere("date", (tx + 0.4 * math.sin(a), ty - 0.45, tz + 0.4 * math.cos(a)), 0.2, scale=(0.8, 1.4, 0.8), n=7)
    p._collide_box((x, h * 0.3, z), (0.5, h * 0.6, 0.5), None)


def jb_upper(p: Piece, rect, y1, H2, specs, mash=(), holes=()):
    """The red-brick upper storey with its juss band, the mashrabiya boxes over the named windows and the roof."""
    (ix, top2) = jb_storey(p, rect, H2, specs, y0=y1, role="brick", probe=False)
    for side, pos in mash:
        jb_mashrabiya(p, rect, side, pos, y1 + 0.95)
    ys = jb_roof(p, rect, top2, holes=holes)
    return ix, top2, ys


# ---------------------------------------------------------------------------------------------------------------------
def ds_butcher() -> Piece:
    io = io_rec("dasri", "butchers", ["livestock", "salt"], ["meat", "qadid", "hides", "tallow", "bone"], "butcher_block",
                process=["livestock_gate", "pen", "killing_room", "gambrel", "hooks_rail", "blocks", "counter",
                         "qadid_racks"])
    p = new("ds_jabal_butcher", "dasri", "workshop", "Jabal butcher", "butcher", DS_SRC + "; ds_jabal_butcher", io)
    R = (-4.5, -3.5, 4.5, 4.5)
    p.ground_slab(-4.6, -3.6, 4.6, 4.6, h=0.2)
    y = p.y0
    H1, H2 = 3.8, 3.05
    win = dict(kind="window", shutters=True)
    arch = dict(kind="arch", w=1.9, h=2.2, inside=1.4)
    specs = [("front", -1.7, arch),
             ("front", 2.4, dict(kind="window", w=1.6, h=1.2, sill=0.9, shutters=True, arch="flat")),
             ("back", -2.6, dict(kind="door", w=1.2, h=2.3, style="banded")), ("left", 2.6, win), ("right", -1.5, win)]
    (ix0, iz0, ix1, iz1), top1 = jb_storey(p, R, H1, specs)
    jb_alfiz(p, R, "front", -1.7, arch, top1)
    jb_awning(p, R, "front", 2.4, 2.4, y + 2.75)
    zp = 1.0
    y1 = top1
    part_x(p, zp, ix0, ix1, H1 - 0.22, doors=[(-2.8, dict(kind="door", w=1.1, h=2.3, approach=1.4, inside=1.4, out=-1))],
           t=0.3, role="qadad")
    st = stair(p, -1.6, -2.55, "+x", 1.0, y, y1, (ix0, iz0, ix1, zp - 0.15))
    jb_floor(p, (ix0, iz0, ix1, iz1), y1, holes=[st["hole"]])
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx0, hz1), (hx1 - 1.5, hz1), y1)        # open at the head: one steps off sideways (a wall ahead)
    # shop: counter at the sill, joints on the rail, blocks, salt
    p.counter(2.2, 3.55, 2.6, 0.7, 0.95)
    p.hooks_rail((0.6, y + 2.5, zp + 0.35), (ix1 - 0.3, y + 2.5, zp + 0.35), n=6, carcass=4)
    p.block(1.0, 2.2)
    p.block(3.4, 2.0)
    jb_jars(p, ix0 + 0.4, 1.6, n=2, along="z", s=0.8)
    p.room("shop", ix0, zp + 0.15, ix1, iz1, y, y1 - 0.24, fixtures=1)
    # killing room: gambrel and hoist over the drain slab, blood gutter, flaying table, cooling hooks, salting trough
    with p.fitting("gambrel"):
        p.box("basalt", (-1.0, y + 0.03, -0.3), (2.0, 0.06, 1.6))
        p.box("liquid", (-1.0, y + 0.065, -0.3), (0.12, 0.01, 1.5), collide=False)
        p.box("timber", (-1.0, y + 2.75, -0.3), (2.4, 0.18, 0.18), collide=False)
        p.tube("rope", (-1.0, y + 2.66, -0.3), (-1.0, y + 1.62, -0.3), 0.015, n=4)
        p.box("timber", (-1.0, y + 1.58, -0.3), (0.8, 0.05, 0.05), collide=False)
        p.sphere("flesh", (-1.0, y + 1.0, -0.3), 0.24, scale=(1.0, 2.2, 0.7), n=9)
    p.box("liquid", (1.0, y + 0.005, -0.3), (2.0, 0.01, 0.14), collide=False)
    p.table(2.9, -0.4, 1.6, 0.8, 0.85)
    p.box("hide", (ix1 - 0.5, y + 0.15, -1.4), (0.8, 0.3, 0.9), chamfer=True)
    p.trough(-3.4, -1.2, 1.2, ry=PI / 2)
    p.room("killing_room", ix0, iz0, ix1, zp - 0.15, y, y1 - 0.24, fixtures=1)
    # upper: qadid drying room (meat strips on racks by the windows)
    up = [("front", -2.0, dict(kind="window", sill=1.0)), ("front", 2.0, dict(kind="window", sill=1.0)),
          ("left", 0.5, dict(kind="window", sill=1.0)), ("right", 0.5, dict(kind="window", sill=1.0))]
    _, top2, ys = jb_upper(p, R, y1, H2, up, mash=[("front", 2.0)])
    p.rack(-1.2, 3.5, 2.6, 2.0, hangs="flesh", n=3, y=y1)
    p.rack(ix0 + 0.4, 0.6, 2.2, 2.0, ry=PI / 2, hangs="flesh", n=3, y=y1)
    p.bed(3.2, 2.4, y=y1, w=0.9, l=2.0)
    p.room("drying_room", ix0, iz0, ix1, iz1, y1, top2 - 0.02, fixtures=2)
    # the slaughter yard behind: livestock gate, goat pen, camel hobble posts, trough
    yi = yard(p, (-4.5, -8.6, 4.5, -3.5), "front", h=2.8, gate=("back", -1.0, 2.4, 2.6))
    p.pen(1.0, -7.9, 3.6, -5.6, h=1.1, y=0.0, gate_side="left")
    for xx in (-3.6, -2.9):
        p.cyl("basalt", xx, 0.0, -7.6, 0.12, 0.8, n=8)
    p.trough(-3.8, -5.6, 1.4, ry=PI / 2, y=0.0)
    p.room("slaughter_yard", yi[0], yi[1], yi[2], yi[3], 0.0, 2.8, enclosed=False, fixtures=0)
    return p


def ds_smithy() -> Piece:
    io = io_rec("dasri", "smiths and craftsmen", ["copper", "tin", "iron", "charcoal"],
                ["copperware", "brassware", "blades", "tools"], "forge",
                process=["charcoal_store", "forge", "anvils", "beating_stumps", "tinning_hearth", "polishing_bench",
                         "display"])
    p = new("ds_jabal_smithy", "dasri", "workshop", "Jabal nahhas and blade-smith", "smithy", DS_SRC + "; ds_jabal_smithy",
            io)
    R = (-5.0, -4.0, 5.0, 4.0)
    p.ground_slab(-5.1, -4.1, 5.1, 4.1, h=0.2)
    y = p.y0
    H1, H2 = 4.0, 3.05
    arch = dict(kind="arch", w=2.1, h=2.3, inside=1.6)
    specs = [("front", -1.6, arch), ("front", 2.2, dict(kind="window", shutters=True)),
             ("left", 1.5, dict(kind="window")), ("back", 2.0, dict(kind="window", grille=True))]
    (ix0, iz0, ix1, iz1), top1 = jb_storey(p, R, H1, specs)
    jb_alfiz(p, R, "front", -1.6, arch, top1)
    jb_awning(p, R, "front", 2.2, 1.8, y + 3.2)
    y1 = top1
    top2 = y1 + H2
    ys_ = top2 + 0.25
    st = stair(p, 3.95, 3.0, "-z", 1.0, y, y1, (ix0, iz0, ix1, iz1))
    jb_floor(p, (ix0, iz0, ix1, iz1), y1, holes=[st["hole"]])
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx0, hz0 + 1.1), (hx0, hz1), y1) # open at the head: a wall ahead, one steps off sideways
    # charcoal -> forge (its flue up through the ware store and the roof) -> anvils -> beating stumps -> tinning
    # brazier -> polishing table -> hanging ware at the front
    p.sacks(ix0 + 0.4, iz0 + 0.3, 4)
    p.forge(-2.6, iz0 + 0.8, flue_to=ys_ + 1.35)
    p.box("brick", (-2.6, ys_ + 0.6, iz0 + 0.8), (0.8, 1.2, 0.8))
    p.mb.add_cylinder("bronze", 0.05, 0.01, 0.4, n_seg=6, center=(-2.6, ys_ + 1.55, iz0 + 0.8))
    p.anvil(-0.4, -1.6)
    with p.fitting("beating stumps"):
        for k, (xx, zz) in enumerate(((0.9, -2.6), (2.0, -2.0))):
            p.cyl("timber", xx, y, zz, 0.28, 0.45, n=10)
            p.cyl("copper", xx, y + 0.45, zz, 0.3, 0.03, n=12, collide=False)
            p.box("fabric", (xx, y + 0.01, zz + 0.6), (0.7, 0.02, 0.5), collide=False)
    jb_brazier(p, 1.6, 0.0)
    p.table(-3.6, 1.0, 0.8, 1.6, 0.85)
    with p.fitting("polishing work"):
        for k in range(3):
            p.lathe("copper", [(0.0, 0.0), (0.16, 0.0), (0.2, 0.12), (0.1, 0.3), (0.13, 0.36), (0.0, 0.36)],
                    -3.6, y + 0.85, 0.6 + k * 0.4, n=10)
    with p.fitting("hanging ware"):
        p.tube("timber", (-0.2, y + 2.4, 3.3), (2.9, y + 2.4, 3.3), 0.03, n=5)
        for k in range(6):
            xx = 0.0 + k * 0.5
            p.tube("metal", (xx, y + 2.4, 3.3), (xx, y + 2.25, 3.3), 0.006, n=4)
            p.lathe("copper" if k % 2 else "bronze", [(0.0, 0.0), (0.14, 0.02), (0.18, 0.16), (0.1, 0.3), (0.0, 0.3)],
                    xx, y + 1.95, 3.3, n=10)
    p.shelves(-0.4, iz0 + 0.25, 1.6, 0.4, 1.8, goods="jars", n=4)
    p.room("forge_hall", ix0, iz0, ix1, iz1, y, y1 - 0.24, fixtures=2)
    up = [("front", -2.2, dict(kind="window", sill=1.0)), ("front", 1.6, dict(kind="window", sill=1.0)),
          ("left", 0.0, dict(kind="window", sill=1.0))]
    _, top2, ys = jb_upper(p, R, y1, H2, up, mash=[("front", -2.2)])
    p.shelves(-0.6, iz0 + 0.25, 2.4, 0.4, 2.0, goods="jars", n=5, y=y1)
    p.shelves(ix0 + 0.25, 1.0, 2.0, 0.4, 2.0, ry=PI / 2, goods="jars", n=5, y=y1)
    p.chest(1.5, -2.8, y=y1)
    p.rug(0.0, 0.8, 2.2, 1.6, y=y1)
    p.room("ware_store", ix0, iz0, ix1, iz1, y1, top2 - 0.02, fixtures=1)
    return p


def ds_tannery() -> Piece:
    io = io_rec("dasri", "tanners", ["hides", "lime", "dung", "pomegranate_rind", "acacia_pods", "dyestuff", "water"],
                ["leather", "dyed_leather"], "tan_pit",
                process=["hide_store", "beam_house", "soak_pits", "lime_pits", "bating_pits", "tan_pits", "dye_pits",
                         "drying_racks", "roof_terrace", "leather_store"])
    p = new("ds_jabal_tannery", "dasri", "workshop", "Jabal tannery and dye pits", "tannery", DS_SRC + "; ds_jabal_tannery", io)
    B = (-6.5, -7.0, 6.5, -1.0)
    p.ground_slab(-6.6, -7.1, 6.6, -0.9, h=0.2)
    y = p.y0
    H1, H2 = 3.6, 3.05
    specs = [("front", -4.0, dict(kind="door", w=1.2, h=2.3, style="banded")),
             ("front", 2.0, dict(kind="window", shutters=True)), ("front", -0.8, dict(kind="window", shutters=True)),
             ("left", -4.0, dict(kind="window", grille=True)), ("right", -4.0, dict(kind="window", grille=True))]
    (ix0, iz0, ix1, iz1), top1 = jb_storey(p, B, H1, specs)
    jb_alfiz(p, B, "front", -4.0, specs[0][2], top1)
    y1 = top1
    st = stair(p, 0.5, iz0 + 0.5, "+x", 1.0, y, y1, (ix0, iz0, ix1, iz1))
    jb_floor(p, (ix0, iz0, ix1, iz1), y1, holes=[st["hole"]])
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx0 + 0.9, hz1), (hx1 - 1.1, hz1), y1) # open at the head: a wall ahead, one steps off sideways
    # beam house: hides in, three fleshing beams, scraping, the rack of fleshed hides
    p.box("hide", (-5.6, y + 0.25, -5.9), (1.0, 0.5, 1.2), chamfer=True)
    for k in range(3):
        with p.fitting("fleshing beam"):
            bx = -2.5 + k * 1.5
            p.box("timber", (bx, y + 0.65, -3.9), (0.3, 0.12, 1.6), rot=rot_x(0.5))
            p.box("timber", (bx, y + 0.3, -3.3), (0.1, 0.6, 0.1))
            p.box("hide", (bx, y + 0.76, -4.0), (0.38, 0.03, 1.3), rot=rot_x(0.5), collide=False)
    p.rack(3.6, -3.0, 1.6, 1.8, hangs="hide", n=2)
    p.room("beam_house", ix0, iz0, ix1, iz1, y, y1 - 0.24, fixtures=2)
    up = [("front", -3.4, dict(kind="window", sill=1.0)), ("front", 3.4, dict(kind="window", sill=1.0)),
          ("right", -4.0, dict(kind="window", sill=1.0))]
    _, top2, ys = jb_upper(p, B, y1, H2, up, mash=[("front", -3.4)])
    # upstairs: the leather store; the roof: hides over the front parapet to dry
    p.shelves(-4.0, iz0 + 0.25, 2.6, 0.45, 2.0, goods="bolts", n=5, y=y1)
    for k in range(3):
        p.box("hide", (-5.4 + k * 0.1, y1 + 0.2 + k * 0.12, -3.0), (1.0, 0.12, 1.3), chamfer=True)
    p.room("leather_store", ix0, iz0, ix1, iz1, y1, top2 - 0.02, fixtures=1)
    for k, x in enumerate((-4.3, -0.6, 3.6, 5.2)):
        p.box("hide" if k % 2 else "dyer", (x, ys + 0.83, -1.13), (1.1, 0.06, 0.5), collide=False)
        p.box("hide" if k % 2 else "dyey", (x, ys + 0.45, -0.97), (1.1, 0.7, 0.03), collide=False)
    # the pit yard: the honeycomb of round pits in process order (soak, lime, bate, tan, dye), racks, gate
    yi = yard(p, (-6.5, -1.0, 6.5, 8.0), "back", h=2.8, gate=("front", 2.0, 2.4, 2.6))
    rows = [("pool", "lime"), ("lime", "ash"), ("flesh", "flesh"), ("dyeb", "dyer")]
    for r_, (liq_a, liq_b) in enumerate(rows):
        zz = 1.0 + r_ * 1.2
        ox = 0.675 if r_ % 2 else 0.0
        for c in range(6):
            xx = -2.2 + c * 1.35 + ox
            if xx + 0.62 > yi[2] - 0.1:
                continue
            liq = liq_a if c < 3 else liq_b
            if r_ == 3 and c % 2:
                liq = "dyey" if c < 3 else "dyeg"
            with p.fitting("pit"):
                p.lathe("lime" if liq != "lime" else "paving", [(0.62, 0.0), (0.62, 0.55), (0.48, 0.55), (0.48, 0.05),
                                                                (0.0, 0.05)], xx, 0.0, zz, n=14)
                p.cyl(liq, xx, 0.43, zz, 0.48, 0.02, n=12, collide=False)
                p._collide_box((xx, 0.27, zz), (1.24, 0.55, 1.24), None)
    p.rack(-5.2, 3.8, 2.2, 2.0, ry=PI / 2, hangs="hide", n=3, y=0.0)
    p.rack(-3.0, 6.6, 2.2, 2.0, hangs="dyeb", n=2, y=0.0)
    heap(p, "hide", 5.0, 6.6, 0.6, 5, y=0.0, seed=17, flat=0.35)
    p.room("pit_yard", yi[0], yi[1], yi[2], yi[3], 0.0, 2.8, enclosed=False, fixtures=0)
    return p


def ds_mezcal_still() -> Piece:
    io = io_rec("dasri", "brewers", ["agave", "lime_clarifier", "firewood", "water"], ["mezcal", "bagasse"], "copper_alembic",
                ruling="core/simulation/PROPOSAL-JABAL-EAST-NOMADS.md (roasted desert agave pinas distilled in copper "
                       "alembics, Jabal's top export); core/region/CONTINENTAL-SCOPE.md (agave, lime clarifier, fuel, "
                       "copper alembic, casks; bagasse back to fuel); LORE.md (agave roasted in pits)",
                process=["pina_heap", "roasting_pit", "tahona_basin", "fermenting_vats", "alembics", "cask_loft"])
    p = new("ds_jabal_mezcal_still", "dasri", "workshop", "Jabal mezcal still-house", "mezcal_still",
            DS_SRC + "; ds_jabal_mezcal_still", io, wealth=0.65)
    B = (-7.0, -7.0, 7.0, -1.0)
    p.ground_slab(-7.1, -7.1, 7.1, -0.9, h=0.2)
    y = p.y0
    H1, H2 = 3.8, 3.05
    door = dict(kind="door", w=1.5, h=2.4, style="banded")
    specs = [("front", 3.0, door), ("right", -4.0, dict(kind="door", w=1.3, h=2.3, style="banded")),
             ("front", -3.5, dict(kind="window", grille=True)), ("front", 0.0, dict(kind="window", grille=True)),
             ("left", -4.0, dict(kind="window", grille=True))]
    (ix0, iz0, ix1, iz1), top1 = jb_storey(p, B, H1, specs)
    jb_alfiz(p, B, "front", 3.0, door, top1)
    y1 = top1
    top2 = y1 + H2
    ys_ = top2 + 0.25
    st = stair(p, 0.5, iz0 + 0.5, "+x", 1.0, y, y1, (ix0, iz0, ix1, iz1))
    jb_floor(p, (ix0, iz0, ix1, iz1), y1, holes=[st["hole"]])
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx0 + 0.9, hz1), (hx1 - 1.1, hz1), y1) # open at the head: a wall ahead, one steps off sideways
    # fermenting vats -> two copper alembics -> worm tubs; the flue at the back wall; bagasse to the fireboxes
    for (vx, vz) in ((-5.3, -5.4), (-3.9, -5.4), (-5.3, -3.6), (-3.9, -3.6)):
        p.vat(vx, vz, r=0.6, h=1.15)
    p.still(-1.6, -5.0, ry=0.0, scale=1.2, flue=False)          # the brick flue below
    p.still(-1.6, -2.8, ry=0.0, scale=1.0, flue=False)
    with p.fitting("flue"):
        p.box("brick", (-1.6, y + 0.3, -5.9), (0.5, 0.6, 0.6))
        p.box("brick", (-1.6, (y + ys_ + 1.2) / 2, iz0 + 0.25), (0.6, ys_ + 1.2 - y, 0.5))
        p.box("qadad", (-1.6, ys_ + 1.25, iz0 + 0.25), (0.8, 0.1, 0.7), collide=False)
    heap(p, "agave", 5.6, -2.2, 0.45, 6, seed=51, flat=0.5)
    p.sacks(5.8, -5.0, 3)
    p.room("still_hall", ix0, iz0, ix1, iz1, y, y1 - 0.24, fixtures=2)
    up = [("front", -5.0, dict(kind="window", sill=1.0)), ("front", -1.0, dict(kind="window", sill=1.0)),
          ("right", -4.0, dict(kind="window", sill=1.0))]
    _, top2, ys = jb_upper(p, B, y1, H2, up, mash=[("front", -1.0)])
    for k in range(3):
        p.tun(-5.8 + k * 1.5, -5.6, r=0.5, h=1.3, lying=True, y=y1)
    jb_jars(p, -4.4, -3.6, n=4, along="x", y=y1)
    p.desk(-0.4, -2.2, 1.2, 0.6, y=y1)
    p.room("cask_loft", ix0, iz0, ix1, iz1, y1, top2 - 0.02, fixtures=1)
    # the yard: pina heap -> roasting pit -> tahona crushing basin; bagasse stacked for the fires
    yi = yard(p, (-7.0, -1.0, 7.0, 7.0), "back", h=2.8, gate=("front", 4.0, 2.6, 2.6))
    heap(p, "agave", 5.6, 4.6, 0.9, 12, y=0.0, seed=52, flat=0.55)
    with p.fitting("roasting pit"):
        p.lathe("basalt", [(1.5, 0.0), (1.5, 0.5), (1.28, 0.5), (1.28, 0.05), (0.0, 0.05)], -4.4, 0.0, 4.0, n=18)
        p.lathe("banco", [(1.28, 0.45), (0.8, 0.95), (0.3, 1.15), (0.0, 1.18)], -4.4, 0.0, 4.0, n=16)
        for k in range(8):
            a = k * PI / 4
            p.sphere("basalt", (-4.4 + 1.68 * math.sin(a), 0.18, 4.0 + 1.68 * math.cos(a)), 0.18, n=6)
        p._collide_box((-4.4, 0.4, 4.0), (3.0, 0.8, 3.0), None)
    p.fixture((-4.4, 0.9, 2.2), kind="hearth", floor_y=0.0, ceil_y=3.0, rng=5.0, amp=0.5, interior=False)
    with p.fitting("tahona"):
        p.lathe("basalt", [(2.0, 0.0), (2.0, 0.45), (1.78, 0.45), (1.78, 0.1), (0.25, 0.1), (0.25, 0.6), (0.0, 0.6)],
                0.2, 0.0, 3.6, n=22)
        p.mb.add_cylinder("basalt", 0.7, 0.7, 0.36, n_seg=18, center=(1.2, 0.81, 3.6), rot=rot_z(PI / 2))
        p.tube("timber", (0.2, 0.81, 3.6), (2.1, 0.81, 3.6), 0.07, n=6)
        p.cyl("timber", 0.2, 0.1, 3.6, 0.12, 1.1, n=8)
        p.box("agave", (-0.6, 0.13, 3.6), (0.9, 0.05, 1.4), collide=False)
        p._collide_box((0.2, 0.3, 3.6), (3.6, 0.6, 3.6), None)
    heap(p, "frond", -5.6, 0.5, 0.8, 7, y=0.0, seed=55, flat=0.35)
    p.room("yard", yi[0], yi[1], yi[2], yi[3], 0.0, 2.8, enclosed=False, fixtures=0)
    return p


def ds_customs_gate() -> Piece:
    io = io_rec("dasri", "customs officers and clerks", ["caravans", "tariff_schedule"], ["tolls", "tallies", "passes"],
                "steelyard")
    p = new("ds_jabal_customs_gate", "dasri", "customs_gate", "Jabal caravan toll gate", "customs_gate",
            DS_SRC + "; ds_jabal_customs_gate", io, wealth=0.7)
    R = (-7.0, -4.5, 7.0, 4.5)
    p.ground_slab(-7.1, -4.6, 7.1, 4.6, h=0.2)
    y = p.y0
    H1, H2 = 5.2, 3.05
    gate = dict(kind="gate", w=3.4, h=2.9, style="banded")
    specs = [("front", 0.0, gate), ("back", 0.0, dict(gate, inside=1.6)), ("front", -4.6, dict(kind="window", grille=True)),
             ("front", 4.6, dict(kind="window", grille=True)), ("left", 0.0, dict(kind="window", grille=True)),
             ("right", 1.2, dict(kind="window", grille=True))]
    (ix0, iz0, ix1, iz1), top1 = jb_storey(p, R, H1, specs, role="ablaq")
    jb_alfiz(p, R, "front", 0.0, gate, top1, role="basalt")
    y1 = top1
    pd = dict(kind="door", w=1.1, h=2.3, approach=1.6, inside=1.5)
    part_z(p, -2.1, iz0, iz1, H1 - 0.22, doors=[(1.6, dict(pd, out=-1))], t=0.44, role="wall")
    part_z(p, 2.1, iz0, iz1, H1 - 0.22, doors=[(-1.6, dict(pd, out=1))], t=0.44, role="wall")
    st = stair(p, -6.0, 3.95, "-z", 1.0, y, y1, (ix0, iz0, -2.32, iz1))
    jb_floor(p, (ix0, iz0, ix1, iz1), y1, holes=[st["hole"]])
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx1, hz0 + 1.5), (hx1, hz1), y1) # open at the head: a wall ahead, one steps off sideways
    # the passage: the steelyard post, tethering rings
    with p.fitting("steelyard"):
        p.cyl("timber", -1.6, y, -2.6, 0.1, 2.6, n=8)
        p.box("bronze", (-1.25, y + 2.45, -2.6), (0.9, 0.06, 0.06), collide=False)
        p.tube("rope", (-1.0, y + 2.42, -2.6), (-1.0, y + 1.02, -2.6), 0.012, n=4)
        p.box("plank", (-1.0, y + 0.98, -2.6), (0.5, 0.04, 0.5), collide=False)
        p.sphere("bronze", (-1.7, y + 2.3, -2.6), 0.08, n=6)
    for zz in (-1.0, 1.5):
        for sx in (-1, 1):
            p.mb.add_torus("metal", 0.08, 0.015, n_maj=8, n_min=4, axis="x", offset=(sx * 1.86, y + 1.2, zz))
    p.room("passage", -1.88, iz0, 1.88, iz1, y, y1 - 0.24, fixtures=1)
    # toll office (right): grilled counter between the public side (the passage door) and the clerks
    p.counter(4.4, 0.4, 3.0, 0.65, 1.05, grille=True)
    p.strongbox(3.0, 3.4, s=0.7)
    p.pigeonholes(ix1 - 0.25, 2.4, 1.8, 1.2, ry=-PI / 2)
    p.desk(4.6, 2.2, 1.4, 0.7)
    p.bench(ix1 - 0.3, -2.8, 2.0, 0.45, 0.45, ry=-PI / 2)
    p.room("toll_office", 2.32, iz0, ix1, iz1, y, y1 - 0.24, fixtures=1)
    # guardroom (left): stair, spear rack, coffee brazier, mattresses
    p.rack(-3.6, iz0 + 0.3, 1.6, 2.0, n=2)
    jb_brazier(p, -3.4, -1.2)
    p.rug(-3.4, 2.6, 1.6, 1.8)
    p.room("guardroom", ix0, iz0, -2.32, iz1, y, y1 - 0.24, fixtures=1)
    # bridge room: majlis cushions, the mashrabiya machicolation over the gate, domed corner kiosks on the roof
    up = [("front", -4.2, dict(kind="window", sill=1.0)), ("front", 4.2, dict(kind="window", sill=1.0)),
          ("front", 0.0, dict(kind="window", sill=1.0, w=1.0)), ("back", 0.0, dict(kind="window", sill=1.0)),
          ("left", 0.0, dict(kind="window", sill=1.0)), ("right", 0.0, dict(kind="window", sill=1.0))]
    _, top2, ys = jb_upper(p, R, y1, H2, up, mash=[("front", 0.0)])
    for sx in (-1, 1):
        p.roof_dome(sx * 5.6, -2.6, 0.9, ys, rise=1.25, drum_h=0.5, role="qadad", drum_role="brick")
    for k in range(4):
        p.box("fabric", (1.0 + k * 1.3, y1 + 0.1, iz1 - 0.5), (1.1, 0.2, 0.7), chamfer=True)
    p.rug(2.4, 0.4, 3.0, 2.0, y=y1)
    p.room("bridge_room", ix0, iz0, ix1, iz1, y1, top2 - 0.02, fixtures=2)
    return p


def ds_barracks() -> Piece:
    io = io_rec("dasri", "soldiers", ["food", "arms", "fodder"], ["watch", "escort"], "armoury_rack",
                ruling="openworld/catch-bowl/PLAN-SITES.md (the Train's barracks); " + CENSUS)
    p = new("ds_jabal_barracks", "dasri", "barracks", "Barracks of the Train of Jabal", "barracks",
            DS_SRC + "; ds_jabal_barracks", io)
    R = (-8.0, -4.5, 8.0, 4.5)
    p.ground_slab(-8.1, -4.6, 8.1, 4.6, h=0.2)
    y = p.y0
    H1, H2 = 3.6, 3.05
    w = dict(kind="window", grille=True)
    door = dict(kind="door", w=1.4, h=2.3, style="banded")
    specs = [("front", 0.0, door), ("front", -5.5, w), ("front", 5.5, w), ("back", -5.5, w), ("back", 0.0, w),
             ("left", 0.0, w)]
    (ix0, iz0, ix1, iz1), top1 = jb_storey(p, R, H1, specs)
    jb_alfiz(p, R, "front", 0.0, door, top1)
    y1 = top1
    pa = dict(kind="arch", w=1.3, h=2.3, approach=1.6, inside=1.6)
    part_z(p, -3.0, iz0, iz1, H1 - 0.22, doors=[(0.0, dict(pa, out=1))], t=0.3, role="qadad")
    part_z(p, 3.0, iz0, iz1, H1 - 0.22, doors=[(0.0, dict(pa, out=-1))], t=0.3, role="qadad")
    st = stair(p, 6.9, 3.45, "-z", 1.0, y, y1, (3.15, iz0, ix1, iz1))
    jb_floor(p, (ix0, iz0, ix1, iz1), y1, holes=[st["hole"]])
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx0, hz0), (hx0, hz1), y1)
    # mess: coffee hearth, mats, low sufra, water jars
    with p.fitting("coffee hearth"):
        p.box("basalt", (0.0, y + 0.12, -2.6), (1.4, 0.24, 1.0))
        p.cyl("ash", 0.0, y + 0.24, -2.6, 0.35, 0.03, n=10, collide=False)
        for k in range(3):
            p.lathe("bronze", [(0.0, 0.0), (0.09, 0.0), (0.11, 0.12), (0.05, 0.24), (0.07, 0.3), (0.0, 0.3)],
                    -0.4 + k * 0.4, y + 0.24, -2.75, n=8)
    p.fixture((0.0, y + 0.6, -2.6), kind="hearth", floor_y=y, ceil_y=y1, rng=5.0, amp=0.6)
    for sx in (-1, 1):
        p.rug(sx * 1.6, -0.2, 1.2, 3.0)
    p.table(0.0, -0.6, 1.6, 1.0, 0.32)
    jb_jars(p, -2.4, iz1 - 0.5, n=2, along="x", s=0.9)
    p.room("mess", -2.85, iz0, 2.85, iz1, y, y1 - 0.24, fixtures=2)
    # armoury: spear racks, shields, camel saddles
    p.rack(-5.5, iz0 + 0.3, 2.6, 2.0, n=2)
    with p.fitting("spears"):
        for k in range(9):
            xx = -6.6 + k * 0.28
            p.tube("timber", (xx, y + 0.05, iz0 + 0.42), (xx, y + 2.5, iz0 + 0.3), 0.02, n=4)
            p.cyl("metal", xx, y + 2.5, iz0 + 0.3, 0.03, 0.2, r_top=0.0, n=5, collide=False)
    with p.fitting("shields"):
        for k in range(4):
            p.mb.add_cylinder("hide", 0.35, 0.35, 0.05, n_seg=14, center=(ix0 + 0.06, y + 1.6, -1.2 + k * 0.85),
                              rot=rot_z(PI / 2))
    for k in range(2):
        with p.fitting("saddle"):
            p.box("timber", (-5.6 + k * 1.4, y + 0.35, 2.8), (0.9, 0.7, 0.6))
            p.box("fabric", (-5.6 + k * 1.4, y + 0.72, 2.8), (1.0, 0.06, 0.7), collide=False)
    p.room("armoury", ix0, iz0, -3.15, iz1, y, y1 - 0.24, fixtures=1)
    # stair hall and fodder store
    p.sacks(4.0, iz0 + 0.3, 6)
    p.room("stair_hall", 3.15, iz0, ix1, iz1, y, y1 - 0.24, fixtures=1)
    # dormitory upstairs: a raised dikka platform with mattresses, bunks
    win2 = dict(kind="window", sill=1.0)
    up = [("front", -5.5, win2), ("front", -2.0, win2), ("front", 2.0, win2), ("back", -5.5, win2), ("back", 0.0, win2),
          ("back", 3.0, win2), ("left", 0.0, win2)]
    _, top2, ys = jb_upper(p, R, y1, H2, up, mash=[("front", -5.5), ("front", 2.0)])
    with p.fitting("dikka"):
        p.box("qadad", (-2.0, y1 + 0.2, iz0 + 0.5), (10.5, 0.4, 1.0))
        for k in range(7):
            p.box("fabric", (-6.6 + k * 1.5, y1 + 0.46, iz0 + 0.5), (1.3, 0.12, 0.85), chamfer=True, collide=False)
    for k in range(4):
        p.bunk(-6.6 + k * 1.6, iz1 - 1.2, ry=0.0, y=y1)
    p.room("dormitory", ix0, iz0, ix1, iz1, y1, top2 - 0.02, fixtures=3)
    # camel lines on the street side: hobble posts and a trough
    for xx in (9.2, 10.4, 11.6):
        p.cyl("basalt", xx, 0.0, 2.6, 0.12, 0.85, n=8)
    p.trough(10.4, 0.8, 2.6, y=0.0)
    return p


def ds_school() -> Piece:
    io = io_rec("dasri", "teachers and scholars", ["paper", "ink", "lawh_boards", "sand"], ["schooling", "navigators"],
                "teacher_dais")
    p = new("ds_jabal_school", "dasri", "school", "Jabal kuttab and star room", "school", DS_SRC + "; ds_jabal_school", io)
    R = (-5.0, -4.5, 5.0, 4.5)
    p.ground_slab(-5.1, -4.6, 5.1, 4.6, h=0.2)
    y = p.y0
    H1, H2 = 3.6, 3.05
    win = dict(kind="window", shutters=True)
    door = dict(kind="door", w=1.2, h=2.3, style="banded")
    specs = [("front", -2.6, door), ("front", 1.4, win), ("left", -1.0, win), ("left", 2.0, win), ("right", -2.0, win),
             ("right", 1.8, win)]
    (ix0, iz0, ix1, iz1), top1 = jb_storey(p, R, H1, specs)
    jb_alfiz(p, R, "front", -2.6, door, top1)
    y1 = top1
    st = stair(p, 3.95, 3.5, "-z", 0.9, y, y1, (ix0, iz0, ix1, iz1))
    jb_floor(p, (ix0, iz0, ix1, iz1), y1, holes=[st["hole"]])
    hx0, hz0, hx1, hz1 = st["hole"]
    # kuttab: teacher's dais and cushion, rows of mats with rahl lecterns, lawh boards rack, sand reckoning table
    p.dais(-1.0, iz0 + 0.8, 2.6, 1.2, h=0.25)
    p.box("fabric", (-1.0, y + 0.3, iz0 + 0.7), (0.9, 0.1, 0.7), chamfer=True)
    for r_ in range(3):
        for c in range(3):
            xx, zz = -3.2 + c * 1.5, -1.2 + r_ * 1.2
            with p.fitting("rahl"):
                p.box("mat", (xx, y + 0.006, zz + 0.3), (1.2, 0.012, 0.7), collide=False)
                p.box("timber", (xx, y + 0.15, zz), (0.4, 0.3, 0.05), rot=rot_x(0.6), collide=False)
                p.box("timber", (xx, y + 0.15, zz - 0.08), (0.4, 0.3, 0.05), rot=rot_x(-0.6), collide=False)
    p.rack(ix0 + 0.3, -2.4, 1.4, 1.6, ry=PI / 2, hangs="plank", n=2)
    with p.fitting("sand table"):
        p.table(2.2, 2.8, 1.4, 0.8, 0.7)
        p.box("sand", (2.2, y + 0.72, 2.8), (1.3, 0.03, 0.7), collide=False)
    jb_jars(p, ix1 - 0.4, iz0 + 0.5, n=1)
    p.room("kuttab", ix0, iz0, ix1, iz1, y, y1 - 0.24, fixtures=2)
    # star room: armillary, chart table, instrument shelves; the second flight on to the roof
    top2 = y1 + H2
    st2 = stair(p, 2.8, -1.5, "+z", 0.9, y1, top2 + 0.25, (ix0, iz0, ix1, iz1))     # its solid treads clear of the head on the flight below
    p.balustrade((hx0, st2["hole"][3] + 0.05), (hx1, st2["hole"][3] + 0.05), y1)
    up = [("front", -2.6, dict(kind="window", sill=1.0)), ("front", 0.4, dict(kind="window", sill=1.0)),
          ("left", 0.5, dict(kind="window", sill=1.0)), ("back", -1.5, dict(kind="window", sill=1.0))]
    _, top2, ys = jb_upper(p, R, y1, H2, up, mash=[("front", -2.6)], holes=[st2["hole"]])
    h2 = st2["hole"]
    p.balustrade((h2[0], h2[1]), (h2[0], h2[3]), ys)
    p.balustrade((h2[2], h2[1]), (h2[2], h2[3]), ys)
    p.balustrade((h2[0], h2[1]), (h2[2], h2[1]), ys)
    with p.fitting("armillary"):
        p.cyl("timber", -1.6, y1, 0.0, 0.12, 0.9, n=8)
        for ax in ("y", "z", "x"):
            p.mb.add_torus("bronze", 0.45, 0.02, n_maj=20, n_min=4, axis=ax, offset=(-1.6, y1 + 1.4, 0.0))
        p.sphere("bronze", (-1.6, y1 + 1.4, 0.0), 0.06, n=6)
        p._collide_box((-1.6, y1 + 0.9, 0.0), (1.0, 1.8, 1.0), None)
    p.table(-1.4, iz1 - 1.0, 1.8, 0.9, y=y1)
    p.box("mat", (-1.4, y1 + 0.775, iz1 - 1.0), (1.4, 0.01, 0.7), collide=False)
    p.shelves(-2.6, iz0 + 0.25, 1.8, 0.4, 1.8, goods="jars", n=4, y=y1)
    p.room("star_room", ix0, iz0, ix1, iz1, y1, top2 - 0.02, fixtures=1)
    # the mafraj on the roof: four piers, a juss beam and a pointed dome (open sided)
    mx, mz = -2.0, -1.6
    for dx in (-1.2, 1.2):
        for dz in (-1.2, 1.2):
            p.box("qadad", (mx + dx, ys + 1.3, mz + dz), (0.35, 2.6, 0.35))
    p.box("trim", (mx, ys + 2.75, mz), (2.9, 0.3, 2.9))
    p.roof_dome(mx, mz, 1.3, ys + 2.9, rise=1.5, role="qadad")
    p.rug(mx, mz, 1.8, 1.8, y=ys)
    p.room("mafraj", mx - 1.2, mz - 1.2, mx + 1.2, mz + 1.2, ys, ys + 2.6, enclosed=False, fixtures=0)
    return p


def ds_funerary_court() -> Piece:
    io = io_rec("dasri", "priests and undertakers", ["linen", "lamp_oil", "water"], ["burial"], "washing_slab",
                ruling="LORE.md (the Wardens of the Deep Aquifer); " + CENSUS)
    p = new("ds_jabal_funerary_court", "dasri", "funerary_court", "Jabal funerary court", "funerary_court",
            DS_SRC + "; ds_jabal_funerary_court", io, wealth=0.6)
    B = (-8.0, -6.5, 8.0, 0.0)
    p.ground_slab(-8.1, -6.6, 8.1, 0.1, h=0.2)
    y = p.y0
    H = 4.2
    door = dict(kind="door", w=1.4, h=2.4, style="banded")
    side_d = dict(kind="door", w=1.2, h=2.3, style="banded")
    specs = [("front", 0.0, door), ("front", -5.4, side_d), ("front", 5.4, side_d),
             ("front", -1.95, dict(kind="window", grille=True)), ("front", 1.95, dict(kind="window", grille=True)),
             ("left", -3.2, dict(kind="window", grille=True)), ("right", -3.2, dict(kind="window", grille=True))]
    (ix0, iz0, ix1, iz1), top = jb_storey(p, B, H, specs)
    jb_alfiz(p, B, "front", 0.0, door, top)
    for xx in (-3.0, 3.0):
        part_z(p, xx, iz0, iz1, H, t=0.44, role="wall")
    ys = jb_roof(p, B, top)
    p.roof_dome(0.0, -3.25, 2.4, ys, rise=2.9, drum_h=0.9, role="qadad", drum_role="wall")
    # qubba: cenotaph under the dome, niche, lamps, rugs
    with p.fitting("cenotaph"):
        p.box("trim", (0.0, y + 0.25, -3.9), (1.2, 0.5, 2.4))
        p.box("dyeg", (0.0, y + 0.62, -3.9), (1.0, 0.25, 2.2), chamfer=True)
        p.box("fabric", (0.0, y + 0.78, -3.9), (1.08, 0.04, 2.26), collide=False)
    with p.fitting("niche"):
        p.box("trim", (0.0, y + 1.3, iz0 + 0.04), (1.2, 2.2, 0.08), collide=False)
        p.box("qadad", (0.0, y + 1.25, iz0 + 0.09), (0.8, 1.7, 0.02), collide=False)
    for xx in (-1.9, 1.9):
        p.rug(xx, -3.0, 1.2, 2.0)
        p.lamp(xx, top - 0.05, -4.6, hang=1.0)
    p.fixture((0.0, y + 2.6, -3.9), kind="ceiling", floor_y=y, ceil_y=top, rng=6.0, amp=0.6)
    p.room("qubba", -2.78, iz0, 2.78, iz1, y, top - 0.02, fixtures=1)
    # ghusl room: washing slab with its drain, water jars, the shroud rack
    with p.fitting("washing slab"):
        p.box("basalt", (-5.4, y + 0.4, -4.0), (0.9, 0.8, 2.1))
        p.box("liquid", (-5.4, y + 0.805, -4.0), (0.08, 0.01, 2.0), collide=False)
    jb_jars(p, ix0 + 0.4, -5.6, n=3, along="z", s=0.8)
    p.rack(-4.0, iz0 + 0.35, 1.4, 1.9, hangs="lime", n=2)
    p.room("ghusl_room", ix0, iz0, -3.22, iz1, y, top - 0.02, fixtures=1)
    # the Wardens' sabil: the cistern basin under the room, the dipping step, cups on the ledge
    p.pit(5.4, -4.4, 2.2, 1.4, 0.7, role="basalt", liquid=False)
    p.box("pool", (5.4, y + 0.61, -4.4), (1.8, 0.02, 1.0), collide=False)
    jb_jars(p, ix1 - 0.4, -2.0, n=2, along="z", s=0.7)
    p.room("sabil", 3.22, iz0, ix1, iz1, y, top - 0.02, fixtures=1)
    # the court: walls and gate; graves (head and foot stones on kerbs), the bier by the qubba door
    yi = yard(p, (-8.0, 0.0, 8.0, 7.0), "back", h=2.8, gate=("front", 0.0, 2.4, 2.6), role="wall")
    for gx in (-7.0, -3.4, 3.4, 7.0):
        for gz in (3.3, 5.4):
            with p.fitting("grave"):
                p.box("trim", (gx, 0.1, gz), (0.8, 0.2, 1.8))
                p.box("trim", (gx, 0.55, gz - 0.8), (0.4, 0.9, 0.12), chamfer=True)
                p.box("trim", (gx, 0.4, gz + 0.8), (0.3, 0.6, 0.1), chamfer=True)
    p.bier(-1.8, 1.6)
    p.room("court", yi[0], yi[1], yi[2], yi[3], 0.0, 2.8, enclosed=False, fixtures=0)
    return p


def ds_date_orchard() -> Piece:
    io = io_rec("dasri", "orchardmen", ["dates", "water"], ["dates", "dried_dates", "date_syrup"], "madbasa",
                process=["palm_garden", "saqiya_runnels", "packing_shed", "drying_mats", "madbasa"])
    p = new("ds_jabal_date_orchard", "dasri", "workshop", "Jabal date garden and madbasa", "date_orchard",
            DS_SRC + "; ds_jabal_date_orchard", io)
    B = (-7.0, -8.0, 7.0, -2.0)
    p.ground_slab(-7.1, -8.1, 7.1, -1.9, h=0.2)
    y = p.y0
    H = 3.6
    d1 = dict(kind="door", w=1.4, h=2.3, style="banded")
    specs = [("front", -3.5, d1), ("front", 3.5, dict(kind="door", w=1.2, h=2.3, style="banded")),
             ("front", -5.6, dict(kind="window", shutters=True)), ("back", -3.5, dict(kind="window", grille=True)),
             ("right", -5.0, dict(kind="window", grille=True))]
    (ix0, iz0, ix1, iz1), top = jb_storey(p, B, H, specs)
    jb_alfiz(p, B, "front", -3.5, d1, top)
    part_z(p, 0.0, iz0, iz1, H, t=0.3, role="qadad")
    ys = jb_roof(p, B, top)
    # packing shed: sorting table, baskets and crates, the drying mat
    p.table(-3.5, -5.8, 2.4, 0.9, 0.8)
    heap(p, "date", -3.9, -5.8, 0.4, 7, y=y + 0.8, seed=61, flat=0.5)
    p.crates(-6.0, -7.0, 5, s=0.5)
    p.box("mat", (-1.4, y + 0.006, -4.2), (1.4, 0.012, 2.0), collide=False)
    heap(p, "date", -1.4, -4.2, 0.5, 9, y=y, seed=62, flat=0.4)
    p.room("packing_shed", ix0, iz0, -0.15, iz1, y, top - 0.02, fixtures=2)
    # madbasa: sacks of dates stacked on the grooved floor; the grooves run to the sunken syrup jar
    with p.fitting("grooves"):
        for k in range(6):
            p.box("liquid", (0.6 + k * 0.5, y + 0.005, -6.2), (0.06, 0.01, 2.6), collide=False)
        p.box("liquid", (2.0, y + 0.005, -4.86), (3.0, 0.01, 0.08), collide=False)
    with p.fitting("date sacks"):
        for k in range(12):
            p.box("mat", (0.8 + (k % 4) * 0.72, y + 0.17 + (k // 4) * 0.34, -6.9), (0.68, 0.34, 0.9), chamfer=True,
                  collide=(k < 4))
    jb_jar(p, 4.6, -4.8, s=1.0)
    jb_jars(p, ix1 - 0.4, -3.2, n=2, along="x", s=0.8, step=-0.62)
    p.room("madbasa", 0.15, iz0, ix1, iz1, y, top - 0.02, fixtures=1)
    # dates drying on mats on the roof
    for k, x in enumerate((-4.4, -0.6, 3.6)):
        p.box("mat", (x, ys + 0.006, -5.0), (2.2, 0.012, 2.0), collide=False)
        heap(p, "date", x, -5.0, 0.6, 6, y=ys, seed=63 + k, flat=0.3)
    # the garden: walls and gate, palms on saqiya runnels, the well
    yi = yard(p, (-7.0, -2.0, 7.0, 8.0), "back", h=2.8, gate=("front", 0.0, 2.4, 2.6), role="banco")
    for k, (px, pz) in enumerate(((-5.6, 0.8), (-1.6, 0.4), (1.8, 0.6), (5.6, 0.2), (-5.2, 4.8), (-2.0, 4.2),
                                  (2.4, 4.6), (5.4, 3.6), (-5.8, 6.8))):
        jb_palm(p, px, pz, h=5.8 + (k % 3) * 0.8, lean=((k % 3 - 1) * 0.5, (k % 2 - 0.5) * 0.4), seed=70 + k)
    with p.fitting("runnels"):
        L = yi[2] - yi[0] - 0.02
        for zz in (2.5, 6.0):
            p.box("pool", (0.0, 0.03, zz), (L, 0.03, 0.25), collide=False)
            p.box("banco", (0.0, 0.06, zz - 0.19), (L, 0.12, 0.12), collide=False)
            p.box("banco", (0.0, 0.06, zz + 0.19), (L, 0.12, 0.12), collide=False)
    with p.fitting("well"):
        p.lathe("rubble", [(0.9, 0.0), (0.9, 0.8), (0.65, 0.8), (0.65, 0.0)], 5.4, 0.0, 6.6, n=16)
        p.cyl("pool", 5.4, 0.5, 6.6, 0.66, 0.02, n=12, collide=False)
        for s in (-1, 1):
            p.box("timber", (5.4 + s * 0.8, 1.2, 6.6), (0.14, 2.4, 0.14))
        p.box("timber", (5.4, 2.4, 6.6), (1.8, 0.14, 0.14))
        p._collide_box((5.4, 0.4, 6.6), (1.8, 0.8, 1.8), None)
    p.room("garden", yi[0], yi[1], yi[2], yi[3], 0.0, 3.0, enclosed=False, fixtures=0)
    return p


def ds_dairy() -> Piece:
    io = io_rec("dasri", "dairymen", ["camel_milk", "goat_milk", "salt"], ["laban", "samn", "milk"], "skin_churn",
                process=["couching_yard", "milk_room", "skin_churns", "cooling_channel", "samn_hearth", "jar_store",
                         "sale_sill"])
    p = new("ds_jabal_dairy", "dasri", "workshop", "Jabal dairy (laban and samn)", "dairy", DS_SRC + "; ds_jabal_dairy", io)
    R = (-5.0, -1.0, 5.0, 6.0)
    p.ground_slab(-5.1, -1.1, 5.1, 6.1, h=0.2)
    y = p.y0
    H1, H2 = 3.6, 3.05
    door = dict(kind="door", w=1.2, h=2.3, style="banded")
    specs = [("front", -2.6, door),
             ("front", -0.6, dict(kind="window", w=1.3, h=1.1, sill=0.9, shutters=True, arch="flat")),
             ("front", 2.6, dict(kind="window", grille=True)),
             ("back", -0.9, dict(kind="door", w=1.3, h=2.3, style="banded", inside=1.4)),
             ("left", 2.5, dict(kind="window", grille=True))]
    (ix0, iz0, ix1, iz1), top1 = jb_storey(p, R, H1, specs)
    jb_alfiz(p, R, "front", -2.6, door, top1)
    jb_awning(p, R, "front", -0.4, 1.8, y + 2.75)
    part_z(p, 0.6, iz0, iz1, H1 - 0.22, doors=[(1.2, dict(kind="door", w=1.0, h=2.3, out=-1, approach=1.3, inside=1.3))],
           t=0.3, role="qadad")
    y1 = top1
    st = stair(p, 3.95, 5.15, "-z", 0.9, y, y1, (0.75, iz0, ix1, iz1))
    jb_floor(p, (ix0, iz0, ix1, iz1), y1, holes=[st["hole"]])
    hx0, hz0, hx1, hz1 = st["hole"]
    p.balustrade((hx0, hz0 + 1.1), (hx0, hz1), y1) # open at the head: a wall ahead, one steps off sideways
    # milk room: skin churns on tripods, laban jars in the cooling channel, the sale sill
    for k in range(2):
        with p.fitting("skin churn"):
            cx, cz = -2.6, 0.6 + k * 1.5
            for j in range(3):
                a = j * 2 * PI / 3
                p.tube("timber", (cx + 0.5 * math.sin(a), y, cz + 0.5 * math.cos(a)), (cx, y + 1.7, cz), 0.03, n=4)
            p.tube("rope", (cx, y + 1.7, cz), (cx, y + 1.25, cz), 0.012, n=4)
            p.sphere("hide", (cx, y + 1.0, cz), 0.22, scale=(1.6, 0.8, 0.8), n=8)
            p._collide_box((cx, y + 0.85, cz), (0.9, 1.7, 0.9), None)
    with p.fitting("cooling channel"):
        p.box("basalt", (ix0 + 0.35, y + 0.1, 3.4), (0.6, 0.2, 2.8))
        p.box("pool", (ix0 + 0.35, y + 0.205, 3.4), (0.4, 0.01, 2.7), collide=False)
        for k in range(4):
            jb_jar(p, ix0 + 0.35, 2.3 + k * 0.72, y=y + 0.2, s=0.7)
    p.counter(-0.9, iz1 - 0.6, 1.6, 0.6, 0.95)
    p.room("milk_room", ix0, iz0, 0.45, iz1, y, y1 - 0.24, fixtures=1)
    # samn room: clarifying hearth with the copper pot, ghee jars, shelves
    with p.fitting("samn hearth"):
        p.box("basalt", (2.2, y + 0.3, iz0 + 0.6), (1.4, 0.6, 0.9))
        p.lathe("copper", [(0.0, 0.0), (0.3, 0.02), (0.36, 0.3), (0.32, 0.4), (0.0, 0.4)], 2.2, y + 0.6, iz0 + 0.6, n=12)
    p.fixture((2.2, y + 0.9, iz0 + 1.2), kind="hearth", floor_y=y, ceil_y=y1, rng=4.5, amp=0.6)
    jb_jars(p, 1.3, 3.4, n=3, along="z", s=0.8)
    p.shelves(2.4, iz1 - 0.25, 1.2, 0.35, 1.8, ry=PI, goods="jars", n=4)
    p.room("samn_room", 0.75, iz0, ix1, iz1, y, y1 - 0.24, fixtures=1)
    up = [("front", -2.6, dict(kind="window", sill=1.0)), ("front", 1.0, dict(kind="window", sill=1.0)),
          ("left", 2.5, dict(kind="window", sill=1.0))]
    _, top2, ys = jb_upper(p, R, y1, H2, up, mash=[("front", 1.0)])
    jb_jars(p, -4.2, 0.0, n=5, along="z", y=y1, s=0.9)
    jb_jars(p, -2.6, 0.0, n=3, along="x", y=y1, s=0.9)
    p.room("jar_store", ix0, iz0, ix1, iz1, y1, top2 - 0.02, fixtures=1)
    # couching yard behind: hobble posts with rings, trough, fodder
    yi = yard(p, (-5.0, -8.0, 5.0, -1.0), "front", h=2.8, gate=("back", 0.0, 2.6, 2.6))
    for xx in (-3.4, -1.0, 1.4, 3.4):
        p.cyl("basalt", xx, 0.0, -5.6, 0.13, 0.8, n=8)
        p.mb.add_torus("metal", 0.08, 0.015, n_maj=8, n_min=4, axis="z", offset=(xx, 0.7, -5.45))
    p.trough(-3.0, -7.0, 1.6, y=0.0)
    heap(p, "frond", 3.2, -6.9, 0.6, 5, y=0.0, seed=81, flat=0.4)
    p.room("couching_yard", yi[0], yi[1], yi[2], yi[3], 0.0, 2.8, enclosed=False, fixtures=0)
    return p


def ds_salt_pan_works() -> Piece:
    io = io_rec("dasri", "miners", ["brine", "labour"], ["salt", "halite_blocks", "gypsum"], "crystallising_pan",
                ruling="settlements/solta/PLAN.md (saqiya brine wells, concentrating ponds, crystallising pans, earth "
                       "bunds, salt ricks; 900 t salt and 400 t gypsum a year); openworld/catch-bowl/PLAN-SITES.md "
                       "(Salt al-Ban 1080,1428: pans raked in the cool months, halite sheds, loading yard); " + CENSUS,
                process=["saqiya_well", "concentrating_pond", "crystallising_pans", "salt_ricks", "halite_shed",
                         "tally_office", "loading_yard"])
    p = new("ds_salt_pan_works", "dasri", "workshop", "Salt-pan works (Solta / Salt al-Ban)", "salt_works",
            DS_SRC + "; ds_salt_pan_works (Solta / Salt al-Ban)", io, plan="ds_salt_pan_works")
    # halite shed (block cutting, bagging): banco on a rubble course, poles through the walls
    S = (-11.0, -9.0, -2.0, -3.0)
    p.ground_slab(-11.1, -9.1, -1.9, -2.9, h=0.2)
    y = p.y0
    sp = [("front", -6.5, dict(kind="door", w=1.8, h=2.4, style="banded")), ("front", -9.4, dict(kind="window", grille=True)),
          ("front", -3.6, dict(kind="window", grille=True)), ("back", -6.5, dict(kind="window", grille=True))]
    (ix0, iz0, ix1, iz1), top = jb_storey(p, S, 3.4, sp, role="banco", socle=False, band=False)
    skirt(p, S, 0.85, "rubble", sides_from(p, S, sp)[1])
    jb_roof(p, S, top, kerb_role="banco", shurfat=False)
    for k in range(12):
        p.mb.add_cylinder("timber", 0.06, 0.06, 0.5, n_seg=6, center=(-10.6 + k * 0.75, top - 0.15, -3.0 + 0.2),
                          rot=rot_x(PI / 2))
    with p.fitting("halite blocks"):
        for k in range(10):
            p.box("halite", (-10.0 + (k % 5) * 0.7, y + 0.2 + (k // 5) * 0.4, iz0 + 0.5), (0.62, 0.38, 0.5), chamfer=True,
                  collide=(k < 5))
    p.table(-8.6, -6.6, 2.0, 0.9, 0.8)
    p.box("halite", (-8.6, y + 0.98, -6.6), (0.8, 0.36, 0.5), chamfer=True, collide=False)
    p.box("metal", (-8.0, y + 0.85, -6.5), (0.6, 0.02, 0.08), collide=False)
    p.sacks(-4.4, iz0 + 0.4, 6)
    heap(p, "salt", -3.4, -4.4, 0.5, 6, seed=91, flat=0.6)
    p.room("halite_shed", ix0, iz0, ix1, iz1, y, top - 0.02, fixtures=2)
    # the tally office
    O = (-1.0, -9.0, 4.0, -5.0)
    p.ground_slab(-1.1, -9.1, 4.1, -4.9, h=0.2)
    op = [("front", 1.5, dict(kind="door", w=1.2, h=2.3, style="banded")), ("right", -7.0, dict(kind="window", grille=True))]
    (oix0, oiz0, oix1, oiz1), otop = jb_storey(p, O, 3.2, op, role="banco", socle=False, band=False)
    skirt(p, O, 0.85, "rubble", sides_from(p, O, op)[1])
    jb_roof(p, O, otop, kerb_role="banco", shurfat=False)
    p.desk(2.4, -8.0, 1.4, 0.7, ry=PI)
    p.shelves(oix0 + 0.25, -7.2, 1.6, 0.35, 1.8, ry=PI / 2, goods="ledgers", n=4)
    p.strongbox(3.0, oiz1 - 0.5, s=0.55)
    p.room("tally_office", oix0, oiz0, oix1, oiz1, y, otop - 0.02, fixtures=1)
    # the steelyard on its tripod by the office, camel loading blocks
    with p.fitting("steelyard"):
        for k in range(3):
            a = k * 2 * PI / 3
            p.tube("timber", (5.6 + 0.9 * math.sin(a), 0.0, -6.6 + 0.9 * math.cos(a)), (5.6, 2.8, -6.6), 0.05, n=5)
        p.box("bronze", (5.8, 2.6, -6.6), (1.4, 0.06, 0.06), collide=False)
        p.tube("rope", (6.3, 2.58, -6.6), (6.3, 1.02, -6.6), 0.012, n=4)
        p.box("plank", (6.3, 0.98, -6.6), (0.7, 0.04, 0.7), collide=False)
    for xx in (7.8, 9.4):
        p.box("rubble", (xx, 0.35, -7.6), (1.0, 0.7, 1.4), chamfer=True)
    # saqiya brine well -> concentrating pond -> crystallising pans (wet, crusting, crusted, raked) -> salt ricks
    with p.fitting("saqiya"):
        sx, sz = 8.8, -2.0
        p.lathe("rubble", [(1.3, 0.0), (1.3, 0.7), (1.0, 0.7), (1.0, 0.0)], sx, 0.0, sz, n=16)
        p.cyl("brine", sx, 0.55, sz, 1.0, 0.02, n=14, collide=False)
        p.mb.add_torus("timber", 1.1, 0.07, n_maj=20, n_min=5, axis="x", offset=(sx, 1.4, sz))
        for k in range(10):
            a = k * 2 * PI / 10
            p.box("pot", (sx, 1.4 + 1.1 * math.cos(a), sz + 1.1 * math.sin(a)), (0.25, 0.22, 0.22), collide=False)
        for s in (-1, 1):
            p.box("timber", (sx + s * 0.4, 1.3, sz), (0.16, 2.6, 0.2))
        p.cyl("timber", sx - 2.4, 0.0, sz, 0.14, 2.2, n=8)
        p.tube("timber", (sx - 2.4, 1.9, sz), (sx - 0.3, 1.5, sz), 0.07, n=6)
        p.tube("timber", (sx - 2.4, 1.9, sz), (sx - 5.0, 1.0, sz + 0.4), 0.06, n=6)
        p._collide_box((sx, 0.35, sz), (2.6, 0.7, 2.6), None)
    with p.fitting("channel"):
        p.box("rubble", (8.8, 0.1, 0.3), (0.5, 0.2, 2.6))
        p.box("brine", (8.8, 0.205, 0.3), (0.3, 0.01, 2.5), collide=False)

    def pan(x0, z0, x1, z1, fill):
        k = 0.3
        with p.fitting("pan"):
            for (cx, cz, sx_, sz_) in (((x0 + x1) / 2, z1 - k / 2, x1 - x0, k), ((x0 + x1) / 2, z0 + k / 2, x1 - x0, k),
                                       (x0 + k / 2, (z0 + z1) / 2, k, z1 - z0 - 2 * k),
                                       (x1 - k / 2, (z0 + z1) / 2, k, z1 - z0 - 2 * k)):
                p.box("banco", (cx, 0.15, cz), (sx_, 0.3, sz_))
            p.box(fill, ((x0 + x1) / 2, 0.08, (z0 + z1) / 2), (x1 - x0 - 2 * k, 0.04, z1 - z0 - 2 * k), collide=False)
    pan(6.6, 1.8, 11.0, 7.6, "brine")
    fills = ["brine", "pool", "salt", "salt", "brine", "salt", "salt", "pool"]
    for k in range(8):
        cx = -10.6 + (k % 4) * 3.9
        cz = 1.0 + (k // 4) * 3.4
        pan(cx, cz, cx + 3.6, cz + 3.1, fills[k])
        if fills[k] == "salt" and k % 2 == 0:
            heap(p, "salt", cx + 1.8, cz + 1.5, 0.5, 5, y=0.1, seed=100 + k, flat=0.6)
    for k, rx in enumerate((-9.4, -4.6, -0.4, 3.0)):
        with p.fitting("salt rick"):
            p.lathe("salt", [(1.0, 0.0), (0.7, 0.8), (0.15, 1.5), (0.0, 1.55)], rx, 0.0, -1.2, n=14)
            p._collide_box((rx, 0.6, -1.2), (1.8, 1.2, 1.8), None)
    with p.fitting("rakes"):
        for k in range(3):
            p.tube("timber", (5.0 + k * 0.3, 0.02, 0.3), (5.8 + k * 0.3, 2.0, 0.1), 0.025, n=4)
            p.box("plank", (5.8 + k * 0.3, 2.0, 0.1), (0.45, 0.12, 0.04), collide=False)
    # workers' shade: palm fronds on poles
    for xx in (-1.0, 2.6):
        for zz in (8.6, 10.4):
            p.cyl("palm", xx, 0.0, zz, 0.08, 2.6, n=6)
    p.box("frond", (0.8, 2.66, 9.5), (4.2, 0.08, 2.4), collide=False)
    p.rug(0.8, 9.5, 2.6, 1.4, y=0.0)
    jb_jars(p, -0.6, 9.0, n=2, along="x", y=0.0, s=0.8)
    p.room("pans", -11.0, -2.6, 11.0, 8.2, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    return [km_hero_hall(), km_kiva(), km_corral_smoke(), km_craft_yard(), km_granary_terrace(), km_watch_gate(),
            tg_nitre_works(), tg_rare_earth_leach(), tg_bookman_hall(),
            ds_butcher(), ds_smithy(), ds_tannery(), ds_mezcal_still(), ds_customs_gate(), ds_barracks(), ds_school(),
            ds_funerary_court(), ds_date_orchard(), ds_dairy(), ds_salt_pan_works()]


NEED_ROOMS = {
    "km-hero-hall": ("hall", "mask_house"), "km-kiva": ("kiva",), "km-corral-smoke": ("smokehouse", "pen", "work_yard"),
    "km-craft-yard": ("grinding_room", "carving_room", "yard"),
    "km-granary-terrace": ("melon_store", "fat_store", "dung_store", "keeper_cell"),
    "km-watch-gate": ("passage", "guard_left", "guard_right", "lookout_hall"),
    "tg-nitre-works": ("earth_gallery", "leaching_hall", "boiling_room"),
    "tg-rare-earth-leach": ("ore_room", "leach_cell", "finishing_room"),
    "tg-bookman-hall": ("foyer", "hall", "vault", "copy_room"),
    "ds_jabal_butcher": ("shop", "killing_room", "drying_room", "slaughter_yard"),
    "ds_jabal_smithy": ("forge_hall", "ware_store"), "ds_jabal_tannery": ("beam_house", "leather_store", "pit_yard"),
    "ds_jabal_mezcal_still": ("still_hall", "cask_loft", "yard"),
    "ds_jabal_customs_gate": ("passage", "toll_office", "guardroom", "bridge_room"),
    "ds_jabal_barracks": ("mess", "armoury", "dormitory"), "ds_jabal_school": ("kuttab", "star_room", "mafraj"),
    "ds_jabal_funerary_court": ("qubba", "ghusl_room", "sabil", "court"),
    "ds_jabal_date_orchard": ("packing_shed", "madbasa", "garden"),
    "ds_jabal_dairy": ("milk_room", "samn_room", "jar_store", "couching_yard"),
    "ds_salt_pan_works": ("halite_shed", "tally_office", "pans"),
}


def check(pieces, meta_path: Path) -> None:
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert len(doors) >= 1, f"{p.key}: no door"
        for d_ in doors:
            assert d_["h"] >= 2.2 - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in NEED_ROOMS[p.key]:
            assert need in names, f"{p.key}: no {need} room"
        assert pm["native"] and pm["venue"] == p.venue, p.key
        if p.venue == "workshop":
            assert pm.get("io", {}).get("inputs"), p.key
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes {pm.get('laneDropped')}"
        print(f"  ok {p.key} ({pm['culture']}, {pm['venue']}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, "
              f"{len(doors)} doors, {len(names)} rooms, lane moves {len(pm.get('laneMoved', []))}")


if __name__ == "__main__":
    bad = [f"{c}.{r}: {m[0]}" for c, roles in MATS.items() for r, m in roles.items() if not K.lib_ok(m[0])]
    assert not bad, f"library folders the baker cannot use: {bad}"
    ps = build()
    if "--dry" in sys.argv:
        tot = 0
        for p in ps:
            c = p.compile()
            m = c["meta"]
            tris = sum(len(x["idx"]) // 3 for x in c["prims"])
            tot += tris
            first = next((q for q in p.portals if q["kind"] == "door"), None)
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {tris} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"moved {[x if isinstance(x, str) else x.get('name', x) for x in m.get('laneMoved', [])]} "
                  f"dropped {m.get('laneDropped', [])}; first door walkTo {first and first['walkTo']} "
                  f"ib {m['lighting']['interiorBox']}")
        print(f"  total {tot} tris")
        sys.exit(0)
    glb, meta = K.write_pack(PACK, ps, title="Trades: Kimr hero hall, kiva, korl and smokehouse, craft yard, store "
                                             "terrace, watch gate; Tungang saltpeter works, rare-earth batch room, "
                                             "Bookmen's hall; Dasri Jabal butcher, smithy, tannery, mezcal still, toll "
                                             "gate, barracks, kuttab, funerary court, date garden, dairy, salt-pan works",
                             culture="mixed")
    check(ps, meta)
    print(f"{PACK} OK")
