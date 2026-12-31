"""Everything a scene script needs: from k import *. States, rows of the menu, frozen camera, faces, films, what is given back."""
from b import *
def F(k,wait=.5): key(k,.1); time.sleep(wait)
def tint(): return lua("local s=CinemaLenses.tint.sent out(s and string.format('profile %d strength %d split %d',(s.x-1)*2^20+.5-64,(s.y-1)*2^20+.5,(s.z-1)*2^20+.5-100) or 'no profile')")[-1]
def info(): return lua("""local M=CinemaLenses local l=M.last out(string.format('state %d cmp %d photo %s still %s shot %s wide %s DOF %s fov %.1f | lens %s focal %s flares %s halation %s grid %s | pass %s tile %s | err %s',M.strength.scene,M.compared,tostring(M.photo),tostring(M.still~=nil),tostring((M.still and M.still.shot or M.shot)~=nil),tostring(M.view and M.view.isWide),tostring(System.GetCVar('r_DepthOfField')),math.deg(System.GetViewCameraFov()),l.lens,l.focal,l.flareOn,l.halation,tostring(System.GetCVar('wh_ui_photomodeGrid')),tostring(System.GetPostProcessFxParam('VisualArtifacts_Interlacing',0)),tostring(System.GetPostProcessFxParam('FilterArtifacts_GrainTile',0)),tostring(M.lastError)))""")[-1]
def P(n): p=pic(n); print(f'{n:24}',tint(),'|',info(),flush=True); return p
def row_no(k):
    for r in rows():
        if r[6]==k or r[1]==k: return int(r[0])
    raise SystemExit(f'no row {k}: {rows()}')
def turn(k,n=1,d='Right'):
    to_row(row_no(k))
    for _ in range(n): key(d,.05); time.sleep(.2)
def row_at(i,x=840):
    """place of a row of the panel in 1080ths, i from 1, x in the panel's own pixels"""
    wide=max(1,PW/PH/(16/9)); return (1920-(984-x)*.7/wide)*UW/1920,(62+146+(i-1)*54+27)*.7
def clicks(k,n,gap):
    """n clicks on a switch; what it holds after each, and what the movie told the script"""
    i=row_no(k); to(*row_at(i)); time.sleep(.3)
    lua("local P=CinemaLenses.panel CLICKS={} ON0=ON0 or P.OnPanel P.OnPanel=function(s,e,i,ev,v) if v[0]=='step' then CLICKS[#CLICKS+1]=v[1] end return ON0(s,e,i,ev,v) end")
    before=rows()[i-1][4]
    for _ in range(n): xtest.fake_input(sc.D,XX.ButtonPress,1); sc.D.sync(); time.sleep(.03); xtest.fake_input(sc.D,XX.ButtonRelease,1); sc.D.sync(); time.sleep(gap)
    time.sleep(.5); r=rows()[i-1]; print('clicks',r[1],f'{n} clicks every {gap+.03:.2f} s: the row changed',lua("out(#CLICKS)")[-1],'times,',before,'->',r[4],flush=True)
def drag_window(name,dx=120,dy=-40,shots=True):
    tab('windows'); time.sleep(.4); q=g_(); to(q['x']+10,q['y']+8); time.sleep(.2); button(1); glide(q['x']+10+dx,q['y']+8+dy,10,.02); n=hand()
    if shots: P(name+'_held')
    button(0); time.sleep(.4); a=g_(); print('drag',name,'moved',round(a['x']-q['x']),round(a['y']-q['y']),'wanted',dx,dy,n[:30],flush=True)
