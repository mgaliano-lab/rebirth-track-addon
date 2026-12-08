-- Rebirth Track · Recetas con lo del banco (solo local)
-- En la ventana de profesión del juego, al lado de cada receta, suma lo que tenés en el banco personal
-- (lo que anotó Bank.lua la última vez que lo abriste, RebirthTrackBank):
--   · «Venda de lana gruesa [1] (+Banco 3) (4)»: con el bolso hacés 1 y, trayendo lo del banco, 4.
--   · «(+Parcial Banco)»: el banco tiene parte de lo que falta, pero no alcanza para hacer una más.
--   · «(+Vendedor) (n)» / «(+Banco +Vendedor) (n)»: todo lo que falta se compra en un vendedor y lo
--     demás está en el bolso o en el banco; con el mouse encima, qué comprar y cuánto cuesta.
-- Con el mouse encima, qué componentes están en el banco (y cuáles faltan, si es parcial).
-- En las ventanas clásicas (TradeSkillFrame y, en Vanilla, CraftFrame de Encantamiento) y en la nueva
-- (ProfessionsFrame), que es la que usa WoW Forever. En Retail no: el juego ya cuenta los bancos solo.
local ADDON, ns = ...
-- En WoW Forever (y Retail 12.0) no existe la global GetItemInfo: solo C_Item.GetItemInfo.
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
ns = ns or {}

local TEXTS = {
  es = {
    bank = "+Banco %d", partial = "+Parcial Banco", title = "Con lo del banco",
    vendor = "+Vendedor", bankVendor = "+Banco +Vendedor", titleVendor = "Comprando en el vendedor",
    buy = "%s: comprar %d (%s)", cost = "Costo: %s", costMore = "Costo: %s + lo que no tiene precio anotado",
    hintVendor = "Comprando esto y trayendo lo del banco hacés %d.", hintVendorOne = "Comprando esto hacés %d.",
    from = "%s: %d del banco (hay %d)", missing = "%s: faltan %d", inBank = "%s: %d en el banco",
    hint = "Traé esto del banco para hacer %d más.", hintPartial = "Lo del banco no alcanza para hacer una más.",
    at = "Banco anotado %s", ago = { now = "recién", min = "hace %d min", h = "hace %d h", d = "hace %d días" },
  },
  en = {
    bank = "+Bank %d", partial = "+Partial Bank", title = "With what's in the bank",
    vendor = "+Vendor", bankVendor = "+Bank +Vendor", titleVendor = "Buying from a vendor",
    buy = "%s: buy %d (%s)", cost = "Cost: %s", costMore = "Cost: %s + items with no known price",
    hintVendor = "Buy this and bring what's in the bank to make %d.", hintVendorOne = "Buy this to make %d.",
    from = "%s: %d from the bank (%d there)", missing = "%s: %d missing", inBank = "%s: %d in the bank",
    hint = "Bring this from the bank to make %d more.", hintPartial = "What's in the bank isn't enough for one more.",
    at = "Bank recorded %s", ago = { now = "just now", min = "%d min ago", h = "%d h ago", d = "%d days ago" },
  },
}
local function T(key) local l = ns.lang and ns.lang() or "es"; return (TEXTS[l] or TEXTS.es)[key] or TEXTS.es[key] end

local function ago(at)
  local m = math.floor((time() - at) / 60)
  local a = T("ago")
  if m < 2 then return a.now elseif m < 60 then return a.min:format(m) elseif m < 1440 then return a.h:format(math.floor(m / 60)) end
  return a.d:format(math.floor(m / 1440))
end

-- ── Cálculo (sin UI, para las pruebas) ───────────────────────────────────────────────────
-- Cuánto de cada ítem hay en el banco anotado.
local function bankTotals()
  local data, out = RebirthTrackBank, {}
  if not data or not data.containers then return nil end
  for _, c in ipairs(data.containers) do
    for s = 1, c.slots or 0 do
      local it = c.items and c.items[s]
      if it and it.id then out[it.id] = (out[it.id] or 0) + (it.n or 1) end
    end
  end
  return out
