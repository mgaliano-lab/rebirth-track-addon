local ADDON, ns = ...
ns = ns or {}

-- ── Botín: reservas e historial del consejo ──────────────────────────────────────────────────
-- Reservas (como Gargul): cada uno reserva hasta 2 ítems por evento, en la web o acá (/rt reservas,
-- Mayús+clic en un ítem). Son datos compartidos «rs» (Shared.lua): key «evento|GUID», data «id,id».
-- Se ven en Tiradas («reservado ×2») y en el tooltip de cada ítem, junto con lo que sabe el sitio:
-- quién ya lo tiene, quién lo pidió y no le tocó, y quién ya ganó algo esta semana (+1).
-- Historial (como RCLootCouncil): /rt historial, por jugador, con lo del sitio (8 semanas,
-- RebirthTrackLootHistory en Plans.lua) más lo de esta noche (Tiradas).

local U = ns.ui
local C = U.C
local S = ns.shared
local MAX_RES = 2

local TX = {
  es = {
    reserves = "Mis reservas", reservedN = "reservado ×%d", reserved = "reservado", reservedBy = "Reservado por: %s", onlyThey = "solo ellos tiran",
    have = "Ya lo tienen: %s", mineSince = "Tuyo desde el %s (%s)", council = "consejo", asked = "Lo pidieron: %s", plusOne = "+1 esta semana: %s", remove = "Sacar", none = "—",
    hint = "Pegá el link o el número del ítem y Enter", free = "Libre: Mayús+clic en un ítem para reservarlo", howTo = "También desde el chat, una guía de botín o la web.", noEvent = "No hay eventos para reservar.", full = "Ya reservaste %d ítems: sacá uno.",
    added = "Reservaste %s para %s.", needGuid = "Todavía no se sabe tu personaje.", slots = "%d de %d", event = "Evento",
    history = "Historial de botín", player = "Jugador", items = "ítems · asist.", date = "Fecha", item = "Ítem", resp = "Respuesta", votes = "Votos", how = "Cómo",
    search = "Buscar jugador o ítem…", fromSite = "Viene del sitio (8 semanas) y se suma lo de esta noche", lost = "Pidió y no le tocó: %s",
    tonight = "esta noche", lostTag = "no le tocó", roll = "tirada", att = "asistencia %d/%d", plus = "+1 esta semana", empty = "Todavía no hay historial.",
    quality = { [0] = "Pobre", "Común", "Poco común", "Raro", "Épico", "Legendario" }, qTip = "Mostrar u ocultar los ítems de esta rareza",
  },
  en = {
    reserves = "My reserves", reservedN = "reserved ×%d", reserved = "reserved", reservedBy = "Reserved by: %s", onlyThey = "only they roll",
    have = "Already have it: %s", mineSince = "Yours since %s (%s)", council = "council", asked = "Asked for it: %s", plusOne = "+1 this week: %s", remove = "Remove", none = "—",
    hint = "Paste the item link or number and press Enter", free = "Free: Shift+click an item to reserve it", howTo = "Also from chat, a loot guide or the website.", noEvent = "No events to reserve for.", full = "You already reserved %d items: remove one.",
    added = "You reserved %s for %s.", needGuid = "Your character isn't known yet.", slots = "%d of %d", event = "Event",
    history = "Loot history", player = "Player", items = "items · att.", date = "Date", item = "Item", resp = "Response", votes = "Votes", how = "How",
    search = "Search player or item…", fromSite = "From the site (8 weeks) plus tonight", lost = "Asked and didn't get it: %s",
    tonight = "tonight", lostTag = "didn't get it", roll = "roll", att = "attendance %d/%d", plus = "+1 this week", empty = "No history yet.",
    quality = { [0] = "Poor", "Common", "Uncommon", "Rare", "Epic", "Legendary" }, qTip = "Show or hide items of this rarity",
  },
}
local function T(k) local l = ns.lang and ns.lang() or "es"; return (TX[l] or TX.es)[k] or TX.es[k] or k end
local function say(m) if ns.say then ns.say(m) else print(m) end end
local function hex(c, s) return ("|cff%s%s|r"):format(c, s) end
local function lower(s) return tostring(s or ""):lower() end
local function short(n) return (tostring(n or ""):gsub("%-.*$", "")) end
local function itemId(s) return tonumber(tostring(s or ""):match("item:(%d+)")) or tonumber(s) end
local function itemLink(id)
  local _, link = (C_Item and C_Item.GetItemInfo or GetItemInfo or function() end)(id)
  return link or ("[item:" .. id .. "]")
