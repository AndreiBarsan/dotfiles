#!/usr/bin/env python3
"""Compact powerline's tmux window labels: '  0* | claude   ' -> ' 0*: claude '.

Powerline bakes machine-specific color chunks (#[fg=...,bg=...]) into
window-status-format / window-status-current-format when 'powerline-config
tmux setup' runs. This script rebuilds those formats from the baked chunks,
dropping the padding spaces and the soft-divider glyph, so it must run AFTER
setup (see tmux.conf) and works with any colorscheme.
"""
import re
import subprocess
import sys

CHUNK = re.compile(r"#\[[^\]]*\]")
HARD_DIVIDER = ""  # powerline arrow glyph


def get(option):
    out = subprocess.run(
        ["tmux", "show", "-gv", option], capture_output=True, text=True
    )
    return out.stdout.rstrip("\n")


def set_option(option, value):
    subprocess.run(["tmux", "set", "-g", option, value], check=True)


def main():
    fmt = get("window-status-format")
    cur = get("window-status-current-format")
    chunks = CHUNK.findall(fmt)
    cur_chunks = CHUNK.findall(cur)
    # Leave the formats alone if powerline's setup did not run or its output
    # shape changed (e.g. a different powerline version).
    if len(chunks) < 3 or len(cur_chunks) < 4:
        return 0

    # Inactive: number+flags in the dim color, name in window-status-style.
    set_option(
        "window-status-format",
        chunks[0] + " #I#{?window_flags,#F,}:#[default] #W ",
    )
    # Current: keep the arrow transitions in/out of the colored blob.
    set_option(
        "window-status-current-format",
        cur_chunks[0]
        + HARD_DIVIDER
        + " "
        + cur_chunks[1]
        + "#I#F: "
        + cur_chunks[2]
        + "#W "
        + cur_chunks[3]
        + HARD_DIVIDER,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
