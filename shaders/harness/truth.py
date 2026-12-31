"""Slow, correct thin lens reference: every tap is one ray through the visible pupil of the lens (the same LensPupil as in the shaders), light is mixed linearly and nearer surfaces hide farther ones.
layered(): scene given as layers with coverage, exact. from_picture(): one picture with depth; what is hidden is continued from beside it, rays that meet nothing known are left out."""
import pathlib, struct, numpy as np, wgpu
import engine_run as er
from scipy import ndimage as nd
H = pathlib.Path(__file__).parent

def to_light(d, plain=False):
    c = np.clip(d, 0, 1) ** 2.2
    return c if plain else c / (1.1 - c.max(-1, keepdims=True))
def to_display(c, plain=False):
    c = np.maximum(c, 0)
    if plain: return np.clip(c, 0, 1) ** (1 / 2.2)
    top = c.max(-1, keepdims=True); burn = np.clip((top - 10) / (top + 30), 0, 1)
    return np.clip(c * 1.1 / (1 + top) * (1 - burn) + burn, 0, 1) ** (1 / 2.2)

def background(light, depth, reach):
    """Second layer: behind everything that has something farther within reach pixels lies that farther surface."""
    inv = 1 / np.maximum(depth, 1e-3); size = 2 * int(reach) + 1
    farthest = nd.minimum_filter(inv, size=size, mode="nearest"); front = inv - farthest > .15 * inv + 1e-3
    clean = ~nd.binary_dilation(front, iterations=2)
    d1, i1 = nd.distance_transform_edt(~clean, return_indices=True); d2, i2 = nd.distance_transform_edt(front, return_indices=True)
    pick = np.where(d1 < d2 + 6, i1, i2); col, dep = light[pick[0], pick[1]], depth[pick[0], pick[1]]
    soft = np.stack([nd.gaussian_filter(col[..., c], 1.5) for c in range(3)], -1)
    return np.where(front[..., None], soft, light), np.where(front, dep, depth)

class Truth:
    def __init__(self, dev):
        self.v, d = dev, dev.d; out = H / "build_engine/truth"; out.mkdir(parents=True, exist_ok=True)
        (out / "vs.hlsl").write_text(er.VS); er.dxc(["-spirv", "-T", "vs_6_0", "-E", "main", str(out / "vs.hlsl"), "-Fo", str(out / "vs.spv")])
        er.dxc(["-spirv", "-fspv-target-env=vulkan1.1", "-HV", "2018", "-Zpr", "-T", "ps_6_2", "-E", "main", "-I", str(H.parent / "engine"), str(H / "truth.hlsl"), "-Fo", str(out / "ps.spv")])
        F = wgpu.ShaderStage.FRAGMENT; tex = lambda b, dim="2d": dict(binding=b, visibility=F, texture=dict(sample_type="float", view_dimension=dim))
        self.lay = d.create_bind_group_layout(entries=[tex(0, "2d-array"), tex(1), tex(2), tex(3), tex(4), dict(binding=5, visibility=F, sampler=dict(type="filtering")), dict(binding=6, visibility=F, buffer=dict(type="uniform"))])
        mod = lambda f: d.create_shader_module(code=(out / f).read_bytes().replace(struct.pack("<II", 2 << 16 | 17, 55), b"", 1))
        self.pipe = d.create_render_pipeline(layout=d.create_pipeline_layout(bind_group_layouts=[self.lay]), vertex=dict(module=mod("vs.spv"), entry_point="main"),
            fragment=dict(module=mod("ps.spv"), entry_point="main", targets=[dict(format=er.F32)] * 2), primitive=dict(topology="triangle-list"))
    def array(self, layers):
        h, w = layers[0].shape[:2]; U = wgpu.TextureUsage; t = self.v.d.create_texture(size=(w, h, len(layers)), format=er.F16, usage=U.TEXTURE_BINDING | U.COPY_DST)
        for i, a in enumerate(layers): self.v.d.queue.write_texture(dict(texture=t, origin=(0, 0, i)), a.astype(np.float16).tobytes(), dict(bytes_per_row=w * 8, rows_per_image=h), (w, h, 1))
        return t
    def run(self, size, crop, codes, taps, metres=(), layers=None, front=None, back=None, span=(0, 0, .5), batch=16):
        x, y, w, h = crop; d, v = self.v.d, self.v; none = v.black
        arr = (layers or self.array([np.zeros((1, 1, 4))])).create_view(dimension="2d-array"); s, k = v.tex(w, h, er.F32), v.tex(w, h, er.F32)
        m = np.zeros((16, 4), np.float32); m[:len(metres), 0] = metres
        for first in range(0, taps, batch):
            c = np.array([*codes[0], *codes[1], *size, x, y, first, min(batch, taps - first), taps, len(metres), *span, 0], np.float32).tobytes() + m.tobytes()
            res = [arr, *(t.create_view() for t in (front or none, back or none, s, k)), v.lin, dict(buffer=d.create_buffer_with_data(data=c, usage=wgpu.BufferUsage.UNIFORM))]
            s2, k2 = v.tex(w, h, er.F32), v.tex(w, h, er.F32); enc = d.create_command_encoder()
            rp = enc.begin_render_pass(color_attachments=[dict(view=t.create_view(), load_op="clear", store_op="store", clear_value=(0, 0, 0, 0)) for t in (s2, k2)])
            rp.set_pipeline(self.pipe); rp.set_bind_group(0, d.create_bind_group(layout=self.lay, entries=[dict(binding=i, resource=r) for i, r in enumerate(res)])); rp.draw(3); rp.end(); d.queue.submit([enc.finish()])
            s.destroy(); k.destroy(); s, k = s2, k2
            if first // batch % 4 == 3: v.read(v.black)
        return v.read(s)[..., :3] / np.maximum(v.read(k)[..., :3], 1e-6)
    def layered(self, layers, metres, crop, codes, taps=1024):
        """layers: light premultiplied by coverage, nearest first."""
        h, w = layers[0].shape[:2]; t = self.array(layers); a = self.run((w, h), crop, codes, taps, metres, t); t.destroy(); return a
    def from_picture(self, light, depth, crop, codes, radius, taps=1024):
        h, w = depth.shape; lit, dep = background(light, depth, 1.1 * abs(radius(1e5)))
        x, y, cw, ch = crop; m = int(abs(radius(1e5))) + 4; part = np.concatenate([a[max(y - m, 0):y + ch + m, max(x - m, 0):x + cw + m].ravel() for a in (depth, dep)]); r = radius(part)
        A, B = (self.v.upload(np.dstack([a, z]), er.F32) for a, z in ((light, depth), (lit, dep)))
        return self.run((w, h), crop, codes, taps, front=A, back=B, span=(r.min() - .5, r.max() + 14, .5))
