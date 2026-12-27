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
  { key = "botin", icon = "INV_Misc_Bag_10" },
  { key = "profesiones", icon = "Trade_BlackSmithing" },
  { key = "armado", icon = "Spell_Holy_PrayerOfFortitude" },
  { key = "ranking", icon = "Ability_DualWield" },
  { key = "attune", icon = "INV_Misc_Head_Dragon_01" },
}

local TEXTS = {
  es = {
    view = { bis = "BiS", talentos = "Talentos", rotacion = "Rotación", botin = "Botín", profesiones = "Profesiones", armado = "Armado", ranking = "Ranking", attune = "Sintonización" },
    hint = { bis = "Qué equipo buscar en cada tier", talentos = "Build de raid y para subir de nivel", rotacion = "Qué usar, en qué orden y consumibles", botin = "Qué suelta cada jefe de cada raid y mazmorra", profesiones = "Todas las recetas de cada profesión, con materiales y costo", armado = "Qué buffs y debuffs tiene tu grupo o banda", ranking = "Qué specs hacen más daño, según los registros", attune = "Los pasos para entrar a la Guarida de Onyxia" },
    title = "TBC · WoW Forever", noData = "Faltan los datos de TBC (TbcData.lua).",
    rank = "rango %d de %d", noPoints = "sin puntos en esta build", order = "En qué orden ponerlos", level = "Nivel %s",
    free = "Quedan %d puntos sin asignar: wowtbc pone en un talento más puntos de los que admite.",
    priority = "Orden de prioridad, de arriba hacia abajo", kind = { m = "Mantener", c = "Lanzar", u = "Usar", s = "Situación" },
    changes = "Qué cambia en Forever", news = "Habilidades nuevas", noText = "wowtbc lo nombra, pero el cliente actual de WoW Forever todavía no lo tiene.",
    cons = "Consumibles", best = "Lo mejor", cheap = "Más barato", either = "o",
    ck = { flask = "Frascos y elixires", food = "Comida", potion = "Pociones", weapon = "Para el arma", misc = "Otros" },
    source = "Datos: guías de clase de wowtbc.gg, al %s.",
    tipWeb = "Con el link a la calculadora: copialo (Ctrl+C) y abrilo en el navegador.",
    prof = {
      head = "Todas las recetas de la profesión en Forever, según wowtbc. Colores como en el juego: naranja siempre sube, amarillo casi siempre, verde a veces, gris ya no.",
      cat = "Categoría", allCats = "Todas las categorías", yours = "Tu nivel: %d", notYours = "No tenés esta profesión: los colores no se marcan.", onlyUp = "Solo lo que todavía me sube",
      trainer = "Entrenador", learn = "pide %d", auto = "Se aprende con la profesión", buyFrom = "se compra a %s", other = "botín, misión u otra fuente",
      needs = "Hace falta", makes = "fabrica %d", new = "Nuevo", cost = "Costo aprox. %s", costTip = "Lo que cuestan los materiales, según los precios de subasta que junta wowtbc.",
      bis = "BiS de tu spec", nothing = "Ninguna receta de esta categoría sube con tu nivel.",
      noData = "Faltan los datos de profesiones (ProfessionsData.lua).", source = "Datos: wowtbc.gg al %s. Los precios son aproximados.",
    },
    comp = {
      head = "Qué buffs y debuffs tiene tu grupo o banda según el planificador de wowtbc. Tu spec es la elegida arriba; la de los demás se elige tocando su nombre (queda guardada).",
      solo = "No estás en un grupo: se ve solo tu personaje.", group = "Grupo %d", players = "%d jugadores",
      missing = "faltan %d", allOk = "no falta ninguno", buffs = "Buffs", debuffs = "Debuffs",
      none = "Falta", maybe = "puede ser", groupOnly = "solo su grupo", inGroups = "grupo %s",
      pick = "Clic: cambiar la spec de %s (%s).", mine = "Tu spec: la que está elegida arriba.", unknown = "¿spec?",
      maybeTip = "Lo da alguna spec de alguien sin spec elegida.", by = "Lo dan: %s",
      noData = "Faltan los datos del armado (RaidCompData.lua).", source = "Datos: planificador de raid de wowtbc.gg, al %s.",
    },
    att = {
      head = "La cadena de misiones para entrar a la Guarida de Onyxia (wowtbc). Se marca sola con las misiones que este personaje ya completó.",
      alliance = "Alianza", horde = "Horda", progress = "%d de %d pasos", doneAll = "¡Listo! Ya podés entrar a la Guarida de Onyxia.",
      anyOrder = "en cualquier orden", last = "último paso", done = "hecho",
      noData = "Faltan los datos de la sintonización (ExtrasData.lua).", source = "Datos: wowtbc.gg, al %s.",
    },
    dpsRank = {
      head = "DPS del 10 % mejor de los registros de combate (wowtbc). La spec elegida arriba, resaltada.",
      line = "%s DPS · %s %% del primero · popularidad %s %%", mine = "la spec elegida",
      note = "wowtbc no separa Supervivencia de Supervivencia melé ni Reprensión de Shockadin: las dos llevan el mismo número. Los sanadores no entran: mide daño.",
      source = "Datos: ranking de wowtbc.gg, al %s.", noData = "Faltan los datos del ranking (ExtrasData.lua).",
    },
    loot = {
      dungeons = "Mazmorras", size = "%d jugadores", levels = "niveles %d-%d", new = "nuevo", only = "Solo lo que está en la lista BiS de esta spec",
      quests = "Misiones de la mazmorra", bisIn = "BiS en %s", altIn = "n.º %d en %s", ilvl = "nivel de objeto %d", nothing = "Nada de esta instancia está en la lista BiS de esta spec.",
      noData = "Faltan los datos del botín (LootTablesData.lua).",
      source = "Datos: tablas de botín de wowtbc.gg, al %s. Los jefes propios de Forever no tienen nombre en español y quedan en inglés.",
      slot = { head = "Cabeza", neck = "Cuello", shoulder = "Hombros", back = "Espalda", chest = "Pecho", wrist = "Muñecas", hands = "Manos", waist = "Cintura", legs = "Piernas", feet = "Pies",
        finger = "Dedo", trinket = "Abalorio", ["one-hand"] = "Una mano", ["two-hand"] = "Dos manos", ["main hand"] = "Mano derecha", ["off hand"] = "Mano izquierda",
        ["held in off-hand"] = "Sostenido en la mano izquierda", ranged = "A distancia", thrown = "Arrojadiza", relic = "Reliquia", token = "Ficha" },
      type = { cloth = "Tela", leather = "Cuero", mail = "Malla", plate = "Placas", shield = "Escudo", axe = "Hacha", sword = "Espada", mace = "Maza", dagger = "Daga",
        ["fist weapon"] = "Arma de puño", polearm = "Arma de asta", staff = "Bastón", bow = "Arco", crossbow = "Ballesta", gun = "Arma de fuego", wand = "Varita",
        thrown = "Arrojadiza", idol = "Ídolo", libram = "Tratado", totem = "Tótem" },
    },
  },
  en = {
    view = { bis = "BiS", talentos = "Talents", rotacion = "Rotation", botin = "Loot", profesiones = "Professions", armado = "Raid comp", ranking = "Ranking", attune = "Attunement" },
    hint = { bis = "Which gear to look for in each tier", talentos = "Raid and leveling builds", rotacion = "What to use, in what order, and consumables", botin = "What each raid and dungeon boss drops", profesiones = "Every recipe of each profession, with materials and cost", armado = "Which buffs and debuffs your group or raid has", ranking = "Which specs deal the most damage, according to logs", attune = "The steps to enter Onyxia's Lair" },
    title = "TBC · WoW Forever", noData = "The TBC data is missing (TbcData.lua).",
    rank = "rank %d of %d", noPoints = "no points in this build", order = "In what order to take them", level = "Level %s",
    free = "%d points left unassigned: wowtbc puts more points in one talent than it allows.",
    priority = "Priority order, top to bottom", kind = { m = "Maintain", c = "Cast", u = "Use", s = "Situational" },
    changes = "What changes in Forever", news = "New abilities", noText = "wowtbc mentions it, but the current WoW Forever client doesn't have it yet.",
    cons = "Consumables", best = "Best", cheap = "Cheaper", either = "or",
    ck = { flask = "Flasks and elixirs", food = "Food", potion = "Potions", weapon = "Weapon", misc = "Other" },
    source = "Data: class guides from wowtbc.gg, as of %s.",
    tipWeb = "With the calculator link: copy it (Ctrl+C) and open it in the browser.",
    prof = {
      head = "Every recipe of the profession in Forever, according to wowtbc. Colors as in the game: orange always gives skill, yellow almost always, green sometimes, grey no more.",
      cat = "Category", allCats = "All categories", yours = "Your skill: %d", notYours = "You don't have this profession: colors are not marked.", onlyUp = "Only what still gives me skill",
      trainer = "Trainer", learn = "requires %d", auto = "Learned with the profession", buyFrom = "sold by %s", other = "drop, quest or other source",
      needs = "Requires", makes = "makes %d", new = "New", cost = "Approx. cost %s", costTip = "What the materials cost, from the auction prices gathered by wowtbc.",
      bis = "BiS for your spec", nothing = "No recipe in this category gives skill at your level.",
      noData = "The professions data is missing (ProfessionsData.lua).", source = "Data: wowtbc.gg, as of %s. Prices are approximate.",
    },
    comp = {
      head = "Which buffs and debuffs your group or raid has, according to wowtbc's planner. Your spec is the one selected above; pick everyone else's by clicking their name (it is saved).",
      solo = "You are not in a group: only your character is shown.", group = "Group %d", players = "%d players",
      missing = "%d missing", allOk = "nothing missing", buffs = "Buffs", debuffs = "Debuffs",
      none = "Missing", maybe = "maybe", groupOnly = "their group only", inGroups = "group %s",
      pick = "Click: change %s's spec (%s).", mine = "Your spec: the one selected above.", unknown = "spec?",
      maybeTip = "Some spec of someone without a chosen spec provides it.", by = "Provided by: %s",
      noData = "Raid comp data is missing (RaidCompData.lua).", source = "Data: wowtbc.gg raid planner, as of %s.",
    },
    att = {
      head = "The quest chain to enter Onyxia's Lair (wowtbc). It checks itself off with the quests this character already completed.",
      alliance = "Alliance", horde = "Horde", progress = "%d of %d steps", doneAll = "Done! You can now enter Onyxia's Lair.",
      anyOrder = "in any order", last = "last step", done = "done",
      noData = "The attunement data is missing (ExtrasData.lua).", source = "Data: wowtbc.gg, as of %s.",
    },
    dpsRank = {
      head = "DPS of the top 10% of combat logs (wowtbc). The spec picked above, highlighted.",
      line = "%s DPS · %s%% of the top · popularity %s%%", mine = "selected spec",
      note = "wowtbc doesn't separate Survival from Melee Survival or Retribution from Shockadin: both get the same number. Healers are not included: it measures damage.",
      source = "Data: wowtbc.gg ranking, as of %s.", noData = "The ranking data is missing (ExtrasData.lua).",
    },
    loot = {
      dungeons = "Dungeons", size = "%d players", levels = "levels %d-%d", new = "new", only = "Only what is on this spec's BiS list",
      quests = "Dungeon quests", bisIn = "BiS in %s", altIn = "#%d in %s", ilvl = "item level %d", nothing = "Nothing from this instance is on this spec's BiS list.",
      noData = "The loot data is missing (LootTablesData.lua).",
      source = "Data: loot tables from wowtbc.gg, as of %s.",
      slot = { head = "Head", neck = "Neck", shoulder = "Shoulder", back = "Back", chest = "Chest", wrist = "Wrist", hands = "Hands", waist = "Waist", legs = "Legs", feet = "Feet",
        finger = "Finger", trinket = "Trinket", ["one-hand"] = "One-hand", ["two-hand"] = "Two-hand", ["main hand"] = "Main hand", ["off hand"] = "Off hand",
        ["held in off-hand"] = "Held in off-hand", ranged = "Ranged", thrown = "Thrown", relic = "Relic", token = "Token" },
      type = { cloth = "Cloth", leather = "Leather", mail = "Mail", plate = "Plate", shield = "Shield", axe = "Axe", sword = "Sword", mace = "Mace", dagger = "Dagger",
        ["fist weapon"] = "Fist weapon", polearm = "Polearm", staff = "Staff", bow = "Bow", crossbow = "Crossbow", gun = "Gun", wand = "Wand",
        thrown = "Thrown", idol = "Idol", libram = "Libram", totem = "Totem" },
    },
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
    -- Mayús+clic: lo que muestra la fila al chat (r.share = { tipo, id, nombre }; con ítem, el ítem).
    local function share(row)
      local sh = row.share or (row.itemID and { "item", row.itemID })
      if sh then U.share(sh[1], sh[2], sh[3], sh[4]) end
    end
    b:SetScript("OnClick", share); b.box:SetScript("OnClick", function() share(b) end)
    return b
  end)
  r.tip, r.iconTip, r.itemID, r.share = tip, nil, nil, nil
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
  b:SetScript("OnEnter", see)
  b:SetScript("OnClick", function(self) if not (self.talent and U.share("spell", self.talent.id)) then see(self) end end)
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
      r.share = x.id and { "spell", x.id } or nil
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
    r.share = main and main.id and { "spell", main.id } or nil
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
      r.share = k and k.id and { "spell", k.id } or nil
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

-- ── Botín ────────────────────────────────────────────────────────────────────────────────
-- Qué suelta cada jefe (y dan las misiones) de una raid o mazmorra, con el puesto de cada ítem en la lista BiS
-- de la spec elegida arriba. Los datos vienen de LootTablesData.lua (ns.LOOT_TABLES, desde wowtbc).
local PHASE_NAME = { t1 = "T1", pre = "pre-raid", real = "pre-raid" }
local PHASE_ORDER = { t1 = 1, pre = 2, real = 3 }
local function lootRank(id, spec)
  local best
  for _, x in ipairs(ns.LOOT_TABLES.bis[id] or {}) do
    if x[1] == spec and (not best or x[3] < best[2] or (x[3] == best[2] and PHASE_ORDER[x[2]] < PHASE_ORDER[best[1]])) then best = { x[2], x[3] } end
  end
  return best
end
local function lootDesc(it)
  local L = T("loot")
  local sl = it[6] and (L.slot[it[6]] or it[6])
  local ty = it[7] and (L.type[it[7]] or it[7])
  local out = sl or ""
  if ty and ty ~= sl then out = out ~= "" and (out .. " · " .. ty) or ty end
  if it[5] then out = (out ~= "" and (out .. " · ") or "") .. L.ilvl:format(it[5]) end
  return out
end
local function instMeta(x)
  local L = T("loot")
  if x.size then return L.size:format(x.size) end
  if x.lmin then return L.levels:format(x.lmin, x.lmax) end
  return ""
end
local function instName(x) return x[lang()] or x.en end
local function lootItemTip(owner, id)
  local it = ns.LOOT_TABLES.items[id]
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if GameTooltip.SetItemByID and clientMatches() then GameTooltip:SetItemByID(id)
  else
    local q = ns.ui.QUALITY[it[4]] or ns.ui.QUALITY[1]
    GameTooltip:AddLine(lang() == "es" and it[2] or it[1], q[1], q[2], q[3])
    GameTooltip:AddLine(lootDesc(it), 0.54, 0.565, 0.616)
  end
  GameTooltip:Show()
end
local function instByKey(key)
  for _, x in ipairs(ns.LOOT_TABLES.instances) do if x.key == key then return x end end
end

local function drawLoot(spec, y)
  local U, D, L = ns.ui, ns.LOOT_TABLES, T("loot")
  if not D then return (para(L.noData, y, U.HEX.red)) end
  local inst = instByKey(cur.inst or "") or instByKey("hyjal-summit") or D.instances[1]
  cur.inst = inst.key
  -- Raids: un botón cada una; mazmorras: un botón que despliega la lista.
  local raids, dungeons = {}, {}
  for _, x in ipairs(D.instances) do if x.kind == "raid" then raids[#raids + 1] = x else dungeons[#dungeons + 1] = x end end
  local bw = math.floor((W - PAD * 2 - (#raids - 1) * 6) / #raids)
  for i, x in ipairs(raids) do
    local b = take("lootInst", function() return U.button(child, "", nil, function(self) cur.inst, cur.dopen = self.key, false; ns.refreshBis() end, { h = 24, w = 100 }) end)
    b.key, b.fixed = x.key, bw
    b:SetLabel(instName(x) .. "  |cff" .. U.HEX.muted .. instMeta(x) .. "|r")
    b:SetKind(x.key == inst.key and "sel" or nil)
    b:SetPoint("TOPLEFT", PAD + (i - 1) * (bw + 6), y)
  end
  y = y - 30
  local dsel = inst.kind == "dungeon"
  local db = take("lootDrop", function() return U.button(child, "", nil, function() cur.dopen = not cur.dopen; ns.refreshBis() end, { h = 24, w = 100 }) end)
  db.fixed = W - PAD * 2
  db:SetLabel(L.dungeons .. (dsel and (": " .. instName(inst) .. "  |cff" .. U.HEX.muted .. instMeta(inst) .. "|r") or "") .. "  " .. (cur.dopen and U.ICON.up or U.ICON.down))
  db:SetKind(dsel and "sel" or nil)
  db:SetPoint("TOPLEFT", PAD, y)
  y = y - 30
  if cur.dopen then
    local cw = math.floor((W - PAD * 2 - 6) / 2)
    for i, x in ipairs(dungeons) do
      local b = take("lootInst", function() return U.button(child, "", nil, function(self) cur.inst, cur.dopen = self.key, false; ns.refreshBis() end, { h = 22, w = 100 }) end)
      b.key, b.fixed = x.key, cw
      b:SetLabel(instName(x) .. "  |cff" .. U.HEX.muted .. instMeta(x) .. "|r")
      b:SetKind(x.key == inst.key and "sel" or nil)
      b:SetPoint("TOPLEFT", PAD + ((i - 1) % 2) * (cw + 6), y - math.floor((i - 1) / 2) * 26)
    end
    y = y - math.ceil(#dungeons / 2) * 26 - 4
  end
  local ck = take("lootOnly", function() return U.check(child, "", function(v) cur.only = v; ns.refreshBis() end) end)
  if ck.fs then ck.fs:SetText(L.only) else ck.fs = U.font(ck, "GameFontHighlightSmall", U.C.text, "LEFT"); ck.fs:SetPoint("LEFT", ck, "LEFT", 20, 0); ck.fs:SetText(L.only) end
  ck:SetWidth(W - PAD * 2); ck:SetChecked(cur.only); ck:SetPoint("TOPLEFT", PAD, y - 4)
  y = y - 26
  y = label("|cff" .. U.HEX.gold .. instName(inst) .. "|r  " .. instMeta(inst) .. (inst.new and ("  |cff" .. U.HEX.green .. L.new .. "|r") or ""), y)
  local shownAny = false
  local function group(g, sub)
    local list = {}
    for _, id in ipairs(g.items) do
      local it = D.items[id]
      local r = it and lootRank(id, spec)
      if it and (not cur.only or r) then list[#list + 1] = { id = id, it = it, r = r } end
    end
    if #list == 0 then return end
    shownAny = true
    y = label("|cff" .. U.HEX.text .. (g[lang()] or g.en) .. "|r" .. (sub and ("  |cff" .. U.HEX.muted .. sub .. "|r") or ""), y - 4)
    for _, e in ipairs(list) do
      local q = U.QUALITY[e.it[4]] or U.QUALITY[1]
      local r = line(26, function(self) lootItemTip(self, e.id) end)
      r.itemID = e.id
      r:SetHeight(32); r:SetPoint("TOPLEFT", PAD, y); r:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
      r.edgeT:SetColor(q[1], q[2], q[3], 1)
      r.box:SetPoint("LEFT", 0, 0); setIcon(r.ic, e.it[3])
      r.fs:SetPoint("LEFT", 34, 0); r.fs:SetWidth(W - PAD * 2 - 34 - 110)
      r.fs:SetText(("|cff%02x%02x%02x%s|r\n|cff%s%s|r"):format(math.floor(q[1] * 255 + 0.5), math.floor(q[2] * 255 + 0.5), math.floor(q[3] * 255 + 0.5),
        lang() == "es" and e.it[2] or e.it[1], U.HEX.muted, lootDesc(e.it)))
      if e.r then
        r.tag:SetText("|cff" .. (e.r[2] == 0 and U.HEX.green or U.HEX.muted) .. (e.r[2] == 0 and L.bisIn:format(PHASE_NAME[e.r[1]]) or L.altIn:format(e.r[2] + 1, PHASE_NAME[e.r[1]])) .. "|r")
      end
      y = y - 32
    end
  end
  for _, g in ipairs(inst.bosses) do group(g) end
  if #inst.quests > 0 then
    local before = y
    local any = false
    for _, g in ipairs(inst.quests) do
      for _, id in ipairs(g.items) do if D.items[id] and (not cur.only or lootRank(id, spec)) then any = true end end
    end
    if any then y = label("|cff" .. U.HEX.gold .. L.quests .. "|r", before - 8) end
    for _, g in ipairs(inst.quests) do group(g, g.lvl and T("level"):format(g.lvl) or nil) end
  end
  if not shownAny then y = para(L.nothing, y - 4, U.HEX.muted) end
  y = para(L.source:format(dateText(D.at)), y - 8, U.HEX.muted)
  cur.shownInst = (inst.kind == "raid" and "raids/" or "dungeons/") .. inst.key .. "/"
  return y, "&i=" .. inst.key
end

-- ── Ranking de DPS ───────────────────────────────────────────────────────────────────────
local function num(n, d)
  local s = ("%." .. (d or 1) .. "f"):format(n)
  if lang() == "es" then s = s:gsub("%.", ",") end
  return s
end
local function drawRanking(spec, y)
  local U, D, R = ns.ui, ns.FOREVER_EXTRAS, T("dpsRank")
  if not D then return (para(R.noData, y, U.HEX.red)) end
  y = para(R.head, y, U.HEX.muted)
  for i, r in ipairs(D.rankings) do
    local name, cls = r[1], nil
    if ns.bisSpecLabel then name, cls = ns.bisSpecLabel(r[1]) end
    local cc = cls and U.classColor(cls:upper()) or U.C.text
    local mine = r[1] == spec
    local row = line(26, nil)
    row:SetHeight(42); row:SetPoint("TOPLEFT", PAD, y); row:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
    row.n:SetPoint("LEFT", 0, 0); row.n:SetWidth(22); row.n:SetText(tostring(i))
    row.box:SetPoint("LEFT", 28, 0); setIcon(row.ic, ns.specIcon and ns.specIcon(r[1]))
    if mine then row.edgeT:SetColor(U.C.gold[1], U.C.gold[2], U.C.gold[3], 1) end
    row.fs:SetPoint("TOPLEFT", 62, -4); row.fs:SetWidth(W - PAD * 2 - 62)
    row.fs:SetText(("|cff%02x%02x%02x%s|r%s"):format(math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5), name, mine and ("  |cff" .. U.HEX.gold .. "(" .. R.mine .. ")|r") or "")
      .. "\n|cff" .. U.HEX.muted .. R.line:format(num(r[2]), num(r[3]), num(r[4])) .. "|r")
    local bar = take("rankBar", function() return U.bar(child, 100, 4) end)
    local bw = W - PAD * 2 - 62 - 8
    bar:SetWidth(bw); bar:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 62, 6)
    bar:SetValue(r[3] / 100, mine and U.C.gold or cc)
    y = y - 46
  end
  y = para(R.note, y - 6, U.HEX.muted)
  return (para(R.source:format(dateText(D.at)), y, U.HEX.muted))
end

-- ── Sintonización de Onyxia ──────────────────────────────────────────────────────────────
-- Un paso está hecho si este personaje completó su misión o cualquier paso que lo pide (directo o no):
-- los que solo dicen «hablá con…» no tienen misión propia y se dan por hechos cuando avanzaste.
local SEG_HEX = { npc = "8ab8ff", quest = "f2c14e", item = "ffffff", zone = "f0a070" }
local function questDone(id)
  if not id then return false end
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then return C_QuestLog.IsQuestFlaggedCompleted(id) and true or false end
  return IsQuestFlaggedCompleted and IsQuestFlaggedCompleted(id) and true or false
end
local function attuneState(a)
  local done = {}
  for _, s in ipairs(a.steps) do if questDone(s.quest) then done[s.n] = true end end
  local changed = true
  while changed do
    changed = false
    for _, s in ipairs(a.steps) do
      if done[s.n] then for _, r in ipairs(s.req) do if not done[r] then done[r], changed = true, true end end end
    end
  end
  return done
end
local function attuneText(s)
  local out = {}
  for _, g in ipairs((lang() == "es" and s.es) or s.en) do
    out[#out + 1] = g[2] and ("|cff" .. SEG_HEX[g[2]] .. g[1] .. "|r") or g[1]
  end
  return table.concat(out)
end
local function attuneFor(faction)
  for _, a in ipairs(ns.FOREVER_EXTRAS.attunes) do if a.faction == faction then return a end end
end
local function drawAttune(spec, y)
  local U, D, A = ns.ui, ns.FOREVER_EXTRAS, T("att")
  if not (D and D.attunes) then return (para(A.noData, y, U.HEX.red)) end
  if not cur.faction then
    local f = UnitFactionGroup and UnitFactionGroup("player")
    cur.faction = f == "Horde" and "horde" or "alliance"
  end
  local bw = math.floor((W - PAD * 2 - 6) / 2)
  for i, f in ipairs({ "alliance", "horde" }) do
    local b = take("attFac", function() return U.button(child, "", nil, function(self) cur.faction = self.key; ns.refreshBis() end, { h = 24, w = 100 }) end)
    b.key, b.fixed = f, bw
    b:SetLabel(A[f]); b:SetKind(f == cur.faction and "sel" or nil)
    b:SetPoint("TOPLEFT", PAD + (i - 1) * (bw + 6), y)
  end
  y = para(A.head, y - 32, U.HEX.muted)
  local a = attuneFor(cur.faction)
  local done, n = attuneState(a), 0
  local same = {}
  for _, s in ipairs(a.steps) do local k = table.concat(s.req, ","); same[k] = (same[k] or 0) + 1 end
  for _, s in ipairs(a.steps) do if done[s.n] then n = n + 1 end end
  y = label("|cff" .. U.HEX.gold .. A.progress:format(n, #a.steps) .. "|r", y)
  local bar = take("rankBar", function() return U.bar(child, 100, 4) end)
  bar:SetWidth(W - PAD * 2); bar:SetPoint("TOPLEFT", PAD, y + 2); bar:SetValue(n / #a.steps, U.C.gold)
  y = y - 8
  if n == #a.steps then y = para(A.doneAll, y, U.HEX.green) end
  for _, s in ipairs(a.steps) do
    local ok = done[s.n]
    local r = line(18, nil)
    r.step = s.n
    local qn
    for _, g in ipairs((lang() == "es" and s.es) or s.en) do if g[2] == "quest" and g[3] == s.quest then qn = g[1] end end
    r.share = s.quest and { "quest", s.quest, qn } or nil
    r.n:SetPoint("TOPLEFT", 0, -6); r.n:SetWidth(22); r.n:SetText(tostring(s.n))
    r.box:SetPoint("TOPLEFT", 28, -4)
    r.ic:SetTexture(ok and "Interface\\RaidFrame\\ReadyCheck-Ready" or "Interface\\RaidFrame\\ReadyCheck-Waiting")
    r.fs:SetPoint("TOPLEFT", 54, -6); r.fs:SetWidth(W - PAD * 2 - 54 - 8)
    local tags = {}
    if same[table.concat(s.req, ",")] > 1 then tags[#tags + 1] = A.anyOrder end
    if s.last then tags[#tags + 1] = A.last end
    if ok then tags[#tags + 1] = U.ICON.check .. " " .. A.done end
    local txt = attuneText(s)
    if ok then txt = "|cff" .. U.HEX.muted .. txt:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. "|r" end
    r.fs:SetText(txt .. (#tags > 0 and ("\n|cff" .. (ok and U.HEX.green or U.HEX.muted) .. table.concat(tags, " · ") .. "|r") or ""))
    local h = heightOf(r.fs, 90) + 12
    r:SetHeight(h); r:SetPoint("TOPLEFT", PAD, y); r:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
    y = y - h - 2
  end
  y = para(A.source:format(dateText(D.at)), y - 8, U.HEX.muted)
  return y, cur.faction == "horde" and "&faccion=horda" or ""
end

-- ── Profesiones ──────────────────────────────────────────────────────────────────────────
-- Las recetas de cada profesión de Forever (ProfessionsData.lua, de wowtbc), por categoría. Con el nivel del
-- personaje en esa profesión, cada receta lleva su color como en el juego y se pueden ver solo las que suben.
-- Receta: {id, en, es, ícono, {naranja, amarillo, verde, gris}, ítem, cuántos, {id, cant, …}, {herramientas},
-- lugar, receta?, nuevo?, {{ítem de la receta, nivel, {vendedores}}}, descripción}.
local SKILL_HEX = { orange = "ff8040", yellow = "ffff00", green = "40bf40", grey = "808080", none = "ff7a7e" }
local function skillColor(sk, lvl)
  if lvl < sk[1] then return "none" end
  if lvl < sk[2] then return "orange" end
  if lvl < sk[3] then return "yellow" end
  if lvl < sk[4] then return "green" end
  return "grey"
end
local function pick(pair) return pair and (lang() == "es" and pair[2] or pair[1]) or nil end
local function profItem(id) return ns.PROFESSIONS.items[id] end
-- Monedas con sus íconos (no dependen del idioma).
local COIN = { "|TInterface\\MoneyFrame\\UI-GoldIcon:0|t", "|TInterface\\MoneyFrame\\UI-SilverIcon:0|t", "|TInterface\\MoneyFrame\\UI-CopperIcon:0|t" }
local function money(c)
  local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  local out = {}
  if g > 0 then out[#out + 1] = g .. COIN[1] end
  if s > 0 then out[#out + 1] = s .. COIN[2] end
  if k > 0 or #out == 0 then out[#out + 1] = k .. COIN[3] end
  return table.concat(out, " ")
end
-- Lo que cuestan los materiales; nil si a alguno le falta el precio o la cantidad (wowtbc no la dice).
local function recipeCost(r)
  local sum, rg = 0, r[8]
  for i = 1, #rg, 2 do
    local it, n = profItem(rg[i]), rg[i + 1]
    if not it or not it[5] or n < 1 then return nil end
    sum = sum + it[5] * n
  end
  return sum
end
-- El nivel del personaje en cada profesión, por su línea de habilidad (Milestones.lua).
local function myRank(p) local m = ns.myProfessionRanks and ns.myProfessionRanks() or {}; return m[p.id] end
local function profByKey(key)
  for _, p in ipairs(ns.PROFESSIONS.profs) do if p.key == key then return p end end
end
local function recipeTip(owner, r)
  local U, L = ns.ui, T("prof")
  local it = r[6] and profItem(r[6])
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if it and GameTooltip.SetItemByID and clientMatches() then GameTooltip:SetItemByID(r[6]); GameTooltip:Show(); return end
  local q = U.QUALITY[it and it[4] or 1] or U.QUALITY[1]
  GameTooltip:AddLine(lang() == "es" and (r[3] or r[2]) or r[2], q[1], q[2], q[3])
  if r[14] then GameTooltip:AddLine(pick(r[14]) or r[14][1], 1, 0.82, 0, true) end
  local rg = r[8]
  for i = 1, #rg, 2 do
    local g = profItem(rg[i])
    if g then GameTooltip:AddLine(((rg[i + 1] > 0) and rg[i + 1] or "?") .. "x " .. (lang() == "es" and g[2] or g[1]), 0.9, 0.9, 0.9) end
  end
  local cost = recipeCost(r)
  if cost then GameTooltip:AddLine(L.costTip, 0.54, 0.565, 0.616, true) end
  GameTooltip:Show()
end

local function drawProf(spec, y)
  local U, D, L = ns.ui, ns.PROFESSIONS, T("prof")
  if not D then return (para(L.noData, y, U.HEX.red)) end
  local p = profByKey(cur.prof or "") or D.profs[1]
  -- cur.cat 0 = todas las categorías (lo que abre por defecto); 1… = una sola.
  if cur.prof ~= p.key then cur.prof, cur.cat, cur.copen = p.key, 0, false end
  if (cur.cat or 0) ~= 0 and not p.cats[cur.cat] then cur.cat = 0 end
  cur.cat = cur.cat or 0
  local total = 0
  for _, c in ipairs(p.cats) do total = total + #c.recipes end
  -- Las 8 profesiones, de a 4 por fila.
  local bw = math.floor((W - PAD * 2 - 3 * 6) / 4)
  for i, x in ipairs(D.profs) do
    local b = take("profBtn", function() return U.button(child, "", nil, function(self)
      if cur.prof ~= self.key then cur.prof, cur.cat, cur.copen = self.key, 0, false end -- otra profesión: todas sus categorías
      ns.refreshBis()
    end, { h = 24, w = 100 }) end)
    b.key, b.fixed = x.key, bw
    b:SetLabel("|T" .. ICON .. (x.icon or UNKNOWN) .. ":0|t " .. (lang() == "es" and x.es or x.en))
    b:SetKind(x.key == p.key and "sel" or nil)
    b:SetPoint("TOPLEFT", PAD + ((i - 1) % 4) * (bw + 6), y - math.floor((i - 1) / 4) * 28)
  end
  y = y - math.ceil(#D.profs / 4) * 28 - 4
  y = para(L.head, y, U.HEX.muted)
  -- La categoría: un botón que despliega la lista.
  local db = take("profCatBtn", function() return U.button(child, "", nil, function() cur.copen = not cur.copen; ns.refreshBis() end, { h = 24, w = 100 }) end)
  db.fixed = W - PAD * 2
  local cat = p.cats[cur.cat]
  db:SetLabel(L.cat .. ": " .. (cat and (cat[lang()] or cat.en) or L.allCats) .. "  |cff" .. U.HEX.muted .. (cat and #cat.recipes or total) .. "|r  " .. (cur.copen and U.ICON.up or U.ICON.down))
  db:SetKind("sel")
  db:SetPoint("TOPLEFT", PAD, y)
  y = y - 30
  if cur.copen then
    local cw = math.floor((W - PAD * 2 - 6) / 2)
    -- Primero «Todas las categorías» y después cada una.
    for i = 0, #p.cats do
      local c = p.cats[i]
      local b = take("profCat", function() return U.button(child, "", nil, function(self) cur.cat, cur.copen = self.idx, false; ns.refreshBis() end, { h = 22, w = 100 }) end)
      b.idx, b.fixed = i, cw
      b:SetLabel((c and (c[lang()] or c.en) or L.allCats) .. "  |cff" .. U.HEX.muted .. (c and #c.recipes or total) .. "|r")
      b:SetKind(i == cur.cat and "sel" or nil)
      b:SetPoint("TOPLEFT", PAD + (i % 2) * (cw + 6), y - math.floor(i / 2) * 26)
    end
    y = y - math.ceil((#p.cats + 1) / 2) * 26 - 4
  end
  -- El nivel del personaje y, si lo tiene, el filtro de lo que todavía sube.
  local lvl = myRank(p)
  if lvl then
    y = label("|cff" .. U.HEX.gold .. L.yours:format(lvl) .. "|r", y)
    local ck = take("profUp", function() return U.check(child, "", function(v) cur.up = v; ns.refreshBis() end) end)
    if ck.fs then ck.fs:SetText(L.onlyUp) else ck.fs = U.font(ck, "GameFontHighlightSmall", U.C.text, "LEFT"); ck.fs:SetPoint("LEFT", ck, "LEFT", 20, 0); ck.fs:SetText(L.onlyUp) end
    ck:SetWidth(W - PAD * 2); ck:SetChecked(cur.up); ck:SetPoint("TOPLEFT", PAD, y)
    y = y - 22
  else
    y = label(L.notYours, y)
  end
  local any = false
  local shown = cat and { cat } or p.cats
  for _, c in ipairs(shown) do
  local titled = false
  for _, r in ipairs(c.recipes) do
    local color = lvl and skillColor(r[5], lvl)
    if not (lvl and cur.up and color ~= "orange" and color ~= "yellow" and color ~= "green") then
      any = true
      -- Con todas las categorías, el nombre de cada una arriba de sus recetas.
      if not cat and not titled then titled = true; y = label("|cff" .. U.HEX.gold .. (c[lang()] or c.en) .. "|r", y - 4) end
      local it = r[6] and profItem(r[6])
      local q = U.QUALITY[it and it[4] or 1] or U.QUALITY[1]
      local row = line(30, function(self) recipeTip(self, r) end)
      row.recipe, row.itemID = r[1], r[6]
      row.share = r[6] and { "item", r[6] } or { "spell", r[1] }
      row:SetPoint("TOPLEFT", PAD, y); row:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
      if color then local c = SKILL_HEX[color]; row.edgeT:SetColor(tonumber(c:sub(1, 2), 16) / 255, tonumber(c:sub(3, 4), 16) / 255, tonumber(c:sub(5, 6), 16) / 255, 1) end
      row.box:SetPoint("TOPLEFT", 0, -4); setIcon(row.ic, (it and it[3]) or r[4])
      -- Nombre y niveles; materiales; qué hace; cómo se aprende y qué hace falta.
      local sk = r[5]
      local parts = { ("|cff%02x%02x%02x%s|r  |cff%s%d|r |cff%s%d|r |cff%s%d|r |cff%s%d|r"):format(math.floor(q[1] * 255 + 0.5), math.floor(q[2] * 255 + 0.5), math.floor(q[3] * 255 + 0.5),
        lang() == "es" and (r[3] or r[2]) or r[2], SKILL_HEX.orange, sk[1], SKILL_HEX.yellow, sk[2], SKILL_HEX.green, sk[3], SKILL_HEX.grey, sk[4])
        .. ((r[7] or 1) > 1 and ("  |cff" .. U.HEX.muted .. L.makes:format(r[7]) .. "|r") or "") }
      local mats, rg = {}, r[8]
      for i = 1, #rg, 2 do
        local g = profItem(rg[i])
        mats[#mats + 1] = ((rg[i + 1] > 0) and rg[i + 1] or "?") .. "x " .. (g and (lang() == "es" and g[2] or g[1]) or "?")
      end
      parts[#parts + 1] = "|cff" .. U.HEX.text .. table.concat(mats, ", ") .. "|r"
      if r[14] then parts[#parts + 1] = "|cff" .. U.HEX.green .. (pick(r[14]) or r[14][1]) .. "|r" end
      local need = {}
      if r[10] then need[#need + 1] = pick(r[10]) end
      for _, t in ipairs(r[9]) do need[#need + 1] = pick(t) end
      if #need > 0 then parts[#parts + 1] = "|cff" .. U.HEX.muted .. L.needs .. ": " .. table.concat(need, " · ") .. "|r" end
      local src
      if r[11] then
        local b = r[13][1]
        local book = b and profItem(b[1])
        local vend = {}
        for _, v in ipairs(b and b[3] or {}) do if #vend < 3 then vend[#vend + 1] = pick(v) end end
        src = (book and (lang() == "es" and book[2] or book[1]) or "?") .. " · " .. (#vend > 0 and L.buyFrom:format(table.concat(vend, ", ")) or L.other)
      else
        src = L.trainer .. " · " .. L.learn:format(sk[1])
      end
      parts[#parts + 1] = "|cff" .. U.HEX.muted .. src .. "|r"
      local cost = recipeCost(r)
      if cost then parts[#parts + 1] = "|cff" .. U.HEX.muted .. L.cost:format(money(cost)) .. "|r" end
      row.fs:SetPoint("TOPLEFT", 38, -4); row.fs:SetWidth(W - PAD * 2 - 38 - 60)
      row.fs:SetText(table.concat(parts, "\n"))
      -- A la derecha: nuevo de Forever y si es BiS de la spec elegida.
      local tags = {}
      if r[12] then tags[#tags + 1] = "|cff" .. U.HEX.green .. L.new .. "|r" end
      for _, b in ipairs((r[6] and D.bis[r[6]]) or {}) do
        if b[1] == spec and b[3] == 0 then tags[#tags + 1] = "|cff" .. U.HEX.gold .. "BiS|r"; break end
      end
      row.tag:SetText(table.concat(tags, " "))
      local h = math.max(38, heightOf(row.fs, 70) + 10)
      row:SetHeight(h)
      y = y - h
    end
  end
  end
  if not any then y = para(L.nothing, y - 4, U.HEX.muted) end
  y = para(L.source:format(dateText(D.at)), y - 8, U.HEX.muted)
  cur.shownProf = p.key
  return y, "&p=" .. p.key .. (cat and ("&cat=" .. (cur.cat - 1)) or "")
end

-- ── Armado de raid ───────────────────────────────────────────────────────────────────────
-- El grupo o la banda de verdad (subgrupos 1-8), con la spec de cada uno: la tuya es la elegida arriba; la
-- de los demás se elige con clic y se guarda por nombre (RebirthTrackDB.compSpecs). Sin spec elegida, cuenta
-- lo que dan todas las specs de su clase y lo que da solo alguna queda como «puede ser».
local function compRoster()
  local out, me = {}, UnitName and UnitName("player")
  local n = GetNumGroupMembers and GetNumGroupMembers() or 0
  if IsInRaid and IsInRaid() then
    for i = 1, n do
      local name, _, sub, _, _, file = GetRaidRosterInfo(i)
      if name then out[#out + 1] = { group = sub or 1, name = name, cls = file and file:lower(), me = Ambiguate and Ambiguate(name, "short") == me or name == me } end
    end
  else
    local units = { "player" }
    for i = 1, math.min(4, math.max(0, n - 1)) do units[#units + 1] = "party" .. i end
    for _, u in ipairs(units) do
      local name = UnitName(u)
      local _, file = UnitClass(u)
      if name then out[#out + 1] = { group = 1, name = ns.ui.fullName(name), cls = file and file:lower(), me = u == "player" } end
    end
  end
  return out
end
local function classSpecs(D, cls)
  local out = {}
  for _, k in ipairs(D.specs) do if cls and k:sub(-#cls - 1) == "-" .. cls then out[#out + 1] = k end end
  return out
end
local function compSpecOf(D, m, mySpec)
  if m.me then return (mySpec and mySpec:sub(-#(m.cls or "") - 1) == "-" .. (m.cls or "")) and mySpec or nil end
  local saved = ns.db().compSpecs
  return saved and saved[m.name] or nil
end
-- Cuántos lo dan seguro y cuántos quizás (sin spec elegida y solo alguna de su clase lo da).
local function compCount(D, a, members)
  local by, sure, maybe, groups = {}, 0, 0, {}
  for _, k in ipairs(a.by) do by[k] = true end
  for _, m in ipairs(members) do
    local yes = false
    if m.spec then yes = by[m.spec] or false
    else
      local list, some, all = classSpecs(D, m.cls), false, true
      for _, k in ipairs(list) do if by[k] then some = true else all = false end end
      if some and all then yes = true elseif some then maybe = maybe + 1 end
    end
    if yes then sure = sure + 1; groups[m.group] = true end
  end
  return sure, maybe, groups
end
-- El enlace de /tbc/armado: dos dígitos por puesto (el n.º de la spec en D.specs; 00 vacío o sin spec).
local function compCode(D, members)
  local idx = {}
  for i, k in ipairs(D.specs) do idx[k] = i end
  local slots, last = {}, 0
  for g = 1, 8 do slots[g] = {} end
  for _, m in ipairs(members) do
    local t = slots[m.group]
    if t and #t < 5 then t[#t + 1] = m.spec and idx[m.spec] or 0; last = math.max(last, m.group) end
  end
  local out = {}
  for g = 1, last do for i = 1, 5 do out[#out + 1] = ("%02d"):format(slots[g][i] or 0) end end
  return table.concat(out)
end
local function compTip(owner, a)
  local C = T("comp")
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if a.id and GameTooltip.SetSpellByID and clientMatches() then GameTooltip:SetSpellByID(a.id)
  else addText(lang() == "es" and a.es or a.en, a.group and C.groupOnly or nil, (lang() == "es" and a.des) or a.den or T("noText")) end
  local names = {}
  for _, k in ipairs(a.by) do local n = ns.bisSpecLabel and ns.bisSpecLabel(k) or k; names[#names + 1] = n end
  if #names > 0 then GameTooltip:AddLine(C.by:format(table.concat(names, ", ")), 0.54, 0.565, 0.616, true) end
  GameTooltip:Show()
end
local function drawComp(spec, y)
  local U, D, C = ns.ui, ns.RAID_COMP, T("comp")
  if not D then return (para(C.noData, y, U.HEX.red)) end
  y = para(C.head, y, U.HEX.muted)
  local members = compRoster()
  for _, m in ipairs(members) do m.spec = compSpecOf(D, m, spec) end
  if #members <= 1 then y = para(C.solo, y, U.HEX.amber) end
  -- Los grupos, de a dos columnas; cada jugador, un botón que cambia su spec.
  local cw = math.floor((W - PAD * 2 - 6) / 2)
  local byGroup = {}
  for _, m in ipairs(members) do byGroup[m.group] = byGroup[m.group] or {}; table.insert(byGroup[m.group], m) end
  local col, rowTop, rowH = 0, y, 0
  for g = 1, 8 do
    local list = byGroup[g]
    if list then
      local x = PAD + col * (cw + 6)
      local h = take("compHead", function() return U.font(child, "GameFontNormalSmall", U.C.gold, "LEFT") end)
      h:SetPoint("TOPLEFT", x, rowTop); h:SetText(C.group:format(g))
      local yy = rowTop - 16
      for _, m in ipairs(list) do
        local b = take("compMem", function() return U.button(child, "", nil, function(self)
          if self.me then return end
          local opts = classSpecs(D, self.cls)
          local saved = ns.db().compSpecs or {}
          ns.db().compSpecs = saved
          local nxt = nil
          for i, k in ipairs(opts) do if k == saved[self.who] then nxt = opts[i + 1]; break end end
          if not saved[self.who] then nxt = opts[1] end
          saved[self.who] = nxt
          ns.refreshBis()
        end, { h = 22, w = 100 }) end)
        b.who, b.cls, b.me, b.fixed = m.name, m.cls, m.me, cw
        local cc = m.cls and U.classColor(m.cls:upper()) or U.C.text
        local hex = ("%02x%02x%02x"):format(math.floor(cc[1] * 255 + 0.5), math.floor(cc[2] * 255 + 0.5), math.floor(cc[3] * 255 + 0.5))
        local sname = m.spec and ns.bisSpecLabel and (ns.bisSpecLabel(m.spec)):match("^(.-) · ") or nil
        b:SetLabel((m.spec and ("|T" .. ICON .. (ns.specIcon(m.spec) or UNKNOWN) .. ":0|t ") or "") .. "|cff" .. hex .. (Ambiguate and Ambiguate(m.name, "short") or m.name) .. "|r  |cff" .. U.HEX.muted .. (sname or C.unknown) .. "|r")
        b:SetKind(m.me and "sel" or nil)
        b.tip = m.me and C.mine or C.pick:format(m.name, sname or C.unknown)
        b:SetPoint("TOPLEFT", x, yy)
        yy = yy - 24
      end
      rowH = math.max(rowH, rowTop - yy)
      col = col + 1
      if col == 2 then col, rowTop, rowH = 0, rowTop - rowH - 6, 0 end
    end
  end
  y = rowTop - rowH - 6
  -- Buffs y debuffs: los que wowtbc agrupa van juntos, separados de los demás.
  local missing = 0
  local function part(title, list)
    local byName, used = {}, {}
    for _, a in ipairs(list) do byName[a.en] = a end
    local rows = {}
    for _, a in ipairs(list) do
      if not used[a.en] then
        local names = { a.en }
        for _, p in ipairs(D.pairs) do for _, n in ipairs(p) do if n == a.en then names = {}; for _, q in ipairs(p) do if byName[q] then names[#names + 1] = q end end end end end
        for _, n in ipairs(names) do used[n] = true end
        local items, covered = {}, false
        for _, n in ipairs(names) do
          local sure, maybe, groups = compCount(D, byName[n], members)
          if sure > 0 then covered = true end
          items[#items + 1] = { a = byName[n], sure = sure, maybe = maybe, groups = groups }
        end
        rows[#rows + 1] = { items = items, covered = covered }
        if not covered then missing = missing + 1 end
      end
    end
    y = label("|cff" .. U.HEX.gold .. title .. "|r", y - 6)
    for _, r in ipairs(rows) do
      for _, it in ipairs(r.items) do
        local a = it.a
        local row = line(20, function(self) compTip(self, a) end)
        row.share = a.id and { "spell", a.id } or nil
        row:SetHeight(24); row:SetPoint("TOPLEFT", PAD, y); row:SetPoint("RIGHT", child, "RIGHT", -PAD, 0)
        row.box:SetPoint("LEFT", 0, 0); setIcon(row.ic, a.icon)
        row.fs:SetPoint("LEFT", 28, 0); row.fs:SetWidth(W - PAD * 2 - 28 - 120)
        row.fs:SetText((lang() == "es" and a.es or a.en) .. (a.group and ("  |cff" .. U.HEX.muted .. C.groupOnly .. "|r") or ""))
        local tag
        if it.sure > 0 then
          local gs = {}
          for g = 1, 8 do if it.groups[g] then gs[#gs + 1] = g end end
          tag = "|cff" .. U.HEX.green .. it.sure .. "|r" .. (a.group and ("  |cff" .. U.HEX.muted .. C.inGroups:format(table.concat(gs, ", ")) .. "|r") or "")
        elseif it.maybe > 0 then tag = "|cff" .. U.HEX.amber .. C.maybe .. "|r"
        else tag = "|cff" .. (r.covered and U.HEX.muted or U.HEX.red) .. C.none .. "|r" end
        row.tag:SetText(tag)
        y = y - 24
      end
      y = y - 4
    end
  end
  local top = y
  local sum = take("compSum", function() return U.font(child, "GameFontNormal", U.C.text, "LEFT") end)
  y = y - 20
  part(C.buffs, D.buffs)
  part(C.debuffs, D.debuffs)
  sum:SetPoint("TOPLEFT", PAD, top)
  sum:SetText(C.players:format(#members) .. "  ·  " .. (missing > 0 and ("|cff" .. U.HEX.red .. C.missing:format(missing) .. "|r") or ("|cff" .. U.HEX.green .. C.allOk .. "|r")))
  y = para(C.source:format(dateText(D.at)), y - 8, U.HEX.muted)
  local code = compCode(D, members)
  return y, code ~= "" and ("&c=" .. code) or ""
end
-- Si cambia el grupo con el armado a la vista, se redibuja.
do
  local f = CreateFrame("Frame")
  f:RegisterEvent("GROUP_ROSTER_UPDATE")
  f:SetScript("OnEvent", function() if cur.view == "armado" and body and body:IsShown() and ns.refreshBis then ns.refreshBis() end end)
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
  if view == "botin" or view == "profesiones" or view == "armado" or view == "ranking" or view == "attune" then
    releaseAll()
    if cur.view ~= view or cur.drawn ~= spec then body:SetVerticalScroll(0) end
    cur.view, cur.drawn = view, spec
    local draw = view == "botin" and drawLoot or view == "profesiones" and drawProf or view == "armado" and drawComp or view == "ranking" and drawRanking or drawAttune
    local y, extra = draw(spec, -8)
    child:SetHeight(math.max(1, -y))
    return extra or ""
  end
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
  child:SetHeight(math.max(1, -y))
  return cur.build ~= start and ("&build=" .. (cur.build - 1)) or ""
end

-- Las pestañas de arriba, cada una con su ícono.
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
    -- Con siete pestañas el nombre no entra: va el ícono solo y el nombre en el tooltip.
    b.fs = U.font(b, "GameFontNormal", U.C.muted, "LEFT"); b.fs:SetPoint("CENTER", 0, 0); b.fs:Hide()
    b.ic = texIcon(b); b.ic:SetSize(24, 24); b.ic:SetPoint("CENTER", 0, 0); setIcon(b.ic, v.icon)
    b.line = U.tex(b, "OVERLAY", U.C.gold); b.line:SetHeight(2); b.line:SetPoint("BOTTOMLEFT", 0, 0); b.line:SetPoint("BOTTOMRIGHT", 0, 0)
    b.key = v.key
    b:SetScript("OnClick", function(self) onPick(self.key) end)
    b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(T("view")[self.key], 1, 0.82, 0); GameTooltip:AddLine(T("hint")[self.key], 1, 1, 1); GameTooltip:Show() end)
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
      if b.ic.SetDesaturated then b.ic:SetDesaturated(not on) end
      b.line:SetShown(on)
    end
  end
  return bar
end

-- ── De dónde sale cada vista ─────────────────────────────────────────────────────────────
-- La página de wowtbc.gg de esa misma guía y el día en que se copió.
local WOWTBC = "https://wowtbc.gg/warcraftforever/"
function ns.tbcSource(view, spec)
  if view == "bis" then return WOWTBC .. "bis-list/" .. spec .. "/", ns.BIS and ns.BIS.at end
  if view == "talentos" or view == "rotacion" then
    local al = ns.TBC and ns.TBC.alias[spec]
    return WOWTBC .. "class-guides/" .. (al and al[1] or spec) .. "/", ns.TBC and ns.TBC.at
  end
  if view == "profesiones" then return WOWTBC .. "professions/" .. (cur.shownProf or "") .. (cur.shownProf and "/" or ""), ns.PROFESSIONS and ns.PROFESSIONS.at end
  if view == "botin" then return WOWTBC .. "loot-tables/" .. (cur.shownInst or "raids/"), ns.LOOT_TABLES and ns.LOOT_TABLES.at end
  if view == "armado" then return WOWTBC .. "raid-comp/", ns.RAID_COMP and ns.RAID_COMP.at end
  if view == "ranking" then return WOWTBC .. "class-rankings/pve-rankings/", ns.FOREVER_EXTRAS and ns.FOREVER_EXTRAS.at end
  return WOWTBC .. "attunement-tracker/", ns.FOREVER_EXTRAS and ns.FOREVER_EXTRAS.at
end
-- La build de la guía más parecida a un plan: por el árbol con más puntos y, entre las que coinciden, la
-- que comparte más puntos de talento. talents = { { tree = 0–2, en, rank }, … }.
function ns.tbcCompare(cls, talents)
  local D = ns.TBC
  if not D or not D.talents[cls] then return nil end
  local want, mine, total = {}, { 0, 0, 0 }, 0
  for _, t in ipairs(talents) do
    want[(t.en ~= "" and t.en or t.name) .. "|" .. (t.tree + 1)] = t.rank
    if mine[t.tree + 1] then mine[t.tree + 1] = mine[t.tree + 1] + t.rank; total = total + t.rank end
  end
  if total == 0 then return nil end
  local best
  for key, g in pairs(D.guides) do
    if g.cls == cls then
      local b = g.builds[g.start or 1]
      local same, sum = 0, 0
      for i, x in ipairs(D.talents[cls]) do
        local r = rankOf(b, i)
        sum = sum + r
        same = same + math.min(r, want[x.en .. "|" .. x.t] or 0)
      end
      if not best or same > best.same or (same == best.same and key < best.key) then
        local sp, top = split(cls, b), 1
        for i = 2, 3 do if sp[i] > sp[top] then top = i end end
        best = { key = key, same = same, sum = sum, split = sp, tree = nameOf(D.trees[cls][top]), mine = mine }
      end
    end
  end
  return best
end
function ns.tbcDate(at) return at and dateText(at) or "" end

-- Cambió el idioma del addon: lo que esté abierto se redibuja en el nuevo.
function ns.tbcLang()
  if ns.refreshBis then ns.refreshBis() end
end

-- Para las pruebas.
ns._tbc = { drawRanking = drawRanking, skillColor = skillColor, recipeCost = recipeCost, money = money, profByKey = profByKey, attuneState = attuneState, attuneFor = attuneFor, compRoster = compRoster, compCode = compCode, compCount = compCount, questDone = questDone, lootRank = lootRank, lootDesc = lootDesc, guideFor = guideFor, resolve = resolve, split = split, rankOf = rankOf, textOf = textOf, clientMatches = clientMatches, cur = cur, pools = pools, body = function() return body end, VIEWS = VIEWS }
