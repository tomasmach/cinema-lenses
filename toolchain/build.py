#!/usr/bin/env python3
"""Recompile selected KCD2 (CryEngine, DX12) shaders into the precompiled shader cache.

  build.py --src MODDED_DIR --shaders depthoffield@CompositeDofPS,... --out OUT_DIR

See README.md next to this file for the formats and the install options.
"""
import argparse
import hashlib
import itertools
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile
import zlib
from concurrent.futures import ProcessPoolExecutor

DATA = os.environ.get("CINEMA_LENSES_DATA") or os.path.expanduser("~/.local/share/cinema-lenses")
DEFAULT_GAME = os.path.join(DATA, "orig")
SHIPPED_1_5_6 = {
    "Engine/ShaderCache.pak": "b2c1847a7b6c0e6822ac912773c77418bc36a43775f6d448d3e708a748a0c538",
    "Engine/Shaders.pak": "9f36514a155a8b8e23e6639e1edd19e010ec28f612a32450ab2690770dca9ab1",
}
CACHE = "Shaders/Cache/D3D12/"
SOURCE = "Shaders/HWScripts/CryFX/"
MAX_JOBS = 6

CLASSES = {
    "cgpshaders": ("PS", "ps_6_2", 0x02),
    "cgvshaders": ("VS", "vs_6_2", 0x01),
    "cgcshaders": ("CS", "cs_6_2", 0x20),
}
LINUX_DXC = os.path.join(DATA, "dxc", "linux")
WINE_DXC = os.path.join(DATA, "dxc", "game", "dxc.exe")
DXC_FLAGS = ["-nologo", "-Ges", "-Zpr", "-HV", "2018", "-O3", "-Zi"]


class BuildError(Exception):
    pass


# --------------------------------------------------------------------------- CPCK resource files

def lzss_decode(src, size):
    ring, r, out, i, flags = bytearray(4096), 4096 - 18, bytearray(), 0, 0
    while len(out) < size:
        flags >>= 1
        if not flags & 0x100:
            flags = src[i] | 0xFF00
            i += 1
        if flags & 1:
            out.append(src[i])
            ring[r] = src[i]
            i += 1
            r = (r + 1) & 4095
        else:
            p = src[i] | ((src[i + 1] & 0xF0) << 4)
            n = (src[i + 1] & 15) + 3
            i += 2
            for k in range(n):
                c = ring[(p + k) & 4095]
                out.append(c)
                ring[r] = c
                r = (r + 1) & 4095
    if i != len(src):
        raise BuildError(f"LZSS stream has {len(src) - i} trailing bytes")
    return bytes(out[:size])


def lzss_encode(data):
    out, chains, i, n = bytearray(), {}, 0, len(data)
    group, mask, count = bytearray(), 0, 0

    def remember(p):
        if p + 3 <= n:
            chains.setdefault(data[p:p + 3], []).append(p)

    while i < n:
        best, where = 0, 0
        for p in reversed(chains.get(data[i:i + 3], ())[-64:]):
            if i - p > 4095 - 18:
                break
            m = 3
            while m < 18 and i + m < n and data[p + m] == data[i + m]:
                m += 1
            if m > best:
                best, where = m, p
                if m == 18:
                    break
        if best >= 3:
            pos = (4096 - 18 + where) & 4095
            group += bytes((pos & 0xFF, ((pos >> 4) & 0xF0) | (best - 3)))
            step = best
        else:
            mask |= 1 << count
            group.append(data[i])
            step = 1
        for p in range(i, i + step):
            remember(p)
        i += step
        count += 1
        if count == 8:
            out.append(mask)
            out += group
            group, mask, count = bytearray(), 0, 0
    if count:
        out.append(mask)
        out += group
    return bytes(out)


class CacheFile:
    """One `cg?shaders/<file>@<entry>` resource: 16 byte header, LZSS blobs, 12 byte directory rows."""

    COMPRESSED, DUPLICATE = 0x80, 0x02

    def __init__(self, raw):
        self.raw = raw
        magic, self.version, count, self.dir_offset = struct.unpack_from("<4siiI", raw)
        if magic != b"CPCK" or self.version != 10:
            raise BuildError(f"unexpected resource header {raw[:16].hex()}")
        self.rows = []
        if count:
            if self.dir_offset + 12 * count != len(raw):
                raise BuildError("directory is not at the end of the resource")
            for k in range(count):
                name, sized, offset = struct.unpack_from("<III", raw, self.dir_offset + 12 * k)
                self.rows.append((name, sized & 0xFFFFFF, sized >> 24, offset))

    def item(self, row):
        _, size, flags, offset = row
        if not flags & self.COMPRESSED:
            raise BuildError("uncompressed cache item")
        packed = self.raw[offset:offset + size]
        item = lzss_decode(packed[4:], struct.unpack_from("<I", packed)[0])
        head, blob = item[:12], item[12:]
        if struct.unpack_from("<I", head, 4)[0] != zlib.crc32(blob) or blob[:4] != b"DXBC":
            raise BuildError("cache item CRC or container magic mismatch")
        return head, blob

    def rebuild(self, new_blobs):
        """Replace blobs (name -> DXBC). The directory stays at its original offset and keeps its row
        count, because the engine takes both from lookupdata.bin and not from this header."""
        packed, order = {}, []
        for row in self.rows:
            name, size, _, offset = row
            if name in new_blobs:
                head, _ = self.item(row)
                blob = new_blobs[name]
                item = head[:4] + struct.pack("<I", zlib.crc32(blob)) + head[8:] + blob
                data = struct.pack("<I", len(item)) + lzss_encode(item)
                if lzss_decode(data[4:], len(item)) != item:
                    raise BuildError("LZSS self check failed")
            else:
                data = self.raw[offset:offset + size]
            packed[name] = data
            order.append((offset, name))
        body = bytearray(self.raw[:16])
        tail_start = self.dir_offset + 12 * len(self.rows)
        tail, placed = bytearray(), {}
        for _, name in sorted(order):
            data = packed[name]
            if data in placed:
                continue
            if len(body) + len(data) <= self.dir_offset:
                placed[data] = len(body)
                body += data
            else:
                placed[data] = tail_start + len(tail)
                tail += data
        body += bytes(self.dir_offset - len(body))
        seen = set()
        for name, _, flags, _ in self.rows:
            data = packed[name]
            flags = (flags | self.DUPLICATE) if data in seen else (flags & ~self.DUPLICATE)
            seen.add(data)
            body += struct.pack("<III", name, len(data) | flags << 24, placed[data])
        return bytes(body + tail)


    def extend(self, new_blobs):
        """The whole resource again with more rows. The engine searches the directory by name, so it stays sorted;
        lookupdata.bin has to get the new row count and directory offset."""
        head = self.item(self.rows[0])[0]
        old = {row[0]: self.item(row) for row in self.rows}
        body, rows, placed = bytearray(self.raw[:16]), [], {}
        for name in sorted(set(old) | set(new_blobs)):
            first, blob = old.get(name, (head, None))
            blob = new_blobs.get(name, blob)
            if blob in placed:
                size, offset = placed[blob]
                rows.append((name, size | (self.COMPRESSED | self.DUPLICATE) << 24, offset))
                continue
            item = first[:4] + struct.pack("<I", zlib.crc32(blob)) + first[8:] + blob
            data = struct.pack("<I", len(item)) + lzss_encode(item)
            if lzss_decode(data[4:], len(item)) != item:
                raise BuildError("LZSS self check failed")
            placed[blob] = len(data), len(body)
            rows.append((name, len(data) | self.COMPRESSED << 24, len(body)))
            body += data
        directory = len(body)
        struct.pack_into("<iI", body, 8, len(rows), directory)
        for row in rows:
            body += struct.pack("<III", *row)
        data = bytes(body)
        again = CacheFile(data)
        for row in again.rows:
            if again.item(row)[1] != new_blobs.get(row[0], old.get(row[0], (None, None))[1]):
                raise BuildError(f"extended resource failed verification at {row[0]:08x}")
        return data


