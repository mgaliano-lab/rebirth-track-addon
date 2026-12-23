-- Rebirth Track · Jugadores, Encuentros y Entregas
-- Tres vistas sobre lo que el addon ya anota: las bandas (RebirthTrackDB.sessions), el botín de 8 semanas que
-- trae la app (RebirthTrackLootHistory), la asistencia (RebirthTrackCouncil) y los repartos del consejo.
-- El rendimiento de cada uno sale del registro de combate, que un addon no puede leer: lo calcula la app (Perf.lua).
local _, ns = ...
ns = ns or {}
local U, C

local TEXTS = {
  es = {
    enc = "Encuentros", enc0 = "Todavía no se registró ninguna banda.", enc0sub = "El registro se prende solo al entrar a una banda.", now = "en curso",
    kills = "Jefes muertos", wipes = "Intentos fallidos", time = "Duración", people = "Jugadores", tries = "Peleas", noTries = "Esa noche no hubo peleas con jefes.",
    boss = "Jefe", res = "Resultado", dur = "Duró", at = "Hora", kill = "Muerto", wipe = "Fallido", open = "Sin terminar", who = "Quiénes estuvieron",
    web = "Con Rebirth Track Uploader en esta PC, acá aparece el rendimiento.", webL = "Registros, guild",
    perfBy = "Rendimiento: lo calculó Rebirth Track Uploader en esta PC.", reload = "Recargar datos", reloadTip = "Recarga la interfaz (/reload) para ver lo último que leyó la app.",
    merit = "Mérito", perf = "Rendimiento", raidsPct = "Bandas en 8 semanas, %d %%", meritTip = "60 % asistencia y 40 % rendimiento. La asistencia se mide contra quien más bandas fue.",
    loses = "Dónde pierde puntos", noLoss = "No pierde puntos.", out = "Salida", out_d = "Daño", out_h = "Sanación", act = "Tiempo activo", avo = "Daño evitable", sur = "Tiempo vivo", points = "-%s puntos", ofFights = "Promedio de %d peleas",
    lastB = "Últimos jefes", score = "Puntaje", deaths = "Muertes", noScore = "corto", log = "Con registro",
    back = "Volver a la banda", detail = "Ver el detalle", mDamage = "Daño", mHeal = "Sanación", mScore = "Puntaje", mTaken = "Recibido", mAvoid = "Evitable", mDeaths = "Muertes", mUtil = "Cortes",
    pj = "Jugador", total = "Total", perSec = "Por segundo", share = "%", kicks = "Cortes", dispels = "Disipó", noOne = "Nadie en esta pelea.", noRules = "Todavía no hay una lista de daño evitable para este jefe.", tooShort = "Duró menos de un minuto: no se puntúa.",
    pl = "Jugadores", search = "Buscar jugador", group = "En el grupo", last = "Última banda", all = "Con botín", raids = "Bandas en 8 semanas", got = "Ítems recibidos", askedN = "Pidió y fue para otro", withMe = "Bandas con vos",
    recvd = "Recibió", nothing = "No recibió nada en las últimas 8 semanas.", lost = "Pidió y fue para otro", whisper = "Susurrar", target = "Ver su equipo", hist = "Ver el historial",
    pick = "Elegí un jugador de la lista.", nobody = "Nadie coincide.",
    del = "Entregas", dPend = "Por entregar", dDone = "Entregados", dLate = "Se venció", none = "No hay nada por entregar.", noneSub = "Lo que el consejo decide aparece acá hasta que cambia de manos.",
    item = "Ítem", to = "Para", ans = "Pidió", left = "Le queda", when = "Entregado", give = "Entregar", mark = "Ya lo tiene", markTip = "Lo anota como entregado sin abrir el intercambio.", min = "%d min", late = "vencido", far = "Está lejos: acercate para abrir el intercambio.", dis = "Para desencantar",
    foot = "Al terminar el intercambio se anota solo. Si se lo das a otra persona, queda quien lo recibió.", noneDone = "Todavía no se entregó nada.",
    bis = "BiS", upgrade = "Mejora menor", pass = "Paso",
  },
  en = {
    enc = "Encounters", enc0 = "No raid recorded yet.", enc0sub = "Logging turns on by itself when you enter a raid.", now = "in progress",
    kills = "Bosses killed", wipes = "Wipes", time = "Length", people = "Players", tries = "Fights", noTries = "There were no boss fights that night.",
    boss = "Boss", res = "Result", dur = "Lasted", at = "Time", kill = "Killed", wipe = "Wipe", open = "Unfinished", who = "Who was there",
    web = "With Rebirth Track Uploader on this PC, performance shows up here.", webL = "Logs, guild",
    perfBy = "Performance: worked out by Rebirth Track Uploader on this PC.", reload = "Reload data", reloadTip = "Reloads the interface (/reload) to show the latest the app has read.",
    merit = "Merit", perf = "Performance", raidsPct = "Raids in 8 weeks, %d%%", meritTip = "60% attendance and 40% performance. Attendance is measured against whoever raided the most.",
    loses = "Where points are lost", noLoss = "No points lost.", out = "Output", out_d = "Damage", out_h = "Healing", act = "Active time", avo = "Avoidable damage", sur = "Time alive", points = "-%s points", ofFights = "Average of %d fights",
    lastB = "Latest bosses", score = "Score", deaths = "Deaths", noScore = "short", log = "In the log",
    back = "Back to the raid", detail = "See the breakdown", mDamage = "Damage", mHeal = "Healing", mScore = "Score", mTaken = "Taken", mAvoid = "Avoidable", mDeaths = "Deaths", mUtil = "Interrupts",
    pj = "Player", total = "Total", perSec = "Per second", share = "%", kicks = "Interrupts", dispels = "Dispels", noOne = "No one in this fight.", noRules = "There is no avoidable damage list for this boss yet.", tooShort = "It lasted under a minute: not scored.",
    pl = "Players", search = "Search player", group = "In the group", last = "Last raid", all = "With loot", raids = "Raids in 8 weeks", got = "Items received", askedN = "Asked, went to someone else", withMe = "Raids with you",
    recvd = "Received", nothing = "Received nothing in the last 8 weeks.", lost = "Asked, went to someone else", whisper = "Whisper", target = "See their gear", hist = "See the history",
    pick = "Pick a player from the list.", nobody = "No one matches.",
    del = "Deliveries", dPend = "To deliver", dDone = "Delivered", dLate = "Expired", none = "Nothing to deliver.", noneSub = "What the council decides stays here until it changes hands.",
    item = "Item", to = "For", ans = "Asked", left = "Time left", when = "Delivered", give = "Deliver", mark = "Already has it", markTip = "Records it as delivered without opening the trade.", min = "%d min", late = "expired", far = "Too far away: move closer to open the trade.", dis = "To disenchant",
    foot = "It is recorded by itself when the trade completes. If you give it to someone else, whoever received it is saved.", noneDone = "Nothing delivered yet.",
    bis = "BiS", upgrade = "Minor upgrade", pass = "Pass",
  },
}
local function T(k) local l = ns.lang and ns.lang() or "es"; return (TEXTS[l] or TEXTS.es)[k] or TEXTS.es[k] or k end
local function hex(h, s) return "|cff" .. h .. s .. "|r" end
-- «Nombre Apellido-Reino» → «Nombre Apellido».
local function short(n) return (tostring(n or ""):gsub("%-.*$", "")) end
local function key(n) return short(n):lower() end
local function same(a, b) -- con apellido en los dos, tienen que coincidir; si falta en uno, alcanza el nombre
  a, b = key(a), key(b)
  if a == b then return true end
  local fa, fb = a:match("^(%S+)"), b:match("^(%S+)")
  return fa ~= nil and fa == fb and (not a:find(" ", 1, true) or not b:find(" ", 1, true))
