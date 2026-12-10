"""Client side of docs/PROTOCOL.md (newline-delimited JSON over localhost TCP)."""

from __future__ import annotations

import asyncio
import itertools
import json
from typing import Any

from . import PROTOCOL_VERSION, __version__

_ids = itertools.count(1)


def encode(msg: dict[str, Any]) -> bytes:
    return (json.dumps(msg, ensure_ascii=False, separators=(",", ":")) + "\n").encode("utf-8")


def hello() -> dict[str, Any]:
    return {"type": "hello", "protocol_version": PROTOCOL_VERSION, "client": f"poputnyk-brain/{__version__}"}


def command(action: str, target: str | None = None, source: str = "debug") -> dict[str, Any]:
    return {"type": "command", "id": f"c-{next(_ids)}", "action": action, "target": target, "source": source}


class GameLink:
    """Minimal connection; Phase 2 adds reconnect, state stream and event dispatch."""

    def __init__(self, host: str = "127.0.0.1", port: int = 47017) -> None:
        self.host, self.port = host, port
        self.reader: asyncio.StreamReader | None = None
        self.writer: asyncio.StreamWriter | None = None

    async def connect(self) -> dict[str, Any]:
        self.reader, self.writer = await asyncio.open_connection(self.host, self.port)
        await self.send(hello())
        return await self.recv()

    async def send(self, msg: dict[str, Any]) -> None:
        assert self.writer is not None
        self.writer.write(encode(msg))
        await self.writer.drain()

    async def recv(self) -> dict[str, Any]:
        assert self.reader is not None
        line = await self.reader.readline()
        if not line:
            raise ConnectionError("game closed the connection")
        return json.loads(line)