def update_lookup(raw, files):
    """lookupdata.bin with the row count and directory offset of the given resources (member name -> bytes)."""
    data = bytearray(raw)
    count = struct.unpack_from("<I", data, 24)[0]
    keys = {struct.unpack_from("<I", data, 28 + 20 * k)[0]: 28 + 20 * k for k in range(count)}
    for member, resource in files.items():
        at = keys.get(zlib.crc32(member.lower().encode()))
        if at is None:
            raise BuildError(f"{member} is not in lookupdata.bin")
        struct.pack_into("<II", data, at + 4, *struct.unpack_from("<iI", resource, 8))
    return bytes(data)


# --------------------------------------------------------------------------- engine side tables

def yasli_fields(d):
    i, out = 0, []
    while i < len(d):
        tag, n = struct.unpack_from("<HB", d, i)
        i += 3
        if n == 0xFE:
            n = struct.unpack_from("<H", d, i)[0]
            i += 2
        elif n == 0xFF:
            n = struct.unpack_from("<I", d, i)[0]
            i += 4
        out.append((tag, d[i:i + n]))
        i += n
    return out


def yasli_items(d):
    count, i = d[0], 1
    if count == 0xFE:
        count, i = struct.unpack_from("<H", d, 1)[0], 3
    items = [value for _, value in yasli_fields(d[i:])]
    if len(items) != count:
        raise BuildError("resource layout list length mismatch")
    return items


def parse_layouts(raw):
    """hash -> {(kind, slot): (stage mask, register index, space)} with kind in b,t,s,u."""
    layouts, i = {}, 0
    while i < len(raw):
        bar = raw.index(b"|", i)
        words = raw[i:bar].split()
        size = int(words[3], 16)
        data = raw[bar + 1:bar + 1 + size]
        i = bar + 1 + size
        while i < len(raw) and raw[i] in b"\r\n":
            i += 1
        binds = []
        for tag, value in yasli_fields(data[4:]):
            if tag != 0x3C2F:
                continue
            for pair in yasli_items(value):
                key, points = yasli_fields(pair)
                key = dict(yasli_fields(key[1]))
                space = key[0x4138][0]
                for index, point in enumerate(yasli_items(points[1])):
                    k = dict(yasli_fields(yasli_fields(point)[0][1]))
                    stages = struct.unpack("<H", k[0x8587])[0]
                    binds.append(("btsu"[k[0xA35D][0]], k[0xCFCD][0], stages, index, space))
        layouts[int(words[1], 16)] = binds
    return layouts


def parse_runtime_flags(text):
    flags = {}
    for block in re.findall(r"Property\s*\{(.*?)\n\}", text, re.S):
        name = re.search(r"Name\s*=\s*%(_RT_\w+)", block)
        mask = re.search(r"Mask\s*=\s*(0x[0-9a-fA-F]+)", block)
        if name and mask:
            flags[name.group(1)] = int(mask.group(1), 16)
    return flags


CRC_TABLE = []
for _i in range(256):
    _c = _i
    for _ in range(8):
        _c = (_c >> 1) ^ 0xEDB88320 if _c & 1 else _c >> 1
    CRC_TABLE.append(_c)
CRC_BACK = {v >> 24: k for k, v in enumerate(CRC_TABLE)}


def crc_rewind(crc, suffix):
    c = crc ^ 0xFFFFFFFF
    for b in reversed(suffix):
        k = CRC_BACK[c >> 24]
        c = ((c ^ CRC_TABLE[k]) << 8) & 0xFFFFFFFF | (k ^ b)
    return c ^ 0xFFFFFFFF


def resolve_permutations(names, stage, layouts, flags, wanted):
    """Directory name = crc32 of lower case "(RT<mask>)(RL<layout>)(<stage>)" -> (mask, layout)."""
    states = {}
    for name in names:
        for layout in layouts:
            state = crc_rewind(name, f"(rl{layout:x})({stage.lower()})".encode())
            states.setdefault(state, []).append((name, layout))
    found = {}
    for n in range(len(wanted) + 1):
        for combo in itertools.combinations(wanted, n):
            mask = sum(flags[f] for f in combo)
            for name, layout in states.get(zlib.crc32(f"(rt{mask:x})".encode()), ()):
                if name in found:
                    raise BuildError(f"ambiguous permutation name {name:08x}")
                found[name] = (mask, layout, combo)
    return found


def affected_parameters(cfxb, function):
    """Constant name CRCs the compiled effect lists for one function."""
    key = struct.pack("<I", zlib.crc32(function.encode()))
    result, i = None, cfxb.find(key)
    while i >= 0:
        if i + 24 <= len(cfxb):
            np_, ns, nt, nf, _ = struct.unpack_from("<5I", cfxb, i + 4)
            end = i + 24 + 4 * (np_ + ns + nt + nf)
            if np_ < 256 and ns < 64 and nt < 128 and 0 < nf < 4096 and end <= len(cfxb):
                ids = struct.unpack_from(f"<{np_ + ns + nt}I", cfxb, i + 24)
                parts = (ids[:np_], ids[np_:np_ + ns], ids[np_ + ns:])
                if all(list(p) == sorted(p) for p in parts):
                    result = parts
        i = cfxb.find(key, i + 1)
    return result


