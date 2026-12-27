-- Rebirth Track · Tiradas (/rt tiradas)
-- Una ventana aparte con las tiradas de la noche y quién ganó cada ítem:
--   · Necesidad/Codicia/Desencantar/Paso del juego: las sigue Collect.lua (que además las sube al sitio
--     como rl1); acá llegan por ns.rollsChanged («open», «choice», «close»).
--   · /roll: el ítem es el último link que se anunció en la banda (aviso de banda, líder, o un mensaje que
--     pide tirar) y cuenta la primera tirada 1-100 de cada uno; las repetidas y otros rangos se muestran
--     pero no compiten. Sin ítem anunciado quedan como «tiradas sueltas».
--   · Con master looter: las tiradas las habilita él desde el reparto (Council.lua), una por vez y por ítem
--     sin entregar, para quienes elija. Cuenta la primera 1-100 de cada uno; las otras se ven tachadas
--     con el motivo (otra vez, no habilitado, después del cierre, sin tirada habilitada) y no compiten.
-- Botón «Tirar» (RandomRoll 1-100) abajo y en cada ítem que se está tirando; en los de Necesidad/Codicia,
-- los botones del juego (RollOnLoot) mientras la tirada siga abierta.
--
-- RebirthTrackDB.rollsLog = { { k = "loot"|"roll", link, item, at, rollID, by, ch = { { w, c, n, rep, lo, hi } }, done, win, res }, … }
local ADDON, ns = ...
ns = ns or {}

local KEEP, NIGHT, ROLL_WINDOW, LOOT_OPEN = 80, 12 * 3600, 90, 5 * 60

local TEXTS = {
  es = {
    title = "Tiradas", myRes = "Mis reservas", resBy = "reservado:", none = "Todavía no hubo tiradas esta noche. Cuando se tire un ítem (Necesidad/Codicia o /roll) aparece acá con quién ganó.",
    roll = "Tirar", rollTip = "Tira los dados (/roll 1-100)", auto = "Abrir sola", autoTip = "Abre esta ventana cuando empieza una tirada (estando en grupo).",
    clear = "Limpiar", loose = "Tiradas sueltas", open = "en curso", passed = "todos pasaron", unknown = "sin resultado",
    won = "→ %s", tie = "empate: %s", rep = "otra vez", more = "… y %d tiradas más (en el tooltip)", night = "Esta noche: %d ítems",
    need = "Nec.", greed = "Cod.", pass = "Paso", by = "anunciado por %s",
    choice = { n = "Necesidad", g = "Codicia", d = "Desencantar", t = "Transfig.", p = "Paso", a = "Paso" },
    tile = "Tiradas",
    mlRound = "master looter · tirada %d", mlOnly = "solo %s", mlLeft = "faltan %d", mlWait = "Sin entregar: esperando que el master looter habilite una tirada.",
    nc = { rep = "otra vez, no cuenta", out = "no habilitado, no cuenta", late = "después del cierre, no cuenta", none = "sin tirada habilitada, no cuenta", rng = "otro rango, no cuenta" },
    closedR = "cerrada", noRound = "No hay una tirada habilitada para vos",
    tipNeed = "Lo querés para tu personaje (rol principal). Gana la Necesidad más alta.",
    tipGreed = "Lo querés, pero no para tu rol principal: solo gana si nadie eligió Necesidad.",
    tipPass = "No lo querés: quedás afuera de este ítem.",
    tipRollMl = "Tira los dados (/roll 1-100). Con master looter cuenta solo si te habilitó la tirada, y solo la primera.",
    tipRes = "Los ítems que reservaste para esta noche.", tipClear = "Borra la lista de tiradas guardada en esta compu (no toca la web).",
  },
  en = {
    myRes = "My reserves", resBy = "reserved:", title = "Rolls", none = "No rolls yet tonight. When an item is rolled (Need/Greed or /roll) it shows up here with the winner.",
    roll = "Roll", rollTip = "Roll the dice (/roll 1-100)", auto = "Auto-open", autoTip = "Opens this window when a roll starts (while in a group).",
    clear = "Clear", loose = "Loose rolls", open = "rolling", passed = "everyone passed", unknown = "no result",
    won = "→ %s", tie = "tie: %s", rep = "again", more = "… and %d more rolls (see the tooltip)", night = "Tonight: %d items",
    need = "Need", greed = "Greed", pass = "Pass", by = "announced by %s",
    choice = { n = "Need", g = "Greed", d = "Disenchant", t = "Transmog", p = "Pass", a = "Pass" },
    tile = "Rolls",
    mlRound = "master looter · roll %d", mlOnly = "only %s", mlLeft = "%d left", mlWait = "Not handed out: waiting for the master looter to open a roll.",
    nc = { rep = "again, doesn't count", out = "not allowed, doesn't count", late = "after it closed, doesn't count", none = "no roll open, doesn't count", rng = "other range, doesn't count" },
    closedR = "closed", noRound = "There is no roll open for you",
    tipNeed = "You want it for your character (main spec). Highest Need wins.",
    tipGreed = "You want it, but not for your main spec: wins only if nobody chose Need.",
    tipPass = "You don't want it: you're out for this item.",
    tipRollMl = "Rolls the dice (/roll 1-100). With a master looter it only counts if the roll is open for you, and only the first one.",
    tipRes = "The items you reserved for tonight.", tipClear = "Clears the roll list saved on this computer (the website is untouched).",
  },
}
local function lang() return ns.lang and ns.lang() or "es" end
local function T(key)
  local s = (TEXTS[lang()] or TEXTS.es)[key] or TEXTS.es[key]
  return (s and ns.ui and ns.ui.arrows) and ns.ui.arrows(s):gsub("^ ", "") or s
