-- flow.lua SCRIPT: the scenes step by step: which keys change what, and where the lens must and must not be
local fx, cv, clock, timer, said, away, dialog = { Dof_User_FocusDistance = 0.5, Dof_User_FocusRange = 1, Dof_User_BlurAmount = 1 }, { t_Scale = 1, r_DepthOfField = 2, cl_fov = 60, cl_hfov = 60, gfx_draw = 1, r_Contrast = 1, e_TimeOfDay = 9.5 }, 0, nil, nil, false, false
local cam = { p = { x = 0, y = 0, z = 1.7 }, d = { x = 0, y = 1, z = 0 }, u = { x = 0, y = 0, z = 1 }, fov = math.rad(30) }
os.clock = function() return clock end
local overlay, hook = {}, nil
ENTITY_FLAG_NO_SAVE, ENTITY_UPDATE_ALWAYS = 32768, 6
System = { GetPostProcessFxParam = function(n) return fx[n] or 0 end, SetPostProcessFxParam = function(n, v) if n == "clr_VisualArtifacts_ColorTint" then assert(v.x and v.y and v.z, n) v = { x = v.x, y = v.y, z = v.z } else assert(type(v) == "number" and v == v, n) end fx[n] = v end, GetCVar = function(n) return cv[n] or 0 end, SetCVar = function(n, v) cv[n] = v if n == "cl_fov" then cv.cl_hfov = v elseif n == "cl_hfov" then cv.cl_fov = v end end, GetViewport = function() return { width = tonumber(os.getenv("WIDTH")) or 3440, height = 1440 } end,
	GetViewCameraPos = function() return cam.p end, GetViewCameraDir = function() return cam.d end, GetViewCameraUpDir = function() return cam.u end, GetViewCameraFov = function() return cam.fov end, SetViewCameraFov = function(f) cam.fov = f end, GetEntitiesInSphere = function() return {} end, GetCurrTime = function() return clock end, LogAlways = print, ExecuteCommand = function() end, DrawText = function() end,
	SpawnEntity = function(e) if e.class == "GeomEntity" or e.class == "Light" then return { id = 6, SetWorldPos = function() placed = placed + 1 end, SetWorldAngles = function() end, SetFlags = function() end } end hook = { id = 5, SetFlags = function() end, SetUpdatePolicy = function() end, Activate = function() end }; return hook end, GetEntity = function() return hook end, RemoveEntity = function(id) if id == 5 then hook = nil end end }
placed = 0
CryAction = { SetViewCameraByAngles = function() placed = placed + 1 end, ResetToNormalCamera = function() cam.fov = math.rad(30) end }
Physics = { RayWorldIntersection = function(_, _, _, _, _, _, out) out[1] = { dist = 6 }; return 1 end }
--- People who look into the camera, metres in front of it. One of them is always there and shows the head and the chest unless a test moves him away.
local function newPerson(p)
	local own = { metres = 1.5, up = 0, aside = 0, tall = 1.6, name = "someone", human = {}, IsHidden = function() return false end }
	for k, v in pairs(p or {}) do own[k] = v end
	function own:GetName() return self.name end
	function own:GetDirectionVector() if self.isAside then return { x = cam.d.y, y = -cam.d.x, z = 0 } end local s = self.isAway and 1 or -1 return { x = s * cam.d.x, y = s * cam.d.y, z = 0 } end
	function own:GetBonePos(bone) return { x = cam.p.x + cam.d.x * self.metres + cam.d.y * self.aside, y = cam.p.y + cam.d.y * self.metres - cam.d.x * self.aside, z = cam.p.z + self.up - (bone == "Head" and 0 or self.tall) } end
	return own
end
local someone, others = newPerson(), {}
System.GetPhysicalEntitiesInBoxByClass = function(_, _, class) return class == "NPC" and someone.metres and { someone, unpack(others) } or {} end
ent_static, ent_sleeping_rigid, ent_rigid, ent_living, ent_independent, ent_terrain, ent_all = 1, 2, 4, 8, 16, 256, 287
Script = { SetTimer = function(_, f) timer = f end }
Game = { SendInfoText = function() end }
ActionMapManager = { LoadFromXML = function() end, EnableActionMap = function() end }
UIAction = { StartAction = function(n, a) if n == "CinemaLensesPad" then return end cam.fov = math.rad(n == "CinemaLensesPlayerView" and cv.cl_fov or tonumber(a[1])) end, RegisterEventSystemListener = function() end, RegisterElementListener = function() end, ShowElement = function() end, HideElement = function(e) if e == "CinemaLensesMessage" then hushed = clock end end, CallFunction = function(e, _, n, ...) if e == "Overlay" then overlay[n] = { ... } elseif e == "CinemaLensesMessage" then said = ... end return "0" end }
player = { id = 1, OnAction = function() end, human = { IsPickpocketing = function() return false end, IsInDialog = function() return dialog end, IsMounted = function() return false end }, actor = { GetHeadPos = function() return away and { x = 5, y = 0, z = 1.7 } or cam.p end }, soul = { IsInCombatMode = function() return false end, IsInCombatDanger = function() return false end } }
Movie = { PauseSequences = function() paused = true end, ResumeSequences = function() paused = false end }
fx.Dof_FocusMinZ, fx.Dof_FocusMinZScale = 0.4, 6
dofile(arg[1])
local M, film = CinemaLenses, nil
M:OnGameplayStarted()
local function frame(n) for _ = 1, n or 1 do clock = clock + 1 / 60; local f = timer; f(); if film and not paused then for k, v in pairs(film) do fx[k] = v end end if hook and cv.t_Scale > 0 then hook:SetFog() end assert(not M.lastError, M.lastError) end end
local function press(name) player.OnAction(player, "cinema_lenses_" .. name, "press", 1) end
local function lens() return (fx.Dof_Active or 0) == 1 and (fx.Dof_BlurAmount or 0) > 4000 end
local function user(active, d, r, a) fx.Dof_User_Active, fx.Dof_User_FocusDistance, fx.Dof_User_FocusRange, fx.Dof_User_BlurAmount = active, d, r, a end
local function no(what) frame(3) assert(not lens(), "lens in " .. what) end
local function yes(what) frame(1) assert(lens(), "no lens in " .. what) end
local function vignette() return math.floor((cv.r_dofMinZ - 4096) / (7 * 45 * 45)) % 41 end
local function blurs(want, what) assert(cv.r_DepthOfField == want, what .. ": r_DepthOfField is " .. tostring(cv.r_DepthOfField)) end
local F2, F4 = function() press("toggle") end, function() press("compare") end
-- playing: no lens and no blur in any state, whatever is pressed. Only the state without any blur touches the game, and not while a menu is open
local function untouched(what) for _, n in ipairs({ "Dof_Active", "Dof_FocusRange", "Dof_BlurAmount", "Dof_FocusMin", "Dof_FocusMax", "Dof_FocusLimit" }) do assert((fx[n] or 0) == 0, what .. ": " .. n) end assert((cv.r_dofMinZ or 0) == 0 and not M.playing and not M.glassSent, what .. ": glass") end
assert(M.strength.scene == 2, "the start is not ultra subtle"); no("play")
for _, step in ipairs({ { F4, 3, "3_2" }, { F4, 4, "4_2" }, { F4, 2, "2_2" }, { F2, 1, "1" }, { F2, 0, "0" }, { F2, 1, "1" }, { F4, 2, "2_2" }, { F4, 3, "3_2" }, { F2, 1, "1" }, { F2, 0, "0" }, { F4, 2, "2_2" }, { F4, 3, "3_2" }, { F4, 4, "4_2" }, { F2, 1, "1" }, { F2, 0, "0" } }) do
	step[1](); assert(M.strength.scene == step[2] and said == "@ui_lens_scene" .. step[3], said .. " in state " .. M.strength.scene); frame(90); untouched("playing in state " .. step[2]); blurs(step[2] == 0 and 0 or 2, "playing in state " .. step[2])
end
for own = 0, 2 do
	M.strength.scene = 2; F2(); frame(2); cv.r_DepthOfField = own; frame(2); blurs(own, "by the game"); F2(); frame(2); blurs(0, "off while playing")
	user(1, 0, 0, 1); frame(1); blurs(own, "a menu"); user(0, 0.5, 1, 1); frame(1); blurs(0, "after the menu")
	local still, time = clock, System.GetCurrTime; System.GetCurrTime = function() return still end; frame(40); blurs(own, "the game stands"); System.GetCurrTime = time; frame(1); blurs(0, "the game goes on")
	fx.Dof_Active, fx.Dof_CenterWeight = 1, 7; frame(1); assert(M.photo); blurs(own == 0 and 2 or own, "photo mode with the lens"); M.last.lens = 0; System.SetCVar("v_profileMovement", 0); frame(2); blurs(own, "photo mode without a lens"); local before = cv.r_DepthOfField; F2(); F4(); frame(1); assert(M.strength.scene == 0 and M.compared == 0 and cv.r_DepthOfField == before, "a key in photo mode")
	fx.Dof_Active, fx.Dof_CenterWeight = 0, 1; frame(1); assert(not M.photo); blurs(0, "after photo mode"); frame(30); blurs(0, "after photo mode")
	press("still"); frame(2); assert(M.still and not M.still.shot); blurs(own, "a picture frozen while playing without a lens"); F2(); assert(M.strength.scene == 0); press("still"); blurs(0, "the first picture after the pause"); frame(1); blurs(0, "after the pause")
	M:OnUnloadStart(); blurs(own, "the end of the level"); M:OnGameplayStarted(); frame(2); assert(M.strength.scene == 0, "the choice does not last"); blurs(0, "the next level"); for k in pairs(M.last) do M.last[k] = M.photoUsual[k] end M.last.window_x, M.last.window_y = 0.001, 0.001
	local shot = M.Shot; M.Shot = function() error("a fault") end; M.Tick(); blurs(own, "a fault"); M.Shot = shot; M.lastError = nil; frame(1); blurs(0, "after a fault")
	F2(); frame(1); blurs(own, "by the game again"); cv.r_DepthOfField = 2
