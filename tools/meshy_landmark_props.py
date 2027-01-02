#!/usr/bin/env python3
"""Generate, normalize, compact, and audit the 36 Meshy PBR hero props for Xanadu landmarks.

Reads MESHY_API_KEY strictly from os.environ (never prints, logs, or writes the key).
Authorization headers are sent ONLY to https://api.meshy.ai/...; asset downloads from
assets.meshy.ai use plain unauthenticated GET.

Resumable state is saved atomically after every POST in:
  godot/data/props/xanadu_landmarks/_jobs.json

Usage:
  python3 tools/meshy_landmark_props.py --balance
  python3 tools/meshy_landmark_props.py --only meshy_xanadu_brass_armillary
  python3 tools/meshy_landmark_props.py --run --workers 6
  python3 tools/meshy_landmark_props.py --normalize
  python3 tools/meshy_landmark_props.py --audit
"""
from __future__ import annotations

import argparse
import concurrent.futures
import io
import json
import math
import os
import struct
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from typing import Any

import numpy as np
from PIL import Image

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO_ROOT, "core", "charactermodels", "tools"))
import glbio  # noqa: E402

API_BASE = "https://api.meshy.ai/openapi"
OUT_DIR = os.path.join(REPO_ROOT, "godot", "data", "props", "xanadu_landmarks")
JOBS_PATH = os.path.join(OUT_DIR, "_jobs.json")
MANIFEST_PATH = os.path.join(OUT_DIR, "manifest.json")
RAW_CACHE_DIR = "/tmp/krator_meshy_raw"

HYGIENE_SUFFIX = (
    "standalone game prop, watertight solid mesh, resting flat on ground plane, "
    "stylized realistic PBR materials, no text, no letters, no words, no numbers, "
    "no watermark, no baseplate, no people, no hands"
)

HYGIENE_TEX = (
    "stylized realistic PBR materials, crisp hand-crafted surface wear and patina, "
    "no text, no letters, no words, no numbers, no writing, no watermark"
)

