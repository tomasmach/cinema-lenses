#!/usr/bin/env python3
"""Independent check of a pak written by build.py against the shipped ShaderCache.pak.

  verify.py NEW.pak [--game DIR]

Full replacement paks: every untouched member must be identical including its zip records.
Every changed resource is read the way the engine reads it (directory offset and count from
lookupdata.bin), and everything except the replaced blobs must match the original.
"""
import argparse
import os
import struct
import sys
import zipfile
import zlib

from build import CACHE, DEFAULT_GAME, check_base, container_parts, lzss_decode


def lookup(cache):
    raw = cache.read(CACHE + "lookupdata.bin")
    count = struct.unpack_from("<I", raw, 24)[0]
    table = {}
    for k in range(count):
        key, files, offset, crc, major, minor = struct.unpack_from("<IIIIHH", raw, 28 + 20 * k)
        table[key] = (files, offset, crc, (major, minor))
    return table


def rows(raw, count, offset):
    out = []
    for k in range(count):
        name, sized, at = struct.unpack_from("<III", raw, offset + 12 * k)
        packed = raw[at:at + (sized & 0xFFFFFF)]
        item = lzss_decode(packed[4:], struct.unpack_from("<I", packed)[0])
        out.append((name, sized >> 24, item[:4] + item[8:12], struct.unpack_from("<I", item, 4)[0], item[12:]))
    return out


def raw_record(path, info):
    with open(path, "rb") as f:
        f.seek(info.header_offset)
        head = f.read(30)
        n, x = struct.unpack_from("<HH", head, 26)
        return head + f.read(n + x + info.compress_size)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("pak")
    ap.add_argument("--game", default=DEFAULT_GAME, help="root with unmodified game files")
    a = ap.parse_args()
    check_base(a.game)
    original = os.path.join(a.game, "Engine", "ShaderCache.pak")
    old, new = zipfile.ZipFile(original), zipfile.ZipFile(a.pak)
    old_info, new_info = {i.filename: i for i in old.infolist()}, {i.filename: i for i in new.infolist()}
    problems, changed, same = [], [], 0
    if new.testzip():
        problems.append(f"zip CRC error in {new.testzip()}")
    if set(new_info) - set(old_info):
        problems.append(f"unexpected members {sorted(set(new_info) - set(old_info))}")
    full = len(new_info) > len(old_info) // 2
    if full and [i.filename for i in old.infolist()] != [i.filename for i in new.infolist()]:
        problems.append("member list or order differs from the original pak")
    for name, info in new_info.items():
        if info.compress_type:
            problems.append(f"{name} is compressed")
        if raw_record(a.pak, info) == raw_record(original, old_info[name]):
            same += 1
        else:
            changed.append(name)
    table, known = lookup(old), 0
    offsets = {(files, offset) for files, offset, _, _ in table.values()}
    for name in changed:
        before, after = old.read(name), new.read(name)
        count, offset = struct.unpack_from("<iI", before, 8)
        if (count, offset) not in offsets:
            problems.append(f"{name}: ({count}, {offset}) is not in lookupdata.bin")
        else:
            known += 1
        if before[:16] != after[:16]:
            problems.append(f"{name}: resource header changed")
        replaced = kept = bytes_equal = 0
        for o, n in zip(rows(before, count, offset), rows(after, count, offset)):
            if o[0] != n[0] or o[2] != n[2] or (o[1] ^ n[1]) & ~0x02:
                problems.append(f"{name}: directory row {o[0]:08x} changed")
            if n[3] != zlib.crc32(n[4]):
                problems.append(f"{name}: blob CRC wrong for {n[0]:08x}")
            if o[4] == n[4]:
                bytes_equal += 1
            elif container_parts(o[4])["HASH"] == container_parts(n[4])["HASH"]:
                kept += 1
            else:
                replaced += 1
        print(f"{name}: {bytes_equal} blobs byte-identical, {kept} same DXIL hash, {replaced} different")
    print(f"{same} members byte-identical including zip records, {len(changed)} rewritten, "
          f"{known} of those match lookupdata.bin")
    for p in problems:
        print("PROBLEM: " + p)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
