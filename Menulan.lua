local src = game:HttpGet("https://raw.githubusercontent.com/exucaco-design/LanMenu/refs/heads/main/LanMenu.lua")
src = src:gsub("\r", "")

local function swap(old, new, expected)
	local parts, pos, count = {}, 1, 0
	while true do
		local a, b = src:find(old, pos, true)
		if not a then break end
		table.insert(parts, src:sub(pos, a - 1))
		table.insert(parts, new)
		pos, count = b + 1, count + 1
	end
	table.insert(parts, src:sub(pos))
	assert(count == expected, "LanMenu mudou, troca falhou: " .. old)
	src = table.concat(parts)
end

swap("local RETURN_DELAY = 0\n", "local RETURN_DELAY = 0.10\n", 1)
swap("local returnTo, returnUntil = nil, 0", "local returnTo, returnUntil, returnAt, flingCF = nil, 0, 0, nil", 1)
swap("if not returnTo then returnTo = safeCF end", "if not returnTo then returnTo = safeCF returnAt = os.clock() + RETURN_DELAY end", 1)
swap("if not restoreCF and not (h > FLING_H", "if not restoreCF and not returnTo and not flingCF and not (h > FLING_H", 1)
swap("snapTo = function(cf)\n", "snapTo = function(cf)\nif RETURN_DELAY > 0 then lastPos = root.Position return end\n", 1)
swap("armReturn()\nend\nlastPush = now", "armReturn()\nend\narmReturn()\nlastPush = now", 2)
swap("now - lastPush >= RETURN_DELAY", "now >= returnAt", 1)
swap("elseif mine then", "elseif mine and now >= returnAt then", 1)

swap("hardTo(safeCF)\nend\nlocal settleCF", [[if not flingCF then
flingCF = safeCF
task.delay(0.1, function()
local cf = flingCF
flingCF = nil
if root.Parent and hum.Health > 0 then hardTo(cf) end
end)
end
end
local settleCF]], 1)
swap("local function moveBusy(char, hum)\n", "local function moveBusy(char, hum)\nif char:GetAttribute(\"WerewolfEyes\") == true and hum.SeatPart == nil then return false end\n", 1)
swap("local function boostFlag(char)\n", "local function boostFlag(char)\nif char:GetAttribute(\"WerewolfEyes\") == true then return false end\n", 1)

loadstring(src)()
