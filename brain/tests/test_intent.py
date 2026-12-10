import json
from pathlib import Path

import pytest

from poputnyk.actions import load_actions
from poputnyk.intent import match_action
from poputnyk.protocol import command, encode

ACTIONS = load_actions()


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("Take cover!", "take_cover"),
        ("cover me, I'm reloading", "protect"),
        ("Folge mir", "follow"),
        ("ok bleib hier und warte", "hold"),
        ("Rückzug!", "fall_back"),
        ("hold fire", "hold_fire"),
        ("what do you think about the Duty guys?", None),
        ("", None),
    ],
)
def test_fast_path(text, expected):
    assert match_action(text, ACTIONS) == expected


def test_command_matches_schema():
    jsonschema = pytest.importorskip("jsonschema")
    schema_path = Path(__file__).resolve().parents[2] / "shared" / "protocol.schema.json"
    schema = json.loads(schema_path.read_text(encoding="utf-8"))
    msg = json.loads(encode(command("follow", source="fast_path")))
    jsonschema.validate(msg, schema)


def test_every_action_has_en_and_de_phrases():
    for action in ACTIONS.values():
        assert action.phrases.get("en") and action.phrases.get("de"), action.name