end
-- Rareza del ítem (nil si el juego todavía no lo tiene en cache: se muestra y se redibuja al llegar).
local function itemQuality(id)
  local q = C_Item and C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(id)
  if q == nil then q = select(3, (C_Item and C_Item.GetItemInfo or GetItemInfo or function() end)(id)) end
  return tonumber(q)
end
local function colored(name)
  local cc = U.classColor(U.classOf(name))
  return ("|cff%02x%02x%02x%s|r"):format(math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5), U.fullName(name))
end

-- ── Reservas ─────────────────────────────────────────────────────────────────────────────────
local function upcoming()
  local now, out = time(), {}
  for _, e in ipairs(ns._events and ns._events.events() or {}) do if e.starts + 6 * 3600 > now then out[#out + 1] = e end end
  return out
end
local function eventName(e) return (e.instance ~= "" and e.instance or e.name) .. " · " .. date("%d/%m %H:%M", e.starts) end
-- itemId → { { name, order } } para un evento (o para los próximos, si no se dice).
local function reservesOf(eventId)
  local out = {}
  local ids = {}
  if eventId then ids[tostring(eventId)] = true else for _, e in ipairs(upcoming()) do ids[tostring(e.id)] = true end end
  for _, r in ipairs(S.list("rs")) do
    local ev = r.key:match("^(%d+)|")
    if ev and ids[ev] then
      local i = 0
      for id in r.data:gmatch("%d+") do
        i = i + 1
        local n = tonumber(id)
        out[n] = out[n] or {}
        table.insert(out[n], { name = r.name, order = i, guid = r.key:match("|(.+)$") })
      end
    end
  end
  for _, list in pairs(out) do table.sort(list, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.name < b.name end) end
  return out
end
-- Lo mismo para los próximos eventos, sin releer todo cada vez: el tooltip se redibuja varias veces por
-- segundo (y al comparar son tres). Se rehace si cambió un dato compartido o un evento, y cada 30 s
-- (los eventos que terminan).
local resCache = {}
local function reservesNow()
  local rev, src = S.stamp()
  local ev, slot = ns.eventsRev or 0, math.floor(time() / 30)
  local c = resCache
  if c.map and c.rev == rev and c.src == src and c.ev == ev and c.slot == slot then return c.map end
  resCache = { rev = rev, src = src, ev = ev, slot = slot, map = reservesOf() }
  return resCache.map
end
local function myReserves(eventId)
  local r = S.get("rs", eventId .. "|" .. (UnitGUID("player") or ""))
  local out = {}
  if r then for id in r.data:gmatch("%d+") do out[#out + 1] = tonumber(id) end end
  return out
end
local function setMine(eventId, ids)
  local guid = UnitGUID("player")
  if not guid then say(T("needGuid")); return nil end
  local list = {}
  for i = 1, math.min(#ids, MAX_RES) do list[i] = tostring(ids[i]) end
  return S.put("rs", eventId .. "|" .. guid, table.concat(list, ","))
end
local selEvent
local function reserve(id, eventId)
  id = itemId(id)
  eventId = eventId or selEvent or (upcoming()[1] and upcoming()[1].id)
  if not id then return false end
  if not eventId then say(T("noEvent")); return false end
  local mine = myReserves(eventId)
  for _, x in ipairs(mine) do if x == id then return true end end
  if #mine >= MAX_RES then say(T("full"):format(MAX_RES)); return false end
  mine[#mine + 1] = id
  if not setMine(eventId, mine) then return false end
  for _, e in ipairs(upcoming()) do if e.id == eventId then say(T("added"):format(itemLink(id), eventName(e))) end end
  return true
end
local function unreserve(id, eventId)
  local mine, out = myReserves(eventId), {}
  for _, x in ipairs(mine) do if x ~= id then out[#out + 1] = x end end
  return setMine(eventId, out)
end

-- ── Historial (lo del sitio + esta noche) ───────────────────────────────────────────────────
local GAMES = { [1] = "retail", [2] = "era", [5] = "anniversary", [11] = "classic", [14] = "classic", [19] = "classic", [18] = "forever" }
-- { name, item, resp, votes, how, at, won }
-- Lo del sitio no cambia mientras se juega (Plans.lua se lee al cargar): se interpreta una sola vez y queda
-- también por ítem, para el tooltip.
local NONE = {}
local webCache = {}
local function webHistory()
  local src = rawget(_G, "RebirthTrackLootHistory")
  local list = type(src) == "table" and src[GAMES[WOW_PROJECT_ID or 0] or ""]
  if type(list) ~= "table" then list = NONE end
  if webCache.list == list and webCache.n == #list then return webCache end
  local out, byItem = {}, {}
  for _, line in ipairs(list) do
    local f = {}
    for v in (tostring(line) .. ";"):gmatch("([^;]*);") do f[#f + 1] = v end
    if f[1] == "lh1" and f[2] ~= "" and tonumber(f[3]) then
      out[#out + 1] = { name = f[2], item = tonumber(f[3]), resp = f[4] or "", votes = f[5] or "", how = f[6] or "", at = tonumber(f[7]) or 0, won = f[8] ~= "0" }
      local x = out[#out]
      byItem[x.item] = byItem[x.item] or {}
      table.insert(byItem[x.item], x)
    end
  end
  webCache = { list = list, n = #list, all = out, byItem = byItem }
  return webCache
end
-- Lo de esta noche: los ganadores de Tiradas (item: solo los de ese ítem).
local function tonight(fn, item)
  local rolls = ns._rolls
  if not (rolls and rolls.log) then return end
  for _, e in ipairs(rolls.log()) do
    if e.item and e.done and (not item or e.item == item) then
      local who = rolls.winners(e)
      if who and #who == 1 then fn({ name = U.fullName(who[1]), item = e.item, resp = T("tonight"), votes = "", how = T("roll"), at = e.at or time(), won = true, local_ = true }) end
    end
  end
end
-- item: solo lo de ese ítem (tooltip).
local function history(item)
  local out, web = {}, webHistory()
  for _, x in ipairs(item and (web.byItem[item] or NONE) or web.all) do out[#out + 1] = x end
  -- La app sube las tiradas y el sitio las devuelve en su historial: lo que ya vino de ahí no se repite. Se
  -- descuenta de a uno, porque el mismo ítem puede haber caído dos veces.
  local used = {}
  tonight(function(x)
    local best
    for _, w in ipairs(web.byItem[x.item] or NONE) do
      local d = w.at - x.at
      if w.won and not used[w] and lower(short(w.name)) == lower(short(x.name)) and d > -3600 and d < 86400 and (not best or math.abs(d) < math.abs(best.at - x.at)) then best = w end
    end
    if best then used[best] = true else out[#out + 1] = x end
  end, item)
  table.sort(out, function(a, b) return a.at > b.at end)
  return out
end
local function weekStart()
  local t = date("*t")
  local wd = (t.wday + 5) % 7 -- lunes = 0
  return time({ year = t.year, month = t.month, day = t.day, hour = 0 }) - wd * 86400
end
local function wonThisWeek(h)
  local since, out = weekStart(), {}
  for _, x in ipairs(h or webHistory().all) do if x.won and x.at >= since then out[lower(short(x.name))] = true end end
  if not h then tonight(function(x) if x.at >= since then out[lower(short(x.name))] = true end end) end
  return out
end

-- ── Tooltip ──────────────────────────────────────────────────────────────────────────────────
local function tooltipLines(id)
  local lines = {}
  local res = reservesNow()[id]
  local h = history(id)
  if res then
    local names = {}
    for i, r in ipairs(res) do names[i] = colored(r.name) .. (#res > 1 and (" (" .. r.order .. "º)") or "") end
    lines[#lines + 1] = T("reservedBy"):format(table.concat(names, ", "))
  end
  -- Desde cuándo es mío: lo de esta noche (consejo) o lo último que trae el historial de la web.
  local me = lower(short(UnitName and UnitName("player") or ""))
  local yours = ns.councilYours and ns.councilYours(id)
  if yours then
    lines[#lines + 1] = T("mineSince"):format(date("%d/%m", yours.at), yours.kind ~= "" and (T("council") .. ", " .. yours.kind) or T("council"))
  else
    for _, x in ipairs(h) do
      if x.won and x.item == id and lower(short(x.name)) == me then
        local how = (x.how ~= "" and x.how or T("council")) .. (x.resp ~= "" and (", " .. x.resp) or "")
        lines[#lines + 1] = T("mineSince"):format(date("%d/%m", x.at), how)
        break
      end
    end
  end
  local have, asked, seen = {}, {}, {}
  for _, x in ipairs(h) do
    if x.item == id and not seen[x.name .. (x.won and "1" or "0")] then
      seen[x.name .. (x.won and "1" or "0")] = true
      if x.won then have[#have + 1] = colored(x.name) else asked[#asked + 1] = colored(x.name) .. (x.resp ~= "" and (" " .. hex(U.HEX.muted, x.resp)) or "") end
    end
  end
  if #have > 0 then lines[#lines + 1] = T("have"):format(table.concat(have, ", ")) end
  if #asked > 0 then lines[#lines + 1] = T("asked"):format(table.concat(asked, ", ")) end
  if res then
    local w, plus = wonThisWeek(), {}
    for _, r in ipairs(res) do if w[lower(short(r.name))] then plus[#plus + 1] = colored(r.name) end end
    if #plus > 0 then lines[#lines + 1] = T("plusOne"):format(table.concat(plus, ", ")) end
  end
  return lines
end
-- redraw: solo en los clientes viejos. Con TooltipDataProcessor el juego llama a Show() después de los
-- ganchos; llamarlo acá acomoda el tooltip otra vez por cada bloque.
local function addTooltip(tt, id, redraw)
  if not tt or not id then return end
  local lines = tooltipLines(id)
  if #lines == 0 then return end
  tt:AddLine(" ")
  tt:AddLine("Rebirth Track", C.gold[1], C.gold[2], C.gold[3])
  for _, l in ipairs(lines) do tt:AddLine(l, 1, 1, 1, true) end
  if redraw and tt.Show then tt:Show() end
end
local function hookTooltips()
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt, data) if data and data.id then pcall(addTooltip, tt, data.id) end end)
    return
  end
  for _, tt in ipairs({ GameTooltip, ItemRefTooltip }) do
    if tt and tt.HookScript then
      pcall(tt.HookScript, tt, "OnTooltipSetItem", function(self)
        local _, link = self:GetItem()
        pcall(addTooltip, self, itemId(link), true)
      end)
    end
  end
end

-- ── Ventana: Mis reservas ────────────────────────────────────────────────────────────────────
local rwin
local refreshRes
local function buildRes()
  rwin = U.window("RebirthTrackReserves", 360, 228, T("reserves"), { point = { "CENTER", 260, 60 } })
  ns.ui.scalable(rwin, "reserves") -- se agranda/achica desde la esquina de abajo a la derecha
  rwin.evBtn = U.button(rwin, "", nil, function()
    local list = upcoming()
    if #list == 0 then return end
    local idx = 1
    for i, e in ipairs(list) do if e.id == selEvent then idx = i end end
    selEvent = list[(idx % #list) + 1].id
    refreshRes()
  end, { w = 340 })
  rwin.evBtn:SetPoint("TOPLEFT", 10, rwin.top - 8)
  rwin.count = U.font(rwin, "GameFontHighlightSmall", C.muted, "RIGHT"); rwin.count:SetPoint("TOPRIGHT", -12, rwin.top - 38)
  rwin.slots = {}
  for i = 1, MAX_RES do
    local r = CreateFrame("Frame", nil, rwin); r:SetSize(340, 30); r:SetPoint("TOPLEFT", 10, rwin.top - 50 - (i - 1) * 34)
    r.ic = U.icon(r, 24); r.ic:SetPoint("LEFT", 0, 0)
    r.t = U.font(r, "GameFontHighlightSmall", C.text, "LEFT"); r.t:SetPoint("LEFT", 30, 0); r.t:SetWidth(230)
    r.rm = U.button(r, T("remove"), "dng", nil); r.rm:SetPoint("RIGHT", 0, 0)
    rwin.slots[i] = r
  end
  rwin.how = U.font(rwin, "GameFontHighlightSmall", C.muted, "LEFT"); rwin.how:SetPoint("BOTTOMLEFT", 10, 40); rwin.how:SetWidth(340)
  rwin.how:SetText(T("howTo"))
  rwin.input = U.input(rwin, 340, 22, T("hint")); rwin.input:SetPoint("BOTTOMLEFT", 10, 12)
  rwin.input:SetScript("OnEnterPressed", function(self) if reserve(self:GetText()) then self:SetText("") end; self:ClearFocus(); refreshRes() end)
end
function refreshRes()
  if not rwin or not rwin:IsShown() then return end
  local list = upcoming()
  if not selEvent and list[1] then selEvent = list[1].id end
  local ev
  for _, e in ipairs(list) do if e.id == selEvent then ev = e end end
  rwin.evBtn:SetLabel(ev and eventName(ev) or T("noEvent"))
  local mine = ev and myReserves(ev.id) or {}
  rwin.count:SetText(T("slots"):format(#mine, MAX_RES))
  for i, r in ipairs(rwin.slots) do
    local id = mine[i]
    if id then
      r.ic:SetItem(id); r.t:SetWidth(230); r.t:SetText(itemLink(id))
    else -- espacio libre: ranura vacía (no el «?» del juego) y cómo llenarla
      r.ic:SetItem(nil, nil, "Interface\\PaperDoll\\UI-Backpack-EmptySlot")
      r.ic.edgeT:SetColor(0.27, 0.29, 0.34, 1)
      r.t:SetWidth(310); r.t:SetText(hex(U.HEX.muted, T("free")))
    end
    r.rm:SetShown(id ~= nil)
    r.rm:SetScript("OnClick", function() unreserve(id, ev.id); refreshRes() end)
  end
end
local function openReserves(eventId)
  if not rwin then buildRes() end
  if eventId then selEvent = eventId end
  rwin:Show(); refreshRes()
end
ns.openReserves = openReserves

-- Mayús+clic en un ítem con la ventana abierta: se reserva. Con hooksecurefunc y no reemplazando la
-- función: reemplazar una global del juego la «contamina» y en Forever/Retail rompe lo que la usa.
local function hookShiftClick()
  if not hooksecurefunc then return end
  local function onLink(link)
    if rwin and rwin:IsShown() and IsShiftKeyDown and IsShiftKeyDown() and itemId(link) then pcall(reserve, link); pcall(refreshRes) end
  end
  if type(rawget(_G, "HandleModifiedItemClick")) == "function" then hooksecurefunc("HandleModifiedItemClick", onLink)
  elseif type(rawget(_G, "ChatEdit_InsertLink")) == "function" then hooksecurefunc("ChatEdit_InsertLink", onLink) end
end

-- ── Ventana: Historial ───────────────────────────────────────────────────────────────────────
local hwin, hsel, hfilter = nil, nil, ""
local refreshHist
-- Rarezas que se muestran (quedan guardadas); de entrada, épicos o más.
local function qualities()
  local d = ns.db and ns.db() or {}
  if type(d.lootHistQ) ~= "table" then d.lootHistQ = { [4] = true, [5] = true } end
  return d.lootHistQ
end
local function qualityShown(id)
  local q = itemQuality(id)
  if q == nil then return true end
  local on = qualities()
  return on[math.min(math.max(q, 0), 5)] and true or false
end
local ITEM_H = 44
local function buildHist()
  hwin = U.window("RebirthTrackLootHistoryWin", 860, 640, T("history"), { point = { "CENTER", 0, 30 } })
  ns.ui.scalable(hwin, "lootHistory") -- se agranda/achica desde la esquina de abajo a la derecha
  hwin.search = U.input(hwin, 200, 22, T("search")); hwin.search:SetPoint("TOPLEFT", 10, hwin.top - 8)
  -- Filtro por rareza: un botón por color, prendido = se muestra.
  hwin.qbtn = {}
  local prev
  for q = 0, 5 do
    local b = U.button(hwin, "", nil, function(self)
      local on = qualities(); on[self.q] = not on[self.q] or nil
      refreshHist()
    end, { h = 22 })
    b.q, b.tip = q, T("qTip")
    local c = U.QUALITY[q]
    b:SetLabel(("|cff%02x%02x%02x%s|r"):format(math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255), T("quality")[q]))
    if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("LEFT", hwin.search, "RIGHT", 10, 0) end
    b.SetKind = function(self)
      local on = qualities()[self.q]
      local cc = U.QUALITY[self.q]
      if self.bgT.SetVertexColor then
        if on then self.bgT:SetVertexColor(cc[1] * 0.3, cc[2] * 0.3, cc[3] * 0.3, 1) else self.bgT:SetVertexColor(C.btn[1], C.btn[2], C.btn[3], 1) end
      end
      if on then self.edgeT:SetColor(cc[1], cc[2], cc[3], 1) else self.edgeT:SetColor(C.btnLine[1], C.btnLine[2], C.btnLine[3], 1) end
      self:SetAlpha(on and 1 or 0.55)
    end
    hwin.qbtn[q] = b
    prev = b
  end
  hwin.search:SetScript("OnTextChanged", function(self) hfilter = lower(self:GetText()); if self.updatePlaceholder then self:updatePlaceholder() end; refreshHist() end)
  hwin.left = CreateFrame("Frame", nil, hwin); hwin.left:SetPoint("TOPLEFT", 1, hwin.top - 38); hwin.left:SetPoint("BOTTOMLEFT", 1, 37); hwin.left:SetWidth(230)
  U.fill(hwin.left, C.sub, 1)
  hwin.right = CreateFrame("Frame", nil, hwin); hwin.right:SetPoint("TOPLEFT", 232, hwin.top - 38); hwin.right:SetPoint("BOTTOMRIGHT", -1, 37)
  hwin.head = U.font(hwin.right, "GameFontNormal", C.gold, "LEFT"); hwin.head:SetPoint("TOPLEFT", 10, -8)
  hwin.sub = U.font(hwin.right, "GameFontHighlightSmall", C.muted, "LEFT"); hwin.sub:SetPoint("TOPLEFT", 10, -26)
  -- Lo del jugador: una fila por ítem con su ícono (como la ventana de BiS), con scroll.
  local scroll = CreateFrame("ScrollFrame", "RebirthTrackLootHistoryScroll", hwin.right)
  scroll:SetPoint("TOPLEFT", 0, -46); scroll:SetPoint("BOTTOMRIGHT", 0, 0)
  hwin.list = CreateFrame("Frame", nil, scroll); hwin.list:SetSize(446, 1)
  scroll:SetScrollChild(hwin.list)
  if scroll.EnableMouseWheel then scroll:EnableMouseWheel(true) end
  scroll:SetScript("OnMouseWheel", function(self, delta)
    local max = (self.GetVerticalScrollRange and self:GetVerticalScrollRange()) or 0
    local now = (self.GetVerticalScroll and self:GetVerticalScroll()) or 0
    self:SetVerticalScroll(math.max(0, math.min(max, now - (delta or 0) * ITEM_H * 2)))
  end)
  scroll:SetScript("OnSizeChanged", function(self, w) if w and w > 0 then hwin.list:SetWidth(w) end end)
  hwin.scroll = scroll
  hwin.prow, hwin.drow = {}, {}
  local ft = U.footer(hwin, 36)
  hwin.hint = U.font(ft, "GameFontHighlightSmall", C.muted, "LEFT"); hwin.hint:SetPoint("LEFT", 10, 0); hwin.hint:SetText(T("fromSite"))
end
local function line(parent, store, i, y, h)
  local r = store[i]
  if not r then r = U.row(parent, h, i); r.a = U.font(r, "GameFontHighlightSmall", C.text, "LEFT"); r.b = U.font(r, "GameFontHighlightSmall", C.muted, "RIGHT"); store[i] = r end
  r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, y); r:SetPoint("RIGHT", parent, "RIGHT", 0, 0); r:SetHeight(h); r:Show()
  return r
end
-- Fila de un ítem: ícono con el borde de su rareza, el nombre en su color y debajo fecha y cómo fue.
local function itemRow(i)
  local r = hwin.drow[i]
  if r then return r end
  r = U.row(hwin.list, ITEM_H, i)
  r.icon = U.icon(r, 32); r.icon:SetPoint("LEFT", 10, 0)
  r.name = U.font(r, "GameFontNormalSmall", C.text, "LEFT"); r.name:SetPoint("TOPLEFT", 50, -7); r.name:SetPoint("RIGHT", -96, 0)
  r.info = U.font(r, "GameFontHighlightSmall", C.muted, "LEFT"); r.info:SetPoint("BOTTOMLEFT", 50, 7); r.info:SetPoint("RIGHT", -96, 0)
  if r.name.SetWordWrap then r.name:SetWordWrap(false); r.info:SetWordWrap(false) end
  r.tag = U.pill(r); r.tag:SetPoint("RIGHT", -10, 0)
  -- Pasar el mouse por la fila: el tooltip del ítem (con lo que sabe el sitio).
  r.onEnter = function(self) if self.icon.id then self.icon:GetScript("OnEnter")(self.icon) end end
  r:SetScript("OnClick", function(self)
    if self.icon.id and IsShiftKeyDown and IsShiftKeyDown() and ChatEdit_InsertLink then ChatEdit_InsertLink(itemLink(self.icon.id)) end
  end)
  hwin.drow[i] = r
  return r
end
local function itemName(id)
  local name = (C_Item and C_Item.GetItemInfo or GetItemInfo or function() end)(id)
  local q = U.QUALITY[itemQuality(id) or 1] or U.QUALITY[1]
  return ("|cff%02x%02x%02x%s|r"):format(math.floor(q[1] * 255 + 0.5), math.floor(q[2] * 255 + 0.5), math.floor(q[3] * 255 + 0.5), name or ("item:" .. id))
end

function refreshHist()
  if not hwin or not hwin:IsShown() then return end
  local h = history()
  local byName, order = {}, {}
  local web = {}
  local src = rawget(_G, "RebirthTrackGuildWeb")
  local wl = type(src) == "table" and type(src.members) == "table" and src.members[GAMES[WOW_PROJECT_ID or 0] or ""] or {}
  for _, l in ipairs(type(wl) == "table" and wl or {}) do
    local f = {}
    for v in (tostring(l) .. ";"):gmatch("([^;]*);") do f[#f + 1] = v end
    if f[2] then web[lower(f[2])] = { a = tonumber(f[4]), r = tonumber(f[5]) } end
  end
  for _, x in ipairs(h) do
    local k = x.name
    local match = (hfilter == "" or lower(k):find(hfilter, 1, true) or lower(itemLink(x.item)):find(hfilter, 1, true)) and qualityShown(x.item)
    if match then
      if not byName[k] then byName[k] = { n = 0, list = {} }; order[#order + 1] = k end
      if x.won then byName[k].n = byName[k].n + 1 end
      table.insert(byName[k].list, x)
    end
  end
  for _, b in pairs(hwin.qbtn or {}) do b:SetKind() end
  table.sort(order, function(a, b) return byName[a].n > byName[b].n end)
  if not hsel or not byName[hsel] then hsel = order[1] end
  for _, r in ipairs(hwin.prow) do r:Hide() end
  for i, k in ipairs(order) do
    if i > 15 then break end
    local r = line(hwin.left, hwin.prow, i, -(i - 1) * 22, 22)
    local w = web[lower(k)]
    r.a:SetPoint("LEFT", 8, 0); r.a:SetText(colored(k))
    r.b:SetPoint("RIGHT", -8, 0); r.b:SetText(byName[k].n .. (w and w.r and (" · " .. (w.a or 0) .. "/" .. w.r) or ""))
    r:SetScript("OnClick", function() hsel = k; refreshHist() end)
    if k == hsel then r.bgT:SetVertexColor(C.hover[1], C.hover[2], C.hover[3], 1) end
  end
  for _, r in ipairs(hwin.drow) do r:Hide() end
  if not hsel then hwin.head:SetText(T("empty")); hwin.sub:SetText(""); return end
  local w = web[lower(hsel)]
  local plus = wonThisWeek(h)[lower(short(hsel))]
  hwin.head:SetText(colored(hsel))
  hwin.sub:SetText((w and w.r and T("att"):format(w.a or 0, w.r) or "") .. (plus and ("  " .. hex(U.HEX.amber, T("plus"))) or ""))
  local y = 0
  for i, x in ipairs(byName[hsel].list) do
    local r = itemRow(i)
    r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, y); r:SetPoint("RIGHT", hwin.list, "RIGHT", 0, 0); r:Show()
    r.icon:SetItem(x.item)
    r.name:SetText(itemName(x.item))
    local how = {}
    for _, v in ipairs({ x.resp, x.votes, x.how }) do if v ~= "" then how[#how + 1] = v end end
    r.info:SetText(date("%d/%m", x.at) .. (#how > 0 and (" · " .. table.concat(how, " · ")) or ""))
    if not x.won then r.tag:Set(T("lostTag"), "exp"); r.tag:Show()
    elseif x.local_ then r.tag:Set(T("tonight"), "pend"); r.tag:Show()
    else r.tag:Hide() end
    y = y - ITEM_H
  end
  hwin.list:SetHeight(math.max(1, -y))
end
local function openHistory(name)
  if not hwin then buildHist() end
  if name then hsel = U.fullName(name) end
  hwin:Show(); refreshHist()
end
ns.openLootHistory = openHistory

-- Lo que usa Tiradas: etiqueta «reservado ×N» y quiénes.
ns.loot = {
  reservedTag = function(id)
    local res = id and reservesNow()[id]
    if not res then return nil end
    return #res > 1 and T("reservedN"):format(#res) or T("reserved"), res
  end,
  reservedNames = function(id)
    local res = id and reservesNow()[id]
    if not res then return nil end
    local names = {}
    for i, r in ipairs(res) do names[i] = colored(r.name) end
    return table.concat(names, ", ")
  end,
  tooltipLines = tooltipLines,
}

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("GET_ITEM_INFO_RECEIVED")
-- La primera vez el juego no tiene los ítems en cache y salen como [item:N]: cuando llegan, se redibuja
-- (una vez por tanda, no por cada ítem).
local pendingRedraw = false
f:SetScript("OnEvent", function(_, ev)
  if ev == "PLAYER_LOGIN" then pcall(hookTooltips); pcall(hookShiftClick); return end
  if pendingRedraw or not (hwin and hwin:IsShown()) then return end
  pendingRedraw = true
  C_Timer.After(0.2, function() pendingRedraw = false; if refreshHist then pcall(refreshHist) end end)
end)
S.on("rs", function() if refreshRes then refreshRes() end end)

ns._loot = { webHistory = function() return webHistory().all end, reservesOf = reservesOf, myReserves = myReserves, reserve = reserve, unreserve = unreserve, history = history, wonThisWeek = wonThisWeek,
  tooltipLines = tooltipLines, qualityShown = qualityShown, openReserves = openReserves, openHistory = openHistory, upcoming = upcoming,
  win = function() return rwin end, hwin = function() return hwin end }