g_=g
def neutral(w): print(w,tint(),lua("out(string.format('interlacing %s tile %s frag %s round %s sudden %s hands %s panel %s',tostring(System.GetPostProcessFxParam('VisualArtifacts_Interlacing',0)),tostring(System.GetPostProcessFxParam('FilterArtifacts_GrainTile',0)),tostring(System.GetCVar('g_fraglimit')),tostring(System.GetCVar('g_roundlimit')),tostring(System.GetCVar('g_suddendeathtime')),tostring(CinemaLenses.hands.isShown),tostring(CinemaLenses.panel.isOpen)))")[-1],flush=True)
VARS=['wh_pl_NearZ','wh_photomode_CameraBaseSpeed','i_mouse_sensitivity','t_Scale','cl_fov','cl_hfov','cl_fovBlendTime','r_PostProcessParamsBlending','r_DepthOfField','gfx_draw','r_dofMinZ','r_dofMinZScale','r_dofMinZBlendMult','r_ChromaticAberration','e_TimeOfDay']
def held(): return dict(zip(VARS,lua(' '.join(f"out(tostring(System.GetCVar('{n}')))" for n in VARS))),**{'ghost':lua("out(System.GetPostProcessFxParam('ImageGhosting_Amount',-1))")[-1],'interlacing':lua("out(System.GetPostProcessFxParam('VisualArtifacts_Interlacing',-1))")[-1],'tip':lua("out(tostring(CinemaLenses.tip~=nil))")[-1]})
def back(what,before): now=held(); print('BACK',what,{k:(before[k],now[k]) for k in before if before[k]!=now[k] and k!='e_TimeOfDay'} or 'everything as before',flush=True)
def rig(): return lua("local M=CinemaLenses local s=M.still local l=M.last out(string.format('lens %d tstop %d focus %d speed %d lamp %d kept %s wide %s taken %s near %s mouse %s base %s said %s err %s',l.lens,l.tstop,l.focus,M.Rig().cameraSpeed,M.Rig().tipLight,tostring(M.view and M.view.kept),tostring(M.view and M.view.isWide),tostring(s and s.taken),tostring(System.GetCVar('wh_pl_NearZ')),tostring(System.GetCVar('i_mouse_sensitivity')),tostring(System.GetCVar('wh_photomode_CameraBaseSpeed')),M.StrengthText(),tostring(M.lastError)))")[-1]
def lens_to(n):
    tab('lens')
    for _ in range(8):
        if lua("out(CinemaLenses.last.lens)")[-1]==str(n): break
        turn('lens')
    time.sleep(.5); print('lens',rig(),flush=True)
def nums(c): return [float(x) for x in lua(c)[-1].split()]
def eyes():
    """both eyes of the woman of the dialogue as she is shown, the copy when there is one"""
    v=nums("local e for _,q in ipairs(CinemaLenses.PeopleAround()) do local n=q:GetName() if not q:IsHidden() and (n=='DialogTwin_ttro_katerina' or n=='ttro_katerina' and not e) then e=q end end local a,b=e:GetBonePos('LeftEye'),e:GetBonePos('RightEye') out(string.format('%.5f %.5f %.5f %.5f %.5f %.5f',a.x,a.y,a.z,b.x,b.y,b.z))"); return v[:3],v[3:]
def where(): v=nums("local s=CinemaLenses.still out(string.format('%.6f %.6f %.6f %.7f %.7f',s.p.x,s.p.y,s.p.z,s.yaw,s.pitch))"); return v[:3],v[3],v[4]
def aim_still(q,n=12):
    """turns the frozen camera to a place with the mouse"""
    for _ in range(n):
        p,yaw,pitch=where(); d=[a-b for a,b in zip(q,p)]; y=(math.atan2(-d[0],d[1])-yaw+math.pi)%(2*math.pi)-math.pi; z=math.atan2(d[2],math.hypot(d[0],d[1]))-pitch
        if abs(y)<.0015 and abs(z)<.0015: break
        m=max(1e-3,.002*float(lua("out(CinemaLenses.RigFactor())")[-1])); a=max(-500,min(500,-y/m*.5)); b=max(-500,min(500,-z/m*.5)); mouse(a if abs(a)>=1 else (1 if a>0 else -1) if abs(y)>.0015 else 0,b if abs(b)>=1 else (1 if b>0 else -1) if abs(z)>.0015 else 0); time.sleep(.3)
    p,_,_=where(); return round(math.dist(p,q)*100,1),'cm',round(math.degrees(y),2),round(math.degrees(z),2)