end

local function db() return ns.db and ns.db() or RebirthTrackDB end
local function log()
  local d = db()
  d.rollsLog = d.rollsLog or {}
  return d.rollsLog
end
local function settings() local d = db(); d.settings = d.settings or {}; return d.settings end
local function short(n) return (tostring(n or ""):gsub("%-.*$", "")) end

local refresh, autoOpen
local function prune()
  local l, now = log(), time()
  for i = #l, 1, -1 do if (l[i].at or 0) < now - 2 * NIGHT then table.remove(l, i) end end
  while #l > KEEP do table.remove(l, 1) end
end
local function add(e)
  local l = log()
  -- Un ítem anunciado al que nadie le tiró y que ya lo reemplazó otro: no queda en la lista.
  local last = l[#l]
  if last and last.k == "roll" and #last.ch == 0 and e.k == "roll" then table.remove(l) end
  l[#l + 1] = e
  prune()
  if autoOpen then autoOpen() end
  return e
end

-- ── Necesidad/Codicia (desde Collect.lua) ──────────────────────────────────────────────
local live = setmetatable({}, { __mode = "k" }) -- tirada de Collect → su fila
local function sync(e, r)
  local seen = {}
  for _, c in ipairs(e.ch or {}) do seen[c.w] = c.at end -- cuándo eligió cada uno (la primera vez que se vio)
  e.ch = {}
  for _, who in ipairs(r.order or {}) do
    local c = r.choices[who]
    e.ch[#e.ch + 1] = { w = who, c = c.c, n = c.n, at = seen[who] or time() }
  end
end
ns.rollsChanged = function(kind, r)
  local e = live[r]
  if not e then
    e = add({ k = "loot", link = r.link, item = r.item, at = r.at or time(), rollID = r.rollID, ch = {} })
    live[r] = e
  end
  sync(e, r)
  if kind == "close" then e.done, e.res, e.win = true, r.result, r.winner end
  if refresh then pcall(refresh) end
end

-- ── /roll ──────────────────────────────────────────────────────────────────────────────
local rollPat
local function getRollPat()
  if rollPat then return rollPat end
  local fmt = rawget(_G, "RANDOM_ROLL_RESULT") or "%s rolls %d (%d-%d)"
  local p = fmt:gsub("%%%d?%$?([sd])", function(k) return k == "s" and "\1" or "\2" end)
  p = p:gsub("[%(%)%.%+%-%*%?%[%]%^%$%%]", "%%%0"):gsub("\1", "(.+)"):gsub("\2", "(%%d+)")
  rollPat = "^" .. p .. "$"
  return rollPat
end
local function parseRoll(msg)
  local who, n, lo, hi = tostring(msg or ""):match(getRollPat())
  if not who then return nil end
  return short(who), tonumber(n), tonumber(lo), tonumber(hi)
end

-- El ítem al que va una tirada: el último anunciado hace menos de ROLL_WINDOW (o uno suelto nuevo).
local function current(now)
  local l = log()
  for i = #l, 1, -1 do
    local e = l[i]
    if e.k == "roll" and now - e.at <= ROLL_WINDOW then return e end
    if now - (l[i].at or 0) > ROLL_WINDOW then break end
  end
  return nil
end

local function choiceText(k) local t = (TEXTS[lang()] or TEXTS.es).choice or TEXTS.es.choice; return t[k] or k end
local function ncText(k) local t = (TEXTS[lang()] or TEXTS.es).nc or TEXTS.es.nc; return t[k] or k end
-- La fila de una tirada habilitada por el master looter (reparto, ítem, número de tirada).
local function mlEntry(ctx)
  local l = log()
  for i = #l, 1, -1 do
    local e = l[i]
    if e.k == "ml" and e.sid == ctx.s.sid and e.n == ctx.n and e.round == ctx.r.r then return e end
  end
  local who
  if ctx.r.who then who = {}; for w in pairs(ctx.r.who) do who[#who + 1] = w end; table.sort(who) end
  return add({ k = "ml", sid = ctx.s.sid, n = ctx.n, round = ctx.r.r, link = ctx.link, item = tonumber(tostring(ctx.link):match("item:(%d+)")),
    at = ctx.r.at or time(), secs = ctx.r.secs, who = who, ch = {} })
end
-- El master looter habilitó una tirada (Council.lua): su fila, y la ventana se abre para quien puede tirar.
ns.rollsRound = function(ctx)
  local e = mlEntry(ctx)
  local me = short(UnitName("player")):lower()
  if not ctx.r.who or ctx.r.who[me] then if ns.openRolls then pcall(ns.openRolls) end end
  if refresh then pcall(refresh) end
  return e
end

local function onRoll(msg)
  local who, n, lo, hi = parseRoll(msg)
  if not who then return nil end
  local now = time()
  local ctx = ns.councilRoll and ns.councilRoll(who, n, lo, hi)
  if ctx and ctx.r then
    local e = mlEntry(ctx)
    e.ch[#e.ch + 1] = { w = who, n = n, lo = lo, hi = hi, at = now, nc = ctx.flag ~= "" and ctx.flag or nil }
    e.last = now
    if refresh then pcall(refresh) end
    return e
  end
  local e = current(now) or add({ k = "roll", at = now, ch = {} })
  local rep = false
  for _, c in ipairs(e.ch) do if c.w == who and c.lo == 1 and c.hi == 100 and not c.rep then rep = true end end
  e.ch[#e.ch + 1] = { w = who, n = n, lo = lo, hi = hi, rep = (rep and lo == 1 and hi == 100) or nil, at = now,
    nc = (ctx and ctx.none and not e.link) and "none" or nil } -- con botín maestro, una suelta (sin ítem anunciado) no cuenta
  e.last = now
  if refresh then pcall(refresh) end
  return e
end

-- Un ítem anunciado en la banda: aviso de banda, líder, o un mensaje que pide tirar.
local ASK = { "roll", "tir", "rol", "rand", "need", "greed", "nece", "codi" }
local function onAnnounce(msg, sender, lead)
  local link = tostring(msg or ""):match("|c%x+|Hitem:[^|]+|h%[.-%]|h|r") or tostring(msg or ""):match("|Hitem:[^|]+|h%[.-%]|h")
  if not link then return nil end
  -- Los avisos del consejo de botín («[Rebirth Track] Falta responder por …») no son pedidos de
  -- tirada: si no, la ventana de Tiradas se abría sola al pedir o recordar intenciones.
  if tostring(msg):find("[Rebirth Track]", 1, true) then return nil end
  if not lead then
    local low, ok = tostring(msg):gsub("|H.-|h.-|h", ""):lower(), false
    for _, w in ipairs(ASK) do if low:find(w, 1, true) then ok = true; break end end
    if not ok then return nil end
  end
  local now, l = time(), log()
  local last = l[#l]
  if last and last.k == "roll" and last.link == link and now - last.at < 15 then return last end -- el mismo aviso repetido
  local e = add({ k = "roll", link = link, item = tonumber(link:match("item:(%d+)")), at = now, by = short(sender), ch = {} })
  if refresh then pcall(refresh) end
  return e
end

-- Quién ganó: en las de /roll, la tirada 1-100 más alta (sin repetidas); en las del juego, lo que dijo el juego.
local function winners(e)
  if e.k == "loot" then return e.win and { e.win } or {}, e.win and (function() for _, c in ipairs(e.ch) do if c.w == e.win then return c.n end end end)() end
  local best, who = -1, {}
  for _, c in ipairs(e.ch) do
    if c.lo == 1 and c.hi == 100 and not c.rep and not c.nc then
      if c.n > best then best, who = c.n, { c.w } elseif c.n == best then who[#who + 1] = c.w end
    end
  end
  return who, best >= 0 and best or nil
end
local function isOpen(e, now)
  now = now or time()
  if e.k == "loot" then return not e.done and now - e.at < LOOT_OPEN end
  if e.k == "ml" then
    local st = ns.councilRoundState and ns.councilRoundState(e.sid, e.n, e.round)
    if st then return st.open end
    return now <= e.at + (e.secs or 60)
  end
  return now - (e.last or e.at) <= ROLL_WINDOW and now - e.at <= 3 * ROLL_WINDOW
end

local function doRoll() local f = rawget(_G, "RandomRoll") or (C_RandomRoll and C_RandomRoll.RandomRoll); if f then f(1, 100) end end
local function lootRoll(e, kind) if e.rollID and RollOnLoot then RollOnLoot(e.rollID, kind) end end

-- ── Ventana ────────────────────────────────────────────────────────────────────────────
-- Cada ítem es una tarjeta: arriba el ítem y el resultado, abajo una tirada por renglón (lista hacia
-- abajo, no un renglón que se estira de costado). La tarjeta crece con las tiradas; entran las que
-- caben en el alto de la ventana (que se agranda desde abajo a la derecha) y la rueda pasa de ítem.
local WIN_W, WIN_H, MAX_CARDS, LINE_H, MAX_LINES = 500, 33 + 440 + 44, 20, 14, 25
local HEAD_H, MIN_H = 28, 46
local win, offset = nil, 0

local function namesOf(l) local o = {}; for i, w in ipairs(l) do o[i] = ns.ui.fullName(w) end; return table.concat(o, ", ") end
local function colorName(who)
  local U = ns.ui
  local cc = U.classColor(U.classOf(who))
  return ("|cff%02x%02x%02x%s|r"):format(math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5), U.fullName(who))
end
-- Fecha y hora: «18:42» si es de hoy, «05/12 18:42» si no; full = con segundos y año (tooltip).
local function when(at, full)
  if not at then return "" end
  if full then return date("%d/%m/%Y %H:%M:%S", at) end
  return (date("%d/%m", at) ~= date("%d/%m") and (date("%d/%m", at) .. " ") or "") .. date("%H:%M", at)
end
-- Las tiradas en el orden en que se hicieron (la última, resaltada), cada una con su hora: un renglón
-- por tirada.
local function summary(e, full)
  local U = ns.ui
  local out = {}
  local last = #e.ch
  for i, c in ipairs(e.ch) do
    local tail = ""
    if e.k == "loot" and c.c then tail = " |cff" .. U.HEX.muted .. choiceText(c.c) .. "|r" end
    if c.nc then tail = tail .. " |cff" .. U.HEX.red .. ncText(c.nc) .. "|r"
    elseif c.rep then tail = tail .. " |cff" .. U.HEX.muted .. "(" .. T("rep") .. ")|r"
    elseif c.lo and (c.lo ~= 1 or c.hi ~= 100) then tail = tail .. " |cff" .. U.HEX.muted .. "(" .. c.lo .. "-" .. c.hi .. ")|r" end
    local t = c.at and ("|cff" .. U.HEX.muted .. when(c.at, full) .. "|r ") or ""
    local num = c.n and (" " .. (c.nc and ("|cff5c6270" .. c.n .. "|r") or c.n)) or ""
    if i == last and last > 1 and not c.nc then -- la última: flecha y número en dorado
      out[#out + 1] = U.ICON.arrow .. t .. colorName(c.w) .. " |cff" .. U.HEX.gold .. (c.n or "") .. "|r" .. tail
    else
      out[#out + 1] = t .. colorName(c.w) .. num .. tail
    end
  end
  return out
end

local function create()
  local U = ns.ui
  win = U.window("RebirthTrackRollsFrame", WIN_W, WIN_H, "", { point = { "CENTER", 320, 40 } })
  win.rows = {}
  for i = 1, MAX_CARDS do
    local r = U.row(win, MIN_H, i)
    r.ic = U.icon(r, 32); r.ic:SetPoint("TOPLEFT", 10, -7)
    r.t1 = U.font(r, "GameFontNormal", U.C.text, "LEFT"); r.t1:SetPoint("TOPLEFT", 50, -7); r.t1:SetPoint("RIGHT", r, "RIGHT", -200, 0); r.t1:SetHeight(16)
    r.win = U.font(r, "GameFontNormal", U.C.green, "RIGHT"); r.win:SetPoint("TOPRIGHT", -12, -7); r.win:SetSize(180, 16)
    r.t2 = U.font(r, "GameFontHighlightSmall", U.C.muted, "LEFT"); r.t2:SetPoint("TOPLEFT", 50, -27); r.t2:SetPoint("RIGHT", r, "RIGHT", -20, 0); r.t2:SetHeight(14)
    r.lines = {}
    for j = 1, MAX_LINES do
      local fs = U.font(r, "GameFontHighlightSmall", U.C.text, "LEFT"); fs:SetHeight(LINE_H)
      fs:SetPoint("RIGHT", r, "RIGHT", -20, 0)
      r.lines[j] = fs
    end
    local all = { r.t1, r.win, r.t2 }
    for _, fs in ipairs(r.lines) do all[#all + 1] = fs end
    for _, fs in ipairs(all) do
      if fs.SetWordWrap then fs:SetWordWrap(false) end
      if fs.SetMaxLines then fs:SetMaxLines(1) end
    end
    -- Mientras se tira: «Tirar» (/roll) o los botones del juego (Necesidad/Codicia/Paso).
    -- Íconos con tooltip (no botones de texto): dados = tirar; espadas, moneda y cruz = Necesidad, Codicia, Paso.
    r.roll = U.imgButton(r, 24, U.TEX.roll, T("roll"), T("tipRollMl"), function() doRoll() end)
    r.roll:SetPoint("TOPRIGHT", -12, -4)
    r.need = U.imgButton(r, 24, U.TEX.need, choiceText("n"), T("tipNeed"), function(self) lootRoll(self:GetParent().e, 1) end)
    r.greed = U.imgButton(r, 24, U.TEX.greed, choiceText("g"), T("tipGreed"), function(self) lootRoll(self:GetParent().e, 2) end)
    r.pass = U.imgButton(r, 24, U.TEX.pass, choiceText("p"), T("tipPass"), function(self) lootRoll(self:GetParent().e, 0) end)
    r.pass:SetPoint("TOPRIGHT", -12, -4); r.greed:SetPoint("RIGHT", r.pass, "LEFT", -6, 0); r.need:SetPoint("RIGHT", r.greed, "LEFT", -6, 0)
    r.onEnter = function(self)
      local e = self.e
      if not e then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      if e.link and GameTooltip.SetHyperlink then GameTooltip:SetHyperlink(e.link) else GameTooltip:AddLine(T("loose"), 1, 1, 1) end
      if e.by then GameTooltip:AddLine(T("by"):format(ns.ui.fullName(e.by)), 0.6, 0.6, 0.6) end
      GameTooltip:AddLine(when(e.at, true), 0.6, 0.6, 0.6)
      for _, line in ipairs(summary(e, true)) do GameTooltip:AddLine(line, 1, 1, 1) end -- en orden, con fecha y hora completas
      GameTooltip:Show()
    end
    win.rows[i] = r
  end
  win.empty = U.font(win, "GameFontHighlightSmall", U.C.muted, "LEFT"); win.empty:SetPoint("TOPLEFT", 12, win.top - 14); win.empty:SetWidth(WIN_W - 24)
  if win.empty.SetWordWrap then win.empty:SetWordWrap(true) end
  if win.EnableMouseWheel then win:EnableMouseWheel(true) end
  win:SetScript("OnMouseWheel", function(_, d) offset = math.max(0, offset - d); refresh() end)
  local ft = U.footer(win, 40)
  win.rollBtn = U.button(ft, "", "pri", function() doRoll() end, { min = 110 })
  win.rollBtn:SetPoint("LEFT", 10, 0)
  win.autoBtn = U.button(ft, "", "off", function() settings().rollsAuto = settings().rollsAuto == false; refresh() end)
  win.autoBtn:SetPoint("LEFT", win.rollBtn, "RIGHT", 6, 0)
  win.resBtn = U.button(ft, "", nil, function() if ns.openReserves then ns.openReserves() end end)
  win.resBtn:SetPoint("LEFT", win.autoBtn, "RIGHT", 6, 0)
  win.night = U.font(ft, "GameFontHighlightSmall", U.C.muted, "LEFT"); win.night:SetPoint("LEFT", win.resBtn, "RIGHT", 10, 0)
  win.clearBtn = U.button(ft, "", "dng", function() db().rollsLog = {}; offset = 0; refresh() end)
  win.clearBtn:SetPoint("RIGHT", -24, 0)
  U.resizable(win, "rolls", 420, 33 + 3 * MIN_H + 52, function() if refresh then pcall(refresh) end end)
end

function refresh()
  if not win or not win:IsShown() then return end
  local U = ns.ui
  win.title:SetText(T("title"))
  win.rollBtn:SetLabel(U.glyph(U.TEX.roll, 16) .. " " .. T("roll") .. " 1-100"); win.rollBtn.tip = T("tipRollMl")
  win.resBtn:SetLabel(T("myRes")); win.resBtn.tip = T("tipRes")
  local auto = settings().rollsAuto ~= false
  win.autoBtn:SetLabel((auto and U.ICON.check or "") .. T("auto")); win.autoBtn:SetKind(auto and "on" or "off"); win.autoBtn.tip = T("autoTip")
  win.clearBtn:SetLabel(T("clear")); win.clearBtn.tip = T("tipClear")
  -- La noche: lo de las últimas horas, lo más nuevo arriba.
  local now, list = time(), {}
  local l = log()
  for i = #l, 1, -1 do if now - (l[i].at or 0) <= NIGHT then list[#list + 1] = l[i] end end
  local items = 0
  for _, e in ipairs(list) do if e.link then items = items + 1 end end
  win.night:SetText(T("night"):format(items))
  offset = math.max(0, math.min(offset, #list - 1))
  local room = ((win.GetHeight and win:GetHeight()) or WIN_H) - 33 - 44 -- alto para las tarjetas
  local y = 0
  win.empty:SetShown(#list == 0); win.empty:SetText(T("none"))
  for i, r in ipairs(win.rows) do
    local e = list[i + offset]
    if y < 0 then e = nil end -- ya no entra: la de antes llenó la ventana
    r.e = e
    local lines = e and summary(e) or {}
    r:SetShown(e and true or false)
    if e then
      if e.item then r.ic:SetItem(e.item) else r.ic:SetItem(nil, nil, "Interface\\Buttons\\UI-GroupLoot-Dice-Up") end
      local rtag, rlist = nil, nil
      if ns.loot and e.item then rtag, rlist = ns.loot.reservedTag(e.item) end
      local mlTag = e.k == "ml" and (" |cff" .. U.HEX.green .. T("mlRound"):format(e.round) .. "|r") or ""
      r.t1:SetText((e.link or T("loose")) .. " |cff" .. U.HEX.muted .. when(e.at) .. "|r" .. mlTag .. (rtag and (" |cff" .. U.HEX.amber .. rtag .. "|r") or ""))
      local open = isOpen(e, now)
      local who, n = winners(e)
      local res
      if open then res = "|cff" .. U.HEX.amber .. T("open") .. "|r"
        if #who > 0 then res = res .. " · " .. colorName(who[1]) .. (n and (" " .. n) or "") end
      elseif e.k == "loot" and e.res == "p" then res = "|cff" .. U.HEX.muted .. T("passed") .. "|r"
      elseif #who > 1 then res = "|cff" .. U.HEX.amber .. T("tie"):format(namesOf(who)) .. (n and (" " .. n) or "") .. "|r"
      elseif #who == 1 then res = T("won"):format(colorName(who[1])) .. (n and (" |cff" .. U.HEX.gold .. n .. "|r") or "")
      else res = "|cff" .. U.HEX.muted .. T("unknown") .. "|r" end
      r.win:SetText(res)
      local rnames = rlist and ns.loot.reservedNames(e.item)
      r.t2:SetText(rnames and ("|cff" .. U.HEX.muted .. T("resBy") .. "|r " .. rnames) or "")
      local st = e.k == "ml" and ns.councilRoundState and ns.councilRoundState(e.sid, e.n, e.round)
      if e.k == "ml" and e.who then
        local names = {}
        for _, w in ipairs(e.who) do names[#names + 1] = colorName(w:sub(1, 1):upper() .. w:sub(2)) end
        local left = 0
        if st then for _, w in ipairs(e.who) do if st.by[w] == nil then left = left + 1 end end end
        local head = T("mlOnly"):format(table.concat(names, ", ")) .. ((open and left > 0) and (" · " .. T("mlLeft"):format(left)) or "")
        r.t2:SetText("|cff" .. U.HEX.muted .. head .. "|r")
      end
      local rollBtns = open and (e.k == "roll" or (e.k == "ml" and (not st or st.canRoll)))
      local lootBtns = open and e.k == "loot" and e.rollID ~= nil
      r.roll:SetShown(rollBtns)
      r.need:SetShown(lootBtns); r.greed:SetShown(lootBtns); r.pass:SetShown(lootBtns)
      -- Con botones a la derecha, el resultado se corre a la línea de abajo (no se pisan).
      r.win:SetShown(not (rollBtns or lootBtns))
      if (rollBtns or lootBtns) and e.k ~= "ml" then r.t2:SetText(res .. ((r.t2:GetText() or "") ~= "" and (" · " .. r.t2:GetText()) or "")) end
      -- Las tiradas, una por renglón debajo del título (y del renglón de info si lo hay).
      local hasInfo = (r.t2:GetText() or "") ~= ""
      r.t2:SetShown(hasInfo)
      local top = -HEAD_H - (hasInfo and 16 or 0)
      local nl = #lines
      for j, fs in ipairs(r.lines) do
        local text = lines[j]
        if j == MAX_LINES and nl > MAX_LINES then text = "|cff" .. U.HEX.muted .. T("more"):format(nl - MAX_LINES + 1) .. "|r" end
        if text then
          fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", r, "TOPLEFT", 50, top - (j - 1) * LINE_H); fs:SetPoint("RIGHT", r, "RIGHT", -20, 0)
          fs:SetText(text)
        end
        fs:SetShown(text and true or false)
      end
      -- La tarjeta crece con sus tiradas; si no entra (y no es la primera), se corta acá.
      local h = math.max(MIN_H, -top + math.min(nl, MAX_LINES) * LINE_H + 6)
      if i > 1 and y + h > room then
        r.e = nil; r:Hide(); y = -1
      else
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 1, win.top - y); r:SetPoint("TOPRIGHT", -1, win.top - y)
        r:SetHeight(h); r.y, r.h = y, h; y = y + h
      end
    end
  end
end

local function open()
  if not win then create() end
  win:Show()
  refresh()
end
ns.openRolls = open
function autoOpen()
  if win and win:IsShown() then return end
  if settings().rollsAuto == false or not (IsInGroup and IsInGroup()) then return end
  ns.shell.loose("rolls", open)
end

local f = CreateFrame("Frame")
for _, ev in ipairs({ "CHAT_MSG_SYSTEM", "CHAT_MSG_RAID_WARNING", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_PARTY" }) do f:RegisterEvent(ev) end
f:SetScript("OnEvent", function(_, event, msg, sender)
  if event == "CHAT_MSG_SYSTEM" then pcall(onRoll, msg)
  else pcall(onAnnounce, msg, sender, event ~= "CHAT_MSG_RAID" and event ~= "CHAT_MSG_PARTY") end
end)

-- Para las pruebas (tests/run.lua).
ns._rolls = { summary = summary, onRoll = onRoll, onAnnounce = onAnnounce, parseRoll = parseRoll, winners = winners, isOpen = isOpen, log = log, open = open,
  refresh = function() return refresh() end, win = function() return win end }
