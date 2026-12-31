-- rows.lua HERE LANGUAGE sdr|hdr x : the rows of every tab as they stand in the menu, photo mode and frozen scene
local items = {}
ALONE = function(element, name, a, b, c, d, e, f)
	if element == "CinemaLensesHands" then return name == "IsReady" and "1" or nil end
	if element == "CinemaLensesPanel" then
		if name == "AddRow" then LIST[#LIST + 1] = b elseif name == "AddPart" then LIST[#LIST] = LIST[#LIST] .. " <" .. a .. ">" elseif name == "AddKey" then KEYS[#KEYS + 1] = a .. " " .. b end
		return name == "IsReady" and "1" or nil
	end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d } elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {}
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
LIST, KEYS = {}, {}
ALONE_RUN = function(c, game, visible)
	local M = CinemaLenses; local P = M.panel
	M.HasWeather = function() return true end
	for _, mode in ipairs({ "photo", "still" }) do
		if mode == "photo" then c.enter() c.frame(3) c.down("m") c.frame(3) c.up("m") else c.down("F3") c.frame(10) c.down("F1") end c.frame(20)
		for tab = 1, #P.tabs do
			KEYS = {}
			for part = 0, 3 do
				LIST = {} P.ChooseTab(tab) local name = P.tabName
				if part == 0 or P.rows and (function() for _, r in ipairs(P.rows) do if r.isPicker then return part < #r.options end end end)() then P.part[name] = part LIST = {} P.Fill() print(mode, name .. (part > 0 and " part " .. part + 1 or ""), table.concat(LIST, " | ")) end
				P.part[name] = 0
			end
			if tab <= 1 then print("   keys", table.concat(KEYS, ", ")) end
		end
		if mode == "photo" then c.leave() else c.down("F3") end c.frame(10)
	end
end
dofile(arg[1] .. "/host.lua")