def fly(q,stop,shift=False,most=40):
    """holds the real W until the camera is that near or stands; returns centimetres and seconds"""
    t0=time.time(); ev('w',1); shift and ev('Shift_L',1); last,still=9,0
    while time.time()-t0<most:
        time.sleep(.15); a=math.dist(where()[0],q)
        if a<=stop: break
        still=still+1 if abs(last-a)<2e-5 and time.time()-t0>1.5 else 0; last=a
        if still>3: break
    ev('w',0); shift and ev('Shift_L',0); time.sleep(.8); return round(math.dist(where()[0],q)*100,2),round(time.time()-t0,1)
def seen_eye():
    """the visible eye: the bone lies above it, for women 11 mm along the upright of the head"""
    v=nums("local e for _,q in ipairs(CinemaLenses.PeopleAround()) do local n=q:GetName() if not q:IsHidden() and (n=='DialogTwin_ttro_katerina' or n=='ttro_katerina' and not e) then e=q end end local o={} for _,b in ipairs({'LeftEye','RightEye','Head','Neck'}) do local a=e:GetBonePos(b) o[#o+1]=string.format('%.5f %.5f %.5f',a.x,a.y,a.z) end out(table.concat(o,' '))")
    l,r,h,k=v[:3],v[3:6],v[6:9],v[9:]; sub=lambda a,b:[x-y for x,y in zip(a,b)]; dot=lambda a,b:sum(x*y for x,y in zip(a,b)); norm=lambda a:[x/math.sqrt(dot(a,a)) for x in a]; cross=lambda a,b:[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
    a=norm(sub([(x+y)/2 for x,y in zip(l,r)],h)); u=norm(cross(a,sub(l,r))); u=[-x for x in u] if dot(u,sub(h,k))<0 else u; R=math.radians(29); w=[x*math.sin(R)+y*math.cos(R) for x,y in zip(a,u)]; p=where()[0]
    return min(([x-.011*y for x,y in zip(q,w)] for q in (l,r)),key=lambda q:math.dist(q,p))
def aim_px(x,y):
    """turns the frozen camera so that this point of the last picture, 3440 by 1440, comes to the middle"""
    k=720/math.tan(math.radians(float(lua("out(math.deg(System.GetViewCameraFov()))")[-1]))/2); m=.002*float(lua("out(CinemaLenses.RigFactor())")[-1]); a,b=(x-1720)/k,(y-720)/k; mouse(math.atan(a)/m,math.atan(b)/m); time.sleep(.6)

import numpy as np
FACES="""local M=CinemaLenses local p,d,u=System.GetViewCameraPos(),System.GetViewCameraDir(),System.GetViewCameraUpDir() local tan=math.tan(System.GetViewCameraFov()/2)
for _,class in ipairs({'NPC','NPC_Female','Player'}) do for _,e in ipairs(System.GetPhysicalEntitiesInBoxByClass(p,25,class) or {}) do local h=e.human and not e:IsHidden() and e:GetBonePos('Head') if h then
 local x,y,z=h.x-p.x,h.y-p.y,h.z+.03-p.z local a=x*d.x+y*d.y+z*d.z if a>.3 then local s=(x*(d.y*u.z-d.z*u.y)+y*(d.z*u.x-d.x*u.z)+z*(d.x*u.y-d.y*u.x))/(a*tan*M.Aspect()) local v=(x*u.x+y*u.y+z*u.z)/(a*tan)
 if math.abs(s)<1 and math.abs(v)<1 then local lo=e:GetDirectionVector(1) local to=-(lo.x*x+lo.y*y)/math.max(.01,math.sqrt(x*x+y*y)) out(string.format('%s|%.4f|%.4f|%.3f|%.4f|%.2f',e:GetName(),.5+s/2,.5-v/2,a,.12/(a*tan)/2,to)) end end end end end"""
def faces():
    r=[]
    for l in lua(FACES):
        a=l.split('|')
        if len(a)==6: r.append((a[0],*map(float,a[1:])))
    names={i[0] for i in r}
    return sorted([i for i in r if 'DialogTwin_'+i[0] not in names],key=lambda i:i[3])
def detail(p,f):
    """mean step between neighbouring pixels on a face"""
    im=Image.open(p).convert('L'); w,h=im.size; r=f[4]*h; b=(int(f[1]*w-r*.8),int(f[2]*h-r),int(f[1]*w+r*.8),int(f[2]*h+r)); a=np.asarray(im.crop(b)).astype(float)
    return round(float((np.abs(np.diff(a,axis=1)).mean()+np.abs(np.diff(a,axis=0)).mean())/max(1,a.mean())*100),2) if a.size>9 else -1
def film_(out,seconds,act,w=1720,h=720,fps=60):
    """records every picture while act runs"""
    c=f"timeout {seconds+8} gst-launch-1.0 -q pipewiresrc target-object=gamescope always-copy=true do-timestamp=true ! videorate ! video/x-raw,framerate={fps}/1 ! videoconvert ! videoscale ! video/x-raw,format=I420,width={w},height={h},framerate={fps}/1 ! identity eos-after={int(seconds*fps)} ! fdsink fd=1 2>{H}/log/gst.err | ffmpeg -v error -y -f rawvideo -pix_fmt yuv420p -s {w}x{h} -r {fps} -i - -t {seconds} -c:v libx264 -preset ultrafast -crf 14 {H}/raw/{out}.mp4"
    p=subprocess.Popen(c,shell=True); time.sleep(.8); r=act(); p.wait(); return r
def shotview(): return lua("local v=CinemaLenses.view local s=CinemaLenses.shot out(v and string.format('shown %.2f wide %s kept %.2f who %s face %s game %s range %s amount %s fov %.1f lens %s',v.shown or -1,tostring(v.isWide),v.kept or -1,tostring(v.subject and v.subject:GetName()),tostring(v.face and v.face:GetName()),tostring(s and s.metres),tostring(s and s.range),tostring(s and s.amount),math.deg(System.GetViewCameraFov()),tostring(CinemaLenses.playing and CinemaLenses.playing.metres)) or 'no view')")[-1]

def scene(): return int(lua("out(CinemaLenses.strength.scene)")[-1])
def want(s):
    for _ in range(6):
        if scene()==s: return
        key('F4' if s>=2 else 'F2',.08); time.sleep(.35)
    raise SystemExit(f'state {s} not reached')
def talking(): return lua("out(tostring(player.human and player.human:IsInDialog()))")[-1]=='true'
def said(): return lua("out(tostring(CinemaLenses.said or CinemaLenses.message or ''))")[-1]
def cam_(): return [float(i) for i in lua("local p,d=System.GetViewCameraPos(),System.GetViewCameraDir() out(p.x..' '..p.y..' '..p.z..' '..d.x..' '..d.y..' '..d.z)")[-1].split()]
def opened(): return lua("out(tostring(CinemaLenses.panel.isOpen))")[-1]=='true'
def menu_on(): 
    if not opened(): key('m' if photo() else 'F1',.1); time.sleep(1)
def menu_off():
    if opened(): key('m' if photo() else 'F1',.1); time.sleep(.9)
def edges(p):
    im=Image.open(p).convert('L'); w,h=im.size; r=[]
    for b in ((.02,.15,.25,.7),(.75,.15,.98,.7)):
        a=np.asarray(im.crop((int(b[0]*w),int(b[1]*h),int(b[2]*w),int(b[3]*h)))).astype(float); r.append(round(float(np.abs(np.diff(a,axis=1)).mean()),2))
    return r
def apart(a,b):
    a,b=[np.asarray(Image.open(p).convert('RGB').resize((1146,480),Image.BOX)).astype(float) for p in (a,b)]; return round(float(np.abs(a-b).mean()),2)
def leave_talk():
    for _ in range(14):
        if not talking(): return True
        key('Down',.06); time.sleep(.25); key('Down',.06); time.sleep(.25); key('e',.12); time.sleep(1.6)
    return False
def table(): return [r[1:5] for r in rows()]
