-- Rebirth Track · TBC (solo WoW Forever): talentos recomendados, rotación y consumibles de cada spec
-- Son las otras dos vistas de la ventana del BiS (Bis.lua pone el marco, la clase y la spec), como
-- rebirthknights.fun/tbc. Los datos vienen de TbcData.lua (los genera el sitio desde wowtbc, ns.TBC).
-- Todo sale en el idioma elegido en el addon, nunca en el del cliente: los nombres y los textos vienen
-- en los dos idiomas y el tooltip del juego (por ID) se usa solo si el cliente está en ese idioma.
local ADDON, ns = ...
ns = ns or {}

local ICON = "Interface\\Icons\\"
local UNKNOWN = "INV_Misc_QuestionMark"
local PAD = 12
local CELL, STEP, TREE_W = 30, 34, 132 -- los árboles: 4 columnas de 30 px con 4 de aire
local KIND_HEX = { m = "5fd49b", c = "8ab8ff", u = "f2c14e", s = "f0a070" }
local VIEWS = {
  { key = "bis", icon = "INV_Helmet_03" },
  { key = "talentos", icon = "INV_Misc_Book_11" },
  { key = "rotacion", icon = "INV_Misc_PocketWatch_01" },
}

local TEXTS = {
  es = {
    view = { bis = "BiS", talentos = "Talentos", rotacion = "Rotación" },
    hint = { bis = "Qué equipo buscar en cada tier", talentos = "Build de raid y para subir de nivel", rotacion = "Qué usar, en qué orden y consumibles" },
    title = "TBC · WoW Forever", noData = "Faltan los datos de TBC (TbcData.lua).",
    rank = "rango %d de %d", noPoints = "sin puntos en esta build", order = "En qué orden ponerlos", level = "Nivel %s",
    free = "Quedan %d puntos sin asignar: wowtbc pone en un talento más puntos de los que admite.",
    priority = "Orden de prioridad, de arriba hacia abajo", kind = { m = "Mantener", c = "Lanzar", u = "Usar", s = "Situación" },
    changes = "Qué cambia en Forever", news = "Habilidades nuevas", noText = "wowtbc lo nombra, pero el cliente actual de WoW Forever todavía no lo tiene.",
    cons = "Consumibles", best = "Lo mejor", cheap = "Más barato", either = "o",
    ck = { flask = "Frascos y elixires", food = "Comida", potion = "Pociones", weapon = "Para el arma", misc = "Otros" },
    source = "Datos: guías de clase de wowtbc.gg, al %s.",
    tipWeb = "Con el link a la calculadora: copialo (Ctrl+C) y abrilo en el navegador.",
  },
  en = {
    view = { bis = "BiS", talentos = "Talents", rotacion = "Rotation" },
    hint = { bis = "Which gear to look for in each tier", talentos = "Raid and leveling builds", rotacion = "What to use, in what order, and consumables" },
    title = "TBC · WoW Forever", noData = "The TBC data is missing (TbcData.lua).",
    rank = "rank %d of %d", noPoints = "no points in this build", order = "In what order to take them", level = "Level %s",
    free = "%d points left unassigned: wowtbc puts more points in one talent than it allows.",
    priority = "Priority order, top to bottom", kind = { m = "Maintain", c = "Cast", u = "Use", s = "Situational" },
    changes = "What changes in Forever", news = "New abilities", noText = "wowtbc mentions it, but the current WoW Forever client doesn't have it yet.",
    cons = "Consumables", best = "Best", cheap = "Cheaper", either = "or",
    ck = { flask = "Flasks and elixirs", food = "Food", potion = "Potions", weapon = "Weapon", misc = "Other" },
    source = "Data: class guides from wowtbc.gg, as of %s.",
    tipWeb = "With the calculator link: copy it (Ctrl+C) and open it in the browser.",
  },
}
local function lang() return (ns.lang and ns.lang() == "en") and "en" or "es" end
local function T(key) local v = TEXTS[lang()][key]; if v == nil then v = TEXTS.es[key] end return v end
ns.tbcText = T

