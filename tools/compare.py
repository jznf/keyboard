#!/usr/bin/env python3
"""Show how one keyboard layout dump differs from another.

    compare.py <reference dump> <new dump>

Both files come from dump_layout.swift. Prints every key and every dead-key
sequence that types something different in the new layout.
"""
import sys
from collections import OrderedDict

KEY_NAMES = {
    0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X", 8: "C", 9: "V", 10: "§", 11: "B",
    12: "Q", 13: "W", 14: "E", 15: "R", 16: "Y", 17: "T", 18: "1", 19: "2", 20: "3", 21: "4", 22: "6",
    23: "5", 24: "=", 25: "9", 26: "7", 27: "-", 28: "8", 29: "0", 30: "]", 31: "O", 32: "U", 33: "[",
    34: "I", 35: "P", 37: "L", 38: "J", 39: "'", 40: "K", 41: ";", 42: "\\", 43: ",", 44: "/", 45: "N",
    46: "M", 47: ".", 49: "Space", 50: "`",
}
NO_KEY = 127  # a key code no layout maps: after a dead key it yields the bare accent


def key_name(code):
    return KEY_NAMES.get(code, "key %d" % code)


def load(path):
    plain, sequences = {}, {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            row = line.rstrip("\n").split("\t")
            if len(row) == 3:
                plain[(row[0], int(row[1]))] = row[2]
            elif len(row) == 4:
                sequences[(row[0], row[1], int(row[2]))] = row[3]
    return plain, sequences


def dead_key_name(label):
    # "dead[opt 14]" -> "opt+E"
    mods, code = label[5:-1].split(" ")
    return "%s+%s" % (mods, key_name(int(code)))


def main():
    ref_plain, ref_seq = load(sys.argv[1])
    new_plain, new_seq = load(sys.argv[2])

    print("Keys that type something different:")
    changed = OrderedDict()
    for (mods, code), ref in ref_plain.items():
        new = new_plain.get((mods, code))
        if new != ref:
            changed.setdefault((code, ref, new), []).append(mods)
    for (code, ref, new), mods in changed.items():
        print("  %-5s %s -> %s   [%s]" % (key_name(code), ref, new, ", ".join(mods)))
    if not changed:
        print("  none")

    print("\nExisting dead keys: sequences that type something different:")
    count = 0
    for (dead, mods, code), ref in ref_seq.items():
        new = new_seq.get((dead, mods, code))
        if new == ref:
            continue
        # Skip what merely follows from a changed plain key (accent + the new character).
        accent = ref_seq[(dead, mods, NO_KEY)]
        ref_key, new_key = ref_plain[(mods, code)], new_plain[(mods, code)]
        if ref_key != new_key and ref == accent + ref_key and new == accent + ("" if new_key == "DEAD" else new_key):
            continue
        count += 1
        print("  %s, then %s+%s: %s -> %s" % (dead_key_name(dead), mods, key_name(code), ref, new))
    if not count:
        print("  none")

    print("\nNew dead keys (only the keys that combine with them):")
    added = OrderedDict()
    for (dead, mods, code), out in new_seq.items():
        if (dead, mods, code) not in ref_seq:
            added.setdefault((dead, mods), []).append((code, out))
    for (dead, mods), outs in added.items():
        accent = dict(outs)[NO_KEY]
        combos = []
        for code, out in outs:
            key = new_plain[(mods, code)]
            key = "" if key in ("<none>", "DEAD") else key
            if out != accent + key:
                combos.append("%s:%s" % (key_name(code), out))
        if combos:
            print("  %s, then [%s]: %s" % (dead_key_name(dead), mods, " ".join(combos)))
    if not added:
        print("  none")


if __name__ == "__main__":
    main()