PROPS: list[dict[str, Any]] = [
    # A. Shared Cross-Landmark Masterworks (10 props)
    {
        "id": "meshy_xanadu_brass_armillary",
        "group": "shared",
        "h_m": 1.85,
        "desc": (
            "Ornate engraved Himalayan-Persian brass armillary astrolabe with nested "
            "geometric bronze rings and central globe finial on a scrolled brass tripod cradle"
        ),
        "tex": "aged burnished brass, verdigris bronze crevices, engraved geometric bands without writing",
        "sites": ["mt_abora", "gardans_brait", "lightwall_temple", "sekrid_monastery", "golden_tears_hq"],
    },
    {
        "id": "meshy_xanadu_grand_dulcimer",
        "group": "shared",
        "h_m": 0.92,
        "desc": (
            "Hand-carved dark cedar wood 7-bridge trapezoidal hammered dulcimer santur "
            "inlaid with mother-of-pearl rosettes and bronze strings resting on a carved wooden trestle stand"
        ),
        "tex": "warm oiled dark cedar wood, mother-of-pearl inlay, brass tuning pins and bronze strings",
        "sites": ["gardans_brait", "maiti_bathhouse", "mt_abora", "gihon_mint", "jabal"],
    },
    {
        "id": "meshy_xanadu_copper_samovar",
        "group": "shared",
        "h_m": 0.68,
        "desc": (
            "Repousse chased copper Persian-Tibetan tea samovar urn with curved brass tap, "
            "fluted chimney crown, hammered drip tray and small celadon porcelain teacups"
        ),
        "tex": "hammered burnished copper, aged brass spout, celadon glazed ceramic cups",
        "sites": ["lightwall_temple", "maiti_bathhouse", "gihon_mint", "gardans_brait", "pher_fairground"],
    },
    {
        "id": "meshy_xanadu_fifth_assay_scale",
        "group": "shared",
        "h_m": 0.82,
        "desc": (
            "Filigreed brass double-beam bullion and gemstone assay balance scale with "
            "suspended lotus-shaped brass weigh-pans, scrolled pillar and nested brass weights"
        ),
        "tex": "polished antique brass, dark bronze patina in filigree recesses, carved walnut base",
        "sites": ["gihon_mint", "landing_dockyards", "pher_fairground", "erewhon_iziz", "golden_tears_hq"],
    },
    {
        "id": "meshy_xanadu_copper_cauldron",
        "group": "shared",
        "h_m": 0.95,
        "desc": (
            "Hammered dimpled copper butter-tea cauldron suspended by wrought-iron chain "
            "from a forged dark-iron tripod frame over a shallow ring of charred stones"
        ),
        "tex": "soot-darkened hammered copper, forged black iron tripod, weathered hearth stone",
        "sites": ["sekrid_monastery", "mt_abora", "blakhed_meeting", "pher_fairground", "lightwall_temple"],
    },
    {
        "id": "meshy_xanadu_prayer_wheel",
        "group": "shared",
        "h_m": 1.75,
        "desc": (
            "Embossed hammered-copper and gilt cylindrical Tibetan prayer wheel drum with "
            "abstract lotus petal relief bands mounted vertically in a carved dark-cedar timber yoke frame"
        ),
        "tex": "gilded hammered copper, dark carved cedar wood, abstract lotus relief only, zero writing",
        "sites": ["sekrid_monastery", "mt_abora", "sinyuas_shrine", "lightwall_temple", "gardans_brait"],
    },
    {
        "id": "meshy_xanadu_bullion_coffer",
        "group": "shared",
        "h_m": 0.78,
        "desc": (
            "Heavy dark-cedar and wrought-iron strapped treasure bullion strongbox chest with "
            "hammered brass corner bosses, side lifting rings and triple heavy iron padlocks"
        ),
        "tex": "dark seasoned cedar planks, blackened wrought iron straps, hammered antique brass studs",
        "sites": ["gihon_mint", "landing_dockyards", "pher_fairground", "golden_tears_hq", "erewhon_iziz"],
    },
    {
        "id": "meshy_xanadu_incense_brazier",
        "group": "shared",
        "h_m": 1.05,
        "desc": (
            "Pierced brass lion-paw tripod Persian incense brazier bowl with scalloped rim, "
            "fluted body and ornate pierced dome finial lid"
        ),
        "tex": "warm aged brass with bronze patina, dark soot inside bowl, intricate pierced latticework",
        "sites": ["maiti_bathhouse", "sekrid_monastery", "sinyuas_shrine", "gihon_mint", "mt_abora"],
    },
    {
        "id": "meshy_xanadu_copper_alembic",
        "group": "shared",
        "h_m": 1.65,
        "desc": (
            "Riveted swan-neck hammered copper distillation alembic still pot with coiled "
            "copper condenser worm in wooden cooling barrel on a weathered stone firebox base"
        ),
        "tex": "riveted hammered copper with verdigris joints, weathered stone furnace, banded oak barrel",
        "sites": ["thalaba_dalab", "maiti_bathhouse", "lightwall_temple", "pher_fairground", "orchard"],
    },
    {
        "id": "meshy_xanadu_lotus_fountain_bowl",
        "group": "shared",
        "h_m": 1.35,
        "desc": (
            "Fluted lotus-petal carved warm travertine stone tiered fountain basin bowl "
            "on an octagonal pedestal with a sculpted bronze water-bird spout finial"
        ),
        "tex": "carved warm travertine limestone with damp moss patina, verdigris cast bronze spout",
        "sites": ["maiti_bathhouse", "sinyuas_shrine", "gardans_brait", "gihon_mint", "jabal"],
    },
    # B. Recent Committed Landmarks Signature Centerpieces (10 props)
    {
        "id": "meshy_sekrid_four_arm_statue",
        "group": "committed",
        "h_m": 3.40,
        "desc": (
            "Serene seated four-armed gilded bronze Himalayan temple statue holding two round "
            "polished bronze signal mirrors in upper hands and open calm palms in lower hands, "
            "seated cross-legged on a double lotus pedestal, unarmed, no weapons, no swords, no spears, "
            "bronze and gold only, no iron"
        ),
        "tex": "gilded antique bronze and warm gold leaf only, no iron, serene polished mirror discs",
        "sites": ["sekrid_monastery"],
    },
    {
        "id": "meshy_sinyuas_damsel_statue",
        "group": "committed",
        "h_m": 2.45,
        "desc": (
            "Flowing celadon-glazed ceramic and gold-leaf river goddess statue wearing draped robes "
            "and cradling an ornate pouring water-urn on a carved blue-lotus stone pedestal"
        ),
        "tex": "lustrous jade-celadon crackle ceramic glaze, warm gold leaf trim, blue-tinted carved stone lotus base",
        "sites": ["sinyuas_shrine"],
    },
    {
        "id": "meshy_gihon_qud_screw_press",
        "group": "committed",
        "h_m": 2.35,
        "desc": (
            "Heavy ornate cast-bronze imperial coin screw-press machine with thick central threaded "
            "bronze screw shaft, arched cast-bronze yoke frame, horizontal flywheel bar and twin heavy brass counterweight spheres"
        ),
        "tex": "heavy oiled cast bronze, gleaming machined brass screw threads and counterweight spheres, carved stone plinth",
        "sites": ["gihon_mint"],
    },
    {
        "id": "meshy_gihon_heir_throne",
        "group": "committed",
        "h_m": 2.15,
        "desc": (
            "Royal Persian-Tibetan carved dark cedar sovereign throne diwan with scalloped arch backrest "
            "inlaid with turquoise cabochons, gold filigree trim and draped crimson silk cushions"
        ),
        "tex": "carved dark cedar, gold filigree inlay, turquoise accents, rich woven crimson silk upholstery",
        "sites": ["gihon_mint"],
    },
    {
        "id": "meshy_maiti_copper_soaking_tub",
        "group": "committed",
        "h_m": 0.92,
        "desc": (
            "Ornate repousse hammered burnished-copper aristocratic soaking bathtub with rolled rim, "
            "fluted exterior skirt, lion-paw feet and curled dragon-neck brass water spigots"
        ),
        "tex": "warm burnished hammered copper with subtle patina, cast antique brass spigots and feet",
        "sites": ["maiti_bathhouse"],
    },
    {
        "id": "meshy_landing_fresnel_beacon",
        "group": "committed",
        "h_m": 2.10,
        "desc": (
            "Rotating brass and concentric faceted blue-glass Fresnel lighthouse beacon lens drum "
            "mounted in a heavy bolted marine-bronze gear housing and iron pedestal"
        ),
        "tex": "salt-patinated marine bronze, polished brass frame, faceted deep-blue optical glass prisms",
        "sites": ["landing_dockyards"],
    },
    {
        "id": "meshy_lightwall_prism_orrery",
        "group": "committed",
        "h_m": 1.95,
        "desc": (
            "Faceted iridescent leaded moonglass crystal prism condenser mounted inside nested "
            "gilded brass gimbal rings on a carved dark obsidian stone pedestal plinth"
        ),
        "tex": "iridescent opalescent faceted crystal glass, gilded brass gimbals, honed dark obsidian stone",
        "sites": ["lightwall_temple"],
    },
    {
        "id": "meshy_thalaba_biogel_vat",
        "group": "committed",
        "h_m": 2.40,
        "desc": (
            "Industrial dark weathered volcanic basalt stone and riveted bronze cylindrical thick-glass "
            "specimen vat with tarnished brass valve pipes, copper manifold tubes and bolted bronze pressure dome, "
            "dark weathered basalt stone and riveted bronze, NO white plastic, NO sleek white sci-fi"
        ),
        "tex": "dark volcanic basalt stone, dark oiled riveted bronze, amber-green thick glass, earthy dark tones, zero white plastic",
        "sites": ["thalaba_dalab"],
    },
    {
        "id": "meshy_pher_ringmaster_podium",
        "group": "committed",
        "h_m": 1.65,
        "desc": (
            "Carved scarlet-lacquered and gilt timber fairground herald podium lectern with stepped platform, "
            "arched canopy brackets and hanging hammered-brass bell chimes"
        ),
        "tex": "weathered scarlet lacquer wood, gold leaf carved trim, hammered warm brass bells",
        "sites": ["pher_fairground"],
    },
    {
        "id": "meshy_abora_broken_wheel_relief",
        "group": "committed",
        "h_m": 2.20,
        "desc": (
            "Deeply carved dark volcanic andesite eight-spoked dharma wheel stone medallion stele "
            "standing upright on a stone plinth with one distinctly fractured broken spoke and inlaid gilded bronze lotus hub"
        ),
        "tex": "chiseled dark volcanic andesite stone, weathered lichen edges, inlaid gilded bronze lotus center",
        "sites": ["mt_abora"],
    },
    # C. Active & Queued Landmarks Signature Centerpieces (16 props)
    {
        "id": "meshy_iziz_gear_sun_emblem",
        "group": "active_queued",
        "h_m": 2.10,
        "desc": (
            "Verdigris-patinated bronze and polished brass imperial sun-gear diplomatic lectern standard "
            "with interlocking spoked gear sunburst emblem and riveted copper rings on stepped stone base"
        ),
        "tex": "verdigris patinated bronze, gleaming brass gear teeth, riveted aged copper",
        "sites": ["erewhon_iziz"],
    },
    {
        "id": "meshy_blakhed_peace_stone",
        "group": "active_queued",
        "h_m": 2.30,
        "desc": (
            "Weather-worn alpine gray granite monolithic standing stone obelisk carved with sixteen "
            "deep horizontal tally notches along its face and bound around the waist with thick braided hemp truce-rope"
        ),
        "tex": "rough moss-flecked alpine gray granite, weathered coarse braided hemp rope, zero writing",
        "sites": ["blakhed_meeting"],
    },
    {
        "id": "meshy_golden_tears_cipher_wheel",
        "group": "active_queued",
        "h_m": 1.45,
        "desc": (
            "Intricate nested concentric brass and dark slate mechanical cipher-disk instrument with "
            "radial geometric notches and pointer arms mounted on a carved dark-cedar chancellery cabinet"
        ),
        "tex": "machined antique brass disks, dark slate rings, carved dark cedar cabinet, geometric notches only, no letters",
        "sites": ["golden_tears_hq"],
    },
    {
        "id": "meshy_ranger_pneumatic_gategun",
        "group": "active_queued",
        "h_m": 1.65,
        "desc": (
            "Heavy brass-and-iron pressurized pneumatic repeating harpoon gate-gun turret with "
            "twin riveted copper compressed-air tanks and pressure valves on a riveted steel swivel yoke mount"
        ),
        "tex": "gunmetal forged iron, riveted weathered copper air cylinders, oiled brass breech and valves",
        "sites": ["ranger_outpost"],
    },
    {
        "id": "meshy_ranger_geothermal_manifold",
        "group": "active_queued",
        "h_m": 1.85,
        "desc": (
            "Heavy riveted copper and cast-iron geothermal steam pipe manifold header with "
            "spoked brass handwheels, bolted flange elbows and blank round brass pressure dial housings"
        ),
        "tex": "mineral-crusted cast iron, oxidized riveted copper pipes, brass valve wheels, blank dials with no numbers",
        "sites": ["ranger_outpost"],
    },
    {
        "id": "meshy_mothers_ruin_bar_taps",
        "group": "active_queued",
        "h_m": 1.55,
        "desc": (
            "Ramshackle scrap-built desert cantina bar tap dispenser crafted from salvaged brass valves, "
            "tangled verdigris copper tubing, strapped desert gourd flagons and weathered blown-glass bottles, "
            "lived-in desert frontier cantina aesthetic"
        ),
        "tex": "salvaged tarnished brass, verdigris copper pipes, sun-dried gourds, dusty amber glass, battered timber counter",
        "sites": ["mothers_ruin"],
    },
    {
        "id": "meshy_mothers_ruin_card_table",
        "group": "active_queued",
        "h_m": 0.88,
        "desc": (
            "Scarred octagonal weathered desert oak gambling table with recessed brass coin wells, "
            "knife-carved tally grooves, ceramic dice cup and worn stitched leather card deck box"
        ),
        "tex": "sun-bleached scarred oak wood, battered brass wells, terracotta cup, worn brown leather",
        "sites": ["mothers_ruin"],
    },
    {
        "id": "meshy_mothers_ruin_salvage_chandelier",
        "group": "active_queued",
        "h_m": 1.35,
        "desc": (
            "Ramshackle wrought-iron wagon-wheel cantina chandelier hung with mismatched brass oil lanterns, "
            "verdigris iron chains, salvaged blown-glass globes and top suspension ring"
        ),
        "tex": "rusted forged iron rim and chains, tarnished mismatched brass lanterns, smoky amber blown glass",
        "sites": ["mothers_ruin"],
    },
    {
        "id": "meshy_nulab_gene_altar",
        "group": "active_queued",
        "h_m": 1.25,
        "desc": (
            "Cyclopean stepped dark volcanic basalt ceremonial dissection slab table with inlaid "
            "hammered-copper drainage channels and heavy riveted bronze clamp rings, "
            "dark weathered basalt stone and riveted bronze, NO white plastic, NO sleek white sci-fi, zero white surfaces"
        ),
        "tex": "dark volcanic basalt stone, oxidized hammered copper channels, heavy dark bronze clamps, zero white surfaces",
        "sites": ["nulab_dalab"],
    },
    {
        "id": "meshy_mantis_resin_steelyard",
        "group": "active_queued",
        "h_m": 2.30,
        "desc": (
            "Carved dark-teak merchant steelyard crane with cross-braced timber pillar, arched top yoke "
            "on solid timber cross-base, thick iron-banded balance beam pivoted centrally, one heavy "
            "cast-brass bell counterweight on short forged chain on left arm, one large woven rattan "
            "basket overflowing with glossy golden-amber resin lumps on four taut iron chains on right arm, "
            "no floating pots"
        ),
        "tex": (
            "carved dark teak wood, blackened forged iron bands and taut chains, cast antique brass bell "
            "counterweight, woven rattan basket, glossy translucent golden-amber resin lumps"
        ),
        "sites": ["mantis_market"],
    },
    {
        "id": "meshy_jabal_sheikh_majlis_divan",
        "group": "active_queued",
        "h_m": 2.25,
        "desc": (
            "Ornate Yemeni carved dark cedar hardwood and deep crimson-gold brocade Sheikh ceremonial "
            "canopy throne divan flanked by hammered brass Arabian coffee dallah pots on low tables, "
            "carved dark cedar wood, brass, sandstone, rich textiles"
        ),
        "tex": "carved dark cedar wood, deep crimson and gold woven brocade textiles, gleaming hammered brass coffee pots",
        "sites": ["jabal_citadel"],
    },
    {
        "id": "meshy_jabal_qanat_water_basin",
        "group": "active_queued",
        "h_m": 0.95,
        "desc": (
            "Octagonal carved warm sandstone indoor courtyard cooling water basin with geometric "
            "relief panels, dark cedar trim accents and scalloped brass overflow spouts, "
            "carved dark cedar wood, brass, sandstone, rich textiles"
        ),
        "tex": "chiseled warm ochre sandstone, damp limestone interior, scalloped antique brass spouts",
        "sites": ["jabal_citadel"],
    },
    {
        "id": "meshy_orchard_cider_press",
        "group": "active_queued",
        "h_m": 1.90,
        "desc": (
            "Heavy weathered oak timber and forged-iron twin-screw orchard cider press frame "
            "with coopered slatted wooden fruit pressing basket and stone catch tray"
        ),
        "tex": "juice-stained weathered oak timber, blackened forged iron screws, hooped wooden basket",
        "sites": ["orchard_estate"],
    },
    {
        "id": "meshy_wibhar_jacquard_loom",
        "group": "active_queued",
        "h_m": 2.15,
        "desc": (
            "Intricate carved hardwood Asian-Persian silk draw-loom timber frame with wooden heddles, "
            "hanging bobbin weights and draped shimmering saffron, crimson and indigo woven silk cloth"
        ),
        "tex": "polished carved dark hardwood, shimmering saffron crimson and indigo brocade silk, linen warp threads",
        "sites": ["wibhar_looms"],
    },
    {
        "id": "meshy_qori_basalt_colossus_bust",
        "group": "active_queued",
        "h_m": 2.60,
        "desc": (
            "Monumental half-carved serene dark basalt stone deity head and broad shoulders "
            "emerging organically from a rough chisel-marked dark basalt quarry rock block"
        ),
        "tex": "dark charcoal volcanic basalt, smooth honed sculpted face contrasting with rough quarried stone block",
        "sites": ["qori_quarry"],
    },
    {
        "id": "meshy_qoqo_royal_sugar_tower",
        "group": "active_queued",
        "h_m": 1.40,
        "desc": (
            "Ornate tiered crystalline amber-and-ivory sugar-art banquet centerpiece sculpted like "
            "a miniature gilded dome pavilion with filigree arches resting on a wide hammered brass salver platter"
        ),
        "tex": "translucent crystalline amber spun sugar, glossy ivory fondant, edible gold leaf trim, hammered brass platter",
        "sites": ["qoqo_confectionery"],
    },
]