end
local function dur(sec)
  sec = math.max(0, math.floor(sec or 0))
  local h, m = math.floor(sec / 3600), math.floor(sec % 3600 / 60)
  if h > 0 then return ("%d h %02d min"):format(h, m) end
  return ("%d:%02d"):format(m, sec % 60)
end
local function clsHex(cls)
  local c = ns.ui.classColor(cls)
  return ("%02x%02x%02x"):format(math.floor(c[1] * 255 + .5), math.floor(c[2] * 255 + .5), math.floor(c[3] * 255 + .5))
end
local function colored(name, cls) return hex(clsHex(cls or ns.ui.classOf(name)), short(name)) end
local function itemLink(id)
  if not id then return "?" end
  local link
  if C_Item and C_Item.GetItemInfo then link = select(2, C_Item.GetItemInfo(id)) elseif GetItemInfo then link = select(2, GetItemInfo(id)) end
  return link or ("item " .. id)
end
local function itemId(x) return tonumber(x) or tonumber(tostring(x or ""):match("item:(%d+)")) end

-- ── Piezas ───────────────────────────────────────────────────────────────────────────────
local W, H, LIST = 860, 640, 230
-- Página con lista a la izquierda y detalle con rueda a la derecha.
local function page(name, title)
  U, C = ns.ui, ns.ui.C
  local w = U.window(name, W, H, title, {})
  local side = CreateFrame("Frame", nil, w); side:SetPoint("TOPLEFT", 1, w.top); side:SetPoint("BOTTOMLEFT", 1, 1); side:SetWidth(LIST)
  U.fill(side, C.sub, 1)
  local ln = U.tex(side, "ARTWORK", C.line); ln:SetWidth(1); ln:SetPoint("TOPRIGHT"); ln:SetPoint("BOTTOMRIGHT")
  w.side, w.items, w.pool, w.used = side, {}, {}, {}
  w.ls, w.lc = U.wheel(side, LIST - 2, 80)
  w.ls:SetPoint("TOPLEFT", 0, 0); w.ls:SetPoint("BOTTOMRIGHT", -1, 0)
  w.ds, w.child = U.wheel(w, W - LIST - 26, 66)
  w.ds:SetPoint("TOPLEFT", LIST + 13, w.top - 10); w.ds:SetPoint("BOTTOMRIGHT", -12, 12)
  w:Hide()
  return w
