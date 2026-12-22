-- Rebirth Track · BiS de tier (solo WoW Forever)
-- La misma idea que rebirthknights.fun/bis, sin exportar: para una spec, la lista BiS de wowtbc slot
-- por slot, qué piezas son del set del tier elegido (T0, T0.5 o T1) y cómo se consigue cada ítem.
-- Arranca con tu clase y la rama donde tenés más puntos de talento; después se elige cualquier otra.
-- Los datos vienen de BisData.lua (lo genera el sitio desde wowtbc, ns.BIS).
-- La misma ventana tiene arriba las otras dos vistas de TBC, Talentos y Rotación: las dibuja Tbc.lua.
local ADDON, ns = ...
ns = ns or {}

local W, H = 460, 720
local ROW_H = 52
local SUB_H = 26 -- cada opción de la lista desplegada
local WORN_H = 38 -- lo que llevás puesto, colgado debajo del BiS que reemplaza
local TIERS = { "T0", "T0.5", "T1" }
local PHASE = { T0 = "real", ["T0.5"] = "pre", T1 = "t1" } -- en qué lista de wowtbc se mira cada tier
local SLOTS = { "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist", "legs", "feet", "finger 1", "finger 2", "trinket 1", "trinket 2", "weapon", "off hand", "ranged" }
-- El número de cada slot en el juego (GetInventoryItemLink).
local INV = { head = 1, neck = 2, shoulder = 3, back = 15, chest = 5, wrist = 9, hands = 10, waist = 6, legs = 7, feet = 8, ["finger 1"] = 11, ["finger 2"] = 12, ["trinket 1"] = 13, ["trinket 2"] = 14, weapon = 16, ["off hand"] = 17, ranged = 18 }
local CLASSES = { "warrior", "paladin", "hunter", "rogue", "priest", "shaman", "mage", "warlock", "druid" }
-- Rama de talentos (1, 2, 3) → spec de wowtbc. El druida feral arranca en DPS (el tanque se elige).
local BY_TAB = {
  warrior = { "arms-warrior", "fury-warrior", "protection-warrior" },
  paladin = { "holy-paladin", "protection-paladin", "retribution-paladin" },
  hunter = { "beast-mastery-hunter", "marksmanship-hunter", "survival-hunter" },
  rogue = { "assassination-rogue", "combat-rogue", "subtlety-rogue" },
  priest = { "discipline-priest", "holy-priest", "shadow-priest" },
  shaman = { "elemental-shaman", "enhancement-shaman", "restoration-shaman" },
  mage = { "arcane-mage", "fire-mage", "frost-mage" },
  warlock = { "affliction-warlock", "demonology-warlock", "destruction-warlock" },
  druid = { "balance-druid", "feral-dps-druid", "restoration-druid" },
}
local SPEC_ICON = {
  ["arms-warrior"] = "Ability_Warrior_SavageBlow", ["fury-warrior"] = "Ability_Warrior_InnerRage", ["protection-warrior"] = "Ability_Warrior_DefensiveStance",
  ["holy-paladin"] = "Spell_Holy_HolyBolt", ["protection-paladin"] = "Spell_Holy_DevotionAura", ["retribution-paladin"] = "Spell_Holy_AuraOfLight", ["shockadin-paladin"] = "Spell_Holy_SearingLight",
  ["beast-mastery-hunter"] = "Ability_Hunter_BeastTaming", ["marksmanship-hunter"] = "Ability_Marksmanship", ["survival-hunter"] = "Ability_Hunter_SwiftStrike", ["survival-melee-hunter"] = "Ability_Hunter_MongooseBite",
  ["assassination-rogue"] = "Ability_Rogue_Eviscerate", ["combat-rogue"] = "Ability_BackStab", ["subtlety-rogue"] = "Ability_Stealth",
  ["discipline-priest"] = "Spell_Holy_WordFortitude", ["holy-priest"] = "Spell_Holy_GuardianSpirit", ["shadow-priest"] = "Spell_Shadow_ShadowWordPain",
  ["elemental-shaman"] = "Spell_Nature_Lightning", ["enhancement-shaman"] = "Spell_Nature_LightningShield", ["restoration-shaman"] = "Spell_Nature_MagicImmunity",
  ["arcane-mage"] = "Spell_Holy_MagicalSentry", ["fire-mage"] = "Spell_Fire_FireBolt02", ["frost-mage"] = "Spell_Frost_FrostBolt02",
  ["affliction-warlock"] = "Spell_Shadow_DeathCoil", ["demonology-warlock"] = "Spell_Shadow_Metamorphosis", ["destruction-warlock"] = "Spell_Shadow_RainOfFire",
  ["balance-druid"] = "Spell_Nature_StarFall", ["feral-dps-druid"] = "Ability_Druid_CatForm", ["feral-tank-druid"] = "Ability_Racial_BearForm", ["restoration-druid"] = "Spell_Nature_HealingTouch",
}
ns.specIcon = function(key) return SPEC_ICON[key] end
local PROFS = { alchemy = 1, blacksmithing = 1, enchanting = 1, engineering = 1, tailoring = 1, leatherworking = 1, jewelcrafting = 1 }

local TEXTS = {
  es = {
    title = "BiS de tier · WoW Forever", onlyForever = "El BiS de tier es solo para WoW Forever.", noData = "Faltan los datos de BiS (BisData.lua).",
    auto = "según tus talentos activos", manual = "elegido a mano", mine = "Mi spec", tipMine = "Volver a la spec de tu personaje.",
    summary = "%s BiS · %s alternativas del set %s", none = "Ninguna pieza del set %s en esta lista.",
    t1Note = "En la fase T1 de Forever nadie usa piezas de T1: el BiS es equipo propio de Forever.",
    web = "En la web:", tipWeb = "Con el Excel y los materiales: copiá el link (Ctrl+C) y abrilo en el navegador.",
    alt = "Alternativas", set = "Set %s",
    real = "Realista", realTip = "Modo realista (como wowtbc): la lista pre-raid sin épicos ni BoE de mundo, con lo que se consigue en mazmorras, misiones y profesiones.", realT1 = "En T1 wowtbc no tiene lista realista.",
    opts = "%d opciones", optsTip = "Ver la lista de wowtbc: cada opción y cuánto se pierde frente al BiS.", lose = "%s%%", bisMark = "BiS", noDelta = "wowtbc no mide el % de esta spec (solo el orden).",
    ejClick = "Clic: abrir en la guía de mazmorras", ejNone = "No está en la guía de mazmorras: %s.", ejMissing = "No hay guía de mazmorras (instalá DungeonJournal).",
    djLook = "En DungeonJournal: %s.",
    worn = "Lo tenés puesto", wornOpt = "Llevás esta opción en su lugar", wornOut = "Es lo que llevás hoy", wornNone = "No llevás nada en este lugar", worn2H = "Tu arma es de dos manos",
    wornTag = "Puesto", outTag = "Fuera de la lista", sameTag = "Igual de bueno",
    progBis = { "1 BiS puesta", "%d BiS puestas" }, progOpt = { "1 opción", "%d opciones" }, progRest = "%d por mejorar",
    tipHead = "BiS de tier · Rebirth Track", tipOpt = "Opción %d", tipMore = "y %d specs más",
    kind = { drop = "Botín", quest = "Misión", craft = "Profesión", rep = "Reputación", vendor = "Vendedor", unknown = "Sin dato" },
    horde = "Horda", alliance = "Alianza", chance = "%s%% de botín",
    classes = { warrior = "Guerrero", paladin = "Paladín", hunter = "Cazador", rogue = "Pícaro", priest = "Sacerdote", shaman = "Chamán", mage = "Mago", warlock = "Brujo", druid = "Druida" },
    specs = {
      affliction = "Aflicción", arcane = "Arcano", arms = "Armas", assassination = "Asesinato", balance = "Equilibrio", ["beast-mastery"] = "Bestias", combat = "Combate",
      demonology = "Demonología", destruction = "Destrucción", discipline = "Disciplina", elemental = "Elemental", enhancement = "Mejora", ["feral-dps"] = "Feral DPS",
      ["feral-tank"] = "Feral tanque", fire = "Fuego", frost = "Escarcha", fury = "Furia", holy = "Sagrado", marksmanship = "Puntería", protection = "Protección",
      restoration = "Restauración", retribution = "Reprensión", shadow = "Sombra", shockadin = "Shockadin", subtlety = "Sutileza", survival = "Supervivencia", ["survival-melee"] = "Superv. melé",
    },
    slots = { head = "Cabeza", neck = "Cuello", shoulder = "Hombros", back = "Espalda", chest = "Pecho", wrist = "Muñecas", hands = "Manos", waist = "Cintura", legs = "Piernas", feet = "Pies", ["finger 1"] = "Anillo 1", ["finger 2"] = "Anillo 2", ["trinket 1"] = "Abalorio 1", ["trinket 2"] = "Abalorio 2", weapon = "Arma", ["off hand"] = "Mano izq.", ranged = "A distancia" },
    profs = { alchemy = "Alquimia", blacksmithing = "Herrería", enchanting = "Encantamiento", engineering = "Ingeniería", tailoring = "Sastrería", leatherworking = "Peletería", jewelcrafting = "Joyería" },
  },
  en = {
    title = "Tier BiS · WoW Forever", onlyForever = "Tier BiS is only for WoW Forever.", noData = "The BiS data is missing (BisData.lua).",
    auto = "from your active talents", manual = "picked by hand", mine = "My spec", tipMine = "Back to your character's spec.",
    summary = "%s BiS · %s alternatives from the %s set", none = "No %s set piece in this list.",
    t1Note = "In Forever's T1 phase nobody uses T1 pieces: BiS is Forever's own gear.",
    web = "On the web:", tipWeb = "With the Excel and materials: copy the link (Ctrl+C) and open it in the browser.",
    alt = "Alternatives", set = "%s set",
    real = "Realistic", realTip = "Realistic mode (like wowtbc): the pre-raid list without epics or world BoEs, with what you get from dungeons, quests and professions.", realT1 = "wowtbc has no realistic list for T1.",
    opts = "%d options", optsTip = "See wowtbc's list: every option and how much you lose against BiS.", lose = "%s%%", bisMark = "BiS", noDelta = "wowtbc doesn't measure the % for this spec (only the order).",
    ejClick = "Click: open in the Dungeon Journal", ejNone = "Not in the Dungeon Journal: %s.", ejMissing = "No Dungeon Journal (install DungeonJournal).",
    djLook = "In DungeonJournal: %s.",
    worn = "Equipped", wornOpt = "You're wearing this option instead", wornOut = "What you're wearing now", wornNone = "Nothing equipped in this slot", worn2H = "Your weapon is two-handed",
    wornTag = "Equipped", outTag = "Not on the list", sameTag = "Just as good",
    progBis = { "1 BiS equipped", "%d BiS equipped" }, progOpt = { "1 option", "%d options" }, progRest = "%d to improve",
    tipHead = "Tier BiS · Rebirth Track", tipOpt = "Option %d", tipMore = "and %d more specs",
    kind = { drop = "Drop", quest = "Quest", craft = "Profession", rep = "Reputation", vendor = "Vendor", unknown = "No data" },
    horde = "Horde", alliance = "Alliance", chance = "%s%% drop chance",
    classes = { warrior = "Warrior", paladin = "Paladin", hunter = "Hunter", rogue = "Rogue", priest = "Priest", shaman = "Shaman", mage = "Mage", warlock = "Warlock", druid = "Druid" },
    specs = {
      affliction = "Affliction", arcane = "Arcane", arms = "Arms", assassination = "Assassination", balance = "Balance", ["beast-mastery"] = "Beast Mastery", combat = "Combat",
      demonology = "Demonology", destruction = "Destruction", discipline = "Discipline", elemental = "Elemental", enhancement = "Enhancement", ["feral-dps"] = "Feral DPS",
      ["feral-tank"] = "Feral Tank", fire = "Fire", frost = "Frost", fury = "Fury", holy = "Holy", marksmanship = "Marksmanship", protection = "Protection",
      restoration = "Restoration", retribution = "Retribution", shadow = "Shadow", shockadin = "Shockadin", subtlety = "Subtlety", survival = "Survival", ["survival-melee"] = "Melee Surv.",
    },
    slots = { head = "Head", neck = "Neck", shoulder = "Shoulder", back = "Back", chest = "Chest", wrist = "Wrist", hands = "Hands", waist = "Waist", legs = "Legs", feet = "Feet", ["finger 1"] = "Ring 1", ["finger 2"] = "Ring 2", ["trinket 1"] = "Trinket 1", ["trinket 2"] = "Trinket 2", weapon = "Weapon", ["off hand"] = "Off hand", ranged = "Ranged" },
    profs = { alchemy = "Alchemy", blacksmithing = "Blacksmithing", enchanting = "Enchanting", engineering = "Engineering", tailoring = "Tailoring", leatherworking = "Leatherworking", jewelcrafting = "Jewelcrafting" },
  },
}
local function T(key) local l = ns.lang and ns.lang() or "es"; local v = (TEXTS[l] or TEXTS.es)[key]; if v == nil then v = TEXTS.es[key] end return v end