# --------------------------------------------------------------------------- CryFX preprocessor

TOKEN = re.compile(r'"(?:\\.|[^"\\])*"|%?[A-Za-z_]\w*|\.?\d(?:[eE][+-]|[\w.])*|##|<<=|>>=|&&|\|\||[<>=!+\-*/&|^]=|<<|>>|\+\+|--|::|\s+|.', re.S)
IDENT = re.compile(r"%?[A-Za-z_]\w*\Z")


def strip_comments(text):
    return re.sub(r'"(?:\\.|[^"\\\n])*"|//[^\n]*|/\*.*?\*/',
                  lambda m: m.group(0) if m.group(0)[0] == '"' else ("\n" * m.group(0).count("\n") or " "),
                  text, flags=re.S)


class Sources:
    """Overlay of the modded directory on the original Shaders.pak, looked up without case."""

    def __init__(self, pak, overlay):
        self.zip = zipfile.ZipFile(pak)
        self.names = {n.rsplit("/", 1)[-1].lower(): n for n in self.zip.namelist()}
        self.overlay = {}
        for root, _, files in os.walk(overlay) if overlay else ():
            for f in files:
                if f.lower().endswith((".cfx", ".cfi")):
                    if f.lower() in self.overlay:
                        raise BuildError(f"{f} is present twice in {overlay}")
                    self.overlay[f.lower()] = os.path.join(root, f)

    def read(self, name):
        name = name.replace("\\", "/").rsplit("/", 1)[-1].lower()
        if name in self.overlay:
            with open(self.overlay[name], encoding="latin-1") as f:
                return f.read()
        if name not in self.names:
            raise BuildError(f"shader source {name} not found")
        return self.zip.read(self.names[name]).decode("latin-1")


class Preprocessor:
    """Subset of the engine's CParserBin. Differences from cpp: macro bodies may contain #if blocks,
    %FLAGS are identifiers, and `#if NAME` tests whether NAME is defined, even if it is defined as 0."""

    def __init__(self, sources, defines):
        self.sources, self.included, self.trace = sources, [], []
        self.macros = {k: (None, str(v)) for k, v in defines.items()}

    def run(self, name):
        text = strip_comments(self.sources.read(name).replace("\r", ""))
        self.included.append(name)
        return self.block(text, name)

    def block(self, text, where):
        lines, out, stack, i = text.split("\n"), [], [], 0
        while i < len(lines):
            line = lines[i]
            i += 1
            m = re.match(r"\s*#\s*(\w+)\s*(.*)", line, re.S)
            if not m:
                if all(s[0] for s in stack):
                    while self.open_call(line) and i < len(lines):
                        line += " " + lines[i]
                        i += 1
                    out.append(self.expand(line))
                continue
            word, rest = m.groups()
            while rest.rstrip().endswith("\\") and i < len(lines):
                rest = rest.rstrip()[:-1] + "\n" + lines[i]
                i += 1
            rest = rest.strip()
            live = all(s[0] for s in stack)
            if word in ("if", "ifdef", "ifndef"):
                value = live and (self.truth(rest.replace("\n", " "), where) if word == "if"
                                  else (rest.split()[0] in self.macros) == (word == "ifdef"))
                stack.append([value, value])
            elif word in ("elif", "else"):
                if not stack:
                    raise BuildError(f"{where}: #{word} without #if")
                outer = all(s[0] for s in stack[:-1])
                now = outer and not stack[-1][1] and (word == "else" or self.truth(rest, where))
                stack[-1] = [now, stack[-1][1] or now]
            elif word == "endif":
                if not stack:
                    raise BuildError(f"{where}: #endif without #if")
                stack.pop()
            elif not live:
                continue
            elif word == "define":
                d = re.match(r"(%?\w+)(\(([^)]*)\))?(.*)", rest, re.S)
                params = [p.strip() for p in d.group(3).split(",") if p.strip()] if d.group(2) else None
                self.macros[d.group(1)] = (params, d.group(4).strip())
            elif word == "undef":
                self.macros.pop(rest.split()[0], None)
            elif word == "include":
                out.append(self.run(re.search(r'["<]([^">]+)[">]', rest).group(1)))
            elif word in ("pragma", "line"):
                out.append(line)
            elif word in ("error", "warning"):
                raise BuildError(f"{where}: #{word} {rest}")
            else:
                raise BuildError(f"{where}: unsupported directive #{word}")
        if stack:
            raise BuildError(f"{where}: unterminated #if")
        return "\n".join(out)

    def open_call(self, line):
        for m in re.finditer(r"%?[A-Za-z_]\w*", line):
            macro = self.macros.get(m.group(0))
            if macro and macro[0] is not None:
                rest = line[m.end():].lstrip()
                if rest.startswith("(") and self.arguments(rest) is None:
                    return True
        return False

    @staticmethod
    def arguments(text):
        depth, args, start = 0, [], 1
        for k, c in enumerate(text):
            if c in "([{":
                depth += 1
            elif c in ")]}":
                depth -= 1
                if depth == 0:
                    args.append(text[start:k].strip())
                    return args, k + 1
            elif c == "," and depth == 1:
                args.append(text[start:k].strip())
                start = k + 1
        return None

    def expand(self, text, hidden=frozenset()):
        out, i = [], 0
        while i < len(text):
            m = TOKEN.match(text, i)
            tok = m.group(0)
            i = m.end()
            macro = self.macros.get(tok) if IDENT.match(tok) and tok not in hidden else None
            if macro is None:
                out.append(tok)
                continue
            params, body = macro
            if params is not None:
                lead = len(text[i:]) - len(text[i:].lstrip())
                call = self.arguments(text[i + lead:]) if text[i + lead:i + lead + 1] == "(" else None
                if call is None:
                    out.append(tok)
                    continue
                args, used = call
                i += lead + used
                if params == [] and args == [""]:
                    args = []
                if len(args) != len(params):
                    raise BuildError(f"macro {tok} expects {len(params)} arguments, got {len(args)}")
                bind = dict(zip(params, args))
                parts = TOKEN.findall(body)
                raw = {p for a, p, b in zip([""] + parts, parts, parts[1:] + [""]) if "##" in (a, b)}
                body = "".join(bind[p] if p in raw and p in bind
                               else self.expand(bind[p], hidden) if p in bind else p for p in parts)
            body = re.sub(r"\s*##\s*", "", body)
            if "#" in body:
                body = self.block(body, tok)
            out.append(self.expand(body, hidden | {tok}))
        return "".join(out)

    def truth(self, expr, where):
        expr = re.sub(r"defined\s*(?:\(\s*(%?\w+)\s*\)|(%?\w+))",
                      lambda m: "1" if (m.group(1) or m.group(2)) in self.macros else "0", expr)
        words = []
        if not re.search(r"[<>=+*/-]", expr):
            expr = re.sub(r"%?\b[A-Za-z_]\w*", lambda m: "1" if m.group(0) in self.macros else "0", expr)
        for tok in TOKEN.findall(self.expand(expr)):
            if tok.isspace():
                continue
            if IDENT.match(tok):
                tok = "0"
            elif tok[0].isdigit():
                tok = str(int(re.sub(r"[uUlL]+\Z", "", tok), 0))
            words.append({"&&": " and ", "||": " or ", "!": " not "}.get(tok, tok))
        try:
            return bool(eval("".join(words), {"__builtins__": {}}))
        except Exception as e:
            raise BuildError(f"{where}: cannot evaluate #if {expr!r}: {e}")


