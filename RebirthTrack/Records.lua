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
    merit = "Mérito", perf = "Rendimiento", meritTip = "60 % asistencia y 40 % rendimiento. La asistencia se mide contra quien más bandas fue.",
    loses = "Dónde pierde puntos", noLoss = "No pierde puntos.", out = "Salida", out_d = "Daño", out_h = "Sanación", act = "Tiempo activo", avo = "Daño evitable", sur = "Tiempo vivo", points = "-%s puntos", ofFights = "Promedio de %d peleas", ofFight1 = "De %d pelea",
    lastB = "Últimos jefes", score = "Puntaje", deaths = "Muertes", noScore = "corto", log = "Con registro",
    back = "Volver a la banda", detail = "Ver el detalle", mDamage = "Daño", mHeal = "Sanación", mScore = "Puntaje", mTaken = "Recibido", mAvoid = "Evitable", mDeaths = "Muertes", mUtil = "Cortes",
    roleD = "DPS", roleH = "Sanador", roleT = "Tanque", roleDs = "DPS", roleHs = "Sanadores", roleTs = "Tanques", roleAll = "Todos", dps = "DPS", hps = "SPS", raidDps = "Daño por segundo", raidHps = "Sanación por segundo", peak = "pico %s  ·  promedio %s",
    noLine = "El gráfico por segundo aparece en las peleas leídas con la app 0.7.1 o superior.", weighs = "pesa %s", why_out = "Contra los mejores de su rol en esa pelea.", why_act = "Cuánto del tiempo estuvo haciendo algo.", why_avo = "Golpes que se podían esquivar.", why_sur = "Cuánto de la pelea estuvo en pie.",
    actS = "Activo", surS = "Vivo", tabSum = "Resumen", tabRaids = "Bandas", tabLoot = "Botín", bosses = "Jefes de la noche", bestN = "Mejores puntajes de la noche", best = "mejor %s", try1 = "%d intento", tryN = "%d intentos", killsS = "Muertos",
    nightAvg = "Promedios de esa noche. Cada rol se compara con los suyos.", pickRow = "Tocá a un jugador para ver de dónde sale su puntaje, o un título para ordenar.", seeProfile = "Tocá para ver todo lo de este jugador.",
    fight1 = "%d pelea", fightN = "%d peleas", kill1 = "%d jefe muerto", killN = "%d jefes muertos", death1 = "%d muerte", deathN = "%d muertes", attend = "Asistencia", nights = "Últimas bandas", noNights = "No está en ninguna banda anotada.", noFights = "Todavía no hay peleas en el registro.",
    pj = "Jugador", total = "Total", perSec = "Por segundo", share = "%", kicks = "Cortes", dispels = "Disipó", noOne = "Nadie en esta pelea.", noRules = "Todavía no hay una lista de daño evitable para este jefe.", tooShort = "Duró menos de un minuto: no se puntúa.",
    pl = "Jugadores", search = "Buscar jugador", group = "En el grupo", last = "Última banda", all = "Con botín", raids = "Bandas (8 sem.)", got = "Ítems recibidos", askedN = "Fueron para otro", withMe = "Bandas con vos",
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
    merit = "Merit", perf = "Performance", meritTip = "60% attendance and 40% performance. Attendance is measured against whoever raided the most.",
    loses = "Where points are lost", noLoss = "No points lost.", out = "Output", out_d = "Damage", out_h = "Healing", act = "Active time", avo = "Avoidable damage", sur = "Time alive", points = "-%s points", ofFights = "Average of %d fights", ofFight1 = "From %d fight",
    lastB = "Latest bosses", score = "Score", deaths = "Deaths", noScore = "short", log = "In the log",
    back = "Back to the raid", detail = "See the breakdown", mDamage = "Damage", mHeal = "Healing", mScore = "Score", mTaken = "Taken", mAvoid = "Avoidable", mDeaths = "Deaths", mUtil = "Interrupts",
    roleD = "DPS", roleH = "Healer", roleT = "Tank", roleDs = "DPS", roleHs = "Healers", roleTs = "Tanks", roleAll = "Everyone", dps = "DPS", hps = "HPS", raidDps = "Damage per second", raidHps = "Healing per second", peak = "peak %s  ·  average %s",
    noLine = "The per-second chart shows up on fights read with app 0.7.1 or later.", weighs = "counts %s", why_out = "Against the best of their role in that fight.", why_act = "How much of the time they were doing something.", why_avo = "Hits that could have been dodged.", why_sur = "How much of the fight they were standing.",
    actS = "Active", surS = "Alive", tabSum = "Summary", tabRaids = "Raids", tabLoot = "Loot", bosses = "Bosses that night", bestN = "Best scores that night", best = "best %s", try1 = "%d try", tryN = "%d tries", killsS = "Kills",
    nightAvg = "Averages for that night. Each role is compared with its own.", pickRow = "Click a player to see where their score comes from, or a title to sort.", seeProfile = "Click to see everything about this player.",
    fight1 = "%d fight", fightN = "%d fights", kill1 = "%d boss killed", killN = "%d bosses killed", death1 = "%d death", deathN = "%d deaths", attend = "Attendance", nights = "Latest raids", noNights = "Not in any recorded raid.", noFights = "No fights in the log yet.",
    pj = "Player", total = "Total", perSec = "Per second", share = "%", kicks = "Interrupts", dispels = "Dispels", noOne = "No one in this fight.", noRules = "There is no avoidable damage list for this boss yet.", tooShort = "It lasted under a minute: not scored.",
    pl = "Players", search = "Search player", group = "In the group", last = "Last raid", all = "With loot", raids = "Raids (8 wks)", got = "Items received", askedN = "Went to others", withMe = "Raids with you",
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
local function colored(name, cls) return hex(clsHex(cls or ns.ui.classOf(name)), short(ns.ui.fullName(short(name)))) end
-- El de una banda anotada: las de antes de la 0.34.0 traen solo el nombre; el GUID dice quién es.
local function rosterName(p, guid) return ns.ui.fullName(short(p.full or p.name), guid) end
local function itemLink(id)
  if not id then return "?" end
  local link
  if C_Item and C_Item.GetItemInfo then link = select(2, C_Item.GetItemInfo(id)) elseif GetItemInfo then link = select(2, GetItemInfo(id)) end
  return link or ((ns.lang and ns.lang() == "en" and "Item " or "Ítem ") .. id)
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
  return r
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
-- Elementos de la lista de la izquierda: { título, bajada, elegido, al tocar, encabezado, ícono o clase, sangría }.
local function list(w, all, y0)
  local y = y0 or -6
  for i, x in ipairs(all) do
    local b = w.items[i]
    if not b then
      b = CreateFrame("Button", nil, w.lc); w.items[i] = b
      b.bgT = U.fill(b, C.hover, 1); b.line = U.tex(b, "ARTWORK", C.gold); b.line:SetWidth(2); b.line:SetPoint("TOPLEFT"); b.line:SetPoint("BOTTOMLEFT")
      b.a = U.font(b, "GameFontHighlight", C.text, "LEFT"); b.b = U.font(b, "GameFontHighlightSmall", C.muted, "LEFT")
      b.m = U.medal(b, 28); b.r = U.font(b, "GameFontNormalLarge", C.text, "RIGHT"); b.r:SetPoint("RIGHT", -8, 0)
      for _, f in ipairs({ b.a, b.b }) do if f.SetWordWrap then f:SetWordWrap(false) end end
    end
    local hd, two, ic = x.head, x.sub and x.sub ~= "", x.cls or x.icon
    local h, x0 = hd and 24 or (two or ic) and 40 or 24, (x.indent or 0) + (hd and 6 or ic and 44 or 10)
    local tw = LIST - x0 - (x.right and 52 or 16)
    b:SetHeight(h); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 4, y); b:SetPoint("RIGHT", w.lc, "RIGHT", -4, 0)
    b.m:SetShown(ic ~= nil and not hd); if ic then b.m:ClearAllPoints(); b.m:SetPoint("LEFT", (x.indent or 0) + 9, 0); b.m:Set(x.cls, x.icon, not x.cls and (x.iconC or C.gold) or nil) end
    b.a:ClearAllPoints(); b.a:SetPoint("TOPLEFT", x0, two and -6 or (ic and -13 or -6)); b.a:SetWidth(tw); b.a:SetText(hd and hex(U.HEX.gold, x.title) or x.title)
    b.b:ClearAllPoints(); b.b:SetPoint("TOPLEFT", x0, -23); b.b:SetWidth(tw); b.b:SetText(two and x.sub or "")
    b.bgT:SetAlpha(x.on and 1 or 0); b.line:SetShown(x.on and true or false)
    b.text = x.title
    b.r:SetText(x.right or "")
    b:SetScript("OnClick", x.click); if b.EnableMouse then b:EnableMouse(not hd) end
    b:Show()
    y = y - h - 1
  end
  for i = #all + 1, #w.items do w.items[i]:Hide() end
  w.lc:SetHeight(-y + 4)