end
fx.Dof_CenterWeight = 0; for _, n in ipairs({ "Dof_Active", "Dof_FocusRange", "Dof_BlurAmount", "Dof_FocusDistance", "Dof_FocusMin", "Dof_FocusMax", "Dof_FocusLimit" }) do fx[n] = 0 end frame(2); F4(); assert(M.strength.scene == 2)
-- a cutscene: the lens from the first picture, the strengths, the blur of the game and none
away = true; user(1, 2, 3, 0.6); yes("the first picture of a cutscene"); local full, dark = M.ShotBlur(M.scene, M.shot, M.shot.focus), vignette(); assert(dark > 4 and math.abs(M.playing.blur / full - M.sceneShare[2]) < 1e-6, "not ultra subtle"); frame(60); assert(vignette() == dark, "the corners fade in")
user(1, 12, 100, 0.5); yes("a deep shot"); user(0, 4, 10, 0.5); yes("a shot without blur"); assert(math.abs(M.playing.metres - 1.41) < 0.03, M.playing.metres)
user(1, 2, 3, 0.6); frame(1); F4(); yes("subtle"); assert(math.abs(M.playing.blur / full - 0.4) < 1e-6 and vignette() == dark, "subtle"); F4(); yes("full"); assert(math.abs(M.playing.blur / full - 1) < 1e-6 and vignette() > dark, "full"); F4(); yes("ultra subtle again")
F2(); no("the blur of the game"); blurs(2, "the blur of the game"); assert(fx.Dof_User_Active == 1 and fx.Dof_User_BlurAmount == 0.6 and cv.r_dofMinZ == 0); F2(); frame(1); blurs(0, "off in a cutscene"); no("off"); user(1, 9, 9, 0.9); frame(1); blurs(0, "a cut while off"); F4(); yes("F4 after off"); blurs(2, "F4 after off")
F2(); F2(); frame(1); user(0, 0.5, 1, 1); away = false; no("play after the cutscene"); blurs(0, "playing after a cutscene while off"); dialog, away = true, true; user(1, 2, 3, 0.6); frame(1); blurs(0, "a dialogue while off"); F4(); yes("a dialogue"); dialog, away = false, false; user(0, 0.5, 1, 1); frame(1); untouched("after the dialogue")
-- the message about wide shots, once something can tell them
local isWide = M.IsWide; M.IsWide = function(shot) return shot ~= nil and shot.fov > 20 end; F4(); assert(said == "@ui_lens_scene3_2", "no shot, no wide one: " .. said); away = true; user(1, 2, 3, 0.6); frame(1); F4(); assert(said == "@ui_lens_scene4_2_wide", said); F2(); assert(said == "@ui_lens_scene1_wide", said); F2(); assert(said == "@ui_lens_scene0", said); press("still"); frame(1); F4(); assert(said == "@ui_lens_scene2_2_wide", said); press("still"); M.IsWide = isWide; frame(1)
user(0, 0.5, 1, 1); away = false; no("play")
user(1, 1, 0.1, 1); away = true; no("picking a lock"); user(1, 3, 6, 1); yes("a cutscene"); user(1, 0, 15, 1); yes("a shot focused at 0"); assert(M.shot.amount == 1 and not M.shot.metres); user(0, 0.5, 1, 1); no("after it"); user(1, 0, 0, 1); no("the menu"); user(0, 0.5, 1, 1); no("a camera elsewhere"); away = false
-- a frozen cutscene: its look is its own
away = true; user(1, 3, 8, 0.6); yes("a cutscene"); local running = M.playing.blur; press("still"); frame(2); assert(M.last == M.scene and lens())
local wide = math.abs(M.FrozenBlur(M.last, M.still.fov) / running - 1); assert(wide < 1e-6, "the frozen blur differs " .. wide)
press("still_menu"); M.TakeStillRow(2, 4); assert(M.scene.lens == 4 and M.still.photo.last.lens == 2)
press("still"); frame(2); assert(M.last.lens == 2 and M.scene.lens == 4 and lens()); F4(); assert(said == "@ui_lens_scene3_4", said); F4(); F4()
user(0, 0.5, 1, 1); away = false; no("play"); press("still"); frame(2); assert(M.last ~= M.scene and M.last.lens == 2); press("still"); frame(2)
-- a cutscene of the editor: its camera writes after the timers
film = { Dof_Active = 1, Dof_FocusDistance = 9, Dof_FocusRange = 3, Dof_BlurAmount = 0.45, Dof_FocusMinZ = 0.3, Dof_FocusMinZScale = 0.5 }; frame(4); assert(lens() and M.shot.metres == 9); film.Dof_FocusDistance = 3; frame(1); assert(math.abs(M.playing.metres - 3) < 1e-6, "the focus comes late")
film.Dof_Active = 0; frame(1); assert(lens() and not M.shot.metres); press("still"); frame(5); assert(lens()); press("still"); assert(lens() and cv.t_Scale == 1, "the lens is missing in the first picture after the pause"); timer(); assert(lens(), "the lens is missing before the first step of the cutscene"); frame(2); assert(lens() and cv.t_Scale == 1)
film = nil; fx.Dof_Active = 0; frame(20); assert(not lens() and fx.Dof_Active == 0 and (cv.r_dofMinZ or 0) < 4096); frame(80); assert(not hook)
-- the last pictures of a cutscene, with a key in between
for _, k in ipairs({ "toggle", "compare", "still" }) do
	film = { Dof_Active = 1, Dof_FocusDistance = 9, Dof_FocusRange = 40, Dof_BlurAmount = 0.45, Dof_FocusMinZ = 0, Dof_FocusMinZScale = 0 }; frame(5); film = nil; fx.Dof_Active = 0; press(k); frame(3); if k == "still" then press(k) end frame(120)
	assert(fx.Dof_Active == 0 and not M.playing and not hook, "blur left after " .. k); M.strength.scene, M.compared = 2, 0; frame(2)
end
assert(math.abs(fx.Dof_FocusMinZ - 0.4) < 2e-3 or fx.Dof_FocusMinZ < 2e-3)
assert(M.Aspect() < 2 or M.ShotBlur(M.scene, { fov = 30 }, 1) < 0.45 * M.ShotBlur(M.scene, { fov = 30, metres = 1, range = 2, amount = 1 }, 1), "a sharp shot of a dialogue is not gentle")
-- the paused picture equals the running one at every strength, switches at once and comes back without a jump
local build, built = nil, nil
for i = 1, 60 do local name, value = debug.getupvalue(M.Play, i); if name == "Lens" then build = value.build; value.build = function(id, m, blur, f, a) built = { id = id, blur = blur, metres = f.metres, stop = f.stop, vignette = m.vignette, chroma = m.chroma, distortion = m.distortion, flares = m.flareGain, halation = m.flare and m.flare.halation, squeeze = m.squeeze, swirl = m.swirl, game = f.game, scene = f.scene }; return build(id, m, blur, f, a) end end end
assert(build, "no build to watch")
local function same(a, b, what) assert(a.game and b.game, what .. ": not the glass of the running scene") for k, v in pairs(a) do assert(k == "scene" or type(v) ~= "number" or math.abs(v - (b[k] or -1)) < 1e-6, what .. ": " .. k .. " " .. tostring(v) .. " and " .. tostring(b[k])) end end
for k in pairs(M.scene) do if M.sceneUsual[k] ~= nil then M.scene[k] = M.sceneUsual[k] end end
M.strength.scene, M.compared = 2, 0
local OWN = { r_DepthOfField = 2 }
for _, shot in ipairs({ { 1, 3, 8, 0.6 }, { 1, 12, 100, 0.5 }, { 0, 4, 10, 0.5 }, { 1, 0, 15, 1 } }) do
	for strength = 2, 4 do
		local what = "state " .. strength .. " focus " .. shot[2]
		away = true; M.strength.scene = strength; user(unpack(shot)); frame(90); local before = built
		press("still"); frame(3); same(before, built, "F3 in " .. what)
		F4(); frame(1); F4(); frame(1); F4(); frame(2); assert(M.strength.scene == strength); same(before, built, "F4 round in " .. what)
		F2(); frame(1); assert(M.strength.scene == 1 and not (fx.Dof_BlurAmount > 4000) and fx.Dof_User_Active == shot[1] and cv.r_DepthOfField == 2, "not the picture of the game in " .. what); F2(); frame(1); blurs(0, "off in " .. what)
		for _ = 2, strength do F4() end frame(1); assert(M.strength.scene == strength); blurs(2, "the lens again"); same(before, built, "F2 and back in " .. what)
		press("still"); assert(lens(), "the lens is missing in the first picture after the pause"); same(before, built, "first picture after the pause"); frame(3); same(before, built, "second F3")
	end
	-- the states without the lens, running, paused and after the pause
	for strength = 0, 1 do
		M.strength.scene = strength; frame(2); local function game(what) assert(not lens() and fx.Dof_User_Active == shot[1] and fx.Dof_User_FocusDistance == shot[2] and (cv.r_dofMinZ or 0) < 4096, what); blurs(strength == 0 and 0 or 2, what) end
		game("running"); press("still"); game("the first paused picture"); frame(3); game("paused"); press("still"); game("the first picture after the pause"); frame(3); game("running again")
	end
