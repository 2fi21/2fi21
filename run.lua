local VER = "5.1.0"
local BASE = "https://cdn.jsdelivr.net/gh/2fi21/2fi21@main/"

if getgenv()._2fi21 then pcall(getgenv()._2fi21) end

local function fetch(path)
	local url = BASE .. path .. "?v=" .. VER .. "&t=" .. tostring(math.floor(os.clock()))
	local ok, res = pcall(game.HttpGet, game, url)
	if not ok or type(res) ~= "string" then
		error("[2fi21] telechargement impossible : " .. path)
	end
	return res
end

local function lastBlock(src)
	local last, prev = nil, nil
	local pos = 1
	while true do
		local s = src:find("```", pos, true)
		if not s then break end
		prev = last
		last = s
		pos = s + 3
	end
	if not last or not prev then return src end
	local bs = src:find("\n", prev)
	if not bs then return src end
	return src:sub(bs + 1, last - 1)
end

local function clean(src)
	local out = {}
	for line in (src .. "\n"):gmatch("(.-)\n") do
		local t = line:gsub("^%s+", "")
		local skip = false
		if t:match("^%*%*") then skip = true end
		if t:sub(1, 1) == "#" then skip = true end
		if t:sub(1, 1) == ">" then skip = true end
		if not skip then out[#out + 1] = line end
	end
	local s = table.concat(out, "\n")
	local pos, lastE = 1, nil
	while true do
		local _, b = s:find("\nend", pos, true)
		if not b then break end
		lastE = b
		pos = b + 1
	end
	if lastE then s = s:sub(1, lastE) end
	return s
end

local function code(path)
	return clean(lastBlock(fetch(path)))
end

local okA, assets = pcall(function()
	return loadstring(code("assets.lua"))()
end)
if not okA or type(assets) ~= "table" then assets = {} end

local src = code("main.lua")
local fn, err = loadstring(src)
if not fn then error("[2fi21] syntaxe main : " .. tostring(err)) end

getgenv()._2fi21 = fn({ Assets = assets, Version = VER })
