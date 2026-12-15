#!/usr/bin/env python3
"""Verify Wave 4 Outfit Quality Pass Suite (20 GLBs, 100% 1K PBR, 0 penetrations, Shore-Kin & Zeijani taboos)."""
from __future__ import annotations

import sys
from pathlib import Path

TOOLS_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS_DIR / "godot_native_garments"))
import _wave_spec_runner as runner  # noqa: E402

if __name__ == "__main__":
    runner.verify_wave_suite(4, TOOLS_DIR.parent / "data" / "characters" / "outfit_wave_4")