# --------------------------------------------------------------------------- HLSL generation

RESOURCE = {
    "t": re.compile(r"(RW)?(Texture\w+|Buffer|StructuredBuffer|ByteAddressBuffer)\Z"),
    "s": re.compile(r"Sampler(Comparison)?State\Z|sampler\w*\Z"),
}


class Declaration:
    __slots__ = ("kind", "name", "names", "tokens", "deps", "register", "semantic", "text", "order")


def split_declarations(text):
    tokens = [t for t in TOKEN.findall(text)]
    decls, cur, depth, braces, i = [], [], 0, 0, 0
    solid = lambda ts: [t for t in ts if not t.isspace()]
    while i < len(tokens):
        t = tokens[i]
        i += 1
        if t == "<" and not depth and "=" in solid(tokens[i:i + 8])[1:3]:
            i = tokens.index(">", i) + 1
            if (solid(tokens[i:i + 8]) or [";"])[0] in (";", ":", "="):
                continue
            t = ";"
        cur.append(t)
        if t == "{" or (t in "([" and not braces):
            depth += 1
            braces += t == "{"
        elif t == "}" or (t in ")]" and not braces):
            depth -= 1
            braces -= t == "}"
            if depth < 0:
                raise BuildError("unbalanced brackets: " + "".join(cur)[-200:])
        if depth:
            continue
        if t == ")" and "register" in cur and IDENT.match((solid(tokens[i:i + 8]) or [";"])[0]):
            t = ";"
            cur.append(t)
        if t == ";" or t == "}":
            body = solid(cur)
            if t == "}":
                head = body[0].lower()
                j = i
                while j < len(tokens) and tokens[j].isspace():
                    j += 1
                follows = tokens[j] if j < len(tokens) else ""
                if head in ("struct", "typedef") or "=" in body[:min(body.index(c) for c in "({" if c in body)]:
                    continue
                if follows == ";" and head in ("cbuffer", "technique", "tbuffer"):
                    i = j + 1
            if body != [";"]:
                decls.append(cur)
            cur = []
    if solid(cur):
        raise BuildError("unterminated declaration: " + "".join(cur)[:200])
    return decls


def classify(tokens, order):
    d = Declaration()
    d.order, d.register, d.semantic = order, None, None
    solid = [t for t in tokens if not t.isspace()]
    head = solid[0]
    if head.lower() in ("technique", "string"):
        return None
    if head in ("cbuffer", "tbuffer", "struct"):
        d.kind, d.name = head, solid[1]
        brace = solid.index("{")
        if head != "struct":
            m = re.search(r"register\((\w)(\d+)\)", "".join(solid[:brace]))
            d.register = (m.group(1), int(m.group(2))) if m else None
            inner = solid[brace + 1:-1]
            d.names = [d.name] + [inner[k - 1] if inner[k - 1] != "]" else inner[k - 4]
                                  for k, t in enumerate(inner) if t == ";"]
        else:
            d.names = [d.name]
        d.text = "".join(tokens)
        d.tokens = solid
        return d
    if RESOURCE["s"].match(head) and ":" in solid and "{" in solid[solid.index(":"):]:
        solid = solid[:solid.index("{")] + [";"]
    if head == "typedef":
        d.kind, d.name, d.names, d.text, d.tokens = "typedef", solid[-2], [solid[-2]], "".join(tokens), solid
        return d
    if "{" in solid and "(" in solid[:solid.index("{")] and "=" not in solid[:solid.index("(")]:
        k = 0
        while solid[k] == "[":
            k = solid.index("]", k) + 1
        d.kind, d.name = "function", solid[solid.index("(", k) - 1]
        d.names, d.text, d.tokens = [d.name], "".join(tokens), solid
        return d
    if "(" in solid and solid[-1] == ";" and "=" not in solid and ":" not in solid[:solid.index("(")]:
        d.kind, d.name = "prototype", solid[solid.index("(") - 1]
        d.names, d.text, d.tokens = [d.name], "".join(tokens), solid
        return d
    if "static" in solid[:3] or head == "const":
        cut = next(k for k, t in enumerate(solid) if t in ("[", "=", ";"))
        d.kind, d.name = "static", solid[cut - 1]
        d.names, d.text, d.tokens = [d.name], "".join(tokens), solid
        return d
    flat = solid
    k = 0
    while flat[k] in ("shared", "uniform", "extern", "row_major", "globallycoherent"):
        k += 1
    type_end = k + 1
    if flat[type_end] == "<":
        depth = 0
        while True:
            depth += flat[type_end] == "<"
            depth -= flat[type_end] == ">"
            type_end += 1
            if not depth:
                break
    kind = "u" if flat[k].startswith("RW") else next((c for c, r in RESOURCE.items() if r.match(flat[k])), None)
    d.name = flat[type_end]
    j = type_end + 1
    while j < len(flat) and flat[j] not in (":", "=", ";", ","):
        j += 1
    if flat[j] == ",":
        raise BuildError(f"multiple declarators in one global are not supported: {' '.join(flat)}")
    d.text = " ".join(flat[:j])
    m = re.search(r":register\((\w)(\d+)\)", "".join(flat[j:]))
    d.register = (m.group(1), int(m.group(2))) if m else None
    if flat[j] == ":" and flat[j + 1] != "register":
        d.semantic = flat[j + 1]
    elif flat[j:j + 2] == ["=", "{"] and flat[j + 2].startswith("PB_"):
        d.semantic = flat[j + 2]
    if d.semantic == "STANDARDSGLOBAL":
        return None
    d.kind = "resource" if kind else "constant"
    if kind and d.register is None:
        d.register = (kind, None)
    d.names, d.tokens = [d.name], flat[:j]
    return d


