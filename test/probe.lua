-- probe.lua SCRIPT: the probe lens and the slow camera, in photo mode and in the frozen scene, and that all of it is given back
local fx, cv, clock, timer, actions, lamps = { Dof_User_FocusDistance = 0.5, Dof_User_FocusRange = 1, Dof_User_BlurAmount = 1 }, {}, 0, nil, {}, {}
for name, value in pairs({ t_Scale = 1, r_DepthOfField = 2, cl_fov = 60, gfx_draw = 1, r_Contrast = 1, e_TimeOfDay = 9.5, cl_hfov = 60, cl_fovBlendTime = 0, wh_photomode_CameraFoV = 60, wh_photomode_CameraBaseSpeed = 0.1, wh_photomode_CameraSize = 0.15, cl_DefaultNearPlane = 0.25, wh_pl_NearZ = 0.05, i_mouse_sensitivity = 1 }) do cv[name] = value end
--- The cameras as the game has them: the view of the player (its angle is the one of the shot in a dialogue), the one of a cutscene, the one of
--- the mod, or none while a script places the camera, which then keeps the near end and the angle of the last picture.
local eyes, cam = { x = 2900, y = 2900, z = 100 }, { p = { x = 2900, y = 2900, z = 100 }, d = { x = 0, y = 1, z = 0 }, u = { x = 0, y = 0, z = 1 }, fov = math.rad(60), near = 0.05 }
local active, saved, own, isTalk, film, strange = "player", nil, {}, false, nil, 0
local function look()
	if active == "player" then
		cam.p, cam.near = eyes, cv.wh_pl_NearZ
		cam.fov = math.rad(isTalk and 25 or cv.cl_fovBlendTime == -1 and cv.cl_fov or 60)
	elseif active == "own" then cam.p, cam.near, cam.fov = own.p, 0.25, math.rad(own.fov)
	elseif active == "film" then cam.p, cam.near, cam.fov = film.p, 0.25, math.rad(film.fov) end