_JOBS_LOCK = threading.Lock()


def _get_api_key() -> str:
    k = os.environ.get("MESHY_API_KEY", "").strip()
    if not k:
        raise RuntimeError("MESHY_API_KEY environment variable is not set")
    return k


def _api_call(method: str, path: str, body: dict[str, Any] | None = None, max_retries: int = 8) -> dict[str, Any]:
    """Authenticated call strictly to api.meshy.ai with 429/5xx exponential backoff."""
    url = API_BASE + path
    parsed = urllib.parse.urlparse(url)
    if parsed.scheme != "https" or parsed.hostname != "api.meshy.ai":
        raise RuntimeError("Refusing to send Authorization header to non-Meshy host")
    payload = json.dumps(body).encode("utf-8") if body is not None else None
    headers = {
        "Authorization": "Bearer " + _get_api_key(),
        "Content-Type": "application/json",
        "User-Agent": "krator-meshy-props/1.0",
    }
    backoff = 4.0
    for attempt in range(max_retries):
        req = urllib.request.Request(url, method=method, data=payload, headers=headers)
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            code = e.code
            err_body = ""
            try:
                err_body = e.read().decode("utf-8", errors="replace")[:500]
            except Exception:
                pass
            if code == 429 or code >= 500:
                if attempt + 1 < max_retries:
                    wait_s = min(60.0, backoff * (1.7 ** attempt))
                    print(f"  [retry] {method} {path} HTTP {code}, sleeping {wait_s:.1f}s...", flush=True)
                    time.sleep(wait_s)
                    continue
            raise RuntimeError(f"Meshy API {method} {path} failed HTTP {code}: {err_body}") from None
        except (urllib.error.URLError, TimeoutError, OSError) as e:
            if attempt + 1 < max_retries:
                wait_s = min(45.0, backoff * (1.6 ** attempt))
                print(f"  [retry] {method} {path} net error ({type(e).__name__}), sleeping {wait_s:.1f}s...", flush=True)
                time.sleep(wait_s)
                continue
            raise RuntimeError(f"Meshy API {method} {path} network error: {type(e).__name__}") from None
    raise RuntimeError(f"Meshy API {method} {path} exhausted retries")