-- ── Datos ────────────────────────────────────────────────────────────────────────────────
-- La guía de una spec del BiS y la build con la que abre. Shockadin y Supervivencia melé comparten guía
-- con otra spec: arrancan en su build (en los datos va desde 0, como en la web).
local function guideFor(spec)
  local D = ns.TBC
  if not D or not spec then return nil end
  local al = D.alias[spec]
  local g = D.guides[al and al[1] or spec]
  if not g then return nil end
  return g, al and (al[2] + 1) or g.start or 1
end
local function skillOf(cls, en) return ns.TBC.skills[cls .. "|" .. en] end
local function nameOf(x) return x[lang()] or x.en end
local function rankOf(build, i) return tonumber(build.ranks:sub(i, i)) or 0 end
local function textOf(x, rank)
  local t = lang() == "es" and x.des or x.den
  return t[rank] or t[x.m] or x.den[x.m] or ""
end
local function split(cls, build)
  local s = { 0, 0, 0 }
  for i, x in ipairs(ns.TBC.talents[cls]) do s[x.t] = s[x.t] + rankOf(build, i) end
  return s
end
-- «Mantené [Corruption] activo» → el texto con los hechizos en su idioma (dorados, si color) y la lista
-- de los que nombra.
local function resolve(cls, t, color)
  local list = {}
  local s = (nameOf(t)):gsub("%[([^%]]+)%]", function(en)
    local k = skillOf(cls, en)
    if k then list[#list + 1] = k end
    local n = k and nameOf(k) or en
    return color and ("|cff" .. ns.ui.HEX.gold .. n .. "|r") or n
  end)
  return s, list
end
-- El hechizo del ícono de un paso: el primero que nombra el texto en inglés.
local function mainSkill(cls, t) local en = t.en:match("%[([^%]]+)%]"); return en and skillOf(cls, en) or nil end

-- «2026-12-21» → «21/12/2026» en castellano; en inglés queda como viene.
local function dateText(d)
  if lang() == "en" then return d end
  return (d:gsub("^(%d+)-(%d+)-(%d+)$", "%3/%2/%1"))
end

-- ── Tooltips ─────────────────────────────────────────────────────────────────────────────
-- ¿El cliente está en el idioma del addon? Solo entonces sirve el tooltip del juego.
local function clientMatches()
  local l = GetLocale and GetLocale() or ""
  return l:sub(1, 2) == lang()
end
local function addText(name, sub, text, r, g, b)
  GameTooltip:AddLine(name, r or 1, g or 1, b or 1)
  if sub then GameTooltip:AddLine(sub, 0.54, 0.565, 0.616) end
  GameTooltip:AddLine(text, 1, 0.82, 0, true)
end
local function skillsTip(owner, list)
  if not list or #list == 0 then return end
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if #list == 1 and list[1].id and GameTooltip.SetSpellByID and clientMatches() then
    GameTooltip:SetSpellByID(list[1].id)
  else
    local seen = {}
    for _, s in ipairs(list) do
      if not seen[s] then
        if next(seen) then GameTooltip:AddLine(" ") end
        seen[s] = true
        addText(nameOf(s), nil, (lang() == "es" and s.des) or s.den or T("noText"))
      end
    end
  end
  GameTooltip:Show()
end
-- Un talento: el texto del rango que lleva la build (el tooltip del juego muestra siempre el primero, así
-- que solo se usa en los de un rango).
local function talentTip(owner, x, rank)
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if x.m == 1 and x.id and GameTooltip.SetSpellByID and clientMatches() then GameTooltip:SetSpellByID(x.id)
  else addText(nameOf(x), rank > 0 and T("rank"):format(rank, x.m) or T("noPoints"), textOf(x, rank)) end
  GameTooltip:Show()
end
local function itemTip(owner, id)
  local it = ns.TBC.items[id]
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if GameTooltip.SetItemByID and clientMatches() then GameTooltip:SetItemByID(id)
  else
    local q = ns.ui.QUALITY[it.q] or ns.ui.QUALITY[1]
    addText(nameOf(it), nil, (lang() == "es" and it.des) or it.den or "", q[1], q[2], q[3])
  end
  GameTooltip:Show()
end

-- ── Piezas (se reusan entre specs) ───────────────────────────────────────────────────────
local win, body, child, W
local pools = {}
local cur = { spec = nil, build = nil, sel = nil, view = nil }
local function take(kind, make)
  local p = pools[kind]
  if not p then p = { n = 0 }; pools[kind] = p end
  p.n = p.n + 1
  if not p[p.n] then p[p.n] = make() end
  local o = p[p.n]
  o:ClearAllPoints(); o:Show()
  return o
end
local function releaseAll()
  for _, p in pairs(pools) do
    for _, o in ipairs(p) do o:Hide() end
    p.n = 0
  end
end
local function texIcon(parent, layer)
  local t = parent:CreateTexture(nil, layer or "ARTWORK")
  if t.SetTexCoord then t:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
  return t
end
local function setIcon(t, i) t:SetTexture(ICON .. (i or UNKNOWN)) end
local function heightOf(fs, chars)
  local h = fs.GetStringHeight and fs:GetStringHeight()
  if h and h > 0 then return h end
  return math.max(1, math.ceil(#(fs:GetText() or "") / (chars or 60))) * 12
end

local function label(text, y)
  local U = ns.ui
  local fs = take("label", function() return U.font(child, "GameFontNormalSmall", U.C.muted, "LEFT") end)
  fs:SetPoint("TOPLEFT", PAD, y); fs:SetText(text)
  return y - 18
end
local function para(text, y, hex)
  local U = ns.ui
  local fs = take("para", function()
    local f = U.font(child, "GameFontHighlightSmall", U.C.text, "LEFT")
    f:SetWidth(W - PAD * 2 - 8)
    if f.SetWordWrap then f:SetWordWrap(true) end
    return f
  end)
  fs:SetPoint("TOPLEFT", PAD, y)
  fs:SetText(hex and ("|cff" .. hex .. text .. "|r") or text)
  return y - heightOf(fs) - 8, fs
end
-- Fila con ícono y texto; al pasar el mouse, `tip(self)`.
local function line(size, tip)
  local U = ns.ui
  local r = take("line", function()
    local b = CreateFrame("Button", nil, child)
    b.hl = U.fill(b, U.C.hover, 0)
    b.top = U.tex(b, "ARTWORK", U.C.line); b.top:SetHeight(1); b.top:SetPoint("TOPLEFT"); b.top:SetPoint("TOPRIGHT")
    b.n = U.font(b, "GameFontNormal", U.C.gold, "RIGHT")
    b.box = CreateFrame("Button", nil, b)
    b.ic = texIcon(b.box); b.ic:SetPoint("TOPLEFT", 1, -1); b.ic:SetPoint("BOTTOMRIGHT", -1, 1)
    b.edgeT = U.edge(b.box, U.C.line, 1, "OVERLAY")
    b.fs = U.font(b, "GameFontHighlightSmall", U.C.text, "LEFT")
    if b.fs.SetWordWrap then b.fs:SetWordWrap(true) end
    b.tag = U.font(b, "GameFontHighlightSmall", U.C.muted, "RIGHT"); b.tag:SetPoint("RIGHT", -4, 0)
    b:SetScript("OnEnter", function(self) if self.hl.SetVertexColor then self.hl:SetVertexColor(U.C.hover[1], U.C.hover[2], U.C.hover[3], 1) end; if self.tip then self.tip(self) end end)
    b:SetScript("OnLeave", function(self) if self.hl.SetVertexColor then self.hl:SetVertexColor(U.C.hover[1], U.C.hover[2], U.C.hover[3], 0) end; GameTooltip:Hide() end)
    b.box:SetScript("OnEnter", function(self) local f = b.iconTip or b.tip; if f then f(self) end end)
    b.box:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
  end)
  r.tip, r.iconTip, r.itemID = tip, nil, nil
  r.n:SetText(""); r.tag:SetText("")
  r.box:SetSize(size, size); r.box:ClearAllPoints()
  r.edgeT:SetColor(U.C.line[1], U.C.line[2], U.C.line[3], 1)
  r.fs:ClearAllPoints(); r.n:ClearAllPoints()
  return r
end

-- ── Talentos ─────────────────────────────────────────────────────────────────────────────
local function treeFrame()
  local U = ns.ui
  return take("tree", function()
    local f = CreateFrame("Frame", nil, child)
    f:SetWidth(TREE_W)
    f.name = U.font(f, "GameFontHighlightSmall", U.C.text, "LEFT"); f.name:SetPoint("TOPLEFT", 0, 0); f.name:SetWidth(TREE_W - 22)
    if f.name.SetWordWrap then f.name:SetWordWrap(false) end
    f.pts = U.font(f, "GameFontNormalSmall", U.C.gold, "RIGHT"); f.pts:SetPoint("TOPRIGHT", 0, 0)
    f.lines, f.cells = {}, {}
    return f
  end)
end
local function treeLine(f, n)
  if not f.lines[n] then f.lines[n] = ns.ui.tex(f, "BORDER", ns.ui.C.line) end
  local t = f.lines[n]
  t:ClearAllPoints(); t:Show()
  return t
end
local showSel
local function treeCell(f, n)
  local U = ns.ui
  if f.cells[n] then f.cells[n]:Show(); return f.cells[n] end
  local b = CreateFrame("Button", nil, f)
  b:SetSize(CELL, CELL)
  U.fill(b, U.C.input, 1)
  b.ic = texIcon(b); b.ic:SetPoint("TOPLEFT", 1, -1); b.ic:SetPoint("BOTTOMRIGHT", -1, 1)
  b.edgeT = U.edge(b, U.C.line, 1, "OVERLAY")
  b.rank = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall"); b.rank:SetPoint("BOTTOMRIGHT", -2, 2)
  local function see(self) cur.sel = self.index; showSel(); talentTip(self, self.talent, self.points) end
  b:SetScript("OnEnter", see); b:SetScript("OnClick", see)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  f.cells[n] = b
  return b
end

-- El detalle del talento que se mira: queda a la vista aunque se corra el mouse.
showSel = function()
  local d = pools.detail and pools.detail[1]
  local g = guideFor(cur.spec)
  local b = g and g.builds[cur.build]
  if not d or not b then return end
  local x = ns.TBC.talents[g.cls][cur.sel or 1]
  local rank = rankOf(b, cur.sel or 1)
  setIcon(d.ic, x.i)
  d.name:SetText(nameOf(x) .. "  |cff" .. ns.ui.HEX.muted .. (rank > 0 and T("rank"):format(rank, x.m) or T("noPoints")) .. "|r")
  d.text:SetText(textOf(x, rank))
end

local function drawTalents(g, y)
  local U, D = ns.ui, ns.TBC
  local b = g.builds[cur.build]
  local list = D.talents[g.cls]
  local pts = split(g.cls, b)
  local free = 51 - pts[1] - pts[2] - pts[3]
  if free > 0 then y = para(T("free"):format(free), y, U.HEX.amber) end
  local gap = math.floor((W - PAD * 2 - TREE_W * 3) / 2)
  local rows, main = 1, 1
  for i = 2, 3 do if pts[i] > pts[main] then main = i end end
  local first = nil
  for ti = 1, 3 do
    local f = treeFrame()
    f:SetPoint("TOPLEFT", PAD + (ti - 1) * (TREE_W + gap), y)
    f.name:SetText(nameOf(D.trees[g.cls][ti]))
    f.pts:SetText(tostring(pts[ti]))
    f:SetAlpha(pts[ti] > 0 and 1 or 0.7)
    local nc, nl = 0, 0
    for i, x in ipairs(list) do
      if x.t == ti then
        local rank = rankOf(b, i)
        rows = math.max(rows, x.r)
        nc = nc + 1
        local c = treeCell(f, nc)
        c.index, c.talent, c.points = i, x, rank
        c:ClearAllPoints(); c:SetPoint("TOPLEFT", (x.c - 1) * STEP, -18 - (x.r - 1) * STEP)
        setIcon(c.ic, x.i)
        if c.ic.SetDesaturated then c.ic:SetDesaturated(rank == 0) end
        c.ic:SetAlpha(rank > 0 and 1 or 0.45)
        c.rank:SetText(rank > 0 and tostring(rank) or "")
        local col = rank == 0 and U.C.line or (rank == x.m and U.C.gold or U.C.green)
        c.edgeT:SetColor(col[1], col[2], col[3], 1)
        if c.rank.SetTextColor then c.rank:SetTextColor(col[1], col[2], col[3]) end
        -- De entrada, el talento más profundo de la rama principal.
        if ti == main and rank > 0 and (not first or x.r >= list[first].r) then first = i end
        -- La flecha desde el talento que pide: recta, o en ángulo (primero al costado y después abajo).
        local p = x.p and list[x.p]
        if p then
          local lc = rank > 0 and U.C.gold or U.C.btnLine
          local px, py = (p.c - 1) * STEP + CELL / 2, -18 - (p.r - 1) * STEP - CELL / 2
          local cx, cy = (x.c - 1) * STEP + CELL / 2, -18 - (x.r - 1) * STEP - CELL / 2
          if cx ~= px then
            nl = nl + 1
            local t = treeLine(f, nl)
            t:SetSize(math.abs(cx - px), 2); t:SetPoint("TOPLEFT", math.min(px, cx), py + 1)
            if t.SetVertexColor then t:SetVertexColor(lc[1], lc[2], lc[3], 1) end
          end
          if cy ~= py then
            nl = nl + 1
            local t = treeLine(f, nl)
            t:SetSize(2, math.abs(cy - py)); t:SetPoint("TOPLEFT", cx - 1, math.max(py, cy))
            if t.SetVertexColor then t:SetVertexColor(lc[1], lc[2], lc[3], 1) end
          end
        end
      end
    end
    for i = nc + 1, #f.cells do f.cells[i]:Hide() end
    for i = nl + 1, #f.lines do f.lines[i]:Hide() end
    f.used = nc
  end
  for i = 1, 3 do pools.tree[i]:SetHeight(18 + rows * STEP) end
  y = y - 18 - rows * STEP - 6
  if not cur.sel then cur.sel = first or 1 end
  local d = take("detail", function()
    local f = CreateFrame("Frame", nil, child)
    f:SetHeight(116)
    U.fill(f, U.C.sub, 1); U.edge(f, U.C.line, 1)
    f.ic = texIcon(f); f.ic:SetSize(32, 32); f.ic:SetPoint("TOPLEFT", 8, -8)
    f.name = U.font(f, "GameFontHighlight", U.C.text, "LEFT"); f.name:SetPoint("TOPLEFT", 48, -8); f.name:SetWidth(W - PAD * 2 - 58)
    if f.name.SetWordWrap then f.name:SetWordWrap(false) end
    f.text = U.font(f, "GameFontHighlightSmall", U.C.gold, "LEFT"); f.text:SetPoint("TOPLEFT", 48, -26); f.text:SetSize(W - PAD * 2 - 58, 84)
    if f.text.SetJustifyV then f.text:SetJustifyV("TOP") end
    return f
  end)
  d:SetPoint("TOPLEFT", PAD, y); d:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
  showSel()
  y = y - 126
  if #b.path > 0 then
    y = label(T("order"), y)
    for _, p in ipairs(b.path) do
      local x, rank = list[p[1]], p[4]
      local r = line(22, function(self) talentTip(self, x, rank) end)
      r:SetHeight(28); r:SetPoint("TOPLEFT", PAD, y); r:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
      r.n:SetPoint("LEFT", 0, 0); r.n:SetWidth(46)
      r.n:SetText(p[2] == p[3] and tostring(p[2]) or (p[2] .. "-" .. p[3]))
      r.box:SetPoint("LEFT", 56, 0); setIcon(r.ic, x.i)
      r.fs:SetPoint("LEFT", 86, 0); r.fs:SetWidth(W - 160)
      r.fs:SetText(nameOf(x) .. "  |cff" .. U.HEX.muted .. rank .. "/" .. x.m .. "|r")
      y = y - 28
    end
    y = y - 8
  end
  return y
end

-- ── Rotación y consumibles ───────────────────────────────────────────────────────────────
local function drawRotation(g, y)
  local U, D = ns.ui, ns.TBC
  local steps = g.rots[g.builds[cur.build].rot or 1] or {}
  y = label(T("priority"), y)
  for i, s in ipairs(steps) do
    local text, list = resolve(g.cls, s, true)
    local main = mainSkill(g.cls, s)
    local r = line(30, function(self) skillsTip(self, list) end)
    r.iconTip = main and function(self) skillsTip(self, { main }) end or nil
    r.n:SetPoint("LEFT", 0, 0); r.n:SetWidth(18); r.n:SetText(tostring(i))
    r.box:SetPoint("LEFT", 26, 0)
    -- Un paso que no nombra hechizos («usá una mascota…»): el ícono de la spec, sin tooltip.
    if main then setIcon(r.ic, main.i) else setIcon(r.ic, ns.specIcon and ns.specIcon(cur.spec)) end
    r.fs:SetPoint("LEFT", 66, 0); r.fs:SetWidth(W - PAD * 2 - 66 - 76); r.fs:SetText(text)
    r.tag:SetText("|cff" .. (KIND_HEX[s.k] or U.HEX.muted) .. T("kind")[s.k] .. "|r")
    local h = math.max(40, heightOf(r.fs, 48) + 12)
    r:SetHeight(h); r:SetPoint("TOPLEFT", PAD, y); r:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
    y = y - h
  end
  y = label(T("changes"), y - 10)
  local text, named = resolve(g.cls, g.intro, true)
  local top = y
  y = para(text, y)
  -- El párrafo entero dice qué hacen los hechizos que nombra.
  local hot = take("hot", function()
    local f = CreateFrame("Button", nil, child)
    f:SetScript("OnEnter", function(self) skillsTip(self, self.list) end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return f
  end)
  hot.list = named
  hot:SetPoint("TOPLEFT", PAD, top); hot:SetPoint("RIGHT", child, "RIGHT", -PAD, 0); hot:SetHeight(math.max(1, top - y))
  if #g.news > 0 then
    y = label(T("news"), y - 4)
    for _, en in ipairs(g.news) do
      local k = skillOf(g.cls, en)
      local r = line(24, function(self) if k then skillsTip(self, { k }) end end)
      r:SetHeight(30); r:SetPoint("TOPLEFT", PAD, y); r:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
      r.box:SetPoint("LEFT", 0, 0); setIcon(r.ic, k and k.i)
      r.fs:SetPoint("LEFT", 32, 0); r.fs:SetWidth(W - 80); r.fs:SetText(k and nameOf(k) or en)
      y = y - 30
    end
  end
  y = y - 12
  for _, c in ipairs(g.cons) do
    y = label("|cff" .. U.HEX.gold .. T("cons") .. " · " .. T("ck")[c.k] .. "|r", y)
    for _, side in ipairs({ { "best", c.best }, { "cheap", c.alt } }) do
      if #side[2] > 0 then
        if c.k ~= "misc" then y = label(T(side[1]), y) end
        for _, grp in ipairs(side[2]) do
          for n, id in ipairs(grp.ids) do
            local it = D.items[id]
            local q = U.QUALITY[it.q] or U.QUALITY[1]
            local r = line(22, function(self) itemTip(self, id) end)
            r.itemID = id
            r:SetHeight(26); r:SetPoint("TOPLEFT", PAD, y); r:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
            r.edgeT:SetColor(q[1], q[2], q[3], 1)
            r.box:SetPoint("LEFT", n > 1 and 24 or 0, 0); setIcon(r.ic, it.i)
            if n > 1 then r.n:SetPoint("LEFT", 0, 0); r.n:SetWidth(18); r.n:SetText("|cff" .. U.HEX.muted .. T("either") .. "|r") end
            r.fs:SetPoint("LEFT", n > 1 and 54 or 30, 0); r.fs:SetWidth(W - 90)
            local note = n == #grp.ids and grp[lang()]
            r.fs:SetText(("|cff%02x%02x%02x%s|r"):format(math.floor(q[1] * 255 + 0.5), math.floor(q[2] * 255 + 0.5), math.floor(q[3] * 255 + 0.5), nameOf(it)) .. (note and ("  |cff" .. U.HEX.muted .. "(" .. note .. ")|r") or ""))
            y = y - 26
          end
        end
        y = y - 6
      end
    end
    y = y - 4
  end
  return y
end

-- ── Vista ────────────────────────────────────────────────────────────────────────────────
-- Bis.lua la arma una vez (debajo de las specs) y la redibuja con cada cambio de spec, vista o idioma.
function ns.tbcCreate(parent, footer, y, width)
  win, W = parent, width
  body = CreateFrame("ScrollFrame", "RebirthTrackTbcScroll", parent)
  body:SetPoint("TOPLEFT", 1, y); body:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", 0, 0)
  child = CreateFrame("Frame", nil, body); child:SetSize(width - 2, 1)
  body:SetScrollChild(child)
  if body.EnableMouseWheel then body:EnableMouseWheel(true) end
  body:SetScript("OnMouseWheel", function(self, delta)
    local max = (self.GetVerticalScrollRange and self:GetVerticalScrollRange()) or 0
    local now = (self.GetVerticalScroll and self:GetVerticalScroll()) or 0
    self:SetVerticalScroll(math.max(0, math.min(max, now - (delta or 0) * 60)))
  end)
  body:Hide()
  return body
end

function ns.tbcDraw(view, spec)
  local U = ns.ui
  local g, start = guideFor(spec)
  releaseAll()
  if not g then return "" end
  if cur.spec ~= spec then cur.spec, cur.build, cur.sel = spec, start, nil end
  if cur.view ~= view or cur.drawn ~= spec then body:SetVerticalScroll(0) end
  cur.view, cur.drawn = view, spec
  -- La build de subir de nivel no trae rotación: ahí se muestra la de entrada.
  if view == "rotacion" and not g.builds[cur.build].rot then cur.build, cur.sel = start, nil end
  local y = -8
  local shown = {}
  for i, b in ipairs(g.builds) do if view == "talentos" or b.rot then shown[#shown + 1] = i end end
  if #shown > 1 then
    local cols = #shown == 2 and 2 or 1 -- con tres, los nombres no entran uno al lado del otro
    local bw = math.floor((W - PAD * 2 - (cols - 1) * 6) / cols)
    for n, i in ipairs(shown) do
      local b = g.builds[i]
      local btn = take("build", function()
        return U.button(child, "", nil, function(self) cur.build, cur.sel = self.build, nil; ns.refreshBis() end, { h = 24, w = 100 })
      end)
      btn.build, btn.fixed = i, bw
      local p = split(g.cls, b)
      btn:SetLabel((resolve(g.cls, b)) .. "  |cff" .. U.HEX.gold .. p[1] .. "/" .. p[2] .. "/" .. p[3] .. "|r")
      btn:SetKind(i == cur.build and "sel" or nil)
      btn:SetPoint("TOPLEFT", PAD + ((n - 1) % cols) * (bw + 6), y - math.floor((n - 1) / cols) * 28)
    end
    y = y - math.ceil(#shown / cols) * 28 - 6
  end
  y = (view == "talentos" and drawTalents or drawRotation)(g, y)
  y = para(T("source"):format(dateText(ns.TBC.at)), y, U.HEX.muted)
  child:SetHeight(math.max(1, -y))
  return cur.build ~= start and ("&build=" .. (cur.build - 1)) or ""
end

-- Las tres pestañas de arriba, cada una con su ícono.
function ns.tbcTabs(parent, y, width, onPick)
  local U = ns.ui
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetPoint("TOPLEFT", 1, y); bar:SetPoint("TOPRIGHT", -1, y); bar:SetHeight(36)
  U.fill(bar, U.C.sub, 1); U.hline(bar, -35)
  bar.items, bar.byKey = {}, {}
  local w = math.floor((width - 2) / #VIEWS)
  for i, v in ipairs(VIEWS) do
    local b = CreateFrame("Button", nil, bar)
    b:SetSize(w, 36); b:SetPoint("TOPLEFT", (i - 1) * w, 0)
    b.bgT = U.fill(b, U.C.btn, 0)
    b.fs = U.font(b, "GameFontNormal", U.C.muted, "LEFT"); b.fs:SetPoint("CENTER", 12, 0)
    b.ic = texIcon(b); b.ic:SetSize(20, 20); b.ic:SetPoint("RIGHT", b.fs, "LEFT", -7, 0); setIcon(b.ic, v.icon)
    b.line = U.tex(b, "OVERLAY", U.C.gold); b.line:SetHeight(2); b.line:SetPoint("BOTTOMLEFT", 0, 0); b.line:SetPoint("BOTTOMRIGHT", 0, 0)
    b.key = v.key
    b:SetScript("OnClick", function(self) onPick(self.key) end)
    b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(T("hint")[self.key], 1, 1, 1); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    bar.items[i], bar.byKey[v.key] = b, b
  end
  function bar.Update(_, active)
    for _, b in ipairs(bar.items) do
      local on = b.key == active
      local c = on and U.C.gold or U.C.muted
      b.fs:SetText(T("view")[b.key])
      if b.fs.SetTextColor then b.fs:SetTextColor(c[1], c[2], c[3]) end
      if b.bgT.SetVertexColor then b.bgT:SetVertexColor(U.C.btn[1], U.C.btn[2], U.C.btn[3], on and 1 or 0) end
      b.line:SetShown(on)
    end
  end
  return bar
end

-- ── Submenú del botón TBC en la ventana del addon ────────────────────────────────────────
local menu
local function menuTexts()
  for _, r in ipairs(menu.rows) do r.name:SetText(T("view")[r.key]); r.hint:SetText(T("hint")[r.key]) end
end
function ns.tbcMenu(parent, y)
  local U = ns.ui
  if not menu then
    menu = CreateFrame("Frame", nil, parent)
    menu:SetPoint("TOPLEFT", 12, y); menu:SetPoint("TOPRIGHT", -12, y); menu:SetHeight(#VIEWS * 46)
    -- Tapa los mosaicos de abajo mientras está abierto: va por encima y se queda con los clics.
    menu:SetFrameLevel((parent:GetFrameLevel() or 1) + 30); menu:EnableMouse(true)
    U.fill(menu, U.C.strip, 1); U.edge(menu, U.C.gold, 1, "OVERLAY")
    menu.rows = {}
    for i, v in ipairs(VIEWS) do
      local r = U.row(menu, 46, 1)
      r:SetPoint("TOPLEFT", 1, -(i - 1) * 46); r:SetPoint("RIGHT", -1, 0)
      r.ic = texIcon(r); r.ic:SetSize(30, 30); r.ic:SetPoint("LEFT", 10, 0); setIcon(r.ic, v.icon)
      r.name = U.font(r, "GameFontNormal", U.C.gold, "LEFT"); r.name:SetPoint("TOPLEFT", 50, -8)
      r.hint = U.font(r, "GameFontHighlightSmall", U.C.muted, "LEFT"); r.hint:SetPoint("BOTTOMLEFT", 50, 8); r.hint:SetWidth(250)
      if r.hint.SetWordWrap then r.hint:SetWordWrap(false) end
      r.key = v.key
      r:SetScript("OnClick", function(self) menu:Hide(); ns.openTbc(self.key, true) end)
      menu.rows[i] = r
    end
    menu:SetScript("OnHide", function(self) self:Hide() end) -- al cerrar la ventana queda cerrado
    menu:Hide()
  end
  menuTexts()
  menu:SetShown(not menu:IsShown())
  return menu
end

-- Cambió el idioma del addon: lo que esté abierto se redibuja en el nuevo.
function ns.tbcLang()
  if menu and menu:IsShown() then menuTexts() end
  if ns.refreshBis then ns.refreshBis() end
end

-- Para las pruebas.
ns._tbc = { guideFor = guideFor, resolve = resolve, split = split, rankOf = rankOf, textOf = textOf, clientMatches = clientMatches, cur = cur, pools = pools, menu = function() return menu end, body = function() return body end, VIEWS = VIEWS }