end
M.strength.scene = 4; user(1, 3, 8, 0.6); frame(3); local full = built; press("still"); frame(1); F2(); frame(1); assert(fx.Dof_User_Active == 1 and fx.Dof_User_BlurAmount == 0.6 and fx.Dof_User_FocusDistance == 3 and not (fx.Dof_BlurAmount > 4000), "1 is not the picture of the game")
F4(); frame(1); assert(math.abs(built.blur / full.blur - M.sceneShare[2]) < 1e-6 and built.vignette == 40, "ultra subtle in the pause")
F4(); frame(1); assert(math.abs(built.blur / full.blur - 0.4) < 1e-6 and built.vignette == 40, "subtle in the pause")
F4(); frame(1); same(full, built, "full in the pause")
-- the menu and the keys agree, a changed row of the lens brings the lens back, R and T return to ultra subtle
do
	local shown = {}; press("still_menu"); frame(2); local show = M.still.menu.Show; M.still.menu.Show = function(i) shown[i] = true; return show(i) end
	F2(); assert(next(shown), "the open menu does not hear of the key"); local row = next(shown); for value = 0, 4 do M.TakeStillRow(row, value); frame(1); assert(M.strength.scene == value); blurs(value == 0 and 0 or 2, "the row at " .. value); assert(lens() == (value >= 2), "the row at " .. value) end
	for value = 0, 1 do M.TakeStillRow(row, value); frame(1); M.TakeStillRow(6, 5); frame(1); assert(M.strength.scene == 2 and lens(), "a row of the lens stays dead"); M.TakeStillRow(6, 3) end
	for value = 0, 4 do M.TakeStillRow(row, value); M.ResetStill({ scene = true }); frame(1); assert(M.strength.scene == 2 and lens()); M.TakeStillRow(row, value); M.ResetStill(); frame(1); assert(M.strength.scene == 2 and lens()) end
	M.TakeStillRow(row, 4); frame(2); same(full, built, "the row at full"); M.still.menu.Show = show; press("still_menu"); frame(2)
end
M.last.focus = 1; frame(120); assert(not built.game and built.scene, "a place of the picture needs the glass for photos"); M.last.focus = M.sceneUsual.focus; frame(120)
-- rows that only the glass for photos draws keep things in front as sharp as the scene has them
for _, row in ipairs({ "distortion", "chroma", "flareOn", "halation" }) do M.last[row] = 1; frame(2); assert(not built.game and built.scene, row .. " is not drawn"); M.last[row] = 0; frame(2); assert(built.game, row .. " leaves the glass changed") end
-- the camera comes close to something at 0.5 m: the background keeps the size of its blur within what a running shot would have
player.OnAction(player, "cinema_lenses_still_forward", "press", 1); frame(5); player.OnAction(player, "cinema_lenses_still_forward", "release", 0); assert(placed > 0, "the camera does not fly")
local ray = Physics.RayWorldIntersection; for _, d in ipairs({ 0.5, 1, 6, 40, 200 }) do Physics.RayWorldIntersection = function(_, _, _, _, _, _, out) out[1] = { dist = d }; return 1 end; frame(20); assert(built.blur <= full.blur * 1.0001, "the blur grows with the camera at " .. d); print(string.format("camera flown, middle at %5.1f m: blur of the background %.4f of the height, in the shot %.4f", d, built.blur / 2 / (d + 0.5), full.blur / 2 / 3)) end; Physics.RayWorldIntersection = ray
press("still"); frame(3); same(full, built, "after the flight")
-- F4 changes only the blur: the glass, the camera and the variable of the depth of field stay in every picture, also in those between
local Lens = nil
for i = 1, 60 do local name, value = debug.getupvalue(M.Play, i); if name == "Lens" then Lens = value end end
local CODES = { "Dof_BlurAmount", "Dof_FocusMin", "Dof_FocusMax", "Dof_FocusLimit" }
local GLASS = { "r_dofMinZ", "r_dofMinZScale", "r_dofMinZBlendMult" }
local own = { r_dofMinZ = 0, r_dofMinZScale = 3, r_dofMinZBlendMult = 7, r_DepthOfField = 2, r_ChromaticAberration = 4, wh_ui_photomodeVignetteIntensity = 0.3 }
local owned = { Dof_FocusDistance = 11, Dof_FocusRange = 0, Dof_BlurAmount = 0.33, Dof_FocusMin = 0.4, Dof_FocusMax = 0.5, Dof_FocusLimit = 0.6, Dof_BlendSpeed = 1, Dof_MaxCoC = 0.7 }
cv.cl_fov = 30
local writes, setCVar = {}, System.SetCVar
System.SetCVar = function(n, v) if cv[n] ~= v then writes[n] = (writes[n] or 0) + 1 end return setCVar(n, v) end
local function blurStep() return math.floor(fx.Dof_FocusLimit * 2048 / (Lens.controls.swirl.levels * Lens.controls.edge.levels * 5)) end
local function hasCodes() return fx.Dof_FocusRange == -1 and fx.Dof_BlurAmount > 4096 end
local function glass() return { cv.r_dofMinZ, cv.r_dofMinZScale, cv.r_dofMinZBlendMult } end
local function sent(g, what) for i, name in ipairs(GLASS) do assert(cv[name] == g[i], what .. ": " .. name .. " " .. tostring(cv[name]) .. " and " .. tostring(g[i])) end end
local function isLens(what) assert(M.compared == 0 and fx.Dof_Active == 1 and hasCodes() and blurStep() > 0, "not the lens: " .. what) end
--- the first step of a comparison in a frozen picture with flares or halation: the lens without them
local function hasGlow() return M.HasGlow(M.StillLook()) end
local function isAlone(what) assert(M.compared == 3 and said == "@ui_lens_compare3" and fx.Dof_Active == 1 and hasCodes() and blurStep() > 0 and built.flares == 0 and built.halation == 0, "not the lens alone: " .. what) end
local function isSharp(what) assert(M.compared > 0 and fx.Dof_Active == 1 and hasCodes() and blurStep() == 0, "not without blur: " .. what) end
local function isGame(what, d, r, a)
	assert(M.compared == 1 and fx.Dof_Active == 0 and fx.Dof_User_Active == 1, "not the blur of the game: " .. what)
	for name, value in pairs(owned) do assert(fx[name] == value, what .. ": " .. name .. " is " .. tostring(fx[name])) end
	if d then assert(fx.Dof_User_FocusDistance == d and fx.Dof_User_FocusRange == r and fx.Dof_User_BlurAmount == a, what .. ": not the blur of this shot") else assert(fx.Dof_User_BlurAmount == 0.8, what) end
end
local function clean(what)
	for name, value in pairs(own) do assert(cv[name] == value, what .. ": " .. name .. " stays " .. tostring(cv[name])) end
	for name, value in pairs(owned) do assert(fx[name] == value or name == "Dof_BlendSpeed" and fx[name] == 1000, what .. ": " .. name .. " stays " .. tostring(fx[name])) end
	assert(not M.playing and not M.thinned and not M.isBlurNeeded and not M.isSharp and not M.glassSent and not M.flaresSent and not M.blurBefore and (fx.Dof_Active or 0) == 0, what .. ": something is still on")
end
local function each(n, check, ...) for _ = 1, n do frame(1) check(...) end end
local function start(strength)
	film, dialog, away = nil, false, false; user(0, 0.5, 1, 1); M.compared, M.strength.scene = 0, 1; frame(120)
	for name, value in pairs(own) do cv[name] = value end
	for name, value in pairs(owned) do fx[name] = value end
	fx.Dof_Active, M.strength.scene = 0, strength; frame(1)
end
-- the message goes by itself, also in a frozen picture and before a photo
do if M.still then press("still") end; for _, isStill in ipairs({ false, true }) do if isStill then press("still") end hushed = nil; F4(); local at = clock; frame(149); assert(not hushed); frame(3); assert(hushed and hushed - at < 2.6, "the message stays") if isStill then press("still") end end; F4(); hushed = nil; M:OnUnloadStart(); assert(hushed); M:OnGameplayStarted(); frame(2) end
if M.still then press("still") end
start(2); frame(5); clean("nothing on")

-- every way out of the scenes and of the state without any blur leaves nothing behind
for strength = 0, 4 do for _, way in ipairs({ "end", "unload", "F2" }) do
	start(strength); dialog, away = true, true; user(1, 2, 3, 0.6); frame(5); assert(cv.r_DepthOfField == (strength == 0 and 0 or 2) and hasCodes() == (strength >= 2), "state " .. strength)
	if way == "F2" then if strength ~= 1 then F2() end frame(1); clean("F2 in a dialogue"); assert(fx.Dof_User_Active == 1 and fx.Dof_User_FocusDistance == 2) end
	if way == "unload" then M:OnUnloadStart(); clean("unloaded in state " .. strength); M:OnGameplayStarted() end
	dialog, away = false, false; user(0, 0.5, 1, 1); if way == "end" then frame(1); if strength == 0 then blurs(0, "off after a dialogue"); F2(); frame(1) end end
	if way ~= "unload" then clean("the scene ended in state " .. strength .. " by " .. way) else M.strength.scene = 1; frame(2); clean("the next level") end