def _download_public(url: str, dst_path: str, max_retries: int = 5) -> int:
    """Plain GET without Authorization header (for assets.meshy.ai GLB downloads)."""
    os.makedirs(os.path.dirname(dst_path), exist_ok=True)
    tmp_path = dst_path + ".part"
    for attempt in range(max_retries):
        req = urllib.request.Request(url, method="GET", headers={"User-Agent": "krator-meshy-props/1.0"})
        try:
            with urllib.request.urlopen(req, timeout=180) as resp:
                data = resp.read()
            if len(data) < 512 or data[:4] != b"glTF":
                raise RuntimeError(f"Downloaded file is not valid GLB ({len(data)} bytes)")
            with open(tmp_path, "wb") as f:
                f.write(data)
            os.replace(tmp_path, dst_path)
            return len(data)
        except Exception as e:
            if attempt + 1 < max_retries:
                time.sleep(3.0 * (attempt + 1))
                continue
            raise RuntimeError(f"Download failed for {dst_path}: {e}") from None
    raise RuntimeError(f"Download exhausted retries for {dst_path}")


def load_jobs() -> dict[str, Any]:
    with _JOBS_LOCK:
        if os.path.exists(JOBS_PATH):
            with open(JOBS_PATH, "r", encoding="utf-8") as f:
                return json.load(f)
        return {"props": {}}


def save_jobs(jobs: dict[str, Any]) -> None:
    with _JOBS_LOCK:
        os.makedirs(OUT_DIR, exist_ok=True)
        tmp = JOBS_PATH + ".tmp"
        with open(tmp, "w", encoding="utf-8", newline="\n") as f:
            json.dump(jobs, f, indent=2, sort_keys=True)
            f.write("\n")
        os.replace(tmp, JOBS_PATH)


def update_job(prop_id: str, **updates: Any) -> dict[str, Any]:
    with _JOBS_LOCK:
        if os.path.exists(JOBS_PATH):
            with open(JOBS_PATH, "r", encoding="utf-8") as f:
                jobs = json.load(f)
        else:
            jobs = {"props": {}}
        rec = jobs.setdefault("props", {}).setdefault(prop_id, {})
        rec.update(updates)
        os.makedirs(OUT_DIR, exist_ok=True)
        tmp = JOBS_PATH + ".tmp"
        with open(tmp, "w", encoding="utf-8", newline="\n") as f:
            json.dump(jobs, f, indent=2, sort_keys=True)
            f.write("\n")
        os.replace(tmp, JOBS_PATH)
        return dict(rec)


def build_prompt(spec: dict[str, Any]) -> str:
    p = f"{spec['desc']}. {HYGIENE_SUFFIX}."
    if len(p) > 595:
        raise ValueError(f"Prompt for {spec['id']} exceeds 595 chars ({len(p)})")
    return p


def build_texture_prompt(spec: dict[str, Any]) -> str:
    p = f"{spec['tex']}. {HYGIENE_TEX}."
    if len(p) > 595:
        raise ValueError(f"Texture prompt for {spec['id']} exceeds 595 chars ({len(p)})")
    return p


def _wait_task(prop_id: str, stage: str, task_id: str, poll_s: float = 10.0) -> dict[str, Any]:
    last_pct = -1
    while True:
        t = _api_call("GET", f"/v2/text-to-3d/{task_id}")
        status = t.get("status", "")
        pct = t.get("progress", 0)
        if pct != last_pct or status not in ("IN_PROGRESS", "PENDING"):
            print(f"  [{prop_id}] {stage} {status} {pct}%", flush=True)
            last_pct = pct
        if status == "SUCCEEDED":
            return t
        if status in ("FAILED", "CANCELED", "EXPIRED"):
            raise RuntimeError(f"[{prop_id}] {stage} task {task_id} {status}: {t.get('task_error')}")
        time.sleep(poll_s)


def _post_refine(prop_id: str, preview_task_id: str, tex_prompt: str) -> tuple[str, str]:
    """Post refine task using texture_resolution='2k' (Meshy v2 allows 2k/4k/8k); compacted locally to <=1024px."""
    attempts = [
        ("2k", {"mode": "refine", "preview_task_id": preview_task_id, "enable_pbr": True,
                "texture_resolution": "2k", "texture_prompt": tex_prompt, "target_formats": ["glb"]}),
        ("default", {"mode": "refine", "preview_task_id": preview_task_id, "enable_pbr": True,
                     "target_formats": ["glb"]}),
    ]
    last_err = None
    for label, payload in attempts:
        try:
            resp = _api_call("POST", "/v2/text-to-3d", payload, max_retries=5)
            return resp["result"], label
        except RuntimeError as e:
            msg = str(e)
            if "HTTP 400" in msg or "HTTP 422" in msg:
                print(f"  [{prop_id}] refine payload ({label}) rejected ({msg[:160]}), trying fallback...", flush=True)
                last_err = e
                continue
            raise
    raise RuntimeError(f"[{prop_id}] refine failed all payloads: {last_err}")


