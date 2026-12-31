"""sources.py: one number for everything the shader pak and its packing code are made of, so that a release cannot take an old build."""
import hashlib,os
import place
S=f'{place.ROOT}/shaders'
FILES=['gen.py','chains.py','looks.py','presets_src.json','lens_core.hlsli','engine/DepthOfField.cfx','engine/PostEffectsGame.cfx','../toolchain/build.py']
def digest():
    h=hashlib.sha256()
    for f in FILES: h.update(open(f'{S}/{f}','rb').read()+b'\0')
    return h.hexdigest()
if __name__=='__main__': print(digest())
