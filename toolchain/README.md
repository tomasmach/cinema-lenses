# KCD2 shader cache builder (game 1.5.6, D3D12)

`build.py` recompiles selected shaders for every permutation the shipped cache contains, checks the bindings and
writes a pak. It reads the unmodified 1.5.6 files in `orig/` of the shared data (see `docs/testovani.md`) (checked by SHA-256), never a live install, because an
installed mod would become the reference.

## Use

For the mod run `shaders/build.sh`, it calls this with the right options.

    python3 build.py --src DIR --shaders depthoffield@CompositeDofPS,depthoffield@DofPS --out OUT --compiler wine
    python3 verify.py OUT/photomode_shaders.pak

- `--src` holds only the modified `.cfx`/`.cfi` files, everything else comes from `orig/Engine/Shaders.pak`.
  Leave it out to compile the unmodified source.
- `--shaders` takes `file@EntryPoint` names or `@list.txt`.
- `--compiler linux` (default) is native DXC 1.7.2308. `--compiler wine` runs the game's own `dxcompiler.dll` and is
  the one to ship: unmodified source gives byte-identical blobs.
- `--full` also writes a complete `ShaderCache.pak`. `--replace-unchanged` stores recompiled blobs even when the code
  equals the original. `--keep-hlsl` writes the generated HLSL. `--jobs` is capped at 6. `--game` selects another
  root with unmodified files.
- Permutations whose code did not change keep their shipped bytes.
- Any incompatible binding, unknown constant, unidentified permutation or compile error gives exit code 1 and no pak.

Output: `photomode_shaders.pak` (only changed files), `pak.cfg`, `report.json`, optionally `ShaderCache.pak`.

## Install

1. Copy `photomode_shaders.pak` to `Engine/` and the line `engine\photomode_shaders.pak` into `Data/pak.cfg`
   (the generated `pak.cfg` is the shipped file plus that line).
2. Or name it `Engine/IPL_ShadersBin-part0.pak`, which the game opens without a change of `pak.cfg`. The release does this, see
   `docs/hra.md`.
3. Or replace `Engine/ShaderCache.pak` with the `--full` output.

`Mods/<id>/Data/*.pak` is mounted under `data\`, the shader cache is read from `engine\`.

## Requirements

`dxc/linux` in the shared data is Microsoft's `linux_dxc_2023_08_14.x86_64.tar.gz`. `dxc/game` is `dxc.exe` from
`dxc_2023_08_14.zip` plus `dxcompiler.dll` and `dxil.dll` from the game's `Bin/Win64Shared`.
Both come from https://github.com/microsoft/DirectXShaderCompiler/releases/tag/v1.7.2308.
The wine prefix is created in `run/wineprefix` on first use.

## Formats

**Resource** `cg?shaders/<file>@<entry>`: `CPCK`, u32 version 10, u32 count, u32 directory offset. Directory rows are
u32 name, u24 size + u8 flags (0x80 compressed, 0x02 shares data with an earlier row), u32 offset. An item is a u32
unpacked size and an LZSS stream (4096 byte ring, matches 3 to 18). Unpacked: u8 u8 u16, u32 crc32 of the blob, u32 0,
DXBC container.

**Row name**: crc32 of lower case `(GL%llx)(RT%llx)(MD%x)(MDV%x)(RL%llx)(PSS%x)(PS)`. GL, MD, MDV and PSS are omitted
when zero. RT is the runtime flag mask from `RunTime.ext`, RL the hash in `ResourceLayoutBinCache.txt`.

**lookupdata.bin**: 24 byte header, u32 count, then per resource u32 key, u32 row count, u32 directory offset, u32
source CRC, u16 4, u16 3. The engine takes count and offset from here, so `build.py` keeps both and puts blobs that no
longer fit after the directory. The source CRC equals the u32 at offset 4 of the `.cfxb`.

**Registers**: the engine rewrites `register(tN)` per layout. The new index is the position of the binding in its set,
the space is the layout slot.

**PER_BATCH**: global constants, normally sorted by crc32 of the name. The engine fills them by name from the blob's
reflection. A new constant is accepted only if some function of the shipped `.cfxb` lists it. A per-function record is
u32 crc32(name), u32 constants, u32 samplers, u32 textures, u32 functions, u32 size, then the lists in that order. `build.py` keeps the shipped members at their offsets and appends new ones.

## Source dialect traps

- `#if NAME` is true when NAME is defined, even as 0.
- `min16float` is compiled as `float`.
- `%_RT_*` flags are only set as in the shipped permutations. A combination missing there cannot be added.
  The game compiles such a combination itself from the shipped source and stores it in
  `Saved Games/kingdomcome2/shaders/cache/d3d12`, so a replacement does not affect it.
- Not supported: per-material and per-instance constants, shaders with GL/MD/MDV/PSS masks, geometry and tessellation
  stages.
