"""own_names.py PAK OUT: the shader pak with names of its own for our depth of field shaders.

The game looks for a compiled shader first in Saved Games/kingdomcome2/shaders/cache and only then in the paks. There it keeps variants it
has compiled itself, also of the unmodified shaders, and those would hide ours until the player deletes that folder. Shaders with a name
the unmodified game does not have can never be found there. The name is stored in the compiled effect (depthoffield.cfxb) once as text
and four times as a CRC32. A name of the same length whose CRC sorts to the same place changes nothing else in the file.

posteffectsgame keeps its names: the mod RainLightingFix brings its own copy of that effect and would not know ours."""
import itertools, os, string, struct, sys, zipfile, zlib
W = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, f'{W}/toolchain'); import build
EFFECT = 'depthoffield'; TABLE = build.CACHE + 'lookupdata.bin'; STEM = 'CinemaLenses'
crc = lambda text: zlib.crc32(text.encode())

def strings(effect):
    """[(crc, text)] of the string table of a compiled effect, in the order of the file."""
    at, end = struct.unpack_from('<II', effect, 12); rows = []
    while at < end:
        stop = effect.index(b'\0', at + 4); rows.append((struct.unpack_from('<I', effect, at)[0], effect[at + 4:stop].decode())); at = stop + 1
    assert at == end and rows == sorted(rows) and all(crc(text) == key for key, text in rows), 'unknown string table'
    return rows

def new_name(old, rows):
    k = rows.index((crc(old), old)); low, high = rows[k - 1][0], rows[k + 1][0] if k + 1 < len(rows) else 1 << 32
    for tail in itertools.product(string.ascii_uppercase + string.digits, repeat=3):
        name = STEM[:len(old) - 3].ljust(len(old) - 3, '_') + ''.join(tail)
        if low < crc(name) < high: return name
    raise build.BuildError(f'no name for {old}')

def rename(effect, old, new):
    a, b = struct.pack('<I', crc(old)), struct.pack('<I', crc(new))
    assert effect.count(a) == 4 and effect.count(a + old.encode() + b'\0') == 1 and b not in effect, f'{old} is stored differently'
    return effect.replace(a + old.encode() + b'\0', a + new.encode() + b'\0').replace(a, b)

def add_rows(table, rows):
    count = struct.unpack_from('<I', table, 24)[0]; end = 28 + 20 * count
    old = [table[k:k + 20] for k in range(28, end, 20)]; key = lambda row: struct.unpack_from('<I', row)[0]
    assert not {key(r) for r in old} & {key(r) for r in rows}
    return table[:24] + struct.pack('<I', count + len(rows)) + b''.join(sorted(old + rows, key=key)) + table[end:]

def convert(files, shipped):
    """files: member -> bytes of our pak, shipped: the ShaderCache.pak of the unmodified game"""
    ours = {f'{EFFECT}@{t.lower()}': t for _, t in strings(shipped.read(f'{build.CACHE}{EFFECT}.cfxb'))}
    effect, original, out, rows, names = shipped.read(f'{build.CACHE}{EFFECT}.cfxb'), shipped.read(TABLE), {}, [], {}
    position = {struct.unpack_from('<I', files[TABLE], k)[0]: k for k in range(28, 28 + 20 * struct.unpack_from('<I', files[TABLE], 24)[0], 20)}
    table = bytearray(files[TABLE])
    for member, data in files.items():
        folder, _, name = member.rpartition('/')
        if name not in ours: out[member] = data; continue
        old = ours[name]; new = names[old] = new_name(old, strings(effect)); effect = rename(effect, old, new)
        renamed = f'{folder}/{EFFECT}@{new.lower()}'; at = position[crc(member.lower())]
        rows.append(struct.pack('<I', crc(renamed.lower())) + bytes(table[at + 4:at + 20])); out[renamed] = data
        table[at:at + 20] = original[at:at + 20]
    strings(effect); out[TABLE] = add_rows(bytes(table), rows); out[f'{build.CACHE}{EFFECT}.cfxb'] = effect
    return out, names

if __name__ == '__main__':
    pak = zipfile.ZipFile(sys.argv[1]); files, names = convert({n: pak.read(n) for n in pak.namelist()}, zipfile.ZipFile(f'{build.DEFAULT_GAME}/Engine/ShaderCache.pak'))
    assert len(names) == 4, names
    build.write_addon_pak(sys.argv[2], files); print(sys.argv[2], ', '.join(f'{a} is {b}' for a, b in names.items()))
