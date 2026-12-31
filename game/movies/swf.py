"""Reads and writes the tags of a Flash or GFx movie."""
import struct, zlib

def read(path):
    """Header bytes in front of the tags and the list of (code, body)."""
    data = open(path, 'rb').read()
    body = zlib.decompress(data[8:]) if data[:1] == b'C' else data[8:]
    size = (5 + 4 * (body[0] >> 3) + 7) // 8 + 4
    tags, at = [], size
    while at < len(body):
        head, = struct.unpack_from('<H', body, at); at += 2
        code, length = head >> 6, head & 63
        if length == 63: length, = struct.unpack_from('<I', body, at); at += 4
        tags.append((code, body[at:at + length])); at += length
        if code == 0: break
    return data[3], body[:size], tags

def write(path, version, head, tags, magic=b'FWS'):
    """magic is FWS for a Flash movie and GFX for one of the game."""
    body = head + b''.join(struct.pack('<HI', code << 6 | 63, len(b)) + b for code, b in tags)
    data = magic + bytes([version]) + struct.pack('<I', 8 + len(body)) + body
    open(path, 'wb').write(data)

def text(s): return s.encode() + b'\0'

def bits(*pairs):
    s = ''.join(format(v & ((1 << n) - 1), f'0{n}b') for v, n in pairs)
    s += '0' * (-len(s) % 8)
    return int(s, 2).to_bytes(len(s) // 8, 'big')

def rect(x0, x1, y0, y1): return bits((17, 5), *((v * 20, 17) for v in (x0, x1, y0, y1)))