end end
-- cuts and keys in the same picture; between the strengths of the lens nothing else moves
start(2); dialog, away = true, true; user(1, 2, 3, 0.6); frame(5); writes = {}
for round = 1, 9 do F4(); user(round % 3 == 0 and 0 or 1, round, 2 * round, 0.5); each(2, function() isLens("F4 and a cut") end) assert((writes.r_DepthOfField or 0) == 0 and not writes.r_dofMinZScale, "a variable moved") end
-- a cutscene of the editor, whose camera writes in every picture and has a near blur that would change the code of the glass
for _, near in ipairs({ 0.3, 0.8 }) do
	local function shot(active, d, r, a) film = { Dof_Active = active, Dof_FocusDistance = d, Dof_FocusRange = r, Dof_BlurAmount = a, Dof_FocusMinZ = near, Dof_FocusMinZScale = 0.5 } end
	local function isFilm(what, d, r, a) assert(fx.Dof_Active == 1 and fx.Dof_FocusDistance == d and fx.Dof_FocusRange == r and fx.Dof_BlurAmount == a and cv.r_dofMinZ == 0, "not the blur of the cutscene: " .. what) end
	start(2); shot(1, 9, 40, 0.45); frame(6); isLens("a cutscene"); F4(); each(3, isLens, "F4 in a cutscene"); F4(); each(3, isLens, "F4 twice in a cutscene")
	F2(); each(4, function() isFilm("F2", 9, 40, 0.45); blurs(2, "F2 in a cutscene") end); shot(1, 3, 6, 0.6); each(3, isFilm, "a cut", 3, 6, 0.6)
	F2(); each(4, function() isFilm("off", 3, 6, 0.6); blurs(0, "off in a cutscene") end); shot(1, 4, 7, 0.5); each(3, blurs, 0, "a cut while off")
	press("still"); each(3, blurs, 0, "off in a paused cutscene"); press("still"); blurs(0, "the first picture after the pause"); each(3, blurs, 0, "off after the pause")
	F4(); shot(0, 0, 0, 0); each(3, function() isLens("F4 and a cut"); blurs(2, "F4 after off") end); F2(); F2(); frame(3)
	film = nil; fx.Dof_Active = 0; frame(120); blurs(0, "playing after a cutscene while off"); F2(); frame(1); for name, value in pairs(own) do assert(cv[name] == value, "after the cutscene " .. name) end assert(fx.Dof_Active == 0 and not M.playing)
end

-- the comparison, only in a picture frozen while playing: with the glass for photos, which comes back one picture after the blur of the lens
local function paused(what)
	frame(150); isLens(what); local g, view, before = glass(), cam.fov, built
	local function plainOf() return Lens.build(built.id, M.Modifiers(M.StillLook()), 0.01, { stop = built.stop, game = built.game }, 3440 / 1440).screen end
	local plainBefore = not built.game and { plainOf(), own.r_dofMinZScale, own.r_dofMinZBlendMult } or g
	local shownFlares, shownHalation = built.flares, built.halation; local isGlowing = hasGlow()
	if isGlowing then press("compare"); frame(2); isAlone(what); assert(not (shownFlares == 0 and shownHalation == 0), what .. ": nothing was taken away") end
	local bare, isPhoto = glass(), not built.game; local plain = plainOf()
	assert(not isPhoto or g[1] > 1e20 and g[2] ~= own.r_dofMinZScale, what .. ": no numbers for photos")
	local plainGlass = isPhoto and { plain, own.r_dofMinZScale, own.r_dofMinZBlendMult } or bare
	local function same() assert(cam.fov == view and cv.r_DepthOfField == 2 and cv.wh_ui_photomodeVignetteIntensity == 0, what .. ": the camera or the vignette of the game moves") end
	local function noGlow() assert(built.flares == 0 and built.halation == 0, what .. ": flares or halation in the comparison") end
	for _, pause in ipairs({ 30, 1 }) do
		if M.compared == 0 and isGlowing then press("compare"); frame(2) end
		press("compare"); sent(bare, what); each(math.max(2, pause), function() isGame(what); sent(plainGlass, what .. ", blur of the game"); same(); if isGlowing then noGlow() end end)
		press("compare"); sent(plainGlass, what); frame(1); isSharp(what); sent(plainGlass, what .. ", first picture without blur"); same(); each(pause, function() isSharp(what); sent(bare, what .. ", no blur"); same(); if isGlowing then noGlow() end end)
		press("compare"); each(math.max(2, pause), function() isLens(what); sent(g, what .. ", the lens again"); same() end); assert(built.flares == shownFlares and built.halation == shownHalation, what .. ": flares or halation do not come back")
	end
	press("compare"); frame(2); if isGlowing then press("compare"); frame(2) end press("compare"); press("compare"); frame(1); isLens(what); sent(plainBefore, what .. ", from the blur of the game to the lens"); frame(1); sent(g, what); same()
	for leave, act in pairs({ reset = function() M.ResetStill({ tstop = true }) end, row = function() M.TakeStillRow(6, M.last.tstop) end }) do
		if isGlowing then
			if not M.still.menu then press("still_menu"); frame(2) end
			for presses = 1, 3 do for _ = 1, presses do press("compare") end frame(2); act(); frame(3); isLens(what .. " after " .. leave); assert(built.flares == shownFlares and built.halation == shownHalation and before.id == built.id, what .. ": no flares or halation after " .. leave) end
			press("still_menu"); frame(2)
		end
	end
	local state = M.strength.scene; press("toggle"); assert(M.strength.scene == state and M.compared == 0, "F2 without a scene"); return g
end
start(2); press("still"); frame(3); assert(not M.HasGlow(M.StillLook()), "flares or halation in a pause without a wish for them"); paused("a pause while playing")
for _, row in ipairs({ "flareOn", "halation" }) do M.last[row] = row == "halation" and 100 or 1; frame(2); assert(hasGlow(), row); paused("a pause while playing with " .. row); M.last[row] = 0; frame(2) end
M.last.flareOn = 1; for presses = 1, 3 do press("compare"); frame(2) end press("still"); frame(3); clean("F3 while comparing"); M.last.flareOn = 0
-- a window lights the picture, so it stays in all three
press("still"); frame(3); M.canDrawWindows, M.windows[1].on, M.windows[1].exposure, M.allWindows = true, 1, 1, 1; frame(2); local tile = fx.FilterArtifacts_GrainTile; assert(tile ~= 0 and tile ~= 1, "no window " .. tile); for _ = 1, 4 do press("compare"); each(3, function() assert(fx.FilterArtifacts_GrainTile == tile, "F4 takes the windows away") end) end; M.windows[1].on, M.allWindows = 0, 1; press("still"); frame(3); assert(M.compared == 0)
-- without a lens there is no glass, and the third picture is still sharp
M.last.lens = 0; press("still"); frame(3); press("compare"); frame(2); assert(cv.r_dofMinZ == 0 and fx.Dof_User_Active == 1); press("compare"); frame(2); assert(cv.r_dofMinZ == 0 and cv.r_DepthOfField == 0); press("still"); blurs(2, "F3 in the sharp picture"); frame(2); clean("no lens"); M.last.lens = 2
start(3); M.scene.lens = 0; dialog, away = true, true; user(1, 2, 3, 0.6); frame(3); assert(not lens()); F4(); assert(said == "@ui_lens_scene4_0", said); F2(); F2(); frame(1); blurs(0, "off without a lens"); F2(); M.scene.lens = 2
-- rows that only the glass for photos draws keep the paused shot with that glass, and the plain one comes back
start(2); dialog, away = true, true; user(1, 2, 3, 0.6); frame(5); local running = glass(); press("still"); frame(3); sent(running, "F3")
for _, row in ipairs({ "chroma", "distortion", "flareOn", "halation" }) do M.last[row] = 100; frame(2); isLens(row); assert(not built.game); M.last[row] = 0; frame(2); sent(running, row .. " back") end
press("still"); frame(3); isLens("after the pause"); sent(running, "after the pause")

-- grass is made ready for the view while the time stands, and the variable comes back however the pause ends
do
	local PLANTS = "e_MergedMeshesForceUpdate"
	for _, before in ipairs({ 0, 1 }) do
		local ways = { F3 = function() press("still") end, load = function() M:OnUnloadStart(); M:OnGameplayStarted() end, fault = function() local hold = M.HoldStill; M.HoldStill = function() error("a fault") end; M.Tick(); M.HoldStill = hold; assert(M.lastError:find("a fault")); M.lastError = nil end, start = nil }
		for way, act in pairs(ways) do
			start(2); cv[PLANTS] = before; dialog, away = true, true; user(1, 2, 3, 0.6); frame(5); assert(cv[PLANTS] == before, "plants before the pause")
			press("still"); assert(cv[PLANTS] == 1, "no plants from the first picture"); frame(5); press("still_menu"); frame(2); M.ResetStill(); frame(2); press("still_menu"); frame(2); assert(cv[PLANTS] == 1, "no plants after a reset")
			act(); assert(not M.still and cv[PLANTS] == before and cv.t_Scale == 1, "plants after " .. way .. ": " .. tostring(cv[PLANTS])); frame(3); assert(cv[PLANTS] == before)
		end
		start(2); cv[PLANTS] = before; local enter = M.Enter; M.Enter = function() error("a fault") end; local ok = pcall(M.SwitchStill); M.Enter = enter; assert(not ok and not M.still and cv[PLANTS] == before, "plants after a pause that did not begin"); M.lastError = nil; frame(3)
		for _ = 1, 3 do press("still"); frame(2); assert(cv[PLANTS] == 1); press("still"); frame(2); assert(cv[PLANTS] == before) end
	end
	cv[PLANTS] = nil
end

