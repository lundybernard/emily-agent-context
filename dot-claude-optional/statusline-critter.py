#!/usr/bin/env python3
"""Status-line critter: draw an animated ASCII figure onto the status-line rows.

The bash status line builds its left-hand content and pipes it here, one row per
line; this script returns the same rows with a critter drawn on. Alignment is
display-width aware (ANSI stripped, wide CJK/emoji glyphs counted as 2 cells) so
art stays put regardless of what's in the left text.

Usage:
    <left rows on stdin> | statusline-critter.py --width N [--critter NAME]

  --width    usable render width in columns (art is kept within this; nothing
             is allowed past it, so the harness never appends its own ellipsis)
  --critter  which figure to draw (default: $STATUSLINE_CRITTER or "cat")

Animation model:
    A monotonic tick counter per session is persisted between renders and
    advances by 1 each time that session's status line refreshes (per
    conversation update and per refreshInterval tick). One counter per
    session keeps every frame visible: sessions sharing a counter would each
    see only every Nth tick.
    Critters derive their frame / phase from the tick.

Adding art:
    A critter is a renderer: render(left_rows, width, tick) -> list[str].
    - Static art: register via make_static(color, frames); each frame is a list
      of equal-width rows, drawn flush-right across the bottom rows.
    - Custom art: write your own renderer (see render_snake) for figures that
      need their own layout, color, or per-tick generation.
    Register it in CRITTERS.
"""
import argparse
import os
import re
import sys
import time
import unicodedata

STATE_DIR = os.path.expanduser("~/.claude/.statusline-anim")
STATE_TTL = 24 * 3600               # seconds before an idle session's counter is pruned
ANSI = re.compile(r"\x1b\[[0-9;]*m")
OSC = re.compile(r"\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)")  # OSC sequences (e.g. hyperlinks)
RESET = "\033[0m"


# --- shared helpers --------------------------------------------------------
def display_width(s):
    """Visible column width: strip ANSI/OSC escapes, count wide (CJK/emoji) glyphs as 2."""
    s = OSC.sub("", s)
    s = ANSI.sub("", s)
    return sum(2 if unicodedata.east_asian_width(c) in ("W", "F") else 1 for c in s)


def fit(rows, n):
    """Pad/trim a row list to exactly n rows (top-aligned)."""
    rows = list(rows)
    while len(rows) < n:
        rows.append("")
    return rows[:n]


def advance_tick(session):
    """Return the session's current tick, then persist tick+1. Each session
    advances its own counter one step per render; counters idle past
    STATE_TTL are pruned on the way."""
    state = os.path.join(STATE_DIR, session or "shared")
    try:
        with open(state) as f:
            tick = int(f.read().strip())
    except (OSError, ValueError):
        tick = 0
    try:
        os.makedirs(STATE_DIR, exist_ok=True)
        with open(state, "w") as f:
            f.write(str((tick + 1) % 1_000_000))
        prune_counters(state)
    except OSError:
        pass
    return tick


def prune_counters(keep):
    """Remove counters not updated within STATE_TTL, except `keep`."""
    cutoff = time.time() - STATE_TTL
    for name in os.listdir(STATE_DIR):
        path = os.path.join(STATE_DIR, name)
        if path != keep and os.path.getmtime(path) < cutoff:
            os.remove(path)


# --- static art ------------------------------------------------------------
def make_static(color, frames):
    """Build a renderer that draws `frames` flush-right across the bottom rows.
    Each frame is a list of equal-width ASCII rows; the cycle advances per tick."""

    def render(left, width, tick):
        fig = frames[tick % len(frames)]
        figw = max(len(row) for row in fig)  # ASCII art => len == display width
        n = max(len(left), len(fig))
        rows = fit(left, n)
        fig = [""] * (n - len(fig)) + fig    # figure rides the bottom rows
        out = []
        for text, figrow in zip(rows, fig):
            pad = max(width - display_width(text) - figw, 1)
            out.append(text + " " * pad + color + figrow.ljust(figw) + RESET)
        return out

    return render