def _node_world_matrices(j: dict[str, Any]) -> dict[int, np.ndarray]:
    nodes = j.get("nodes", [])
    parent: dict[int, int] = {}
    for i, n in enumerate(nodes):
        for c in n.get("children", []):
            parent[c] = i

    cache: dict[int, np.ndarray] = {}

    def world(idx: int) -> np.ndarray:
        if idx in cache:
            return cache[idx]
        m = glbio.node_matrix(nodes[idx])
        if idx in parent:
            m = world(parent[idx]) @ m
        cache[idx] = m
        return m

    for i in range(len(nodes)):
        world(i)
    return cache


def _world_bounds_and_stats(j: dict[str, Any], b: bytes) -> dict[str, Any]:
    worlds = _node_world_matrices(j)
    nodes = j.get("nodes", [])
    all_pos = []
    tris = 0
    verts = 0
    nan_count = 0
    inf_count = 0

    for ni, n in enumerate(nodes):
        if "mesh" not in n:
            continue
        W = worlds[ni]
        mesh = j["meshes"][n["mesh"]]
        for prim in mesh.get("primitives", []):
            attrs = prim.get("attributes", {})
            if "POSITION" not in attrs:
                continue
            P = glbio.accessor(j, b, attrs["POSITION"]).astype(np.float64)
            nan_count += int(np.isnan(P).sum())
            inf_count += int(np.isinf(P).sum())
            if "NORMAL" in attrs:
                N = glbio.accessor(j, b, attrs["NORMAL"]).astype(np.float64)
                nan_count += int(np.isnan(N).sum())
                inf_count += int(np.isinf(N).sum())
            if "TEXCOORD_0" in attrs:
                UV = glbio.accessor(j, b, attrs["TEXCOORD_0"]).astype(np.float64)
                nan_count += int(np.isnan(UV).sum())
                inf_count += int(np.isinf(UV).sum())
            Pw = P @ W[:3, :3].T + W[:3, 3]
            all_pos.append(Pw)
            verts += len(P)
            if "indices" in prim:
                idx = glbio.accessor(j, b, prim["indices"]).reshape(-1)
                tris += len(idx) // 3
            else:
                tris += len(P) // 3

    if not all_pos:
        raise RuntimeError("GLB contains no mesh POSITION primitives")
    pts = np.concatenate(all_pos, axis=0)
    mn = pts.min(axis=0)
    mx = pts.max(axis=0)
    return {
        "min": mn,
        "max": mx,
        "tris": int(tris),
        "verts": int(verts),
        "nan_count": int(nan_count),
        "inf_count": int(inf_count),
    }