end

-- ── Estadísticas ─────────────────────────────────────────────────────────────────────────
local CW = W - LIST - 26
local ROLE = { d = { "dps", "roleD", "red" }, h = { "healer", "roleH", "green" }, t = { "tank", "roleT", "amber" } }
local PART = { act = "reload", avo = "mechanics", sur = "restore" }
local function pct(x) return math.floor((x or 0) + 0.5) .. (ns.lang and ns.lang() == "en" and "%" or " %") end
local function n0(x) return tostring(math.floor((x or 0) + 0.5)) end
local function tint(name) return U.classOf(name) and U.classColor(U.classOf(name)) or C.text end
local function heading(w, y, s, note)
  local f = take(w, "head", function()
    local o = CreateFrame("Frame", nil, w.child); o:SetHeight(20); o.cells = {}
    o.cells.a = U.font(o, "GameFontNormal", C.gold, "LEFT"); o.cells.a:SetPoint("LEFT", 0, 0)
    o.cells.b = U.font(o, "GameFontHighlightSmall", C.muted, "RIGHT"); o.cells.b:SetPoint("RIGHT", 0, 0)
    return o
  end)
  f:SetPoint("TOPLEFT", 0, y); f:SetWidth(CW); f.cells.a:SetText(s); f.cells.b:SetText(note or "")
  return y - 26
end
local function note(w, y, s) text(w, "GameFontHighlightSmall", 0, y, s, C.muted); return y - 22 end
-- Encabezado: medallón, nombre grande, rol, una bajada y, si hay puntaje, el anillo.
local function hero(w, y, o)
  local h = o.h or 84
  local f = take(w, "hero", function()
    local b = CreateFrame("Button", nil, w.child); U.fill(b, C.sub, 1); U.edge(b, C.line, 1); b.wash = U.wash(b, CW * 0.75); b.cells = {}
    b.m = U.medal(b, 56); b.m:SetPoint("TOPLEFT", 14, -14)
    local n, r, s = U.font(b, "GameFontNormalHuge", C.text, "LEFT"), U.font(b, "GameFontHighlight", C.text, "LEFT"), U.font(b, "GameFontHighlightSmall", C.muted, "LEFT")
    n:SetPoint("TOPLEFT", 84, -13); s:SetPoint("TOPLEFT", 84, -58)
    for _, x in ipairs({ n, r, s }) do if x.SetWordWrap then x:SetWordWrap(false) end end
    b.ri = ns.shell.glyph(b, "dps", 14); b.ri:SetPoint("TOPLEFT", 84, -38)
    b.cells.n, b.cells.r, b.cells.s = n, r, s
    b.g = U.gauge(b, 84); b.g:SetPoint("TOPRIGHT", -14, -(h - 84) / 2)
    return b
  end)
  f:SetSize(CW, h); f:SetPoint("TOPLEFT", 0, y)
  local c, ro, tw = o.color or C.gold, ROLE[o.role or ""], CW - 100 - (o.gauge and 96 or 0)
  f.wash:SetVertexColor(c[1], c[2], c[3], 0.16); f.m:Set(o.cls, o.icon, not o.cls and c or nil)
  f.cells.n:SetText(o.name); f.cells.n:SetTextColor(c[1], c[2], c[3]); f.cells.n:SetWidth(tw)
  f.ri:SetShown(ro ~= nil); if ro then f.ri:SetTexture("Interface\\AddOns\\RebirthTrack\\media\\" .. ro[1]); f.ri:SetColor(C[ro[3]]) end
  f.cells.r:ClearAllPoints(); f.cells.r:SetPoint("TOPLEFT", ro and 104 or 84, -39); f.cells.r:SetWidth(tw - 20)
  f.cells.r:SetText(o.line or ro and hex(U.HEX[ro[3]], T(ro[2])) or ""); f.cells.s:SetText(o.sub or ""); f.cells.s:SetWidth(tw)
  f.g:SetShown(o.gauge and true or false); if o.gauge then f.g:Set(o.score, o.score and C[grade(o.score)], o.label) end
  f:SetScript("OnClick", o.click)
  return y - h - 8