# --- snake (custom renderer) -----------------------------------------------
# 256-color rainbow: red, orange, yellow, green, cyan, blue, violet.
RAINBOW = [196, 208, 226, 46, 51, 21, 129]

# A snake matching the hand-drawn profile, facing LEFT, on the bottom rows:
#       ------
#     >-\___0 \__        <- snout, head "\___0" with round eye, then back
#           \__o_        <- underside curving into the belly scales
#
# Behavior timeline (looping): slither with the body moving and the tongue
# hidden, then STOP, lift the head one row, flick the tongue twice, lower the
# head, and resume slithering. Body motion = belly scale gaps that vary (1 or 2
# columns) and travel along the body; this phase (and the rainbow flow) advances
# only while slithering, so everything freezes during the pause.
SNAKE_TOP = 1           # head/back/belly ride rows 1..3 when down (4 when lifted)
SNAKE_GAP = 2           # columns between the widest text and the head
SNAKE_BAND_W = 4        # rainbow band width in columns
SNAKE_MIN = 14          # minimum span to draw head + some body

_SLITHER_LEN = 16       # ticks spent slithering between pauses
# Per-tick (lifted?, tongue level) script for the stop-and-flick routine.
# Tongue levels: 0 = none, 1 = " >", 2 = ">~". A flick extends then retracts
# (0 -> 1 -> 2 -> 1 -> 0); the head is lifted throughout, then lowered.
_FLICK = [(1, 1), (1, 2), (1, 1)]
_EVENT = (
    [(1, 0), (1, 0)]            # lift, hold (head up, tongue in)
    + _FLICK + [(1, 0)]         # first flick, then settle
    + _FLICK + [(1, 0)]         # second flick, then settle
    + [(0, 0), (0, 0)]          # lower the head
)
_PERIOD = _SLITHER_LEN + len(_EVENT)


def _behavior(tick):
    """Map tick -> (head lifted?, tongue level, slither phase). Phase counts only
    slither ticks, so motion freezes during the pause and resumes seamlessly."""
    p = tick % _PERIOD
    full = tick // _PERIOD
    if p < _SLITHER_LEN:
        return 0, 0, full * _SLITHER_LEN + p
    lift, tongue = _EVENT[p - _SLITHER_LEN]
    return lift, tongue, full * _SLITHER_LEN + _SLITHER_LEN


# The raised coil as fixed art (7 columns), rows 1-3. 'S' marks a scale slot
# filled with an 'o'/'_' that shifts each tick (the body movement). The default
# (low) body and a short head joiner use the single-column template below; the
# column on each side of a coil is default body = the buffer.
_COIL = (
    " _____ ",     # row1: raised back top
    "/ SSS \\",    # row2: back rises, coil interior scales, back falls
    "S/   \\S",    # row3: belly scale, rise, lifted gap, fall, belly scale
)
_COIL_W = len(_COIL[0])     # 7
_DEFAULT = (" ", "_", "S")  # low body column: blank, back, belly scale
_WAVE_GAP = 4               # default-body columns between coils
_WAVE_PERIOD = _WAVE_GAP + _COIL_W
_WAVE_CONN = 1              # straight low segment joining the head


def _texture(col):
    """Belly scale locked to its body column: depends only on the column index
    (relative to the body start, i.e. the end of the head) — never on row or
    phase. Column-locked, so the 'o's never shimmer or travel; a raised coil
    that lifts a column's scale up one row shows the very same character."""
    return "o" if col % 2 == 0 else "_"


def _wave_rows(n, phase):
    """Three body rows (top, mid, belly = status rows 1-3): a default low body
    with raised coils spaced _WAVE_GAP apart, all travelling with `phase`. The
    coil lifts off the baseline (row 3 empty under it). Scale slots are
    column-locked: a coil lifts a column's belly scale straight up one row."""
    g = ["", "", ""]
    for x in range(n):
        pos = (x - _WAVE_CONN - phase) % _WAVE_PERIOD
        coil_col = pos - _WAVE_GAP             # >= 0 means inside a coil
        # Only draw a coil once its left edge has cleared the head joiner, so a
        # coil straddling the head never shows up missing its leading '/'.
        if coil_col >= 0 and x - coil_col >= _WAVE_CONN:
            tmpl = tuple(row[coil_col] for row in _COIL)
        else:
            tmpl = _DEFAULT
        for r in range(3):
            ch = tmpl[r]
            g[r] += _texture(x) if ch == "S" else ch
    return g[0], g[1], g[2]


