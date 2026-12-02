#!/usr/bin/env python3
"""Generate keymap.json: Zed's macOS keymap translated through keyd.

keyd (../keyboard.nix) turns Cmd into Ctrl, so on Linux Zed sees e.g. ctrl-p
where macOS Zed sees cmd-p. This replays Zed's default macOS keymap through
that same translation and keeps only the bindings that differ from Zed's
default Linux keymap, so Zed behaves like it does on the Mac.

Regenerate after a Zed upgrade (keep CMD/CMD_SHIFT/ALT in sync with keyd):

  v=$(zeditor --version | awk '{print $2}')
  for f in default-macos default-linux; do
    curl -fsSLo /tmp/$f.json https://raw.githubusercontent.com/zed-industries/zed/v$v/assets/keymaps/$f.json
  done
  python3 keymap-from-macos.py /tmp/default-macos.json /tmp/default-linux.json keymap.json
"""
import json, re, sys

def strip_jsonc(s):
    out, i, n, in_str = [], 0, len(s), False
    while i < n:
        c = s[i]
        if in_str:
            out.append(c)
            if c == '\\': out.append(s[i+1]); i += 2; continue
            if c == '"': in_str = False
            i += 1; continue
        if c == '"': in_str = True; out.append(c); i += 1; continue
        if s.startswith('//', i):
            while i < n and s[i] != '\n': i += 1
            continue
        if s.startswith('/*', i):
            i = s.index('*/', i) + 2; continue
        out.append(c); i += 1
    t = ''.join(out)
    return re.sub(r',(\s*[\]}])', r'\1', t)

def load(path):
    return json.loads(strip_jsonc(open(path).read()))


MODS = ("ctrl", "alt", "shift", "cmd", "fn", "super")
SYSTEM, AMBIG = "SYSTEM", "AMBIG"

def parse(stroke):
    mods = set()
    while True:
        for m in MODS:
            if stroke.startswith(m + "-") and len(stroke) > len(m) + 1:
                mods.add(m); stroke = stroke[len(m) + 1:]; break
        else:
            return mods, stroke

def fmt(mods, key):
    return "-".join([m for m in ("ctrl", "alt", "shift") if m in mods] + [key])

def norm(seq):
    return " ".join(fmt(*parse(s)) for s in seq.split(" "))

# Mirrors keyboard.nix. SYSTEM = taken by GNOME, never reaches the app.
CMD = {"tab": SYSTEM, "`": SYSTEM, "space": SYSTEM, "h": SYSTEM, "m": SYSTEM,
       "left": "home", "right": "end", "up": "ctrl-home", "down": "ctrl-end",
       "[": "alt-left", "]": "alt-right",
       "{": "ctrl-pageup", "}": "ctrl-pagedown",
       "backspace": "ctrl-shift-backspace", "delete": "ctrl-shift-delete"}
CMD_SHIFT = {"left": "shift-home", "right": "shift-end",
             "up": "ctrl-shift-home", "down": "ctrl-shift-end",
             "3": SYSTEM, "4": SYSTEM, "5": SYSTEM, "tab": SYSTEM, "`": SYSTEM,
             "[": "ctrl-pageup", "]": "ctrl-pagedown",
             "backspace": AMBIG, "delete": AMBIG}
ALT = {"left", "right", "backspace"}  # Option+these -> Ctrl+these

# Tiers: 0 = Cmd(+Shift), the everyday shortcuts; 1 = Option word motion
# remapped by keyd; 2 = everything else. When two mac chords arrive as the
# same Linux chord, the lower tier wins everywhere.
def emit(stroke):
    mods, key = parse(stroke)
    if "fn" in mods:
        return AMBIG, 2
    if "cmd" in mods:
        rest = mods - {"cmd"}
        if "alt" in rest:
            if key in ("left", "right", "up", "down", "backspace", "delete") or key in CMD:
                return AMBIG, 2
            return fmt(rest | {"ctrl"}, key), 2
        if "ctrl" in rest:
            return fmt(rest, key), 2
        if not rest and key in CMD: return CMD[key], 0
        if rest == {"shift"} and key in CMD_SHIFT: return CMD_SHIFT[key], 0
        return fmt(rest | {"ctrl"}, key), 0
    if "alt" in mods and key in ALT:
        return fmt((mods - {"alt"}) | {"ctrl"}, key), 1
    return fmt(mods, key), 2

def emit_seq(seq):
    res = [emit(s) for s in seq.split(" ")]
    chords = [c for c, _ in res]
    if SYSTEM in chords: return SYSTEM, 2
    if AMBIG in chords: return AMBIG, 2
    return " ".join(chords), res[0][1]

def is_terminal(ctx):
    return "Terminal" in ctx.replace("!Terminal", "")

def shell_key(chord):
    # Ctrl+letter in a terminal belongs to the shell (^A, ^D, ^K, ...).
    m, k = parse(chord)
    return " " not in chord and m == {"ctrl"} and len(k) == 1 and k.isalpha() and k != "v"

mac, lin = load(sys.argv[1]), load(sys.argv[2])

lin_map = {}
for b in lin:
    for k, a in b.get("bindings", {}).items():
        lin_map[(b.get("context", ""), norm(k))] = a

stats = {"system": 0, "ambig": 0, "lost_collision": 0, "kept_for_shell": 0,
         "same": 0, "override": 0}
entries = []
for b in mac:
    ctx = b.get("context", "")
    for k, a in b.get("bindings", {}).items():
        e, tier = emit_seq(k)
        if e == SYSTEM: stats["system"] += 1; continue
        if e == AMBIG: stats["ambig"] += 1; continue
        entries.append((ctx, e, tier, k, a))

best_tier = {}
for ctx, e, tier, k, a in entries:
    best_tier[e] = min(best_tier.get(e, 9), tier)

claimed, lost = {}, []
for ctx, e, tier, k, a in entries:
    if tier > best_tier[e] and lin_map.get((ctx, e)) != a:
        stats["lost_collision"] += 1; lost.append((ctx, e, k, a)); continue
    prev = claimed.get((ctx, e))
    if prev is not None and prev[0] <= tier:
        stats["lost_collision"] += 1; lost.append((ctx, e, k, a)); continue
    claimed[(ctx, e)] = (tier, k, a)

blocks, kept_shell = {}, []
for (ctx, e), (tier, k, a) in claimed.items():
    if lin_map.get((ctx, e), "<unbound>") == a:
        stats["same"] += 1; continue
    if is_terminal(ctx) and shell_key(e):
        stats["kept_for_shell"] += 1; kept_shell.append((ctx, e, k, a)); continue
    stats["override"] += 1
    blocks.setdefault(ctx, {})[e] = a

# Keep Zed's own block order so context precedence stays the same.
order = []
for b in mac:
    c = b.get("context", "")
    if c in blocks and c not in order: order.append(c)
out = []
for c in order:
    blk = {"context": c} if c else {}
    blk["bindings"] = dict(sorted(blocks[c].items()))
    out.append(blk)

with open(sys.argv[3], "w") as f:
    f.write("// Generated by keymap-from-macos.py: Zed's macOS keymap as seen through\n"
            "// keyd on firelink. Edit the script, not this file.\n")
    json.dump(out, f, indent=2, ensure_ascii=False)
    f.write("\n")
print(stats, file=sys.stderr)
