-- keep.lua HERE LANGUAGE sdr|hdr x : photo mode keeps the rows of the engine that were changed. A later visit shows them, R and T return the values of the game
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
	local function up(n) for _, f in ipairs({ P.Reset, P.Lamps, P.Refresh, P.Fill }) do for i = 1, 80 do local k, v = debug.getupvalue(f, i); if k == n then return v end end end end
	local TABS, read, usual, write = up("TABS"), up("read"), up("usual"), up("write")
	local function key(k) c.down(k) c.frame(3) c.up(k) c.frame(20) end
	local rows, rig = {}, nil
	for _, t in ipairs(TABS) do for _, r in ipairs(t.rows) do if r.place then rows[#rows + 1] = r elseif r.isRig then rig = r end end end
	assert(#rows == 11 and rig, #rows)
	local function visit(act) c.enter() c.frame(3) key("m") c.frame(10) assert(visible.CinemaLensesPanel) act() c.frame(5) key("m") key("Escape") assert(not game.photo) c.frame(10) end
	local function same(a, b, what) assert(math.abs(a - b) < 1e-3, what .. ": " .. a .. " and " .. b) end
	local own, changed = {}, {}
	visit(function() for i, r in ipairs(rows) do own[i] = read(r) same(usual(r), own[i], "first visit " .. i) end end)
	local lit = read(rig)
	-- the game changes them with the time of day while nobody has touched them
	for name, v in pairs(engine) do engine[name] = v + 0.05 end
	visit(function() for i, r in ipairs(rows) do assert(math.abs(read(r) - own[i]) > 0.01) own[i] = read(r) same(usual(r), own[i], "another hour " .. i) end end)
	for _, way in ipairs({ "r", "t" }) do for again = 1, 2 do
		visit(function() for i, r in ipairs(rows) do changed[i] = r.min + (r.max - r.min) * (0.6 + 0.02 * i) write(r, changed[i]) end end)
		for _ = 1, again do visit(function() for i, r in ipairs(rows) do same(read(r), changed[i], "not kept " .. i) same(usual(r), own[i], "default at the next visit " .. i) end key("m") c.frame(5) key("m") c.frame(5) for i, r in ipairs(rows) do same(usual(r), own[i], "default after the menu was closed " .. i) end end) end
		visit(function()
			if way == "t" then key("t") else for tab = 1, #P.tabs do c.event("CinemaLensesPanel", "OnPanel", "tab", tab - 1) c.frame(3) key("r") end end c.frame(10)
			for i, r in ipairs(rows) do same(read(r), own[i], way .. " does not return " .. i) end assert(usual(rig) == lit and read(rig) == lit, "switch of the lights")
		end)
		visit(function() for i, r in ipairs(rows) do same(read(r), own[i], "after " .. way .. " " .. i) same(usual(r), own[i], "after " .. way .. ", default " .. i) end end)
	end end
	-- a light without saturation shows no hue, the one of the game is found again all the same
	local hues, saturations = {}, {}
	for i, r in ipairs(rows) do if r.unit == "hue" then hues[i] = r saturations[i] = rows[i - 1] end end
	assert(next(hues))
	for _, isBack in ipairs({ false, true }) do
		visit(function() for i, r in pairs(hues) do write(r, 0.31) write(saturations[i], 0) end end)
		visit(function() for i, r in pairs(hues) do same(usual(r), own[i], "hue of a light without colour") if isBack then write(saturations[i], 0.5) end end end)
		visit(function() for i, r in pairs(hues) do same(usual(r), own[i], "hue after the colour is back") end key("t") c.frame(5) for i, r in ipairs(rows) do same(read(r), own[i], "T after a light without colour " .. i) end end)
	end
	assert(not M.lastError, M.lastError) print("all rows of the engine are right")
end
dofile(arg[1] .. "/host.lua")