end
os.clock = function() return clock end
ENTITY_FLAG_NO_SAVE, ENTITY_UPDATE_ALWAYS = 32768, 6
local writes = {}
System = { GetPostProcessFxParam = function(n) return fx[n] or 0 end, SetPostProcessFxParam = function(n, v) if n ~= "clr_VisualArtifacts_ColorTint" then assert(type(v) == "number" and v == v, n) end fx[n] = v end, GetCVar = function(n) return cv[n] or 0 end,
	SetCVar = function(n, v) assert(n ~= "cl_DefaultNearPlane" and n ~= "wh_photomode_CameraSize", "a script may not write " .. n) cv[n] = v if n == "cl_fov" then cv.cl_hfov = v elseif n == "cl_hfov" then cv.cl_fov = v end writes[n] = (writes[n] or 0) + 1 end, GetViewport = function() return { width = 3440, height = 1440 } end,
	GetViewCameraPos = function() return cam.p end, GetViewCameraDir = function() return cam.d end, GetViewCameraUpDir = function() return cam.u end, GetViewCameraFov = function() return cam.fov end, SetViewCameraFov = function() error("the angle of a script ends the picture") end,
	GetEntitiesInSphere = function() return {} end, GetPhysicalEntitiesInBoxByClass = function() return {} end, GetCurrTime = function() return clock end, LogAlways = function() end, ExecuteCommand = function() end, DrawText = function() end, GetEntity = function() end,
	SpawnEntity = function(e) local n = function() end local lamp = { id = #lamps + 10, SetWorldPos = n, SetWorldAngles = n, SetUpdatePolicy = n, Activate = n, SetFlags = function(self, flag) self.flag = flag end } if e.class == "Light" then lamps[#lamps + 1] = lamp lamp.power = e.properties.Color.fDiffuseMultiplier else lamp.id = 7 own.p = e.position lamp.SetWorldPos = function(_, p) own.p = p end end return lamp end,
	RemoveEntity = function(id) if id == 7 and active == "own" then active = CinemaLenses.still == nil and "player" or nil end for i, lamp in ipairs(lamps) do if lamp.id == id then table.remove(lamps, i) end end end }
CryAction = { SetViewCameraByAngles = function(p) saved = saved or active active = nil cam.p = p end, ResetToNormalCamera = function() if saved then active, saved = saved, nil end end }
--- Planes stand for things: a point and the normal of each. Without planes a ray finds something at 3 cm that has no surface.
--- alive: a plane that stands for the upright shape around a person or an animal.
local planes, alive = {}, nil
Physics = { RayWorldIntersection = function(from, way, _, kinds, _, _, out)
	local planes = kinds == ent_living and { alive } or planes
	if kinds ~= ent_living and #planes == 0 then out[1] = { dist = 0.03 } return 1 end
	local length, best = math.sqrt(way.x ^ 2 + way.y ^ 2 + way.z ^ 2), nil
	for _, q in ipairs(planes) do
		local n, towards = q.n, (way.x * q.n.x + way.y * q.n.y + way.z * q.n.z) / length
		local dist = -((from.x - q.x) * n.x + (from.y - q.y) * n.y + (from.z - q.z) * n.z) / towards
		if towards ~= 0 and dist >= 0 and dist <= length and (not best or dist < best.dist) then best = { dist = dist, normal = n, entity = q.entity } end
	end
	out[1] = best return best and 1 or 0
end }
ent_static, ent_sleeping_rigid, ent_rigid, ent_living, ent_independent, ent_terrain, ent_all = 1, 2, 4, 8, 16, 256, 287
Script = { SetTimer = function(_, f) timer = f end }
Game = { SendInfoText = function() end }
ActionMapManager = { LoadFromXML = function() end, EnableActionMap = function() end }
UIAction = { StartAction = function(name, a) if name == "CinemaLensesView" then active, own.fov = "own", tonumber(a[1]) elseif name == "CinemaLensesPlayerView" then active = "player" end end,
	RegisterEventSystemListener = function() end, RegisterElementListener = function() end, ShowElement = function() end, HideElement = function() end, CallFunction = function() end, IsVisible = function() return true end, SetVisible = function() end }
player = { id = 1, talk = function(v) isTalk = v end, OnAction = function() end, human = { IsPickpocketing = function() return false end, IsInDialog = function() return isTalk end, IsMounted = function() return false end }, actor = { GetHeadPos = function() return eyes end }, soul = { IsInCombatMode = function() return false end, IsInCombatDanger = function() return false end } }
Movie = { PauseSequences = function() end, ResumeSequences = function() end }
dofile(arg[1])
local M = CinemaLenses
local Lens
for i = 1, 60 do local name, value = debug.getupvalue(M.Play, i) if name == "Lens" then Lens = value end end
local PROBE, SCRIPT = #Lens.presets, M.last.lens
assert(M.IsProbe(PROBE) and not M.IsProbe(SCRIPT) and not M.IsProbe(0))
M:OnGameplayStarted()
local function frame(n) for _ = 1, n or 1 do clock = clock + 1 / 60 timer() look() assert(not M.lastError, M.lastError) if M.still and M.still.hasFlown and (cam.p.x ~= M.still.p.x or cam.p.y ~= M.still.p.y) and fx.ImageGhosting_Amount ~= 1 then strange = strange + 1 end end end
local function press(name, how, value) player.OnAction(player, "cinema_lenses_" .. name, how or "press", value or 1) end
local function near(a, b, what) assert(math.abs(a - b) <= 1e-5 * math.max(1, math.abs(b)), what .. ": " .. tostring(a) .. " and " .. tostring(b)) end
local rows
for i = 1, 60 do local name, value = debug.getupvalue(M.TakeStillRow, i) if name == "STILL_ROWS" then rows = value end end
local function row(key) for i, one in ipairs(rows) do if one.key == key then return i end end error("no row " .. key) end
frame(3)
local before = {}
for name, value in pairs(cv) do before[name] = value end
local function clean(what) frame(30) for name, value in pairs(before) do near(cv[name], value, what .. ", " .. name) end assert(#lamps == 0, what .. ": the lamp stays") end

-- the frozen scene: the probe slows the camera, sets its aperture and the focus in the middle, and gives them back
press("still") frame(2) M.OpenStillMenu() M.CloseStillMenu(M.still)
local menu = { Show = function() end, Select = function() end, Draw = function() end, Close = function() end }
local function choose(key, value) M.still.menu = menu M.TakeStillRow(row(key), value) M.still.menu = nil frame(2) end
local own = { tstop = M.last.tstop, focus = M.last.focus }
near(M.RigFactor(), 1, "the speed of the game")
choose("lens", PROBE)
near(M.Rig().cameraSpeed, 20, "slow") assert(M.last.tstop == 10 and M.last.focus == 0)
choose("lens", SCRIPT)
near(M.Rig().cameraSpeed, 100, "back") assert(M.last.tstop == own.tstop and M.last.focus == own.focus)
choose("lens", PROBE) choose("cameraSpeed", 45) choose("tstop", 12) choose("focus", 11) choose("lens", SCRIPT)
near(M.Rig().cameraSpeed, 45, "a moved row stays") assert(M.last.tstop == 12, "a moved aperture stays") assert(M.last.focus == own.focus, "a distance only the probe has")
M.last.tstop = own.tstop

-- the near end: small as soon as the camera flies, at once with the angle of the shot and a moment after another angle, and the camera is in
-- a strange place for one picture at most
local function goto_(x, y, z) M.still.p, M.still.flown, M.still.middle, M.still.stepped = { x = x, y = y, z = z }, nil, nil, nil end
near(cam.near, 0.25, "the view of the mod for another angle") press("still") M.last.lens = 0 frame(30) press("still") frame(1) near(cam.near, 0.05, "an untouched picture keeps its near end")
strange = 0 press("still_forward") frame(3) press("still_forward", "release", 0) frame(5) near(cam.near, 0.005, "the near end of a flying camera") near(math.deg(cam.fov), 60, "its angle") assert(strange == 0, "strange pictures at the start " .. strange) near(cv.cl_fov, 60, "the setting of the angle")  assert(not active, "the camera is not placed")
local function angle(zoom) strange = 0 choose("zoom", zoom) frame(40) return strange end
for _, zoom in ipairs({ 50, -40, 100 }) do assert(angle(zoom) == 0, "strange pictures after a zoom") near(cv.cl_fov, 60, "the setting of the angle is back at once") near(cam.near, 0.005, "near end after a zoom") near(math.deg(cam.fov), M.StillFov(M.last), "angle after a zoom") assert(not active) end
assert(angle(0) == 0) near(math.deg(cam.fov), 60, "the angle of the shot again")
strange = 0 for zoom = 1, 30 do choose("zoom", zoom) end assert(strange == 0, "a dragged slider flickers " .. strange) angle(0)
press("still") clean("after the flight") assert(active == "player") near(math.deg(cam.fov), 60, "the angle of playing")
-- a cutscene: the camera leaves its view, which comes back at the end
film, active = { p = { x = 800, y = 900, z = 20 }, fov = 40 }, "film" look() M.film = M.film or { isBlurred = false } press("still") M.still.isFilm = true frame(2) near(cam.near, 0.25, "an untouched cutscene")
strange = 0 press("still_forward") frame(3) press("still_forward", "release", 0) frame(5) near(cam.near, 0.005, "near end in a cutscene") near(math.deg(cam.fov), 40, "its angle") assert(strange == 0 and math.abs(cam.p.x - 800) < 1, "the camera is not in the cutscene")
choose("zoom", -60) frame(40) near(cam.near, 0.005, "near end with a wide angle") near(math.deg(cam.fov), M.StillFov(M.last), "wide angle in a cutscene") assert(strange == 0) press("still") active = "film" look() frame(2) near(math.deg(cam.fov), 40, "the cutscene goes on") active, film = "player", nil look() clean("after the cutscene")
M.last.lens = SCRIPT
press("still") frame(2)
press("still_forward") frame(1) assert(M.still.p.y == M.still.from.y, "the camera leaves before it has its near end") frame(9) press("still_forward", "release", 0) frame(60)
-- steps are even ratios from 2 to 100 percent
near(M.SpeedOf(0), 0.02, "slowest") near(M.SpeedOf(100), 1, "full") near(M.SpeedOf(50) / M.SpeedOf(45), M.SpeedOf(20) / M.SpeedOf(15), "even steps")

-- flying: full speed as before, slowed down with a soft start and end and no jumps
local function fly(speed, frames)
	choose("cameraSpeed", speed) planes = { { x = 2900, y = 2999, z = 100, n = { x = 0, y = -1, z = 0 } } } goto_(2900, 2900, 100) M.still.from = { x = 2900, y = 2900, z = 100 }
	local steps, last = {}, M.still.p.y
	press("still_forward") for i = 1, frames do frame(1) steps[i] = M.still.p.y - last last = M.still.p.y end press("still_forward", "release", 0)
	for i = frames + 1, frames + 240 do frame(1) steps[i] = M.still.p.y - last last = M.still.p.y end
	planes = {}
	return steps
end
M.still.yaw, M.still.pitch = 0, 0
local full = fly(100, 30) for i = 1, 30 do near(full[i], 1 / 60, "full speed at once") end assert(full[31] == 0, "full speed stops at once")
for _, speed in ipairs({ 0, 20, 60 }) do
	local steps, top = fly(speed, 120), M.SpeedOf(speed) / 60
	assert(steps[1] > 0 and steps[1] < 0.1 * top, "a hard start") near(math.floor(steps[120] / top * 100 + 0.5), 100, "full slow speed")
	for i = 2, #steps do assert(math.abs(steps[i] - steps[i - 1]) < 0.08 * top, "a jump at " .. i) assert(steps[i] >= 0) end assert(steps[#steps] == 0, "the camera never rests")
end
choose("cameraSpeed", 0) press("still_forward") press("still_fast") planes = { { x = 2900, y = 2999, z = 100, n = { x = 0, y = -1, z = 0 } } } M.still.middle = nil frame(120) planes = {} assert(M.still.moving[1] > 3.9 * 0.02 and M.still.moving[1] < 4.01 * 0.02, "shift is not faster") press("still_fast", "release", 0) press("still_forward", "release", 0) frame(200)

-- things in the way: the camera stops in front of them, slides along them, comes out of them and never shakes
assert(M.Clearance() > 0.009 and M.Clearance() < 0.015, "room for 60 degrees")
local function run(keys, frames, wall, check)
	planes = wall goto_(2900, 2900, 100) M.still.yaw, M.still.pitch, M.still.moving = 0, 0, { 0, 0, 0 }
	for _, key in ipairs(keys) do press("still_" .. key) end
	local last = M.still.p for i = 1, frames do frame(1) if check then check(M.still.p, last, i) end last = M.still.p end
	for _, key in ipairs(keys) do press("still_" .. key, "release", 0) end frame(200) planes = {}
	return M.still.p
end
local wall = { x = 2900, y = 2900.3, z = 100, n = { x = 0, y = -1, z = 0 } }
for _, speed in ipairs({ 100, 30, 0 }) do
	choose("cameraSpeed", speed) local room = M.Clearance()
	local p = run({ "forward" }, speed == 0 and 9000 or speed == 30 and 1500 or 400, { wall }, function(p, last) assert(p.y >= last.y - 1e-9, "the camera jumps back") end)
	near(2900.3 - p.y, room, "stops in front of a wall at speed " .. speed)
	p = run({ "forward", "right" }, speed == 100 and 300 or 3000, { wall }) assert(p.x > 2900.02 and p.y <= 2900.3 - room + 1e-6, "slides along the wall")
end
choose("cameraSpeed", 100)
local slope = { x = 2900, y = 2900.3, z = 100, n = { x = -math.sqrt(0.5), y = -math.sqrt(0.5), z = 0 } }
local p = run({ "forward" }, 200, { slope }) assert(p.x < 2899.7 and (p.x - slope.x) * slope.n.x + (p.y - slope.y) * slope.n.y > M.Clearance() - 1e-6, "slides along a slope")
p = run({ "forward" }, 200, { slope, { x = 2900, y = 2900.3, z = 100, n = { x = math.sqrt(0.5), y = -math.sqrt(0.5), z = 0 } } }) assert(p.y < 2900.3 - M.Clearance() and p.y > 2900.2, "a corner holds " .. p.y)
-- a slowed camera that meets a surface it flies towards stays at the point it was aimed at, along the surface it goes on
choose("cameraSpeed", 20) p = run({ "forward" }, 3000, { slope }) assert(math.abs(p.x - 2900) < 1e-6 and (p.x - slope.x) * slope.n.x + (p.y - slope.y) * slope.n.y < M.Clearance() + 1e-3, "a slowed camera leaves what it was aimed at " .. p.x - 2900)
local steep = { x = 2900, y = 2900.1, z = 100, n = { x = -math.cos(math.rad(25)), y = -math.sin(math.rad(25)), z = 0 } } p = run({ "forward" }, 6000, { steep }) assert(p.y > 2900.2 and p.x < 2899.95, "a slowed camera does not go along a surface")
-- close to what is in the middle a slowed camera gets slower, at its usual speed it does not
local function speedAt(metres, speed) choose("cameraSpeed", speed) planes = { { x = 2900, y = 2900 + metres, z = 100, n = { x = 0, y = -1, z = 0 } } } goto_(2900, 2900, 100) M.still.yaw, M.still.pitch, M.still.moving = 0, 0, { 0, 0, 0 } press("still_right") frame(200) local moving = M.still.moving[2] press("still_right", "release", 0) frame(200) planes = {} return moving / M.SpeedOf(speed) end
near(speedAt(1, 20), 1, "speed far away") near(speedAt(0.1, 20), 0.5, "speed at 10 cm") near(speedAt(0.02, 0), 0.15, "speed at 2 cm") near(speedAt(0.02, 100), 1, "the speed of the game")
choose("cameraSpeed", 100)
-- people are balls and bars between their bones, the upright shape the game has around them does not count. An eye can be seen from two
-- centimetres, nothing leads through a head from any side nor through a body
local function person(x, y, z, o) o = o or {} local bones = { Neck = { x = x, y = y + 0.13, z = z - 0.14 }, Head = { x = x, y = y + 0.105, z = z - 0.05 }, LeftEye = { x = x - 0.033, y = y, z = z + 0.01 }, RightEye = { x = x + 0.033, y = y, z = z + 0.01 },
		Hips = { x = x, y = y + 0.1, z = z - 0.7 }, Spine = { x = x, y = y + 0.12, z = z - 0.64 }, Spine3 = { x = x, y = y + 0.12, z = z - 0.46 }, Spine4 = { x = x, y = y + 0.15, z = z - 0.33 }, LeftShoulder = { x = x + 0.07, y = y + 0.13, z = z - 0.18 }, RightShoulder = { x = x - 0.07, y = y + 0.13, z = z - 0.18 },
		LeftArm = { x = x + 0.19, y = y + 0.12, z = z - 0.2 }, RightArm = { x = x - 0.19, y = y + 0.12, z = z - 0.2 }, LeftForeArm = { x = x + 0.25, y = y + 0.12, z = z - 0.46 }, LeftHand = { x = x + 0.27, y = y + 0.03, z = z - 0.7 }, LeftLeg = { x = x + 0.1, y = y + 0.1, z = z - 1.1 }, RightLeg = { x = x - 0.1, y = y + 0.1, z = z - 1.1 }, LeftFoot = { x = x + 0.1, y = y + 0.1, z = z - 1.5 }, RightFoot = { x = x - 0.1, y = y + 0.1, z = z - 1.5 } }
	if o.man then bones.eye_left_bone, bones.eye_right_bone, bones.LeftEye, bones.RightEye = { x = x - 0.0275, y = y + 0.016, z = z }, { x = x + 0.0275, y = y + 0.016, z = z }, nil, nil bones.Head.z = z - 0.066 end
	if o.turned then for _, bone in pairs(bones) do bone.y = 2 * y - bone.y end bones.LeftArm, bones.RightArm = bones.RightArm, bones.LeftArm end
	return { id = o.id or 50, human = {}, GetName = function() return o.name or "somebody" end, IsHidden = function() return o.hidden end, GetBonePos = function(_, name) return bones[name] end, GetDirectionVector = function() return { x = 0, y = -1, z = 0 } end } end
local function meet(...) local who = { ... } System.GetEntitiesInSphere = function() return who end M.still.bodies = nil end
local far_ = { x = 2900, y = 2999, z = 100, n = { x = 0, y = -1, z = 0 } }
--- Metres from a place to the nearest shape.
local function toShape(p) local least = 9 for _, body in ipairs(M.still.bodies) do for _, s in ipairs(body.shapes) do
	local bx, by, bz, x, y, z = s.to.x - s.from.x, s.to.y - s.from.y, s.to.z - s.from.z, p.x - s.from.x, p.y - s.from.y, p.z - s.from.z
	local t = math.max(0, math.min(1, (bx * x + by * y + bz * z) / math.max(1e-9, bx * bx + by * by + bz * bz))) least = math.min(least, math.sqrt((x - bx * t) ^ 2 + (y - by * t) ^ 2 + (z - bz * t) ^ 2) - s.radius) end end return least end
local function outside(p, last) assert(math.sqrt((p.x - last.x) ^ 2 + (p.y - last.y) ^ 2 + (p.z - last.z) ^ 2) < 0.02, "the camera jumps at a person") assert(toShape(p) > M.Clearance() - 1e-4, "the camera is in a person " .. toShape(p)) end
for _, speed in ipairs({ 100, 40 }) do -- past an ear, past a shoulder from above
	for _, off in ipairs({ { 0.118, -0.02 }, { -0.13, 0.05 }, { 0.02, 0.225 }, { 0.2, -0.05 } }) do
		meet(person(2900 + off[1], 2900.4, 100 - off[2])) choose("cameraSpeed", speed) p = run({ "forward" }, speed == 100 and 150 or 3000, { far_ }, outside) assert(p.y > 2900.6, "the camera is stuck at a person " .. p.y - 2900 .. " " .. off[1])
	end
end
for _, speed in ipairs({ 100, 20 }) do -- straight at an eye the camera stops and stays there, although the game has a wall around the person
	alive = { x = 2900, y = 2900.2, z = 100, n = { x = -0.6, y = -0.8, z = 0 }, entity = { id = 50 } }
	meet(person(2900.033, 2900.4, 99.98)) choose("cameraSpeed", speed) p = run({ "forward" }, speed == 100 and 200 or 4000, { far_ }, outside) assert(math.abs(p.x - 2900) < 1e-3 and p.y > 2900.375 and p.y < 2900.395, "the camera does not stay at the eye: " .. p.x - 2900 .. " " .. p.y - 2900)
	meet(person(2900.0275, 2900.4, 99.99, { man = true })) p = run({ "forward" }, speed == 100 and 200 or 4000, { far_ }, outside) assert(math.abs(p.x - 2900) < 1e-3 and p.y > 2900.375 and p.y < 2900.395, "the camera does not stay at the eye of a man: " .. p.x - 2900 .. " " .. p.y - 2900)
	alive.entity.id, alive.n = 51, { x = 0, y = -1, z = 0 } p = run({ "forward" }, speed == 100 and 200 or 3000, { far_ }) assert(p.y < 2900.3, "a horse is no obstacle") alive = nil
	-- from behind it stays out of hair and hoods, at the chest and the back out of the clothes
	for _, high in ipairs({ -0.02, 0.05, -0.1, -0.3, -0.45, -0.7 }) do for _, turned in ipairs({ false, true }) do
		meet(person(2900, 2900.4, 100 - high, { turned = turned })) p = run({ "forward" }, speed == 100 and 200 or 4000, { far_ }, outside) assert(p.y < 2900.4, "through a person at " .. high)
		if turned and high > -0.2 then assert(p.y < 2900.4 - 0.2, "in the hair " .. p.y - 2900) end
	end end
end
meet(person(2900, 2900.4, 99.99)) M.Bodies() local head = M.still.bodies[1].shapes assert(head[1].from.z > 100 and head[3].from.z < 99.95, "the head stands on its top") choose("cameraSpeed", 30) p = run({ "forward" }, 60, { far_ }) assert(p.y > 2900.05, "stopped far from the head")
meet(person(2900, 2900.4, 99.99, { hidden = true })) alive = { x = 2900, y = 2900.2, z = 100, n = { x = 0, y = -1, z = 0 }, entity = { id = 50 } } p = run({ "forward" }, 900, { far_ }) assert(p.y > 2900.6, "a hidden person is in the way") alive = nil
meet(person(2900, 2899.94, 99.99)) p = run({ "forward" }, 900, { far_ }) assert(p.y > 2900.6, "caught in a head")
meet(person(2900, 2900.4, 99.99, { name = "Anna" }), person(2905, 2905, 99.99, { name = "DialogTwin_Anna", id = 51 })) p = run({ "forward" }, 900, { far_ }) assert(#M.still.bodies == 1 and p.y > 2900.6, "the person behind a copy is in the way") meet()
choose("cameraSpeed", 100)
p = run({ "forward" }, 60, { { x = 2900, y = 2900.01, z = 100, n = { x = 0, y = 1, z = 0 } } }) assert(p.y > 2900.9, "the way out is closed")

-- turning
for _, speed in ipairs({ 100, 0 }) do choose("cameraSpeed", speed) M.still.yaw = 0 press("still_yaw", "always", 100) frame(1) local first = M.still.yaw frame(120) near(M.still.yaw, -0.2 * M.SpeedOf(speed), "turn") assert(speed == 100 and first == M.still.yaw or speed < 100 and math.abs(first) < 0.2 * math.abs(M.still.yaw), "turn at once") end
press("still_pitch", "always", -1e6) frame(200) near(M.still.pitch, 1.5, "the end of the tilt")

-- the lamp
choose("tipLight", 50) assert(#lamps == 1 and lamps[1].flag == ENTITY_FLAG_NO_SAVE) choose("tipLight", 100) assert(#lamps == 1) choose("tipLight", 0) assert(#lamps == 0) choose("tipLight", 30)
-- distances under 20 cm belong to the probe alone
local function seen() local all, value = {}, 0 repeat all[value] = true value = M.NextFocus(value, 1) until value == 0 return all end
assert(not seen()[9] and not seen()[12] and seen()[13]) choose("lens", PROBE) assert(seen()[9] and seen()[12])
press("still") clean("after the frozen scene")

-- photo mode
local function enter() active = "photo" fx.Dof_Active, fx.Dof_CenterWeight = 1, 7 frame(3) end
local function leave() active = "player" fx.Dof_Active, fx.Dof_CenterWeight = 0, 0 frame(3) end
M.Rig().tipLight = 0
enter() assert(M.photo and M.last.lens == PROBE)
near(cv.wh_pl_NearZ, 0.005, "near end of photo mode") 
local slow = 0.1 * M.RigFactor()
M.SetRig("cameraSpeed", 45) frame(1) slow = 0.1 * M.RigFactor() near(cv.i_mouse_sensitivity, M.RigFactor(), "mouse") near(cv.wh_photomode_CameraBaseSpeed, slow, "the whole speed before a key goes down")
for _ = 1, 60 do cam.p = { x = cam.p.x + 0.001, y = cam.p.y, z = cam.p.z } frame(1) near(cv.wh_photomode_CameraBaseSpeed, slow, "speed of photo mode") end
M.panel.isOpen = true frame(1) near(cv.i_mouse_sensitivity, 1, "the pointer of the menu") M.panel.isOpen = false frame(1) near(cv.i_mouse_sensitivity, M.RigFactor(), "mouse again")
M.SetRig("cameraSpeed", 0) for _ = 1, 120 do cam.p = { x = cam.p.x + 0.001, y = cam.p.y, z = cam.p.z } frame(1) end near(math.floor(1000 * cv.wh_photomode_CameraBaseSpeed * 9 / 60 / 2 ^ -12 + 0.5), 4000, "steps too short for a straight way") near(cv.i_mouse_sensitivity, 0.02, "the slowest turn")
M.SetRig("cameraSpeed", 100) frame(1) near(cv.wh_photomode_CameraBaseSpeed, 0.1, "full speed") writes = {} frame(10) assert(not writes.wh_photomode_CameraBaseSpeed and not writes.i_mouse_sensitivity, "full speed is written")
M.SetRig("cameraSpeed", 10) frame(2) leave() clean("after photo mode")

-- a dialogue: the angle of its camera cannot be changed, but its near end can. Another angle is drawn by the view of the mod
player.talk(true) look() fx.Dof_User_Active, fx.Dof_User_FocusDistance, fx.Dof_User_FocusRange, fx.Dof_User_BlurAmount = 1, 3, 8, 0.6 frame(3) press("still") frame(2) assert(M.still.shot and M.still.isShotAngle)
M.last.lens = PROBE frame(2) strange = 0 press("still_forward") frame(4) press("still_forward", "release", 0) frame(60) near(cam.near, 0.005, "near end in a dialogue") near(math.deg(cam.fov), 25, "its angle") assert(strange <= 2, strange)
choose("zoom", 40) frame(60) near(cam.near, 0.25, "the view of the mod in a dialogue") assert(active == "own") choose("zoom", 0) frame(60) near(cam.near, 0.005, "near end again")
planes = { { x = 2900, y = 2900.02, z = 100, n = { x = 0, y = -1, z = 0 } } } goto_(2900, 2900, 100) M.still.from, M.still.flown, M.still.yaw, M.still.pitch = { x = 2900, y = 2900, z = 100 }, { x = 0, y = 0, z = 0 }, 0, 0 frame(2)
choose("zoom", -80) for _ = 1, 60 do frame(1) assert(cam.near < 0.1 or cam.p.y < 2899.8, "cut open while the angle changes") end near(cam.near, 0.25, "near end of a wide angle") assert(M.still.p.y < 2899.78 and M.still.p.y > 2899.4, "the camera does not step back " .. M.still.p.y - 2900) choose("zoom", -100) frame(60) local back = M.still.p.y choose("zoom", 0) frame(60) near(cam.near, 0.005, "near end after a wide angle") near(M.still.p.y, 2900, "the camera does not return")
choose("zoom", -80) frame(60) press("still_right") frame(20) press("still_right", "release", 0) choose("zoom", 0) frame(60) assert(M.still.p.y < 2899.8 and M.still.p.x > 2900, "a moved camera is taken back") planes = {} press("still") frame(2) near(math.deg(cam.fov), 25, "the dialogue goes on")
player.talk(false) fx.Dof_User_Active = 0 M.scene.lens = SCRIPT frame(3) clean("after the dialogue")
-- a level that ends in the middle
press("still") frame(20) M:OnUnloadStart() M:OnGameplayStarted() clean("after a load")
-- the photo of the probe and its blur: millimetres deep, sharp from edge to edge without a focus
near(Lens.blurStrength(53.13, 8, 1), 0.003, "blur of 24 mm at T8") print("the probe is right")