-- wide shots: no blur of any kind as soon as about three quarters of a body are in the picture, whatever is chosen for the scenes
do
	local function metres(height) return height / 2 / math.tan(cam.fov / 2) end
	local function at(height) someone.metres, someone.up = metres(height), math.min(0.38 * height, 1.3) end
	local function isOff(what) assert(M.IsWide(M.shot or M.still.shot), what .. ": not taken as wide"); if cv.r_dofMinZ > 4096 then assert(fx.Dof_Active == 1 and hasCodes() and blurStep() == 0, what .. ": the lens blurs") else assert(fx.Dof_Active == 1 and fx.Dof_BlurAmount == 0 and not hasCodes(), what .. ": the game blurs") end end
	local function isOn(what, a) assert(not M.IsWide(M.shot or M.still.shot), what .. ": taken as wide"); if cv.r_dofMinZ > 4096 then assert(hasCodes() and blurStep() > 0, what .. ": the lens does not blur") else assert((fx.Dof_Active == 1 and fx.Dof_BlurAmount or fx.Dof_User_BlurAmount) == a, what .. ": the game does not blur") end end
	local function cut() cam.d = { x = cam.d.y, y = -cam.d.x, z = 0 } end
	local before = { p = cam.p, d = cam.d, fov = cam.fov }
	for _, isFilm in ipairs({ false, true }) do for _, strength in ipairs({ 1, 2, 3, 4 }) do
		local what = (isFilm and "a cutscene" or "a dialogue") .. " in state " .. strength
		local function shot(d, r, a) if isFilm then film = { Dof_Active = a and 1 or 0, Dof_FocusDistance = d, Dof_FocusRange = r, Dof_BlurAmount = a or 0, Dof_FocusMinZ = 0.3, Dof_FocusMinZScale = 0.5 } else user(a and 1 or 0, d, r, a or 0.6) end end
		start(strength); dialog, away = not isFilm, true; at(0.8); shot(2, 3, 0.6); frame(6); isOn(what, 0.6); local glassOf = cv.r_dofMinZ
		for _, c in ipairs({ { 1.7, 2, 3, 0.6, true }, { 0.8, 1, 2, 0.7 }, { 3, 0, 9, 0.5, true }, { 1.2, 4, 9, 0.5 }, { 12, 9, 40, 0.4, true }, { 0.5, 1, 1, 1 } }) do
			cut(); at(c[1]); shot(c[2], c[3], c[4]); frame(1); (c[5] and isOff or isOn)(what .. ", first picture of " .. c[1] .. " m", c[4]); assert(cv.r_dofMinZ == glassOf, what .. ": the glass changes")
			frame(20); (c[5] and isOff or isOn)(what .. ", " .. c[1] .. " m", c[4])
		end
		-- a slow move: one even fade each way and none for a camera that sways
		local function faded(from, to) local last, most, turns, way = nil, 0, 0, nil for i = 0, 240 do at(from + (to - from) * i / 240); frame(1); local k = M.view.kept; if last and k ~= last then most = math.max(most, math.abs(k - last)); if way ~= (k > last) then turns, way = turns + 1, k > last end end last = k end return most, turns, last end
		cut(); at(1); shot(2, 3, 0.6); frame(2); local most, turns, last = faded(1, 2.2); assert(most < 0.05 and turns == 1 and last == 0, what .. ": the fade to sharp jumps " .. most .. " " .. turns); isOff(what .. " after a move")
		most, turns, last = faded(2.2, 1); assert(most < 0.05 and turns == 1 and last == 1, what .. ": the fade back jumps " .. most .. " " .. turns); isOn(what .. " after a move back", 0.6)
		at(1.6); frame(60); for i = 1, 200 do at(1.5 + 0.06 * math.sin(i / 5)); frame(1); assert(M.view.kept == 0, what .. ": the blur flickers") end
		-- the pause shows the same picture, zooming in brings the blur back and the scene goes on as before
		press("still"); isOff(what .. ", F3"); frame(30); isOff(what .. ", F3 later"); assert(cv.r_dofMinZ == glassOf, what .. ": the glass changes with F3")
		press("still_menu"); M.still.camera.zoom = 60; frame(60); assert(not M.IsWide(M.still.shot) and M.view.kept == 1, what .. ": zooming in leaves it sharp"); M.still.camera.zoom = 0; frame(60); isOff(what .. ", zoomed out"); press("still_menu"); frame(2)
		press("still"); frame(4); isOff(what .. " after F3"); assert(cv.r_dofMinZ == glassOf)
		cut(); at(0.8); frame(2); press("still"); frame(3); isOn(what .. ", F3 close", 0.6); press("still"); frame(4); isOn(what .. " after F3 close", 0.6)
		-- nobody there: a landscape is sharp, a thing close to the camera is not
		local ray = Physics.RayWorldIntersection
		for _, c in ipairs({ { 60, true }, { 1.5 } }) do cut(); someone.metres = nil; Physics.RayWorldIntersection = function(_, _, _, _, _, _, out) out[1] = { dist = c[1] }; return 1 end; frame(1); (c[2] and isOff or isOn)(what .. " without people", 0.6) end
		Physics.RayWorldIntersection = ray
		-- sitting: the whole person needs less room, and somebody further away or a hidden one does not decide
		cut(); at(1.25); someone.tall = 1.05; frame(1); isOff(what .. ", sitting"); cut(); someone.tall = 1.6; frame(1); isOn(what .. ", standing at the same distance", 0.6)
		-- who decides: not a passer-by behind a close face, not a back in front of the one who talks, not the unseen original of somebody in a dialogue
		cut(); at(0.8); others = { newPerson({ metres = 12, aside = 1, name = "passer-by" }) }; frame(1); isOn(what .. ", a passer-by behind", 0.6)
		cut(); someone.isAway, someone.aside = true, 0.6; others = { newPerson({ metres = metres(2), up = 0.7, name = "talks" }) }; frame(1); isOff(what .. ", over a shoulder"); someone.isAway, someone.aside = false, 0
		cut(); at(2.2); others = { newPerson({ metres = 1.5, name = "DialogTwin_someone" }) }; frame(1); isOn(what .. ", a copy", 0.6); others = {}
		cut(); at(1.1); others = { newPerson({ metres = metres(1.1), up = 0.42, aside = 0.377 * M.Aspect(), isAside = true, name = "DialogTwin_someone" }), newPerson({ metres = metres(2), up = 0.7, name = "stands around" }) }; frame(1); isOn(what .. ", two who talk and one behind who looks here", 0.6); others = {}
		-- copies that come to their places in the pictures after a cut do not fade
		cut(); at(0.8); frame(2); isOn(what, 0.6); at(2.2); frame(1); isOff(what .. ", settled after a cut")
		-- the scene ends in a wide shot: nothing stays
		cut(); at(2.5); frame(3); isOff(what); film, dialog, away = nil, false, false; if isFilm then fx.Dof_Active = 0 else user(0, 0.5, 1, 1) end; frame(1); assert(not M.thinned and fx.Dof_Active == 0 and not M.view, what .. ": something stays"); frame(150)
		assert(not M.playing and not hasCodes() and fx.Dof_Active == 0 and (isFilm or fx.Dof_BlurAmount == owned.Dof_BlurAmount and fx.Dof_FocusRange == owned.Dof_FocusRange and fx.Dof_FocusDistance == owned.Dof_FocusDistance), what .. ": values stay"); assert(cv.r_DepthOfField == 2 and cv.r_dofMinZ == own.r_dofMinZ)
	end end
	cam.p, cam.d, cam.fov, someone.metres, someone.up = before.p, before.d, before.fov, 1.5, 0
end

-- a close shot: the face is in focus whenever the game keeps it sharp, whatever round distance the game asks for
do
	local before, ray = { p = cam.p, d = cam.d, fov = cam.fov }, Physics.RayWorldIntersection
	local other, isFilm = newPerson({ metres = 2.6, aside = 0.25, name = "other" }), false
	Physics.RayWorldIntersection = function(_, _, _, _, _, _, out) out[1] = { dist = 60 }; return 1 end
	local function shot(d, r, a) if isFilm then film = { Dof_Active = 1, Dof_FocusDistance = d, Dof_FocusRange = r, Dof_BlurAmount = a, Dof_FocusMinZ = 0.3, Dof_FocusMinZScale = 0.5 } else user(1, d, r, a) end end
	local function cut() cam.d = { x = cam.d.y, y = -cam.d.x, z = 0 } end
	local function is(metres, what, within) assert(lens() and math.abs(M.playing.metres / metres - 1) < (within or 1e-6), what .. ": focused at " .. tostring(M.playing and M.playing.metres) .. ", wanted " .. metres) end
	cam.fov = math.rad(25)
	for _, film_ in ipairs({ false, true }) do for _, strength in ipairs({ 2, 3, 4 }) do
		isFilm = film_; local what = (isFilm and "a cutscene" or "a dialogue") .. " at strength " .. strength
		start(strength); dialog, away = not isFilm, true; someone.metres, someone.up = 1.5, 0; shot(2, 6, 0.6); frame(6)
		for _, c in ipairs({ { 1.5, 1, 4, 1, 1.41 }, { 1.2, 2, 5, 1, 1.11 }, { 1.7, 1, 10, 0.5, 1.61 }, { 1.4, 0.5, 1, 1, 0.5 }, { 1.5, 6, 6, 1, 6 }, { 0.9, 2, 2, 1, 2 }, { 1.6, 0, 15, 1, 1.51 } }) do
			local name = string.format("%s, a face at %.1f, the game at %.1f with a range of %.0f", what, c[1], c[2], c[3])
			cut(); someone.metres = c[1]; shot(c[2], c[3], c[4]); frame(1); is(c[5], name .. ", first picture"); local blur = M.playing.blur / M.playing.metres; frame(30); is(c[5], name)
			press("still"); assert(math.abs(M.still.shot.focus / c[5] - 1) < 1e-6 and M.FrozenFocus() == M.still.shot.focus, name .. ": F3 moves the focus"); frame(20); press("still"); frame(3); is(c[5], name .. " after F3")
			if c[2] > 0 then assert(math.abs(M.ShotBlur(M.scene, M.shot, c[2]) / c[2] * M.sceneShare[strength] / blur - 1) < 1e-6 or c[2] > 5, name .. ": another blur far behind") end
		end
		cut(); someone.metres = 1.5; shot(1, 4, 1); frame(12); local held = M.playing.metres
		for i = 1, 240 do someone.metres = 1.5 + 0.02 * math.sin(i / 20); frame(1); assert(M.playing.metres == held, what .. ": breathing pulls the focus") end
		local last = held; for i = 1, 240 do someone.metres = 1.5 + 0.3 * i / 240; frame(1); local step = M.playing.metres / last; assert(step >= 1 and step < 1.01, what .. ": the focus does not follow evenly " .. step); last = M.playing.metres end is(1.71, what .. ": a person who goes away", 0.03)
		-- the subject changes from one person to the other behind, and the game pulls its own focus to a hand
		others = { other }; cut(); someone.metres = 1.5; shot(1.5, 3, 1); frame(12); is(1.41, what .. ", the first of two")
		shot(2.6, 3, 1); last = 1.41; for _ = 1, 90 do frame(1); local step = M.playing.metres / last; assert(step >= 0.9999 and step < 1.2, what .. ": the focus jumps to the second " .. step); last = M.playing.metres end is(2.51, what .. ", the second of two", 0.03)
		for i = 0, 60 do shot(2.6 - 2.1 * i / 60, 3 - 2 * i / 60, 1); frame(1); local step = M.playing.metres / last; assert(step > 0.8 and step < 1.03, what .. ": the pull to the hand jumps " .. step); last = M.playing.metres end frame(60); is(0.5, what .. ", a thing in the hand", 0.01)
		-- the game takes its focus away and gives it back while the camera stands: no jump either way
		others, someone.metres = {}, nil; cut(); shot(3, 6, 1); frame(12); last = M.playing.metres
		for i = 1, 60 do if i <= 30 then shot(0, 6, 1) else shot(3, 6, 1) end; frame(1); local step = M.playing.metres / last; assert(step > 0.5 and step < 2, what .. ": the focus jumps when the game gives none " .. step); last = M.playing.metres end
		-- a dialogue shows a copy, which comes to its place in the pictures after a cut, and a back in front is not the subject
		others = { newPerson({ metres = 2.2, name = "DialogTwin_someone" }) }; someone.metres = 1.5; cut(); someone.metres = 1.2; shot(2, 6, 1); frame(1); is(2.11, what .. ", a copy"); others[1].metres = 1.8; frame(1); is(1.71, what .. ", a copy that has settled")
		others = { newPerson({ metres = 1, aside = 0.2, isAway = true, name = "back" }) }; cut(); someone.metres = 1.9; shot(1.5, 5, 1); frame(1); is(1.81, what .. ", over a shoulder")
		others = {}; film, dialog, away = nil, false, false; if isFilm then fx.Dof_Active = 0 else user(0, 0.5, 1, 1) end; frame(150)
	end end
	Physics.RayWorldIntersection = ray
	cam.p, cam.d, cam.fov, someone.metres, someone.up = before.p, before.d, before.fov, 1.5, 0
