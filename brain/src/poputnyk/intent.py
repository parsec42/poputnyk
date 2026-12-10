"""Fast path: map a transcript to an action without the LLM (reflexes never wait)."""

from __future__ import annotations

import re

from rapidfuzz import fuzz

from .actions import Action

MIN_SCORE = 85  # tune in Phase 3 against the 50-command test list


def _norm(text: str) -> str:
    return re.sub(r"[^\w\s']", " ", text.lower()).strip()


def match_action(transcript: str, actions: dict[str, Action]) -> str | None:
    """Return the best-matching action name, or None to hand the transcript to the LLM."""
    text = _norm(transcript)
    if not text:
        return None
    best_name, best_score = None, 0.0
    for action in actions.values():
        for phrases in action.phrases.values():
            for phrase in phrases:
                p = _norm(phrase)
                # Short spoken orders: exact containment wins outright.
                if re.search(rf"\b{re.escape(p)}\b", text):
                    score = 100.0 + len(p)  # prefer longer, more specific phrases
                else:
                    score = fuzz.ratio(p, text) if len(text) <= len(p) + 6 else 0.0
                if score > best_score:
                    best_name, best_score = action.name, score
    return best_name if best_score >= MIN_SCORE else None
