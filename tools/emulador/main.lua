-- Emulador visual del addon. Lo lanza servidor.mjs; habla por stdin/stdout, un mensaje por línea.
--   luajit main.lua <carpeta del emulador> <escenario.lua>
local DIR, SCEN = arg[1], arg[2]
local E = { sent = {}, log = {} }
local realprint, stderr = print, io.stderr
io.stdout:setvbuf("full")
function E.say(t) E.log[#E.log + 1] = tostring(t) end
local seen = {}
function E.error(m) m = tostring(m); if not seen[m] then seen[m] = true; stderr:write("ERROR " .. m .. "\n"); E.log[#E.log + 1] = "|cffff5555ERROR|r " .. m:match("^[^\n]*") end end
function E.miss(m) if not seen[m] then seen[m] = true; stderr:write("falta " .. m .. "\n") end end
E.metrics = dofile(DIR .. "/.cache/metricas.lua")
local function load_(f, ...) local fn, err = loadfile(f); if not fn then error(err) end return fn(...) end
E.world = load_(SCEN, E, "mundo")
E.W, E.H = tonumber(os.getenv("EMU_W")) or 1600, tonumber(os.getenv("EMU_H")) or 900
E.items, E.spells = {}, {}
load_(DIR .. "/marcos.lua", E)
load_(DIR .. "/api.lua", E)
-- Carga un addon por su .toc, con la tabla compartida, como el juego.
function E.addon(toc)
  local dir, name = toc:match("^(.*)/([^/]+)/[^/]+%.toc$"); local base = dir .. "/" .. name .. "/"
  local ns, files = {}, {}
  E.meta = {}
  for l in io.lines(toc) do
    l = l:gsub("\r", ""):gsub("^\239\187\191", "")
    local k, v = l:match("^## ([^:]+):%s*(.-)%s*$")
    if k then E.meta[k] = v elseif l:match("%.lua%s*$") and l:sub(1, 1) ~= "#" then files[#files + 1] = (l:gsub("\\", "/"):gsub("%s+$", "")) end
  end
  for _, f in ipairs(files) do
    local fn, err = loadfile(base .. f)
    if not fn then E.error(err) else E.call(fn, name, ns) end
  end
  return ns, name
end
E.env = _G
load_(SCEN, E, "cargar")

---------------------------------------------------------------- JSON de salida
local esc = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
local function json(v)
  local t = type(v)
  if t == "number" then return v ~= v and "0" or ("%.6g"):format(v) elseif t == "boolean" then return tostring(v)
  elseif t == "string" then return '"' .. v:gsub('[%c"\\]', function(c) return esc[c] or ("\\u%04x"):format(c:byte()) end) .. '"'
  elseif t == "table" then
    local o = {}
    if #v > 0 or next(v) == nil then for i, x in ipairs(v) do o[i] = json(x) end return "[" .. table.concat(o, ",") .. "]" end
    for k, x in pairs(v) do o[#o + 1] = '"' .. k .. '":' .. json(x) end
    return "{" .. table.concat(o, ",") .. "}"
  end
  return "null"
end
local function unesc(s) return (s:gsub("\\n", "\n"):gsub("\\s", " "):gsub("\\\\", "\\")) end
for l in io.lines() do
  local a = {}; for w in l:gmatch("%S+") do a[#a + 1] = w end
  local c = a[1]
  local x, y = tonumber(a[2]), tonumber(a[3])
  E.shift, E.ctrl, E.alt = l:find(" +shift", 1, true) and true, l:find(" +ctrl", 1, true) and true, l:find(" +alt", 1, true) and true
  local extra
  E.call(function()
    if c == "tick" then E.tick(x)
    elseif c == "move" then E.move(x, y)
    elseif c == "down" then E.down(x, y, a[4])
    elseif c == "up" then E.up(x, y, a[4])
    elseif c == "wheel" then E.wheel(x, y, tonumber(a[4]))
    elseif c == "key" then E.key(a[2], a[3] and a[3]:sub(1, 1) ~= "+" and unesc(a[3]) or nil)
    elseif c == "lua" then -- lua <código>: para automatizar
      local fn, err = loadstring("local E=...; " .. unesc(l:sub(5))); if not fn then extra = err else local r = { pcall(fn, E) }; extra = tostring(r[2]); if not r[1] then E.error(r[2]) end end
    end
  end)
  local ok, ops = pcall(E.draw); if not ok then E.error(ops); ops = {} end
  io.stdout:write(json({ w = E.W, h = E.H, ops = ops, log = E.log, r = extra, reload = E.reload, focus = E.focus ~= nil }), "\n"); io.stdout:flush()
  E.log = {}
end
