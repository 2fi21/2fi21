local VER = "5.0.1"
local BASE = "https://cdn.jsdelivr.net/gh/2fi21/2fi21@main/"

if getgenv()._2fi21 then pcall(function() getgenv()._2fi21() end) end

local function get(path)
    local ok, res = pcall(game.HttpGet, game, BASE .. path .. "?v=" .. VER)
    if not ok or type(res) ~= "string" then
        error("[2fi21] telechargement impossible : " .. path)
    end
    return res
end

local okA, assets = pcall(function() return loadstring(get("assets.lua"))() end)
if not okA or type(assets) ~= "table" then assets = {} end

local env = {
    Assets = assets,
    Source = get("main.lua"),
    Version = VER,
}

local fn, err = loadstring(env.Source)
if not fn then error("[2fi21] syntaxe : " .. tostring(err)) end

getgenv()._2fi21 = fn(env)