"""Pictures, the panel, photo mode in and out. OUT is game/out of this checkout."""
import sys,os,time,re,json,subprocess,math,threading; ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); H=ROOT+'/game/out'
import numpy as np
from PIL import Image,ImageDraw
import sc
from sc import lua,key,mouse,photo,shot,ev
O=H+'/sheets'; T=H+'/raw'
def P(n,save=True):
    p=shot(f'{T}/{n}.png')
    if save: pass
    return p
def A(p,w=1720): 
    im=Image.open(p if '/' in p else f'{T}/{p}.png').convert('RGB'); return np.asarray(im.resize((w,w*im.height//im.width),Image.BOX)).astype(float)
def diff(p,q,box=(0,0,1,1),w=1720):
    a,b=A(p,w),A(q,w); h,ww=a.shape[:2]; s=np.s_[int(box[1]*h):int(box[3]*h),int(box[0]*ww):int(box[2]*ww)]; d=np.abs(a[s]-b[s]).max(-1); return round(float(d.mean()),2),round(float(np.percentile(d,99.5)),1),round(float((d>12).mean()*100),2)
LEFT=(0,0,.6,1)
def sheet(names,out,cols=3,w=1000,labels=None):
    ims=[]
    for i,n in enumerate(names):
        im=Image.open(f'{T}/{n}.png').convert('RGB'); im=im.resize((w,w*im.height//im.width),Image.LANCZOS); d=ImageDraw.Draw(im); t=(labels or names)[i]; d.rectangle([0,0,8*len(t)+10,16],fill=(0,0,0)); d.text((4,2),t,fill=(255,220,90)); ims.append(im)
    h=ims[0].height; s=Image.new('RGB',(cols*w,-(-len(ims)//cols)*h))
    for i,im in enumerate(ims): s.paste(im,((i%cols)*w,(i//cols)*h))
    s.save(f'{O}/{out}.jpg',quality=86); return f'{O}/{out}.jpg'
def crop(n,box,out,k=1):
    im=Image.open(f'{T}/{n}.png').convert('RGB'); w,h=im.size; im=im.crop([int(box[0]*w),int(box[1]*h),int(box[2]*w),int(box[3]*h)]); im=im.resize((int(im.width*k),int(im.height*k)),Image.LANCZOS); im.save(f'{T}/{out}.png'); return f'{T}/{out}.png'
def panel(): return lua("""local P=CinemaLenses.panel local r=P.rows[P.row] local s=P.shown[P.row] out(string.format('%s tab %s row %s %s text %s share %s open %s shown %s err %s',P.mode,tostring(P.tabName),tostring(P.row),tostring(r and r.label),tostring(s and s.text),tostring(s and s.share),tostring(P.isOpen),tostring(P.isShown),tostring(CinemaLenses.lastError)))""")[-1]
def rows(): return [l.split('\t') for l in lua("""local P=CinemaLenses.panel for i,r in ipairs(P.rows) do local s=P.shown[i] or {} out(table.concat({i,r.label,r.isPicker and 'pick' or r.options and 'choice'..#r.options or 'slider',tostring(s.text),tostring(s.share),tostring(s.mark),tostring(r.key or r.cvar or r.fx or r.place)},'\\t')) end""")]
def state(): return lua("local M=CinemaLenses out(string.format('photo %s still %s playing %s shot %s film %s cmp %s scene %s play %s busy %s err %s',tostring(M.photo),tostring(M.still~=nil),tostring(M.playing~=nil),tostring(M.shot~=nil),tostring(M.isFilm),tostring(M.compared),tostring(M.strength.scene),tostring(M.game.play),tostring(M.IsGameBusy(os.clock())),tostring(M.lastError)))")[-1]
def allvars():
    """every variable the mod may write, rows of the panel included"""
    r=lua("""local M=CinemaLenses local s={} local function c(n) if n and s[n]==nil then local v=System.GetCVar(n) s[n]=tostring(v) end end
    for n in pairs(M.idle or {}) do if not string.find(n,"^Dof_") and not string.find(n,"^Filter") then c(n) end end
    for _,n in ipairs({'r_dofMinZ','r_dofMinZScale','r_dofMinZBlendMult','r_DepthOfField','r_ChromaticAberration','wh_ui_photomodeVignetteIntensity','r_Contrast','r_Sharpening','wh_r_WhiteBalance','wh_r_ExposureBias','e_TimeOfDay','wh_e_SunLatitudeOffset','wh_e_SunLongitudeOffset','wh_r_FilmGrainScale','r_3PLKeyRotZ','r_3PLFillRotZ','r_3PLRimRotZ','r_DeferredShadingLights','wh_env_RainIntensityOverride','wh_photomode_CameraRoll','wh_photomode_CameraFoV','t_Scale','t_GameScale','gfx_draw','r_MotionBlur','wh_photomode_CameraBaseSpeed','cl_fov','r_3PLKeyMultiplier'}) do c(n) end
    for n,v in pairs(s) do out(n..'='..v) end
    for _,n in ipairs({'Dof_Active','Dof_User_Active','Dof_FocusRange','Dof_BlurAmount','Dof_FocusMin','Dof_FocusMax','Dof_FocusLimit','Dof_FocusDistance','Dof_User_FocusDistance','Dof_User_FocusRange','Dof_User_BlurAmount','Dof_MaxCoC','Dof_CenterWeight','Dof_BlendSpeed','Dof_Tod_FocusRange','Dof_Tod_BlurAmount','FilterArtifacts_GrainTile','FilterArtifacts_Grain','FilterRadialBlurring_ScreenPosX','FilterRadialBlurring_ScreenPosY','FilterRadialBlurring_Radius','FilterKillCamera_Mode','FilterBlurring_Type','FilterSharpening_Type'}) do out(n..'='..string.format('%.6g',System.GetPostProcessFxParam(n,-99))) end"""); 
    if len(r)<20: print(r[:3])
    return dict(l.split('=',1) for l in r if '=' in l)
def changed(a,b): return {k:(a.get(k),b.get(k)) for k in sorted(set(a)|set(b)) if a.get(k)!=b.get(k)}
def into():
    for _ in range(4):
        if photo(): return True
        key('F1',.2); time.sleep(2.5)
    raise SystemExit('photo mode did not open')
def out_():
    for _ in range(6):
        if not photo(): return
        key('Escape',.1); time.sleep(1.3)
    raise SystemExit('photo mode stays')
def tab(name):
    for _ in range(10):
        if lua("out(tostring(CinemaLenses.panel.tabName))")[-1]==name: return
        key('e',.06); time.sleep(.35)
    raise SystemExit('no tab '+name)
def to_row(i):
    n=int(lua("out(#CinemaLenses.panel.rows)")[-1])
    for _ in range(n+2):
        now=int(lua("out(CinemaLenses.panel.row)")[-1])
        if now==i: return
        key('Down' if (i-now)%n<=n//2 else 'Up',.05); time.sleep(.12)
    raise SystemExit(f'row {i} not reached')
