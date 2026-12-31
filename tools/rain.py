"""rain.py PAK OUT: a small pak that lets our full-screen shader run together with the mod RainLightingFix.

That mod replaces the effect file posteffectsgame.cfxb. Its source number differs, so the game throws away every compiled shader of
the effect and compiles the original ones again. Only the row of our own shader gets the number of the mod: ours is accepted, the
rain shaders are still compiled from the file of the mod. The game has to open this pak after ours, so it is the next part."""
import os, struct, sys, zipfile, zlib
W = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, f'{W}/toolchain'); import build
RAIN = 0xFA9F10B3
TABLE = build.CACHE + 'lookupdata.bin'; OURS = build.CACHE + 'cgpshaders/posteffectsgame@ubergamepostprocessps'
def table(raw):
    data = bytearray(raw); key = zlib.crc32(OURS.lower().encode())
    rows = [28 + 20 * k for k in range(struct.unpack_from('<I', data, 24)[0]) if struct.unpack_from('<I', data, 28 + 20 * k)[0] == key]
    assert len(rows) == 1, rows
    struct.pack_into('<I', data, rows[0] + 12, RAIN); return bytes(data)
if __name__ == '__main__':
    build.write_addon_pak(sys.argv[2], {TABLE: table(zipfile.ZipFile(sys.argv[1]).read(TABLE))}); print(sys.argv[2], os.path.getsize(sys.argv[2]))
