#!/usr/bin/env python3
"""Tests for tools/check_botany.py (harvest tag extraction, classification, and census)."""
import os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import check_botany

fails = []

def check(name, ok, detail=''):
    print(('PASS  ' if ok else 'FAIL  ') + name + (': ' + str(detail)[:400] if detail and not ok else ''))
    if not ok:
        fails.append(name)


def test_parser_and_classification():
    # Test HV parsing
    hv = check_botany.parse_hv("'timber', ['fruit'], true, 'healing resin and firewood', 'pod'")
    check("parse_hv wood", hv['wood'] == 'timber', hv['wood'])
    check("parse_hv edible", hv['edible'] == "['fruit']", hv['edible'])
    check("parse_hv medicinal", hv['medicinal'] is True, hv['medicinal'])
    check("parse_hv fruit", hv['fruit'] == 'pod', hv['fruit'])

    # Test classification & botanical economic wiring
    cls = check_botany.classify_species({'key': 'shipoak', 'name': 'Ship oak', 'biome': 'crook', 'harvest': hv})
    check("classify medicinal", cls['is_medicinal'] is True)
    check("classify fuel", cls['is_fuel'] is True)
    check("classify edible", cls['is_edible'] is True)
    check("classify misc resin", 'adhesives_resins' in cls['misc_domains'], cls['misc_domains'])
    check("classify economic_roles wired", 'timber' in cls['economic_roles'] and 'ship-timber' in cls['economic_roles'], cls['economic_roles'])
    check("classify trade_goods wired", 'timber' in cls['trade_goods'] and 'ship-timber' in cls['trade_goods'] and 'medicine' in cls['trade_goods'], cls['trade_goods'])
    check("classify cargo_props wired", 'naval_spar_ship_timber_cradle' in cls['cargo_props'], cls['cargo_props'])
    check("classify production_chains wired", 'shipyard_hulls' in cls['production_chains'] and 'apothecary_medicine' in cls['production_chains'], cls['production_chains'])

    # Test phytomining & kelp potash specialty chains
    ni_cls = check_botany.classify_species({'key': 'pycnandra', 'name': 'Pycnandra nickel-sap tree', 'biome': 'farside', 'harvest': {'wood': 'timber', 'edible': '[]', 'medicinal': False, 'notes': 'blue-green hyperaccumulator nickel sap burned to bio-ore ash for paktong'}})
    check("pycnandra maps to nickel & phytomining_paktong", 'nickel' in ni_cls['trade_goods'] and 'phytomining_paktong' in ni_cls['production_chains'], ni_cls)
    kelp_cls = check_botany.classify_species({'key': 'wineweed', 'name': 'Wineweed kelp', 'biome': 'farside', 'harvest': {'wood': 'none', 'edible': '[]', 'medicinal': False, 'notes': 'burned in kelp kilns for potash and soda ash for glassmakers'}})
    check("kelp maps to potash & kelp_glass_optics", 'potash' in kelp_cls['trade_goods'] and 'kelp_glass_optics' in kelp_cls['production_chains'], kelp_cls)


def test_census_load():
    census = check_botany.load_census()
    check("census file exists and loads", census is not None and len(census) > 0)
    biomes = set(p['biome'] for p in census)
    check("census has biomes", len(biomes) >= 40, f"found {len(biomes)} biomes")
    
    # Check hyperjungle species presence
    hj = [p for p in census if p['biome'] == 'hyperjungle']
    check("hyperjungle in census", len(hj) >= 10, f"found {len(hj)}")


def test_biome_scan():
    hj_plants = check_botany.scan_biome('biomes/hyperjungle')
    check("scan_biome hyperjungle returns species", len(hj_plants) >= 25, f"found {len(hj_plants)}")
    keys = {p['key'] for p in hj_plants}
    check("hyperjungle has prismgum", 'prismgum' in keys)
    check("hyperjungle has savage/north species", 'bloodwood' in keys and 'armourpalm' in keys)

    hearths_plants = check_botany.scan_biome('biomes/hearths')
    check("hearths scanned", len(hearths_plants) >= 10, f"found {len(hearths_plants)}")
    gills_plants = check_botany.scan_biome('biomes/gills')
    check("gills scanned", len(gills_plants) >= 9, f"found {len(gills_plants)}")
    lx_plants = check_botany.scan_biome('biomes/leucoxene')
    check("godot-native leucoxene scanned", len(lx_plants) >= 8, f"found {len(lx_plants)}")

    all_plants = check_botany.scan_all_biomes()
    recorded = check_botany.load_census()
    check("census in step with scan_all_biomes", all_plants == recorded, f"scan={len(all_plants)} vs census={len(recorded or [])}")

    trade_dir = os.path.join(ROOT, 'godot', 'data', 'props', 'trade')
    missing_roles = [p['key'] for p in all_plants if not p.get('economic_roles') or not p.get('trade_goods') or not p.get('cargo_props') or not p.get('production_chains')]
    check("every census plant has economic_roles, trade_goods, cargo_props & production_chains", len(missing_roles) == 0, missing_roles[:8])
    missing_glbs = sorted({cp for p in all_plants for cp in p.get('cargo_props', []) if not os.path.isfile(os.path.join(trade_dir, cp + '.glb'))})
    check("every botanical cargo_prop resolves to a real .glb in godot/data/props/trade/", len(missing_glbs) == 0, missing_glbs)


def main():
    test_parser_and_classification()
    test_census_load()
    test_biome_scan()
    if fails:
        print(f"\n{len(fails)} tests failed:")
        for f in fails:
            print(f"  {f}")
        return 1
    print("\nAll check_botany tests passed.")
    return 0


if __name__ == '__main__':
    sys.exit(main())