end
-- Cifras en una sola franja: { { rótulo, valor }, … }.
local function cards(w, y, l)
  local f = take(w, "cards", function() local b = CreateFrame("Frame", nil, w.child); U.fill(b, C.sub, 1); U.edge(b, C.line, 1); b.cells, b.sep = {}, {}; return b end)
  f:SetSize(CW, 54); f:SetPoint("TOPLEFT", 0, y)
  local cw = CW / #l
  for i = 1, math.max(#l, #f.sep) do
    if not f.sep[i] then
      f.sep[i] = U.tex(f, "ARTWORK", C.line); f.sep[i]:SetSize(1, 32)
      f.cells["v" .. i], f.cells["l" .. i] = U.font(f, "GameFontNormalHuge", C.text, "LEFT"), U.font(f, "GameFontHighlightSmall", C.muted, "LEFT")
      for _, k in ipairs({ "v", "l" }) do if f.cells[k .. i].SetWordWrap then f.cells[k .. i]:SetWordWrap(false) end end
    end
    local v, t, it = f.cells["v" .. i], f.cells["l" .. i], l[i]
    f.sep[i]:SetShown(it ~= nil and i > 1); v:SetShown(it ~= nil); t:SetShown(it ~= nil)
    if it then
      local x = (i - 1) * cw
      f.sep[i]:SetPoint("TOPLEFT", x, -11)
      v:SetPoint("TOPLEFT", x + 12, -8); v:SetWidth(cw - 16); v:SetText(tostring(it[2])); t:SetPoint("TOPLEFT", x + 12, -33); t:SetWidth(cw - 16); t:SetText(it[1])
    else v:SetText(""); t:SetText("") end
  end
  return y - 64
end
-- Pestañas del mismo ancho, con ícono: { { clave, rótulo, ícono }, … }.
local function tabs(w, y, l, cur, choose)
  local cw = CW / #l
  for i, it in ipairs(l) do
    local b = take(w, "tab", function()
      local f = CreateFrame("Button", nil, w.child); f.bgT = U.fill(f, C.sub, 1); U.edge(f, C.line, 1); f.cells = { a = U.font(f, "GameFontHighlightSmall", C.muted, "CENTER") }
      f.ic = ns.shell.glyph(f, "log", 14); f.line = U.tex(f, "OVERLAY", C.gold); f.line:SetHeight(2); f.line:SetPoint("BOTTOMLEFT", 1, 0); f.line:SetPoint("BOTTOMRIGHT", -1, 0)
      return f
    end)
    local on, a = it[1] == cur, b.cells.a
    b.key = it[1]; b:SetSize(cw + (i < #l and 1 or 0), 28); b:SetPoint("TOPLEFT", (i - 1) * cw, y)
    a:ClearAllPoints(); a:SetPoint("CENTER", it[3] and 9 or 0, 0); a:SetText(it[2]); local c = on and C.text or C.muted; a:SetTextColor(c[1], c[2], c[3])
    b.ic:SetShown(it[3] ~= nil); if it[3] then b.ic:SetTexture("Interface\\AddOns\\RebirthTrack\\media\\" .. it[3]); b.ic:SetColor(on and C.gold or C.muted); b.ic:ClearAllPoints(); b.ic:SetPoint("RIGHT", a, "LEFT", -5, 0) end
    local bg = on and C.hover or C.sub; b.bgT:SetVertexColor(bg[1], bg[2], bg[3], 1); b.line:SetShown(on)
    b:SetScript("OnClick", function() choose(it[1]) end)
  end
  return y - 38
end
-- Columnas: los últimos jefes con puntaje, del más viejo al más nuevo.
local function columns(w, y, l)
  local f = take(w, "cols", function() local b = CreateFrame("Frame", nil, w.child); U.fill(b, C.sub, 1); U.edge(b, C.line, 1); b.c = {}
    b.guide = {}; for i = 1, 3 do b.guide[i] = U.tex(b, "BORDER", C.line, i == 1 and 1 or 0.45); b.guide[i]:SetPoint("BOTTOMLEFT", 10, 40 + (i - 1) * 48); b.guide[i]:SetSize(CW - 20, 1) end
    return b end)
  f:SetSize(CW, 176); f:SetPoint("TOPLEFT", 0, y); f.cells = {}
  local cw = math.min(100, (CW - 20) / math.max(6, #l))
  for i = 1, math.max(#l, #f.c) do
    local o, x = f.c[i], l[i]
    if not o then
      o = CreateFrame("Button", nil, f); f.c[i] = o
      o.bar = U.tex(o, "ARTWORK", C.gold); o.v = U.font(o, "GameFontNormalLarge", C.text, "CENTER"); o.a = U.font(o, "GameFontHighlightSmall", C.text, "CENTER"); o.b = U.font(o, "GameFontHighlightSmall", C.muted, "CENTER")
      o.a:SetPoint("BOTTOM", 0, 21); o.b:SetPoint("BOTTOM", 0, 7)
      for _, t in ipairs({ o.a, o.b }) do if t.SetWordWrap then t:SetWordWrap(false) end end
      o:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    o:SetShown(x ~= nil)
    if x then
      local s = x.p.score; local c, bh = C[grade(s)], math.max(3, 96 * s / 100)
      o:SetSize(cw, 170); o:ClearAllPoints(); o:SetPoint("BOTTOMLEFT", 10 + (i - 1) * cw, 1)
      o.bar:ClearAllPoints(); o.bar:SetPoint("BOTTOM", 0, 40); o.bar:SetSize(math.min(44, cw - 22), bh); o.bar:SetVertexColor(c[1], c[2], c[3], 0.92)
      o.v:ClearAllPoints(); o.v:SetPoint("BOTTOM", 0, 44 + bh); o.v:SetText(n0(s)); o.v:SetTextColor(c[1], c[2], c[3])
      o.a:SetWidth(cw - 6); o.a:SetText(x.f.name); o.b:SetText(date("%d/%m", x.f.at) .. "  " .. (x.f.kill and hex(U.HEX.green, T("kill")) or hex(U.HEX.red, T("wipe"))))
      f.cells["v" .. i], f.cells["a" .. i] = o.v, o.a
      o:SetScript("OnClick", function() ns._records.openFight(x.f, x.p.name) end)
      o:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(x.f.name .. "  " .. dur(x.f.sec), 1, 1, 1); GameTooltip:AddLine(T("detail"), C.muted[1], C.muted[2], C.muted[3]); GameTooltip:Show() end)
    end
  end
  return y - 188
end
-- El puntaje, parte por parte: qué se midió, cuánto pesa, cuánto sacó y cuánto le costó.
local function parts(w, y, p)
  for _, x in ipairs(ns.perf.lost(p)) do
    local k, v, lost, weight = x[1], x[2], x[3], x[4]
    local f = take(w, "part", function()
      local b = CreateFrame("Frame", nil, w.child); U.fill(b, C.sub, 1); b.cells = {}
      b.ic = ns.shell.glyph(b, "score", 20); b.ic:SetPoint("TOPLEFT", 12, -9)
      local function fs(k2, t, c, j, ...) b.cells[k2] = U.font(b, t, c, j); b.cells[k2]:SetPoint(...) end
      fs("a", "GameFontHighlight", C.text, "LEFT", "TOPLEFT", 44, -6); fs("b", "GameFontHighlightSmall", C.muted, "LEFT", "TOPLEFT", 44, -22)
      fs("v", "GameFontNormalHuge", C.text, "RIGHT", "TOPRIGHT", -12, -7); fs("w", "GameFontHighlightSmall", C.muted, "RIGHT", "TOPRIGHT", -62, -7); fs("l", "GameFontHighlightSmall", C.muted, "RIGHT", "TOPRIGHT", -62, -22)
      b.bar = U.bar(b, CW - 56, 4); b.bar:SetPoint("BOTTOMLEFT", 44, 5)
      return b
    end)
    local c = C[grade(v)]
    f:SetSize(CW, 48); f:SetPoint("TOPLEFT", 0, y); y = y - 51
    f.ic:SetTexture("Interface\\AddOns\\RebirthTrack\\media\\" .. (PART[k] or p.role == "h" and "healer" or "dps")); f.ic:SetColor(c)
    f.cells.a:SetText(T(k == "out" and "out_" .. p.role or k)); f.cells.b:SetText(T("why_" .. k)); f.cells.v:SetText(n0(v)); f.cells.v:SetTextColor(c[1], c[2], c[3])
    f.cells.w:SetText(T("weighs"):format(pct(weight))); f.cells.l:SetText(lost >= 0.05 and hex(U.HEX[grade(v)], T("points"):format(dec(lost))) or "")
    f.bar:SetValue(v / 100, c)
  end
  return y - 8
end
-- Lo que hizo la banda, tramo por tramo.
local function timeline(w, y, f, heal)
  local l = heal and f.hps or f.dps
  if not l or #l == 0 then return y end
  local g = take(w, "line", function()
    local b = CreateFrame("Frame", nil, w.child); U.fill(b, C.sub, 1); U.edge(b, C.line, 1); b.b, b.cells = {}, {}
    local function fs(k, t, c, j, ...) b.cells[k] = U.font(b, t, c, j); b.cells[k]:SetPoint(...) end
    fs("t", "GameFontHighlight", C.text, "LEFT", "TOPLEFT", 12, -9); fs("i", "GameFontHighlightSmall", C.muted, "RIGHT", "TOPRIGHT", -12, -10); fs("z", "GameFontHighlightSmall", C.muted, "LEFT", "BOTTOMLEFT", 12, 6); fs("e", "GameFontHighlightSmall", C.muted, "RIGHT", "BOTTOMRIGHT", -12, 6)
    b.avg = U.tex(b, "OVERLAY", C.text, 0.45); b.avg:SetHeight(1)
    return b
  end)
  local top, sum, c, bw = 1, 0, heal and C.green or C.gold, (CW - 24) / #l
  for _, v in ipairs(l) do top = math.max(top, v); sum = sum + v end
  g:SetSize(CW, 138); g:SetPoint("TOPLEFT", 0, y)
  for i = 1, math.max(#l, #g.b) do
    local b = g.b[i]; if not b then b = U.tex(g, "ARTWORK", c); g.b[i] = b end
    b:SetShown(l[i] ~= nil)
    if l[i] then b:ClearAllPoints(); b:SetPoint("BOTTOMLEFT", 12 + (i - 1) * bw, 24); b:SetSize(math.max(1, bw - 1.5), math.max(1, 80 * l[i] / top)); b:SetVertexColor(c[1], c[2], c[3], 0.9) end
  end
  g.avg:ClearAllPoints(); g.avg:SetPoint("BOTTOMLEFT", 12, 24 + 80 * sum / #l / top); g.avg:SetWidth(CW - 24)
  g.cells.t:SetText(T(heal and "raidHps" or "raidDps")); g.cells.i:SetText(T("peak"):format(big(top), big(sum / #l))); g.cells.z:SetText("0:00"); g.cells.e:SetText(dur(f.sec))
  return y - 148
end
local function order(l, sort)
  local k = sort.key
  table.sort(l, function(a, b)
    local p, q = a[k], b[k]
    if p == q then return a.name < b.name end
    if p == nil or q == nil then return q == nil end -- sin dato, al final
    if sort.up then return p < q end; return p > q
  end)
end
-- Tabla de jugadores: { { dato, rótulo, ancho, cómo se escribe }, … }; el fondo de cada fila es la barra de la
-- columna que ordena. Tocar un rótulo ordena por él; tocarlo de nuevo da vuelta el orden.
local function grid(w, y, cols, l, sort, onSort, pick)
  local rest = CW; for _, c in ipairs(cols) do rest = rest - c[3] end
  local x = rest
  local function title(k, s, x0, cw, j)
    local b = take(w, "col", function() local f = CreateFrame("Button", nil, w.child); f.cells = { a = U.font(f, "GameFontHighlightSmall", C.muted, "LEFT") }; f.cells.a:SetAllPoints(f); return f end)
    local on = sort.key == k; local c = on and C.gold or C.muted
    b.key = k; b:SetSize(cw, 20); b:SetPoint("TOPLEFT", x0, y); b.cells.a:SetJustifyH(j); b.cells.a:SetText(s .. (on and " " .. (sort.up and U.ICON.up or U.ICON.down) or "")); b.cells.a:SetTextColor(c[1], c[2], c[3])
    b:SetScript("OnClick", function() if on then sort.up = not sort.up else sort.key, sort.up = k, k == "name" end; onSort() end)
  end
  title("name", T("pj"), 10, rest - 20, "LEFT")
  for _, c in ipairs(cols) do title(c[1], c[2], x, c[3] - 8, "RIGHT"); x = x + c[3] end
  y = y - 22
  local k, top = sort.key, 0
  order(l, sort)
  for _, p in ipairs(l) do if type(p[k]) == "number" then top = math.max(top, p[k]) end end
  for i, p in ipairs(l) do
    local r = take(w, "pj", function()
      local f = CreateFrame("Button", nil, w.child); f.bgT = U.fill(f, C.sub, 1); f.fillT = U.tex(f, "BORDER", C.gold); f.fillT:SetPoint("TOPLEFT"); f.fillT:SetPoint("BOTTOMLEFT")
      f.edgeT = U.edge(f, C.gold, 1, "ARTWORK"); f.m = U.medal(f, 20); f.m:SetPoint("LEFT", 32, 0); f.cells = {}
      f:SetScript("OnEnter", function(self) self.bgT:SetVertexColor(C.hover[1], C.hover[2], C.hover[3], 1) end); f:SetScript("OnLeave", function(self) self.bgT:SetVertexColor(C.sub[1], C.sub[2], C.sub[3], 1) end)
      return f
    end)
    r:SetSize(CW, 26); r:SetPoint("TOPLEFT", 0, y); y = y - 28
    for _, c in pairs(r.cells) do c:Hide() end
    local cls, c = U.classOf(p.name), tint(p.name)
    r.m:Set(cls, "raiders"); r.edgeT:SetColor(C.gold[1], C.gold[2], C.gold[3], p.on and 1 or 0)
    local frac = top > 0 and type(p[k]) == "number" and p[k] / top or 0
    r.fillT:SetShown(frac > 0.02); r.fillT:SetWidth(math.max(1, CW * frac)); r.fillT:SetVertexColor(c[1], c[2], c[3], p.on and 0.34 or 0.2)
    cell(r, "n", 4, 22, hex(U.HEX.muted, i)); r.cells.n:SetJustifyH("RIGHT")
    cell(r, "a", 60, rest - 64, colored(p.name, cls))
    x = rest
    for ci, col in ipairs(cols) do
      local v = p[col[1]]
      cell(r, "c" .. ci, x, col[3] - 8, v == nil and hex(U.HEX.muted, "—") or v == 0 and hex(U.HEX.muted, "0") or (col[4] or n0)(v)); r.cells["c" .. ci]:SetJustifyH("RIGHT"); x = x + col[3]
    end
    r:SetScript("OnClick", function() pick(p) end)
  end
  return y - 10
end
local ROLES = { "all", "d", "h", "t" }
local function roleTabs(w, y, cur, choose)
  local l = {}
  for i, r in ipairs(ROLES) do l[i] = { r, T(r == "all" and "roleAll" or "role" .. r:upper() .. "s"), r == "all" and "raiders" or ROLE[r][1] } end
  return tabs(w, y, l, cur, choose)
end
-- Fila de una línea y media: ícono, título, bajada y un dato grande a la derecha.
local function entry(w, y, o)
  local f = take(w, "entry", function()
    local b = CreateFrame("Button", nil, w.child); b.bgT = U.fill(b, C.sub, 1); b.m = U.medal(b, 30); b.m:SetPoint("LEFT", 8, 0); b.cells = {}
    local function fs(k, t, c, j, ...) b.cells[k] = U.font(b, t, c, j); b.cells[k]:SetPoint(...); if b.cells[k].SetWordWrap then b.cells[k]:SetWordWrap(false) end end
    fs("a", "GameFontHighlight", C.text, "LEFT", "TOPLEFT", 48, -7); fs("b", "GameFontHighlightSmall", C.muted, "LEFT", "TOPLEFT", 48, -24); fs("v", "GameFontNormalLarge", C.text, "RIGHT", "RIGHT", -12, 0)
    b:SetScript("OnEnter", function(self) if self.go then self.bgT:SetVertexColor(C.hover[1], C.hover[2], C.hover[3], 1) end end); b:SetScript("OnLeave", function(self) self.bgT:SetVertexColor(C.sub[1], C.sub[2], C.sub[3], 1) end)
    return b
  end)
  f:SetSize(CW, 42); f:SetPoint("TOPLEFT", 0, y); f.m:Set(o.cls, o.icon, not o.cls and (o.color or C.gold) or nil)
  f.cells.a:SetText(o.title); f.cells.a:SetWidth(CW - 180); f.cells.b:SetText(o.sub or ""); f.cells.b:SetWidth(CW - 180); f.cells.v:SetText(o.right or "")
  f.go = o.click ~= nil; f:SetScript("OnClick", o.click)
  return y - 45
end

-- ── Encuentros ───────────────────────────────────────────────────────────────────────────
local ewin, esel, efight -- banda elegida (su hora de inicio) y la pelea abierta
local emetric, etab, erole, ewho, eshow = "mDamage", "sum", "all", nil, nil
local esort, nsort = { key = "dps" }, { key = "score" }
local openPlayer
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
-- Las peleas de una banda, juntas por jefe: { { name, kill, tries, best, all = { { e, f }, … } }, … }.
local function bosses(s)
  local out, by = {}, {}
  for _, e in ipairs(s and s.encounters or {}) do
    local k = e.id or e.name or "?"
    local b = by[k]
    if not b then b = { name = e.name or "?", all = {} }; by[k] = b; out[#out + 1] = b end
    local len = e.finish and e.finish - e.start
    b.all[#b.all + 1] = { e = e, f = ns.perf.match(e), len = len }
    if e.kill then b.kill = true; if len and (not b.best or len < b.best) then b.best = len end end
  end
  return out
end
local refreshEnc
local function openFight(f, who) efight, ewho = f, who; ewin.ds:Top(); refreshEnc() end
local METRICS = { { "mDamage", "dps", "dps" }, { "mHeal", "hps", "healer" }, { "mScore", "score", "score" }, { "mTaken", "taken", "tank" }, { "mDeaths", "deaths", "boss" }, { "mUtil", "kicks", "council" } }
-- Los intentos del mismo jefe esa noche, uno al lado del otro.
local function pulls(w, y, b)
  local per = 7; local cw = (CW - 6 * (per - 1)) / per
  for i, x in ipairs(b.all) do
    local f = take(w, "pull", function() local o = CreateFrame("Button", nil, w.child); o.bgT = U.fill(o, C.sub, 1); o.edgeT = U.edge(o, C.line, 1); o.cells = { a = U.font(o, "GameFontHighlightSmall", C.text, "CENTER") }; o.cells.a:SetPoint("CENTER", 0, 0); return o end)
    local on, c = x.f and x.f == efight, x.e.kill and "green" or x.e.finish and "red" or "muted"
    f:SetSize(cw, 26); f:SetPoint("TOPLEFT", (i - 1) % per * (cw + 6), y - math.floor((i - 1) / per) * 32)
    f.cells.a:SetText(hex(U.HEX.muted, i .. " · ") .. hex(U.HEX[c], x.len and dur(x.len) or T("open")))
    local ec = on and C.gold or C.line; f.edgeT:SetColor(ec[1], ec[2], ec[3], 1); f:SetAlpha(x.f and 1 or 0.6)
    f:SetScript("OnClick", x.f and function() openFight(x.f, ewho) end or nil)
  end
  return y - math.ceil(#b.all / per) * 32 - 4
end
-- Una pelea del registro, jugador por jugador.
local function fightView(f, s)
  local y = hero(ewin, 0, { icon = "boss", color = f.kill and C.green or C.red, name = f.name, line = f.kill and hex(U.HEX.green, T("kill")) or hex(U.HEX.red, T("wipe")), sub = ("%s  ·  %s"):format(date("%d/%m/%Y %H:%M", f.at), f.instance) })
  for _, b in ipairs(bosses(s)) do for _, x in ipairs(b.all) do if x.f == f and #b.all > 1 then y = pulls(ewin, y, b) end end end
  local deaths, sec = 0, math.max(1, f.sec)
  for _, p in ipairs(f.players) do deaths = deaths + p.deaths end
  y = cards(ewin, y, { { T("time"), dur(f.sec) }, { T("raidDps"), big(f.damage / sec) }, { T("raidHps"), big(f.heal / sec) }, { T("deaths"), deaths }, { T("people"), #f.players } })
  local l = {}
  for i, m in ipairs(METRICS) do l[i] = { m[1], T(m[1]), m[3] } end
  y = tabs(ewin, y, l, emetric, function(k) ns._records.metric(k) end)
  if emetric == "mDamage" or emetric == "mHeal" then
    if f.step then y = timeline(ewin, y, f, emetric == "mHeal") else y = note(ewin, y, T("noLine")) end
  end
  y = roleTabs(ewin, y, erole, function(r) erole = r; refreshEnc() end)
  local rows, sel = {}, nil
  local whole = emetric == "mHeal" and f.heal or emetric == "mTaken" and f.taken or f.damage
  for _, p in ipairs(f.players) do
    if erole == "all" or p.role == erole then
      rows[#rows + 1] = { p = p, name = short(U.fullName(short(p.name))), dps = p.damage / sec, hps = p.heal / sec, total = emetric == "mHeal" and p.heal or p.damage, share = whole > 0 and 100 * (emetric == "mHeal" and p.heal or emetric == "mTaken" and p.taken or p.damage) / whole or 0,
        deaths = p.deaths, kicks = p.kicks, dispels = p.dispels, score = p.score, out = p.out, act = p.act, avo = p.avo, sur = p.sur, taken = p.taken, avoid = f.rules and p.avoid or nil, alive = p.alive }
    end
  end
  if #rows == 0 then note(ewin, y, T("noOne")); return finish(ewin, y - 30) end
  if emetric == "mScore" and f.sec < 60 then y = note(ewin, y, T("tooShort")) end
  if emetric == "mTaken" and not f.rules then y = note(ewin, y, T("noRules")) end
  local red = function(v) return hex(U.HEX.red, n0(v)) end
  local D, HE, SH, DE, KI, DI, SC = { "dps", T("dps"), 74, big }, { "hps", T("hps"), 74, big }, { "share", "%", 48, pct }, { "deaths", T("deaths"), 62, red }, { "kicks", T("kicks"), 66 }, { "dispels", T("dispels"), 60 }, { "score", T("score"), 62, scoreText }
  local cols = ({
    mDamage = { D, { "total", T("total"), 78, big }, SH, DE, KI, SC }, mHeal = { HE, { "total", T("total"), 78, big }, SH, DE, DI, SC },
    mScore = { SC, { "out", T("out"), 60 }, { "act", T("actS"), 64 }, { "avo", T("mAvoid"), 74 }, { "sur", T("surS"), 60 } },
    mTaken = { { "taken", T("mTaken"), 84, big }, SH, { "avoid", T("mAvoid"), 84, big }, DE, HE }, mDeaths = { DE, { "alive", T("sur"), 110, dur }, { "taken", T("mTaken"), 90, big } }, mUtil = { KI, DI, DE },
  })[emetric]
  for _, r in ipairs(rows) do if ewho and same(r.name, ewho) then sel = r end end
  order(rows, esort); sel = sel or rows[1]; sel.on = true
  y = grid(ewin, y, cols, rows, esort, refreshEnc, function(r) ewho, eshow = r.name, true; refreshEnc() end)
  sel = sel or rows[1]
  y = note(ewin, y + 2, T("pickRow")) - 4
  if eshow then eshow = nil; finish(ewin, y - 620); ewin.ds:SetVerticalScroll(-y) end -- recién elegido: su detalle está debajo de la tabla
  local p, cls = sel.p, U.classOf(sel.name)
  y = hero(ewin, y, { cls = cls, icon = "raiders", color = tint(sel.name), name = sel.name, role = p.role, sub = T("seeProfile"), gauge = true, score = p.score, label = T("score"), h = 92, click = function() openPlayer(sel.name) end })
  y = cards(ewin, y, { { T("mDamage"), big(p.damage) }, { T("mHeal"), big(p.heal) }, { T("mTaken"), big(p.taken) }, { T("mAvoid"), f.rules and big(p.avoid) or "—" }, { T("sur"), dur(p.alive) } })
  if p.score then y = parts(ewin, heading(ewin, y, T("loses")), p) end
  finish(ewin, y - 8)
end
-- El promedio de cada uno en las peleas de esa noche que están en el registro.
local function night(s)
  local by, out = {}, {}
  for _, b in ipairs(bosses(s)) do for _, x in ipairs(b.all) do
    for _, p in ipairs(x.f and x.f.players or {}) do
      local q = by[p.name]
      if not q then q = { name = short(U.fullName(short(p.name))), kills = 0, tries = 0, dmg = 0, heal = 0, sec = 0, sum = 0, n = 0, deaths = 0 }; by[p.name] = q; out[#out + 1] = q end
      q.tries = q.tries + 1; q.kills = q.kills + (x.f.kill and 1 or 0); q.dmg, q.heal, q.sec, q.deaths = q.dmg + p.damage, q.heal + p.heal, q.sec + x.f.sec, q.deaths + p.deaths
      if p.role ~= "" then q.role = p.role end
      if p.score then q.sum, q.n = q.sum + p.score, q.n + 1 end
    end
  end end
  for _, q in ipairs(out) do q.dps, q.hps, q.score = q.dmg / math.max(1, q.sec), q.heal / math.max(1, q.sec), q.n > 0 and q.sum / q.n or nil end
  return out
end
function refreshEnc()
  if not ewin or not ewin:IsShown() then return end
  ewin.title:SetText(T("enc"))
  local all, items = allSessions(), {}
  local cur = #all
  if efight then for i, s in ipairs(all) do for _, e in ipairs(s.encounters or {}) do if ns.perf.match(e) == efight then esel = s.startedAt; cur = i end end end end
  for i, s in ipairs(all) do if s.startedAt == esel then cur = i end end
  esel = all[cur] and all[cur].startedAt
  for i = #all, 1, -1 do
    local s = all[i]
    local k, x = counts(s)
    items[#items + 1] = { title = (s.instance and s.instance.name) or "?", icon = "raids", on = i == cur and not efight, click = function() esel = s.startedAt; efight = nil; ewin.ds:Top(); refreshEnc() end,
      sub = date("%d/%m %H:%M", s.startedAt or 0) .. "  " .. hex(U.HEX.green, k) .. " / " .. hex(U.HEX.red, x) .. (not s.endedAt and s == sessions()[#sessions()] and ("  " .. hex(U.HEX.gold, T("now"))) or "") }
    if i == cur then -- abierta: sus jefes
      for _, b in ipairs(bosses(s)) do
        local go, on
        for _, q in ipairs(b.all) do if q.f and (not go or q.f.kill or not go.kill) then go = q.f end; if q.f and q.f == efight then on = true end end
        items[#items + 1] = { title = b.name, icon = "boss", iconC = b.kill and C.green or C.red, indent = 14, on = on, sub = T(#b.all == 1 and "try1" or "tryN"):format(#b.all) .. (b.best and "  ·  " .. dur(b.best) or ""), click = function() if go then openFight(go, ewho) end end }
      end
    end
  end
  list(ewin, items); reset(ewin)
  local s = all[cur]
  ewin.back:SetShown(efight ~= nil); ewin.back:SetLabel(T("back"))
  source(ewin)
  if not s then empty(ewin, T("enc0"), T("enc0sub")); return finish(ewin, -60) end
  if efight then return fightView(efight, s) end
  local k, x = counts(s)
  local people, n = {}, 0
  for g, p in pairs(s.roster or {}) do n = n + 1; people[n] = { name = rosterName(p, g), class = p.class } end
  table.sort(people, function(a, b) if (a.class or "") ~= (b.class or "") then return (a.class or "") < (b.class or "") end; return (a.name or "") < (b.name or "") end)
  local y = hero(ewin, 0, { icon = "raids", name = (s.instance and s.instance.name) or "?", line = date("%d/%m/%Y %H:%M", s.startedAt or 0), sub = s.instance and s.instance.difficulty or "" })
  y = cards(ewin, y, { { T("kills"), k }, { T("wipes"), x }, { T("time"), dur((s.endedAt or time()) - (s.startedAt or time())) }, { T("people"), n } })
  local avg = night(s)
  if #avg > 0 then y = tabs(ewin, y, { { "sum", T("tabSum"), "log" }, { "pj", T("people"), "raiders" } }, etab, function(t) etab = t; ewin.ds:Top(); refreshEnc() end) end
  if #avg > 0 and etab == "pj" then
    local rows = {}
    for _, q in ipairs(avg) do if erole == "all" or q.role == erole then rows[#rows + 1] = q end end
    y = roleTabs(ewin, y, erole, function(r) erole = r; refreshEnc() end)
    if #rows == 0 then y = note(ewin, y, T("noOne"))
    else y = grid(ewin, y, { { "kills", T("killsS"), 62 }, { "tries", T("tries"), 60 }, { "dps", T("dps"), 74, big }, { "hps", T("hps"), 74, big }, { "deaths", T("deaths"), 64, function(v) return hex(U.HEX.red, n0(v)) end }, { "score", T("score"), 66, scoreText } }, rows, nsort, refreshEnc, function(q) openPlayer(q.name) end) end
    return finish(ewin, note(ewin, y, T("nightAvg")) - 8)
  end
  y = heading(ewin, y, T("bosses"))
  local bs = bosses(s)
  if #bs == 0 then y = note(ewin, y, T("noTries")) end
  for _, b in ipairs(bs) do
    local go, ended
    for _, q in ipairs(b.all) do if q.f and (not go or q.f.kill or not go.kill) then go = q.f end; ended = ended or q.e.finish end
    y = entry(ewin, y, { icon = "boss", color = b.kill and C.green or C.red, title = b.name, sub = T(#b.all == 1 and "try1" or "tryN"):format(#b.all) .. (b.best and "  ·  " .. T("best"):format(dur(b.best)) or "") .. "  ·  " .. date("%H:%M", b.all[1].e.start or 0),
      right = b.kill and hex(U.HEX.green, T("kill")) or ended and hex(U.HEX.red, T("wipe")) or hex(U.HEX.muted, T("open")), click = go and function() openFight(go) end })
    y = pulls(ewin, y, b) - 6
  end
  table.sort(avg, function(a, b) return (a.score or -1) > (b.score or -1) end)
  if avg[1] and avg[1].score then
    y = heading(ewin, y - 6, T("bestN"))
    for i = 1, math.min(5, #avg) do local q = avg[i]; if q.score then y = entry(ewin, y, { cls = U.classOf(q.name), icon = "raiders", title = colored(q.name), sub = q.role and T("role" .. q.role:upper()) or "", right = scoreText(q.score), click = function() openPlayer(q.name) end }) end end
  end
  y = heading(ewin, y - 6, T("who"), tostring(#people))
  for i, p in ipairs(people) do
    text(ewin, "GameFontHighlightSmall", (i - 1) % 3 * 200, y - math.floor((i - 1) / 3) * 18, colored(p.name, p.class), nil, 194)
  end
  finish(ewin, y - math.ceil(#people / 3) * 18 - 8)
end
function ns.openEncounters()
  if not ewin then
    ewin = page("RebirthTrackEncountersFrame", T("enc"))
    footer(ewin)
    ewin.back = U.button(ewin.header, "", nil, function() efight = nil; ewin.ds:Top(); refreshEnc() end, { h = 22 }); ewin.back:SetPoint("RIGHT", ewin.close, "LEFT", -8, 0)
  end
  ewin:Show(); refreshEnc()
end

-- ── Jugadores ────────────────────────────────────────────────────────────────────────────
local pwin, psel, pfilter, ptab = nil, nil, "", "sum"
local refreshPl
-- Grupo de ahora; si no hay, la última banda; y además los que tienen botín anotado.
local function people()
  local out, seen = {}, {}
  local function add(where, name, cls)
    if not name or name == "" then return end
    name = U.fullName(short(name))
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
  if n == 0 and #all > 0 then for g, p in pairs(all[#all].roster or {}) do add("last", rosterName(p, g), p.class) end end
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
    for g, p in pairs(s.roster or {}) do if same(rosterName(p, g), name) then raids = raids + 1; break end end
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
        items[#items + 1] = { title = colored(p.name, p.cls), cls = p.cls, icon = "raiders", big = true, right = sc and scoreText(sc.score), sub = sc and T("role" .. sc.role:upper()) .. "  ·  " .. T(sc.fights == 1 and "fight1" or "fightN"):format(sc.fights) or U.className(p.cls),
          on = psel == p.name, click = function() psel = p.name; pwin.ds:Top(); refreshPl() end }
      end
    end
  end
  if #items == 0 then items[1] = { title = T("nobody"), head = true } end
  list(pwin, items); reset(pwin)
  local cur
  for _, p in ipairs(all) do if p.name == psel then cur = p end end
  for _, b in ipairs({ pwin.whisper, pwin.hist, pwin.inspect }) do b:SetShown(cur ~= nil) end
  source(pwin)
  if not cur then empty(pwin, T("pick")); return finish(pwin, -40) end
  pwin.whisper:SetLabel(T("whisper")); pwin.hist:SetLabel(T("hist")); pwin.inspect:SetLabel(T("target"))
  local got, lost, raids, web = profile(cur.name)
  local cls, has = cur.cls or U.classOf(cur.name), ns.perf.has()
  local pf = ns.perf.of(cur.name)
  local fights = has and ns.perf.fightsOf(cur.name) or {}
  local died, info = 0, {}
  for _, x in ipairs(fights) do died = died + x.p.deaths end
  info[1] = cls and U.className(cls) or nil
  if pf then
    info[#info + 1] = T(pf.fights == 1 and "fight1" or "fightN"):format(pf.fights); info[#info + 1] = T(pf.kills == 1 and "kill1" or "killN"):format(pf.kills); info[#info + 1] = T(died == 1 and "death1" or "deathN"):format(died)
  end
  local y = hero(pwin, 0, { cls = cls, icon = "raiders", color = cls and U.classColor(cls) or C.text, name = cur.name, role = pf and pf.role, line = not pf and (info[1] or "") or nil, sub = pf and table.concat(info, "  ·  ") or "", gauge = has, score = pf and pf.score, label = T("score"), h = 116 })
  local m, a = ns.perf.merit(cur.name), ns.perf.attendance(cur.name)
  if has then y = cards(pwin, y, { { T("merit"), scoreText(m) }, { T("attend"), a and pct(a) or "—" }, { T("raids"), web and web.attended or "—" }, { T("got"), #got }, { T("askedN"), #lost } })
  else y = cards(pwin, y, { { T("raids"), web and web.attended or "—" }, { T("got"), #got }, { T("askedN"), #lost }, { T("withMe"), raids } }) end
  local function items2(title, l, none, max)
    if #l == 0 and not none then return end
    y = heading(pwin, y, title, #l > 0 and tostring(#l) or nil)
    if #l == 0 then y = note(pwin, y, none) end
    for i, x in ipairs(l) do
      if max and i > max then break end
      local r = row(pwin, y, 26); y = y - 26
      r.ic:SetItem(x.item); r.ic:Show()
      cell(r, "a", 34, 320, itemLink(x.item)); cell(r, "b", 362, 150, x.resp ~= "" and x.resp or x.how); cell(r, "c", 520, 80, hex(U.HEX.muted, date("%d/%m", x.at)))
    end
    y = y - 14
  end
  -- Las bandas en las que estuvo, de la más nueva a la más vieja.
  local function nights(max)
    local n, ss = 0, allSessions()
    y = heading(pwin, y, T("nights"))
    for i = #ss, 1, -1 do
      local s, was = ss[i], false
      for g, p in pairs(s.roster or {}) do if same(rosterName(p, g), cur.name) then was = true; break end end
      if was and (not max or n < max) then
        n = n + 1
        local sum, c, k, x = 0, 0, counts(s)
        for _, e in ipairs(s.encounters or {}) do local f = ns.perf.match(e); for _, p in ipairs(f and f.players or {}) do if p.score and same(p.name, cur.name) then sum, c = sum + p.score, c + 1 end end end
        y = entry(pwin, y, { icon = "raids", title = (s.instance and s.instance.name) or "?", sub = date("%d/%m/%Y %H:%M", s.startedAt or 0) .. "  ·  " .. hex(U.HEX.green, k) .. " / " .. hex(U.HEX.red, x), right = c > 0 and scoreText(sum / c) or "",
          click = function() esel, efight = s.startedAt, nil; ns.openEncounters() end })
      end
    end
    if n == 0 then y = note(pwin, y, T("noNights")) end
    y = y - 10
  end
  local tab = ptab
  if not has and tab == "fights" then tab = "sum" end
  local l = { { "sum", T("tabSum"), "log" }, { "fights", T("tries"), "encounters" }, { "raids", T("tabRaids"), "raids" }, { "loot", T("tabLoot"), "loot" } }
  if not has then table.remove(l, 2) end
  y = tabs(pwin, y, l, tab, function(t) ptab = t; pwin.ds:Top(); refreshPl() end)
  if tab == "loot" then items2(T("recvd"), got, T("nothing")); items2(T("lost"), lost)
  elseif tab == "raids" then nights()
  elseif tab == "fights" then
    if #fights == 0 then y = note(pwin, y, T("noFights")) end
    for _, x in ipairs(fights) do
      local f, p, sec = x.f, x.p, math.max(1, x.f.sec)
      y = entry(pwin, y, { icon = "boss", color = f.kill and C.green or C.red, title = f.name, right = p.score and scoreText(p.score) or hex(U.HEX.muted, T("noScore")), click = function() ns._records.openFight(f, cur.name) end,
        sub = date("%d/%m %H:%M", f.at) .. "  ·  " .. dur(f.sec) .. "  ·  " .. big((p.role == "h" and p.heal or p.damage) / sec) .. "/s" .. (p.deaths > 0 and "  ·  " .. hex(U.HEX.red, T(p.deaths == 1 and "death1" or "deathN"):format(p.deaths)) or "") })
    end
  else
    local bars = {}
    for _, x in ipairs(fights) do if x.p.score and #bars < 8 then table.insert(bars, 1, x) end end
    if #bars > 0 then y = columns(pwin, heading(pwin, y, T("lastB")), bars) end
    if pf then y = parts(pwin, heading(pwin, y, T("loses"), T(pf.fights == 1 and "ofFight1" or "ofFights"):format(pf.fights)), pf); if m then y = note(pwin, y + 4, T("meritTip")) - 6 end end
    nights(3); items2(T("recvd"), got, T("nothing"), 4)
  end
  finish(pwin, y)
end
function openPlayer(name) ptab = "sum"; ns.openPlayers(name) end
function ns.openPlayers(name)
  if not pwin then
    pwin = page("RebirthTrackPlayersFrame", T("pl"))
    pwin.search = U.input(pwin.side, LIST - 16, 24, T("search")); pwin.search:SetPoint("TOPLEFT", 8, -8)
    pwin.search:SetScript("OnTextChanged", function(self) pwin.search.updatePlaceholder(self); pfilter = (self:GetText() or ""):lower():gsub("^%s+", ""); pwin.ls:Top(); refreshPl() end)
    pwin.ls:SetPoint("TOPLEFT", 0, -38)
    footer(pwin)
    -- Los tres botones van dentro del encabezado del jugador, abajo del nombre.
    local bar = CreateFrame("Frame", nil, pwin.child); bar:SetSize(300, 22); bar:SetPoint("TOPLEFT", 84, -82); bar:SetFrameLevel((pwin.child:GetFrameLevel() or 1) + 8)
    pwin.hist = U.button(bar, "", nil, function() if ns.openLootHistory then ns.openLootHistory(psel) end end, { h = 22 })
    -- Su equipo se ve con la ventana del juego: hay que tenerlo cerca y a la vista.
    pwin.inspect = U.button(bar, "", nil, function()
      for i = 1, GetNumGroupMembers and GetNumGroupMembers() or 0 do
        local u = (IsInRaid and IsInRaid() and "raid" or "party") .. i
        if UnitExists and UnitExists(u) and same((GetUnitName and GetUnitName(u, true)) or UnitName(u), psel) and InspectUnit then pcall(InspectUnit, u) end
      end
    end, { h = 22 }); pwin.hist:SetPoint("LEFT", pwin.inspect, "RIGHT", 6, 0)
    pwin.whisper = U.button(bar, "", "pri", function()
      local to = ns.whisperName and ns.whisperName(psel) or psel
      if ChatFrame_OpenChat then pcall(ChatFrame_OpenChat, "/w " .. to .. " ") end
    end, { h = 22 }); pwin.whisper:SetPoint("LEFT", 0, 0); pwin.inspect:SetPoint("LEFT", pwin.whisper, "RIGHT", 6, 0)
  end
  if name then psel = short(U.fullName(short(name))) end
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

ns._records = { same = same, metric = function(k)
    emetric = k; for _, m in ipairs(METRICS) do if m[1] == k then esort = { key = m[2] } end end; refreshEnc()
  end, openFight = function(f, who) efight, ewho, erole = f, who, "all"; ns.openEncounters(); ewin.ds:Top() end, allSessions = allSessions, people = people, profile = profile, deliveries = deliveries,
  wins = function() return ewin, pwin, dwin end, tab = function(t) dtab = t; refreshDel() end }
