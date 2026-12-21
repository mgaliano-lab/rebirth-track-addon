local ADDON, ns = ...
ns = ns or {}

-- ── Datos compartidos (sx1) ──────────────────────────────────────────────────────────────────
-- Lo que varios tienen que ver igual (notas por jefe, reservas, registro y fichas de la guild,
-- disposiciones de grupos, hechizos que se siguen, reglas de ascenso, revisión antes del pull, reglas
-- de botín del consejo) va en
-- un solo formato (docs/shared-sync.md):
--   sx1;kind;key;at;guid;nombre;data      (key y data con «%» para ; | " \ y saltos de línea)
-- 1. En el juego, en vivo: cada cambio sale por el canal de addons de la guild (RTK1) y todos lo ven.
-- 2. Juego → web: queda en RebirthTrackDB.shared; la app lo sube cuando el juego guarda (al cerrar
--    sesión, /reload o cerrar el juego).
-- 3. Web → juego: la app lo deja en Plans.lua (RebirthTrackShared); al cargarlo se reenvía a la guild.
-- Gana siempre la línea más nueva (at) de cada kind+key. data vacío = borrado, y también viaja.
-- Por el canal: "Z;<línea sin sx1;>" o, si es larga, "U;tag;i;n;trozo". Al entrar: "N;hora más nueva".

local S = {}
ns.shared = S

local MAX_LINE, CHUNK, MAX_REPLY = 240, 220, 80
local KEEP_LOG = 90 * 86400          -- registro de la guild y revisiones: 90 días
local KEEP_DEAD = 30 * 86400         -- borrados: se olvidan al mes
local MAX_ITEMS = 3000

-- Quién puede escribir cada clase (el sitio vuelve a validarlo).
S.OFFICER = { bn = true, gm = true, gd = true, cs = true, pr = true, lr = true }
S.KINDS = { bn = true, rs = true, gl = true, gm = true, gd = true, cs = true, pr = true, rv = true, lr = true }

local function db()
  local d = ns.db and ns.db() or {}
  d.shared = d.shared or {}
  return d.shared
end
-- Sello de los datos: cambia con cada escritura. Lo usan los índices del tooltip (Loot.lua) para no releer
-- miles de líneas en cada redibujado y, a la vez, mostrar un cambio apenas llega.
local rev = 0
function S.stamp() return rev, db() end
local function nowT() return time() end
local GAMES = { [1] = "retail", [2] = "era", [5] = "anniversary", [11] = "classic", [14] = "classic", [19] = "classic", [18] = "forever" }
S.game = function() return GAMES[WOW_PROJECT_ID or 0] or "" end

-- ── Codificación ─────────────────────────────────────────────────────────────────────────────
local ENC = { ["%"] = "%25", [";"] = "%3B", ["|"] = "%7C", ['"'] = "%22", ["\\"] = "%5C", ["\n"] = "%0A", ["\r"] = "%0D", ["\t"] = "%09" }
local function enc(s) return (tostring(s or ""):gsub('[%%;|"\\\n\r\t]', ENC)) end
local function dec(s)
  return (tostring(s or ""):gsub("%%(%x%x)", function(h)
    local c = string.char(tonumber(h, 16))
    return ENC[c] and c or ("%" .. h)
  end))
end
S.enc, S.dec = enc, dec
local function split(s, sep)
  local out = {}
  for part in (s .. sep):gmatch("([^" .. sep .. "]*)" .. sep) do out[#out + 1] = part end
  return out
end
S.fields = function(data) return split(data or "", "\t") end

-- Nombre para mostrar: «Nombre Apellido» en Forever, Nombre-Reino en el resto.
local function myName()
  local full = GetUnitName and GetUnitName("player", true) or UnitName("player")
  return tostring(full or UnitName("player") or "")
end
S.myName = myName

local function parse(line)
  if type(line) ~= "string" then return nil end
  local kind, key, at, guid, name, data = line:match("^sx1;(%a%a);([^;]*);(%d+);([^;]*);([^;]*);(.*)$")
  if not kind or not S.KINDS[kind] or key == "" or data:find(";", 1, true) then return nil end
  if guid ~= "" and not guid:match("^Player%-[%w%-]+$") then return nil end
  return { kind = kind, key = dec(key), ekey = key, at = tonumber(at), guid = guid, name = dec(name), data = dec(data), line = line }
end
S.parse = parse
local function idOf(kind, ekey) return kind .. ":" .. ekey end

-- ── Permisos ──────────────────────────────────────────────────────────────────────────────────
-- Oficial: rango de oficial en la lista de la guild (Requests.lua) o admin del sitio.
local function isOfficer(name)
  if not name or name == "" then return false end
  if ns.isOfficerName then return ns.isOfficerName(name) and true or false end
  return false
end
S.isOfficer = isOfficer
local function short(n) return (tostring(n or ""):gsub("%-.*$", "")) end
-- ¿Puede `sender` (quien mandó el mensaje) escribir esta línea? Lo de la web (trusted) siempre.
local function allowed(r, sender)
  if S.OFFICER[r.kind] then return isOfficer(r.name) and (not sender or short(sender) == short(r.name) or isOfficer(sender)) end
  if r.kind == "rv" then return not sender or short(sender) == short(r.name) end
  return true
end
S.allowed = allowed

-- ── Escucha ───────────────────────────────────────────────────────────────────────────────────
local listeners = {}
function S.on(kind, fn) listeners[kind] = listeners[kind] or {}; table.insert(listeners[kind], fn) end
local function notify(r) for _, fn in ipairs(listeners[r.kind] or {}) do pcall(fn, r) end; for _, fn in ipairs(listeners["*"] or {}) do pcall(fn, r) end end

-- Guarda si es más nueva. Devuelve la línea guardada o nil.
local heard = {}
local function accept(line, sender, trusted)
  local r = parse(line)
  if not r then return nil end
  if r.at > nowT() + 300 then return nil end
  if not trusted and not allowed(r, sender) then return nil end
  local id, d = idOf(r.kind, r.ekey), db()
  local cur = d[id] and parse(d[id])
  if cur and cur.at >= r.at then return nil end
  d[id] = line
  rev = rev + 1
  notify(r)
  return r
end
S.accept = accept

-- ── Canal ─────────────────────────────────────────────────────────────────────────────────────
local function send(msg) if ns.send then ns.send(msg) end end
local function messages(line)
  local body = line:sub(5) -- sin "sx1;"
  if #body + 2 <= MAX_LINE then return { "Z;" .. body } end
  local tag, out = ("%06x"):format(math.random(0, 0xffffff)), {}
  local n = math.ceil(#body / CHUNK)
  for i = 1, n do out[i] = ("U;%s;%d;%d;%s"):format(tag, i, n, body:sub((i - 1) * CHUNK + 1, i * CHUNK)) end
  return out
end
local function broadcast(line) for _, m in ipairs(messages(line)) do send(m) end end
S.broadcast = broadcast

local parts = {}
ns.onComm = ns.onComm or {}
ns.onComm.Z = function(rest, sender)
  local r = accept("sx1;" .. rest, sender)
  if r then heard[idOf(r.kind, r.ekey)] = GetTime and GetTime() or nowT() end
end
ns.onComm.U = function(rest, sender)
  local tag, i, n, chunk = rest:match("^(%x+);(%d+);(%d+);(.*)$")
  i, n = tonumber(i), tonumber(n)
  if not tag or not i or not n or n > 40 or i > n then return end
  local k = tostring(sender) .. ":" .. tag
  local p = parts[k] or { n = n, got = 0, t = nowT() }
  parts[k] = p
  if not p[i] then p[i] = chunk; p.got = p.got + 1 end
  if p.got == p.n then
    parts[k] = nil
    ns.onComm.Z(table.concat(p, "", 1, p.n), sender)
  end
  for kk, pp in pairs(parts) do if nowT() - pp.t > 120 then parts[kk] = nil end end
end
local function newest()
  local m = 0
  for _, line in pairs(db()) do local r = parse(line); if r and r.at > m then m = r.at end end
  return m
end
local function reply(since)
  local asked = GetTime and GetTime() or nowT()
  C_Timer.After(1 + math.random() * 4, function()
    local list = {}
    for id, line in pairs(db()) do
      local r = parse(line)
      if r and r.at > since and not (heard[id] and heard[id] >= asked) then list[#list + 1] = r end
    end
    table.sort(list, function(a, b) return a.at > b.at end)
    -- Por la cola de atrás (lo que cambia en vivo sale primero) y, cuando le toca, solo si nadie la mandó.
    for i = 1, math.min(#list, MAX_REPLY) do
      local r = list[i]
      local id = idOf(r.kind, r.ekey)
      local function still() return not (heard[id] and heard[id] >= asked) and db()[id] == r.line end
      if ns.sendBulk then ns.sendBulk(function() if still() then return messages(r.line) end end)
      else broadcast(r.line) end
    end
  end)
end
ns.onComm.N = function(rest) local since = tonumber(rest); if since and newest() > since then reply(since) end end

-- ── Escribir ──────────────────────────────────────────────────────────────────────────────────
-- put("bn", "Guarida de Onyxia|Onyxia", "texto"): guarda, avisa y manda a la guild. data = "" borra.
function S.put(kind, key, data, opts)
  opts = opts or {}
  if not S.KINDS[kind] then return nil end
  if S.OFFICER[kind] and not opts.force and not isOfficer(myName()) and not (ns.iAmOfficer and ns.iAmOfficer()) then return nil end
  local ekey = enc(key)
  local at = nowT()
  local cur = db()[idOf(kind, ekey)] and parse(db()[idOf(kind, ekey)])
  if cur and cur.at >= at then at = cur.at + 1 end
  local line = table.concat({ "sx1", kind, ekey, at, UnitGUID and UnitGUID("player") or "", enc(myName()), enc(data or "") }, ";")
  local d = db()
  d[idOf(kind, ekey)] = line
  rev = rev + 1
  local r = parse(line)
  if r then notify(r) end
  broadcast(line)
  return r
end

function S.get(kind, key)
  local line = db()[idOf(kind, enc(key))]
  local r = line and parse(line)
  if r and r.data == "" then return nil end
  return r
end
-- Todas las vivas de una clase (opcional: que la key empiece con prefix).
function S.list(kind, prefix)
  local out = {}
  for _, line in pairs(db()) do
    local r = parse(line)
    if r and r.kind == kind and r.data ~= "" and (not prefix or r.key:sub(1, #prefix) == prefix) then out[#out + 1] = r end
  end
  table.sort(out, function(a, b) return a.at > b.at end)
  return out
end

-- ── Limpieza y lo de la web ───────────────────────────────────────────────────────────────────
function S.prune()
  rev = rev + 1
  local d, now, n = db(), nowT(), 0
  local all = {}
  for id, line in pairs(d) do
    local r = parse(line)
    if not r then d[id] = nil
    elseif (r.kind == "gl" or r.kind == "rv") and now - r.at > KEEP_LOG then d[id] = nil
    elseif r.data == "" and now - r.at > KEEP_DEAD then d[id] = nil
    else n = n + 1; all[#all + 1] = { id = id, at = r.at } end
  end
  if n > MAX_ITEMS then
    table.sort(all, function(a, b) return a.at < b.at end)
    for i = 1, n - MAX_ITEMS do d[all[i].id] = nil end
  end
end

function S.loadWeb()
  local src = rawget(_G, "RebirthTrackShared")
  if type(src) ~= "table" or type(src.lines) ~= "table" then return 0 end
  local list = src.lines[S.game()] or {}
  local n = 0
  for _, line in ipairs(type(list) == "table" and list or {}) do
    local r = accept(tostring(line), nil, true)
    if r then n = n + 1; broadcast(r.line) end
  end
  S.prune()
  return n
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
  C_Timer.After(12, function()
    pcall(S.loadWeb)
    if IsInGuild and IsInGuild() then send("N;" .. newest()) end
  end)
end)

S.newest = newest