def _repack_glb(
    j: dict[str, Any],
    b: bytes,
    override_views: dict[int, bytes],
    color_px: int = 1024,
    aux_px: int = 1024,
    jpg_quality: int = 86,
) -> bytes:
    """Re-encode images to max resolution and rebuild GLB binary cleanly."""
    j = json.loads(json.dumps(j))  # deep copy
    color_imgs: set[int] = set()
    for m in j.get("materials", []):
        pbr = m.get("pbrMetallicRoughness", {})
        t = pbr.get("baseColorTexture")
        if t and "textures" in j:
            color_imgs.add(j["textures"][t["index"]]["source"])

    redo: dict[int, bytes] = dict(override_views)
    for img_idx, im in enumerate(j.get("images", [])):
        if "bufferView" not in im:
            continue
        bv_idx = im["bufferView"]
        bv = j["bufferViews"][bv_idx]
        o = bv.get("byteOffset", 0)
        raw = redo.get(bv_idx, b[o:o + bv["byteLength"]])
        pil = Image.open(io.BytesIO(raw))
        px = color_px if img_idx in color_imgs else aux_px
        has_alpha = False
        if pil.mode in ("RGBA", "LA") or (pil.mode == "P" and "transparency" in pil.info):
            rgba = pil.convert("RGBA")
            alpha_min, _ = rgba.getchannel("A").getextrema()
            if alpha_min < 254:
                has_alpha = True
                pil = rgba
            else:
                pil = rgba.convert("RGB")
        else:
            pil = pil.convert("RGB")

        w, h = pil.size
        if max(w, h) > px:
            scale = px / float(max(w, h))
            nw = max(4, int(round(w * scale)))
            nh = max(4, int(round(h * scale)))
            pil = pil.resize((nw, nh), Image.LANCZOS)

        buf = io.BytesIO()
        if has_alpha:
            pil.save(buf, "PNG", optimize=True)
            im["mimeType"] = "image/png"
        else:
            pil.save(buf, "JPEG", quality=jpg_quality, optimize=True)
            im["mimeType"] = "image/jpeg"
        redo[bv_idx] = buf.getvalue()

    # Garbage-collect unreferenced bufferViews (e.g., replaced POSITION/NORMAL/TANGENT views)
    used_bvs: set[int] = set()
    for acc in j.get("accessors", []):
        if "bufferView" in acc:
            used_bvs.add(acc["bufferView"])
        sp = acc.get("sparse")
        if sp:
            if "indices" in sp and "bufferView" in sp["indices"]:
                used_bvs.add(sp["indices"]["bufferView"])
            if "values" in sp and "bufferView" in sp["values"]:
                used_bvs.add(sp["values"]["bufferView"])
    for im in j.get("images", []):
        if "bufferView" in im:
            used_bvs.add(im["bufferView"])

    new_bvs: list[dict[str, Any]] = []
    old_to_new: dict[int, int] = {}
    blobs: list[bytes] = []
    off = 0
    for k, bv in enumerate(j.get("bufferViews", [])):
        if k not in used_bvs:
            continue
        o = bv.get("byteOffset", 0)
        data = redo.get(k, b[o:o + bv["byteLength"]])
        pad = (-off) % 4
        if pad:
            blobs.append(b"\0" * pad)
            off += pad
        bv_copy = dict(bv)
        bv_copy["byteOffset"] = off
        bv_copy["byteLength"] = len(data)
        old_to_new[k] = len(new_bvs)
        new_bvs.append(bv_copy)
        blobs.append(data)
        off += len(data)

    for acc in j.get("accessors", []):
        if "bufferView" in acc:
            acc["bufferView"] = old_to_new[acc["bufferView"]]
        sp = acc.get("sparse")
        if sp:
            if "indices" in sp and "bufferView" in sp["indices"]:
                sp["indices"]["bufferView"] = old_to_new[sp["indices"]["bufferView"]]
            if "values" in sp and "bufferView" in sp["values"]:
                sp["values"]["bufferView"] = old_to_new[sp["values"]["bufferView"]]
    for im in j.get("images", []):
        if "bufferView" in im:
            im["bufferView"] = old_to_new[im["bufferView"]]
    j["bufferViews"] = new_bvs

    pad_end = (-off) % 4
    if pad_end:
        blobs.append(b"\0" * pad_end)
        off += pad_end
    binb = b"".join(blobs)
    j["buffers"] = [{"byteLength": len(binb)}]

    js = json.dumps(j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    total = 12 + 8 + len(js) + 8 + len(binb)
    return (
        struct.pack("<III", 0x46546C67, 2, total)
        + struct.pack("<II", len(js), 0x4E4F534A)
        + js
        + struct.pack("<II", len(binb), 0x004E4942)
        + binb
    )


def normalize_and_compact_glb(src_path: str, dst_path: str, target_h_m: float) -> dict[str, Any]:
    """Normalize GLB so min_y==0, center_xz==(0,0), height==target_h_m, clean PBR, compact <=1.2 MB."""
    raw_bytes = open(src_path, "rb").read()
    j, b = glbio.read_glb(raw_bytes)
    stats = _world_bounds_and_stats(j, b)
    if stats["nan_count"] > 0 or stats["inf_count"] > 0:
        raise RuntimeError(f"{src_path}: NaN/Inf in source mesh ({stats['nan_count']}/{stats['inf_count']})")
    if stats["tris"] <= 0:
        raise RuntimeError(f"{src_path}: 0 triangles")

    mn = stats["min"]
    mx = stats["max"]
    h = float(mx[1] - mn[1])
    if h <= 1e-6:
        raise RuntimeError(f"{src_path}: degenerate height {h}")

    cx = 0.5 * (mn[0] + mx[0])
    cz = 0.5 * (mn[2] + mx[2])
    s = float(target_h_m) / h

    # Normalization transform in world space: p' = s * p + T
    T = np.array([-cx * s, -mn[1] * s, -cz * s], dtype=np.float64)
    Nmat = np.eye(4, dtype=np.float64)
    Nmat[:3, :3] *= s
    Nmat[:3, 3] = T

    # Sanitize PBR material factors & strip accidental emission on opaque non-luminous materials
    for mat in j.get("materials", []):
        pbr = mat.setdefault("pbrMetallicRoughness", {})
        if "metallicFactor" in pbr:
            v = float(pbr["metallicFactor"])
            pbr["metallicFactor"] = 0.0 if not math.isfinite(v) else max(0.0, min(1.0, v))
        if "roughnessFactor" in pbr:
            v = float(pbr["roughnessFactor"])
            pbr["roughnessFactor"] = 0.7 if not math.isfinite(v) else max(0.0, min(1.0, v))
        if "baseColorFactor" in pbr:
            pbr["baseColorFactor"] = [
                1.0 if not math.isfinite(float(c)) else max(0.0, min(1.0, float(c)))
                for c in pbr["baseColorFactor"]
            ]
        # Strip accidental emission on opaque materials
        if mat.get("alphaMode", "OPAQUE") == "OPAQUE":
            mat.pop("emissiveFactor", None)
            mat.pop("emissiveTexture", None)

    # Check if every mesh is referenced by at most one node so we can bake cleanly into vertex arrays
    mesh_users: dict[int, list[int]] = {}
    for ni, n in enumerate(j.get("nodes", [])):
        if "mesh" in n:
            mesh_users.setdefault(n["mesh"], []).append(ni)

    can_bake_verts = all(len(u) == 1 for u in mesh_users.values()) and not j.get("skins") and not j.get("animations")
    override_views: dict[int, bytes] = {}

    if can_bake_verts:
        worlds = _node_world_matrices(j)
        # Bake full Nmat @ world(node) into each primitive's POSITION/NORMAL/TANGENT using fresh non-interleaved bufferViews
        next_bv = len(j["bufferViews"])

        def _append_view(arr_f32: np.ndarray, target: int = 34962) -> int:
            nonlocal next_bv
            arr_f32 = np.ascontiguousarray(arr_f32, dtype=np.float32)
            raw_v = arr_f32.tobytes()
            bv_idx = next_bv
            next_bv += 1
            j["bufferViews"].append({
                "buffer": 0,
                "byteOffset": 0,
                "byteLength": len(raw_v),
                "target": target,
            })
            override_views[bv_idx] = raw_v
            return bv_idx

        touched_acc: set[int] = set()
        for mesh_idx, node_list in mesh_users.items():
            ni = node_list[0]
            M = Nmat @ worlds[ni]
            R3 = M[:3, :3]
            N3 = np.linalg.inv(R3).T
            for prim in j["meshes"][mesh_idx].get("primitives", []):
                attrs = prim.get("attributes", {})
                if "POSITION" in attrs and attrs["POSITION"] not in touched_acc:
                    ai = attrs["POSITION"]
                    P = glbio.accessor(j, b, ai).astype(np.float64)
                    P2 = (P @ R3.T + M[:3, 3]).astype(np.float32)
                    bv_idx = _append_view(P2)
                    acc = j["accessors"][ai]
                    acc["bufferView"] = bv_idx
                    acc["byteOffset"] = 0
                    acc["componentType"] = 5126
                    acc["type"] = "VEC3"
                    acc["count"] = len(P2)
                    acc.pop("normalized", None)
                    acc["min"] = [float(x) for x in P2.min(axis=0)]
                    acc["max"] = [float(x) for x in P2.max(axis=0)]
                    touched_acc.add(ai)

                if "NORMAL" in attrs and attrs["NORMAL"] not in touched_acc:
                    ai = attrs["NORMAL"]
                    N = glbio.accessor(j, b, ai).astype(np.float64)
                    N2 = N @ N3.T
                    lens = np.linalg.norm(N2, axis=1, keepdims=True)
                    N2 = np.where(lens > 1e-9, N2 / np.maximum(lens, 1e-9), np.array([[0.0, 1.0, 0.0]]))
                    N2 = N2.astype(np.float32)
                    bv_idx = _append_view(N2)
                    acc = j["accessors"][ai]
                    acc["bufferView"] = bv_idx
                    acc["byteOffset"] = 0
                    acc["componentType"] = 5126
                    acc["type"] = "VEC3"
                    acc["count"] = len(N2)
                    acc.pop("normalized", None)
                    acc.pop("min", None)
                    acc.pop("max", None)
                    touched_acc.add(ai)

                if "TANGENT" in attrs and attrs["TANGENT"] not in touched_acc:
                    ai = attrs["TANGENT"]
                    TG = glbio.accessor(j, b, ai).astype(np.float64)
                    t_xyz = TG[:, :3] @ R3.T
                    lens = np.linalg.norm(t_xyz, axis=1, keepdims=True)
                    t_xyz = np.where(lens > 1e-9, t_xyz / np.maximum(lens, 1e-9), np.array([[1.0, 0.0, 0.0]]))
                    TG2 = np.concatenate([t_xyz, TG[:, 3:4]], axis=1).astype(np.float32)
                    bv_idx = _append_view(TG2)
                    acc = j["accessors"][ai]
                    acc["bufferView"] = bv_idx
                    acc["byteOffset"] = 0
                    acc["componentType"] = 5126
                    acc["type"] = "VEC4"
                    acc["count"] = len(TG2)
                    acc.pop("normalized", None)
                    acc.pop("min", None)
                    acc.pop("max", None)
                    touched_acc.add(ai)

        # Reset all node transforms to identity since world+normalization is baked into vertices
        for n in j.get("nodes", []):
            n.pop("translation", None)
            n.pop("rotation", None)
            n.pop("scale", None)
            n.pop("matrix", None)
    else:
        # Fallback: wrap scene roots under a single normalized root node
        scene_idx = j.get("scene", 0)
        scene = j["scenes"][scene_idx]
        old_roots = list(scene.get("nodes", []))
        root_idx = len(j["nodes"])
        j["nodes"].append({
            "name": "PropNormalizedRoot",
            "children": old_roots,
            "translation": [float(T[0]), float(T[1]), float(T[2])],
            "scale": [float(s), float(s), float(s)],
        })
        scene["nodes"] = [root_idx]

    # Compact images cleanly to <= 1.2 MB while preserving crisp 1024px albedo
    presets = [
        (1024, 1024, 86),
        (1024, 768, 82),
        (1024, 512, 80),
        (768, 512, 78),
    ]
    out_bytes = b""
    used_preset = presets[0]
    for c_px, a_px, q in presets:
        out_bytes = _repack_glb(j, b, override_views, color_px=c_px, aux_px=a_px, jpg_quality=q)
        used_preset = (c_px, a_px, q)
        if len(out_bytes) <= 1_200_000:
            break

    os.makedirs(os.path.dirname(dst_path), exist_ok=True)
    tmp = dst_path + ".tmp"
    with open(tmp, "wb") as f:
        f.write(out_bytes)
    os.replace(tmp, dst_path)

    # Independent re-read audit from written file
    return audit_glb(dst_path, target_h_m, preset=used_preset)


def audit_glb(path: str, expected_h_m: float | None = None, preset: tuple[int, int, int] | None = None) -> dict[str, Any]:
    raw = open(path, "rb").read()
    j, b = glbio.read_glb(raw)
    st = _world_bounds_and_stats(j, b)
    mn, mx = st["min"], st["max"]
    cx = float(0.5 * (mn[0] + mx[0]))
    cz = float(0.5 * (mn[2] + mx[2]))
    h = float(mx[1] - mn[1])
    w = float(mx[0] - mn[0])
    d = float(mx[2] - mn[2])
    min_y = float(mn[1])

    anims = [a.get("name", "") for a in j.get("animations", [])]
    node_names = [n.get("name", "") for n in j.get("nodes", [])]
    is_articulated = len(anims) > 0

    img_sizes = []
    for im in j.get("images", []):
        if "bufferView" in im:
            bv = j["bufferViews"][im["bufferView"]]
            o = bv.get("byteOffset", 0)
            pil = Image.open(io.BytesIO(b[o:o + bv["byteLength"]]))
            img_sizes.append(f"{pil.size[0]}x{pil.size[1]}:{im.get('mimeType', '?')}")

    if is_articulated:
        # Articulated swivel rigs center Base_Pedestal on (0, y, 0) rather than full-length AABB midpoint
        center_ok = abs(cx) < 0.05 and abs(cz) < 0.25
    else:
        center_ok = abs(cx) < 1e-3 and abs(cz) < 1e-3

    ok = (
        st["nan_count"] == 0
        and st["inf_count"] == 0
        and st["tris"] > 0
        and abs(min_y) < 1e-3
        and center_ok
        and (expected_h_m is None or abs(h - expected_h_m) < 1e-3)
    )
    res = {
        "ok": ok,
        "bytes": len(raw),
        "kb": round(len(raw) / 1024.0, 1),
        "tris": st["tris"],
        "verts": st["verts"],
        "min_y": round(min_y, 5),
        "height_m": round(h, 4),
        "center_xz": [round(cx, 5), round(cz, 5)],
        "footprint_xz": [round(w, 3), round(d, 3)],
        "materials": len(j.get("materials", [])),
        "images": img_sizes,
        "nan_count": st["nan_count"],
        "inf_count": st["inf_count"],
    }
    if is_articulated:
        res["articulated"] = True
        res["animations"] = anims
        res["pivot_nodes"] = node_names
    if preset is not None:
        res["compact_preset"] = list(preset)
    if not ok:
        raise RuntimeError(f"Audit FAILED for {path}: {res}")
    return res


def process_one(spec: dict[str, Any], force_normalize: bool = False) -> dict[str, Any]:
    prop_id = spec["id"]
    prompt = build_prompt(spec)
    tex_prompt = build_texture_prompt(spec)
    jobs = load_jobs()
    rec = dict(jobs.get("props", {}).get(prop_id, {}))

    # 1. Preview
    if not rec.get("preview"):
        print(f"[{prop_id}] POST preview...", flush=True)
        resp = _api_call("POST", "/v2/text-to-3d", {
            "mode": "preview",
            "prompt": prompt,
            "ai_model": "latest",
            "should_remesh": True,
            "topology": "triangle",
            "target_polycount": 14000,
            "target_formats": ["glb"],
        })
        tid = resp["result"]
        rec = update_job(
            prop_id,
            id=prop_id,
            group=spec["group"],
            h_m=spec["h_m"],
            prompt=prompt,
            texture_prompt=tex_prompt,
            preview=tid,
            preview_status="SUBMITTED",
            credits_est=20,
        )
        print(f"[{prop_id}] preview submitted: {tid}", flush=True)

    if rec.get("preview_status") != "SUCCEEDED":
        _wait_task(prop_id, "preview", rec["preview"])
        rec = update_job(prop_id, preview_status="SUCCEEDED")

    # 2. Refine
    if not rec.get("refine"):
        print(f"[{prop_id}] POST refine...", flush=True)
        tid, res_label = _post_refine(prop_id, rec["preview"], tex_prompt)
        rec = update_job(
            prop_id,
            refine=tid,
            refine_status="SUBMITTED",
            texture_resolution_used=res_label,
            credits_est=30,
        )
        print(f"[{prop_id}] refine submitted ({res_label}): {tid}", flush=True)

    refine_task = None
    if rec.get("refine_status") != "SUCCEEDED" or not rec.get("glb_url"):
        refine_task = _wait_task(prop_id, "refine", rec["refine"])
        glb_url = refine_task.get("model_urls", {}).get("glb", "")
        if not glb_url:
            raise RuntimeError(f"[{prop_id}] refine succeeded without model_urls.glb")
        rec = update_job(prop_id, refine_status="SUCCEEDED", glb_url=glb_url)

    # 3. Download raw GLB (plain GET, NO Authorization header)
    raw_path = os.path.join(RAW_CACHE_DIR, f"{prop_id}.glb")
    dst_path = os.path.join(OUT_DIR, f"{prop_id}.glb")
    if not os.path.exists(raw_path) or os.path.getsize(raw_path) < 512:
        glb_url = rec.get("glb_url", "")
        if not glb_url:
            refine_task = _api_call("GET", f"/v2/text-to-3d/{rec['refine']}")
            glb_url = refine_task["model_urls"]["glb"]
            update_job(prop_id, glb_url=glb_url)
        try:
            nbytes = _download_public(glb_url, raw_path)
        except Exception:
            # Signed URL may have expired; refresh once via GET task
            refine_task = _api_call("GET", f"/v2/text-to-3d/{rec['refine']}")
            glb_url = refine_task["model_urls"]["glb"]
            update_job(prop_id, glb_url=glb_url)
            nbytes = _download_public(glb_url, raw_path)
        rec = update_job(prop_id, raw_bytes=nbytes, downloaded=True)
        print(f"[{prop_id}] downloaded raw {nbytes // 1024} KB", flush=True)

    # 4. Normalize + compact + audit
    if force_normalize or not os.path.exists(dst_path) or not rec.get("normalized"):
        aud = normalize_and_compact_glb(raw_path, dst_path, spec["h_m"])
        rec = update_job(prop_id, normalized=True, final_bytes=aud["bytes"], audit=aud)
        print(
            f"[{prop_id}] READY: {aud['kb']} KB, {aud['tris']} tris, "
            f"h={aud['height_m']}m, fp={aud['footprint_xz']}, imgs={aud['images']}",
            flush=True,
        )
    else:
        aud = audit_glb(dst_path, spec["h_m"])
        print(f"[{prop_id}] CACHED OK: {aud['kb']} KB, {aud['tris']} tris", flush=True)
    return rec


def write_manifest() -> None:
    jobs = load_jobs().get("props", {})
    entries = []
    total_credits = 0
    for spec in PROPS:
        pid = spec["id"]
        glb_path = os.path.join(OUT_DIR, f"{pid}.glb")
        if not os.path.exists(glb_path):
            continue
        aud = audit_glb(glb_path, spec["h_m"])
        rec = jobs.get(pid, {})
        cred = int(rec.get("credits_est", 30))
        total_credits += cred
        entry = {
            "id": pid,
            "group": spec["group"],
            "glb": f"res://data/props/xanadu_landmarks/{pid}.glb",
            "file": f"{pid}.glb",
            "height_m": aud["height_m"],
            "footprint_xz": aud["footprint_xz"],
            "tris": aud["tris"],
            "kb": aud["kb"],
            "sites": spec["sites"],
            "credits": cred,
            "meshy_preview_id": rec.get("preview", ""),
            "meshy_refine_id": rec.get("refine", ""),
        }
        if aud.get("articulated"):
            entry["articulated"] = True
            entry["animations"] = aud["animations"]
            entry["pivot_nodes"] = aud["pivot_nodes"]
        entries.append(entry)
    manifest = {
        "version": 1,
        "count": len(entries),
        "total_credits_est": total_credits,
        "props": entries,
    }
    os.makedirs(OUT_DIR, exist_ok=True)
    with open(MANIFEST_PATH, "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifest, f, indent=2)
        f.write("\n")
    print(f"Wrote {MANIFEST_PATH} ({len(entries)} props, est {total_credits} credits)", flush=True)


def cmd_balance() -> dict[str, Any]:
    bal = _api_call("GET", "/v1/balance")
    print("Meshy balance:", json.dumps(bal), flush=True)
    return bal


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--balance", action="store_true", help="Print Meshy credit balance")
    ap.add_argument("--run", action="store_true", help="Run generation for all 36 props")
    ap.add_argument("--only", nargs="+", help="Run only specific prop ID(s)")
    ap.add_argument("--workers", type=int, default=6, help="Concurrent Meshy tasks (default 6)")
    ap.add_argument("--normalize", action="store_true", help="Re-normalize/compact all downloaded GLBs")
    ap.add_argument("--audit", action="store_true", help="Audit all GLBs in output directory and rewrite manifest")
    args = ap.parse_args()

    if args.balance:
        cmd_balance()
        return 0

    if args.normalize:
        for spec in PROPS:
            pid = spec["id"]
            raw_path = os.path.join(RAW_CACHE_DIR, f"{pid}.glb")
            dst_path = os.path.join(OUT_DIR, f"{pid}.glb")
            src = raw_path if os.path.exists(raw_path) else dst_path
            if not os.path.exists(src):
                print(f"  [skip] {pid}: no GLB found", flush=True)
                continue
            aud = normalize_and_compact_glb(src, dst_path, spec["h_m"])
            update_job(pid, normalized=True, final_bytes=aud["bytes"], audit=aud)
            print(f"  [norm] {pid}: {aud['kb']} KB, {aud['tris']} tris, h={aud['height_m']}m, fp={aud['footprint_xz']}", flush=True)
        write_manifest()
        return 0

    if args.audit:
        missing = []
        for spec in PROPS:
            pid = spec["id"]
            dst = os.path.join(OUT_DIR, f"{pid}.glb")
            if not os.path.exists(dst):
                missing.append(pid)
                continue
            aud = audit_glb(dst, spec["h_m"])
            print(f"  [ok] {pid}: {aud['kb']} KB, {aud['tris']} tris, h={aud['height_m']}m, min_y={aud['min_y']}, fp={aud['footprint_xz']}", flush=True)
        write_manifest()
        if missing:
            print(f"MISSING ({len(missing)}): {missing}", flush=True)
            return 1
        print(f"ALL {len(PROPS)} PROPS AUDITED OK.", flush=True)
        return 0

    if args.only or args.run:
        # Validate all prompts before making any API call
        for s in PROPS:
            build_prompt(s)
            build_texture_prompt(s)
        selected = PROPS
        if args.only:
            want = set(args.only)
            selected = [s for s in PROPS if s["id"] in want]
            unknown = want - {s["id"] for s in selected}
            if unknown:
                raise SystemExit(f"Unknown prop ID(s): {sorted(unknown)}")
        bal_before = cmd_balance()
        failures: list[tuple[str, str]] = []
        workers = max(1, min(args.workers, len(selected)))
        with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as ex:
            futs = {ex.submit(process_one, spec): spec["id"] for spec in selected}
            for fut in concurrent.futures.as_completed(futs):
                pid = futs[fut]
                try:
                    fut.result()
                except Exception as e:
                    print(f"ERROR [{pid}]: {e}", flush=True)
                    failures.append((pid, str(e)))
        write_manifest()
        bal_after = cmd_balance()
        spent = bal_before.get("balance", 0) - bal_after.get("balance", 0)
        print(f"Session credits delta: {spent} (before={bal_before.get('balance')}, after={bal_after.get('balance')})", flush=True)
        if failures:
            print(f"FAILURES ({len(failures)}):", flush=True)
            for pid, msg in failures:
                print(f"  - {pid}: {msg}", flush=True)
            return 1
        return 0

    ap.print_help()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
