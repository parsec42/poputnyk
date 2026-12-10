"""Assemble release archives with the exact folder layout players need.

Usage: python tools/package.py --version 0.1.0 [--exe path/to/Poputnyk.exe] [--cpp-dir path]

Outputs (in dist/):
  Poputnyk-<ver>.zip           full download for Nexus: game files + brain
  workshop/                    content folder for the Steam Workshop job (pak part only)
"""

from __future__ import annotations

import argparse
import shutil
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
MODS = Path("Stalker2/Binaries/Win64/ue4ss/Mods")


def build(version: str, exe: Path | None, cpp_dir: Path | None) -> Path:
    stage = DIST / f"Poputnyk-{version}"
    if stage.exists():
        shutil.rmtree(stage)
    game = stage / "Game"

    # UE4SS mod: prefer the C++ build when present, keep Lua as fallback/prototype.
    if cpp_dir and cpp_dir.is_dir():
        shutil.copytree(cpp_dir, game / MODS / "Poputnyk")
        (game / MODS / "Poputnyk" / "enabled.txt").write_text("", encoding="utf-8")
    lua_src = ROOT / "game-mod" / "lua" / "PoputnykBridge"
    shutil.copytree(lua_src, game / MODS / "PoputnykBridge")
    (game / MODS / "PoputnykBridge" / "enabled.txt").write_text("", encoding="utf-8")

    paks = ROOT / "game-mod" / "paks"
    if paks.is_dir() and any(paks.iterdir()):
        shutil.copytree(paks, game / "Stalker2/Content/Paks/~mods/Poputnyk")

    brain = stage / "Poputnyk"
    brain.mkdir(parents=True)
    shutil.copy2(ROOT / "shared" / "actions.yaml", brain / "actions.yaml")
    if exe and exe.is_file():
        shutil.copy2(exe, brain / "Poputnyk.exe")

    (stage / "README.txt").write_text(
        f"Poputnyk {version}\n\n"
        "1. Install UE4SS for Stalker 2 (patch 2.1 signature fix) if you have not.\n"
        "2. Copy the contents of 'Game' into your S.T.A.L.K.E.R. 2 install folder.\n"
        "3. Start Poputnyk\\Poputnyk.exe, then the game. Models download on first start.\n"
        "Everything runs locally; nothing is sent to the internet after the model download.\n",
        encoding="utf-8",
    )

    archive = DIST / f"Poputnyk-{version}.zip"
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as z:
        for f in stage.rglob("*"):
            z.write(f, f.relative_to(stage))

    # Steam Workshop content: only what the game can load from a Workshop folder (paks).
    ws = DIST / "workshop"
    if ws.exists():
        shutil.rmtree(ws)
    shutil.copytree(ROOT / "packaging" / "workshop" / "content", ws)
    if paks.is_dir() and any(paks.iterdir()):
        shutil.copytree(paks, ws, dirs_exist_ok=True)
    return archive


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--version", required=True)
    ap.add_argument("--exe", type=Path)
    ap.add_argument("--cpp-dir", type=Path)
    a = ap.parse_args()
    print(build(a.version, a.exe, a.cpp_dir))


if __name__ == "__main__":
    main()
