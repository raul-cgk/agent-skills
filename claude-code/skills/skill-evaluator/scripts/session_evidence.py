#!/usr/bin/env python3
"""Resolve local Claude Code or Codex sessions into hashed evidence graphs."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterable
from urllib.parse import urlparse


SPAWN_NAMES = {"Agent", "spawn_agent", "collaboration.spawn_agent"}
DISPLAY_KEYS = (
    "command",
    "description",
    "prompt",
    "subagent_type",
    "task_name",
    "target",
    "file_path",
    "skill",
    "to",
)


class ResolutionError(RuntimeError):
    pass


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def read_jsonl(path: Path) -> Iterable[tuple[int, dict[str, Any]]]:
    with path.open(encoding="utf-8", errors="replace") as handle:
        for number, line in enumerate(handle, 1):
            if not line.strip():
                continue
            try:
                value = json.loads(line)
            except json.JSONDecodeError:
                continue
            if isinstance(value, dict):
                yield number, value


def normalize_locator(value: str) -> str:
    candidate = value.strip()
    parsed = urlparse(candidate)
    if parsed.scheme and parsed.path:
        candidate = parsed.path.rstrip("/").split("/")[-1]
    if candidate.endswith(".jsonl"):
        candidate = candidate[:-6]
    return candidate


def walk(value: Any) -> Iterable[dict[str, Any]]:
    if isinstance(value, dict):
        yield value
        for child in value.values():
            yield from walk(child)
    elif isinstance(value, list):
        for child in value:
            yield from walk(child)


def tool_uses(value: dict[str, Any]) -> Iterable[dict[str, Any]]:
    for item in walk(value):
        if item.get("type") in {"tool_use", "function_call", "custom_tool_call"}:
            if isinstance(item.get("name"), str):
                yield item


def agent_ids(value: Any) -> set[str]:
    found: set[str] = set()
    for item in walk(value):
        for key in ("agentId", "agent_id"):
            candidate = item.get(key)
            if isinstance(candidate, str) and candidate:
                found.add(candidate.removeprefix("agent-"))
    return found


def artifact(path: Path, kind: str, **extra: Any) -> dict[str, Any]:
    stat = path.stat()
    return {
        "kind": kind,
        "path": str(path.resolve()),
        "sha256": sha256(path),
        "size_bytes": stat.st_size,
        "mtime_ns": stat.st_mtime_ns,
        **extra,
    }


def choose(candidates: list[Path], locator: str) -> Path:
    unique = sorted({path.resolve() for path in candidates if path.is_file()})
    if not unique:
        raise ResolutionError(
            f"no local transcript matched {locator!r}; provide the main JSONL path"
        )
    if len(unique) > 1:
        rendered = "\n".join(f"- {path}" for path in unique)
        raise ResolutionError(
            f"multiple local transcripts matched {locator!r}; provide one path:\n{rendered}"
        )
    return unique[0]


def find_claude_root(config: Path, locator: str) -> Path:
    supplied = Path(locator).expanduser()
    if supplied.is_file():
        return supplied.resolve()

    token = normalize_locator(locator)
    projects = config / "projects"
    candidates = list(projects.glob(f"*/{token}.jsonl"))
    if candidates:
        return choose(candidates, locator)

    needle = locator.encode()
    if token != locator:
        needle_options = (needle, token.encode())
    else:
        needle_options = (needle,)
    for path in projects.glob("*/*.jsonl"):
        try:
            data = path.read_bytes()
        except OSError:
            continue
        if any(needle_value in data for needle_value in needle_options):
            candidates.append(path)
    return choose(candidates, locator)


def claude_team_children(config: Path, root_id: str) -> list[tuple[str, Path, Path]]:
    children: list[tuple[str, Path, Path]] = []
    projects = config / "projects"
    session_index = {
        path.stem: path for path in projects.glob("*/*.jsonl") if path.is_file()
    }
    for team_file in (config / "teams").glob("*/config.json"):
        try:
            data = json.loads(team_file.read_text())
        except (OSError, json.JSONDecodeError):
            continue
        if root_id not in json.dumps(data, sort_keys=True):
            continue
        for item in walk(data):
            session_id = item.get("sessionId") or item.get("session_id")
            if not isinstance(session_id, str) or session_id == root_id:
                continue
            transcript = session_index.get(session_id)
            if transcript:
                children.append((session_id, transcript, team_file))
    return children


def claude_transcript_facts(path: Path) -> tuple[int, set[str], set[str], str | None]:
    spawn_events = 0
    spawn_tool_ids: set[str] = set()
    returned_agent_ids: set[str] = set()
    cwd = None
    for _, event in read_jsonl(path):
        cwd = cwd or event.get("cwd")
        for use in tool_uses(event):
            if use.get("name") not in SPAWN_NAMES:
                continue
            spawn_events += 1
            tool_id = use.get("id")
            if isinstance(tool_id, str) and tool_id:
                spawn_tool_ids.add(tool_id)
        if isinstance(event.get("toolUseResult"), (dict, list)):
            returned_agent_ids.update(agent_ids(event["toolUseResult"]))
    return spawn_events, spawn_tool_ids, returned_agent_ids, cwd


def resolve_claude(config: Path, locator: str) -> dict[str, Any]:
    root = find_claude_root(config, locator)
    root_id = root.stem
    nodes: list[dict[str, Any]] = []
    nodes_by_id: dict[str, dict[str, Any]] = {}
    aliases_by_id: dict[str, set[str]] = {}
    metadata_tool_ids: dict[str, str] = {}
    spawn_counts: dict[str, int] = {}
    spawn_tool_owners: dict[str, str] = {}
    returned_ids_by_owner: dict[str, set[str]] = {}
    recovered_ids: set[str] = set()
    output_paths: set[Path] = set()
    visited_session_roots: set[str] = set()
    queued_session_roots: set[str] = {root_id}
    session_queue = [(root_id, root, None, "root", None)]
    cwd = None

    while session_queue:
        session_id, transcript, parent, relation, team_file = session_queue.pop(0)
        if session_id in visited_session_roots:
            continue
        visited_session_roots.add(session_id)

        if session_id not in nodes_by_id:
            node = {
                "id": session_id,
                "parent": parent,
                "relation": relation,
                "transcript": artifact(
                    transcript,
                    "transcript" if relation == "root" else "teammate_transcript",
                ),
                "_resolved_parent": relation == "root" or team_file is not None,
            }
            if team_file is not None:
                node["team_metadata"] = artifact(team_file, "team_metadata")
            nodes.append(node)
            nodes_by_id[session_id] = node
            aliases_by_id[session_id] = {session_id}
            recovered_ids.add(session_id)

        session_dir = transcript.with_suffix("")
        transcript_actors: list[tuple[str, Path]] = [(session_id, transcript)]
        for child in sorted((session_dir / "subagents").glob("agent-*.jsonl")):
            child_id = child.stem.removeprefix("agent-")
            if child_id in nodes_by_id:
                existing = nodes_by_id[child_id]["transcript"]["path"]
                if Path(existing) != child.resolve():
                    raise ResolutionError(
                        f"duplicate Claude agent id {child_id!r} in the session graph"
                    )
                continue

            meta = child.with_suffix(".meta.json")
            meta_value = {}
            if meta.is_file():
                try:
                    meta_value = json.loads(meta.read_text())
                except (OSError, json.JSONDecodeError):
                    meta_value = {}
            task_kind = meta_value.get("taskKind")
            child_relation = (
                "agent_team_teammate"
                if task_kind == "in_process_teammate"
                else "subagent"
            )
            node = {
                "id": child_id,
                "parent": session_id,
                "relation": child_relation,
                "task_kind": task_kind or "unknown",
                "transcript": artifact(child, "subagent_transcript"),
                "_resolved_parent": False,
            }
            aliases = {child_id}
            if meta.is_file():
                node["metadata"] = artifact(meta, "subagent_metadata")
                name = meta_value.get("name")
                if isinstance(name, str) and name:
                    aliases.add(name)
                    aliases.add(f"{name}@session-{session_id}")
                    team_name = meta_value.get("teamName")
                    if isinstance(team_name, str) and team_name:
                        aliases.add(f"{name}@{team_name}")
                tool_id = meta_value.get("toolUseId")
                if isinstance(tool_id, str) and tool_id:
                    metadata_tool_ids[child_id] = tool_id
            nodes.append(node)
            nodes_by_id[child_id] = node
            aliases_by_id[child_id] = aliases
            recovered_ids.update(aliases)
            transcript_actors.append((child_id, child))

        for actor_id, actor_transcript in transcript_actors:
            count, tool_ids, returned_ids, actor_cwd = claude_transcript_facts(
                actor_transcript
            )
            if actor_id == root_id:
                cwd = cwd or actor_cwd
            spawn_counts[actor_id] = spawn_counts.get(actor_id, 0) + count
            returned_ids_by_owner.setdefault(actor_id, set()).update(returned_ids)
            for tool_id in tool_ids:
                owner = spawn_tool_owners.setdefault(tool_id, actor_id)
                if owner != actor_id:
                    raise ResolutionError(
                        f"duplicate Claude spawn tool id {tool_id!r}"
                    )

        tasks = session_dir / "tasks"
        if tasks.is_dir():
            output_paths.update(path for path in tasks.rglob("*") if path.is_file())

        for child_session, child_transcript, child_team_file in claude_team_children(
            config, session_id
        ):
            if child_session in visited_session_roots:
                continue
            if child_session not in nodes_by_id:
                node = {
                    "id": child_session,
                    "parent": session_id,
                    "relation": "agent_team_teammate",
                    "transcript": artifact(
                        child_transcript, "teammate_transcript"
                    ),
                    "team_metadata": artifact(child_team_file, "team_metadata"),
                    "_resolved_parent": True,
                }
                nodes.append(node)
                nodes_by_id[child_session] = node
                aliases_by_id[child_session] = {child_session}
                recovered_ids.add(child_session)
            if child_session not in queued_session_roots:
                queued_session_roots.add(child_session)
                session_queue.append(
                    (
                        child_session,
                        child_transcript,
                        session_id,
                        "agent_team_teammate",
                        child_team_file,
                    )
                )

    for child_id, tool_id in metadata_tool_ids.items():
        owner = spawn_tool_owners.get(tool_id)
        if owner is None:
            continue
        nodes_by_id[child_id]["parent"] = owner
        nodes_by_id[child_id]["_resolved_parent"] = True

    for owner, returned_ids in returned_ids_by_owner.items():
        for child_id, aliases in aliases_by_id.items():
            if child_id == root_id or not (returned_ids & aliases):
                continue
            node = nodes_by_id[child_id]
            if node["_resolved_parent"] and node["parent"] != owner:
                continue
            node["parent"] = owner
            node["_resolved_parent"] = True

    resolved_children: dict[str, int] = {
        actor_id: 0 for actor_id in spawn_counts
    }
    for node in nodes:
        parent_id = node["parent"]
        if node["_resolved_parent"] and parent_id in resolved_children:
            resolved_children[parent_id] += 1

    spawn_events = sum(spawn_counts.values())
    missing_ids = sorted(
        set().union(*returned_ids_by_owner.values()) - recovered_ids
        if returned_ids_by_owner
        else set()
    )
    missing_count = sum(
        max(0, count - resolved_children.get(actor_id, 0))
        for actor_id, count in spawn_counts.items()
    )
    coverage = "PARTIAL" if missing_ids or missing_count else "COMPLETE"

    for legacy_root in Path("/tmp").glob("claude-*"):
        if not legacy_root.is_dir():
            continue
        output_paths.update(
            path
            for path in legacy_root.rglob("*.output")
            if path.parent.name == "tasks"
            and path.parent.parent.name in visited_session_roots
        )
    outputs = [artifact(path, "task_output") for path in sorted(output_paths)]

    for node in nodes:
        node.pop("_resolved_parent", None)
    nodes.sort(key=lambda node: (node["parent"] is not None, node["id"]))
    return {
        "schema_version": 1,
        "runtime": "claude-code",
        "root_session_id": root_id,
        "cwd": cwd or "unknown",
        "captured_at": datetime.now(timezone.utc).isoformat(),
        "session_graph": nodes,
        "outputs": outputs,
        "coverage": {
            "status": coverage,
            "spawn_events_observed": spawn_events,
            "child_transcripts_recovered": len(nodes) - 1,
            "missing_agent_ids": missing_ids,
            "unmatched_spawn_events": missing_count,
        },
    }


def codex_metadata(path: Path) -> dict[str, Any] | None:
    for _, event in read_jsonl(path):
        if event.get("type") != "session_meta":
            continue
        payload = event.get("payload")
        return payload if isinstance(payload, dict) else None
    return None


def resolve_codex(config: Path, locator: str) -> dict[str, Any]:
    supplied = Path(locator).expanduser()
    token = normalize_locator(locator)
    entries: dict[str, tuple[Path, dict[str, Any]]] = {}
    id_candidates: list[Path] = []
    alias_candidates: list[Path] = []
    filename_candidates: list[Path] = []
    for path in (config / "sessions").rglob("*.jsonl"):
        meta = codex_metadata(path)
        if not meta:
            continue
        session_id = str(meta.get("id") or meta.get("session_id") or "")
        if not session_id:
            continue
        entries[session_id] = (path, meta)
        if supplied.is_file() and path.resolve() == supplied.resolve():
            id_candidates.append(path)
        elif token == session_id:
            id_candidates.append(path)
        elif token == str(meta.get("session_id") or ""):
            alias_candidates.append(path)
        elif token and token in path.stem:
            filename_candidates.append(path)

    root_path = choose(
        id_candidates or filename_candidates or alias_candidates,
        locator,
    )
    root_meta = codex_metadata(root_path) or {}
    root_id = str(root_meta.get("id") or root_meta.get("session_id"))
    selected = {root_id}
    changed = True
    while changed:
        changed = False
        for session_id, (_, meta) in entries.items():
            if meta.get("parent_thread_id") in selected and session_id not in selected:
                selected.add(session_id)
                changed = True

    nodes = []
    spawn_events = 0
    direct_children: dict[str, int] = {session_id: 0 for session_id in selected}
    for session_id in selected:
        path, meta = entries[session_id]
        parent = meta.get("parent_thread_id")
        if parent in direct_children:
            direct_children[parent] += 1
        local_spawns = 0
        for _, event in read_jsonl(path):
            for use in tool_uses(event):
                name = use.get("name")
                if name in SPAWN_NAMES or (
                    isinstance(name, str) and name.endswith("__spawn_agent")
                ):
                    local_spawns += 1
        spawn_events += local_spawns
        nodes.append(
            {
                "id": session_id,
                "parent": parent if parent in selected else None,
                "relation": "root" if session_id == root_id else "subagent",
                "source": meta.get("source", "unknown"),
                "spawn_events_observed": local_spawns,
                "transcript": artifact(path, "transcript"),
            }
        )

    missing_count = sum(
        max(0, node["spawn_events_observed"] - direct_children[node["id"]])
        for node in nodes
    )
    coverage = "PARTIAL" if missing_count else "COMPLETE"
    nodes.sort(key=lambda node: (node["parent"] is not None, node["id"]))
    return {
        "schema_version": 1,
        "runtime": "codex",
        "root_session_id": root_id,
        "cwd": root_meta.get("cwd", "unknown"),
        "captured_at": datetime.now(timezone.utc).isoformat(),
        "session_graph": nodes,
        "outputs": [],
        "coverage": {
            "status": coverage,
            "spawn_events_observed": spawn_events,
            "child_transcripts_recovered": len(nodes) - 1,
            "missing_agent_ids": [],
            "unmatched_spawn_events": missing_count,
        },
    }


def clip(value: Any, limit: int = 180) -> str:
    text = re.sub(r"\s+", " ", str(value or "")).strip()
    return text[:limit] + ("…" if len(text) > limit else "")


def skeleton(paths: list[Path]) -> None:
    for path in paths:
        print(f"## {path}")
        for number, event in read_jsonl(path):
            parts = []
            event_type = event.get("type", "?")
            message = event.get("message")
            role = message.get("role", "") if isinstance(message, dict) else ""
            for use in tool_uses(event):
                raw_input = use.get("input") or use.get("arguments") or {}
                if isinstance(raw_input, str):
                    try:
                        raw_input = json.loads(raw_input)
                    except json.JSONDecodeError:
                        raw_input = {"input": raw_input}
                details = []
                if isinstance(raw_input, dict):
                    details = [
                        f"{key}={clip(raw_input[key], 100)}"
                        for key in DISPLAY_KEYS
                        if key in raw_input
                    ]
                suffix = " " + " ".join(details) if details else ""
                parts.append(f"TOOL[{use.get('name')}]{suffix}")
            if isinstance(message, dict):
                content = message.get("content")
                if isinstance(content, str):
                    parts.append(f"TEXT {clip(content, 220)}")
                elif isinstance(content, list):
                    for block in content:
                        if isinstance(block, dict) and block.get("type") == "text":
                            parts.append(f"TEXT {clip(block.get('text'), 220)}")
            elif isinstance(event.get("content"), str):
                parts.append(f"TEXT {clip(event['content'], 220)}")
            print(f"{number:>5} [{event_type}/{role}] " + " | ".join(parts))


def write_output(value: dict[str, Any], output: str | None) -> None:
    rendered = json.dumps(value, indent=2, sort_keys=True) + "\n"
    if not output:
        sys.stdout.write(rendered)
        return
    destination = Path(output).expanduser()
    if destination.exists():
        raise ResolutionError(f"refusing to overwrite evidence graph: {destination}")
    destination.parent.mkdir(parents=True, exist_ok=True)
    temporary = destination.with_suffix(destination.suffix + ".tmp")
    temporary.write_text(rendered)
    temporary.replace(destination)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    subparsers = parser.add_subparsers(dest="command", required=True)

    resolve = subparsers.add_parser("resolve")
    resolve.add_argument(
        "--runtime",
        choices=("auto", "claude-code", "codex"),
        default="auto",
    )
    resolve.add_argument("--session", required=True)
    resolve.add_argument("--config-dir")
    resolve.add_argument("--output")

    outline = subparsers.add_parser("skeleton")
    outline.add_argument("paths", nargs="+", type=Path)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    try:
        if args.command == "skeleton":
            skeleton([path.expanduser() for path in args.paths])
            return 0
        if args.runtime == "claude-code":
            config = Path(args.config_dir or "~/.claude").expanduser()
            result = resolve_claude(config, args.session)
        elif args.runtime == "codex":
            config = Path(args.config_dir or "~/.codex").expanduser()
            result = resolve_codex(config, args.session)
        else:
            if args.config_dir:
                raise ResolutionError("--config-dir requires an explicit runtime")
            attempts = []
            errors = []
            for runtime, config, resolver in (
                ("claude-code", Path("~/.claude").expanduser(), resolve_claude),
                ("codex", Path("~/.codex").expanduser(), resolve_codex),
            ):
                try:
                    attempts.append((runtime, resolver(config, args.session)))
                except (OSError, ResolutionError) as error:
                    errors.append(f"{runtime}: {error}")
            if len(attempts) != 1:
                detail = "; ".join(errors)
                if attempts:
                    detail = "matched both local runtimes"
                raise ResolutionError(
                    f"runtime auto-detection requires exactly one match: {detail}"
                )
            result = attempts[0][1]
        write_output(result, args.output)
        return 0
    except (OSError, ResolutionError) as error:
        print(f"session evidence error: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
