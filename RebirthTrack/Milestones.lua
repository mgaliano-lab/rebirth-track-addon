local ADDON, ns = ...

-- ── Logros de la guild: nivel máximo y profesión al tope ────────────────────────────────────
-- Cuando el personaje propio llega al nivel máximo (60 en Classic y WoW Forever) o sube una
-- profesión al tope (300), lo anuncia por el canal de addons de la guild (RTK1) y todos los que
-- están conectados con el addon ven un aviso grande en el centro de la pantalla, como los de los
-- campos de batalla, con sonido y una línea en el chat. No se puede apagar.
--
-- Por el canal: "M;l;nivel;Nombre Apellido" y "M;p;habilidad;Nombre Apellido;clave de la profesión"
-- (claves como en Professions.lua y shared/professions.ts: blacksmithing, alchemy…).
--
-- Para no avisar dos veces ni avisar lo que ya se tenía al instalar el addon, por personaje se guarda
-- en RebirthTrackDB.milestones[guid] lo último visto: { l = true (ya era máximo), p = { clave = nivel } }.
-- La primera lectura de cada profesión solo se anota; se avisa al cruzar el tope desde abajo.

local PROFS = {
  { key = "alchemy", line = 171, es = "Alquimia", en = "Alchemy", icon = "Trade_Alchemy" },
  { key = "blacksmithing", line = 164, es = "Herrería", en = "Blacksmithing", icon = "Trade_BlackSmithing" },
  { key = "enchanting", line = 333, es = "Encantamiento", en = "Enchanting", icon = "Trade_Engraving" },
  { key = "engineering", line = 202, es = "Ingeniería", en = "Engineering", icon = "Trade_Engineering" },
  { key = "leatherworking", line = 165, es = "Peletería", en = "Leatherworking", icon = "INV_Misc_ArmorKit_17" },
  { key = "tailoring", line = 197, es = "Sastrería", en = "Tailoring", icon = "Trade_Tailoring", aliases = { "Costura" } },
  { key = "jewelcrafting", line = 755, es = "Joyería", en = "Jewelcrafting", icon = "INV_Misc_Gem_01" },
  { key = "inscription", line = 773, es = "Inscripción", en = "Inscription", icon = "INV_Inscription_Tradeskill01" },
  { key = "mining", line = 186, es = "Minería", en = "Mining", icon = "Trade_Mining" },
  { key = "herbalism", line = 182, es = "Herboristería", en = "Herbalism", icon = "Spell_Nature_NatureTouchGrow", aliases = { "Herbalismo" } },
  { key = "skinning", line = 393, es = "Desuello", en = "Skinning", icon = "INV_Misc_Pelt_Wolf_01", aliases = { "Desollar" } },
  { key = "cooking", line = 185, es = "Cocina", en = "Cooking", icon = "INV_Misc_Food_15" },
  { key = "firstaid", line = 129, es = "Primeros auxilios", en = "First Aid", icon = "Spell_Holy_SealOfSacrifice" },
  { key = "fishing", line = 356, es = "Pesca", en = "Fishing", icon = "Trade_Fishing" },
}
local BY_KEY, BY_LINE, BY_NAME = {}, {}, {}
for _, p in ipairs(PROFS) do
  BY_KEY[p.key], BY_LINE[p.line] = p, p
  BY_NAME[p.es:lower()], BY_NAME[p.en:lower()] = p, p
  for _, n in ipairs(p.aliases or {}) do BY_NAME[n:lower()] = p end
end

