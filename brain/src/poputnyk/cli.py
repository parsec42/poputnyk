"""Dev CLI. Phase 2: `poputnyk send follow`. Phase 3+: `poputnyk run`."""

from __future__ import annotations

import argparse
import asyncio

from .actions import load_actions
from .intent import match_action
from .protocol import GameLink, command


async def _send(action: str, port: int) -> None:
    link = GameLink(port=port)
    print("handshake:", await link.connect())
    await link.send(command(action))
    print("reply:", await link.recv())


def main() -> None:
    parser = argparse.ArgumentParser(prog="poputnyk")
    sub = parser.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("send", help="send one action to the game mod")
    s.add_argument("action")
    s.add_argument("--port", type=int, default=47017)
    m = sub.add_parser("match", help="test the fast path on a sentence")
    m.add_argument("text")
    args = parser.parse_args()

    actions = load_actions()
    if args.cmd == "send":
        if args.action not in actions:
            parser.error(f"unknown action; choose from {', '.join(actions)}")
        asyncio.run(_send(args.action, args.port))
    elif args.cmd == "match":
        print(match_action(args.text, actions) or "(no match -> LLM)")


if __name__ == "__main__":
    main()