end

-- Lo que se compra en un vendedor (Vendors.lua): { price } si se vio, { seed = true } si es conocido.
local function vendorOf(r) return r.id and ns.vendorInfo and ns.vendorInfo(r.id) or nil end
local function coins(c) return ns.vendorCoins and ns.vendorCoins(c) or tostring(c) end

-- «(+Vendedor)»: comprando lo que falta (todo de vendedor) y con lo demás en el bolso o el banco.
-- target: cuántas se hacen (o la próxima si todo se compra: el vendedor no tiene tope).
local function vendorResult(reagents, vend, bags, total, withVendor)
  local target = withVendor < math.huge and withVendor or (total + 1)
  local lines, cost, unknown, usesBank = {}, 0, false, false
  for i, r in ipairs(reagents) do
    local have, bank = r.have or 0, r.bank or 0
    local fromBank = math.min(bank, math.max(0, r.need * target - have))
    if fromBank > 0 then usesBank = true; lines[#lines + 1] = T("from"):format(r.name or "?", fromBank, bank) end
    local buy = vend[i] and math.max(0, r.need * target - have - bank) or 0
    if buy > 0 then
      local price = vend[i].price
      if price then cost = cost + buy * price; lines[#lines + 1] = "|cffe0b04a" .. T("buy"):format(r.name or "?", buy, coins(buy * price)) .. "|r"
      else unknown = true; lines[#lines + 1] = "|cffe0b04a" .. T("buy"):format(r.name or "?", buy, ns.vendorText and ns.vendorText(r.id) or "?") .. "|r" end
    end
  end
  return { bags = bags, total = withVendor < math.huge and withVendor or nil, target = target, extra = 0, vendor = true,
    usesBank = usesBank, cost = cost, unknownCost = unknown, lines = lines }
end

-- reagents = { { id, name, need, have, bank } }. Devuelve nil si ni el banco ni el vendedor suman
-- nada; si no, { bags, total, extra, partial, vendor, lines }.
local function calc(reagents)
  if #reagents == 0 then return nil end
  local bags, total, withVendor, anyBank, vend = math.huge, math.huge, math.huge, false, {}
  for i, r in ipairs(reagents) do
    if not r.need or r.need <= 0 then return nil end
    bags = math.min(bags, math.floor((r.have or 0) / r.need))
    total = math.min(total, math.floor(((r.have or 0) + (r.bank or 0)) / r.need))
    if (r.bank or 0) > 0 then anyBank = true end
    vend[i] = vendorOf(r) or false
    if not vend[i] then withVendor = math.min(withVendor, math.floor(((r.have or 0) + (r.bank or 0)) / r.need)) end
  end
  -- Lo de vendedor cuenta como disponible: si con eso se hacen más que con bolso + banco, se marca.
  if withVendor > total then
    return vendorResult(reagents, vend, bags, total, withVendor)
  end
  if not anyBank then return nil end
  local extra = total - bags
  local lines = {}
  if extra > 0 then
    for _, r in ipairs(reagents) do
      local used = math.min(r.bank or 0, math.max(0, r.need * total - (r.have or 0)))
      if used > 0 then lines[#lines + 1] = T("from"):format(r.name or "?", used, r.bank) end
    end
    return { bags = bags, total = total, extra = extra, lines = lines }
  end
  -- Parcial: algún componente del banco sirve para la próxima, pero falta otro.
  local next, useful = bags + 1, false
  for _, r in ipairs(reagents) do
    local have, bank = r.have or 0, r.bank or 0
    if bank > 0 and have < r.need * next then useful = true; lines[#lines + 1] = T("inBank"):format(r.name or "?", bank) end
  end
  if not useful then return nil end
  for _, r in ipairs(reagents) do
    local short = r.need * next - (r.have or 0) - (r.bank or 0)
    if short > 0 then
      local v = ns.vendorText and r.id and ns.vendorText(r.id)
      lines[#lines + 1] = "|cffff6060" .. T("missing"):format(r.name or "?", short) .. "|r" .. (v and (" |cffe0b04a· " .. v .. "|r") or "")
    end
  end
  return { bags = bags, total = total, extra = 0, partial = true, lines = lines }
end

local function label(res)
  if not res then return nil end
  if res.partial then return "|cff9d9d9d(" .. T("partial") .. ")|r" end
  if res.vendor then
    return "|cffe0b04a(" .. T(res.usesBank and "bankVendor" or "vendor") .. ")|r" .. (res.total and (" |cffffffff(" .. res.total .. ")|r") or "")
  end
  return "|cff4fc3f7(" .. T("bank"):format(res.extra) .. ")|r |cffffffff(" .. res.total .. ")|r"
end

-- ── Lo que pide cada receta, según la ventana ────────────────────────────────────────────
local function itemId(link) return link and tonumber(link:match("item:(%d+)")) end

local API = {
  trade = {
    prefix = "TradeSkillSkill", update = "TradeSkillFrame_Update", frame = "TradeSkillFrame",
    isHeader = function(i) local _, kind = GetTradeSkillInfo(i); return not kind or kind == "header" or kind == "subheader" end,
    num = function(i) return GetTradeSkillNumReagents and GetTradeSkillNumReagents(i) or 0 end,
    info = function(i, r) return GetTradeSkillReagentInfo(i, r) end,
    link = function(i, r) return GetTradeSkillReagentItemLink and GetTradeSkillReagentItemLink(i, r) end,
  },
  craft = {
    prefix = "Craft", update = "CraftFrame_Update", frame = "CraftFrame",
    isHeader = function(i) local _, _, kind = GetCraftInfo(i); return not kind or kind == "header" end,
    num = function(i) return GetCraftNumReagents and GetCraftNumReagents(i) or 0 end,
    info = function(i, r) return GetCraftReagentInfo(i, r) end,
    link = function(i, r) return GetCraftReagentItemLink and GetCraftReagentItemLink(i, r) end,
  },
}

local function reagentsOf(api, index, totals)
  local out = {}
  for r = 1, api.num(index) do
    local name, _, need, have = api.info(index, r)
    local id = itemId(api.link(index, r))
    if not id then return {} end -- sin el ítem no se puede cruzar con el banco
    out[#out + 1] = { id = id, name = name, need = need, have = have, bank = totals[id] or 0 }
  end
  return out
end

local function forRecipe(api, index, totals)
  if not totals or api.isHeader(index) then return nil end
  return calc(reagentsOf(api, index, totals))
end

-- ── Etiqueta en cada fila ────────────────────────────────────────────────────────────────
local function tag(btn)
  if btn.rtBank then return btn.rtBank end
  local t = CreateFrame("Button", nil, btn)
  t:SetHeight(14)
  t:SetFrameLevel((btn:GetFrameLevel() or 1) + 2)
  t.text = t:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  t.text:SetPoint("LEFT", t, "LEFT", 0, 0)
  t:SetScript("OnEnter", function(self)
    if not self.res then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local res = self.res
    GameTooltip:AddLine(T(res.vendor and "titleVendor" or "title"), 0.31, 0.76, 0.97)
    for _, l in ipairs(res.lines) do GameTooltip:AddLine(l, 1, 1, 1) end
    if res.vendor then
      if res.cost > 0 then GameTooltip:AddLine(T(res.unknownCost and "costMore" or "cost"):format(coins(res.cost)), 1, 0.82, 0) end
      GameTooltip:AddLine(T(res.usesBank and "hintVendor" or "hintVendorOne"):format(res.target), 0.8, 0.8, 0.8, true)
    else
      GameTooltip:AddLine(res.partial and T("hintPartial") or T("hint"):format(res.extra), 0.8, 0.8, 0.8, true)
    end
    local at = RebirthTrackBank and RebirthTrackBank.at
    if at then GameTooltip:AddLine(T("at"):format(ago(at)), 0.6, 0.6, 0.6) end
    GameTooltip:Show()
  end)
  t:SetScript("OnLeave", function() GameTooltip:Hide() end)
  t:SetScript("OnClick", function() if btn.Click then btn:Click() end end) -- el clic sigue eligiendo la receta
  btn.rtBank = t
  return t
end

local function textWidth(fs)
  if not fs or (fs.IsShown and not fs:IsShown()) then return 0 end
  local w = fs:GetStringWidth() or 0
  local max = fs:GetWidth() or 0
  return (max > 0 and max < w) and max or w
end

local LEFT_PAD, TAG_GAP, TAG_RIGHT = 24, 6, 4 -- sangría del nombre, aire antes de la etiqueta y margen derecho

-- text/count: el nombre y el «[n]» de la fila. modern: la ventana nueva, que ajusta el ancho del
-- nombre en cada fila (no hay que restaurarlo).
local function place(btn, res, text, count, modern)
  local t = tag(btn)
  if not modern then
    local name = btn:GetName() or ""
    text = _G[name .. "Text"] or (btn.GetFontString and btn:GetFontString())
    count = _G[name .. "Count"]
    if text and not text.rtW then text.rtW = text:GetWidth() end
  end
  if not res then
    t.res = nil; t:Hide()
    if not modern and text and text.rtW and text.rtW > 0 then text:SetWidth(text.rtW) end
    return
  end
  t.res = res
  t.text:SetText(label(res))
  local lw = (t.text:GetStringWidth() or 0) + 2
  t:SetWidth(lw)
  -- La etiqueta va contra el borde derecho de la fila: todas quedan alineadas en una columna y no
  -- tapan el nombre. Si el nombre (más el «[n]») no entra antes, se achica (el juego lo corta con «…»).
  local cur = text and (modern and text:GetWidth() or text.rtW)
  if cur and cur > 0 then
    local room = (btn:GetWidth() or 0) - LEFT_PAD - textWidth(count) - lw - TAG_GAP - TAG_RIGHT
    if room < cur then text:SetWidth(math.max(60, room)) elseif not modern then text:SetWidth(text.rtW) end
  end
  t:ClearAllPoints()
  t:SetPoint("RIGHT", btn, "RIGHT", -TAG_RIGHT, 0)
  t:Show()
end

-- Esc › Opciones › AddOns › Rebirth Track › «Mostrar lo del banco en las recetas» (prendido por defecto).
local function enabled()
  local d = ns.db and ns.db()
  return not (d and d.settings and d.settings.bankCraft == false)
end

local function refresh(kind)
  local api = API[kind]
  local frame = _G[api.frame]
  if not frame or (frame.IsShown and not frame:IsShown()) then return end
  -- Sin banco anotado igual se calcula: «(+Vendedor)» sirve con lo del bolso.
  local totals = enabled() and (bankTotals() or {}) or nil
  for i = 1, 60 do
    local btn = _G[api.prefix .. i]
    if not btn then break end
    local index = btn.IsShown and btn:IsShown() and btn.GetID and btn:GetID()
    local ok, res = false, nil
    if index and index > 0 then ok, res = pcall(forRecipe, api, index, totals) end
    pcall(place, btn, ok and res or nil)
  end
end

-- ── Ventana nueva (Forever y clientes con el motor de Retail) ────────────────────────────
-- ProfessionsFrame: la lista es un ScrollBox con filas recicladas; cada fila trae su receta en
-- GetElementData():GetData().recipeInfo, y los componentes salen de C_TradeSkillUI.GetRecipeSchematic.
local schematics = {}
local function basicType() return (Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic) or 1 end
local function bagCount(id)
  if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(id) or 0 end
  return GetItemCount and GetItemCount(id) or 0
end
local function itemName(id)
  local n = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
  return n or (GetItemInfo and GetItemInfo(id)) or ("#" .. id)
end

local function modernReagents(recipeID, totals)
  local sch = schematics[recipeID]
  if sch == nil then
    sch = C_TradeSkillUI and C_TradeSkillUI.GetRecipeSchematic and C_TradeSkillUI.GetRecipeSchematic(recipeID, false) or false
    schematics[recipeID] = sch
  end
  if not sch or not sch.reagentSlotSchematics then return {} end
  local out = {}
  for _, slot in ipairs(sch.reagentSlotSchematics) do
    if (slot.reagentType == nil or slot.reagentType == basicType()) and (slot.required ~= false) then
      -- Un hueco puede aceptar varias calidades del mismo componente: cuentan todas juntas.
      local need, have, bank, first = slot.quantityRequired or 0, 0, 0, nil
      for _, r in ipairs(slot.reagents or {}) do
        if r.itemID then first = first or r.itemID; have = have + bagCount(r.itemID); bank = bank + (totals[r.itemID] or 0) end
      end
      if first and need > 0 then out[#out + 1] = { id = first, name = itemName(first), need = need, have = have, bank = bank } end
    end
  end
  return out
end

local function recipeOfRow(row)
  local ed = row.GetElementData and row:GetElementData()
  local data = ed and ed.GetData and ed:GetData()
  local info = data and data.recipeInfo
  if not info or not info.recipeID or info.learned == false then return nil end
  return info.recipeID
end

local function modernList()
  local pf = _G.ProfessionsFrame
  local list = pf and pf.CraftingPage and pf.CraftingPage.RecipeList
  return pf, list and list.ScrollBox
end

local function refreshModern()
  local pf, box = modernList()
  if not pf or not pf:IsShown() or not box or not box.ForEachFrame then return end
  -- Sin banco anotado igual se calcula: «(+Vendedor)» sirve con lo del bolso.
  local totals = enabled() and (bankTotals() or {}) or nil
  box:ForEachFrame(function(row)
    local id = recipeOfRow(row)
    local ok, res = false, nil
    if id and totals then ok, res = pcall(calc, modernReagents(id, totals)) end
    pcall(place, row, ok and res or nil, row.Label, row.Count, true)
  end)
end

-- ── Ventana nueva más ancha ──────────────────────────────────────────────────────────────
-- Para que entren las 2 columnas de componentes con el checkbox y la cantidad de pedidos
-- (Requests.lua) y las etiquetas de la lista de recetas. En Forever (Blizzard_Professions/Camelot)
-- la ventana mide 750, la lista 304, el formulario de la receta 360 (el juego lo vuelve a poner en
-- cada Refresh), el fondo de la página es un atlas de tamaño fijo y cada hueco de componente mide
-- 160: la grilla separa las columnas por el ancho del hueco + 5.
-- Se ensancha todo junto: ventana y fondo WIDEN (lo que entre en pantalla), lista LIST_WIDEN, el
-- formulario y su marco el resto y, con 2 columnas, cada hueco la mitad de eso (la 2ª columna se
-- corre). Se repasa cada cuarto de segundo y se reaplica lo que el juego vuelva a poner.
local WIDEN, LIST_WIDEN, SCREEN_MARGIN, SLOT_GAP = 160, 40, 8, 5
local PAGE_BG = { ["profession-background-template2"] = true }
local FORM_BG = { ["common-insideframe"] = true }
-- Cuánto se puede ensanchar sin salirse de la pantalla (left = borde izquierdo de la ventana o nil).
local function widenBy(base, left, screen, want)
  want = want or WIDEN
  if not base or base <= 0 or not screen or screen <= 0 then return 0 end
  local room = screen - SCREEN_MARGIN - (left or 0) - base
  return math.max(0, math.floor(math.min(want, room)))
end
-- Reparto: { list, form, slot } a partir de lo que se ensancha la ventana.
local function widenSplit(by)
  local list = math.min(LIST_WIDEN, math.floor(by / 4))
  local form = by - list
  return { list = list, form = form, slot = math.floor(form / 2) }
end

local widened = setmetatable({}, { __mode = "k" }) -- frame → { base = ancho del juego, by = lo que sumamos }
-- Deja `frame` `by` más ancho que lo que le pone el juego (by = 0: le devuelve su ancho).
local function ensureWider(frame, by)
  if not frame or type(frame.GetWidth) ~= "function" or type(frame.SetWidth) ~= "function" then return end
  local w = frame:GetWidth() or 0
  if w <= 0 then return end
  local st = widened[frame]
  local ours = st and math.abs(w - (st.base + st.by)) < 0.5
  if ours and st.by == by then return end
  local base = ours and st.base or w
  if by <= 0 then
    if ours then frame:SetWidth(base) end
    widened[frame] = nil
    return
  end
  frame:SetWidth(base + by)
  widened[frame] = { base = base, by = by }
end

-- Texturas de fondo de tamaño fijo (un atlas con un solo anclaje) de un frame.
local function fixedTextures(frame, names)
  local out = {}
  if not frame or type(frame.GetRegions) ~= "function" then return out end
  for _, r in ipairs({ frame:GetRegions() }) do
    local a = type(r.GetAtlas) == "function" and r:GetAtlas()
    if type(a) == "string" and names[a:lower()] and (type(r.GetNumPoints) ~= "function" or r:GetNumPoints() <= 1) then out[#out + 1] = r end
  end
  return out
end

local function basicSlots(form)
  local basic = (Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic) or 1
  local slots = type(form.reagentSlots) == "table" and form.reagentSlots[basic]
  return type(slots) == "table" and slots or nil
end
local function strideOf(form)
  local ok, recraft = pcall(function() return form.transaction and form.transaction.IsRecraft and form.transaction:IsRecraft() end)
  return (ok and recraft) and 3 or 4
end

-- x de cada hueco en la grilla del juego (de arriba abajo y después a la derecha): la columna por
-- el ancho del hueco + el espacio. firstX = la x del primero.
local function columnX(i, stride, firstX, width, gap)
  return firstX + math.floor((i - 1) / stride) * (width + gap)
end

-- Con más de una columna: huecos más anchos y la 2ª columna corrida. Con una: como los pone el juego.
local function spreadColumns(form, by)
  local slots = basicSlots(form)
  if not slots or #slots == 0 then return end
  local stride = strideOf(form)
  local multi = #slots > stride
  for _, slot in ipairs(slots) do ensureWider(slot, multi and by or 0) end
  if not multi then return end
  local p1, rel1, rp1, x1 = slots[1]:GetPoint(1)
  local width = slots[1]:GetWidth() or 0
  if not p1 or not x1 or width <= 0 then return end
  local gap = form.forCraftingOrders and 35 or SLOT_GAP
  for i, slot in ipairs(slots) do
    local p, rel, rp, x, y = slot:GetPoint(1)
    local want = columnX(i, stride, x1, width, gap)
    if p and x and math.abs(x - want) > 0.5 then
      slot:ClearAllPoints()
      slot:SetPoint(p, rel, rp, want, y)
    end
  end
end

-- Solo en Forever: las medidas son las de Blizzard_Professions/Camelot (otras versiones tienen otra ventana).
local function forever() return WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18) end
local function widenModern()
  if not forever() then return end
  local pf = _G.ProfessionsFrame
  local page = pf and pf.CraftingPage
  if not page or (page.IsShown and not page:IsShown()) then return end
  local list, form = page.RecipeList, page.SchematicForm
  if not list or (list.IsShown and not list:IsShown()) then return end -- minimizada: como la deja el juego
  if InCombatLockdown and InCombatLockdown() then return end
  local w = pf:GetWidth() or 0
  local st = widened[pf]
  local by = (st and math.abs(w - (st.base + st.by)) < 0.5) and st.by
    or widenBy(w, pf.GetLeft and pf:GetLeft() or nil, UIParent and UIParent.GetWidth and UIParent:GetWidth())
  if by <= 0 then return end
  local split = widenSplit(by)
  ensureWider(pf, by)
  for _, t in ipairs(fixedTextures(page, PAGE_BG)) do ensureWider(t, by) end
  ensureWider(list, split.list)
  if form then
    ensureWider(form, split.form)
    for _, t in ipairs(fixedTextures(form, FORM_BG)) do ensureWider(t, split.form) end
    if form.Background and type(form.Background.GetNumPoints) == "function" and form.Background:GetNumPoints() <= 1 then ensureWider(form.Background, split.form) end
    spreadColumns(form, split.slot)
  end
end

-- Las filas se reciclan al bajar por la lista o al buscar: mientras la ventana está abierta se repasa
-- cada cuarto de segundo (son unas 15 filas, no pesa).
local ticker = CreateFrame("Frame")
ticker:Hide()
local acc = 0
ticker:SetScript("OnUpdate", function(_, e)
  acc = acc + (e or 0)
  if acc < 0.25 then return end
  acc = 0
  pcall(widenModern)
  pcall(refreshModern)
end)
local modernHooked = false
local function hookModern()
  local pf = _G.ProfessionsFrame
  if modernHooked or not pf or not pf.HookScript then return end
  modernHooked = true
  pf:HookScript("OnShow", function() schematics = {}; acc = 1; ticker:Show() end)
  pf:HookScript("OnHide", function() ticker:Hide() end)
  -- Al elegir otra receta el juego vuelve a poner sus anchos: se reaplica enseguida, sin esperar al repaso.
  local page = pf.CraftingPage
  if hooksecurefunc then
    if page and type(page.Refresh) == "function" then hooksecurefunc(page, "Refresh", function() pcall(widenModern) end) end
    local form = page and page.SchematicForm
    if form and type(form.Init) == "function" then hooksecurefunc(form, "Init", function() pcall(widenModern) end) end
  end
  if pf:IsShown() then ticker:Show() end
end

-- ── Ganchos ──────────────────────────────────────────────────────────────────────────────
local hooked = {}
local function hook(kind)
  local api = API[kind]
  if hooked[kind] or type(_G[api.update]) ~= "function" then return end
  hooked[kind] = true
  hooksecurefunc(api.update, function() refresh(kind) end)
end
local function hookAll() hook("trade"); hook("craft"); hookModern() end

-- Cuando se vuelve a anotar el banco, se actualizan las ventanas abiertas.
ns.refreshBankCraft = function() refresh("trade"); refresh("craft"); pcall(refreshModern) end

local RETAIL = WOW_PROJECT_ID == (WOW_PROJECT_MAINLINE or 1)
if RETAIL then hookAll = function() end end
local f = CreateFrame("Frame")
pcall(f.RegisterEvent, f, "ADDON_LOADED")
pcall(f.RegisterEvent, f, "PLAYER_LOGIN")
f:SetScript("OnEvent", function() hookAll() end)
hookAll()

-- Lo que pide la receta elegida (para «Solicitar a la Guild», Requests.lua): { id, name, need, have, bank }.
-- kind = "trade" o "craft" con el índice de la fila, o "modern" con el recipeID. Con el banco
-- anotado aunque la opción de mostrarlo esté apagada: para pedir solo lo que de verdad falta.
function ns.recipeReagents(kind, index)
  local totals = bankTotals() or {}
  if kind == "modern" then return modernReagents(index, totals) end
  local api = API[kind]
  if not api or not index or index <= 0 or api.isHeader(index) then return {} end
  return reagentsOf(api, index, totals)
end

-- Para las pruebas.
ns._bankCraft = { calc = calc, label = label, widenBy = widenBy, widenSplit = widenSplit, widenModern = widenModern, columnX = columnX, widened = widened, totals = bankTotals, refresh = refresh, hookAll = hookAll, refreshModern = refreshModern, ticker = ticker }