local TEXTS = {
  es = { level = "%s llegó a nivel %d", prof = "%s llegó a %d en %s", test = "[Prueba] ",
    testSent = "prueba de alerta mandada a la guild.", testDenied = "la prueba de alerta es solo para el GM y Baldor Dwimorberg.",
    testNoGuild = "no estás en una guild: la prueba se ve solo acá." },
  en = { level = "%s reached level %d", prof = "%s reached %d in %s", test = "[Test] ",
    testSent = "test alert sent to the guild.", testDenied = "the test alert is only for the GM and Baldor Dwimorberg.",
    testNoGuild = "you're not in a guild: the test only shows here." },
}
local function T(key) local l = ns.lang and ns.lang() or "es"; return (TEXTS[l] or TEXTS.es)[key] or TEXTS.es[key] end
local function profName(p) return (ns.lang and ns.lang() == "en") and p.en or p.es end

-- Nivel máximo del juego y tope de las profesiones a ese nivel. Retail (habilidades por expansión,
-- sin un tope común) no avisa profesiones.
local PROF_TOP = { [60] = 300, [70] = 375, [80] = 450, [85] = 525 }
-- WoW Forever (y Classic Era) llegan a 60, pero Forever corre sobre el motor de Retail y
-- GetMaxPlayerLevel() podría devolver el máximo de Retail (90): ahí nunca avisaría. Fijo por juego.
local CAP = { [18] = 60, [2] = 60 }
local RETAIL = WOW_PROJECT_ID == (WOW_PROJECT_MAINLINE or 1)
local function maxLevel()
  local fixed = CAP[WOW_PROJECT_ID or 0]
  if fixed then return fixed end
  local m = (GetMaxPlayerLevel and GetMaxPlayerLevel()) or MAX_PLAYER_LEVEL
  return tonumber(m) or 60
end
local function profTop() if RETAIL then return nil end return PROF_TOP[maxLevel()] end

local function clean(s) return (tostring(s or ""):gsub("[|;\n\"]", " "):gsub("^%s+", ""):gsub("%s+$", "")) end
local function short(n) return (tostring(n or ""):gsub("%-[^%s]*$", ""):gsub("^%s+", ""):gsub("%s+$", "")) end
-- En Forever el personaje es «Nombre Apellido» y el aviso lo muestra siempre completo. GetUnitName
-- puede dar solo el nombre: entonces el apellido sale de la lista de la guild (mismo GUID), que trae
-- «Nombre Apellido». En Classic queda el nombre.
local function myName()
  local n = short((GetUnitName and GetUnitName("player", true)) or UnitName("player"))
  if not n:find(" ", 1, true) then
    local guid = UnitGUID and UnitGUID("player")
    if guid and IsInGuild and IsInGuild() and GetGuildRosterInfo then
      for i = 1, (GetNumGuildMembers and GetNumGuildMembers()) or 0 do
        local rn, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, g = GetGuildRosterInfo(i)
        if g == guid then
          local f = short(rn)
          if f:find(" ", 1, true) then n = f end
          break
        end
      end
    end
  end
  return clean(n)
end
ns.milestoneName = myName

local function state()
  local d = ns.db()
  d.milestones = d.milestones or {}
  local key = UnitGUID and UnitGUID("player") or myName()
  if not key or key == "" then return nil end
  d.milestones[key] = d.milestones[key] or { p = {} }
  d.milestones[key].p = d.milestones[key].p or {}
  return d.milestones[key]
end

-- Profesiones del personaje: { [clave] = nivel }. Como en Collect.lua: Classic, la lista de habilidades
-- (por nombre, solo las profesiones: las armas también llegan a 300); Forever y los clientes nuevos no
-- tienen GetSkillLineInfo: ahí salen de GetProfessions (por la línea de habilidad, sin depender del idioma).
local function readProfessions()
  local out = {}
  if GetNumSkillLines and GetSkillLineInfo then
    for i = 1, GetNumSkillLines() or 0 do
      local name, header, _, rank = GetSkillLineInfo(i)
      local p = name and not header and BY_NAME[tostring(name):lower()]
      if p and tonumber(rank) then out[p.key] = tonumber(rank) end
    end
  elseif GetProfessions and GetProfessionInfo then
    local list = { GetProfessions() }
    for i = 1, 6 do
      if list[i] then
        local name, _, rank, _, _, _, line = GetProfessionInfo(list[i])
        local p = (line and BY_LINE[line]) or (name and BY_NAME[tostring(name):lower()])
        if p and tonumber(rank) then out[p.key] = tonumber(rank) end
      end
    end
  end
  return out
