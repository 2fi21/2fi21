local VER = "5.0.2"
local BASE = "https://cdn.jsdelivr.net/gh/2fi21/2fi21@main/"

if getgenv()._2fi21 then pcall(getgenv()._2fi21) end

local function fetch(path)
	local ok, res = pcall(game.HttpGet, game, BASE .. path .. "?v=" .. VER)
	if not ok or type(res) ~= "string" then
		error("[2fi21] telechargement impossible : " .. path)
	end
	return res
end

local function strip(src)
	src = src:gsub("\\r", "")
	src = src:gsub("```[%w]*", "")
	local out = {}
	for line in (src .. "\n"):gmatch("(.-)\n") do
		local t = line:gsub("^%s+", "")
		local skip = false
		if t:match("^%*%*") then skip = true end
		if t:match("^#") then skip = true end
		if not skip then out[#out + 1] = line end
	end
	return table.concat(out, "\n")
end

local function cutTail(src)
	local pos, last = 1, nil
	while true do
		local _, b = src:find("\nend", pos, true)
		if not b then break end
		last = b
		pos = b + 1
	end
	if last then return src:sub(1, last) end
	return src
end

local function code(path)
	local s = strip(fetch(path))
	if path == "main.lua" then s = cutTail(s) end
	return s
end

local okA, assets = pcall(function() return loadstring(code("assets.lua"))() end)
if not okA or type(assets) ~= "table" then assets = {} end

local env = {
	Assets = assets,
	Source = code("main.lua"),
	Version = VER,
}

local fn, err = loadstring(env.Source)
if not fn then error("[2fi21] syntaxe main : " .. tostring(err)) end

getgenv()._2fi21 = fn(env)