def generate(sources, main, entry, defines, layout, stage_mask, shipped_constants, shipped_names):
    pre = Preprocessor(sources, defines)
    decls = [d for k, t in enumerate(split_declarations(pre.run(main))) if (d := classify(t, k))]
    index = {}
    for d in decls:
        for n in d.names:
            index.setdefault(n, []).append(d)
    entries = [d for d in decls if d.kind == "function" and d.name.lower() == entry.lower()]
    if len(entries) != 1:
        raise BuildError(f"{main}: {len(entries)} functions named {entry}")
    live, todo = set(), [entries[0]]
    while todo:
        d = todo.pop()
        if d.order in live:
            continue
        live.add(d.order)
        for t in set(d.tokens):
            todo.extend(x for x in index.get(t, ()) if x.order not in live)
    for name in shipped_constants:
        known = [d for d in index.get(name, ()) if d.kind == "constant"]
        if not known:
            raise BuildError(f"{main} no longer declares {name}, which the shipped {entry} has in PER_BATCH")
        live.add(known[0].order)
    used = [d for d in decls if d.order in live]

    out, unbound = [], []

    def place(letter, slot, name):
        for kind, s, stages, reg, space in layout:
            if kind == letter and s == slot and stages & stage_mask:
                return f" : register({letter}{reg}, space{space})", True
        if name in shipped_names and slot is not None:
            return f" : register({letter}{slot})", False
        return f" : register({letter}{len(unbound)}, space99)", False

    groups = {"PER_BATCH": [], "PER_INSTANCE": [], "PER_MATERIAL": []}
    for d in used:
        if d.kind == "constant":
            prefix = (d.semantic or "")[:3]
            groups[{"PI_": "PER_INSTANCE", "PM_": "PER_MATERIAL"}.get(prefix, "PER_BATCH")].append(d)
    if groups["PER_INSTANCE"] or groups["PER_MATERIAL"]:
        raise BuildError(f"{entry}: per-instance and per-material constants are not supported: "
                         + ", ".join(d.name for g in ("PER_INSTANCE", "PER_MATERIAL") for d in groups[g]))
    if groups["PER_BATCH"]:
        where, ok = place("b", 0, "PER_BATCH")
        if not ok:
            unbound.append("PER_BATCH")
        rank = {name: k for k, name in enumerate(shipped_constants)}
        members = sorted(groups["PER_BATCH"], key=lambda d: (rank.get(d.name, len(rank)), zlib.crc32(d.name.encode())))
        out.append("cbuffer PER_BATCH" + where + "\n{\n" + "".join(f"  {d.text};\n" for d in members) + "};\n")
    by_crc = sorted((d for d in used if d.kind == "resource"), key=lambda d: zlib.crc32(d.name.encode()))
    for d in by_crc + [d for d in used if d.kind != "resource"]:
        if d.kind == "constant":
            continue
        if d.kind == "resource":
            where, ok = place(*d.register, d.name)
            if not ok:
                unbound.append(d.name)
            out.append(d.text + where + ";\n")
        elif d.kind == "cbuffer":
            where, ok = place(*(d.register or ("b", None)), d.name)
            if not ok:
                unbound.append(d.name)
            text = d.text[d.text.index("{"):]
            out.append(f"cbuffer {d.name}{where}\n{text}\n")
        else:
            out.append(d.text.strip() + "\n")
    hlsl = re.sub(r"\bmin(?:16|12|10)(float|int|uint)", r"\1", "".join(out))
    return hlsl, entries[0].name, unbound


# --------------------------------------------------------------------------- compiler and reflection

def container_parts(blob):
    count = struct.unpack_from("<I", blob, 28)[0]
    parts = {}
    for k in range(count):
        at = struct.unpack_from("<I", blob, 32 + 4 * k)[0]
        parts[blob[at:at + 4].decode()] = blob[at + 8:at + 8 + struct.unpack_from("<I", blob, at + 4)[0]]
    return parts


def check_base(game):
    """A cache that already contains a mod would silently become the reference, so refuse it."""
    for name, want in SHIPPED_1_5_6.items():
        digest = hashlib.sha256()
        with open(os.path.join(game, name), "rb") as f:
            while chunk := f.read(1 << 22):
                digest.update(chunk)
        if digest.hexdigest() != want:
            raise BuildError(f"{os.path.join(game, name)} is not the shipped 1.5.6 file, use an unmodified copy "
                             "(after a game update refresh orig/ in the shared data and SHIPPED_1_5_6)")


def wine_env():
    return dict(os.environ, WINEPREFIX=os.path.join(DATA, "run", "wineprefix"), WINEDEBUG="-all", DISPLAY="",
                WINEDLLOVERRIDES="mscoree,mshtml=;winemenubuilder.exe=d")


def run_dxc(kind, args, cwd):
    env = dict(os.environ)
    if kind == "wine":
        env = wine_env()
        cmd = ["wine", WINE_DXC]
    else:
        env["LD_LIBRARY_PATH"] = os.path.join(LINUX_DXC, "lib")
        cmd = [os.path.join(LINUX_DXC, "bin", "dxc")]
    return subprocess.run(cmd + args, cwd=cwd, env=env, capture_output=True, text=True, errors="replace")


def disassemble(blob, cwd):
    path = os.path.join(cwd, "dump.dxbc")
    with open(path, "wb") as f:
        f.write(blob)
    r = run_dxc("linux", ["-dumpbin", path], cwd)
    if r.returncode:
        raise BuildError("dxc -dumpbin failed: " + r.stderr)
    return r.stdout


def reflect(listing):
    """Buffers (name -> [(offset, declaration)]) and bindings (name -> type, dim, register) from a listing."""
    buffers, bindings, current = {}, {}, None
    section = listing[:listing.find("target datalayout")]
    for line in section.splitlines():
        m = re.match(r"; (?:cbuffer|tbuffer) (\S+)", line)
        if m:
            current = buffers.setdefault(m.group(1), [])
            continue
        m = re.match(r";\s+(.+?);\s*; Offset:\s*(\d+)(?:\s+Size:\s*(\d+))?", line)
        if m and current is not None and not m.group(3):
            current.append((int(m.group(2)), " ".join(m.group(1).split())))
        m = re.match(r"; (\S+)\s+(cbuffer|texture|sampler|UAV|byte|struct)\s+(\S+)\s+(\S+)\s+\S+\s+(\S+)\s+(\S+)\s*$", line)
        if m:
            bindings[m.group(1)] = (m.group(2), m.group(3), m.group(4), m.group(5), m.group(6))
    return buffers, bindings


def normalized(listing):
    listing = re.sub(r"; shader (debug name|hash): .*\n", "", listing)
    return re.sub(r'!\{!"dxc[^"]*"\}', '!{!"dxc"}', listing)