end

-- El nivel en cada profesión por su línea de habilidad ({ [171] = 225 }): lo usa la guía de profesiones (Tbc.lua).
ns.myProfessionRanks = function()
  local out = {}
  for k, v in pairs(readProfessions()) do out[BY_KEY[k].line] = v end
  return out
end

-- ── Aviso en pantalla ───────────────────────────────────────────────────────────────────────
-- WoW no dibuja emojis (salen cuadrados): el festejo va con íconos del juego.
local STAR = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:0|t"
local function icon(p) return p and ("|TInterface\\Icons\\" .. p.icon .. ":0|t") or STAR end
local GOLD = { r = 1, g = 0.82, b = 0 }

local recent = {} -- mismo logro repetido (llega dos veces, o el propio): un solo aviso
local function show(kind, value, who, p, test)
  local id = kind .. ";" .. value .. ";" .. who .. ";" .. (p and p.key or "")
  local now = GetTime and GetTime() or time()
  if not test then
    if recent[id] and now - recent[id] < 600 then return false end
    recent[id] = now
  end
  local text = (test and T("test") or "") .. (kind == "l" and T("level"):format(who, value) or T("prof"):format(who, value, profName(p)))
  local banner = STAR .. " " .. icon(kind == "p" and p or nil) .. " " .. text .. " " .. STAR
  local frame = RaidBossEmoteFrame or RaidWarningFrame
  if frame and RaidNotice_AddMessage then
    local info = ChatTypeInfo and ChatTypeInfo["RAID_BOSS_EMOTE"] or GOLD
    pcall(RaidNotice_AddMessage, frame, banner, info, 6)
  elseif UIErrorsFrame and UIErrorsFrame.AddMessage then
    UIErrorsFrame:AddMessage(banner, GOLD.r, GOLD.g, GOLD.b)
  end
  if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959, "Master") end
  if ns.say then ns.say("|cffffd100" .. text .. "|r") end
  ns.lastMilestone = text
  return true
end

local function announce(kind, value, p)
  local who = myName()
  if who == "" then return end
  show(kind, value, who, p)
  if ns.send then
    ns.send(kind == "l" and ("M;l;%d;%s"):format(value, who) or ("M;p;%d;%s;%s"):format(value, who, p.key))
  end
end

-- ── Prueba de alerta (/rt alerta) ───────────────────────────────────────────────────────────
-- Solo el GM (rango 0 de la guild) y Baldor Dwimorberg pueden mandarla; los que la reciben también
-- lo comprueban, así nadie más dispara avisos en la pantalla de todos. Por el canal:
-- "M;t;l;nivel;Nombre Apellido" o "M;t;p;habilidad;Nombre Apellido;clave". Se ve con «[Prueba]».
local TESTERS = { ["baldor dwimorberg"] = true }
local function nameKey(n) return (short(n):lower():gsub("%s+", " ")) end
local function guildRank(name)
  if not IsInGuild or not IsInGuild() then return nil end
  local want = nameKey(name)
  if want == nameKey(myName()) and GetGuildInfo then
    local _, _, r = GetGuildInfo("player")
    if tonumber(r) then return tonumber(r) end
  end
  for i = 1, (GetNumGuildMembers and GetNumGuildMembers()) or 0 do
    local n, _, r = GetGuildRosterInfo(i)
    if n and nameKey(n) == want then return tonumber(r) end
  end
  return nil
end
local function canTest(name) return TESTERS[nameKey(name)] == true or guildRank(name) == 0 end
ns.canTestMilestone = function() return canTest(myName()) end

