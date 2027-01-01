"""Runs the HLSL that build.py generated from the engine shaders, with the pass structure of the game."""
import os, pathlib, re, struct, subprocess, sys
import numpy as np, wgpu
sys.path.insert(0, str(pathlib.Path(__file__).parent)); sys.path.insert(0, str(pathlib.Path(__file__).parent.parent))
import gen
from tone import tonemap
H = pathlib.Path(__file__).parent; ROOT = H.parent
#: Shared by all checkouts: compilers, captured pictures, builds to compare with.
DATA = pathlib.Path(os.environ.get("CINEMA_LENSES_DATA") or pathlib.Path.home() / ".local/share/cinema-lenses")
D = DATA / "dxc/linux"
#: The build of this checkout, made by shaders/build.sh harness.
OWN = ROOT / "out/hlsl"
(H / "build_engine").mkdir(exist_ok=True)
ENV = dict(os.environ, LD_LIBRARY_PATH=str(D / "lib"))
NAMES = dict(down="depthoffield@DownscaleDofPS.e7f411f7", down_sr="depthoffield@DownscaleDofPS.52a10017", tile="depthoffield@TileMinCoCPS.95470a16", gather="depthoffield@DofPS.6097b3f0",
             down_35="depthoffield@DownscaleDofPS.e5960291", smooth="depthoffield@DofPS.eb7cf393", comp="depthoffield@CompositeDofPS.2b0f9a10", comp_sr="depthoffield@CompositeDofPS.48084334", uber="posteffectsgame@UberGamePostProcessPS.7046749e")
ENTRY = dict(down="DownscaleDofPS", down_sr="DownscaleDofPS", down_35="DownscaleDofPS", tile="TileMinCoCPS", gather="DofPS", smooth="DofPS", comp="CompositeDofPS", comp_sr="CompositeDofPS", uber="UberGamePostProcessPS")
N = {1: 4, 2: 5, 3: 2, 4: 6, 5: 7, 6: 8, 7: 9}  # lens numbers of rounds 1 and 2 to the order with three Arcanas
F16, F32, RG16 = "rgba16float", "rgba32float", "rg16float"
U = wgpu.TextureUsage
VS = """struct O { float4 p : SV_Position; float4 a : TEXCOORD0; float4 b : TEXCOORD1; float4 c : TEXCOORD2; float4 d : TEXCOORD3; };
O main(uint id : SV_VertexID) { O o = (O)0; o.p = float4(id == 1 ? 3 : -1, id == 2 ? 3 : -1, 0, 1); o.a = float4(o.p.xy * float2(0.5, -0.5) + 0.5, 0, 0); return o; }"""
VS_TILE = VS.replace("return o;", "float2 u = o.a.xy; o.a = u.xyxy + float4(-1,0,1,0)*T.zwzw; o.b = u.xyxy + float4(0,-1,0,1)*T.zwzw; o.c = u.xyxy + float4(-1,-1,1,1)*T.zwzw; o.d = u.xyxy + float4(-1,1,1,-1)*T.zwzw; return o;").replace("struct O", "cbuffer C : register(b0, space3) { float4 T; };\nstruct O", 1)

def dxc(args): 
    r = subprocess.run([str(D / "bin/dxc"), *args], capture_output=True, text=True, env=ENV)
    if r.returncode: raise SystemExit(r.stderr[:3000])
    return r.stdout

