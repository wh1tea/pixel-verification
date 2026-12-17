#!/usr/bin/env python3
"""Report central-region color statistics for one or more images.

Uses only Pillow and the standard library. Typical use: checking that a screen
fault (for example a tinted or washed-out panel) is really visible in captured
screenshots, independent of app bars / status bar / navigation bar.

For every input image a JSON object is emitted with:
  file              path exactly as given on the command line
  width, height     original pixel dimensions
  central_region    {left, top, right, bottom, margin}; right/bottom are
                    exclusive (PIL crop box). Only the middle band of the image
                    is analyzed: --margin is the TOTAL fraction of height
                    removed, split equally between top and bottom; full width
                    is kept. Default 0.25 removes 12.5% top and 12.5% bottom
                    (300 px each on a 2400 px tall screenshot, as before).
  mean_rgb          per-channel arithmetic mean over central-region pixels,
                    rounded to 2 decimals
  median_rgb        per-channel median (average of the two middle values for an
                    even pixel count), rounded to 2 decimals
  dominant_colors   up to --top-colors entries, most frequent first:
                    {"rgb": [r, g, b], "share": fraction of central pixels
                    rounded to 4 decimals}. Counts are exact whenever the
                    central region has at most MAX_EXACT_COLORS (262,144)
                    distinct RGB values, which covers flat UI and screenshots.
                    Above that limit Pillow median-cut quantization is used,
                    so colors are close representatives of photographic content.

Images are converted to RGB before analysis (alpha is ignored/dropped).
Output: a JSON array on stdout, one object per input file in argument order.
On an unreadable/invalid image an error is written to stderr and the exit code
is 1 with no partial stdout; invalid arguments exit 2 via argparse.
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from typing import List, Sequence, Tuple

from PIL import Image


def _channel_mean(channel_counts: Sequence[int], total: int) -> float:
    return sum(i * n for i, n in enumerate(channel_counts)) / total


def _channel_median(channel_counts: Sequence[int], total: int) -> float:
    """Exact median of 0..255 values from a histogram; average of middle pair."""
    p_lo = (total - 1) // 2
    p_hi = total // 2
    seen = 0
    lo = hi = None
    for value, count in enumerate(channel_counts):
        if count == 0:
            continue
        nxt = seen + count
        if lo is None and p_lo < nxt:
            lo = value
        if hi is None and p_hi < nxt:
            hi = value
            break
        seen = nxt
    assert lo is not None and hi is not None
    return (lo + hi) / 2.0


MAX_EXACT_COLORS = 262144


def _dominant_colors(crop: Image.Image, top_colors: int, total: int) -> List[dict]:
    counts = {}
    exact = crop.getcolors(maxcolors=MAX_EXACT_COLORS)
    if exact is not None:
        for count, color in exact:
            rgb = tuple(int(v) for v in color)
            counts[rgb] = counts.get(rgb, 0) + count
    else:
        # Too many distinct colors for exact counting (typically a photo):
        # approximate with Pillow median-cut quantization.
        quantized = crop.quantize(
            colors=top_colors,
            method=Image.Quantize.MEDIANCUT,
            dither=Image.Dither.NONE,
        )
        palette = quantized.getpalette("RGB") or []
        for count, index in quantized.getcolors(maxcolors=256) or []:
            rgb = tuple(int(v) for v in palette[index * 3:index * 3 + 3])
            counts[rgb] = counts.get(rgb, 0) + count
    ranked = sorted(counts.items(), key=lambda item: (-item[1], item[0]))[:top_colors]
    return [
        {"rgb": list(rgb), "share": round(count / total, 4)}
        for rgb, count in ranked
    ]


def analyze_image(path: str, margin: float, top_colors: int) -> dict:
    with Image.open(path) as opened:
        opened.load()
        width, height = opened.size
        rgb = opened.convert("RGB")

    # Total excluded fraction of height is split equally top/bottom; keep full width.
    trim = int(round(height * margin / 2.0))
    top = trim
    bottom = height - trim
    if bottom <= top:
        raise ValueError(
            f"margin {margin} leaves no pixels in the central region of {path} "
            f"({width}x{height})"
        )
    left, right = 0, width
    crop = rgb.crop((left, top, right, bottom))
    total = crop.width * crop.height
    histogram = crop.histogram()
    means = []
    medians = []
    for channel in range(3):
        counts = histogram[channel * 256:(channel + 1) * 256]
        means.append(round(_channel_mean(counts, total), 2))
        medians.append(round(_channel_median(counts, total), 2))
    return {
        "file": path,
        "width": width,
        "height": height,
        "central_region": {
            "left": left,
            "top": top,
            "right": right,
            "bottom": bottom,
            "margin": margin,
        },
        "mean_rgb": means,
        "median_rgb": medians,
        "dominant_colors": _dominant_colors(crop, top_colors, total),
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Report central-region mean/median RGB and dominant colors for images.",
    )
    parser.add_argument("files", nargs="+", metavar="FILE", help="image file(s) to analyze")
    parser.add_argument(
        "--margin",
        type=float,
        default=0.25,
        help="total fraction of height trimmed, split top/bottom; 0 <= margin < 0.5 (default: 0.25)",
    )
    parser.add_argument(
        "--top-colors",
        type=int,
        default=5,
        metavar="N",
        help="number of dominant colors to report, 1-256 (default: 5)",
    )
    return parser


def main(argv: Sequence[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    if not math.isfinite(args.margin) or not (0.0 <= args.margin < 0.5):
        parser.error("--margin must be a finite number with 0 <= margin < 0.5")
    if not (1 <= args.top_colors <= 256):
        parser.error("--top-colors must be between 1 and 256")

    try:
        results = [analyze_image(path, args.margin, args.top_colors) for path in args.files]
    except (OSError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1
    print(json.dumps(results, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
