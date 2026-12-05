#!/usr/bin/env python3
"""Builds the two Tiger Heli GIF pairs from demo/out/ (run by demo/tiger_pairs.sh; needs Pillow).
Uses konami/gif_pair.py for the picture, caption strip and pair layout; adds a footer line that states what was poked
or forced, an elapsed-time card for the tigerhb1 pair, and per-frame durations. Same MAME frames on both sides.
"""
import importlib.util
import os
import re
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("gif_pair", os.path.join(HERE, "..", "konami", "gif_pair.py"))
gp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gp)

FOOT = 46


def read(log):
    """frame -> (png number, emulated seconds, c1ea, c22b) from the SNAP lines."""
    out = {}
    for line in open(log):
        m = re.search(r"SNAP (\d{4}) seq f(\d+) t=([\d.]+) c1ea=(\w+) c22b=(\w+)", line)
        if m:
            out[int(m.group(2))] = (m.group(1), float(m.group(3)), int(m.group(4), 16), int(m.group(5), 16))
    return out


def footer(img, lines):
    out = Image.new("RGB", (img.width, img.height + FOOT), gp.BG)
    out.paste(img, (0, 0))
    d = ImageDraw.Draw(out)
    d.fontmode = "1"
    for n, text in enumerate(lines):
        size = 15
        f = gp.font(size)
        while d.textlength(text, font=f) > out.width - 16 and size > 8:
            size -= 1
            f = gp.font(size)
        d.text(((out.width - d.textlength(text, font=f)) / 2, img.height + 5 + 19 * n), text, font=f, fill=gp.FG)
    return out


def card(size, lines):
    img = Image.new("RGB", size, gp.BG)
    d = ImageDraw.Draw(img)
    d.fontmode = "1"
    y = size[1] // 2 - 20 * len(lines)
    for text, px in lines:
        f = gp.font(px)
        while d.textlength(text, font=f) > size[0] - 40 and px > 8:
            px -= 1
            f = gp.font(px)
        d.text(((size[0] - d.textlength(text, font=f)) / 2, y), text, font=f, fill=gp.FG)
        y += px + 18
    return img


def save(frames, durations, path):
    q = [im.quantize(colors=64, dither=Image.Dither.NONE) for im in frames]
    q[0].save(path, save_all=True, append_images=q[1:], duration=durations, loop=0, optimize=True, disposal=1)
    print("%s: %d frames, %.2f MB" % (path, len(q), os.path.getsize(path) / 1e6))


def build(a, b, frames, cap_a, cap_b, foot):
    """cap_a/cap_b: functions (frame, info) -> caption text."""
    pa = {f: "demo/out/%s/%s/%s.png" % (a[0], a[1], a[2][f][0]) for f in frames}
    pb = {f: "demo/out/%s/%s/%s.png" % (b[0], b[1], b[2][f][0]) for f in frames}
    return [footer(gp.pair(pa, pb, f, cap_a(f, a[2][f]), cap_b(f, b[2][f])), foot) for f in frames]


def hb1():
    on, off = read("demo/out/hb1_dev.log"), read("demo/out/hb1_stub.log")
    start = [f for f in sorted(on) if f <= 741 and f in off]
    end = [f for f in sorted(on) if 11040 <= f <= 11300 and f in off]   # the left side blanks for a life start, then plays on
    cap_on = lambda f, i: "device tap ON: %d of 16 misses  f{f}" % (i[2] // 2)
    cap_off = lambda f, i: "tap OFF (MAME's stub): %d of 16 misses  f{f}" % (i[2] // 2)
    foot = ["In MAME. Device behaviour inferred from the code, not from a real board.",
            "POKED on both sides: lives set to 3 whenever below 2. The rest is natural scripted play."]
    a = ("hb1_dev", "tigerhb1", on)
    b = ("hb1_stub", "tigerhb1", off)
    s_frames = build(a, b, start, cap_on, cap_off, foot)
    e_frames = build(a, b, end, cap_on, cap_off, foot)
    t0, t1 = on[start[-1]][1], on[end[0]][1]
    mid = card(s_frames[0].size, [
        ("... %d frames later ..." % (end[0] - start[-1]), 34),
        ("about %d min %02d s of emulated play, same scripted inputs on both sides" % ((t1 - t0) // 60, (t1 - t0) % 60), 18),
        ("each life start runs the bootleg's own check; the right side misses it", 18),
        ("lives poked to 3 whenever below 2, both sides; the rest is natural", 18),
        (foot[0], 18)])
    frames = s_frames + [mid] + e_frames
    durs = [110] * len(s_frames) + [4500] + [70] * (len(e_frames) - 1) + [4000]
    save(frames, durs, "demo/tigerhb1-device-pair.gif")
    open("demo/tigerhb1-device-pair.caption.txt", "w").write(
        "In MAME. Device behaviour inferred from the code, not from a real board.\n")


def wrongc():
    nat, frc = read("demo/out/wc_natural.log"), read("demo/out/wc_forced.log")
    frames_n = [f for f in sorted(nat) if f in frc]
    cap_n = lambda f, i: "natural MCU replies: C22B=%02X  f{f}" % i[3]
    cap_f = lambda f, i: "FORCED wrong replies: C22B=%02X  f{f}" % i[3]
    foot = ["In MAME. Right side FORCED by a read tap: the 3 data replies of the start-of-game MCU round trip are XOR 1.",
            "No ROM edit and nothing else poked; left side is natural."]
    frames = build(("wc_natural", "tigerhj", nat), ("wc_forced", "tigerhj", frc), frames_n, cap_n, cap_f, foot)
    save(frames, [70] * (len(frames) - 1) + [2500], "demo/tigerhj-wrongc-pair.gif")
    open("demo/tigerhj-wrongc-pair.caption.txt", "w").write(
        "In MAME. Left: natural. Right: the three data replies of the start-of-game MCU round trip forced to value XOR 1 "
        "by a read tap (FORCED, not a ROM edit); nothing else poked. 1UP blinks on the left and stays solid on the right.\n")


if __name__ == "__main__":
    {"hb1": hb1, "wrongc": wrongc}.get(sys.argv[1] if len(sys.argv) > 1 else "", lambda: sys.exit(__doc__))()