end

-- the camera flies about in the pause and the scene goes on: the first picture has the blur and the focus from before, not those of the view it comes from
do
	local before = { p = cam.p, d = cam.d, fov = cam.fov }
	for _, isFilm in ipairs({ false, true }) do for strength = 1, 4 do for _, c in ipairs({ { 1.5, 6 }, { 5, 1.2 } }) do
		local what = (isFilm and "a cutscene" or "a dialogue") .. " in state " .. strength .. " seen from " .. c[1] .. " m"
		start(strength); cam.p, cam.d, cam.fov, someone.metres, someone.up = before.p, before.d, math.rad(25), c[1], 0; dialog, away = not isFilm, true
		if isFilm then film = { Dof_Active = 1, Dof_FocusDistance = 2, Dof_FocusRange = 6, Dof_BlurAmount = 0.6, Dof_FocusMinZ = 0.3, Dof_FocusMinZScale = 0.5 } else user(1, 2, 6, 0.6) end
		frame(30); local kept, metres, text = M.view.kept, M.playing and M.playing.metres, M.StrengthText(); assert(kept == (c[1] > 3 and 0 or 1), what)
		local function same(when) assert(M.view.kept == kept and M.StrengthText() == text and (M.playing and M.playing.metres) == metres, what .. ": another picture " .. when) end
		press("still"); frame(5); M.still.hasFlown, M.still.hasMoved = true, true; cam.p, cam.d, someone.metres = { x = 7, y = 3, z = 1.7 }, { x = 1, y = 0, z = 0 }, c[2]; frame(30); assert(M.IsWide(M.still.shot) ~= (kept == 0), what .. ": the flown view does not decide")
		press("still"); if not isFilm or strength == 1 or M.playing then same("at once") end
		cam.p, cam.d, cam.fov, someone.metres = before.p, before.d, math.rad(25), c[1]; frame(1); same("in the first step"); frame(10); same("later")
	end end end
	film, dialog, away = nil, false, false; cam.p, cam.d, cam.fov, someone.metres, someone.up = before.p, before.d, before.fov, 1.5, 0; start(2)
end

