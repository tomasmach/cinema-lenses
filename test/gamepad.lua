-- gamepad.lua HERE LANGUAGE sdr|hdr x : the mod with a gamepad alone, in photo mode, in running and frozen scenes, in a picture frozen while playing and while playing
local items, hints = {}, {}
ALONE = function(element, name, a, b, c, d)
	if element == "CinemaLensesHands" then return name == "IsReady" and "1" or nil end
	if element == "CinemaLensesPanel" then
		if name == "ClearKeys" then hints = {} elseif name == "AddKey" then hints[#hints + 1] = "key " .. a elseif name == "AddButtons" then hints[#hints + 1] = a end
		return name == "IsReady" and "1" or nil
	end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d } elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {}
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
local ONLY = arg[5]
ALONE_RUN = function(c, game, visible, clips, maps, cv, fx, engine, X)
	local M = CinemaLenses
	local P = M.panel
	cv.i_mouse_sensitivity, cv.wh_photomode_CameraBaseSpeed = 0.7, 0.1
	fx.clr_VisualArtifacts_ColorTint = { x = 1, y = 1, z = 1 }
	local device = 2
	local function down(button) PAD.set(button, true, device) end
	local function up(button) PAD.set(button, false, device) end
	local function tap(button, frames) down(button) c.frame(frames or 4) up(button) c.frame(4) end
	local function push(name, value) PAD.stick(name, value, device == 16 and 4 or device) end
	local function shown() return table.concat(hints, " | ") end
	local GAME_MAPS = { play = { "player", "photomode_enable" }, talk = { "dialog" }, film = { "cutscene" } }
	local function world(name)
		for _, list in pairs(GAME_MAPS) do for _, map in ipairs(list) do maps[map] = nil end end
		for _, map in ipairs(GAME_MAPS[name]) do maps[map] = true end
		X.next(name)
		P.tabName, P.chosen, P.part = "lens", {}, {}
		if name == "talk" then X.blurred, X.metres, X.shotFov = true, 3, 25 fx.Dof_User_Active, fx.Dof_User_FocusDistance, fx.Dof_User_FocusRange, fx.Dof_User_BlurAmount = 1, 3, 3, 0.8 end
		if name == "film" then X.blurred, X.metres = true, 3 end
		X.people, X.planes = {}, { { x = 0, y = 2990, z = 0, n = { x = 0, y = -1, z = 0 } } }
		c.frame(30)
		PAD.got, PAD.orphans, PAD.down = {}, {}, {}
	end
	local function asBefore(what)
		c.frame(90)
		assert(#PAD.orphans == 0, what .. ": the game gets the end of a press it has not seen: " .. table.concat(PAD.orphans, " "))
		assert(next(PAD.down) == nil, what .. ": the game believes that " .. tostring(next(PAD.down)) .. " is held")
		assert(next(M.pad.down) == nil and next(M.pad.axis) == nil, what .. ": a button stays held")
		assert(not maps.cinema_lenses_still_move and cv.t_Scale == 1 and X.sound == 0, what .. ": something still stands")
	end
	local function value(key) for _, row in ipairs(P.rows) do if row.key == key then return M.last[key] end end error("no row " .. key) end
	local function choose(key) for _ = 1, 12 do if P.rows[P.row].key == key then return end tap("down") end error("no row " .. key) end
	local XBOX_PHOTO = "xi_shoulderl xi_shoulderr | xi_y | xi_y | xi_x | xi_a | xi_b"
	local tests = {}

	function tests.photo()
		world("play")
		for _, code in ipairs({ 2, 4, 16 }) do
			device = code
			c.enter() c.frame(3)
			tap("start") c.frame(5)
			assert(P.isOpen and visible.CinemaLensesPanel, "Start does not open the menu")
			assert(shown() == (code == 2 and XBOX_PHOTO or "pad_l1 pad_r1 | pad_triangle | pad_triangle | pad_square | pad_cross | pad_circle"), "hints: " .. shown())
			assert(P.tabName == "lens") tap("rb") assert(P.tabName == "drawing") tap("lb") assert(P.tabName == "lens")
			choose("tstop")
			local before = M.last.tstop
			tap("right") assert(M.last.tstop == before + 1, "right does not change the row") tap("left") assert(M.last.tstop == before, "left does not change it back")
			down("right") c.frame(60) up("right") c.frame(3) local after = M.last.tstop assert(after ~= before + 1, "a held button does not repeat") c.frame(60) assert(M.last.tstop == after, "a released button repeats")
			tap("rb") local other = P.tabName tap("down") tap("right") tap("right") tap("lb")
			tap("y") assert(M.last.tstop == M.photoUsual.tstop, "Y does not reset the tab")
			M.last.swirl = M.photoUsual.swirl cv[X.lens] = cv[X.lens]
			choose("tstop") tap("right") tap("rb") assert(P.tabName == other)
			down("y") c.frame(20) assert(M.last.tstop ~= M.photoUsual.tstop, "a short Y resets other tabs") c.frame(40) up("y") c.frame(3) assert(M.last.tstop == M.photoUsual.tstop, "a held Y does not reset everything")
			tap("lb")
			c.down("Down") c.up("Down") c.frame(3) assert(hints[1] == "key Q / E", "the keyboard does not bring its hints back: " .. shown())
			tap("up") assert(hints[1] ~= "key Q / E", "the gamepad does not bring its hints back")
			local taken = #game.shots c.down("e") c.frame(1) c.up("e") c.frame(20) assert(#game.shots == taken and visible.CinemaLensesPanel, "the first key after the gamepad takes a photo") tap("lb")
			tap("x") c.frame(60) assert(not visible.CinemaLensesPanel, "X does not hide the menu") tap("a") assert(game.shots[#game.shots] == "clean", "no clean photo")
			c.frame(60) tap("x") c.frame(60) assert(visible.CinemaLensesPanel, "X does not bring the menu back")
			local shots = #game.shots tap("a") assert(#game.shots == shots + 1 and game.shots[#game.shots] == "clean", "A in the menu does not take a clean photo") c.frame(80) assert(visible.CinemaLensesPanel, "the menu does not come back after a photo")
			down("a") c.frame(90) up("a") assert(game.shots[#game.shots] == "clean", "a long press photographs the menu") c.frame(80) assert(visible.CinemaLensesPanel)
			tap("b") c.frame(20) assert(not visible.CinemaLensesPanel and game.photo and maps.photomode_camera, "B does not give the camera back")
			tap("start") c.frame(20) assert(visible.CinemaLensesPanel and not maps.photomode_camera, "Start does not bring the menu back")
			tap("start") c.frame(20) assert(not P.isOpen and not game.menu and maps.photomode_camera, "Start does not close the menu")
			tap("b") c.frame(10) assert(not game.photo, "B does not end photo mode")
			asBefore("photo mode " .. code)
		end
		device = 2
	end

	function tests.cursor()
		world("play") c.enter() c.frame(3) tap("start") c.frame(5)
		local row = P.row
		PAD.fire("CinemaLensesPanel", "OnPanel", { [0] = "row", [1] = row + 2, [2] = 0 }) c.frame(3)
		assert(P.row == row, "the cursor that the left stick moves chooses a row")
		c.event("CinemaLensesPanel", "OnPanel", "row", row + 2, 0) c.frame(3) assert(P.row == row + 3, "the mouse does not choose a row") c.frame(20)
		tap("start") c.frame(5) tap("b") c.frame(5) assert(not game.photo)
	end

	function tests.scenes()
		for _, name in ipairs({ "talk", "film" }) do
			for _, code in ipairs({ 2, 4 }) do
				device = code
				world(name) M.SetStrength(2) c.frame(3)
				assert(M.shot and maps["cinema_lenses_pad_" .. name] and not maps["cinema_lenses_pad_" .. (name == "talk" and "film" or "talk")], name .. ": the map of the scene")
				for _, step in ipairs({ { "rb", 3 }, { "rb", 4 }, { "rb", 2 }, { "lb", 1 }, { "lb", 0 }, { "lb", 1 }, { "rb", 2 } }) do tap(step[1]) assert(M.strength.scene == step[2], name .. ": " .. step[1] .. " gives " .. M.strength.scene) end
				for _, cover in ipairs({ "shop", "menu", "loading", "fader" }) do
					maps[cover] = true
					if name == "talk" or cover ~= "shop" then tap("rb") tap("x") assert(M.strength.scene == 2 and not M.still, name .. ": the mod takes the buttons of " .. cover) end
					maps[cover] = nil
				end
				for _, help in ipairs({ "help_dialog", "close_tutorial" }) do
					maps[help] = true
					for _, button in ipairs({ "x", "lb", "rb" }) do local list = PAD.given(maps, PAD.raw[code][button]) assert(#list == 1 and list[1] == "cinema_lenses_pad_" .. button, button .. " belongs to " .. help .. " too") end
					PAD.got = {} tap("view") assert(not M.still and (name == "film" or #PAD.got == 2), name .. ": the help of the game loses its button")
					maps[help] = nil
				end
				PAD.got, PAD.orphans, PAD.down = {}, {}, {}
				down("x") c.frame(5) assert(not M.still, "frozen before the button is released") up("x") c.frame(3) assert(M.still and cv.t_Scale == 0, name .. ": X does not freeze")
				c.frame(20) assert(M.still, "the same press ends it")
				local got = #PAD.got
				tap("rb") assert(M.strength.scene == 3) tap("lb") assert(M.strength.scene == 1) tap("rb") assert(M.strength.scene == 2)
				local p, yaw = { x = M.still.p.x, y = M.still.p.y, z = M.still.p.z }, M.still.yaw
				push("movey", 0.05) c.frame(10) assert(not M.still.stick, "a resting stick moves the camera")
				push("movey", 1) c.frame(60) push("movey", 0) c.frame(3) local far = M.still.p.y - p.y assert(far > 0.5 and far < 1.3, name .. ": the stick flies " .. far)
				local q = M.still.p.y c.frame(30) assert(M.still.p.y == q, "the camera flies on")
				push("movey", -0.5) c.frame(30) push("movey", 0) c.frame(3) assert(M.still.p.y < q and q - M.still.p.y < 0.35, "half a stick is not slower")
				push("lookx", 1) c.frame(20) push("lookx", 0) c.frame(3) assert(M.still.yaw < yaw - 0.1, "the right stick does not turn right") yaw = M.still.yaw c.frame(20) assert(M.still.yaw == yaw, "the camera turns on")
				local pitch = M.still.pitch push("looky", 1) c.frame(20) push("looky", 0) c.frame(3) assert(M.still.pitch > pitch, "the right stick does not look up")
				cv.wh_cl_invertControllerVertical = 1 pitch = M.still.pitch push("looky", 1) c.frame(10) push("looky", 0) c.frame(3) assert(M.still.pitch < pitch, "the inverted stick of the player is not respected") cv.wh_cl_invertControllerVertical = 0
				local z = M.still.p.z down("lt") c.frame(20) up("lt") c.frame(3) assert(M.still.p.z > z, "LT does not rise") z = M.still.p.z down("rt") c.frame(20) up("rt") c.frame(3) assert(M.still.p.z < z, "RT does not sink")
				local x = M.still.p.x push("movex", 1) c.frame(10) local slow = M.still.p.x - x tap("l3", 1) x = M.still.p.x c.frame(10) local fast = M.still.p.x - x push("movex", 0) c.frame(3) assert(math.abs(fast) > 2 * math.abs(slow) and not M.still.isSprinting, "L3 does not speed up")
				local focus = M.last.focus tap("up") assert(M.last.focus ~= focus, "the cross does not focus") tap("down") assert(M.last.focus == focus, "the cross does not focus back")
				down("up") c.frame(3) tap("start") c.frame(3) local lens = M.last.lens c.frame(60) up("up") c.frame(60) assert(M.last.lens == lens, "a held cross changes a row of the menu that opens")
				down("right") c.frame(60) up("right") c.frame(3) assert(not M.still.pressed, "the cross stays held in the menu") lens = M.last.lens c.frame(60) assert(M.last.lens == lens, "the row runs on") tap("y")
				assert(M.still.menu == M.menus.panel and visible.CinemaLensesPanel, name .. ": no menu") focus = M.last.focus c.frame(60) assert(M.last.focus == focus, "the focus runs on under the menu")
				assert(shown() == (code == 2 and "xi_shoulderl xi_shoulderr | xi_y | xi_y | xi_x | xi_b" or "pad_l1 pad_r1 | pad_triangle | pad_triangle | pad_square | pad_circle"), "hints: " .. shown())
				local strength = M.strength.scene tap("rb") assert(P.tabName == "drawing" and M.strength.scene == strength, "RB in the menu") tap("lb") assert(P.tabName == "lens")
				choose("tstop") local stop = M.last.tstop tap("right") assert(M.last.tstop ~= stop) tap("y") assert(M.last.tstop == M.sceneUsual.tstop, "Y")
				tap("right") tap("rb") down("y") c.frame(60) up("y") c.frame(3) assert(M.last.tstop == M.sceneUsual.tstop, "a held Y") tap("lb")
				choose("scene") tap("right") assert(M.strength.scene == 3, "the strength has no row") tap("left") assert(M.strength.scene == 2)
				q = M.still.p.y push("movey", 1) c.frame(10) push("movey", 0) c.frame(3) assert(M.still.p.y ~= q, "the stick does not fly under the menu")
				tap("x") assert(not M.still.menu and M.still) tap("start") assert(M.still.menu)
				down("b") c.frame(3) up("b") c.frame(10) assert(M.still and not M.still.menu, "B does not only close the menu")
				maps.fader = true tap("start") assert(M.still.menu, "a fade takes the buttons") tap("b") maps.fader = nil
				assert(#PAD.got == got, name .. ": the game hears a button in a frozen scene: " .. tostring(PAD.got[#PAD.got]))
				tap("b")
				assert(not M.still, name .. ": the scene does not go on") asBefore(name)
				assert(maps["cinema_lenses_pad_" .. name], "the map of the scene is lost")
				tap("x") push("movey", 1) down("lt") c.frame(5) c.down("F3") c.frame(5) up("lt") push("movey", 0) assert(not M.still) PAD.orphans = {} c.frame(30)
				tap("x") c.frame(5) assert(not next(M.still.held) and not M.still.stick, "held from the last pause") tap("b") asBefore(name .. " with held buttons")
			end
		end
		device = 2 world("play") assert(not maps.cinema_lenses_pad_talk and not maps.cinema_lenses_pad_film, "the maps of the scenes stay on")
	end

	function tests.play()
		for _, code in ipairs({ 2, 4 }) do
			device = code world("play")
			local strength = M.strength.scene
			for button, key in pairs(PAD.raw[code]) do
				for _, action in ipairs(PAD.given(maps, key)) do assert(not action:find("cinema_lenses"), button .. " belongs to the mod while playing") end
				tap(button)
			end
			assert(not M.still and M.strength.scene == strength and #PAD.got > 10) asBefore("playing")
			for _, how in ipairs({ "b", "F3" }) do
				c.down("F3") c.frame(5) assert(M.still and not M.still.shot) PAD.got, PAD.orphans = {}, {}
				tap("rb") assert(M.compared ~= 0, "RB does not compare") tap("rb") tap("rb")
				push("movex", 1) c.frame(20) push("movex", 0) c.frame(3) tap("start") tap("rb") tap("start") assert(#PAD.got == 0)
				if how == "F3" then c.down("F3") c.frame(5) else tap(how) end
				assert(not M.still, how .. " does not end the pause") assert(#PAD.got == 0, "the game gets " .. table.concat(PAD.got, " ")) asBefore("a pause while playing")
			end
		end
		device = 2
	end

	function tests.windows()
		world("talk") tap("x") tap("start") for _ = 1, 3 do tap("rb") end
		assert(P.tabName == "windows")
		local wanted = { window_x = true, window_y = true, window_width = true, window_height = true, window_rotation = true, window_feather = true }
		for _ = 1, 12 do if P.rows[P.row].isPicker then break end tap("down") end
		assert(P.rows[P.row].isPicker, "the parts cannot be chosen") tap("right")
		for _, row in ipairs(P.rows) do wanted[row.key or ""] = nil end
		assert(next(wanted) == nil, "without a mouse there is no row for " .. tostring(next(wanted)))
		choose("window_width") local width = M.windows[M.window].width tap("right") assert(M.windows[M.window].width ~= width, "the window does not grow")
		tap("start") tap("b") asBefore("windows")
	end

	function tests.load()
		world("film") tap("x") down("lt") c.frame(3) c.load() up("lt") PAD.orphans = {} c.frame(30) assert(not M.still) asBefore("a loaded game") assert(maps.cinema_lenses_pad_film, "no buttons after loading") world("play")
	end

	c.frame(5)
	for name, test in pairs(tests) do if not ONLY or ONLY == name then test() print("ok " .. name) end end
end
dofile(arg[1] .. "/host_x.lua")