def constant_name(declaration):
    return declaration.split("[")[0].split()[-1]


def compare(old_blob, new_blob, old_list, new_list, layout, stage_mask, fillable):
    """Return (errors, notes): what the engine would mis-bind, and allowed differences."""
    errors, notes = [], []
    old, new = container_parts(old_blob), container_parts(new_blob)
    for part, what in (("ISG1", "input"), ("OSG1", "output")):
        if signature(old[part]) != signature(new[part]):
            errors.append(f"{what} signature differs: {signature(old[part])} -> {signature(new[part])}")
    if old["SFI0"] != new["SFI0"]:
        notes.append(f"feature flags {old['SFI0'].hex()} -> {new['SFI0'].hex()}")
    ob, oi = reflect(old_list)
    nb, ni = reflect(new_list)
    slots = {}
    for kind, slot, stages, reg, space in layout:
        if stages & stage_mask:
            slots[f"{'cb' if kind == 'b' else kind}{reg}" + (f",space{space}" if space else "")] = slot
    by_reg = {v[3]: (k, v) for k, v in oi.items()}
    for name, bind in ni.items():
        if name in oi:
            if oi[name] != bind:
                errors.append(f"{name}: binding {oi[name]} -> {bind}")
        elif bind[3] in by_reg:
            other, was = by_reg[bind[3]]
            (errors if was[:3] != bind[:3] else notes).append(f"{bind[3]} was {other} {was}, now {name} {bind}")
        elif bind[3] in slots:
            notes.append(f"{name} newly bound at {bind[3]} (engine slot {slots[bind[3]]}, present in the resource layout)")
        elif not bind[3].endswith("space99"):
            errors.append(f"{name} at {bind[3]} is not in the pass's resource layout")
    for name in oi:
        if name not in ni:
            notes.append(f"{name} is no longer used")
    for name, members in nb.items():
        if name == "PER_BATCH":
            known = {constant_name(m): m for _, m in ob.get(name, [])}
            for _, member in members:
                c = constant_name(member)
                if c in known:
                    if known[c] != member:
                        errors.append(f"constant {known[c]} -> {member}")
                elif zlib.crc32(c.encode()) in fillable:
                    notes.append(f"constant {c} added; the effect declares it, so the engine looks it up by name")
                else:
                    errors.append(f"constant {c} is unknown to the shipped effect, nothing would fill it")
            if [m for _, m in members] != [m for _, m in ob.get(name, [])]:
                notes.append("PER_BATCH members changed (the engine rebuilds offsets from reflection)")
        elif name in ob and ob[name] != members:
            errors.append(f"{name}: layout of a fixed constant buffer changed")
    return errors, notes


def signature(part):
    count = struct.unpack_from("<I", part)[0]
    rows = []
    for k in range(count):
        _, name, index, sysval, comp, reg, mask, _ = struct.unpack_from("<IIIIIIBB", part, 8 + 32 * k)
        rows.append((part[name:part.index(b"\0", name)].decode(), index, sysval, comp, reg, mask))
    return rows


# --------------------------------------------------------------------------- build

def build_permutation(job):
    tmp, impossible = tempfile.mkdtemp(prefix="perm-", dir=job["tmp"]), None
    try:
        sources = Sources(job["shaders_pak"], job["src"])
        if job["original"] is None:
            hlsl, entry, _ = generate(Sources(job["shaders_pak"], None), job["main"], job["entry"], job["defines"],
                                      job["layout"], job["stage_mask"], [], {})
            with open(os.path.join(tmp, "shader.hlsl"), "w", encoding="latin-1") as f:
                f.write(hlsl)
            r = run_dxc(job["compiler"], DXC_FLAGS + ["-Fd", ".\\" if job["compiler"] == "wine" else "./", "-E", entry, "-T", job["profile"], "-Fo", "stock.dxbc", "shader.hlsl"], tmp)
            if r.returncode or not os.path.exists(os.path.join(tmp, "stock.dxbc")):
                impossible = r.stdout + r.stderr
                job["original"] = job["sibling"]
            else:
                with open(os.path.join(tmp, "stock.dxbc"), "rb") as f:
                    job["original"] = f.read()
        old_list = disassemble(job["original"], tmp)
        old_buffers, old_binds = reflect(old_list)
        shipped = [constant_name(m) for _, m in old_buffers.get("PER_BATCH", [])]
        hlsl, entry, unbound = generate(sources, job["main"], job["entry"], job["defines"], job["layout"],
                                        job["stage_mask"], shipped, old_binds)
        path = os.path.join(tmp, "shader.hlsl")
        with open(path, "w", encoding="latin-1") as f:
            f.write(hlsl)
        r = run_dxc(job["compiler"], DXC_FLAGS + ["-Fd", ".\\" if job["compiler"] == "wine" else "./", "-E", entry, "-T", job["profile"], "-Fo", "shader.dxbc", "shader.hlsl"], tmp)
        out = os.path.join(tmp, "shader.dxbc")
        if r.returncode or not os.path.exists(out):
            if impossible:
                return dict(job=job["label"], errors=[], impossible=r.stdout + r.stderr)
            kept = os.path.join(job["tmp"], f"failed-{job['label']}.hlsl")
            shutil.copy(path, kept)
            return dict(job=job["label"], errors=[f"compile failed ({kept}):\n{r.stdout}{r.stderr}"])
        with open(out, "rb") as f:
            blob = f.read()
        if not any(blob[4:20]):
            return dict(job=job["label"], errors=["compiled blob is unsigned (dxil validator missing)"])
        new_list = disassemble(blob, tmp)
        errors, notes = compare(job["original"], blob, old_list, new_list, job["layout"], job["stage_mask"], job["fillable"])
        new_binds = reflect(new_list)[1]
        for name in unbound:
            if name in new_binds and new_binds[name] != old_binds.get(name):
                slots = " ".join(sorted(f"{k}{s}" for k, s, st, _, _ in job["layout"] if st & job["stage_mask"]))
                errors.append(f"{name}: its register is not bound in this pass, the pass provides {slots}")
        for name, semantic in added_constants(sources, job, old_list, new_list):
            notes.append(f"constant {name}: " + (f"filled automatically ({semantic})" if semantic.startswith("PB_")
                         else "only has a value if the C++ pass sets it for this draw"))
        old_parts, new_parts = container_parts(job["original"]), container_parts(blob)
        warnings = [l for l in r.stderr.splitlines() if "warning:" in l]
        return dict(job=job["label"], errors=errors, notes=notes, warnings=warnings, blob=blob, hlsl=hlsl,
                    unbound=unbound,
                    same_code=normalized(old_list) == normalized(new_list),
                    same_hash=old_parts["HASH"] == new_parts["HASH"],
                    same_bytes=blob == job["original"],
                    same_reflection=reflect(old_list) == reflect(new_list),
                    same_psv=old_parts["PSV0"] == new_parts["PSV0"])
    except BuildError as e:
        return dict(job=job["label"], errors=[str(e)])
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def added_constants(sources, job, old_list, new_list):
    names = [{constant_name(m) for _, m in reflect(x)[0].get("PER_BATCH", [])} for x in (old_list, new_list)]
    added = names[1] - names[0]
    if not added:
        return []
    decls = split_declarations(Preprocessor(sources, job["defines"]).run(job["main"]))
    return sorted((d.name, d.semantic or "") for k, t in enumerate(decls)
                  if (d := classify(t, k)) and d.kind == "constant" and d.name in added)


