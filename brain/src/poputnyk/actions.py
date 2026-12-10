"""Loads shared/actions.yaml — the only actions the companion may perform."""

from __future__ import annotations

import os
import sys
from dataclasses import dataclass
from pathlib import Path

import yaml


def _default_path() -> Path:
    here = Path(__file__).resolve()
    candidates = [
        Path(os.environ["POPUTNYK_ACTIONS"]) if "POPUTNYK_ACTIONS" in os.environ else None,
        here.parents[1] / "shared" / "actions.yaml",  # Nuitka onefile data dir
        Path(sys.argv[0]).resolve().parent / "shared" / "actions.yaml",  # next to the exe
        here.parents[3] / "shared" / "actions.yaml",  # repo checkout
    ]
    for c in candidates:
        if c is not None and c.is_file():
            return c
    raise FileNotFoundError("shared/actions.yaml not found; set POPUTNYK_ACTIONS")


DEFAULT_PATH = _default_path()


@dataclass(frozen=True)
class Action:
    name: str
    description: str
    phrases: dict[str, list[str]]


def load_actions(path: Path = DEFAULT_PATH) -> dict[str, Action]:
    data = yaml.safe_load(path.read_text(encoding="utf-8"))
    return {
        name: Action(name, spec["description"], spec.get("phrases", {}))
        for name, spec in data["actions"].items()
    }