local function isForever() return WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18) end
ns.bisAvailable = function() return isForever() and ns.BIS ~= nil end

-- ── Datos ────────────────────────────────────────────────────────────────────────────────
local function specByKey(key)
  for _, s in ipairs(ns.BIS and ns.BIS.specs or {}) do if s.key == key then return s end end
  return nil
end
local function specsOf(cls)
  local out = {}
  for _, s in ipairs(ns.BIS and ns.BIS.specs or {}) do if s.cls == cls then out[#out + 1] = s end end
  return out
end
-- items[id] = { nombre, ícono, calidad, fuente, tipo de fuente, % de botín, set, tier, ilvl }
local function item(id)
  local it = id and ns.BIS and ns.BIS.items[id]
  if not it then return nil end
  local es = ns.lang and ns.lang() ~= "en" and ns.TBC and ns.TBC.bisEs[id] -- wowtbc los da en inglés
  return { id = id, name = es or it[1], icon = it[2], q = it[3] or 1, s = it[4], st = it[5], dc = it[6], set = it[7], tier = it[8], ilvl = it[9] }
end

-- Cómo se consigue (las mismas reglas que bisHow en el sitio).
local function how(it)
  local s, st = it.s or "", it.st or ""
  if st == "Crafted" then return "craft", s end
  if st:sub(1, 5) == "Quest" then return "quest", s, nil, (st:find("Horde") and "horde") or (st:find("Alliance") and "alliance") or nil end
  if st == "Reputation" then return "rep", s end
  if st:find("Vendor") or st:find("Undermine Real") then return "vendor", s ~= "" and s or st, s ~= "" and st or nil end
  if s == "" and st == "" then return "unknown", "" end
  return "drop", s ~= "" and s or st, s ~= "" and st ~= "" and st or nil, nil, it.dc
end
local function profName(name)
  local k = (name or ""):lower():gsub("[^a-z]", "")
  return PROFS[k] and T("profs")[k] or name
end
-- «Botín · Jefe» corto para la fila y el detalle entero para el tooltip.
local function howText(it)
  local kind, where, zone, faction, chance = how(it)
  if kind == "craft" then where = profName(where) end
  local short = T("kind")[kind] .. ((where and where ~= "") and (" · " .. where) or "")
  local extra = {}
  if zone then extra[#extra + 1] = zone end
  if faction then extra[#extra + 1] = T(faction) end
  if chance then extra[#extra + 1] = T("chance"):format(tostring(chance)) end
  local detail = table.concat(extra, " · ")
  return short, (detail ~= "") and (short .. " (" .. detail .. ")") or short, detail
end

-- ── Guía de mazmorras (Encounter Journal) ────────────────────────────────────────────────
-- Clic en un ítem que cae: abre la guía en la mazmorra y, si lo tira un jefe, en ese jefe (si es de
-- bichos, solo la mazmorra). Se busca por nombre (wowtbc da los nombres en inglés) y, si no coincide
-- (cliente en castellano, nombres distintos), por el ítem en el botín de cada jefe de la guía.
local function ejAvailable() return EJ_GetInstanceByIndex ~= nil and EJ_SelectInstance ~= nil end
local function norm(x) return ((x or ""):lower():gsub("^the ", ""):gsub("[^%w]", "")) end
local function isTrash(boss) return (boss or ""):lower():match("^trash") ~= nil end
-- «Blackrock Spire: Upper» → upperblackrockspire, blackrockspireupper, blackrockspire.
local function zoneNames(zone)
  local base, part = (zone or ""):match("^(.-):%s*(.+)$")
  if not base then return { norm(zone) } end
  return { norm(part .. base), norm(base .. part), norm(base) }
end
local ejCache
local function ejInstances()
  if ejCache then return ejCache end
  ejCache = {}
  local tiers = EJ_GetNumTiers and EJ_GetNumTiers() or 1
  for t = 1, tiers do
    if EJ_SelectTier then pcall(EJ_SelectTier, t) end
    for _, raid in ipairs({ false, true }) do
      for i = 1, 200 do
        local id, name = EJ_GetInstanceByIndex(i, raid)
        if not id then break end
        ejCache[#ejCache + 1] = { id = id, name = name, key = norm(name), tier = t }
      end
    end
  end
  return ejCache
end
local function ejEncounters(inst)
  local out = {}
  if EJ_SelectTier then pcall(EJ_SelectTier, inst.tier) end
  pcall(EJ_SelectInstance, inst.id)
  for j = 1, 60 do
    local name, _, encID = EJ_GetEncounterInfoByIndex(j, inst.id)
    if not name then break end
    out[#out + 1] = { id = encID, name = name, key = norm(name) }
  end
  return out
end
-- ¿El jefe tira este ítem? Se mira el botín que lista la guía (cualquier forma de la API).
local function ejDrops(encID, itemID)
  if not (EJ_SelectEncounter and EJ_GetNumLoot) then return false end
  pcall(EJ_SelectEncounter, encID)
  for k = 1, EJ_GetNumLoot() or 0 do
    local info = C_EncounterJournal and C_EncounterJournal.GetLootInfoByIndex and C_EncounterJournal.GetLootInfoByIndex(k)
    if type(info) == "table" and info.itemID == itemID then return true end
    if EJ_GetLootInfoByIndex then
      local r = { EJ_GetLootInfoByIndex(k) }
      for _, v in ipairs(r) do if v == itemID then return true end end
    end
  end
  return false
end
-- Dónde está en la guía: instancia (y jefe). nil si no figura.
local function ejFind(it)
  local _, boss, zone = how(it)
  local list = ejInstances()
  local inst
  for _, cand in ipairs(zoneNames(zone)) do
    for _, x in ipairs(list) do if cand ~= "" and x.key == cand then inst = x; break end end
    if inst then break end
  end
  if inst and isTrash(boss) then return inst, nil end
  if inst then
    for _, e in ipairs(ejEncounters(inst)) do if e.key == norm(boss) then return inst, e end end
    for _, e in ipairs(ejEncounters(inst)) do if ejDrops(e.id, it.id) then return inst, e end end
    return inst, nil
  end
  -- Sin coincidencia de nombres: el ítem en el botín de todas las instancias de la guía.
  for _, x in ipairs(list) do
    for _, e in ipairs(ejEncounters(x)) do
      if e.key == norm(boss) or ejDrops(e.id, it.id) then return x, e end
    end
  end
  return nil
end
-- DungeonJournal (el addon de Forever, ForeverDungeonJournal): `OpenItemSource(id)` abre la guía donde
-- sale el ítem y `JumpToBossDrop(id)` lo marca en el jefe (probado en el juego, ambos devuelven true).
-- Si no lo encuentra (bichos, o un ítem que no tiene), se abre la guía y se dice qué buscar.
local function djNS() local n = ForeverDungeonJournal_NS; return type(n) == "table" and n or nil end
local function djAvailable()
  local n = djNS()
  return (n and type(n.OpenItemSource) == "function") or type(ForeverDungeonJournal_Toggle) == "function"
end
local function journalAvailable() return djAvailable() or ejAvailable() end
local function djShown() local f = ForeverDungeonJournalFrame; return f and f.IsShown and f:IsShown() and true or false end
local function openDJ(it)
  local n = djNS()
  if n and type(n.OpenItemSource) == "function" then
    local ok, found = pcall(n.OpenItemSource, it.id)
    if ok and found then
      if type(n.JumpToBossDrop) == "function" then pcall(n.JumpToBossDrop, it.id) end
      return true
    end
  end
  if type(ForeverDungeonJournal_Toggle) == "function" then
    if not djShown() then pcall(ForeverDungeonJournal_Toggle) end
    local _, boss, zone = how(it)
    local where = isTrash(boss) and (zone or boss) or ((boss or "") .. ((zone and zone ~= "") and (" (" .. zone .. ")") or ""))
    ;(ns.say or print)(T("djLook"):format(where))
    return true
  end
  return false
end
local function openJournal(it, anchor)
  local say = ns.say or print
  if djAvailable() then return openDJ(it) end
  if not ejAvailable() then say(T("ejMissing")); return false end
  local inst, enc = ejFind(it)
  if not inst then say(T("ejNone"):format((select(3, how(it))) or (select(2, how(it))) or it.name)); return false end
  if not EncounterJournal_OpenJournal then
    local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
    if load then pcall(load, "Blizzard_EncounterJournal") end
  end
  if EncounterJournal_OpenJournal then
    EncounterJournal_OpenJournal(nil, inst.id, enc and enc.id or nil, nil, nil, nil, inst.tier)
  elseif EncounterJournal then
    if ShowUIPanel then ShowUIPanel(EncounterJournal) else EncounterJournal:Show() end
    if EncounterJournal_DisplayInstance then EncounterJournal_DisplayInstance(inst.id) end
    if enc and EncounterJournal_DisplayEncounter then EncounterJournal_DisplayEncounter(enc.id) end
  end
  return true, inst, enc
end

local phaseFor -- (más abajo: depende de lo guardado)
local function counts(spec, tier)
  local bis, alt = 0, 0
  local ph = phaseFor and phaseFor(tier) or PHASE[tier]
  if ph == PHASE[tier] then
    for _, u in pairs(spec and spec.use and spec.use[tier] or {}) do
      if u[2] == 0 then bis = bis + 1 else alt = alt + 1 end
    end
    return bis, alt
  end
  -- Con el modo realista cambiado, las piezas del set se cuentan en la lista que se ve.
  local seen = {}
  for _, ids in ipairs(spec and spec[ph] or {}) do
    for rank, id in ipairs(ids) do
      local it = ns.BIS.items[id]
      if it and it[8] == tier and not seen[it[1]] then
        seen[it[1]] = true
        if rank == 1 then bis = bis + 1 else alt = alt + 1 end
      end
    end
  end
  return bis, alt
end

-- Talentos «firma» de cada spec (ID del hechizo, peso: 3 el de 31 puntos, 2 los de mitad de árbol, 1 los
-- de arriba). Sirven en cualquier sistema de talentos: WoW Forever no tiene GetTalentInfo (usa C_Traits,
-- sin ramas) y ahí la única forma de saber la spec es ver qué talentos conocés de la configuración activa
-- (con doble spec, la que está puesta).
local SIGNATURE = {
  ["arms-warrior"] = { [12294] = 3, [12292] = 2, [12328] = 1 }, ["fury-warrior"] = { [23881] = 3, [12328] = 1, [12323] = 2 }, ["protection-warrior"] = { [23922] = 3, [12975] = 2, [12809] = 2 },
  ["holy-paladin"] = { [20473] = 3, [20216] = 2 }, ["protection-paladin"] = { [20925] = 3, [20911] = 2 }, ["retribution-paladin"] = { [20066] = 3, [20375] = 2 },
  ["beast-mastery-hunter"] = { [19574] = 3, [19577] = 2 }, ["marksmanship-hunter"] = { [19506] = 3, [19503] = 2 }, ["survival-hunter"] = { [19386] = 3, [19306] = 2, [19263] = 2 },
  ["assassination-rogue"] = { [14177] = 3, [14983] = 1 }, ["combat-rogue"] = { [13750] = 3, [13877] = 2 }, ["subtlety-rogue"] = { [14185] = 3, [16511] = 2, [14183] = 2 },
  ["discipline-priest"] = { [10060] = 3, [14752] = 2, [14751] = 1 }, ["holy-priest"] = { [20711] = 3, [724] = 2, [15237] = 2 }, ["shadow-priest"] = { [15473] = 3, [15286] = 2, [15487] = 2, [15407] = 1 },
  ["elemental-shaman"] = { [16166] = 3 }, ["enhancement-shaman"] = { [17364] = 3 }, ["restoration-shaman"] = { [16190] = 3, [16188] = 2 },
  ["arcane-mage"] = { [12042] = 3, [12043] = 2 }, ["fire-mage"] = { [11129] = 3, [11113] = 2, [11366] = 1 }, ["frost-mage"] = { [11426] = 3, [11958] = 2, [12472] = 2 },
  ["affliction-warlock"] = { [18265] = 3, [18223] = 2, [18288] = 1 }, ["demonology-warlock"] = { [19028] = 3, [18788] = 2, [18708] = 1 }, ["destruction-warlock"] = { [17962] = 3, [17877] = 2 },
  ["balance-druid"] = { [24858] = 3, [5570] = 2 }, ["feral-dps-druid"] = { [17007] = 3, [16979] = 2 }, ["restoration-druid"] = { [18562] = 3, [17116] = 2 },
}
-- Los hechizos de los nodos comprados en la configuración de talentos activa (C_Traits).
local function traitSpells()
  local out = {}
  local T = C_Traits
  local cfgID = C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID()
  local cfg = cfgID and T and T.GetConfigInfo and T.GetConfigInfo(cfgID)
  if not cfg or not cfg.treeIDs then return out end
  for _, treeID in ipairs(cfg.treeIDs) do
    for _, nodeID in ipairs(T.GetTreeNodes(treeID) or {}) do
      local node = T.GetNodeInfo(cfgID, nodeID)
      local rank = node and (node.ranksPurchased or node.currentRank or node.activeRank or 0) or 0
      local entryID = node and node.activeEntry and node.activeEntry.entryID
      local entry = rank > 0 and entryID and T.GetEntryInfo(cfgID, entryID)
      local def = entry and entry.definitionID and T.GetDefinitionInfo(entry.definitionID)
      if def and def.spellID then out[def.spellID] = true end
      if def and def.overriddenSpellID then out[def.overriddenSpellID] = true end
    end
  end
  return out
end
local function knows(id, bought)
  if bought[id] then return true end
  if IsPlayerSpell and IsPlayerSpell(id) then return true end
  if IsSpellKnown and IsSpellKnown(id) then return true end
  return false
end

-- Tu spec: por los talentos firma que conocés; si no alcanza, por los puntos de cada rama (clientes con
-- GetTalentInfo). nil si no se puede saber (entonces vale la última que elegiste a mano).
local function detectSpec()
  local _, token = UnitClass("player")
  local cls = token and token:lower()
  local tabs = BY_TAB[cls or ""]
  if not tabs then return nil end
  local ok, bought = pcall(traitSpells)
  if not ok then bought = {} end
  local best, bestScore = nil, 0
  for _, s in ipairs(specsOf(cls)) do
    local score = 0
    for id, w in pairs(SIGNATURE[s.key] or {}) do if knows(id, bought) then score = score + w end end
    if score > bestScore then best, bestScore = s.key, score end
  end
  if best then return best end
  if GetNumTalentTabs and GetNumTalents and GetTalentInfo then
    local group = GetActiveTalentGroup and GetActiveTalentGroup() or nil
    local tab, most = nil, 0
    for t = 1, math.min(3, GetNumTalentTabs() or 0) do
      local pts = 0
      for i = 1, GetNumTalents(t) or 0 do
        local _, _, _, _, rank = GetTalentInfo(t, i, false, false, group)
        pts = pts + (rank or 0)
      end
      if pts > most then tab, most = t, pts end
    end
    if tab then return tabs[tab] end
  end
  return nil
end
local function charKey() return (UnitGUID and UnitGUID("player")) or "?" end
-- La spec con la que abre: la detectada; si no, la última que elegiste con este personaje; si no, la
-- primera de tu clase. El segundo valor dice si salió de tus talentos.
local function mySpec()
  local found = detectSpec()
  if found then return found, true end
  local d = ns.db()
  local last = d.bis and d.bis.last and d.bis.last[charKey()]
  if last and specByKey(last) then return last, false end
  local _, token = UnitClass("player")
  local tabs = BY_TAB[(token or ""):lower()]
  return tabs and tabs[1] or nil, false
end

local function state()
  local d = ns.db()
  d.bis = d.bis or {} -- { tier = "T0.5", real = true/false }: el último tier elegido y el modo realista
  return d.bis
end
-- Modo realista (como wowtbc): en pre-raid, la lista «realista» (sin épicos ni BoE de mundo). Si no se
-- tocó, T0 la usa (ahí el T0 es BiS) y T0.5 no. En T1 no hay lista realista.
local function realOn(tier)
  if tier == "T1" then return false end
  local r = state().real
  if r == nil then return tier == "T0" end
  return r and true or false
end
phaseFor = function(tier)
  if tier == "T1" then return "t1" end
  return realOn(tier) and "real" or "pre"
end

-- ── Lo que llevás puesto ─────────────────────────────────────────────────────────────────
local function posIn(ids, id)
  for a, x in ipairs(ids or {}) do if x == id then return a end end
  return nil
end
local function wornIn(slot)
  local link = GetInventoryItemLink and GetInventoryItemLink("player", INV[slot])
  local id = link and tonumber(link:match("item:(%d+)"))
  return id and { id = id, link = link, inv = INV[slot] } or nil
end
-- Qué hay en cada slot de la lista: { [slot] = { id, inv, link, pos } } (pos: el puesto en la lista de ese
-- slot; 1 es el BiS y nil, fuera de la lista). Los anillos y los abalorios valen en cualquiera de sus dos
-- lugares: se acomodan como mejor calcen (primero los BiS, después las opciones más altas).
local function wornFor(ph)
  local out = {}
  for _, slot in ipairs(SLOTS) do out[slot] = wornIn(slot) end
  local function score(k, w)
    local a = w and posIn(ph[k], w.id)
    return not a and 0 or (a == 1 and 1000 or 100 - a)
  end
  for _, k in ipairs({ 11, 13 }) do
    local s1, s2 = SLOTS[k], SLOTS[k + 1]
    local a, b = out[s1], out[s2]
    if score(k, b) + score(k + 1, a) > score(k, a) + score(k + 1, b) then out[s1], out[s2] = b, a end
  end
  for k, slot in ipairs(SLOTS) do if out[slot] then out[slot].pos = posIn(ph[k], out[slot].id) end end
  return out
end
-- Nombre, ícono y calidad de lo puesto: de los datos si está en ellos (en el idioma del addon); si no, del
-- juego, que solo lo tiene en el suyo.
local function wornInfo(w)
  local it = item(w.id)
  if it then return it.name, "Interface\\Icons\\" .. (it.icon or "INV_Misc_QuestionMark"), it.q end
  local q = GetInventoryItemQuality and GetInventoryItemQuality("player", w.inv)
  return w.link:match("%[(.-)%]") or ("item:" .. w.id), GetInventoryItemTexture and GetInventoryItemTexture("player", w.inv) or nil, q or 1
end
local function twoHanded(w)
  local info = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  return w and info and select(4, info(w.id)) == "INVTYPE_2HWEAPON" or false
end

-- ── Ventana ──────────────────────────────────────────────────────────────────────────────
local win, rows = nil, {}
local cur = { spec = nil, auto = true, open = {}, view = "bis" } -- open[slot]: la lista de ese slot desplegada; view: bis, talentos o rotacion

local function classTexture(tex, cls)
  local tc = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[cls:upper()]
  if tc then
    tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
    if tex.SetTexCoord then tex:SetTexCoord(tc[1], tc[2], tc[3], tc[4]) end
  else
    tex:SetTexture("Interface\\Icons\\ClassIcon_" .. cls:sub(1, 1):upper() .. cls:sub(2))
  end
end
local function hex(c) return string.format("%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5)) end
local function qcolor(q) local c = ns.ui.QUALITY[q] or ns.ui.QUALITY[1]; return c end

local function row(i)
  if rows[i] then return rows[i] end
  local U = ns.ui
  local r = U.row(win.child, ROW_H, i)
  r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H); r:SetPoint("RIGHT", win.child, "RIGHT", 0, 0)
  r.icon = U.icon(r, 32); r.icon:SetPoint("LEFT", 10, 0)
  -- Tres líneas: el ítem; slot y cómo se consigue; dónde (instancia o zona, % de botín, facción).
  r.name = U.font(r, "GameFontNormalSmall", U.C.text, "LEFT"); r.name:SetPoint("TOPLEFT", 50, -5); r.name:SetWidth(W - 160)
  r.sub = U.font(r, "GameFontHighlightSmall", U.C.text, "LEFT"); r.sub:SetPoint("LEFT", 50, 0); r.sub:SetWidth(W - 112)
  r.where = U.font(r, "GameFontHighlightSmall", U.C.muted, "LEFT"); r.where:SetPoint("BOTTOMLEFT", 50, 5); r.where:SetWidth(W - 112)
  if r.name.SetWordWrap then r.name:SetWordWrap(false); r.sub:SetWordWrap(false); r.where:SetWordWrap(false) end
  -- «N opciones»: despliega debajo la lista entera de wowtbc con lo que se pierde con cada una.
  r.more = U.button(r, "", nil, function(self)
    local slot = self.row and self.row.slot
    if slot then cur.open[slot] = not cur.open[slot] or nil; ns.refreshBis() end
  end, { h = 18 })
  r.more.row = r
  r.more:SetPoint("BOTTOMRIGHT", -10, 5)
  r.tag = U.pill(r); r.tag:SetPoint("TOPRIGHT", -10, -5)
  r.glow = U.tex(r, "BACKGROUND", U.C.gold, 0.07); r.glow:SetAllPoints(r)
  -- Lo tenés puesto: la fila en verde, con una barra a la izquierda y un tilde en el ícono.
  r.wornT = U.tex(r, "BACKGROUND", U.C.green, 0.13); r.wornT:SetAllPoints(r)
  r.bar = U.tex(r, "ARTWORK", U.C.green); r.bar:SetWidth(3); r.bar:SetPoint("TOPLEFT", 0, 0); r.bar:SetPoint("BOTTOMLEFT", 0, 0)
  r.tick = r.icon:CreateTexture(nil, "OVERLAY"); r.tick:SetSize(20, 20); r.tick:SetPoint("BOTTOMRIGHT", 7, -7)
  r.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
  r.worn = U.pill(r)
  -- Clic en la fila o en un ícono: ese ítem en la guía de mazmorras (si cae de una mazmorra o banda).
  -- Mayús+clic: el ítem al chat.
  local function jump(self)
    if ns.ui.share("item", self.icon and self.icon.id or self.id) then return end
    if self.ej then openJournal(self.ej, self) end
  end
  r:SetScript("OnClick", jump)
  r.icon:SetScript("OnClick", jump)
  r.onEnter = function(self)
    if not self.ej then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(T("ejClick"), 1, 1, 1); GameTooltip:Show()
  end
  rows[i] = r
  return r
end

-- Una opción de la lista desplegada: ícono, nombre (marcado si es del set), cómo se consigue y el %.
local subs = {}
local function sub(i)
  if subs[i] then return subs[i] end
  local U = ns.ui
  local r = CreateFrame("Button", nil, win.child)
  r:SetHeight(SUB_H); r:SetPoint("RIGHT", win.child, "RIGHT", 0, 0)
  r.bgT = U.fill(r, U.C.rowAlt, 0.55)
  r.icon = U.icon(r, 20); r.icon:SetPoint("LEFT", 50, 0)
  r.name = U.font(r, "GameFontHighlightSmall", U.C.text, "LEFT"); r.name:SetPoint("LEFT", 76, 0); r.name:SetWidth(W - 150)
  if r.name.SetWordWrap then r.name:SetWordWrap(false) end
  r.delta = U.font(r, "GameFontHighlightSmall", U.C.text, "RIGHT"); r.delta:SetPoint("RIGHT", -12, 0); r.delta:SetWidth(56)
  r.glow = U.tex(r, "BORDER", U.C.gold, 0.12); r.glow:SetAllPoints(r)
  r.bar = U.tex(r, "ARTWORK", U.C.gold); r.bar:SetWidth(3); r.bar:SetPoint("TOPLEFT", 0, 0); r.bar:SetPoint("BOTTOMLEFT", 0, 0)
  r.worn = U.pill(r); r.worn:SetPoint("RIGHT", -72, 0)
  local function jump(self)
    if ns.ui.share("item", self.icon and self.icon.id or self.id) then return end
    if self.ej then openJournal(self.ej, self) end
  end
  r:SetScript("OnClick", jump); r.icon:SetScript("OnClick", jump)
  r:SetScript("OnEnter", function(self)
    if self.bgT.SetVertexColor then self.bgT:SetVertexColor(U.C.hover[1], U.C.hover[2], U.C.hover[3], 1) end
    if not self.id then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.id) else GameTooltip:SetHyperlink("item:" .. self.id) end
    if self.extra then GameTooltip:AddLine(self.extra, 0.88, 0.69, 0.29, true) end
    GameTooltip:Show()
  end)
  r:SetScript("OnLeave", function(self)
    if self.bgT.SetVertexColor then self.bgT:SetVertexColor(U.C.rowAlt[1], U.C.rowAlt[2], U.C.rowAlt[3], 0.55) end
    GameTooltip:Hide()
  end)
  subs[i] = r
  return r
end
-- Lo que llevás en lugar del BiS, colgado de su fila con un codo.
local worns = {}
local function wornRow(i)
  if worns[i] then return worns[i] end
  local U = ns.ui
  local r = CreateFrame("Button", nil, win.child)
  r:SetPoint("RIGHT", win.child, "RIGHT", 0, 0)
  r.elbowV = U.tex(r, "ARTWORK", U.C.line); r.elbowV:SetWidth(2); r.elbowV:SetPoint("TOPLEFT", 25, 2)
  r.elbowH = U.tex(r, "ARTWORK", U.C.line); r.elbowH:SetSize(16, 2); r.elbowH:SetPoint("TOPLEFT", r.elbowV, "BOTTOMLEFT", 0, 0)
  r.box = CreateFrame("Frame", nil, r); r.box:SetPoint("TOPLEFT", 46, 0); r.box:SetPoint("BOTTOMRIGHT", -10, 5)
  r.bgT = U.fill(r.box, U.C.gold, 0.12)
  r.icon = U.icon(r, 24); r.icon:SetPoint("LEFT", r.box, "LEFT", 5, 0)
  r.cap = U.font(r.box, "GameFontHighlightSmall", U.C.muted, "LEFT")
  r.name = U.font(r.box, "GameFontHighlightSmall", U.C.text, "LEFT"); r.name:SetPoint("BOTTOMLEFT", 36, 3); r.name:SetWidth(W - 200)
  if r.name.SetWordWrap then r.name:SetWordWrap(false); r.cap:SetWordWrap(false) end
  r.tag = U.pill(r.box); r.tag:SetPoint("RIGHT", -8, 0)
  -- El tooltip de la pieza puesta de verdad, con sus encantamientos.
  local function tip(self)
    if not r.inv then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if GameTooltip.SetInventoryItem then GameTooltip:SetInventoryItem("player", r.inv) elseif GameTooltip.SetItemByID then GameTooltip:SetItemByID(r.id) end
    GameTooltip:Show()
  end
  r:SetScript("OnEnter", tip); r.icon:SetScript("OnEnter", tip)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  worns[i] = r
  return r
end
local function fmtDelta(x)
  x = tonumber(x) or 0
  local s = (x == math.floor(x)) and tostring(math.floor(x)) or tostring(x)
  return s
end
-- `w`: lo puesto en el slot (nil: nada); `dl`: el % de esa opción (nil en los sanadores). Devuelve el alto.
local function fillWorn(r, w, dl, twoHand)
  local U = ns.ui
  local opt = w and w.pos
  local c = opt and U.C.gold or U.C.muted
  local h = w and WORN_H or 26
  r.inv, r.id, r.state = w and w.inv, w and w.id, (opt and "opt") or (w and "out") or "none"
  r:SetHeight(h); r.elbowV:SetHeight(math.floor(h / 2))
  for _, t in ipairs({ r.elbowV, r.elbowH }) do if t.SetVertexColor then t:SetVertexColor(c[1], c[2], c[3], opt and 1 or 0.6) end end
  if r.bgT.SetVertexColor then r.bgT:SetVertexColor(c[1], c[2], c[3], opt and 0.12 or 0.07) end
  r.icon:SetShown(w ~= nil); r.name:SetShown(w ~= nil); r.tag:SetShown(w ~= nil)
  r.cap:ClearAllPoints()
  if not w then
    r.cap:SetPoint("LEFT", 8, 0); r.cap:SetText(twoHand and T("worn2H") or T("wornNone"))
    return h
  end
  local name, tex, q = wornInfo(w)
  local qc = qcolor(q)
  r.icon:SetItem(w.id, nil, tex); r.icon.edgeT:SetColor(qc[1], qc[2], qc[3], 1)
  r.cap:SetPoint("TOPLEFT", 36, -4); r.cap:SetText(opt and T("wornOpt") or T("wornOut"))
  r.name:SetText("|cff" .. hex(qc) .. name .. "|r")
  dl = tonumber(dl)
  if not opt then r.tag:Set(T("outTag"), "closed")
  elseif not dl then r.tag:Set(T("tipOpt"):format(opt - 1), "pend")
  elseif dl == 0 then r.tag:Set(T("sameTag"), "ok")
  else r.tag:Set((dl > 0 and "+" or "") .. T("lose"):format(fmtDelta(dl)), dl > 0 and "ok" or "pend") end
  return h
end
-- El resumen de arriba: cuántas BiS y opciones llevás, y una barra con un tramo por slot.
local function drawProgress(states)
  local U = ns.ui
  local n = states and #states or 0
  local w = n > 0 and math.floor((W - 24 - (n - 1) * 3) / n) or 1
  for i, t in ipairs(win.prog) do
    local s = states and states[i]
    t:SetShown(s ~= nil)
    if s then
      local c = (s == "bis" and U.C.green) or (s == "opt" and U.C.gold) or (s == "out" and U.C.muted) or U.C.line
      t:SetWidth(w); t:ClearAllPoints(); t:SetPoint("TOPLEFT", 12 + (i - 1) * (w + 3), win.progY)
      if t.SetVertexColor then t:SetVertexColor(c[1], c[2], c[3], 1) end
    end
  end
  win.progHot:SetShown(states ~= nil)
  if not states then return end
  local bis, opt = 0, 0
  for _, s in ipairs(states) do if s == "bis" then bis = bis + 1 elseif s == "opt" then opt = opt + 1 end end
  local function num(key, x) local t = T(key); return x == 1 and t[1] or t[2]:format(x) end
  local text = "|cff" .. U.HEX.green .. num("progBis", bis) .. "|r · |cff" .. U.HEX.gold .. num("progOpt", opt) .. "|r"
  local rest = n - bis - opt
  if rest > 0 then text = text .. " · |cff" .. U.HEX.muted .. T("progRest"):format(rest) .. "|r" end
  win.summary:SetText(text)
end

-- Nombre de la spec: los datos traen «feral dps» / «beast mastery» (con espacio) y los textos van con guion.
local function specName(s)
  local names, k = T("specs"), tostring(s and s.spec or "")
  return names[k] or names[(k:gsub(" ", "-"))] or k
end

function ns.refreshBis()
  if not win or not win:IsShown() then return end
  local U = ns.ui
  local st = state()
  local tier = st.tier or "T0.5"
  local spec = specByKey(cur.spec) or specByKey(mySpec() or "") or (ns.BIS and ns.BIS.specs[1])
  if not spec then return end
  cur.spec = spec.key
  local cc = U.classColor(spec.cls:upper())
  local view = ns.TBC and cur.view or "bis"
  win.title:SetText(ns.TBC and ns.tbcText("title") or T("title"))
  win.views:Update(view)
  -- Tarjeta de la spec.
  win.heroIcon:SetTexture("Interface\\Icons\\" .. (SPEC_ICON[spec.key] or "INV_Misc_QuestionMark"))
  win.heroEdge:SetColor(cc[1], cc[2], cc[3], 1)
  win.heroName:SetText("|cff" .. hex(cc) .. specName(spec) .. "|r")
  win.heroSub:SetText(T("classes")[spec.cls] .. " · " .. (cur.auto and T("auto") or T("manual")))
  win.mine:SetLabel(T("mine")); win.mine.tip = T("tipMine")
  win.mine:SetShown(not cur.auto)
  local bis, alt = counts(spec, tier)
  win.heroCount:SetText(("|cff%s%d|r |cff%sBiS|r   |cff%s+%d|r"):format(U.HEX.gold, bis, U.HEX.muted, U.HEX.text, alt))
  -- Clases.
  for _, b in ipairs(win.classBtns) do
    local on = b.cls == spec.cls
    b.edgeT:SetColor(on and U.C.gold[1] or U.C.line[1], on and U.C.gold[2] or U.C.line[2], on and U.C.gold[3] or U.C.line[3], 1)
    if b.img.SetDesaturated then b.img:SetDesaturated(not on) end
    b.img:SetAlpha(on and 1 or 0.6)
    b.tipTitle = T("classes")[b.cls]
  end
  -- Specs de la clase.
  local list = specsOf(spec.cls)
  local n = #list
  local bw = math.floor((W - 24 - (n - 1) * 6) / n)
  for i, b in ipairs(win.specBtns) do
    local s = list[i]
    b:SetShown(s ~= nil)
    if s then
      b.key = s.key
      b.fixed = bw; b:SetLabel(specName(s)); b:SetKind(s.key == spec.key and "sel" or nil)
      b.ic:SetTexture("Interface\\Icons\\" .. (SPEC_ICON[s.key] or "INV_Misc_QuestionMark"))
      if b.ic.SetDesaturated then b.ic:SetDesaturated(s.key ~= spec.key) end
      b:ClearAllPoints(); b:SetPoint("TOPLEFT", win, "TOPLEFT", 12 + (i - 1) * (bw + 6), win.specY)
    end
  end
  win.heroCount:SetShown(view == "bis")
  win.bisBody:SetShown(view == "bis")
  win.tbcBody:SetShown(view ~= "bis")
  win.webLabel:SetText(T("web"))
  if view ~= "bis" then
    local extra = ns.tbcDraw(view, spec.key)
    win.web.tip = ns.tbcText("tipWeb")
    win.web:SetText("https://rebirthknights.fun/tbc/" .. view .. "?spec=" .. spec.key .. extra)
    if win.web.SetCursorPosition then win.web:SetCursorPosition(0) end
    return
  end
  -- Tiers con cuántas piezas BiS de cada uno.
  local cnt = {}
  for _, t in ipairs(TIERS) do cnt[t] = (counts(spec, t)) end
  win.tabs:Update(tier, cnt)
  local real = realOn(tier)
  win.real:SetLabel((real and (U.ICON.check or "") .. " " or "") .. T("real"))
  win.real:SetKind(real and "on" or "off")
  win.real.tip = tier == "T1" and T("realT1") or T("realTip")
  win.real:SetAlpha(tier == "T1" and 0.45 or 1)
  -- Resumen del set.
  local setName = nil
  for _, s in ipairs(ns.BIS.sets[spec.cls] and ns.BIS.sets[spec.cls][tier] or {}) do setName = setName and (setName .. " / " .. s[1]) or s[1] end
  if tier == "T1" then win.summary:SetText("|cff" .. U.HEX.amber .. T("t1Note") .. "|r")
  elseif bis + alt == 0 then win.summary:SetText(T("none"):format(tier))
  else win.summary:SetText(T("summary"):format("|cff" .. U.HEX.gold .. bis .. "|r", "|cff" .. U.HEX.text .. alt .. "|r", tier) .. (setName and ("  |cff" .. U.HEX.muted .. "(" .. setName .. ")|r") or "")) end
  -- Lista slot por slot; la de cada slot se despliega con todas las opciones de wowtbc.
  for _, r in ipairs(rows) do r:Hide() end
  for _, r in ipairs(subs) do r:Hide() end
  for _, r in ipairs(worns) do r:Hide() end
  local ph = spec[phaseFor(tier)] or {}
  -- Lo que llevás puesto solo tiene sentido mirando tu clase.
  local _, token = UnitClass("player")
  local worn = token and spec.cls == token:lower() and wornFor(ph) or nil
  local states, nw, has = worn and {} or nil, 0, {}
  for slot, w in pairs(worn or {}) do local g = slot:match("^%a+"); has[(g == "finger" or g == "trinket") and (g .. w.id) or (slot .. w.id)] = true end
  local i, n, y = 0, 0, 0
  for k, slot in ipairs(SLOTS) do
    local ids = ph[k] or {}
    local deltas = ids.d or {}
    local it = item(ids[1])
    if it then
      i = i + 1
      local r = row(i)
      r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -y); r:SetPoint("RIGHT", win.child, "RIGHT", 0, 0)
      y = y + ROW_H
      r:Show()
      r.slot = slot
      local short, long, detail = howText(it)
      r.icon:SetItem(it.id, nil, "Interface\\Icons\\" .. (it.icon or "INV_Misc_QuestionMark"))
      local q = qcolor(it.q)
      r.icon.edgeT:SetColor(q[1], q[2], q[3], 1)
      r.icon.extra = long .. ((how(it) == "drop" and journalAvailable()) and ("\n" .. T("ejClick")) or "")
      r.name:SetText("|cff" .. hex(q) .. it.name .. "|r")
      r.sub:SetText("|cff" .. U.HEX.muted .. T("slots")[slot] .. " ·|r " .. short)
      local drop = how(it) == "drop" and journalAvailable()
      r.ej = drop and it or nil
      r.icon.ej = r.ej
      r.where:SetText((drop and "|TInterface\\Icons\\INV_Misc_Book_09:12:12|t " or "") .. (detail or ""))
      local mine = it.tier == tier
      r.glow:SetShown(mine)
      r.tag:SetShown(mine)
      if mine then r.tag:Set(tier, "pend") end
      local w = worn and worn[slot]
      local on = w and w.pos == 1 or false
      if on then r.glow:Hide() end
      r.wornT:SetShown(on); r.bar:SetShown(on); r.tick:SetShown(on); r.worn:SetShown(on)
      if on then
        r.worn:Set((U.ICON.check or "") .. " " .. T("worn"), "ok")
        r.worn:ClearAllPoints()
        if mine then r.worn:SetPoint("RIGHT", r.tag, "LEFT", -5, 0) else r.worn:SetPoint("TOPRIGHT", -10, -5) end
      end
      r.name:SetWidth(on and (W - (mine and 240 or 195)) or (W - 160))
      if worn then
        states[#states + 1] = on and "bis" or (w and (w.pos and "opt" or "out")) or "none"
        if not on then
          nw = nw + 1
          local o = wornRow(nw)
          o:ClearAllPoints(); o:SetPoint("TOPLEFT", 0, -y); o:SetPoint("RIGHT", win.child, "RIGHT", 0, 0)
          y = y + fillWorn(o, w, w and w.pos and deltas[w.pos], slot == "off hand" and twoHanded(worn.weapon))
          o.slot = slot
          o:Show()
        end
      end
      local open = cur.open[slot]
      local others = #ids - 1
      r.more:SetShown(others > 0)
      r.more:SetLabel(T("opts"):format(others) .. " " .. (open and U.ICON.down or U.ICON.play))
      r.more:SetKind(open and "on" or nil)
      r.more.tip = T("optsTip")
      if open then
        for a = 2, #ids do
          local ai = item(ids[a])
          if ai then
            n = n + 1
            local o = sub(n)
            o:ClearAllPoints(); o:SetPoint("TOPLEFT", 0, -y); o:SetPoint("RIGHT", win.child, "RIGHT", 0, 0)
            y = y + SUB_H
            o:Show()
            o.id = ai.id
            o.icon:SetItem(ai.id, nil, "Interface\\Icons\\" .. (ai.icon or "INV_Misc_QuestionMark"))
            local aq = qcolor(ai.q); o.icon.edgeT:SetColor(aq[1], aq[2], aq[3], 1)
            local aShort, aLong = howText(ai)
            local setTag = (ai.tier == tier) and (" |cff" .. U.HEX.gold .. "[" .. tier .. "]|r") or ""
            o.name:SetText("|cff" .. U.HEX.muted .. (a - 1) .. ".|r |cff" .. hex(aq) .. ai.name .. "|r" .. setTag .. "  |cff" .. U.HEX.muted .. aShort .. "|r")
            -- El % que se pierde frente al BiS (0: empata con el BiS). Sin dato (los sanadores en wowtbc): «—».
            local dl = tonumber(deltas[a])
            if dl == nil then o.delta:SetText("|cff" .. U.HEX.muted .. "—|r")
            elseif dl == 0 then o.delta:SetText("|cff" .. U.HEX.gold .. T("bisMark") .. "|r")
            else
              local col = (dl >= -1) and U.HEX.green or ((dl >= -3) and U.HEX.amber or U.HEX.red)
              o.delta:SetText("|cff" .. col .. T("lose"):format(fmtDelta(dl)) .. "|r")
            end
            o.deltaValue = dl
            local using = has[(slot:match("^finger") or slot:match("^trinket") or slot) .. ai.id] or false
            o.glow:SetShown(using); o.bar:SetShown(using); o.worn:SetShown(using)
            if using then o.worn:Set(T("wornTag"), "pend") end
            o.name:SetWidth(using and (W - 225) or (W - 150))
            local adrop = how(ai) == "drop" and journalAvailable()
            o.ej = adrop and ai or nil
            o.icon.ej = o.ej
            o.extra = aLong .. (dl == nil and ("\n" .. T("noDelta")) or "") .. (adrop and ("\n" .. T("ejClick")) or "")
            o.icon.extra = o.extra
          end
        end
      end
    end
  end
  win.child:SetHeight(math.max(1, y))
  win.progHot.tip = win.summary:GetText()
  drawProgress(states)
  win.web.tip = T("tipWeb")
  win.web:SetText("https://rebirthknights.fun/tbc/bis?spec=" .. spec.key .. "&tier=" .. tier)
  if win.web.SetCursorPosition then win.web:SetCursorPosition(0) end
end

local function pick(key, auto)
  cur.spec, cur.auto = key, auto and true or false
  local _, token = UnitClass("player")
  local sp = specByKey(key)
  if sp and token and sp.cls == token:lower() then -- se recuerda solo si es de tu clase
    local st = state(); st.last = st.last or {}; st.last[charKey()] = key; ns._bis.resetTipCache()
  end
  ns.refreshBis()
end

local function create()
  local U = ns.ui
  win = U.window("RebirthTrackBisFrame", W, H, T("title"), { point = { "CENTER", 0, 0 } })
  U.scalable(win, "bis")
  win.views = ns.tbcTabs(win, win.top, W, function(key) if ns.TBC then cur.view = key; ns.refreshBis() end end)
  local y = win.top - 46
  -- Tarjeta: ícono grande de la spec, nombre en el color de la clase y cuántas piezas del tier.
  local hero = CreateFrame("Frame", nil, win)
  hero:SetPoint("TOPLEFT", 12, y); hero:SetPoint("TOPRIGHT", -12, y); hero:SetHeight(60)
  U.fill(hero, U.C.sub, 1); U.edge(hero, U.C.line, 1)
  local ib = CreateFrame("Frame", nil, hero); ib:SetSize(48, 48); ib:SetPoint("LEFT", 6, 0)
  win.heroIcon = ib:CreateTexture(nil, "ARTWORK"); win.heroIcon:SetPoint("TOPLEFT", 2, -2); win.heroIcon:SetPoint("BOTTOMRIGHT", -2, 2)
  if win.heroIcon.SetTexCoord then win.heroIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
  win.heroEdge = U.edge(ib, U.C.gold, 1, "OVERLAY")
  win.heroName = U.font(hero, "GameFontNormalLarge", U.C.text, "LEFT"); win.heroName:SetPoint("TOPLEFT", 64, -12)
  win.heroSub = U.font(hero, "GameFontHighlightSmall", U.C.muted, "LEFT"); win.heroSub:SetPoint("BOTTOMLEFT", 64, 12)
  win.heroCount = U.font(hero, "GameFontNormal", U.C.text, "RIGHT"); win.heroCount:SetPoint("TOPRIGHT", -10, -12)
  win.mine = U.button(hero, T("mine"), nil, function() local k, f = mySpec(); pick(k, f) end, { h = 18 })
  win.mine:SetPoint("BOTTOMRIGHT", -8, 8)
  y = y - 70
  -- Emblemas de las 9 clases.
  win.classBtns = {}
  local cs = 40
  local gap = math.floor((W - 24 - #CLASSES * cs) / (#CLASSES - 1))
  for i, cls in ipairs(CLASSES) do
    local b = CreateFrame("Button", nil, win)
    b:SetSize(cs, cs); b:SetPoint("TOPLEFT", 12 + (i - 1) * (cs + gap), y)
    U.fill(b, U.C.input, 1)
    b.img = b:CreateTexture(nil, "ARTWORK"); b.img:SetPoint("TOPLEFT", 3, -3); b.img:SetPoint("BOTTOMRIGHT", -3, 3)
    classTexture(b.img, cls)
    b.edgeT = U.edge(b, U.C.line, 1, "OVERLAY")
    b.cls = cls
    b.text = cls -- (para las pruebas)
    b:SetScript("OnClick", function(self)
      local own, found = mySpec()
      local first = specsOf(self.cls)[1]
      if own and own:match("%-" .. self.cls .. "$") then pick(own, found) elseif first then pick(first.key, false) end
    end)
    b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(self.tipTitle or "", 1, 1, 1); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    win.classBtns[i] = b
  end
  y = y - cs - 8
  -- Ramas de la clase (hasta 4), con su ícono.
  win.specY = y
  win.specBtns = {}
  for i = 1, 4 do
    local b = U.button(win, "", nil, function(self) pick(self.key, self.key == detectSpec()) end, { h = 30, w = 100 })
    b.ic = b:CreateTexture(nil, "ARTWORK"); b.ic:SetSize(22, 22); b.ic:SetPoint("LEFT", 5, 0)
    if b.ic.SetTexCoord then b.ic:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    b.fs:ClearAllPoints(); b.fs:SetPoint("LEFT", 32, 0); b.fs:SetPoint("RIGHT", -4, 0)
    if b.fs.SetJustifyH then b.fs:SetJustifyH("LEFT") end
    if b.fs.SetWordWrap then b.fs:SetWordWrap(false) end
    win.specBtns[i] = b
  end
  y = y - 38
  -- Lo propio del BiS va en su marco: se esconde entero al pasar a Talentos o Rotación.
  local ft = U.footer(win, 36)
  win.tbcBody = ns.tbcCreate(win, ft, y, W)
  win.bisBody = CreateFrame("Frame", nil, win)
  win.bisBody:SetPoint("TOPLEFT", 0, 0); win.bisBody:SetPoint("BOTTOMRIGHT", 0, 0)
  -- T0 / T0.5 / T1.
  local list = {}
  for _, t in ipairs(TIERS) do list[#list + 1] = { t, t } end
  win.tabs = U.tabs(win.bisBody, y, list, function(key) state().tier = key; ns.refreshBis() end)
  -- Modo realista, a la derecha de los tiers.
  win.real = U.button(win.tabs, "", nil, function()
    local tier = state().tier or "T0.5"
    if tier == "T1" then return end
    state().real = not realOn(tier); ns.refreshBis()
  end, { h = 22 })
  win.real:SetPoint("RIGHT", -8, 0)
  y = y - 30
  win.summary = U.font(win.bisBody, "GameFontHighlightSmall", U.C.text, "LEFT")
  win.summary:SetPoint("TOPLEFT", 12, y - 6); win.summary:SetPoint("RIGHT", -12, 0)
  if win.summary.SetWordWrap then win.summary:SetWordWrap(true) end
  -- Con tu clase, ahí van lo que llevás puesto y su barra; el resumen del set queda en el tooltip.
  win.prog, win.progY = {}, y - 23
  for i = 1, #SLOTS do local t = U.tex(win.bisBody, "ARTWORK", U.C.line); t:SetHeight(4); win.prog[i] = t end
  win.progHot = CreateFrame("Button", nil, win.bisBody)
  win.progHot:SetPoint("TOPLEFT", 12, y); win.progHot:SetPoint("RIGHT", -12, 0); win.progHot:SetHeight(32)
  win.progHot:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(self.tip or "", 1, 1, 1, true); GameTooltip:Show() end)
  win.progHot:SetScript("OnLeave", function() GameTooltip:Hide() end)
  y = y - 32
  U.hline(win.bisBody, y)
  -- La lista.
  local scroll = CreateFrame("ScrollFrame", "RebirthTrackBisScroll", win.bisBody)
  scroll:SetPoint("TOPLEFT", 1, y - 1); scroll:SetPoint("BOTTOMRIGHT", ft, "TOPRIGHT", 0, 0)
  win.child = CreateFrame("Frame", nil, scroll); win.child:SetSize(W - 2, 1)
  scroll:SetScrollChild(win.child)
  if scroll.EnableMouseWheel then scroll:EnableMouseWheel(true) end
  scroll:SetScript("OnMouseWheel", function(self, delta)
    local max = (self.GetVerticalScrollRange and self:GetVerticalScrollRange()) or 0
    local now = (self.GetVerticalScroll and self:GetVerticalScroll()) or 0
    self:SetVerticalScroll(math.max(0, math.min(max, now - (delta or 0) * ROW_H * 2)))
  end)
  -- Pie: el link a la web, para copiar (con el Excel y los materiales de lo que se fabrica).
  win.webLabel = U.font(ft, "GameFontHighlightSmall", U.C.muted, "LEFT"); win.webLabel:SetPoint("LEFT", 12, 0)
  win.web = U.input(ft, W - 130, 22)
  win.web:SetPoint("RIGHT", -24, 0)
  win.web:SetScript("OnEditFocusGained", function(self) if self.HighlightText then self:HighlightText() end end)
  win.web:SetScript("OnTextChanged", function(self, user) if user then ns.refreshBis() end end) -- no se edita
  win.web:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(self.tip or "", 1, 1, 1, true); GameTooltip:Show() end)
  win.web:SetScript("OnLeave", function() GameTooltip:Hide() end)
  win:Hide() -- (en WoW un marco nuevo arranca visible)
  win:SetScript("OnShow", ns.refreshBis)
end

-- /rt bis, /rt talentos, /rt rotacion y el submenú TBC: abre esa vista (con tu spec); si ya está a la
-- vista, la cierra (`stay`: no la cierra).
function ns.openTbc(view, stay)
  if win and win:IsShown() and ns.TBC and (cur.view ~= view or stay) then
    cur.view = view; ns.refreshBis()
    if win.Raise then win:Raise() end
    return
  end
  if not (win and win:IsShown()) then
    if view ~= "bis" and isForever() and not ns.TBC then (ns.say or print)(ns.tbcText("noData")); return end
    cur.view = view
  end
  ns.openBis()
end
function ns.openBis(arg)
  local say = ns.say or print
  if arg == "diag" then -- /rt bis diag: qué spec detecta y con qué
    local ok, bought = pcall(traitSpells)
    local n = 0
    for _ in pairs(ok and bought or {}) do n = n + 1 end
    local found = detectSpec()
    local key = mySpec()
    say(("bis diag · detectada: %s · abre con: %s · nodos C_Traits comprados: %d · IsPlayerSpell: %s · GetTalentInfo: %s · guía de mazmorras: %s")
      :format(tostring(found), tostring(key), n, IsPlayerSpell and "sí" or "no", GetTalentInfo and "sí" or "no",
        ejAvailable() and (#ejInstances() .. " instancias") or "no"))
    -- Puntaje de cada spec de tu clase: qué talentos firma se ven (para saber por qué no detecta).
    local _, token = UnitClass("player")
    for _, s in ipairs(specsOf((token or ""):lower())) do
      local hit, score = {}, 0
      for id, w in pairs(SIGNATURE[s.key] or {}) do
        local k = knows(id, ok and bought or {})
        if k then score = score + w end
        hit[#hit + 1] = id .. (k and "+" or "-")
      end
      table.sort(hit)
      say(("bis diag · %s: %d (%s)"):format(s.key, score, table.concat(hit, " ")))
    end
    say("bis diag · DungeonJournal: " .. (djAvailable() and "sí" or "no"))
    if type(ForeverDungeonJournal_NS) == "table" then
      local fns = {}
      for k, v in pairs(ForeverDungeonJournal_NS) do if type(v) == "function" then fns[#fns + 1] = tostring(k) end end
      table.sort(fns)
      say("bis diag · DJ funciones: " .. table.concat(fns, ", "))
    end
    return
  end
  if not isForever() then say(T("onlyForever")); return end
  if not ns.BIS then say(T("noData")); return end
  if not win then create() end
  if win:IsShown() then win:Hide(); return end
  local key, found = mySpec()
  cur.spec, cur.auto = key, found
  win:Show()
  ns.refreshBis()
end

-- ── Tooltip: en qué listas de BiS de tier está el ítem ──────────────────────────────────────
-- Igual que la lista desplegada: «BiS» si es el primero; si no, «Opción N» y el % que se pierde.
-- Por tier (con la lista que usa cada tier, realista o no) y por clase - spec: primero tu spec, después tu
-- clase y después las demás, empezando por las que lo tienen de BiS.
local TIP_MAX = 6
local function rankText(a, dl)
  local U = ns.ui
  if a == 1 then return "|cff" .. U.HEX.gold .. T("bisMark") .. "|r" end
  local s = "|cff" .. U.HEX.text .. T("tipOpt"):format(a - 1) .. "|r"
  dl = tonumber(dl)
  if dl == 0 then return s .. " |cff" .. U.HEX.gold .. T("bisMark") .. "|r" end
  if dl then
    local col = (dl >= -1) and U.HEX.green or ((dl >= -3) and U.HEX.amber or U.HEX.red)
    return s .. " |cff" .. col .. T("lose"):format(fmtDelta(dl)) .. "|r"
  end
  return s
end
-- Tu spec para ordenar el tooltip. Mirarla recorre todo el árbol de talentos: se vuelve a mirar al cambiar
-- los talentos (eventos, abajo) y, por las dudas, cada minuto.
local mineCache = { at = -100 }
local function mySpecCached()
  local now = (GetTime and GetTime()) or 0
  if now - mineCache.at > 60 then mineCache.at, mineCache.key = now, mySpec() end
  return mineCache.key
end
-- Índice ítem → { [orden de la spec] = { [lista] = { a, d } } } con el mejor puesto en cada lista. Los datos
-- no cambian: se arma una vez, en lugar de recorrer las 30 specs en cada redibujado.
local tipIndex
local function indexOf(id)
  if not tipIndex or tipIndex.src ~= ns.BIS then
    local map = {}
    for order, s in ipairs(ns.BIS.specs) do
      for _, ph in ipairs({ "real", "pre", "t1" }) do
        for _, ids in ipairs(s[ph] or {}) do
          for a, x in ipairs(ids) do
            local m = map[x]; if not m then m = {}; map[x] = m end
            local o = m[order]; if not o then o = {}; m[order] = o end
            if not o[ph] or a < o[ph].a then o[ph] = { a = a, d = ids.d and ids.d[a] } end
          end
        end
      end
    end
    tipIndex = { src = ns.BIS, map = map }
  end
  return tipIndex.map[id]
end
-- Las líneas ya armadas de los últimos ítems: valen mientras no cambie el idioma, el modo realista, tu clase
-- ni tu spec.
local tipLines, tipKey, tipN = {}, nil, 0
local function tooltipLines(id)
  id = tonumber(id)
  if not id or not isForever() or not ns.BIS or not ns.BIS.items[id] then return {} end
  local _, token = UnitClass("player")
  local myCls, myKey = (token or ""):lower(), mySpecCached()
  local k = table.concat({ ns.lang and ns.lang() or "es", tostring(state().real), myCls, tostring(myKey) }, "|")
  if k ~= tipKey or tipN > 200 then tipLines, tipKey, tipN = {}, k, 0 end
  if tipLines[id] then return tipLines[id] end
  local out, found, idx = {}, {}, indexOf(id) or {}
  tipLines[id], tipN = out, tipN + 1
  for order, s in ipairs(ns.BIS.specs) do
    local parts, at = {}, idx[order]
    for _, tier in ipairs(at and TIERS or {}) do
      local ph = phaseFor(tier)
      local hit = at[ph]
      if hit then
        local last = parts[#parts]
        if last and last.ph == ph then last.tier = last.tier .. "/" .. tier -- misma lista: «T0/T0.5»
        else parts[#parts + 1] = { tier = tier, ph = ph, a = hit.a, txt = rankText(hit.a, hit.d) } end
      end
    end
    if #parts > 0 then
      local rank = (s.key == myKey and 0) or (s.cls == myCls and 1) or 2
      local top = 99
      for _, p in ipairs(parts) do if p.a < top then top = p.a end end
      found[#found + 1] = { s = s, parts = parts, rank = rank, top = top, order = order }
    end
  end
  table.sort(found, function(a, b) 
    if a.rank ~= b.rank then return a.rank < b.rank end
    if a.rank == 2 and a.top ~= b.top then return a.top < b.top end -- las otras clases: primero donde es BiS
    return a.order < b.order
  end)
  local U = ns.ui
  for i, f in ipairs(found) do
    if i > TIP_MAX then out[#out + 1] = { left = "|cff" .. U.HEX.muted .. T("tipMore"):format(#found - TIP_MAX) .. "|r" }; break end
    local cc = U.classColor(f.s.cls:upper())
    local right = {}
    for _, p in ipairs(f.parts) do right[#right + 1] = "|cff" .. U.HEX.muted .. p.tier .. "|r " .. p.txt end
    out[#out + 1] = { left = "|cff" .. hex(cc) .. T("classes")[f.s.cls] .. " - " .. specName(f.s) .. "|r", right = table.concat(right, "  "), mine = f.rank == 0 }
  end
  return out
end
local function addTooltip(tt, id, redraw) -- redraw: solo en los clientes viejos (con TooltipDataProcessor, Show() lo llama el juego)
  if not tt or not tt.AddLine then return end
  local lines = tooltipLines(id)
  if #lines == 0 then return end
  local g = ns.ui.C.gold
  tt:AddLine(" ")
  tt:AddLine(T("tipHead"), g[1], g[2], g[3])
  for _, l in ipairs(lines) do
    if l.right and tt.AddDoubleLine then tt:AddDoubleLine(l.left, l.right, 1, 1, 1, 1, 1, 1)
    else tt:AddLine(l.left .. (l.right and ("  " .. l.right) or ""), 1, 1, 1, true) end
  end
  if redraw and tt.Show then tt:Show() end
end
local tipHooked = false
local function hookTooltips()
  if tipHooked then return end
  tipHooked = true
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt, data) if data and data.id then pcall(addTooltip, tt, data.id) end end)
    return
  end
  for _, tt in ipairs({ GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }) do
    if tt and tt.HookScript then
      pcall(tt.HookScript, tt, "OnTooltipSetItem", function(self)
        local _, link = self:GetItem()
        local id = link and tonumber(link:match("item:(%d+)"))
        if id then pcall(addTooltip, self, id, true) end
      end)
    end
  end
end
do
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_LOGIN")
  f:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
  -- (no todos los clientes tienen todos estos eventos)
  local TALENTS = { PLAYER_TALENT_UPDATE = true, ACTIVE_TALENT_GROUP_CHANGED = true, CHARACTER_POINTS_CHANGED = true, TRAIT_CONFIG_UPDATED = true, PLAYER_SPECIALIZATION_CHANGED = true }
  for e in pairs(TALENTS) do pcall(f.RegisterEvent, f, e) end
  -- Cambiar de equipo redibuja la lista (una sola vez, aunque se cambie un conjunto entero).
  local pending = false
  f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then pcall(hookTooltips); return end
    if TALENTS[event] then mineCache.at = -100; return end
    if pending or not (win and win:IsShown() and cur.view == "bis") then return end
    pending = true
    C_Timer.After(0.2, function() pending = false; ns.refreshBis() end)
  end)
end

-- Para las pruebas.
-- «Sombra · Sacerdote» y la clase de una spec, en el idioma del addon (el ranking de Tbc.lua).
function ns.bisSpecLabel(key)
  local s = specByKey(key)
  if not s then return key, nil end
  return specName(s) .. " · " .. (T("classes")[s.cls] or s.cls), s.cls
end
ns._bis = { openJournal = openJournal, ejFind = ejFind, resetJournal = function() ejCache = nil end, window = function() return win end, rows = function() return rows end, subs = function() return subs end, worns = function() return worns end, wornFor = wornFor, mySpec = mySpec, detectSpec = detectSpec, how = how, howText = howText, counts = counts, item = item, cur = cur, phaseFor = function(t) return phaseFor(t) end, realOn = realOn, state = state, tooltipLines = tooltipLines, addTooltip = addTooltip, hookTooltips = hookTooltips, resetHook = function() tipHooked = false end, resetTipCache = function() mineCache.at = -100 end }