local function testAlert(arg)
  local who = myName()
  if not canTest(who) then if ns.say then ns.say(T("testDenied")) end; return false end
  local isProf = tostring(arg or ""):lower():match("^prof") ~= nil
  local p = isProf and BY_KEY.blacksmithing or nil
  local value = isProf and (profTop() or 300) or maxLevel()
  show(isProf and "p" or "l", value, who, p, true)
  if ns.send and IsInGuild and IsInGuild() then
    ns.send(isProf and ("M;t;p;%d;%s;%s"):format(value, who, p.key) or ("M;t;l;%d;%s"):format(value, who))
    if ns.say then ns.say(T("testSent")) end
  elseif ns.say then ns.say(T("testNoGuild")) end
  return true
end
ns.milestoneTest = testAlert

-- Llega de otro de la guild.
local function onMilestone(rest, sender)
  rest = tostring(rest or "")
  local test = rest:match("^t;(.*)$")
  if test then rest = test end
  local kind, value, who, key = rest:match("^([lp]);(%d+);([^;]+);?([%w]*)$")
  value = tonumber(value)
  if not kind or not value or clean(who) == "" then return end
  -- El juego devuelve los mensajes propios por el canal de la guild. En Forever el remitente llega
  -- como «Nombre Apellido» y el filtro general (contra UnitName, solo el nombre) no lo reconoce:
  -- el aviso propio ya se mostró al mandarlo, así que el eco se descarta acá.
  if nameKey(who) == nameKey(myName()) then return end
  if test then
    -- Una prueba vale si la manda quien dice ser (mismo nombre de pila) y puede mandarla.
    local first = function(n) return (short(n):match("^(%S+)") or ""):lower() end
    if not canTest(who) or (sender and sender ~= "" and first(sender) ~= first(who)) then return end
  end
  if kind == "l" then
    if value < 10 or value > 200 then return end
    show("l", value, clean(who), nil, test ~= nil)
  else
    local p = BY_KEY[key]
    if not p or value < 1 or value > 1000 then return end
    show("p", value, clean(who), p, test ~= nil)
  end
end
ns.onComm = ns.onComm or {}
ns.onComm.M = onMilestone

-- ── Detección en el personaje propio ────────────────────────────────────────────────────────
local function checkLevel(level)
  local st = state()
  if not st then return end
  level = tonumber(level) or (UnitLevel and UnitLevel("player")) or 0
  if level < maxLevel() then st.l = nil; return end
  if st.l then return end
  st.l = true
  if st.seen then announce("l", level) end -- si ya lo era al instalar el addon, no se avisa
end

local function checkProfessions()
  local st, top = state(), profTop()
  if not st or not top then return end
  for key, rank in pairs(readProfessions()) do
    local prev = st.p[key]
    if prev and prev < top and rank >= top then announce("p", top, BY_KEY[key]) end
    st.p[key] = rank
  end
end

local pending = false
local function soon()
  if pending then return end
  pending = true
  C_Timer.After(1, function() pending = false; pcall(checkProfessions) end)
end

local f = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_LEVEL_UP", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL", "TRADE_SKILL_SHOW" }) do f:RegisterEvent(e) end
f:SetScript("OnEvent", function(_, event, arg1)
  if event == "PLAYER_LOGIN" then
    -- Primera foto: lo que ya se tenía queda anotado sin aviso.
    C_Timer.After(5, function()
      local st = state()
      if not st then return end
      pcall(checkLevel)
      pcall(checkProfessions)
      st.seen = true
    end)
  elseif event == "PLAYER_LEVEL_UP" then
    checkLevel(arg1)
  else
    soon()
  end
end)

ns._milestones = { onMilestone = onMilestone, checkLevel = checkLevel, checkProfessions = checkProfessions,
  readProfessions = readProfessions, state = state, recent = recent, profTop = profTop, testAlert = testAlert, canTest = canTest }