#: The driver compiles the shaders itself, as in the game. Otherwise wgpu translates them first, and that costs registers and time the game does not pay.
#: Only for milliseconds (run.sh --direct): wgpu dropped the feature after 0.24.
DIRECT = "DIRECT" in os.environ
def module(d, path):
    code = path.read_bytes()
    if not DIRECT: return d.create_shader_module(code=code.replace(struct.pack("<II", 2 << 16 | 17, 55), b"", 1))
    from wgpu.backends.wgpu_native import _api, lib, ffi
    words = ffi.new("uint32_t[]", len(code) // 4); ffi.memmove(words, code, len(code)); s = ffi.new("WGPUShaderModuleDescriptorSpirV *"); s.label = _api.to_c_string_view(""); s.sourceSize = len(code) // 4; s.source = words
    return _api.GPUShaderModule("", lib.wgpuDeviceCreateShaderModuleSpirV(d._internal, s), d)

class Device:
    def __init__(self):
        ad = wgpu.gpu.request_adapter_sync(power_preference="high-performance")
        self.d = ad.request_device_sync(required_features=["float32-filterable", "timestamp-query"] + ["spirv-shader-passthrough"] * DIRECT, required_limits={"max-bind-groups": 4})
        mk = lambda f: self.d.create_sampler(mag_filter=f, min_filter=f, address_mode_u="clamp-to-edge", address_mode_v="clamp-to-edge")
        self.lin, self.pt = mk("linear"), mk("nearest")
        self.black = self.tex(1, 1)
        self.q = self.d.create_query_set(type="timestamp", count=2)
        self.qb = self.d.create_buffer(size=16, usage=wgpu.BufferUsage.QUERY_RESOLVE | wgpu.BufferUsage.COPY_SRC)
    def tex(self, w, h, fmt=F16): return self.d.create_texture(size=(w, h, 1), format=fmt, usage=U.TEXTURE_BINDING | U.RENDER_ATTACHMENT | U.COPY_DST | U.COPY_SRC)
    def upload(self, a, fmt=F16):
        h, w = a.shape[:2]
        if a.shape[-1] == 3: a = np.dstack([a, np.ones((h, w), np.float32)])
        a = a.astype(np.float16 if fmt == F16 else np.float32); t = self.tex(w, h, fmt)
        self.d.queue.write_texture({"texture": t}, a.tobytes(), {"bytes_per_row": w * a.itemsize * 4}, (w, h, 1)); return t
    def read(self, t):
        w, h, _ = t.size; kind = np.float32 if t.format == F32 else np.float16; ch = 2 if t.format == RG16 else 4
        px = ch * kind().itemsize; pitch = (w * px + 255) // 256 * 256
        raw = self.d.queue.read_texture({"texture": t}, {"bytes_per_row": pitch}, (w, h, 1))
        return np.frombuffer(raw, np.uint8).reshape(h, pitch)[:, :w * px].copy().view(kind).reshape(h, w, ch).astype(np.float32)

class Engine:
    """One set of shaders: the modified build or the unmodified one."""
    def __init__(self, dev, hlsl, tag, defines=()):
        self.v, self.p, self.tag = dev, {}, tag
        out = H / "build_engine" / tag; out.mkdir(parents=True, exist_ok=True)
        for f, src in (("vs", VS), ("vst", VS_TILE)):
            (out / f"{f}.hlsl").write_text(src); dxc(["-spirv", "-T", "vs_6_0", "-E", "main", "-fvk-b-shift", "0", "3", str(out / f"{f}.hlsl"), "-Fo", str(out / f"{f}.spv")])
        jobs = []
        for k, n in NAMES.items():
            src = pathlib.Path(hlsl) / f"{n}.hlsl"; text = src.read_text(encoding="latin-1")
            text = text.replace('DnScDoF_HDRTargSamp, tc, offset)', 'DnScDoF_HDRTargSamp, tc + offset * vDofParams2.z * PS_ScreenSize.zw)')
            for a, b in defines: text = re.sub(a, b, text)
            f = out / f"{k}.hlsl"; f.write_text(text, encoding="latin-1")
            shift = sum((["-fvk-t-shift", "10", str(s), "-fvk-s-shift", "40", str(s), "-fvk-b-shift", "60", str(s)] for s in range(3)), [])
            jobs.append((k, text, subprocess.Popen([str(D / "bin/dxc"), "-spirv", "-fspv-target-env=vulkan1.1", "-HV", "2018", "-Zpr", "-T", "ps_6_2", "-E", ENTRY[k], *shift, str(f), "-Fo", str(out / f"{k}.spv")], env=ENV, stderr=subprocess.PIPE, text=True)))
        for k, text, job in jobs:
            err = job.communicate()[1]
            if job.returncode: raise SystemExit(f"{k}: {err[:3000]}")
            self.p[k] = self.pipeline(k, text, out)
    def pipeline(self, k, text, out):
        d, V = self.v.d, wgpu.ShaderStage.FRAGMENT
        tex = {m[0]: int(m[1]) for m in re.findall(r"Texture2D\s*(?:<[^>]*>)?\s*(\w+)\s*:\s*register\(t(\d+), space0\)", text)}
        smp = {m[0]: int(m[1]) for m in re.findall(r"SamplerState\s+(\w+)\s*:\s*register\(s(\d+), space0\)", text)}
        cb = re.search(r"cbuffer PER_BATCH\s*:\s*register\(b0, space(\d)\)\s*\{(.*?)\};", text, re.S)
        members, size = {}, 0
        if cb:
            for name, n in re.findall(r"float4?\s+(\w+)\s*(?:\[([^\]]+)\])?\s*;", cb.group(2)):
                members[name] = size; size += 16 * (eval(n) if n else 1)
        view = None
        if "cbuffer CBPerViewGlobal" in text:
            listing = dxc(["-HV", "2018", "-Zpr", "-T", "ps_6_2", "-E", ENTRY[k], str(out / f"{k}.hlsl")])
            view = (int(re.search(r"CV_ScreenSize;\s*; Offset:\s*(\d+)", listing).group(1)), 8192)
        groups = [[dict(binding=10 + t, visibility=V, texture={"sample_type": "float"}) for t in tex.values()] + [dict(binding=40 + s, visibility=V, sampler={"type": "filtering"}) for s in smp.values()], [], []]
        if cb: groups[int(cb.group(1))].append(dict(binding=60, visibility=V, buffer={"type": "uniform"}))
        if view: groups[1].append(dict(binding=60, visibility=V, buffer={"type": "uniform"}))
        groups.append([dict(binding=0, visibility=wgpu.ShaderStage.VERTEX, buffer={"type": "uniform"})] if k == "tile" else [])
        lay = [d.create_bind_group_layout(entries=g) for g in groups]
        fm = {"down": [F16, F16, RG16], "down_sr": [F16, F16, RG16], "down_35": [F16, F16, RG16], "gather": [F16, F16, RG16], "smooth": [F16, F16, RG16], "tile": [RG16]}.get(k, [F16])
        vs = module(d, out / ("vst.spv" if k == "tile" else "vs.spv"))
        ps = module(d, out / f"{k}.spv")
        pipe = d.create_render_pipeline(layout=d.create_pipeline_layout(bind_group_layouts=lay), vertex={"module": vs, "entry_point": "main"},
            fragment={"module": ps, "entry_point": ENTRY[k], "targets": [{"format": x} for x in fm]}, primitive={"topology": "triangle-list"})
        return dict(pipe=pipe, lay=lay, tex=tex, smp=smp, members=members, size=size, space=int(cb.group(1)) if cb else None, view=view, fm=fm)
    def buf(self, b): return self.v.d.create_buffer_with_data(data=bytes(b), usage=wgpu.BufferUsage.UNIFORM)
    def draw(self, k, size, tex, const, off=None):
        p, d, v = self.p[k], self.v.d, self.v
        e = [[dict(binding=10 + i, resource=tex.get(n, v.black).create_view()) for n, i in p["tex"].items()]
             + [dict(binding=40 + i, resource=v.pt if ("PCSamp" in n or n == "DnScDoF_DepthSamp") else v.lin) for n, i in p["smp"].items()], [], []]
        if p["space"] is not None:
            b = bytearray(max(p["size"], 16))
            for n, o in p["members"].items():
                if n in const:
                    x = np.asarray(const[n], np.float32).tobytes(); b[o:o + len(x)] = x
            e[p["space"]].append(dict(binding=60, resource={"buffer": self.buf(b)}))
        if p["view"]:
            o, n = p["view"]; b = bytearray(n); struct.pack_into("<4f", b, o, size[0], size[1], 1 / size[0], 1 / size[1]); e[1].append(dict(binding=60, resource={"buffer": self.buf(b)}))
        e.append([dict(binding=0, resource={"buffer": self.buf(struct.pack("<4f", 0, 0, *off))})] if k == "tile" else [])
        out = [v.tex(*size, f) for f in p["fm"]]
        enc = d.create_command_encoder()
        rp = enc.begin_render_pass(color_attachments=[dict(view=t.create_view(), load_op="clear", store_op="store", clear_value=(0, 0, 0, 0)) for t in out],
            timestamp_writes={"query_set": v.q, "beginning_of_pass_write_index": 0, "end_of_pass_write_index": 1})
        rp.set_pipeline(p["pipe"])
        for i, x in enumerate(e): rp.set_bind_group(i, d.create_bind_group(layout=p["lay"][i], entries=x))
        rp.draw(3); rp.end(); enc.resolve_query_set(v.q, 0, 2, v.qb, 0); d.queue.submit([enc.finish()])
        if self.times is not None:
            t0, t1 = struct.unpack("<QQ", d.queue.read_buffer(v.qb)); self.times[k] = self.times.get(k, 0) + (t1 - t0) * 10 / 1e6
        return out if len(out) > 1 else out[0]
    times = None
    last_z = 9  # the engine leaves the tap count of the last DofPS pass in vDofParamsFocus1.z
    def dof(self, S, Dp, focus0, focus1, near_amount=0.0, ratio=2, tiles=5, offset=None):
        """offset: part of the picture by which the depth was moved, for depth that is coarser than the picture. Its resolution then sets that of the layers."""
        w, h, _ = S.size; layer = (w // ratio, h // ratio) if offset is None else (Dp.size[0] // 2, Dp.size[1] // 2); ratio = w / layer[0]
        k = dict(vDofParamsFocus0=focus0, vDofParamsFocus1=focus1, vDofParams2=(*(offset or (0, 0)), 1 / ratio, near_amount), vDofParams3=(0, 0, 0, 0), PS_NearFarClipDist=(0, 1, 0, 0))
        down = "down" if offset is None and ratio == 2 else "down_sr" if abs(ratio - 3) < .1 else "down_35"
        if offset is not None: k["vDofParams3"] = tuple(-(.75 if down == "down_sr" else 1) / x for x in (w, h)) + (0, 0)
        n, f, c = self.draw(down, layer, dict(DnScDoF_Depth=Dp, DnScDoF_HDRTarg=S), dict(k, PS_ScreenSize=(*layer, 1 / layer[0], 1 / layer[1])))
        t, sz = c, layer
        for _ in range(tiles):
            nx = (max(1, sz[0] // 2), max(1, sz[1] // 2)); t = self.draw("tile", nx, dict(TMCoC_SCoC=t), {}, (1 / sz[0], 1 / sz[1])); sz = nx
        taps = np.zeros((49, 4), np.float32)
        def kernel(n):
            for i in range(n * n):
                a, b = 2 * (i % n) / (n - 1) - 1, 2 * (i // n) / (n - 1) - 1
                r, phi = (a, np.pi / 4 * b / a if a else 0) if abs(a) > abs(b) else (b, np.pi / 2 - np.pi / 4 * (a / b if b else 0))
                taps[i, :2] = r * np.cos(phi), r * np.sin(phi)
            return taps.copy()
        ss = (*layer, 1 / layer[0], 1 / layer[1])
        a = self.draw("gather", layer, dict(DOF_HDRDoF0=n, DOF_HDRDoF1=f, DOF_CoCM=t), dict(vDofParamsFocus0=focus0, vDofParamsFocus1=(focus1[0], focus1[1], 49, focus1[3]), g_Taps=kernel(7), PS_ScreenSize=ss, vDofParams2=k["vDofParams2"]))
        b = self.draw("smooth", layer, dict(DOF_HDRDoF0=a[0], DOF_HDRDoF1=a[1], DOF_CoCM=t), dict(vDofParamsFocus0=focus0, vDofParamsFocus1=(focus1[0], focus1[1], 9, focus1[3]), g_Taps=kernel(3), PS_ScreenSize=ss, vDofParams2=k["vDofParams2"]))
        self.layers = dict(near=n, far=f, coc=c, tile=t, gather=a, smooth=b)
        return self.draw("comp" if offset is None else "comp_sr", (w, h), dict(CDOF_Depth=Dp, CDOF_STarg=S, CDOF_HDRDoF0=b[0], CDOF_HDRDoF1=b[1]), dict(k, vDofParamsFocus1=(focus1[0], focus1[1], self.last_z, focus1[3]), PS_ScreenSize=(w, h, 1 / w, 1 / h)))
    def screen(self, display, code):
        w, h, _ = display.size
        k = dict(UberPostParams0=(0, 0, 0, 0), UberPostParams1=(0, 1, 0, 0.0905), UberPostParams2=(0, code, 0, 0), UberPostParams3=(1, 1, 1, 0), UberPostParams5=(0, 0, 0, 0))
        return self.draw("uber", (w, h), dict(upScreenTex=display, upMaskTex=self.v.black), k)

f32 = np.float32
def engine_constants(A, p3, q, r):
    """Float32 arithmetic of the engine; A, p3, q, r may be arrays."""
    A, p3, q, r = (np.asarray(x, np.float64) for x in (A, p3, q, r))
    blur, mx, mn, limit = f32(A), f32(q / 2048 - p3), f32(r), f32(q / 2048)
    w = f32(2) * blur; L = limit - mx; x = f32(1) / (L + f32(1e-6)); y = -limit / (L + f32(1e-6)); z = mn / (w + f32(1e-6))
    return (x, y, np.zeros_like(x), z), (np.full_like(x, .4), np.full_like(x, 6), np.zeros_like(x), w)

def photo(preset, modifiers, blur, focus=None, aspect=16 / 9):
    """The two constants as the script sends them: three float numbers in photo mode, the glass code in the first one while playing."""
    f0, f1 = engine_constants(*gen.codes(preset, modifiers, blur, focus, aspect)); isGame = isinstance(focus, dict) and focus.get("game")
    near = (float(gen.screen_code(preset, modifiers, focus)), 6., 1.) if isGame else tuple(float(np.float32(v)) for v in gen.flare_codes(preset, modifiers, focus))
    return tuple(float(v) for v in f0), near + (float(f1[3]),)

def picture(E, S, D, preset, modifiers, blur, focus=None, ratio=2, tiles=5):
    """The finished picture as 8 bit values. The composite draws the glass too, so there is no full-screen pass."""
    out = E.v.read(E.dof(S, D, *photo(preset, modifiers, blur, focus, S.size[0] / S.size[1]), ratio=ratio, tiles=tiles))[..., :3]
    assert np.isfinite(out).all(); return (np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)
