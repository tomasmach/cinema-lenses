-- photo.lua HERE LANGUAGE sdr|hdr x : what a photo begins with and returns to, and that neither the scenes nor a picture frozen while playing take it over
local items, selected = {}, nil
ALONE = function(element, name, a, b, c, d, e, f)
	if element == "CinemaLensesPanel" or element == "CinemaLensesHands" then return name == "IsReady" and "1" or nil end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d, min = e, max = f }
	elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {} elseif name == "SelectButton" then selected = a
	elseif name == "SetChoice" and items[a] then items[a].v = c elseif name == "SetValue" and items[a] then items[a].v = math.max(items[a].min, math.min(items[a].max, c))
	elseif name == "SetInput" and items[selected] then local i = items[selected]; i.v = i.v + (i.max - i.min) / 20 COMMANDS.event("Menu", "OnInteractiveValue", selected, i.v)
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
ALONE_RUN = function(c, game, visible, clips, maps, cv, fx, engine)
	COMMANDS = c
	local M = CinemaLenses; local P = M.panel
	local W21, GRID, FOV = 5, "wh_ui_photomodeGrid", 2 * math.deg(math.atan(12 / 21))
	local C, Lens
	for i = 1, 60 do local k, v = debug.getupvalue(M.ReadMenu, i); if k == "C" then C = v end end
	for i = 1, 60 do local k, v = debug.getupvalue(M.Modifiers, i); if k == "Lens" then Lens = v end end
	local function key(k) c.down(k) c.frame(3) c.up(k) c.frame(20) end
	local function row(k) for i, r in ipairs(P.rows) do if r.key == k then return i - 1, r end end error("no row " .. k) end
	local function tab(name) for i = 1, #P.tabs do c.event("CinemaLensesPanel", "OnPanel", "tab", i - 1) c.frame(2) if P.tabName == name then return end end error(name) end
	local function part(n) for i, r in ipairs(P.rows) do if r.isPicker then c.event("CinemaLensesPanel", "OnPanel", "part", i - 1, n) c.frame(2) return end end end
	local function step(k, by) c.event("CinemaLensesPanel", "OnPanel", "step", row(k), by or 1) c.frame(3) end
	local function photo(menu) c.enter() c.frame(3) if menu then key("m") c.frame(10) assert(visible.CinemaLensesPanel) end end
	local function leave(menu) if menu then key("m") end key("Escape") assert(not game.photo) c.frame(10) end
	local function fresh(what)
		local l = M.last
		assert(l.lens == 2 and l.focal == W21 and l.flareOn == 0 and l.halation == 0 and cv[GRID] == 0, what .. ": lens " .. l.lens .. " focal " .. l.focal .. " flares " .. l.flareOn .. " halation " .. l.halation .. " grid " .. cv[GRID])
		assert(M.Modifiers(l).flareGain == 0 and M.Modifiers(l).flare.halation == 0, what .. ": something glows")
		assert(math.abs(M.cameraFov - FOV) < 60, what)
	end
	local function near(a, b, what) assert(math.abs(a - b) < 1e-3, what .. ": " .. a .. " and " .. b) end
	--- the camera without what the barrel distortion opens it by
	local function angle() return M.ScaleFov(cv.wh_photomode_CameraFoV, 1 / M.fovScale) end
	assert(M.scene.focal == 0 and M.scene.flareOn == 0 and M.scene.halation == 0, "the scenes have the angle of the photo")
	assert(Lens.flareSliders.halation.default ~= 0, "the slider of the halation has another meaning")
	photo(true) fresh("the first photo") near(angle(), FOV, "the first photo is not at 21 mm") leave(true)
	photo() fresh("the second photo") leave()
	-- another lens and back
	photo(true) tab("lens")
	for lens, millimetres in pairs({ [3] = 75, [4] = 58 }) do
		c.event("CinemaLensesPanel", "OnPanel", "row", row("lens")) while M.last.lens ~= lens do step("lens") end
		assert(M.last.focal == 0) near(angle(), 2 * math.deg(math.atan(12 / millimetres)), "a lens is not at its own focal length")
	end
	for _, k in ipairs({ "r", "t" }) do
		step("lens") assert(M.last.focal == 0) key(k) fresh(k .. " after another lens") near(angle(), FOV, k)
		step("lens") for _ = 1, W21 do step("focal") end assert(M.last.focal == W21 and M.last.lens ~= 2) key(k) fresh(k .. " after another lens at 21 mm")
		step("focal") key(k) fresh(k .. " after another focal length")
	end
	-- every row that shapes the flares switches them on, the reset and the switch itself do not
	tab("flares") local flareRows = 0
	for p = 0, 3 do
		part(p)
		for _, r in ipairs(P.rows) do
			if r.key and r.key ~= "flareOn" then
				flareRows = flareRows + 1
				step(r.key) assert(M.last.flareOn == 1 and cv[C.flareOn.cvar] == 1, "the row " .. r.key .. " stays dead")
				step("flareOn") assert(M.last.flareOn == 0, "the switch does not switch off") c.frame(30) assert(M.last.flareOn == 0)
				local isTab = flareRows % 2 == 0 key(isTab and "r" or "t") tab("flares") part(p) fresh("a reset after " .. r.key)
			end
		end
	end
	assert(flareRows >= 20, flareRows)
	tab("drawing") step("halation") assert(M.last.halation > 0 and M.last.flareOn == 0, "the halation switches the flares on") key("r") fresh("R on the drawing")
	-- the grid that the player has switched on stays on until T or R
	tab("format") for i, r in ipairs(P.rows) do if r.cvar == GRID then c.event("CinemaLensesPanel", "OnPanel", "step", i - 1, 1) c.frame(3) end end assert(cv[GRID] == 1)
	leave(true) photo(true) assert(cv[GRID] == 1, "the next photo forgets the grid") tab("format") key("r") assert(cv[GRID] == 0) leave(true) photo(true) fresh("after R on the grid")
	-- the page of the game itself, when the panel is out of order
	leave(true) c.dead("1") P.isBroken = true local ready = ALONE ALONE = function(e, n, ...) if e == "CinemaLensesPanel" then return nil end return ready(e, n, ...) end
	c.enter() c.frame(3) key("m") c.frame(10) assert(not P.isOpen) fresh("the page of the game")
	cv[C.lens.cvar] = 4 c.frame(3) assert(M.last.focal == 0) cv[C.flareX.cvar] = 20 c.frame(3) assert(M.last.flareOn == 1) key("r") c.frame(5) fresh("R on the page of the game")
	leave(true) ALONE = ready c.dead("0")
	-- a picture frozen while playing has the look of the photo and the angle of the view
	key("F3") key("F1") c.frame(5) assert(M.still and not M.still.shot)
	local l = M.last assert(l.lens == 2 and l.focal == 0 and l.flareOn == 0 and l.halation == 0 and M.still.game[GRID] == 0) near(M.StillFov(M.StillLook()), math.deg(1), "the frozen view has another angle")
	key("t") l = M.last assert(l.focal == 0 and l.halation == 0 and l.flareOn == 0) near(M.StillFov(M.StillLook()), math.deg(1), "T moves the frozen view")
	tab("flares") part(0) step("streak") assert(M.last.flareOn == 1) key("t") tab("lens") key("F3") c.frame(5) photo() fresh("a photo after a pause") leave()
	key("F3") key("F1") tab("lens") step("focal") assert(M.last.focal == 1) near(M.StillFov(M.StillLook()), 2 * math.deg(math.atan(12 / 8)), "the row of the focal length") key("F3") photo() assert(M.last.focal == 1) M.hasReset = true key("m") key("t") fresh("T") leave(true)
	key("F3") key("F1") tab("lens") step("lens") assert(M.last.focal == 0) key("F3") photo() assert(M.last.focal == 0 and M.last.lens == 3, "another lens in the pause") key("m") key("t") leave(true)
	assert(not M.lastError, M.lastError) print("the photo begins and returns as it should, " .. flareRows .. " rows of flares")
end
dofile(arg[1] .. "/host.lua")
