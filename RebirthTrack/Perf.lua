-- Rebirth Track · Rendimiento y mérito
-- Un addon no puede leer el registro de combate: lo lee Rebirth Track Uploader en la misma PC, puntúa a cada
-- jugador en cada jefe y deja el resultado en Combat.lua (RebirthTrackCombat). Acá solo se interpreta.
--   players = { "nombre;rol;peleas;muertes de jefe;puntaje;salida;actividad;evitable;vivo", … }
--   fights = { { "hora;encuentro;jefe;instancia;tamaño;segundos;1 si murió;1 si hay daño evitable conocido;cada cuántos segundos;daño,daño,…;sanación,…",
--     "nombre;rol;daño;sanación;recibido;evitable;muertes;vivo s;activo s;cortes;disipó;puntaje;salida;actividad;evitable;vivo", … }, … }
-- Rol: d | h | t. Un puntaje en -1 no aplica. Los tres últimos datos de la pelea los trae la app desde la 0.7.1:
-- lo que hizo la banda entera en cada tramo, para el gráfico.
local _, ns = ...
ns = ns or {}

local ATTEND, PERFORM = 0.6, 0.4 -- el mérito: 60 % asistencia y 40 % rendimiento
-- Los mismos pesos de la app (internal/combat/fight.go): salida, actividad, evitable y vivo.
local WEIGHTS = { d = { 50, 20, 15, 15 }, h = { 50, 15, 15, 20 }, t = { 0, 35, 30, 35 } }
local PARTS = { "out", "act", "avo", "sur" }

local function split(s)
  local o = {}
  for x in (tostring(s) .. ";"):gmatch("(.-);") do o[#o + 1] = x end
  return o
end
local function score(x) x = tonumber(x); return x and x >= 0 and x or nil end
local function n(x) return tonumber(x) or 0 end

local src, data -- se interpreta una vez: el archivo no cambia hasta el próximo /reload
local function read()
  if data and src == RebirthTrackCombat then return data end
  src, data = RebirthTrackCombat, { players = {}, fights = {} }
  if type(src) ~= "table" then return data end
  for _, l in ipairs(type(src.players) == "table" and src.players or {}) do
    local f = split(l)
    if f[1] ~= "" and WEIGHTS[f[2]] then
      table.insert(data.players, { name = f[1], role = f[2], fights = n(f[3]), kills = n(f[4]), score = score(f[5]), out = score(f[6]), act = score(f[7]), avo = score(f[8]), sur = score(f[9]) })
    end
  end
  for _, l in ipairs(type(src.fights) == "table" and src.fights or {}) do
    if type(l) == "table" and l[1] then
      local f = split(l[1])
      local x = { at = n(f[1]), id = n(f[2]), name = f[3] or "?", instance = f[4] or "", size = n(f[5]), sec = n(f[6]), kill = f[7] == "1", rules = f[8] == "1", players = {}, damage = 0, heal = 0, taken = 0 }
      local step = n(f[9])
      if step > 0 then
        local function series(t) local o = {}; for v in (t or ""):gmatch("[^,]+") do o[#o + 1] = n(v) end; return o end
        x.step, x.dps, x.hps = step, series(f[10]), series(f[11])
      end
      for i = 2, #l do
        local p = split(l[i])
        local q = { name = p[1], role = p[2], damage = n(p[3]), heal = n(p[4]), taken = n(p[5]), avoid = n(p[6]), deaths = n(p[7]), alive = n(p[8]), active = n(p[9]), kicks = n(p[10]), dispels = n(p[11]),
          score = score(p[12]), out = score(p[13]), act = score(p[14]), avo = score(p[15]), sur = score(p[16]) }
        x.players[#x.players + 1] = q
        x.damage, x.heal, x.taken = x.damage + q.damage, x.heal + q.heal, x.taken + q.taken
      end
      data.fights[#data.fights + 1] = x
    end
  end
  return data
end

local P = {}
ns.perf = P
function P.data() return read() end
function P.has() return #read().fights > 0 end
local function find(list, name)
  local k = ns._records.same
  for _, p in ipairs(list) do if k(p.name, name) then return p end end
end
function P.of(name) return find(read().players, name) end
-- Sus jefes, del más nuevo al más viejo: { { f = pelea, p = lo que hizo }, … }.
function P.fightsOf(name, max)
  local out = {}
  for _, f in ipairs(read().fights) do
    local p = find(f.players, name)
    if p then out[#out + 1] = { f = f, p = p }; if max and #out >= max then break end end
  end
  return out
end
-- Asistencia, de 0 a 100: contra quien más bandas fue (el sitio manda cuántas fue cada uno, no cuántas hubo).
function P.attendance(name)
  local w = ns.councilWeb and ns.councilWeb(name)
  local top = ns.councilTopAttended and ns.councilTopAttended() or 0
  if not w or top <= 0 then return nil end
  return math.min(100, 100 * (w.attended or 0) / top), w.attended or 0, top
end
-- Mérito: hacen falta las dos partes. Con una sola no se inventa la otra.
function P.merit(name)
  local a, s = P.attendance(name), P.of(name)
  if not a or not s or not s.score then return nil end
  return ATTEND * a + PERFORM * s.score
end
-- Cuántos puntos del rendimiento se van en cada parte: { { parte, valor, puntos perdidos, cuánto pesa (%) }, … }.
function P.lost(p)
  local w, tot, out = WEIGHTS[p.role] or WEIGHTS.d, 0, {}
  for i, k in ipairs(PARTS) do if p[k] and w[i] > 0 then tot = tot + w[i] end end
  for i, k in ipairs(PARTS) do if p[k] and w[i] > 0 then out[#out + 1] = { k, p[k], (100 - p[k]) * w[i] / tot, 100 * w[i] / tot } end end
  return out
end
-- La pelea del registro que corresponde a una anotada por el addon (los dos usan el reloj de la PC).
function P.match(e)
  for _, f in ipairs(read().fights) do
    if (not e.id or e.id == f.id) and math.abs((e.start or 0) - f.at) <= 30 then return f end
  end
end
-- Bandas que están en el registro pero el addon no anotó (otra PC, registros importados), con la forma de
-- RebirthTrackDB.sessions. Junta las peleas de la misma instancia con menos de 4 horas de diferencia.
function P.orphans(sessions)
  local out, cur = {}, nil
  local fights = read().fights
  for i = #fights, 1, -1 do -- de la más vieja a la más nueva
    local f = fights[i]
    local known = false
    for _, s in ipairs(sessions) do for _, e in ipairs(s.encounters or {}) do if P.match(e) == f then known = true end end end
    if not known then
      if not cur or cur.instance.name ~= f.instance or f.at - cur.endedAt > 4 * 3600 then
        cur = { instance = { name = f.instance ~= "" and f.instance or f.name }, startedAt = f.at, roster = {}, encounters = {}, fromLog = true }
        out[#out + 1] = cur
      end
      cur.endedAt = f.at + f.sec
      table.insert(cur.encounters, { id = f.id, name = f.name, start = f.at, finish = f.at + f.sec, kill = f.kill })
      for _, p in ipairs(f.players) do cur.roster[p.name] = { name = p.name, full = p.name, class = ns.ui.classOf(p.name) } end
    end
  end
  return out
end
