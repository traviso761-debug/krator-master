#!/usr/bin/env python3
"""Additive, non-destructive intake pipeline for all 2026-11-29 Meshy arms & shields
from Downloads (Batch 1: 25 items + Batch 2: 37+ items).

Writes ONLY:
  - pieces/props/msh_*.glb (only newly ingested Batch 1 + Batch 2 IDs)
  - dist/thumbs/props/msh_*.png (256x256 RGBA)
  - tools/garments/cultures/new_meshy_props_manifest.json (combined Batch 1 + Batch 2)
  - Contact sheets for Batch 1 and Batch 2 (front + side + [0,0,0] grip crosshair)

Does NOT modify data/props.json, kit.json, peoples.json, src/*, dist/*.html, or build outputs.
"""
import io
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(HERE, 'tools'))
import glbio
from import_arms import (
    FLIP,
    rot_x,
    rot_y,
    rot_z,
    submesh,
    connected_components_tris,
    make_handle_strap_mesh,
    orient_and_place,
    write_prop_glb,
)

DL = r'C:\Users\travi\Downloads'
OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_THUMBS = os.path.join(HERE, 'dist', 'thumbs', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'new_meshy_props_manifest.json')
CONTACT_SHEET_B1 = r'C:\Users\travi\.gemini\antigravity\brain\90fc1231-0f9f-4770-9ae3-2ed1dc1add67\scratch\new_meshy_arms_contact_sheet.png'
CONTACT_SHEET_B2 = r'C:\Users\travi\.gemini\antigravity\brain\90fc1231-0f9f-4770-9ae3-2ed1dc1add67\scratch\new_meshy_arms_batch2_sheet.png'


