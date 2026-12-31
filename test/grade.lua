-- grade.lua HERE LANGUAGE sdr|hdr x : the colour profile and the split tone. What reaches the shader, that nothing else moves, and that nothing stays
local items = {}
ALONE = function(element, name, a, b, c, d, e, f)
	if element == "CinemaLensesPanel" then return name == "IsReady" and "1" or nil end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d } elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {}
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
local TINT = "clr_VisualArtifacts_ColorTint"
ALONE_RUN = function(c, game, visible, clips, maps, cv, fx)
	local M = CinemaLenses; local P = M.panel
	local ROW = { grade = "g_fraglimit", gradeStrength = "g_roundlimit", splitTone = "g_suddendeathtime" }
	local OWN = { x = 1, y = 1, z = 1 }
	fx[TINT] = { x = 1, y = 1, z = 1 }
	local function key(k) c.down(k) c.frame(3) c.up(k) c.frame(5) end
	local function code() local t = fx[TINT] return (t.x - 1) * 2 ^ 20, (t.y - 1) * 2 ^ 20, (t.z - 1) * 2 ^ 20 end
	local function sent(a, b, d, what) local x, y, z = code() assert(x == 64 + a and y == b and z == 100 + d, what .. ": " .. x .. " " .. y .. " " .. z) end
	local function own(what) local t = fx[TINT] assert(t.x == OWN.x and t.y == OWN.y and t.z == OWN.z, "the tint is not neutral: " .. what) end
	local function put(values) for k, v in pairs(values) do cv[ROW[k]] = v end c.frame(2) end
	local function copy() local t = {} for n, from in pairs({ c = cv, f = fx }) do for k, v in pairs(from) do if type(v) == "number" then t[n .. k] = v end end end return t end
	local function differ(a, b) local list = {} for k, v in pairs(a) do if math.abs(v - (b[k] or 0)) > 1e-9 then list[#list + 1] = k end end for k in pairs(b) do if a[k] == nil and b[k] ~= 0 then list[#list + 1] = k end end table.sort(list) return table.concat(list, " ") end
	local PASS = "fFilterArtifacts_GrainTile fVisualArtifacts_Interlacing"
	c.frame(5) local before = copy()
	c.enter() c.frame(3) own("photo mode without a profile")
	for lens = 0, 5 do
		cv.v_profileMovement = lens c.frame(30) local plain = copy()
		put({ grade = 1 }) sent(1, 100, 0, "a profile") local graded = copy()
		assert(fx.FilterArtifacts_GrainTile == 4096, "the pass has a wrong tile with lens " .. lens)
		local moved = differ(plain, graded)
		assert(moved == "cg_fraglimit " .. PASS and fx.VisualArtifacts_Interlacing == 0.02, "lens " .. lens .. " moves " .. moved)
		put({ gradeStrength = 0 }) own("strength 0") assert(differ(plain, copy()) == "cg_fraglimit cg_roundlimit", "strength 0 leaves " .. differ(plain, copy()))
		put({ splitTone = -100 }) sent(0, 0, -100, "split tone at strength 0")
		put({ gradeStrength = 35, splitTone = 55 }) sent(1, 35, 55, "both")
		put({ grade = 0 }) sent(0, 0, 55, "split tone alone")
		put({ grade = 0, gradeStrength = 100, splitTone = 0 }) own("back at the start") assert(differ(plain, copy()) == "", "left with lens " .. lens .. ": " .. differ(plain, copy()))
	end
	-- four windows at once: their numbers stay as they were
	cv.v_profileMovement = 2
	for n = 1, 4 do M.window = n M.SetWindow("shape", n - 1, M.last) end M.ShowWindow(M.last) c.frame(200) local windows = copy()
	assert(fx.FilterArtifacts_GrainTile < -4096)
	put({ grade = 10, splitTone = -20 }) sent(10, 100, -20, "beside four windows") assert(differ(windows, copy()) == "cg_fraglimit cg_suddendeathtime", "windows move: " .. differ(windows, copy()))
	put({ grade = 0, splitTone = 0 }) assert(differ(windows, copy()) == "")
	M.ClearWindows() M.ShowWindow(M.last) c.frame(5)
	-- R in the tab and T
	for _, way in ipairs({ "r", "t" }) do
		put({ grade = 4, gradeStrength = 60, splitTone = 30 }) key("m") c.frame(5) assert(visible.CinemaLensesPanel)
		for i, tab in ipairs(P.tabs) do P.ChooseTab(i) if P.tabName == "picture" then break end end assert(P.tabName == "picture")
		if way == "t" then P.ChooseTab(1) end
		key(way) c.frame(5) own("after " .. way) assert(cv.g_fraglimit == 0 and cv.g_roundlimit == 100 and cv.g_suddendeathtime == 0) key("m") c.frame(5)
	end
	-- the choice stays for the next photo, the game gets everything back between them
	put({ grade = 3, gradeStrength = 80, splitTone = 10 }) c.leave() c.frame(5) own("after photo mode") assert(cv.g_fraglimit == 0 and cv.g_roundlimit == 0 and cv.g_suddendeathtime == 0, "a variable of the rows stays")
	assert(fx.VisualArtifacts_Interlacing == 0 and (fx.FilterArtifacts_GrainTile or 0) < 1024)
	c.frame(300) own("playing") c.enter() c.frame(5) sent(3, 80, 10, "the next photo") c.leave() c.frame(5) own("after the second photo")
	-- a frozen scene outside of a shot shares the photo, a level that goes away gives the tint back
	c.down("F3") c.frame(5) assert(M.still) sent(3, 80, 10, "a frozen scene") c.down("F4") c.frame(5) sent(3, 80, 10, "the comparison") c.down("F4") c.frame(5) sent(3, 80, 10, "the comparison without blur") c.down("F4") c.frame(5)
	c.down("F1") c.frame(20) c.down("t") c.frame(5) own("T in a frozen scene") c.down("F1") c.frame(5) M.last.grade = 5 c.frame(3) sent(5, 100, 0, "again") c.load() own("after a load") c.frame(5)
	-- a frozen shot has its own choice, needs no lens for it, and the running shot stays as it was
	M.last.grade = 0 fx.Dof_User_Active = 1 fx.Dof_User_FocusDistance = 3 fx.Dof_User_FocusRange = 6 fx.Dof_User_BlurAmount = 1 local head = player.actor.GetHeadPos player.actor.GetHeadPos = function() return { x = 9, y = 0, z = 0 } end c.frame(5)
	assert(M.shot, "no shot") own("a running shot") M.strength.scene = 0 c.frame(3) c.down("F3") c.frame(5) assert(M.still and M.still.shot) c.down("F1") c.frame(10)
	for i in ipairs(P.tabs) do P.ChooseTab(i) if P.tabName == "picture" then break end end
	for i, r in ipairs(P.rows) do if r.key == "grade" then P.Choose(i) end end c.down("Right") c.frame(5) c.up("Right") c.frame(5)
	sent(1, 100, 0, "a frozen shot") assert(M.strength.scene == 0, "a profile switches the lens on") assert(M.last == M.scene and M.still.photo.last.grade == 0)
	c.down("F3") c.frame(1) own("the shot goes on") c.frame(30) own("the running shot") fx.Dof_User_Active = 0 player.actor.GetHeadPos = head c.frame(10)
	-- shaders of another version: nothing is sent
	local problem = M.ShaderProblem M.ShaderProblem = function() return "@ui_lens_old_shaders" end M.last.grade = 2 c.enter() c.frame(5) own("without our shaders") c.leave() M.ShaderProblem = problem c.frame(5)
	assert(not M.lastError, M.lastError) print("colour profile: all right")
end
dofile(arg[1] .. "/host.lua")
