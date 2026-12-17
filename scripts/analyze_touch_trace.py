#!/usr/bin/env python3
"""Summarize a getevent touch trace into per-touch-session JSON statistics.

Input: a text trace as produced by `adb shell getevent -lt ...` (lines like
`[  123.456789] EV_ABS       ABS_MT_POSITION_X    000003c0`).
Output: JSON summary printed to stdout, and optionally written to a file.

Usage:
  analyze_touch_trace.py TRACE
  analyze_touch_trace.py TRACE -o OUT.json
  analyze_touch_trace.py TRACE OUT.json        # legacy positional form, still accepted

Parsing semantics are unchanged from the original Pixel verification script:
  - Only lines matching `[timestamp] EV_ABS|EV_KEY|EV_SYN CODE VALUE` are read.
  - EV_ABS values are hexadecimal integers; unparseable ones are skipped.
    ABS_MT_TRACKING_ID / _X / _Y / _PRESSURE / _TOUCH_MAJOR update session state.
  - EV_KEY BTN_TOUCH DOWN starts a session; UP closes it (if a session is open),
    appending the final UP point; a trailing unclosed session is still recorded.
  - EV_SYN SYN_REPORT while touching appends a sampled point when tracking id
    >= 0 and X/Y are known.
  - Statistics use the same field names, rounding and formulas as before.

Fix versus the original: an empty trace no longer raises NameError;
line_count is 0. Non-empty traces produce identical summaries.
"""
from __future__ import annotations

import argparse
import json
import re
import statistics
import sys
from pathlib import Path
from typing import Optional, Sequence

PAT = re.compile(r"^\[\s*([0-9.]+)\]\s+(\S+)\s+(\S+)\s+(\S+)")


def parse_trace(text: str):
    sessions = []
    cur = None
    touching = False
    tid = None
    x = None
    y = None
    pressure = None
    major = None
    ln = 0
    for ln, line in enumerate(text.splitlines(), 1):
        m = PAT.match(line.strip())
        if not m:
            continue
        ts = float(m.group(1))
        typ = m.group(2)
        code = m.group(3)
        val = m.group(4)
        if typ == "EV_ABS":
            try:
                iv = int(val, 16)
            except ValueError:
                continue
            if code == "ABS_MT_TRACKING_ID":
                tid = iv
            elif code == "ABS_MT_POSITION_X":
                x = iv
            elif code == "ABS_MT_POSITION_Y":
                y = iv
            elif code == "ABS_MT_PRESSURE":
                pressure = iv
            elif code == "ABS_MT_TOUCH_MAJOR":
                major = iv
        elif typ == "EV_KEY" and code == "BTN_TOUCH":
            if val == "DOWN":
                touching = True
                cur = {"start": ts, "last": ts, "points": [], "line": ln, "ended": False}
            elif val == "UP" and cur is not None:
                cur["last"] = ts
                cur["ended"] = True
                cur["up_line"] = ln
                cur["points"].append(
                    {"t": ts, "x": x, "y": y, "p": pressure, "major": major, "syn": False}
                )
                sessions.append(cur)
                cur = None
                touching = False
                tid = -1
        elif (
            typ == "EV_SYN"
            and code == "SYN_REPORT"
            and touching
            and cur is not None
            and tid is not None
            and tid >= 0
            and x is not None
            and y is not None
        ):
            cur["last"] = ts
            cur["points"].append(
                {"t": ts, "x": x, "y": y, "p": pressure, "major": major, "syn": True}
            )
    if cur is not None:
        sessions.append(cur)
    return sessions, ln


def session_stats(s) -> dict:
    pts = s["points"]
    xs = [p["x"] for p in pts]
    ys = [p["y"] for p in pts]
    if not xs:
        return {"n": 0}
    steps = [
        ((pts[i]["x"] - pts[i - 1]["x"]) ** 2 + (pts[i]["y"] - pts[i - 1]["y"]) ** 2) ** 0.5
        for i in range(1, len(pts))
    ]
    dt = [pts[i]["t"] - pts[i - 1]["t"] for i in range(1, len(pts))]
    return {
        "n": len(pts),
        "t0": round(s["start"], 3),
        "t1": round(s["last"], 3),
        "dur_s": round(s["last"] - s["start"], 3),
        "ended": s["ended"],
        "line": s["line"],
        "xmin": min(xs),
        "xmax": max(xs),
        "ymin": min(ys),
        "ymax": max(ys),
        "mean_dt_s": round(statistics.mean(dt), 4) if dt else None,
        "max_dt_s": round(max(dt), 4) if dt else None,
        "max_step_px": round(max(steps), 1) if steps else None,
        "median_step_px": round(statistics.median(steps), 2) if steps else None,
    }


def summarize(src: Path, text: Optional[str] = None) -> dict:
    if text is None:
        text = src.read_text(errors="replace")
    sessions, ln = parse_trace(text)
    allpts = [p for s in sessions for p in s["points"]]
    return {
        "source": str(src),
        "line_count": ln,
        "session_count": len(sessions),
        "completed_sessions": sum(1 for s in sessions if s["ended"]),
        "total_syn_points": len(allpts),
        "x_overall": [min(p["x"] for p in allpts), max(p["x"] for p in allpts)] if allpts else None,
        "y_overall": [min(p["y"] for p in allpts), max(p["y"] for p in allpts)] if allpts else None,
        "sessions": [session_stats(s) for s in sessions],
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Summarize a getevent touch trace (JSON on stdout, optional file).",
    )
    parser.add_argument("trace", help="input getevent trace file")
    parser.add_argument("legacy_out_json", nargs="?", metavar="OUT_JSON", help="legacy positional output path (optional; same as -o)")
    parser.add_argument("-o", "--output", dest="output", metavar="OUT_JSON", help="also write the JSON summary to OUT_JSON (UTF-8)")
    return parser


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    if args.legacy_out_json is not None and args.output is not None:
        parser.error("give the output path either positionally or with -o/--output, not both")
    out_json = args.output if args.output is not None else args.legacy_out_json

    src = Path(args.trace)
    summary = summarize(src)
    text = json.dumps(summary, ensure_ascii=False, indent=2)
    if out_json is not None:
        Path(out_json).write_text(text, encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