-- faults found by the check of 1.8.0. With EACH set every case says for itself whether it is right, also with an older script
do
	local before, ray = { p = cam.p, d = cam.d, fov = cam.fov }, Physics.RayWorldIntersection
	--- What the renderer makes of the layer of dialogues: it sinks to nothing while the first layer is on and comes back by Dof_BlendSpeed.
	local sunk = 0
	local function draw() local part = math.min(1, 3 / 60 * (fx.Dof_BlendSpeed or 1)); sunk = sunk + ((fx.Dof_Active == 1 and 0 or fx.Dof_User_BlurAmount) - sunk) * part end
	--- The blur of the game in this picture. The third layer, the haze of the time of day, counts as 0.05.
	local function shown() if cv.r_DepthOfField < 1 then return 0 end if fx.Dof_Active == 1 then return fx.Dof_BlurAmount end return fx.Dof_User_Active == 1 and sunk or 0.05 end
	local function step(n) for _ = 1, n or 1 do frame(1); draw() end end
	local function metres(height) return height / 2 / math.tan(cam.fov / 2) end
	local function at(height) someone.metres, someone.up = metres(height), math.min(0.38 * height, 1.3) end
	local function cut() cam.d = { x = cam.d.y, y = -cam.d.x, z = 0 } end
	local function talk(strength, height, ...) start(strength); dialog, away = true, true; at(height); user(...); step(30) end
	local function shoot(active, d, r, a) film = { Dof_Active = active, Dof_FocusDistance = d, Dof_FocusRange = r, Dof_BlurAmount = a, Dof_FocusMinZ = 0.3, Dof_FocusMinZScale = 0.5 } end
	local function row(key) for i = 1, 60 do local name, value = debug.getupvalue(M.TakeStillRow, i); if name == "STILL_ROWS" then for number, r in ipairs(value) do if r.key == key then return number, r end end end end end
	local function case(name, test)
		local ok, err = pcall(test)
		if os.getenv("EACH") then print((ok and "right  " or "WRONG  ") .. name .. (ok and "" or ": " .. tostring(err):gsub("^.-:%d+: ", ""))) else assert(ok, name .. ": " .. tostring(err)) end
		if M.still then M.StopStill() end
		film, dialog, away, others, paused, Physics.RayWorldIntersection = nil, false, false, {}, false, ray; cam.p, cam.d, cam.fov, someone.metres, someone.up = before.p, before.d, before.fov, 1.5, 0
		fx.Dof_Active = 0; user(0, 0.5, 1, 1); M.lastError = nil; start(2); step(150)
	end
	case("ultra subtle", function() assert(M.sceneShare[2] == 0.12 and M.sceneShare[3] == 0.4 and M.sceneShare[4] == 1, "its share is " .. M.sceneShare[2]) end)
	case("rows that are not about the blur, with the blur off or by the game", function()
		local quiet, loud, isNone = {}, {}, true
		for strength = 0, 1 do
			talk(strength, 0.8, 1, 2, 3, 0.6); press("still"); frame(2); press("still_menu"); frame(2)
			for _, key in ipairs({ "window_all", "window", "window_on", "window_shape", "window_look", "window_x", "window_exposure", "window_tint", "window_feather", "focal", "distortion", "chroma", "vignette", "halation", "flareOn", "look", "streak", "torch", "zoom", "weather", "texts", "cameraSpeed", "tipLight" }) do
				local i, r = row(key); assert(i, "no row " .. key); M.TakeStillRow(i, r.options and 1 or (r.min + r.max) / 2); frame(1)
				if M.strength.scene ~= strength or lens() then quiet[key] = true end; M.strength.scene = strength
			end
			for _, key in ipairs({ "lens", "tstop", "focus", "trim", "boost", "shape", "squeeze", "swirl", "edge", "highlight" }) do
				local i, r = row(key); M.TakeStillRow(i, r.options and 3 or (r.min + r.max) / 2); frame(1); if M.strength.scene ~= 2 or not lens() then loud[key] = true end; M.strength.scene = strength
			end
			M.TakeStillRow(row("lens"), 0); isNone = isNone and M.strength.scene == strength; M.ResetStill(); press("still_menu"); press("still"); frame(2)
		end
		local names = {}; for key in pairs(quiet) do names[#names + 1] = key end; assert(not names[1], "these bring the blur: " .. table.concat(names, " ")); assert(not next(loud), "a row of the blur stays dead: " .. tostring(next(loud))); assert(isNone, "no lens as the choice brings a blur")
	end)
	case("the wheel without a lens", function() for strength = 0, 4 do talk(strength, 0.8, 1, 2, 3, 0.6); press("still"); frame(2); local focus = M.last.focus; press("still_further"); frame(1); assert((M.last.focus == focus) == (strength < 2) and M.strength.scene == strength, "state " .. strength); press("still"); frame(2) end end)
	case("a frozen shot the game leaves sharp, zoomed slowly", function()
		talk(1, 3, 0, 4, 10, 0.5); press("still"); draw()
		for zoom = 0, 180 do M.still.camera.zoom = zoom / 2; step(); assert(shown() <= 0.05, "blur " .. shown() .. " at zoom " .. zoom / 2) end; for zoom = 180, 0, -1 do M.still.camera.zoom = zoom / 2; step(); assert(shown() <= 0.05, "blur " .. shown() .. " on the way back") end
	end)
	case("a wide shot without a blur of its own, running and frozen", function() talk(1, 3, 0, 4, 10, 0.5); assert(shown() == 0, "running " .. shown()); press("still"); draw(); step(5); assert(shown() == 0, "frozen " .. shown()); press("still"); draw(); assert(shown() == 0, "after it " .. shown()) end)
	case("the blur of a cutscene in the first pictures after F3", function()
		for strength = 1, 0, -1 do for _, height in ipairs({ 0.8, 3 }) do
			start(strength); at(height); shoot(1, 2, 6, 0.6); step(20); local wanted = shown(); assert(wanted == (strength == 1 and height < 1 and 0.6 or 0), "running " .. wanted); press("still"); step(10); assert(shown() == wanted, "frozen " .. shown())
			local late = film; film = nil; press("still"); for i = 0, 3 do assert(shown() == wanted and fx.Dof_Active == 1, "picture " .. i .. " in state " .. strength .. " has " .. shown() .. ", not " .. wanted); step() end; film = late; for _ = 1, 20 do step(); assert(shown() == wanted, "later") end
			press("still"); step(10); film = nil; press("still"); step(120); assert(fx.Dof_Active == 0, "a cutscene that ended in the pause leaves its blur")
		end end
	end)
	case("a cut from a wide to a close shot with the blur of the game", function()
		for _, speed in ipairs({ 1, 1000 }) do talk(1, 1.9, 1, 4, 8, 0.6); fx.Dof_BlendSpeed = speed; step(60); assert(shown() == 0, "wide " .. shown()); cut(); at(0.8); user(1, 2, 4, 0.6); step(); assert(math.abs(shown() - 0.6) < 1e-6, "the first picture has " .. shown()); fx.Dof_BlendSpeed = 1 end
		talk(4, 0.8, 1, 2, 4, 0.6); F2(); step(); assert(math.abs(shown() - 0.6) < 1e-6, "F2 begins with " .. shown())
	end)
	case("a face covered for a moment", function()
		for _, strength in ipairs({ 1, 4 }) do for _, behind in ipairs({ false, true }) do
			talk(strength, 0.8, 1, 2, 3, 0.6); others = behind and { newPerson({ metres = 7, aside = 1, up = 0.7, name = "behind" }) } or {}; step(30); local isHidden = true
			Physics.RayWorldIntersection = function(_, to, _, _, _, _, out) if math.abs(to.x) + math.abs(to.y) > 100 then out[1] = { dist = 60 } return 1 end if isHidden and to.x * cam.d.x + to.y * cam.d.y < 5 then out[1] = { dist = 0.4 } return 1 end return 0 end
			for i = 1, 54 do step(); assert(M.view.kept == 1, "after " .. i .. " pictures the blur is at " .. M.view.kept .. " in state " .. strength) end; isHidden = false; step(20); assert(M.view.kept == 1)
			isHidden = true; step(120); assert(M.view.kept == 0, "somebody hidden for good stays the subject"); isHidden = false; step(60); assert(M.view.kept == 1)
			isHidden = true; cut(); step(); assert(M.view.kept == 0, "a cut keeps the one from before"); Physics.RayWorldIntersection = ray
			talk(strength, 0.8, 1, 2, 3, 0.6); someone.aside = 9; Physics.RayWorldIntersection = function(_, _, _, _, _, _, out) out[1] = { dist = 60 } return 1 end; step(30); someone.aside = 0; assert(M.view.kept == 0, "somebody who has left the picture stays the subject"); Physics.RayWorldIntersection = ray
		end end
	end)
	case("F3 in the middle of a fade", function()
		talk(4, 0.8, 1, 2, 3, 0.6); at(2); step(10); local kept = M.view.kept; assert(kept > 0 and kept < 1, "no fade"); press("still"); step(60); assert(M.view.kept == kept, "the frozen picture goes on fading from " .. kept .. " to " .. M.view.kept)
		press("still"); local last = M.view.kept; assert(last == kept); for _ = 1, 40 do step(); assert(M.view.kept <= last and last - M.view.kept < 0.05, "it jumps"); last = M.view.kept end; assert(last == 0)
		talk(4, 0.8, 1, 2, 3, 0.6); at(2); step(10); press("still"); step(30); M.still.camera.zoom = 1; step(40); assert(M.view.kept == 0, "a zoomed picture does not follow its own view")
	end)
	case("F3 before the people of a new shot stand in their places", function()
		for _, pair in ipairs({ { 3, 0.8, 1 }, { 0.8, 3, 0 } }) do talk(4, pair[1], 1, 2, 3, 0.6); step(60); cut(); at(pair[1]); step(2); press("still"); step(1); at(pair[2]); step(60); assert(M.view.kept == pair[3], "the frozen shot is judged by the place before: " .. M.view.kept); press("still"); step(60) end
	end)
	case("a cutscene without a body of the player", function() start(4); at(0.8); shoot(1, 2, 6, 0.6); step(20); local human = player.human; player.human = nil; press("still"); local isFrozen = M.still ~= nil; player.human = human; assert(isFrozen, "F3 does nothing"); press("still"); film = nil; fx.Dof_Active = 0; step(120) end)
	case("steps after the end of the level", function() start(0); step(3); blurs(0, "playing"); M:OnUnloadStart(); blurs(2, "the end of the level"); for _ = 1, 5 do clock = clock + 1 / 60; timer() end; blurs(2, "a step after it"); M:OnGameplayStarted(); frame(2); blurs(0, "the next level") end)
	case("off while playing", function()
		start(0); step(3); user(1, 3, 6, 0.7); for _ = 1, 5 do step(); blurs(0, "a sequence of the game") end; user(1, 0, 6, 1); step(); blurs(2, "a menu that keeps the range"); user(1, 1, 0.1, 1); step(); blurs(2, "a lock"); player.human.IsPickpocketing = function() return true end; user(1, 3, 6, 0.7); step(); local pocket = cv.r_DepthOfField; player.human.IsPickpocketing = function() return false end; assert(pocket == 2, "pickpocketing")
		talk(0, 0.8, 1, 2, 3, 0.6); dialog, away = false, false; for _ = 1, 3 do step(); blurs(0, "the end of a dialogue") end
	end)
	case("F3 in the picture in which a dialogue ends", function() for strength = 0, 4 do talk(strength, 0.8, 1, 2, 3, 0.6); press("still"); dialog, away = false, false; user(0, 0.5, 1, 1); step(20); press("still"); step(60); assert(fx.Dof_User_Active == 0 and fx.Dof_Active == 0, "the blur of the dialogue stays in state " .. strength) end end)
	case("the message after F3", function() talk(3, 0.8, 1, 2, 3, 0.6); press("still"); step(2); hushed = nil; F4(); step(5); press("still"); assert(hushed, "it stays over the running shot") end)
	-- known limit: a cutscene is recognised by its second picture, so a wide one that begins from playing shows the blur of the game twice
	case("the first pictures of a wide cutscene", function() for strength = 0, 4 do start(strength); at(3); shoot(1, 9, 40, 0.45); step(3); for _ = 1, 20 do step(); assert(shown() == 0 or hasCodes() and blurStep() == 0, "blur after the third picture in state " .. strength) end; film = nil; fx.Dof_Active = 0; step(120) end end)
end

-- by chance: whatever comes when, the picture is the one of the state, and playing has none
math.randomseed(7); local steps, scenes, wides = 0, 0, 0
local function agrees(what)
	local state, isScene = M.strength.scene, M.still and M.still.shot or not M.still and M.shot
	if M.still and not isScene then return assert(cv.r_DepthOfField == 2 and (M.compared == 1 or hasCodes()), what .. ": the picture frozen while playing") end
	assert(M.compared == 0, what .. ": a comparison outside of its place"); scenes = scenes + (isScene and 1 or 0)
	assert(cv.r_DepthOfField == (state == 0 and 0 or 2), what .. ": r_DepthOfField " .. cv.r_DepthOfField .. " in state " .. state)
	assert(hasCodes() == (isScene and state >= 2 or false) and (cv.r_dofMinZ > 4096) == hasCodes(), what .. ": the lens in state " .. state .. (isScene and " of a scene" or " while playing"))
	local view = isScene and M.view
	if view and view.kept <= 0 and state >= 2 then wides = wides + 1; assert(blurStep() == 0, what .. ": blur in a wide shot in state " .. state) end
	if view and view.kept <= 0 and state == 1 and fx.Dof_Active == 1 then assert(fx.Dof_BlurAmount == 0, what .. ": blur of the game in a wide shot") end
end
for run = 1, 300 do
	start(math.random(0, 4)); local isScene = false
	for step = 1, 40 do
		local what = math.random(9)
		if what <= 2 then F4() elseif what <= 4 then F2() elseif what <= 6 then press("still") elseif not M.still then
			if what == 7 then isScene = not isScene; dialog, away = isScene, isScene; user(isScene and 1 or 0, isScene and 2 or 0.5, isScene and 3 or 1, isScene and 0.6 or 1) elseif isScene then user(math.random(0, 1), math.random(1, 9), math.random(2, 30), math.random(3, 9) / 10) end
		end
		if math.random(5) == 1 then someone.metres = ({ 1.5, 6, 25 })[math.random(3)]; someone.up = someone.metres > 2 and 0.9 or 0 end
		frame(math.random(1, 4)); steps = steps + 1; if M.compared > 0 then frame(2) end agrees("run " .. run .. " step " .. step)
	end
	if M.still then press("still"); frame(2) end
	dialog, away = false, false; user(0, 0.5, 1, 1); frame(3); if M.strength.scene ~= 1 then F2() end frame(60); clean("run " .. run)
end
for run = 1, 200 do
	start(math.random(0, 4)); local near = math.random() < 0.5 and 0.3 or 0.8
	local function shot() film = { Dof_Active = math.random(0, 1), Dof_FocusDistance = math.random(1, 9), Dof_FocusRange = math.random(2, 30), Dof_BlurAmount = math.random(1, 9) / 10, Dof_FocusMinZ = near, Dof_FocusMinZScale = 0.5 } end
	shot(); frame(6)
	for step = 1, 40 do
		local what = math.random(8)
		if what <= 2 then F4() elseif what <= 4 then F2() elseif what <= 6 then press("still") elseif not M.still then shot() end
		if math.random(5) == 1 then someone.metres = ({ 1.5, 6, 25 })[math.random(3)]; someone.up = someone.metres > 2 and 0.9 or 0 end
		frame(math.random(1, 4)); steps = steps + 1; frame(3); agrees("cutscene run " .. run .. " step " .. step)
	end
	if M.still then press("still"); frame(6) end
	film = nil; fx.Dof_Active = 0; frame(150); if M.strength.scene ~= 1 then F2() end frame(3); for name, value in pairs(own) do assert(cv[name] == value, "cutscene run " .. run .. ": " .. name .. " stays " .. tostring(cv[name])) end
	assert(fx.Dof_Active == 0 and not hasCodes() and not M.playing and not M.thinned and not M.glassSent and not hook, "cutscene run " .. run .. ": something is still on")
end
assert(wides > 500, "only " .. wides .. " wide shots by chance")
print(string.format("%d steps by chance, %d of them in a scene, %d in a wide shot with the lens", steps, scenes, wides))
print("all steps right")

-- the probe lens in the frozen scene together with the states of the blur, the wide shots and the focus on the eyes
do
	local PROBE, before, ray, sphere = #Lens.presets, { p = cam.p, d = cam.d, fov = cam.fov }, Physics.RayWorldIntersection, System.GetEntitiesInSphere
	local function metres(height) return height / 2 / math.tan(cam.fov / 2) end
	local function at(height) someone.metres, someone.up = metres(height), math.min(0.38 * height, 1.3) end
	local rows
	for i = 1, 60 do local name, value = debug.getupvalue(M.TakeStillRow, i) if name == "STILL_ROWS" then rows = value end end
	local function choose(key, value) for i, r in ipairs(rows) do if r.key == key then M.TakeStillRow(i, value); return frame(2) end end error("no row " .. key) end
	local function rays(near) Physics.RayWorldIntersection = function(from, way, _, _, _, _, out) out[1] = { dist = near(way) }; return 1 end end
	local function talk(strength, height) if M.still then press("still") end start(strength); cam.p, cam.d, cam.fov = before.p, before.d, math.rad(25); dialog, away = true, true; at(height); user(1, 2, 3, 0.6); frame(30) end
	local function open() press("still"); frame(2); press("still_menu"); frame(2) end
	local function close() press("still_menu"); press("still"); M.scene.lens = 2; frame(2) end
	local function physical() return Lens.blurStrength(M.StillFov(M.last), 8, 1) end
	-- choosing it wakes the lens, its blur is the one of its aperture in every state, the blur of the game and none are still there
	for strength = 0, 4 do
		local what = "the probe in state " .. strength
		talk(strength, 0.8); open(); local eyes = M.still.shot.focus; choose("lens", PROBE)
		assert(M.strength.scene == math.max(2, strength) and lens() and built.id == PROBE and M.last.focus == 0 and M.last.tstop == 10 and M.Rig().cameraSpeed == 20, what)
		for state = M.strength.scene, 4 do assert(M.strength.scene == state and math.abs(built.blur / physical() - 1) < 1e-6 and blurStep() > 0, what .. ": another blur " .. built.blur .. " " .. physical()); if state < 4 then F4(); assert(said == "@ui_lens_scene" .. state + 1 .. "_probe", said); frame(2) end end
		F2(); frame(2); assert(M.strength.scene == 1 and not hasCodes() and fx.Dof_User_Active == 1 and fx.Dof_User_BlurAmount == 0.6, what .. ": not the blur of the game"); blurs(2, what .. ", the blur of the game")
		choose("cameraSpeed", 35); choose("tipLight", 40); assert(M.strength.scene == 1 and not hasCodes(), what .. ": speed or lamp bring the blur"); F2(); frame(2); blurs(0, what .. ", off"); choose("cameraSpeed", 30); choose("tipLight", 0); assert(M.strength.scene == 0, what .. ": speed or lamp end the state off"); blurs(0, what .. ", off")
		choose("focus", 9); assert(M.strength.scene == 2 and lens() and built.metres == 0.02, what .. ": close focus is dead"); assert(M.Rig().cameraSpeed == 30)
		-- the scene goes on with it, focused on the eyes and not on the middle, and the next pause begins in the middle again
		press("still_menu"); press("still"); frame(3); assert(built.id == PROBE and built.game and math.abs(built.metres / eyes - 1) < 0.03, what .. ": the running scene is focused at " .. tostring(built.metres) .. ", the eyes are at " .. eyes)
		open(); assert(M.last.focus == 0 and math.abs(M.still.shot.focus / eyes - 1) < 0.03, what .. ": the second pause"); choose("focus", M.photoUsual.focus); assert(M.FrozenFocus() and math.abs(built.metres / eyes - 1) < 0.03, what .. ": the row of the face is not on the eyes")
		choose("lens", 2); assert(M.last.tstop == 3 and M.Rig().cameraSpeed == 30, what .. ": the next lens keeps the aperture of the probe"); M.ResetStill(); frame(1); assert(M.Rig().cameraSpeed == 100 and M.Rig().tipLight == 0 and M.last.lens == 2); close(); assert(built.id == 2)
	end
	-- a wide shot is sharp with the probe as well, until it comes close to something, whatever is seen behind
	talk(2, 2.2); open(); choose("lens", PROBE); frame(60); assert(M.IsWide(M.still.shot) and blurStep() == 0, "the probe blurs a wide shot"); F4(); assert(said == "@ui_lens_scene3_" .. PROBE .. "_wide", said)
	M.still.hasFlown, M.still.hasMoved = true, true; rays(function() return 60 end); frame(60); assert(M.IsWide(M.still.shot) and blurStep() == 0, "the probe blurs a wide shot after a flight")
	rays(function(way) return way.z < -0.01 and 0.05 or 60 end); frame(60); assert(not M.IsWide(M.still.shot) and M.view.kept == 1 and blurStep() > 0, "a table under the probe does not count"); choose("lens", 2); frame(60); assert(M.IsWide(M.still.shot) and blurStep() == 0, "a table below the middle gives the Arcana a blur in a wide shot")
	rays(function() return 0.4 end); frame(60); assert(not M.IsWide(M.still.shot) and blurStep() > 0, "the Arcana right in front of something is sharp"); rays(function() return 60 end); choose("lens", PROBE); frame(60); assert(M.IsWide(M.still.shot))
	-- a body in front, which no ray meets: its shape counts
	local p, d = cam.p, cam.d
	local function bone(ahead, up) return { x = p.x + d.x * ahead + 0.01, y = p.y + d.y * ahead, z = p.z + up } end
	local bones = { Head = bone(0.2, 0.05), Neck = bone(0.23, -0.05), LeftEye = bone(0.1, 0.02), RightEye = bone(0.1, 0.02) }; bones.LeftEye.x, bones.RightEye.x = p.x + 0.03, p.x - 0.03
	System.GetEntitiesInSphere = function() return { { id = 70, human = {}, GetName = function() return "close" end, IsHidden = function() return false end, GetDirectionVector = function() return { x = 0, y = -1, z = 0 } end, GetBonePos = function(_, name) return bones[name] end } } end
	M.still.bodies = nil; frame(60); assert(#M.still.bodies == 1 and not M.IsWide(M.still.shot) and blurStep() > 0, "a face in front of the probe is sharp because of the body behind")
	-- the one picture from the eyes of the player does not count for the blur nor for the face
	local kept, face = M.view.kept, 0.77; M.face, M.faceAt, M.peopleAt = face, -9, -9; M.still.take = { degrees = 25, at = clock, ready = 9, steps = -99 }; cam.p = { x = 90, y = 90, z = 2 }; local view = M.view; M.KeptBlur(M.still.shot, 25); assert(M.view == view and M.view.kept == kept and M.PhotoFace(25) == face, "the picture of the player counts"); M.still.take, cam.p = nil, p
	System.GetEntitiesInSphere, Physics.RayWorldIntersection = sphere, ray; close()
	-- the switch of the full-screen pass goes back to an exact 0
	fx.VisualArtifacts_Interlacing = 1e-44; frame(2); press("still"); frame(2); press("still"); assert(fx.VisualArtifacts_Interlacing == 0, "the full-screen pass goes on"); fx.VisualArtifacts_Interlacing = 0
	dialog, away = false, false; user(0, 0.5, 1, 1); cam.p, cam.d, cam.fov, someone.metres, someone.up = before.p, before.d, before.fov, 1.5, 0; start(2); frame(5); clean("after the probe")
	for _, name in ipairs({ "wh_pl_NearZ", "wh_photomode_CameraBaseSpeed", "i_mouse_sensitivity" }) do assert((cv[name] or 0) == 0, name) end
	print("the probe agrees with the scenes")
end