end
-- Reuso de piezas al redibujar.
local function take(w, kind, make)
  w.pool[kind] = w.pool[kind] or {}; w.used[kind] = (w.used[kind] or 0) + 1
  local o = w.pool[kind][w.used[kind]]
  if not o then o = make(); w.pool[kind][w.used[kind]] = o end
  o:ClearAllPoints(); o:Show()
  return o
end
local function reset(w) for k, l in pairs(w.pool) do for _, o in ipairs(l) do o:Hide() end; w.used[k] = 0 end end
local function text(w, template, x, y, s, c, width)
  local f = take(w, "t:" .. template, function() local t = U.font(w.child, template, C.text, "LEFT"); if t.SetWordWrap then t:SetWordWrap(false) end; return t end)
  f:SetPoint("TOPLEFT", x, y); f:SetWidth(width or (W - LIST - 30 - x)); f:SetText(s)
  c = c or C.text
  f:SetTextColor(c[1], c[2], c[3])
  return f
end
local function kpis(w, y, list)
  local cw = (W - LIST - 26 - 8 * (#list - 1)) / #list
  for i, k in ipairs(list) do
    local b = take(w, "kpi", function()
      local f = CreateFrame("Frame", nil, w.child); U.fill(f, C.sub, 1); U.edge(f, C.line, 1)
      f.v = U.font(f, "GameFontNormalLarge", C.gold, "LEFT"); f.v:SetPoint("TOPLEFT", 10, -7)
      f.l = U.font(f, "GameFontHighlightSmall", C.muted, "LEFT"); f.l:SetPoint("TOPLEFT", 10, -28)
      if f.l.SetWordWrap then f.l:SetWordWrap(false) end
      return f
    end)
    b:SetSize(cw, 46); b:SetPoint("TOPLEFT", (i - 1) * (cw + 8), y); b.l:SetWidth(cw - 14)
    b.v:SetText(tostring(k[2])); b.l:SetText(k[3] or T(k[1]))
  end
  return y - 58
end
local function row(w, y, h)
  local i = (w.used.row or 0) + 1
  local r = take(w, "row", function()
    local f = U.row(w.child, h or 24, i); f.cells = {}
    f.ic = U.icon(f, 20); f.ic:SetPoint("LEFT", 6, 0)
    return f
  end)
  r:SetHeight(h or 24); r:SetPoint("TOPLEFT", 0, y); r:SetPoint("RIGHT", w.child, "RIGHT", 0, 0)
  for _, c in pairs(r.cells) do c:Hide() end
  r.ic:Hide(); r.onEnter = nil; r:SetScript("OnClick", nil)
  if r.b1 then r.b1:Hide(); r.b2:Hide() end
  if r.bar then r.bar:Hide() end
  return r
end
local function bar(r, x, w, frac, c)
  if not r.bar then r.bar = U.bar(r, w, 8) end
  r.bar:ClearAllPoints(); r.bar:SetPoint("LEFT", x, 0); r.bar:SetWidth(w); r.bar:SetValue(frac, c); r.bar:Show()
end
local function grade(v) return v >= 80 and "green" or v >= 60 and "amber" or "red" end
local function scoreText(v) return v and hex(U.HEX[grade(v)], math.floor(v + 0.5)) or "—" end
-- 1234567 → «1,23 M»; 45678 → «45,7 k».
local function big(n)
  local s = n >= 1e6 and ("%.2f M"):format(n / 1e6) or n >= 1e4 and ("%.1f k"):format(n / 1e3) or tostring(math.floor(n + 0.5))
  return ns.lang and ns.lang() == "en" and s or (s:gsub("%.", ","))
end
local function dec(n) local s = ("%.1f"):format(n); return ns.lang and ns.lang() == "en" and s or (s:gsub("%.", ",")) end
-- El pie: de dónde sale el rendimiento, el enlace a la web y, si la app dejó datos, recargar.
local function source(w)
  w.source:Set(T(ns.perf.has() and "perfBy" or "web"), { { T("webL"), "https://rebirthknights.fun/registros", U.SRC.guild } })
  w.reload:SetLabel(T("reload")); w.reload.tip = T("reloadTip")
end
local function footer(w)
  local ft = CreateFrame("Frame", nil, w); ft:SetPoint("BOTTOMLEFT", LIST + 1, 1); ft:SetPoint("BOTTOMRIGHT", -1, 1); ft:SetHeight(U.sourceHeight(1)); U.fill(ft, C.sub, 1)
  w.source = U.source(ft); w.source:SetPoint("TOPLEFT", 0, 0); w.source:SetPoint("BOTTOMRIGHT", 0, 0)
  w.reload = U.button(ft, "", nil, function()
    if InCombatLockdown and InCombatLockdown() then return end
    if C_UI and C_UI.Reload then C_UI.Reload() elseif ReloadUI then ReloadUI() end
  end, { h = 20 }); w.reload:SetPoint("TOPRIGHT", -12, -3)
  w.ds:SetPoint("BOTTOMRIGHT", -12, U.sourceHeight(1) + 8)
end
local function cell(r, k, x, width, s, justify)
  local f = r.cells[k]
  if not f then f = U.font(r, "GameFontHighlightSmall", C.text, justify or "LEFT"); if f.SetWordWrap then f:SetWordWrap(false) end; r.cells[k] = f end
  f:ClearAllPoints(); f:SetPoint("LEFT", x, 0); f:SetWidth(width); f:SetText(s); f:Show()
end
local function head(w, y, cols)
  for _, c in ipairs(cols) do text(w, "GameFontNormalSmall", c[2], y, U.upper(T(c[1])), C.muted, c[3]) end
  return y - 18
end
local function empty(w, a, b)
  text(w, "GameFontNormal", 0, -8, a); text(w, "GameFontHighlightSmall", 0, -30, b or "", C.muted)
end
local function finish(w, y) w.child:SetHeight(math.max(1, -y)) end
-- Elementos de la lista de la izquierda: { título, bajada, elegido, al tocar, encabezado }.
local function list(w, all, y0)
  local y = y0 or -6
  for i, x in ipairs(all) do
    local b = w.items[i]
    if not b then
      b = CreateFrame("Button", nil, w.lc); w.items[i] = b
      b.bgT = U.fill(b, C.hover, 1); b.line = U.tex(b, "ARTWORK", C.gold); b.line:SetWidth(2); b.line:SetPoint("TOPLEFT"); b.line:SetPoint("BOTTOMLEFT")
      b.a = U.font(b, "GameFontHighlight", C.text, "LEFT"); b.b = U.font(b, "GameFontHighlightSmall", C.muted, "LEFT")
      for _, f in ipairs({ b.a, b.b }) do f:SetWidth(LIST - 26); if f.SetWordWrap then f:SetWordWrap(false) end end
    end
    local hd, two = x.head, x.sub and x.sub ~= ""
    local h = hd and 24 or two and 38 or 24
    b:SetHeight(h); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 4, y); b:SetPoint("RIGHT", w.lc, "RIGHT", -4, 0)
    b.a:ClearAllPoints(); b.a:SetPoint("TOPLEFT", hd and 6 or 10, two and -5 or -6); b.a:SetText(hd and hex(U.HEX.gold, x.title) or x.title)
    b.b:ClearAllPoints(); b.b:SetPoint("TOPLEFT", 10, -21); b.b:SetText(two and x.sub or "")
    b.bgT:SetAlpha(x.on and 1 or 0); b.line:SetShown(x.on and true or false)
    b.text = x.title
    if not b.r then b.r = U.font(b, "GameFontHighlightSmall", C.text, "RIGHT"); b.r:SetPoint("TOPRIGHT", -8, -6) end
    b.r:SetText(x.right or ""); b.a:SetWidth(LIST - (x.right and 60 or 26))
    b:SetScript("OnClick", x.click); if b.EnableMouse then b:EnableMouse(not hd) end
    b:Show()
    y = y - h - 1
  end
  for i = #all + 1, #w.items do w.items[i]:Hide() end
  w.lc:SetHeight(-y + 4)
end

-- ── Encuentros ───────────────────────────────────────────────────────────────────────────
local ewin, esel, efight -- banda elegida (su hora de inicio) y la pelea abierta
local emetric = "mDamage"
local function sessions() return (ns.db and ns.db() or {}).sessions or {} end
-- Las que anotó el addon más las que solo están en el registro de combate, de la más vieja a la más nueva.
local function allSessions()
  local out = {}
  for i, s in ipairs(sessions()) do out[i] = s end
  for _, s in ipairs(ns.perf.orphans(out)) do out[#out + 1] = s end
  table.sort(out, function(a, b) return (a.startedAt or 0) < (b.startedAt or 0) end)
  return out
end
local function counts(s)
  local k, x = 0, 0
  for _, e in ipairs(s.encounters or {}) do if e.kill then k = k + 1 elseif e.finish then x = x + 1 end end
  return k, x
end
local refreshEnc
local METRICS = { { "mDamage", "damage" }, { "mHeal", "heal" }, { "mScore", "score" }, { "mTaken", "taken" }, { "mAvoid", "avoid" }, { "mDeaths", "deaths" }, { "mUtil", "kicks" } }
-- Una pelea del registro, jugador por jugador.
local function fightView(f)
  local key = "damage"
  for _, m in ipairs(METRICS) do if m[1] == emetric then key = m[2] end end
  text(ewin, "GameFontNormalLarge", 0, 0, f.name .. "  " .. (f.kill and hex(U.HEX.green, T("kill")) or hex(U.HEX.red, T("wipe"))), C.gold)
  text(ewin, "GameFontHighlightSmall", 0, -22, ("%s  ·  %s  ·  %s"):format(date("%d/%m/%Y %H:%M", f.at), dur(f.sec), f.instance), C.muted)
  local labels = {}
  for _, m in ipairs(METRICS) do labels[m[1]] = T(m[1]) end
  ewin.tabs:Show(); ewin.tabs:Update(emetric, nil, nil, labels)
  local y, l, sum, top = -84, {}, 0, 0
  for _, p in ipairs(f.players) do
    local v = p[key] or 0
    if key == "kicks" then v = p.kicks + p.dispels end
    if v > 0 then l[#l + 1] = { p = p, v = v }; sum = sum + v; top = math.max(top, v) end
  end
  table.sort(l, function(a, b) if a.v ~= b.v then return a.v > b.v end; return a.p.name < b.p.name end)
  local note = key == "avoid" and not f.rules and "noRules" or key == "score" and #l == 0 and "tooShort" or #l == 0 and "noOne"
  if note then text(ewin, "GameFontHighlightSmall", 0, y, T(note), C.muted); return finish(ewin, y - 24) end
  local name, num = { "pj", 30, 170 }, 78
  if key == "score" then y = head(ewin, y, { name, { "score", 206, 60 }, { "out", 274, 60 }, { "act", 340, 86 }, { "avo", 430, 92 }, { "sur", 526, 78 } })
  elseif key == "deaths" then y = head(ewin, y, { name, { "deaths", 210, num }, { "sur", 290, num } })
  elseif key == "kicks" then y = head(ewin, y, { name, { "kicks", 210, num }, { "dispels", 290, num } })
  else y = head(ewin, y, { name, { "total", 400, num }, { "perSec", 480, num }, { "share", 566, 40 } }) end
  for i, x in ipairs(l) do
    local r, p = row(ewin, y), x.p; y = y - 24
    cell(r, "n", 4, 22, hex(U.HEX.muted, i)); cell(r, "a", 30, 170, colored(p.name, U.classOf(p.name)))
    if key == "score" then
      cell(r, "b", 206, 60, scoreText(p.score))
      cell(r, "c", 274, 60, p.out and tostring(p.out) or "—"); cell(r, "d", 340, 80, p.act and tostring(p.act) or "—"); cell(r, "e", 430, 80, p.avo and tostring(p.avo) or "—"); cell(r, "f", 526, 60, p.sur and tostring(p.sur) or "—")
    elseif key == "deaths" then cell(r, "b", 210, num, p.deaths); cell(r, "c", 290, num, dur(p.alive))
    elseif key == "kicks" then cell(r, "b", 210, num, p.kicks); cell(r, "c", 290, num, p.dispels)
    else
      bar(r, 210, 180, x.v / top, U.classOf(p.name) and U.classColor(U.classOf(p.name)) or (key == "heal" and C.green or (key == "taken" or key == "avoid") and C.red or C.gold))
      cell(r, "b", 400, num, big(x.v)); cell(r, "c", 480, num, big(x.v / math.max(1, f.sec))); cell(r, "d", 566, 40, math.floor(100 * x.v / sum + 0.5) .. " %")
    end
  end
  finish(ewin, y - 8)
end
function refreshEnc()
  if not ewin or not ewin:IsShown() then return end
  ewin.title:SetText(T("enc"))
  local all, items = allSessions(), {}
  local cur = #all
  for i, s in ipairs(all) do if s.startedAt == esel then cur = i end end
  esel = all[cur] and all[cur].startedAt
  for i = #all, 1, -1 do
    local s = all[i]
    local k, x = counts(s)
    items[#items + 1] = { title = (s.instance and s.instance.name) or "?", on = i == cur, click = function() esel = s.startedAt; efight = nil; ewin.ds:Top(); refreshEnc() end,
      sub = date("%d/%m %H:%M", s.startedAt or 0) .. "  " .. hex(U.HEX.green, k) .. " / " .. hex(U.HEX.red, x) .. (not s.endedAt and s == sessions()[#sessions()] and ("  " .. hex(U.HEX.gold, T("now"))) or "") }
  end
  list(ewin, items); reset(ewin)
  local s = all[cur]
  ewin.tabs:Hide(); ewin.back:SetShown(efight ~= nil); ewin.back:SetLabel(T("back"))
  source(ewin)
  if not s then empty(ewin, T("enc0"), T("enc0sub")); return finish(ewin, -60) end
  if efight then return fightView(efight) end
  local k, x = counts(s)
  local people, n = {}, 0
  for _, p in pairs(s.roster or {}) do n = n + 1; people[n] = p end
  table.sort(people, function(a, b) if (a.class or "") ~= (b.class or "") then return (a.class or "") < (b.class or "") end; return (a.full or a.name or "") < (b.full or b.name or "") end)
  text(ewin, "GameFontNormalLarge", 0, 0, (s.instance and s.instance.name) or "?", C.gold)
  text(ewin, "GameFontHighlightSmall", 0, -22, date("%d/%m/%Y %H:%M", s.startedAt or 0) .. (s.instance and s.instance.difficulty and s.instance.difficulty ~= "" and ("  ·  " .. s.instance.difficulty) or ""), C.muted)
  local y = kpis(ewin, -44, { { "kills", k }, { "wipes", x }, { "time", dur((s.endedAt or time()) - (s.startedAt or time())) }, { "people", n } })
  text(ewin, "GameFontNormal", 0, y, T("tries"), C.gold); y = y - 22
  if #(s.encounters or {}) == 0 then text(ewin, "GameFontHighlightSmall", 0, y, T("noTries"), C.muted); y = y - 24
  else
    y = head(ewin, y, { { "boss", 8, 240 }, { "res", 260, 120 }, { "dur", 390, 90 }, { "at", 490, 60 } })
    for _, e in ipairs(s.encounters) do
      local r = row(ewin, y); y = y - 24
      cell(r, "a", 8, 240, e.name or "?")
      cell(r, "b", 260, 120, e.kill and (U.ICON.check .. " " .. hex(U.HEX.green, T("kill"))) or e.finish and hex(U.HEX.red, T("wipe")) or hex(U.HEX.muted, T("open")))
      cell(r, "c", 390, 90, e.finish and dur(e.finish - e.start) or "—")
      cell(r, "d", 490, 50, date("%H:%M", e.start or 0))
      local f = ns.perf.match(e)
      if f then
        cell(r, "e", 545, 60, hex(U.HEX.gold, U.ICON.arrow))
        r:SetScript("OnClick", function() efight = f; ewin.ds:Top(); refreshEnc() end)
        r.onEnter = function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(T("detail"), 1, 1, 1); GameTooltip:Show() end
      end
    end
  end
  y = y - 14
  text(ewin, "GameFontNormal", 0, y, T("who"), C.gold); y = y - 22
  for i, p in ipairs(people) do
    text(ewin, "GameFontHighlightSmall", (i - 1) % 3 * 200, y - math.floor((i - 1) / 3) * 18, colored(p.full or p.name, p.class), nil, 194)
  end
  finish(ewin, y - math.ceil(#people / 3) * 18 - 8)
end
function ns.openEncounters()
  if not ewin then
    ewin = page("RebirthTrackEncountersFrame", T("enc"))
    footer(ewin)
    ewin.back = U.button(ewin.child, "", nil, function() efight = nil; ewin.ds:Top(); refreshEnc() end); ewin.back:SetPoint("TOPRIGHT", 0, 0)
    ewin.tabs = U.tabs(ewin.child, -46, METRICS, function(k) emetric = k; refreshEnc() end)
  end
  ewin:Show(); refreshEnc()
end

-- ── Jugadores ────────────────────────────────────────────────────────────────────────────
local pwin, psel, pfilter = nil, nil, ""
local refreshPl
-- Grupo de ahora; si no hay, la última banda; y además los que tienen botín anotado.
local function people()
  local out, seen = {}, {}
  local function add(where, name, cls)
    if not name or name == "" then return end
    for _, p in ipairs(out) do if same(p.name, name) then p.cls = p.cls or cls; return end end
    out[#out + 1] = { name = short(name), cls = cls, where = where }
  end
  local n = GetNumGroupMembers and GetNumGroupMembers() or 0
  local raid = IsInRaid and IsInRaid()
  for i = 1, n do
    local u = raid and ("raid" .. i) or (i == n and "player" or "party" .. i)
    add("group", (GetUnitName and GetUnitName(u, true)) or UnitName(u), select(2, UnitClass(u)))
  end
  local all = sessions()
  if n == 0 and #all > 0 then for _, p in pairs(all[#all].roster or {}) do add("last", p.full or p.name, p.class) end end
  for _, x in ipairs(ns._loot and ns._loot.history() or {}) do
    if not seen[x.name] then seen[x.name] = true; add("all", x.name, U.classOf(x.name)) end
  end
  for _, p in ipairs(ns.perf.data().players) do add("log", p.name, U.classOf(p.name)) end
  table.sort(out, function(a, b) return a.name:lower() < b.name:lower() end)
  return out
end
local function profile(name)
  local got, lost, raids = {}, {}, 0
  for _, x in ipairs(ns._loot and ns._loot.history() or {}) do
    if same(x.name, name) then table.insert(x.won and got or lost, x) end
  end
  for _, s in ipairs(sessions()) do
    for _, p in pairs(s.roster or {}) do if same(p.full or p.name, name) then raids = raids + 1; break end end
  end
  return got, lost, raids, ns.councilWeb and ns.councilWeb(name)
end
function refreshPl()
  if not pwin or not pwin:IsShown() then return end
  pwin.title:SetText(T("pl")); pwin.search.ph:SetText(T("search"))
  local all, items, last = people(), {}, nil
  for _, where in ipairs({ "group", "last", "log", "all" }) do
    for _, p in ipairs(all) do
      if p.where == where and (pfilter == "" or p.name:lower():find(pfilter, 1, true)) then
        if last ~= where then items[#items + 1] = { title = T(where), head = true }; last = where end
        psel = psel or p.name
        local sc = ns.perf.of(p.name)
        items[#items + 1] = { title = colored(p.name, p.cls), right = sc and scoreText(sc.score), on = psel == p.name, click = function() psel = p.name; pwin.ds:Top(); refreshPl() end }
      end
    end
  end
  if #items == 0 then items[1] = { title = T("nobody"), head = true } end
  list(pwin, items); reset(pwin)
  local cur
  for _, p in ipairs(all) do if p.name == psel then cur = p end end
  for _, b in ipairs({ pwin.whisper, pwin.hist, pwin.inspect }) do b:SetShown(cur ~= nil) end
  if not cur then empty(pwin, T("pick")); return finish(pwin, -40) end
  pwin.whisper:SetLabel(T("whisper")); pwin.hist:SetLabel(T("hist")); pwin.inspect:SetLabel(T("target"))
  local got, lost, raids, web = profile(cur.name)
  local cls = cur.cls
  text(pwin, "GameFontNormalLarge", 0, 0, colored(cur.name, cls))
  text(pwin, "GameFontHighlightSmall", 0, -22, (cls and LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[cls]) or "", C.muted)
  local pf = ns.perf.of(cur.name)
  local y
  if ns.perf.has() then
    local m, a = ns.perf.merit(cur.name), ns.perf.attendance(cur.name)
    y = kpis(pwin, -44, { { "merit", scoreText(m) }, { "perf", scoreText(pf and pf.score) }, { "raids", web and web.attended or "—", a and T("raidsPct"):format(math.floor(a + 0.5)) }, { "got", #got } })
    text(pwin, "GameFontHighlightSmall", 0, y + 4, T("meritTip"), C.muted); y = y - 20
  else y = kpis(pwin, -44, { { "raids", web and web.attended or "—" }, { "got", #got }, { "askedN", #lost }, { "withMe", raids } }) end
  if pf then
    text(pwin, "GameFontNormal", 0, y, T("loses"), C.gold); text(pwin, "GameFontHighlightSmall", 200, y - 2, T("ofFights"):format(pf.fights), C.muted); y = y - 22
    for _, x in ipairs(ns.perf.lost(pf)) do
      local r = row(pwin, y); y = y - 24
      cell(r, "a", 8, 130, T(x[1] == "out" and "out_" .. pf.role or x[1])); bar(r, 144, 250, x[2] / 100, C[grade(x[2])] or C.gold)
      cell(r, "b", 406, 50, scoreText(x[2])); cell(r, "c", 460, 140, x[3] >= 0.05 and hex(U.HEX.muted, T("points"):format(dec(x[3]))) or "")
    end
    y = y - 14
    text(pwin, "GameFontNormal", 0, y, T("lastB"), C.gold); y = y - 22
    y = head(pwin, y, { { "boss", 8, 170 }, { "score", 186, 60 }, { pf.role == "h" and "mHeal" or "mDamage", 340, 80 }, { "deaths", 430, 60 }, { "at", 500, 90 } })
    for _, x in ipairs(ns.perf.fightsOf(cur.name, 10)) do
      local r, f, p = row(pwin, y), x.f, x.p; y = y - 24
      cell(r, "a", 8, 170, (f.kill and U.ICON.check .. " " or "") .. f.name)
      cell(r, "b", 186, 40, p.score and scoreText(p.score) or hex(U.HEX.muted, T("noScore")))
      if p.score then bar(r, 230, 96, p.score / 100, C[grade(p.score)] or C.gold) end
      cell(r, "c", 340, 84, big((p.role == "h" and p.heal or p.damage) / math.max(1, f.sec)) .. "/s"); cell(r, "d", 430, 60, p.deaths > 0 and hex(U.HEX.red, p.deaths) or "0"); cell(r, "e", 500, 90, hex(U.HEX.muted, date("%d/%m %H:%M", f.at)))
    end
    y = y - 14
  end
  local function block(title, l, none)
    if #l == 0 and not none then return end
    text(pwin, "GameFontNormal", 0, y, title, C.gold); y = y - 22
    if #l == 0 then text(pwin, "GameFontHighlightSmall", 0, y, none, C.muted); y = y - 24 end
    for _, x in ipairs(l) do
      local r = row(pwin, y, 26); y = y - 26
      r.ic:SetItem(x.item); r.ic:Show()
      cell(r, "a", 34, 320, itemLink(x.item)); cell(r, "b", 362, 150, x.resp ~= "" and x.resp or x.how); cell(r, "c", 520, 80, hex(U.HEX.muted, date("%d/%m", x.at)))
    end
    y = y - 14
  end
  block(T("recvd"), got, T("nothing")); block(T("lost"), lost)
  source(pwin)
  finish(pwin, y)
end
function ns.openPlayers(name)
  if not pwin then
    pwin = page("RebirthTrackPlayersFrame", T("pl"))
    pwin.search = U.input(pwin.side, LIST - 16, 24, T("search")); pwin.search:SetPoint("TOPLEFT", 8, -8)
    pwin.search:SetScript("OnTextChanged", function(self) pwin.search.updatePlaceholder(self); pfilter = (self:GetText() or ""):lower():gsub("^%s+", ""); pwin.ls:Top(); refreshPl() end)
    pwin.ls:SetPoint("TOPLEFT", 0, -38)
    footer(pwin)
    pwin.hist = U.button(pwin.child, "", nil, function() if ns.openLootHistory then ns.openLootHistory(psel) end end); pwin.hist:SetPoint("TOPRIGHT", 0, 0)
    -- Su equipo se ve con la ventana del juego: hay que tenerlo cerca y a la vista.
    pwin.inspect = U.button(pwin.child, "", nil, function()
      for i = 1, GetNumGroupMembers and GetNumGroupMembers() or 0 do
        local u = (IsInRaid and IsInRaid() and "raid" or "party") .. i
        if UnitExists and UnitExists(u) and same((GetUnitName and GetUnitName(u, true)) or UnitName(u), psel) and InspectUnit then pcall(InspectUnit, u) end
      end
    end); pwin.inspect:SetPoint("RIGHT", pwin.hist, "LEFT", -6, 0)
    pwin.whisper = U.button(pwin.child, "", "pri", function()
      local to = ns.whisperName and ns.whisperName(psel) or psel
      if ChatFrame_OpenChat then pcall(ChatFrame_OpenChat, "/w " .. to .. " ") end
    end); pwin.whisper:SetPoint("RIGHT", pwin.inspect, "LEFT", -6, 0)
  end
  if name then psel = short(name) end
  pwin:Show(); refreshPl()
end

-- ── Entregas (botín maestro) ─────────────────────────────────────────────────────────────
local dwin, dtab = nil, "pend"
local TRADE = 7200 -- lo despojado se puede intercambiar por 2 horas
local function deliveries()
  local pend, late, done = {}, {}, {}
  local K = ns._council
  for i = #(K and K.state.order or {}), 1, -1 do
    local s = K.state.sessions[K.state.order[i]]
    if s and s.ml == UnitGUID("player") then
      for n, it in pairs(s.items) do
        local a = it.award
        if a and it.item and (a.how == "trade" or a.how == "de") then
          local left = it.addedAt and it.addedAt + TRADE - time() or nil
          table.insert(it.delivered and done or (left and left < 0) and late or pend, { s = s, n = n, it = it, left = left })
        end
      end
    end
  end
  table.sort(pend, function(a, b) return (a.left or 1e9) < (b.left or 1e9) end)
  table.sort(done, function(a, b) return a.it.delivered > b.it.delivered end)
  table.sort(late, function(a, b) return (a.it.award.at or 0) > (b.it.award.at or 0) end)
  return pend, done, late
end
function ns.deliveriesBadge() return #(deliveries()) end
local refreshDel
function refreshDel()
  if not dwin or not dwin:IsShown() then return end
  dwin.title:SetText(T("del"))
  local pend, done, late = deliveries()
  local tabs = { { "pend", "dPend", pend }, { "done", "dDone", done }, { "late", "dLate", late } }
  local items, cur = {}, pend
  for _, t in ipairs(tabs) do
    if t[1] == dtab then cur = t[3] end
    items[#items + 1] = { title = T(t[2]) .. "  " .. hex(U.HEX.muted, #t[3]), on = t[1] == dtab, click = function() dtab = t[1]; dwin.ds:Top(); refreshDel() end }
  end
  list(dwin, items); reset(dwin)
  if #cur == 0 then empty(dwin, T(dtab == "done" and "noneDone" or "none"), dtab ~= "done" and T("noneSub") or ""); return finish(dwin, -60) end
  local y = head(dwin, 0, { { "item", 8, 210 }, { "to", 236, 140 }, { "ans", 380, 70 }, { dtab == "done" and "when" or "left", 452, 60 } })
  for _, d in ipairs(cur) do
    local r = row(dwin, y, 30); y = y - 30
    local id, a = itemId(d.it.item), d.it.award
    r.ic:SetItem(id); r.ic:Show()
    cell(r, "a", 32, 198, itemLink(id))
    cell(r, "b", 236, 140, a.how == "de" and hex(U.HEX.muted, T("dis")) or colored(a.to))
    cell(r, "c", 380, 68, (a.kind or "") ~= "" and T(a.kind) or "")
    cell(r, "d", 452, 60, dtab == "done" and date("%d/%m %H:%M", d.it.delivered) or dtab == "late" and hex(U.HEX.red, T("late"))
      or d.left and hex(d.left < 1200 and U.HEX.amber or U.HEX.text, T("min"):format(math.floor(d.left / 60))) or "—")
    if dtab ~= "done" then
      if not r.b1 then
        r.b1 = U.button(r, "", "pri", function(self) ns._council.deliver(self.d.s, self.d.n); refreshDel() end, { h = 21 }); r.b1:SetPoint("RIGHT", -4, 0)
        r.b2 = U.iconButton(r, 21, "", function(self) ns._council.markDelivered(self.d.s, self.d.n, self.d.it.award.to); refreshDel() end); r.b2:SetPoint("RIGHT", r.b1, "LEFT", -4, 0)
      end
      r.b1.d, r.b2.d = d, d
      local near = ns._council.inRange(a.to) and true or false
      r.b1:SetLabel(T("give")); r.b1:SetEnabled(near and dtab == "pend"); r.b1:Show(); r.b2:SetLabel(U.ICON.check); r.b2.tip = T("markTip"); r.b2:Show()
      r.onEnter = not near and function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(T("far"), 1, 1, 1, true); GameTooltip:Show() end or nil
    end
  end
  text(dwin, "GameFontHighlightSmall", 0, y - 12, T("foot"), C.muted)
  finish(dwin, y - 34)
end
function ns.openDeliveries()
  if not dwin then
    dwin = page("RebirthTrackDeliveriesFrame", T("del"))
    dwin.tick = 0
    dwin:SetScript("OnUpdate", function(_, e) dwin.tick = dwin.tick + (e or 0); if dwin.tick > 2 then dwin.tick = 0; refreshDel() end end)
  end
  dwin:Show(); refreshDel()
end
function ns.refreshRecords() refreshEnc(); refreshPl(); refreshDel() end

ns._records = { same = same, metric = function(k) emetric = k; refreshEnc() end, allSessions = allSessions, people = people, profile = profile, deliveries = deliveries,
  wins = function() return ewin, pwin, dwin end, tab = function(t) dtab = t; refreshDel() end }