# Tuple layout:
# (batch, filename, pid, label, kind, length, people, culture_label, subset, sheath_id, for_weapon, opts_dict)
MESHY_ITEMS = [
    # ==================== BATCH 1 (25 items) ====================
    # 1. Iziz Talia (9 items)
    (1, 'Meshy_AI_iziz_talia_scutum_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_scutum', 'Iziz Talia Scutum', 'shield', 1.02,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, {}),
    (1, 'Meshy_AI_iziz_talia_oval_shield_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_oval_shield', 'Iziz Talia Oval Shield', 'shield', 0.92,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, {}),
    (1, 'Meshy_AI_iziz_talia_clipeus_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_clipeus', 'Iziz Talia Clipeus', 'shield', 0.86,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, {}),
    (1, 'Meshy_AI_iziz_talia_buckler_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_buckler', 'Iziz Talia Buckler', 'shield', 0.62,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, {}),
    (1, 'Meshy_AI_iziz_talia_baton_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_baton', 'Iziz Talia Baton', 'mace', 0.78,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, {}),
    (1, 'Meshy_AI_iziz_talia_pugio_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_pugio', 'Iziz Talia Pugio', 'dagger', 0.46,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', 'msh_iziz_talia_pugio_scabbard', None, {}),
    (1, 'Meshy_AI_iziz_talia_pugio_scabbard_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_pugio_scabbard', 'Iziz Talia Pugio Scabbard', 'sheath', 0.40,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, 'msh_iziz_talia_pugio', {}),
    (1, 'Meshy_AI_iziz_talia_spatha_scabbard_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_spatha_scabbard', 'Iziz Talia Spatha Scabbard', 'sheath', 0.82,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, 'msh_iziz_talia_spatha', {}),
    (1, 'Meshy_AI_iziz_talia_pilum_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_pilum', 'Iziz Talia Pilum', 'spear', 1.95,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, {}),

    # 2. Voth Drum Batch 1 (7 items)
    (1, 'Meshy_AI_voth_drum_rail_sword_base_20261129_image-to-3d-texture.glb',
     'msh_voth_drum_rail_sword', 'Voth Drum Rail Sword', 'sword', 0.98,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', 'msh_voth_drum_rail_sword_scabbard', None, {}),
    (1, 'Meshy_AI_voth_drum_rail_sword_scabbard_base_20261129_image-to-3d-texture.glb',
     'msh_voth_drum_rail_sword_scabbard', 'Voth Drum Rail Sword Scabbard', 'sheath', 0.82,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, 'msh_voth_drum_rail_sword', {}),
    (1, 'Meshy_AI_voth_drum_barrel_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_barrel_shield', 'Voth Drum Barrel Shield', 'shield', 0.90,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, {}),
    (1, 'Meshy_AI_voth_drum_panel_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_panel_shield', 'Voth Drum Panel Shield', 'shield', 0.92,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, {}),
    (1, 'Meshy_AI_voth_drum_tower_panel_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_tower_panel_shield', 'Voth Drum Tower Panel Shield', 'shield', 1.06,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, {}),
    (1, 'Meshy_AI_voth_drum_door_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_door_shield', 'Voth Drum Door Shield', 'shield', 1.04,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, {}),
    (1, 'Meshy_AI_voth_drum_hubcap_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_hubcap_shield', 'Voth Drum Hubcap Shield', 'shield', 0.74,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, {}),

    # 3. Voth Elegant Batch 1 (9 items)
    (1, 'Meshy_AI_voth_elegant_kilij_20261129_texture_remesh_tri.glb',
     'msh_voth_elegant_kilij', 'Voth Elegant Kilij', 'scimitar', 0.96,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', 'msh_voth_elegant_kilij_scabbard', None, {'grip_dy': 0.032}),
    (1, 'Meshy_AI_voth_elegant_kilij_scabbard_20261129_texture_remesh_tri.glb',
     'msh_voth_elegant_kilij_scabbard', 'Voth Elegant Kilij Scabbard', 'sheath', 0.80,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, 'msh_voth_elegant_kilij', {}),
    (1, 'Meshy_AI_voth_elegant_sword_base_20261129_image-to-3d-texture.glb',
     'msh_voth_elegant_sword', 'Voth Elegant Sword', 'sword', 0.98,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', 'msh_voth_elegant_sword_scabbard', None, {}),
    (1, 'Meshy_AI_voth_elegant_sword_scabbard_base_20261129_image-to-3d-texture.glb',
     'msh_voth_elegant_sword_scabbard', 'Voth Elegant Sword Scabbard', 'sheath', 0.82,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, 'msh_voth_elegant_sword', {}),
    (1, 'Meshy_AI_voth_elegant_spear_base_20261129_image-to-3d-texture.glb',
     'msh_voth_elegant_spear', 'Voth Elegant Spear', 'spear', 1.98,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, {}),
    (1, 'Meshy_AI_voth_elegant_composite_bow_base_20261129_image-to-3d-texture.glb',
     'msh_voth_elegant_composite_bow', 'Voth Elegant Composite Bow', 'bow', 1.44,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, {}),
    (1, 'Meshy_AI_voth_elegant_rectangu_1129112415_texture.glb',
     'msh_voth_elegant_rectangular_shield', 'Voth Elegant Rectangular Shield', 'shield', 0.96,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, {}),
    (1, 'voth_elegant_oval_shi.glb',
     'msh_voth_elegant_oval_shield', 'Voth Elegant Oval Shield', 'shield', 0.92,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, {}),
    (1, 'voth_elegant_kalkan.glb',
     'msh_voth_elegant_kalkan', 'Voth Elegant Kalkan', 'shield', 0.78,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, {}),

    # ==================== BATCH 2 (37+ items) ====================
    # 4. Iziz Talia Batch 2 (3 items)
    (2, 'Meshy_AI_iziz_talia_spatha_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_spatha', 'Iziz Talia Spatha', 'sword', 0.96,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', 'msh_iziz_talia_spatha_scabbard', None, {}),
    (2, 'Meshy_AI_iziz_talia_gladius_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_gladius', 'Iziz Talia Gladius', 'sword', 0.76,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, {}),
    (2, 'Meshy_AI_iziz_talia_tower_shield_20261129_texture_remesh_tri.glb',
     'msh_iziz_talia_tower_shield', 'Iziz Talia Tower Shield', 'shield', 1.05,
     'izani', 'Izani (Talia March)', 'Talia Highland Legion', None, None, {}),

    # 5. Voth Elegant Batch 2 (2 items)
    (2, 'Meshy_AI_voth_elegant_buckler_20261129_texture_remesh_tri.glb',
     'msh_voth_elegant_buckler', 'Voth Elegant Buckler', 'shield', 0.48,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, {}),
    (2, 'Meshy_AI_voth_elegant_tower_shield_20261129_texture_remesh_tri.glb',
     'msh_voth_elegant_tower_shield', 'Voth Elegant Tower Shield', 'shield', 1.06,
     'chichani', 'Chichani (Voth)', 'Vothic Court Panoply', None, None, {}),

    # 6. Voth Drum Batch 2 (2 items)
    (2, 'Meshy_AI_voth_drum_curved_blade_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_curved_blade', 'Voth Drum Curved Blade', 'scimitar', 0.94,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, {}),
    (2, 'Meshy_AI_voth_drum_signpost_staff_20261129_texture_remesh_tri.glb',
     'msh_voth_drum_signpost_staff', 'Voth Drum Signpost Staff', 'spear', 1.92,
     'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms', None, None, {}),

    # 7. Andaru / Throne Ash-Nomads (10 items)
    (2, 'Meshy_AI_ash_nomads_crescent_blade_20261129_texture.glb',
     'msh_ash_nomad_crescent_blade', 'Ash-Nomad Crescent Blade', 'scimitar', 0.92,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', 'msh_ash_nomad_scabbard', None, {'rot_y_180': True}),
    (2, 'Meshy_AI_ash_nomads_obsidian_blade_20261129_texture.glb',
     'msh_ash_nomad_obsidian_blade', 'Ash-Nomad Obsidian Blade', 'sword', 0.94,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, None, {}),
    (2, 'Meshy_AI_ash_nomads_ash_hatchet_20261129_texture.glb',
     'msh_ash_nomad_hatchet', 'Ash-Nomad Hatchet', 'axe', 0.78,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, None, {}),
    (2, 'ash_nomads_herding_st.glb',
     'msh_ash_nomad_herding_staff', 'Ash-Nomad Herding Staff', 'spear', 1.90,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, None, {}),
    (2, 'ash_nomads_scabbard.glb',
     'msh_ash_nomad_scabbard', 'Ash-Nomad Scabbard', 'sheath', 0.86,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, 'msh_ash_nomad_crescent_blade', {}),
    (2, 'ash_nomads_curved_shi.glb',
     'msh_ash_nomad_curved_shield', 'Ash-Nomad Scarab Curved Shield', 'shield', 0.92,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, None, {}),
    (2, 'ash_nomads_oval_shell.glb',
     'msh_ash_nomad_oval_shell_shield', 'Ash-Nomad Oval Shell Shield', 'shield', 0.92,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, None, {}),
    (2, 'ash_nomads_round_shie.glb',
     'msh_ash_nomad_round_shield', 'Ash-Nomad Round Shield', 'shield', 0.84,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, None, {}),
    (2, 'ash_nomads_buckler.glb',
     'msh_ash_nomad_buckler', 'Ash-Nomad Buckler', 'shield', 0.58,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, None, {}),
    (2, 'ash_nomads_tall_panel.glb',
     'msh_ash_nomad_tall_panel_shield', 'Ash-Nomad Tall Panel Shield', 'shield', 1.04,
     'andaru', 'Andaru (Throne Ash-Nomads)', 'Throne Ash-Nomad Arms', None, None, {}),

    # 8. Beast Riders / Hyperjungle (10 items — woven rattan, jungle fern fronds, bark, bone/seed tassels)
    (2, 'jungle_straight_prop.glb',
     'msh_jungle_straight_sword', 'Hyperjungle Vine-Hilt Straight Sword', 'sword', 0.92,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', 'msh_jungle_scabbard', None, {}),
    (2, 'jungle_scabbard.glb',
     'msh_jungle_scabbard', 'Hyperjungle Woven Bark Scabbard', 'sheath', 0.80,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, 'msh_jungle_straight_sword', {}),
    (2, 'jungle_machete_prop.glb',
     'msh_jungle_machete', 'Hyperjungle Canopy Machete', 'scimitar', 0.82,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, None, {}),
    (2, 'jungle_hatchet_prop.glb',
     'msh_jungle_hatchet', 'Hyperjungle Vine-Lashed Hatchet', 'axe', 0.76,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, None, {}),
    (2, 'jungle_baton.glb',
     'msh_jungle_baton', 'Hyperjungle Ironwood Baton', 'mace', 0.78,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, None, {'flip_y': True}),
    (2, 'jungle_staff.glb',
     'msh_jungle_staff', 'Hyperjungle Canopy Staff', 'spear', 1.90,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, None, {}),
    (2, 'jungle_woven_shield.glb',
     'msh_jungle_woven_shield', 'Hyperjungle Woven Rattan Shield', 'shield', 0.84,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, None, {}),
    (2, 'jungle_bark_shield.glb',
     'msh_jungle_bark_shield', 'Hyperjungle Bark & Frond Shield', 'shield', 0.92,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, None, {}),
    (2, 'jungle_curved_shield.glb',
     'msh_jungle_curved_shield', 'Hyperjungle Curved Parrying Shield', 'shield', 0.92,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, None, {'extra_rx': 90.0}),
    (2, 'jungle_leaf_panel_shi.glb',
     'msh_jungle_leaf_panel_shield', 'Hyperjungle Leaf-Panel Shield', 'shield', 0.98,
     'beast_riders', 'Beast Riders (Hyperjungle)', 'Hyperjungle Canopy Arms', None, None, {}),

    # 9. Dasri Confederacy / Jabal Juss Chevron (6 items — Sana'a tower-house, qamariya roundels & polychrome juss chevrons)
    (2, 'chevron_composite_bow.glb',
     'msh_chevron_composite_bow', 'Dasri Juss-Chevron Composite Bow', 'bow', 1.42,
     'dasri', 'Dasri Confederacy', 'Jabal Juss Chevron Arms', None, None, {}),
    (2, 'chevron_mace.glb',
     'msh_chevron_mace', 'Dasri Juss-Chevron Flanged Mace', 'mace', 0.86,
     'dasri', 'Dasri Confederacy', 'Jabal Juss Chevron Arms', None, None, {}),
    (2, 'chevron_spear.glb',
     'msh_chevron_spear', 'Dasri Juss-Chevron Spear', 'spear', 1.94,
     'dasri', 'Dasri Confederacy', 'Jabal Juss Chevron Arms', None, None, {}),
    (2, 'chevron_straight_swor.glb',
     'msh_chevron_straight_sword', 'Dasri Juss-Chevron Straight Sword', 'sword', 0.96,
     'dasri', 'Dasri Confederacy', 'Jabal Juss Chevron Arms', 'msh_chevron_scabbard', None, {}),
    (2, 'chevron_scabbard.glb',
     'msh_chevron_scabbard', 'Dasri Juss-Chevron Scabbard', 'sheath', 0.82,
     'dasri', 'Dasri Confederacy', 'Jabal Juss Chevron Arms', None, 'msh_chevron_straight_sword', {}),
    (2, 'chevron_curved_saber.glb',
     'msh_chevron_curved_saber', 'Dasri Juss-Chevron Curved Saber', 'scimitar', 0.95,
     'dasri', 'Dasri Confederacy', 'Jabal Juss Chevron Arms', None, None, {'rot_y_180': True}),

    # 10. Tungangs / Line Salvage Shields & Tools (9 items)
    (2, 'tungangs_drill_hub_sh.glb',
     'msh_tungang_drill_hub_shield', 'Tungang Drill-Hub Buckler Shield', 'shield', 0.80,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {}),
    (2, 'tungangs_mesh_shield.glb',
     'msh_tungang_mesh_shield', 'Tungang Wire-Mesh Viewport Shield', 'shield', 0.98,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {'extra_rx': -90.0}),
    (2, 'tungangs_mine_door_sh.glb',
     'msh_tungang_mine_door_shield', 'Tungang Mine-Door Pavise Shield', 'shield', 1.04,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {}),
    (2, 'tungangs_timber_rail_.glb',
     'msh_tungang_timber_rail_shield', 'Tungang Timber-Rail Mantlet Shield', 'shield', 1.06,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {}),
    (2, 'tungangs_mining_pick.glb',
     'msh_tungang_mining_pick', 'Tungang Heavy Line-Mining Pickaxe', 'axe', 0.94,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {}),
    (2, 'tungangs_mining_hamme.glb',
     'msh_tungang_mining_hammer', 'Tungang Sledge & Ballast Hammer', 'mace', 0.92,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {}),
    (2, 'tungangs_wedge.glb',
     'msh_tungang_splitting_wedge', 'Tungang Rock-Splitting Gad Club', 'mace', 0.68,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {}),
    (2, 'tungangs_pry_bar.glb',
     'msh_tungang_pry_bar', 'Tungang Heavy Track-Wrecking Prybar', 'mace', 0.90,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {}),
    (2, 'tungangs_lamp_staff.glb',
     'msh_tungang_lamp_staff', 'Tungang Caged Tunnel-Lamp Staff', 'spear', 1.88,
     'tungang', 'Tungangs', 'Tungang Line Salvage', None, None, {}),
]


def encode_textures_hq(rig):
    """Encode PBR textures cleanly from Meshy source GLB."""
    src = rig.material
    pbr = src.get('pbrMetallicRoughness', {})
    blobs = {}

    def enc(ti, px, q=86):
        img = glbio.image(rig, ti).convert('RGB')
        if max(img.size) > px:
            img = img.resize((px, px), Image.LANCZOS)
        out = io.BytesIO()
        img.save(out, 'JPEG', quality=q)
        return out.getvalue(), img

    base_img = None
    if 'baseColorTexture' in pbr:
        blobs['base'], base_img = enc(pbr['baseColorTexture']['index'], 1024, 86)
    if 'metallicRoughnessTexture' in pbr:
        blobs['mr'], _ = enc(pbr['metallicRoughnessTexture']['index'], 512, 85)
    if 'normalTexture' in src:
        blobs['nrm'], _ = enc(src['normalTexture']['index'], 512, 85)
    blobs['metallicFactor'] = pbr.get('metallicFactor', 1.0)
    blobs['roughnessFactor'] = pbr.get('roughnessFactor', 1.0)
    blobs['baseColorFactor'] = pbr.get('baseColorFactor', [0.8, 0.8, 0.8, 1.0])
    blobs['base_pil'] = base_img
    return blobs


def decimate_adaptive_uv(pos, nrm, uv, tri, target_tris=4200):
    """Adaptive UV-preserving vertex-clustering decimator scaling voxel size by surface area."""
    if len(tri) <= target_tris:
        return pos, nrm, uv, tri

    p_min = pos.min(axis=0)
    exts = np.ptp(pos, axis=0)
    span = float(np.max(exts))
    s_exts = np.sort(exts)
    approx_area = max(1e-6, 2.0 * (s_exts[2] * s_exts[1] + s_exts[2] * s_exts[0] + s_exts[1] * s_exts[0]))
    cell_lo = span / 950.0
    cell_hi = span / 18.0
    cell_size = float(np.clip(math.sqrt(approx_area / float(target_tris * 0.9)), cell_lo, cell_hi))

    best = None
    best_err = 1e18

    for _ in range(10):
        q = np.floor((pos - p_min) / cell_size).astype(np.int64)
        q = np.clip(q, 0, 1020)
        uv_bin = np.floor(np.clip(uv, 0.0, 1.0) * 31.0).astype(np.int64)
        key = ((q[:, 0] * 1024 + q[:, 1]) * 1024 + q[:, 2]) * 1024 + (uv_bin[:, 0] * 32 + uv_bin[:, 1])
        u_keys, first_v, inv = np.unique(key, return_index=True, return_inverse=True)
        n_c = len(u_keys)
        counts = np.maximum(np.bincount(inv, minlength=n_c), 1)
        c_nrm = np.column_stack([np.bincount(inv, nrm[:, k], minlength=n_c) / counts for k in range(3)])
        c_nrm /= np.maximum(np.linalg.norm(c_nrm, axis=1, keepdims=True), 1e-9)
        c_uv = np.column_stack([np.bincount(inv, uv[:, k], minlength=n_c) / counts for k in range(2)]).astype(np.float32)

        q_key = (q[:, 0] * 1024 + q[:, 1]) * 1024 + q[:, 2]
        _, q_inv = np.unique(q_key, return_inverse=True)
        q_counts = np.maximum(np.bincount(q_inv), 1)
        q_pos = np.column_stack([np.bincount(q_inv, pos[:, k]) / q_counts for k in range(3)])
        c_pos = q_pos[q_inv[first_v]]

        tc = inv[tri]
        tq = q_inv[tri]
        non_deg = (tq[:, 0] != tq[:, 1]) & (tq[:, 1] != tq[:, 2]) & (tq[:, 2] != tq[:, 0])
        tc_nd = tc[non_deg]
        tq_nd = np.sort(tq[non_deg], axis=1)
        _, u_t = np.unique(tq_nd, axis=0, return_index=True)
        final_tri = tc_nd[np.sort(u_t)]
        n_t = len(final_tri)

        err = abs(n_t - target_tris)
        if n_t >= 400 and err < best_err:
            best_err = err
            best = (c_pos, c_nrm, c_uv, final_tri)

        if int(target_tris * 0.78) <= n_t <= int(target_tris * 1.25):
            best = (c_pos, c_nrm, c_uv, final_tri)
            break
        if n_t > target_tris:
            cell_lo = cell_size
            cell_size = 0.5 * (cell_size + cell_hi) if cell_hi < span / 19.0 else min(cell_hi, cell_size * math.sqrt(n_t / float(target_tris)))
        else:
            cell_hi = cell_size
            cell_size = max(cell_lo, cell_size * max(0.55, math.sqrt(max(n_t, 50) / float(target_tris))))

    c_pos, c_nrm, c_uv, final_tri = best
    used_c, final_tri = np.unique(final_tri, return_inverse=True)
    final_tri = final_tri.reshape(-1, 3)
    return c_pos[used_c], c_nrm[used_c], c_uv[used_c], final_tri


def strip_meshy_bowstring_and_arrows(P, N, UV, T):
    """Separate any detached arrow (>=150 tris), drop tiny detached string rods (<150 tris),
    and strip any welded static molded bowstring chord bridging across the middle of the bow."""
    extracted_arrow = None
    comps = connected_components_tris(P, T, min_tris=1)
    if len(comps) > 1:
        comps.sort(key=lambda c: -len(c))
        if len(comps[1]) >= 150:
            amask = np.zeros(len(T), dtype=bool)
            amask[comps[1]] = True
            extracted_arrow = submesh(P, N, UV, T, amask)
        # Keep only main bow stave component (drops 20-100 tri detached string rods automatically!)
        tmask = np.zeros(len(T), dtype=bool)
        tmask[comps[0]] = True
        P, N, UV, T = submesh(P, N, UV, T, tmask)

    # Also strip any welded static bowstring cylinder bridging across the inner 76% of the bow span:
    # Align temp copy to [thin, mid(bend), long(limb)] to detect string chord cleanly.
    exts = np.ptp(P, axis=0)
    order = np.argsort(exts)  # [thin, bend, limb]
    limb_ax, bend_ax, thin_ax = int(order[2]), int(order[1]), int(order[0])
    p_mid = 0.5 * (P.min(0) + P.max(0))
    P_c = P - p_mid
    half_L = 0.5 * float(exts[limb_ax])
    bend_span = float(exts[bend_ax])
    thin_span = float(exts[thin_ax])

    # Determine which sign of bend_ax the tips curve toward (string side) vs riser belly
    riser_m = np.abs(P_c[:, limb_ax]) < 0.14 * half_L
    tips_m = np.abs(P_c[:, limb_ax]) > 0.78 * half_L
    if riser_m.any() and tips_m.any():
        riser_b = float(np.median(P_c[riser_m, bend_ax]))
        tips_b = float(np.median(P_c[tips_m, bend_ax]))
        str_sgn = 1.0 if tips_b > riser_b else -1.0
        # Project bend coordinate so + is toward string side relative to riser median
        tc = P_c[T].mean(axis=1)
        b_rel = (tc[:, bend_ax] - riser_b) * str_sgn
        # Riser wood stays near b_rel <= 0.28 * bend_span across inner 78% of limb span;
        # a welded Meshy string sits isolated out at b_rel > 0.42 * bend_span and thin near 0.
        static_str = (
            (np.abs(tc[:, limb_ax]) < 0.80 * half_L)
            & (b_rel > 0.42 * bend_span)
            & (np.abs(tc[:, thin_ax]) < 0.28 * max(thin_span, 0.02))
        )
        if static_str.any():
            P, N, UV, T = submesh(P, N, UV, T, ~static_str)

    return P, N, UV, T, extracted_arrow


def orient_shield_upright(P, N, UV, T, length, extra_rx_deg=0.0):
    """Orient standalone Meshy shield so front face (+Z in Meshy) faces -X (outward from LeftHand forearm),
    Meshy +Y (world up) maps to -Y in LeftHand grip frame (upright in world space), and seat grip behind front wall."""
    P = P.copy()
    N = N.copy()
    P -= 0.5 * (P.min(0) + P.max(0))

    # In Meshy raw GLB, Z is front-to-back axis (+Z front artwork) and +Y is world UP.
    exts = [np.ptp(P[:, 0]), np.ptp(P[:, 1]), np.ptp(P[:, 2])]
    thin = int(np.argmin(exts))
    # Guard deep 3-sided mantlet shields (e.g. tungangs_timber_rail_) where Z depth ~= X width while Y is ~2x taller:
    if exts[1] > max(exts[0], exts[2]) * 1.5 and abs(exts[0] - exts[2]) < 0.08 * exts[1]:
        thin = 2
    if thin == 2:
        R = rot_y(-90)  # +Z (front) -> -X, +Y (up) -> +Y, +X (right) -> +Z
        P = P @ R.T
        N = N @ R.T
    elif thin == 1:
        R = rot_z(-90)
        P = P @ R.T
        N = N @ R.T

    if abs(extra_rx_deg) > 1e-3:
        Rx_extra = rot_x(extra_rx_deg)
        P = P @ Rx_extra.T
        N = N @ Rx_extra.T

    # Verify front normals point predominantly toward -X (outward)
    nx_neg = int((N[:, 0] < -0.25).sum())
    nx_pos = int((N[:, 0] > 0.25).sum())
    if nx_pos > nx_neg * 1.25:
        Ry180 = rot_y(180)
        P = P @ Ry180.T
        N = N @ Ry180.T

    span = max(1e-4, max(np.ptp(P[:, 1]), np.ptp(P[:, 2])))
    P *= length / span

    # Sample board_back in the central forearm grip window so deep wrap-around side wings don't push the grip 30cm back!
    y_mid = 0.5 * (P[:, 1].min() + P[:, 1].max())
    z_mid = 0.5 * (P[:, 2].min() + P[:, 2].max())
    y_sp = np.ptp(P[:, 1])
    z_sp = np.ptp(P[:, 2])
    center_m = (np.abs(P[:, 1] - y_mid) < 0.22 * y_sp) & (np.abs(P[:, 2] - z_mid) < 0.22 * z_sp)
    if center_m.sum() >= 20:
        board_back = float(np.percentile(P[center_m, 0], 88))
    else:
        board_back = float(np.percentile(P[:, 0], 88))

    center_depth = float(np.ptp(P[center_m, 0])) if center_m.sum() >= 20 else float(np.ptp(P[:, 0]))
    if center_depth < 0.14 * length:
        Ph, Nh, UVh, Th = make_handle_strap_mesh(y_sp, z_sp, board_back, UV.mean(axis=0))
        n_prev = len(P)
        P = np.vstack([P, Ph])
        N = np.vstack([N, Nh])
        UV = np.vstack([UV, UVh])
        T = np.vstack([T, Th + n_prev])

    grip = np.array([board_back + 0.042, y_mid, z_mid])
    P -= grip

    # Rotate 180 deg around X so top (+Y) becomes -Y (upright in skel.hands.L.grip & render_prop_thumb_256)
    Rx180 = rot_x(180)
    P = P @ Rx180.T
    N = N @ Rx180.T
    return P, N, UV, T


def _rasterize_mesh_rgba(P, N, UV, T, R, W=448, H=448, base_pil=None, bow_string=None, mark_origin=False, axis_dirs=None):
    P_v = P @ R.T
    N_v = N @ R.T

    lo, hi = P_v.min(0), P_v.max(0)
    mid = 0.5 * (lo + hi)
    P_v -= mid
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (W * 0.84) / span
    sx = P_v[:, 0] * scale + W * 0.5
    sy = -P_v[:, 1] * scale + H * 0.5
    sz = P_v[:, 2] * scale

    t0, t1, t2 = T[:, 0], T[:, 1], T[:, 2]
    n_tri = N_v[t0] + N_v[t1] + N_v[t2]
    n_len = np.linalg.norm(n_tri, axis=1, keepdims=True)
    face_n = np.cross(P_v[t1] - P_v[t0], P_v[t2] - P_v[t0])
    fn_len = np.linalg.norm(face_n, axis=1, keepdims=True)
    n_tri = np.where(n_len > 1e-6, n_tri / np.maximum(n_len, 1e-6), face_n / np.maximum(fn_len, 1e-6))
    flip_n = n_tri[:, 2] < 0
    n_tri[flip_n] *= -1.0

    l1 = np.array([0.38, 0.52, 0.76])
    l2 = np.array([-0.55, -0.25, 0.45])
    shade = (0.40 + 0.54 * np.clip(n_tri @ l1, 0.0, 1.0) + 0.18 * np.clip(n_tri @ l2, 0.0, 1.0)).astype(np.float32)

    tex_arr = None
    th = tw = 0
    if base_pil is not None:
        tex_arr = np.asarray(base_pil.convert('RGB'), dtype=np.float32)
        th, tw = tex_arr.shape[:2]

    z_avg = (sz[t0] + sz[t1] + sz[t2]) / 3.0
    order = np.argsort(z_avg)

    img_buf = np.zeros((H, W, 4), dtype=np.uint8)
    z_buf = np.full((H, W), -1e9, dtype=np.float32)

    x0_a, y0_a, z0_a = sx[t0], sy[t0], sz[t0]
    x1_a, y1_a, z1_a = sx[t1], sy[t1], sz[t1]
    x2_a, y2_a, z2_a = sx[t2], sy[t2], sz[t2]
    u0_a, v0_a = UV[t0, 0], UV[t0, 1]
    u1_a, v1_a = UV[t1, 0], UV[t1, 1]
    u2_a, v2_a = UV[t2, 0], UV[t2, 1]

    for idx in order:
        x0, y0, z0 = x0_a[idx], y0_a[idx], z0_a[idx]
        x1, y1, z1 = x1_a[idx], y1_a[idx], z1_a[idx]
        x2, y2, z2 = x2_a[idx], y2_a[idx], z2_a[idx]
        ix0 = max(0, int(min(x0, x1, x2)))
        ix1 = min(W - 1, int(max(x0, x1, x2)) + 1)
        iy0 = max(0, int(min(y0, y1, y2)))
        iy1 = min(H - 1, int(max(y0, y1, y2)) + 1)
        if ix0 > ix1 or iy0 > iy1:
            continue
        denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if abs(denom) < 1e-5:
            continue
        inv_d = 1.0 / denom
        py, px = np.mgrid[iy0:iy1 + 1, ix0:ix1 + 1]
        px = px + 0.5
        py = py + 0.5
        w0 = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) * inv_d
        w1 = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) * inv_d
        w2 = 1.0 - w0 - w1
        inside = (w0 >= -1e-4) & (w1 >= -1e-4) & (w2 >= -1e-4)
        if not inside.any():
            continue
        pz = w0 * z0 + w1 * z1 + w2 * z2
        z_slice = z_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        hit = inside & (pz >= z_slice)
        if hit.any():
            z_slice[hit] = pz[hit]
            c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
            if tex_arr is not None:
                pu = np.mod(w0[hit] * u0_a[idx] + w1[hit] * u1_a[idx] + w2[hit] * u2_a[idx], 1.0)
                pv = np.mod(w0[hit] * v0_a[idx] + w1[hit] * v1_a[idx] + w2[hit] * v2_a[idx], 1.0)
                tx = np.clip((pu * (tw - 1)).astype(int), 0, tw - 1)
                ty = np.clip((pv * (th - 1)).astype(int), 0, th - 1)
                c_slice[hit, :3] = np.clip(tex_arr[ty, tx] * shade[idx], 0, 255).astype(np.uint8)
            else:
                v = int(np.clip(185 * shade[idx], 0, 255))
                c_slice[hit, :3] = v
            c_slice[hit, 3] = 255

    im = Image.fromarray(img_buf, 'RGBA')
    d = ImageDraw.Draw(im)
    if bow_string is not None:
        a3 = (np.array(bow_string[:3], dtype=float) @ R.T) - mid
        b3 = (np.array(bow_string[3:6], dtype=float) @ R.T) - mid
        ax, ay = float(a3[0] * scale + W * 0.5), float(-a3[1] * scale + H * 0.5)
        bx, by = float(b3[0] * scale + W * 0.5), float(-b3[1] * scale + H * 0.5)
        d.line([(ax, ay), (bx, by)], fill=(217, 204, 173, 235), width=max(1, W // 200))

    if mark_origin:
        # Project [0,0,0] grip origin
        o3 = -mid
        ox, oy = float(o3[0] * scale + W * 0.5), float(-o3[1] * scale + H * 0.5)
        if axis_dirs:
            a_len = 0.14 * span
            for vec, col, lbl in axis_dirs:
                e3 = (np.array(vec, dtype=float) * a_len) @ R.T - mid
                ex, ey = float(e3[0] * scale + W * 0.5), float(-e3[1] * scale + H * 0.5)
                d.line([(ox, oy), (ex, ey)], fill=col, width=2)
                d.text((ex + 2, ey - 6), lbl, fill=col)
        r_c = 6
        d.ellipse([ox - r_c, oy - r_c, ox + r_c, oy + r_c], outline=(0, 255, 255, 255), width=2)
        d.line([(ox - 10, oy), (ox + 10, oy)], fill=(255, 230, 0, 255), width=1)
        d.line([(ox, oy - 10), (ox, oy + 10)], fill=(255, 230, 0, 255), width=1)

    return im


def render_prop_thumb_256(out_png, P, N, UV, T, base_pil=None, kind='sword', bow_string=None):
    """Supersampled 448x448 -> 256x256 RGBA software rasterizer with UV texture sampling & 3-point lighting."""
    if kind == 'shield':
        R = rot_x(10) @ rot_y(102) @ rot_x(180)
    elif kind in ('rifle', 'pistol', 'crossbow', 'arrow'):
        R = rot_z(28) @ rot_x(14) @ rot_y(-75)
    elif kind == 'bow':
        R = rot_z(-32) @ rot_x(12) @ rot_y(-78)
    else:
        R = rot_z(-34) @ rot_x(12) @ rot_y(-72)

    im = _rasterize_mesh_rgba(P, N, UV, T, R, W=448, H=448, base_pil=base_pil, bow_string=bow_string)
    im = im.resize((256, 256), Image.LANCZOS)
    im.save(out_png)


def build_contact_sheet_thumbs(entries, out_path):
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    cols = 5
    rows = int(math.ceil(len(entries) / float(cols)))
    cell_w, cell_h = 280, 320
    sheet = Image.new('RGBA', (cols * cell_w, rows * cell_h), (24, 26, 32, 255))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype('arial.ttf', 13)
        font_sm = ImageFont.truetype('arial.ttf', 11)
    except Exception:
        font = ImageFont.load_default()
        font_sm = font

    for idx, e in enumerate(entries):
        r, c = divmod(idx, cols)
        x0, y0 = c * cell_w, r * cell_h
        draw.rectangle([x0 + 4, y0 + 4, x0 + cell_w - 5, y0 + cell_h - 5], fill=(36, 40, 48, 255), outline=(72, 78, 92, 255))
        tp = os.path.join(OUT_THUMBS, f"{e['id']}.png")
        if os.path.isfile(tp):
            th = Image.open(tp).convert('RGBA')
            sheet.alpha_composite(th, (x0 + (cell_w - th.width) // 2, y0 + 10))
        draw.text((x0 + 10, y0 + 272), e['id'], fill=(235, 240, 248, 255), font=font)
        meta = f"{e['kind']} | hand={e['hand']} | {e['subset']}"
        draw.text((x0 + 10, y0 + 292), meta, fill=(165, 178, 198, 255), font=font_sm)

    sheet.save(out_path)


def build_front_side_sheet(render_records, out_path):
    """Multi-row contact sheet showing BOTH Front + Side ortho views with [0,0,0] grip crosshair and axis vectors."""
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    cols = 4
    rows = int(math.ceil(len(render_records) / float(cols)))
    sub_sz = 192
    cell_w = sub_sz * 2 + 20
    cell_h = sub_sz + 62
    sheet = Image.new('RGBA', (cols * cell_w, rows * cell_h), (20, 22, 28, 255))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype('arial.ttf', 12)
        font_sm = ImageFont.truetype('arial.ttf', 11)
    except Exception:
        font = ImageFont.load_default()
        font_sm = font

    for idx, rec in enumerate(render_records):
        e = rec['entry']
        P, N, UV, T = rec['P'], rec['N'], rec['UV'], rec['T']
        base_pil = rec['base_pil']
        bow_str = rec['bow_string']
        kind = e['kind']

        if kind == 'shield':
            # Front view: look at -X face with -Y at top (upright in LeftHand)
            R_front = rot_y(90) @ rot_x(180)
            # Side/angled profile: show -X front on left, +X rear handle bar on right, -Y top upright
            R_side = rot_y(12) @ rot_x(180)
            axes = [([0, -1, 0], (80, 255, 120, 255), 'UP(-Y)'), ([-1, 0, 0], (255, 120, 80, 255), 'FR(-X)')]
        else:
            # Broadside view: +Z (cutting edge / knuckles / bow back) to RIGHT (+screen X), +Y (tip) UP (+screen Y)
            R_front = rot_y(-90)
            # Edge/front view: +X to RIGHT, +Y UP (verifies centering & symmetry)
            R_side = np.eye(3)
            axes = [([0, 1, 0], (80, 255, 120, 255), '+Y'), ([0, 0, 1], (255, 130, 70, 255), '+Z')]

        im_f = _rasterize_mesh_rgba(
            P, N, UV, T, R_front, W=288, H=288, base_pil=base_pil, bow_string=bow_str, mark_origin=True, axis_dirs=axes
        ).resize((sub_sz, sub_sz), Image.LANCZOS)
        im_s = _rasterize_mesh_rgba(
            P, N, UV, T, R_side, W=288, H=288, base_pil=base_pil, bow_string=bow_str, mark_origin=True, axis_dirs=axes
        ).resize((sub_sz, sub_sz), Image.LANCZOS)

        r, c = divmod(idx, cols)
        x0, y0 = c * cell_w, r * cell_h
        draw.rectangle([x0 + 3, y0 + 3, x0 + cell_w - 4, y0 + cell_h - 4], fill=(32, 36, 44, 255), outline=(68, 76, 92, 255))
        sheet.alpha_composite(im_f, (x0 + 6, y0 + 6))
        sheet.alpha_composite(im_s, (x0 + sub_sz + 12, y0 + 6))
        draw.text((x0 + 10, y0 + 8), 'FRONT/BROAD', fill=(190, 210, 235, 220), font=font_sm)
        draw.text((x0 + sub_sz + 16, y0 + 8), 'SIDE/EDGE', fill=(190, 210, 235, 220), font=font_sm)
        draw.text((x0 + 8, y0 + sub_sz + 10), f"{e['id']} ({e['kind']}, {e['hand']})", fill=(240, 244, 252, 255), font=font)
        draw.text((x0 + 8, y0 + sub_sz + 28), f"{e['people']} | {e['subset']}", fill=(165, 180, 202, 255), font=font_sm)

    sheet.save(out_path)


def orient_curved_blade_edge_plus_z(P_f, N_f):
    """Ensure inward-curving sabers/cutlasses/machetes have their sharp convex cutting edge on +Z (RightHand knuckles)
    and thicker spine / backward tip sweep on -Z."""
    y_lo, y_hi = float(P_f[:, 1].min()), float(P_f[:, 1].max())
    L_k = y_hi - y_lo
    # Check thickness (X span) on -Z half vs +Z half across the main blade (40%..80% of length):
    # A single-edged saber/machete has a thicker spine and a razor-thin cutting edge!
    blade_m = (P_f[:, 1] > y_lo + 0.42 * L_k) & (P_f[:, 1] < y_lo + 0.80 * L_k)
    pts = P_f[blade_m]
    if len(pts) >= 20:
        z_med = float(np.median(pts[:, 2]))
        neg_pts = pts[pts[:, 2] < z_med]
        pos_pts = pts[pts[:, 2] >= z_med]
        # Measure 85th-percentile thickness on each side
        dx_neg = float(np.percentile(np.abs(neg_pts[:, 0]), 85)) if len(neg_pts) >= 5 else 0.0
        dx_pos = float(np.percentile(np.abs(pos_pts[:, 0]), 85)) if len(pos_pts) >= 5 else 0.0
        # Also compare tip Z sweep vs mid-blade Z center: for sabers/machetes, tip sweeps toward spine (-Z)
        mid_m = (P_f[:, 1] > y_lo + 0.40 * L_k) & (P_f[:, 1] < y_lo + 0.65 * L_k)
        tip_m = P_f[:, 1] > y_hi - 0.10 * L_k
        z_mid = float(P_f[mid_m, 2].mean()) if mid_m.any() else 0.0
        z_tip = float(P_f[tip_m, 2].mean()) if tip_m.any() else 0.0
        # Flip 180 around Y if tip sweeps toward +Z (unless overridden) OR if +Z is clearly thicker spine
        if z_tip > z_mid + 0.008 or (abs(z_tip - z_mid) <= 0.008 and dx_pos > dx_neg * 1.25):
            Ry180 = rot_y(180)
            P_f = P_f @ Ry180.T
            N_f = N_f @ Ry180.T
    return P_f, N_f


def run_intake():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    b1_entries = []
    b2_records = []

    print(f"=== Ingesting {len(MESHY_ITEMS)} Total 2026-11-29 Meshy Arms & Shields (Batch 1 + Batch 2) ===")
    for batch, fname, pid, label, kind, length, people, clabel, subset, sheath_id, for_weapon, opts in MESHY_ITEMS:
        src_path = os.path.join(DL, fname)
        if not os.path.isfile(src_path):
            raise FileNotFoundError(f"Missing source GLB: {src_path}")

        rig = glbio.read_mesh(src_path)
        tex_blobs = encode_textures_hq(rig)
        P, N, UV, T = rig.pos, rig.nrm, rig.uv, rig.tri
        raw_tris = len(T)

        extracted_arrow = None
        if kind == 'bow':
            P, N, UV, T, extracted_arrow = strip_meshy_bowstring_and_arrows(P, N, UV, T)

        P_d, N_d, UV_d, T_d = decimate_adaptive_uv(P, N, UV, T, target_tris=4200)

        blade = support = None
        if kind == 'shield':
            extra_rx = float(opts.get('extra_rx', 0.0))
            P_f, N_f, UV_f, T_f = orient_shield_upright(P_d, N_d, UV_d, T_d, length, extra_rx_deg=extra_rx)
        else:
            P_f, N_f, UV_f, T_f, blade, support = orient_and_place(P_d, N_d, UV_d, T_d, kind, length)

        # Optional 180-deg Y-flip (e.g. when a pommel tassel was wider than the club head on a baton/mace/staff)
        if opts.get('flip_y'):
            P_f = P_f @ FLIP.T
            N_f = N_f @ FLIP.T
            # Re-seat grip around the handle end (ylo + 0.18 * L for mace/axe, 0.35 * L for spear)
            ylo, yhi = float(P_f[:, 1].min()), float(P_f[:, 1].max())
            L_w = yhi - ylo
            frac = 0.18 if kind in ('mace', 'axe') else (0.35 if kind == 'spear' else 0.16)
            gy = ylo + frac * L_w
            m_g = np.abs(P_f[:, 1] - gy) < 0.05 * L_w
            gx = float(P_f[m_g, 0].mean()) if m_g.any() else 0.0
            gz = float(P_f[m_g, 2].mean()) if m_g.any() else 0.0
            P_f -= np.array([gx, gy, gz])
            if blade:
                blade = [round(0.45 * L_w, 3), round(float(P_f[:, 1].max()), 3)]

        # Fine grip Y shift if specified
        grip_dy = float(opts.get('grip_dy', 0.0))
        if abs(grip_dy) > 1e-5:
            P_f[:, 1] -= grip_dy
            if blade:
                blade = [round(max(0.05, blade[0] - grip_dy), 3), round(blade[1] - grip_dy, 3)]

        # Curved sabers/machetes: ensure convex cutting edge faces +Z (RightHand knuckles)
        if kind == 'scimitar':
            P_f, N_f = orient_curved_blade_edge_plus_z(P_f, N_f)

        if opts.get('rot_y_180'):
            Ry180 = rot_y(180)
            P_f = P_f @ Ry180.T
            N_f = N_f @ Ry180.T

        # Curved scabbards: ensure chape (-Y) curves toward +Z (z_chape >= z_mid) so saber hangs edge-down at hip
        if kind == 'sheath':
            y_lo, y_hi = float(P_f[:, 1].min()), float(P_f[:, 1].max())
            L_s = y_hi - y_lo
            chape_m = P_f[:, 1] < y_lo + 0.14 * L_s
            mid_m = (P_f[:, 1] > y_lo + 0.40 * L_s) & (P_f[:, 1] < y_lo + 0.65 * L_s)
            if chape_m.any() and mid_m.any():
                if float(P_f[chape_m, 2].mean()) < float(P_f[mid_m, 2].mean()) - 0.006:
                    Ry180 = rot_y(180)
                    P_f = P_f @ Ry180.T
                    N_f = N_f @ Ry180.T

        # Compute accurate bow string endpoints right inside the oriented siyah nocks
        bow_string = None
        if kind == 'bow':
            y_abs = np.abs(P_f[:, 1])
            y_max = float(y_abs.max())
            nock_band = (y_abs >= 0.89 * y_max) & (y_abs <= 0.94 * y_max)
            if nock_band.any():
                y_nock = round(float(np.median(y_abs[nock_band])), 3)
                z_nock = round(float(P_f[nock_band, 2].mean()), 3)
            else:
                y_nock = round(float(0.45 * length), 3)
                z_nock = -0.09
            bow_string = [0.0, y_nock, z_nock, 0.0, -y_nock, z_nock]

        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        write_prop_glb(glb_path, pid, P_f, N_f, UV_f, T_f, tex_blobs)

        thumb_path = os.path.join(OUT_THUMBS, f"{pid}.png")
        render_prop_thumb_256(
            thumb_path, P_f, N_f, UV_f, T_f,
            base_pil=tex_blobs.get('base_pil'),
            kind=kind,
            bow_string=bow_string,
        )

        hand = 'L' if kind in ('shield', 'bow', 'sheath') else 'R'
        e = {
            'id': pid,
            'label': label,
            'hand': hand,
            'kind': kind,
            'glb': f"pieces/props/{pid}.glb",
            'grip': 'fist',
            'people': people,
            'culture_label': clabel,
            'subset': subset,
            'src': fname,
        }
        if sheath_id:
            e['sheath'] = sheath_id
        if for_weapon:
            e['for_weapon'] = for_weapon
        if support:
            e['support'] = [round(float(x), 3) for x in support]
        if blade:
            e['blade'] = [round(float(x), 3) for x in blade]
        if kind == 'shield':
            e['low_turn'] = 90
        if kind == 'bow':
            e['arrow_arm'] = 1.65
            e['string'] = bow_string
            e['arrow'] = 'arrow'

        manifest_props.append(e)
        if batch == 1:
            b1_entries.append(e)
        else:
            b2_records.append({
                'entry': e,
                'P': P_f, 'N': N_f, 'UV': UV_f, 'T': T_f,
                'base_pil': tex_blobs.get('base_pil'),
                'bow_string': bow_string,
            })

        print(f"  [B{batch}] {pid:36s} | {kind:8s} | raw={raw_tris:6d} -> dec={len(T_d):4d} | y=[{P_f[:,1].min():+.3f}, {P_f[:,1].max():+.3f}]")

        if extracted_arrow is not None:
            Pa, Na, UVa, Ta = extracted_arrow
            Pa_d, Na_d, UVa_d, Ta_d = decimate_adaptive_uv(Pa, Na, UVa, Ta, target_tris=1200)
            Pa_f, Na_f, UVa_f, Ta_f, _, _ = orient_and_place(Pa_d, Na_d, UVa_d, Ta_d, 'arrow', 0.78)
            a_pid = pid.replace('_composite_bow', '_arrow').replace('_bow', '_arrow')
            a_glb = os.path.join(OUT_PROPS, f"{a_pid}.glb")
            a_thumb = os.path.join(OUT_THUMBS, f"{a_pid}.png")
            write_prop_glb(a_glb, a_pid, Pa_f, Na_f, UVa_f, Ta_f, tex_blobs)
            render_prop_thumb_256(a_thumb, Pa_f, Na_f, UVa_f, Ta_f, base_pil=tex_blobs.get('base_pil'), kind='arrow')
            ae = {
                'id': a_pid,
                'label': label.replace('Composite Bow', 'Arrow').replace('Bow', 'Arrow'),
                'hand': 'R',
                'kind': 'arrow',
                'glb': f"pieces/props/{a_pid}.glb",
                'grip': 'fist',
                'people': people,
                'culture_label': clabel,
                'subset': subset,
                'src': fname,
                'for_weapon': pid,
                'length': 0.78,
            }
            manifest_props.append(ae)
            e['arrow'] = a_pid

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)

    build_contact_sheet_thumbs(b1_entries, CONTACT_SHEET_B1)
    build_front_side_sheet(b2_records, CONTACT_SHEET_B2)
    print(f"=== Wrote {len(manifest_props)} combined props ({len(b1_entries)} B1 + {len(b2_records)} B2) to {OUT_MANIFEST} ===")
    print(f"=== Wrote Batch-2 front+side sheet to {CONTACT_SHEET_B2} ===")


if __name__ == '__main__':
    run_intake()