def write_addon_pak(path, files):
    with zipfile.ZipFile(path, "w", zipfile.ZIP_STORED) as z:
        for name, data in sorted(files.items()):
            info = zipfile.ZipInfo(name, (2026, 2, 20, 13, 37, 0))
            info.create_system = 0
            z.writestr(info, data)


def write_pak_cfg(original, path, pak_name):
    """Data/pak.cfg with one more line; paks listed there win over ShaderCache.pak."""
    with open(original, "rb") as f:
        text = f.read()
    eol = b"\r\n" if b"\r\n" in text else b"\n"
    anchor = b"engine\\shadersbin.pak"
    if text.count(anchor) != 1:
        raise BuildError("Data/pak.cfg does not list engine\\shadersbin.pak exactly once")
    with open(path, "wb") as f:
        f.write(text.replace(anchor, anchor + eol + b"engine\\" + pak_name.encode()))


def write_full_pak(original, path, files):
    """Copy ShaderCache.pak record by record and swap only the given members."""
    with zipfile.ZipFile(original) as z, open(original, "rb") as src, open(path, "wb") as dst:
        infos = sorted(z.infolist(), key=lambda i: i.header_offset)
        central_start = z.start_dir
        src.seek(central_start)
        central = src.read()
        offsets, bounds = {}, [i.header_offset for i in infos] + [central_start]
        for info, end in zip(infos, bounds[1:]):
            src.seek(info.header_offset)
            offsets[info.filename] = dst.tell()
            if info.filename not in files:
                shutil.copyfileobj(_Limited(src, end - info.header_offset), dst, 1 << 20)
                continue
            head = bytearray(src.read(30))
            names = src.read(sum(struct.unpack_from("<HH", head, 26)))
            data = files[info.filename]
            struct.pack_into("<III", head, 14, zlib.crc32(data), len(data), len(data))
            dst.write(head + names + data)
        new_central, i, start = bytearray(central), 0, dst.tell()
        while new_central[i:i + 4] == b"PK\1\2":
            n, x, c = struct.unpack_from("<HHH", new_central, i + 28)
            name = bytes(new_central[i + 46:i + 46 + n]).decode()
            if name in files:
                struct.pack_into("<III", new_central, i + 16, zlib.crc32(files[name]), len(files[name]), len(files[name]))
            struct.pack_into("<I", new_central, i + 42, offsets[name])
            i += 46 + n + x + c
        if new_central[i:i + 4] != b"PK\5\6":
            raise BuildError("unexpected data after the central directory")
        struct.pack_into("<I", new_central, i + 16, start)
        dst.write(new_central)


class _Limited:
    def __init__(self, f, left):
        self.f, self.left = f, left

    def read(self, n):
        data = self.f.read(min(n, self.left))
        self.left -= len(data)
        return data