def render_snake(left, width, tick):
    rows = fit(left, max(len(left), 4))
    off = len(rows) - 4                     # snake rides the bottom 4 rows
    # Start past the widest line of all rows so the head aligns whether down
    # (rows 1-3) or lifted into row 0.
    start = max(display_width(t) for t in rows) + SNAKE_GAP
    span = width - start
    if span < SNAKE_MIN:
        return rows

    lift, tongue, phase = _behavior(tick)
    eye = "0" if (lift or tick % 6) else "-"       # solid while alert; blinks cruising
    TONGUE = ("  ", " >", ">~")                    # 2-col buffer; ">" is the tongue tip
    HEAD = TONGUE[tongue] + "\\___" + eye
    FACE = HEAD + " \\"                             # head + back connector

    if lift:                       # head reared; dashes ride the row above
        prefixes = [FACE, "       \\ \\", "        \\___"]
        extra = {SNAKE_TOP - 1: "  ------"}
    else:
        prefixes = ["  ------", FACE, "      \\___"]
        extra = {}

    body_start = max(len(p) for p in prefixes)
    body = _wave_rows(max(span - body_start, 0), phase)
    fills = (" ", "_", "_")                         # bridge head prefix -> body edge

    layout = {}
    for k, r in enumerate((SNAKE_TOP, SNAKE_TOP + 1, SNAKE_TOP + 2)):
        p = prefixes[k]
        layout[r] = p + fills[k] * (body_start - len(p)) + body[k]
    for r, art in extra.items():
        layout[r] = art + " " * (span - len(art))

    for i, seg in layout.items():
        i += off
        if not 0 <= i < len(rows):
            continue
        pad = max(start - display_width(rows[i]), 0)
        colored = "".join(
            " " if ch == " "
            else f"\033[38;5;{RAINBOW[((x // SNAKE_BAND_W) - phase) % len(RAINBOW)]}m{ch}"
            for x, ch in enumerate(seg)
        )
        rows[i] = rows[i] + " " * pad + colored + RESET
    return rows


# --- registry --------------------------------------------------------------
CRITTERS = {
    "cat": make_static(
        "\033[1;36m",  # bold cyan
        [
            [r" /\_/\ ", "( o.o )", " > ^ < ", " |   | "],
            [r" /\_/\ ", "( -.- )", " > ^ < ", " |   |~"],
            [r" /\_/\ ", "( o.o )", " > ^ < ", "~|   | "],
            [r" /\_/\ ", "( o.- )", " > ^ < ", " |   | "],
        ],
    ),
    "snake": render_snake,
}

DEFAULT_CRITTER = "cat"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--width", type=int, default=80)
    ap.add_argument(
        "--critter",
        default=os.environ.get("STATUSLINE_CRITTER", DEFAULT_CRITTER),
    )
    ap.add_argument(
        "--session", default="",
        help="session id that owns the tick counter (one counter per session)",
    )
    ap.add_argument(
        "--tick", type=int, default=None,
        help="render this exact tick without touching the shared state "
             "(used by the playback preview); default advances the live counter",
    )
    args = ap.parse_args()

    renderer = CRITTERS.get(args.critter, CRITTERS[DEFAULT_CRITTER])

    left = sys.stdin.read().split("\n")
    if left and left[-1] == "":          # drop the trailing-newline artifact
        left.pop()

    tick = args.tick if args.tick is not None else advance_tick(args.session)
    out = renderer(left, args.width, tick)
    # The TUI left-trims status rows; a row whose left text is empty would
    # start with bare padding spaces and lose its alignment. A zero-width
    # SGR reset in column 0 defeats the trim.
    out = [RESET + row if row.startswith(" ") else row for row in out]
    sys.stdout.write("\n".join(out))


if __name__ == "__main__":
    main()