def parse_defines(items):
    out = {}
    for item in items:
        k, _, v = item.partition("=")
        out[k] = v or "1"
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--src", help="directory with modified .cfx/.cfi files (omit for the unmodified game source)")
    ap.add_argument("--shaders", required=True, help="comma separated file@EntryPoint names, or @FILE with one per line")
    ap.add_argument("--out", required=True)
    ap.add_argument("--game", default=DEFAULT_GAME, help="root with unmodified game files, only read (default: %(default)s)")
    ap.add_argument("--pak-name", default="photomode_shaders.pak")
    ap.add_argument("--full", action="store_true", help="also write a complete ShaderCache.pak replacement")
    ap.add_argument("--compiler", choices=("linux", "wine"), default="linux",
                    help="linux: native DXC 1.7.2308; wine: the game's own dxcompiler.dll")
    ap.add_argument("--replace-unchanged", action="store_true",
                    help="store the recompiled blob even when its code equals the original")
    ap.add_argument("--all-flags", action="store_true",
                    help="also add the flag combinations that the shipped cache lacks and the game would compile itself")
    ap.add_argument("--define", action="append", default=[], metavar="NAME[=VALUE]")
    ap.add_argument("--jobs", type=int, default=MAX_JOBS)
    ap.add_argument("--keep-hlsl", action="store_true", help="write the generated HLSL to OUT/hlsl")
    a = ap.parse_args()

    engine = os.path.join(a.game, "Engine")
    if os.path.abspath(a.out).startswith(os.path.abspath(a.game) + os.sep):
        raise BuildError("refusing to write inside the game directory")
    if a.src and not os.path.isdir(a.src):
        raise BuildError(f"{a.src} is not a directory")
    check_base(a.game)
    names = open(a.shaders[1:]).read().split() if a.shaders.startswith("@") else a.shaders.split(",")
    names = [n.strip() for n in names if n.strip()]
    cache_path, shaders_pak = os.path.join(engine, "ShaderCache.pak"), os.path.join(engine, "Shaders.pak")
    cache = zipfile.ZipFile(cache_path)
    layouts = parse_layouts(cache.read(CACHE + "ResourceLayoutBinCache.txt"))
    sources = Sources(shaders_pak, a.src)
    flags = parse_runtime_flags(sources.zip.read("Shaders/RunTime.ext").decode("latin-1"))
    if a.compiler == "wine" and not os.path.isdir(wine_env()["WINEPREFIX"]):
        os.makedirs(os.path.dirname(wine_env()["WINEPREFIX"]), exist_ok=True)
        subprocess.run(["wineboot", "-i"], env=wine_env(), capture_output=True, check=True)
    os.makedirs(a.out, exist_ok=True)
    tmp = tempfile.mkdtemp(prefix="build-", dir=a.out)

    jobs, resources = [], {}
    for full in names:
        file, _, entry = full.partition("@")
        found = [c for c in CLASSES if f"{CACHE}{c}/{file.lower()}@{entry.lower()}" in cache.namelist()]
        if len(found) != 1:
            raise BuildError(f"{full} is not in the shader cache")
        member = f"{CACHE}{found[0]}/{file.lower()}@{entry.lower()}"
        stage, profile, stage_mask = CLASSES[found[0]]
        res = CacheFile(cache.read(member))
        if not res.rows:
            raise BuildError(f"{full} has no compiled permutations in the cache (the game never uses it)")
        text = sources.read(file + ".cfx")
        wanted = sorted({f for f in re.findall(r"%(_RT_\w+)", text) if f in flags})
        if len(wanted) > 20:
            raise BuildError(f"{full}: too many runtime flags to enumerate ({len(wanted)})")
        perms = resolve_permutations([r[0] for r in res.rows], stage, layouts, flags, wanted)
        missing = [f"{r[0]:08x}" for r in res.rows if r[0] not in perms]
        if missing:
            raise BuildError(f"{full}: cannot identify permutation(s) {', '.join(missing)}")
        cfxb = cache.read(f"{CACHE}{file.lower()}.cfxb")
        code = Preprocessor(sources, {}).run(file + ".cfx")
        fillable = set()
        for fn in set(re.findall(r"\b(\w+)\s*\(", code)):
            lists = affected_parameters(cfxb, fn)
            if lists:
                fillable.update(lists[0])
        resources[member] = res
        todo = [(row[0], *perms[row[0]], res.item(row)[1]) for row in res.rows]
        if a.all_flags:
            samples = [f for f in wanted if "DEBUG" not in f]
            for layout in sorted({p[1] for p in perms.values()}):
                for n in range(len(samples) + 1):
                    for combo in itertools.combinations(samples, n):
                        mask = sum(flags[f] for f in combo)
                        name = zlib.crc32(f"(rt{mask:x})(rl{layout:x})({stage.lower()})".encode())
                        if name not in perms:
                            todo.append((name, mask, layout, combo, None))
        for name, mask, layout, combo, original in todo:
            defines = {"%" + f: 1 for f in combo}
            defines["%_" + stage] = 1
            defines.update(parse_defines(a.define))
            jobs.append(dict(label=f"{file}@{entry}.{name:08x}", member=member, name=name, main=file + ".cfx",
                             entry=entry, defines=defines, layout=layouts[layout], layout_hash=layout, flags=combo,
                             stage_mask=stage_mask, profile=profile, original=original, src=a.src,
                             shaders_pak=shaders_pak, compiler=a.compiler, tmp=tmp, fillable=fillable,
                             sibling=res.item(res.rows[0])[1]))
    workers = max(1, min(a.jobs, MAX_JOBS, len(jobs)))
    print(f"{len(names)} shaders, {len(jobs)} permutations, {workers} processes, compiler: {a.compiler}")
    with ProcessPoolExecutor(workers) as pool:
        results = list(pool.map(build_permutation, jobs))

    failed, replaced, report = 0, {}, []
    for job, r in zip(jobs, results):
        flags_text = "|".join(f[4:] for f in job["flags"]) or "-"
        if r.get("impossible"):
            print(f"skip {job['label']} [{flags_text}] neither the game's source nor ours compiles for it: {next((l for l in r['impossible'].splitlines() if 'error' in l), '')[:200]}")
            continue
        if r["errors"]:
            failed += 1
            print(f"FAIL {job['label']} [{flags_text}]")
            for e in r["errors"]:
                print("     " + e)
            continue
        state = "same code" if r["same_code"] else "changed"
        if r["same_hash"]:
            state = "same DXIL hash"
        if r["same_bytes"]:
            state = "byte identical"
        print(f"ok   {job['label']} [{flags_text}] RL{job['layout_hash']:x} {state}, reflection "
              f"{'equal' if r['same_reflection'] else 'differs (compatible)'}")
        for n in r["notes"] + r["warnings"]:
            print("     note: " + n)
        report.append(dict(shader=job["label"], flags=list(job["flags"]), layout=f"{job['layout_hash']:x}", state=state,
                           same_reflection=r["same_reflection"], same_psv=r["same_psv"], notes=r["notes"]))
        if a.keep_hlsl:
            os.makedirs(os.path.join(a.out, "hlsl"), exist_ok=True)
            with open(os.path.join(a.out, "hlsl", job["label"] + ".hlsl"), "w", encoding="latin-1") as f:
                f.write(r["hlsl"])
        if a.replace_unchanged or not r["same_code"]:
            replaced.setdefault(job["member"], {})[job["name"]] = r["blob"]
    if failed:
        print(f"{failed} of {len(jobs)} permutations failed, no pak written (intermediate files: {tmp})")
        return 1
    shutil.rmtree(tmp, ignore_errors=True)

    if a.all_flags:
        files = {m: resources[m].extend(blobs) for m, blobs in replaced.items()}
        files[CACHE + "lookupdata.bin"] = update_lookup(cache.read(CACHE + "lookupdata.bin"), files)
    else:
        files = {m: resources[m].rebuild(blobs) for m, blobs in replaced.items()}
        for member, data in files.items():
            check_rebuilt(resources[member], data, replaced[member])
    with open(os.path.join(a.out, "report.json"), "w") as f:
        json.dump(report, f, indent=1)
    if not files:
        print("every permutation compiles to the shipped code, nothing to package")
        return 0
    addon = os.path.join(a.out, a.pak_name)
    write_addon_pak(addon, files)
    print(f"wrote {addon} ({len(files)} files)")
    write_pak_cfg(os.path.join(a.game, "Data", "pak.cfg"), os.path.join(a.out, "pak.cfg"), a.pak_name)
    if a.full:
        full = os.path.join(a.out, "ShaderCache.pak")
        write_full_pak(cache_path, full, files)
        print(f"wrote {full}")
    return 0


def check_rebuilt(old, data, blobs):
    """Read the new resource the way the engine does: offset and count from lookupdata, not the header."""
    count = len(old.rows)
    if data[:16] != old.raw[:16]:
        raise BuildError("resource header changed")
    for k, row in enumerate(old.rows):
        name, sized, offset = struct.unpack_from("<III", data, old.dir_offset + 12 * k)
        packed = data[offset:offset + (sized & 0xFFFFFF)]
        item = lzss_decode(packed[4:], struct.unpack_from("<I", packed)[0])
        head, blob = old.item(row)
        want = blobs.get(row[0], blob)
        if name != row[0] or item[12:] != want or item[:4] != head[:4] or item[8:12] != head[8:] \
                or struct.unpack_from("<I", item, 4)[0] != zlib.crc32(want):
            raise BuildError(f"rebuilt resource failed verification at row {k} of {count}")


if __name__ == "__main__":
    try:
        sys.exit(main())
    except BuildError as e:
        sys.exit(f"error: {e}")
