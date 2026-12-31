dofile(arg[1] or "tests/wowstub.lua") -- stubs de la API de WoW
local chunk = assert(loadfile(arg[2] or "RebirthTrack/RebirthTrack.lua"))
local ns = {} -- como en WoW: los archivos del addon comparten esta tabla
assert(loadfile("RebirthTrack/UI.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Shell.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Voice.lua"))("RebirthTrack", ns)
chunk("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Collect.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Bank.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/BankCraft.lua"))("RebirthTrack", ns)
-- HereBeDragons-Pins de mentira: anota qué puntos se ponen en el mapa.
mapPins = {}
LibStub = function(name)
  if name ~= "HereBeDragons-Pins-2.0" then return nil end
  return {
    RemoveAllWorldMapIcons = function(_, ref) for k, v in pairs(mapPins) do if v.ref == ref then mapPins[k] = nil end end end,
    AddWorldMapIconMap = function(_, ref, icon, map, x, y, flag) mapPins[icon] = { ref = ref, map = map, x = x, y = y, flag = flag, p = icon.p } end,
  }
end
assert(loadfile("RebirthTrack/Positions.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/BisData.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/TbcData.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/LootTablesData.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/ExtrasData.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/ProfessionsData.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/RaidCompData.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Tbc.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Bis.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Recruit.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Plan.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Council.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/LootGlow.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Requests.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Events.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Rolls.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Shared.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Raid.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Guild.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Loot.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Professions.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Vendors.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Milestones.lua"))("RebirthTrack", ns)
fire("ADDON_LOADED", "RebirthTrack")
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
local rt = SlashCmdList.REBIRTHTRACK
for _, c in ipairs({ "", "help", "ayuda", "mostrar", "status", "estado", "vincular", "link", "registrar", "detener", "mazmorras", "dungeons", "ocultar", "show", "borrar", "minimapa", "minimap", "cualquiera" }) do
  print("== /rt " .. c); rt(c)
end
for _, b in ipairs({ "Vincular", "Estado", "Detener", "Registrar", "Mazmorras", "Ayuda", "Volver" }) do print("== click " .. b); click(b) end
print("links:", #RebirthTrackDB.links, RebirthTrackDB.links[1])
print("ui:", RebirthTrackDB.ui.shown)
assert(SLASH_REBIRTHTRACK1 == "/rt", "falta registrar /rt (SLASH_REBIRTHTRACK1)")
assert(SlashCmdList.REBIRTHTRACK, "falta el manejador de /rt")
print("comando /rt registrado OK")

local mmb
for _, fr in ipairs(__frames or {}) do end
print("minimapa:", RebirthTrackDB.ui.minimap)

-- Idioma: por defecto español, /rt idioma en lo pasa a inglés y el botón ES/EN alterna.
assert(click("Vincular personaje"), "por defecto en español")
rt("idioma en"); assert(RebirthTrackDB.settings.lang == "en")
assert(click("Link character"), "botones en inglés")
rt("language es"); assert(RebirthTrackDB.settings.lang == "es")
click("EN"); assert(RebirthTrackDB.settings.lang == "en", "el botón EN cambia a inglés")
click("ES"); assert(RebirthTrackDB.settings.lang == "es")
print("idioma OK")

-- Grupos: al entrar a la instancia queda anotado el grupo (sin «|», que WoW escapa al guardar).
assert(RebirthTrackDB.groups and #RebirthTrackDB.groups > 0, "anota los grupos")
assert(RebirthTrackDB.groups[1]:match("^g1;%d+;Player%-[%w%-]+=1$"), RebirthTrackDB.groups[1])
print("grupos OK", RebirthTrackDB.groups[1])

-- Guild: la lista de miembros queda anotada (sin «|») con el reino propio y los de otros reinos.
fire("GUILD_ROSTER_UPDATE")
local g = RebirthTrackDB.guild
assert(g and g.info and g.info:match("^gi1;Rebirth Knights;Nightslayer;us;5;%d+$"), tostring(g and g.info))
assert(#g.members == 3, "anota los 3 miembros")
assert(g.members[1] == "m1;Roguebash;Nightslayer;ROGUE;60;1;Oficial;Player-6065-044C2423;0;;", g.members[1])
assert(g.members[2]:match("^m1;Healz;Nightslayer;PRIEST;58;3;Miembro;Player%-6065%-0411;%d+;Alt de Roguebash;$"), g.members[2])
assert(g.members[3]:find("^m1;Otro;Dreamscythe;MAGE"), g.members[3])
for _, m in ipairs(g.members) do assert(not m:find("|", 1, true)) end
-- Mensaje del día e info de la guild. Si el juego bloquea una (ADDON_ACTION_BLOCKED, ej. GetGuildInfoText
-- protegida), se deja de llamar y se conserva lo último anotado.
local function gx1()
  for _, c in pairs(RebirthTrackDB.data) do if c.gx1 then return c.gx1 end end
end
local infoCalls, infoBlocked = 0, false
GetGuildRosterMOTD = function() return "Raid jueves 21 h" end
GetGuildInfoText = function()
  infoCalls = infoCalls + 1
  if infoBlocked then fire("ADDON_ACTION_BLOCKED", "RebirthTrack", "UNKNOWN()"); return nil end
  return "Reglas en el Discord"
end
fire("GUILD_MOTD")
assert(gx1() and gx1():match(";Raid jueves 21 h;Reglas en el Discord$"), tostring(gx1()))
infoBlocked = true
GetGuildRosterMOTD = function() return "Raid viernes" end
fire("GUILD_MOTD")
assert(gx1():match(";Raid viernes;Reglas en el Discord$"), "conserva la info anterior: " .. gx1())
local calls = infoCalls
fire("GUILD_MOTD")
assert(infoCalls == calls, "no vuelve a llamar a la bloqueada")
fire("ADDON_ACTION_BLOCKED", "Otro", "UNKNOWN()") -- de otro addon: no importa
print("info de la guild OK")
-- WoW Forever: «Nombre Apellido» → el apellido va en el lugar del reino.
local n, s = ns.splitSurname("Baldor Dwimorberg")
assert(n == "Baldor" and s == "Dwimorberg", "separa nombre y apellido")
assert(ns.splitSurname("Healz-Nightslayer") == nil, "con guion no es apellido")
assert(ns.selfRealm() == "Nightslayer", "sin apellido, el reino")
local realGUN = GetUnitName
GetUnitName = function() return "Roguebash Piedrafría" end
assert(ns.selfRealm() == "Piedrafría", "con apellido, el apellido")
GetUnitName = realGUN
print("lista de la guild OK")

-- Canal de addons: el prefijo se registra, al entrar avisa hasta dónde tiene datos y se anuncia.
assert(registeredPrefix == "RTK1", "registra el prefijo RTK1")
local function sentWith(pat) for _, s in ipairs(sentAddon) do if s[1] == "RTK1" and s[3] == "GUILD" and s[2]:match(pat) then return s[2] end end end
assert(sentWith("^H;%d+$"), "manda el saludo H")
assert(sentWith("^K;%d+;S;us;Nightslayer;Roguebash;ROGUE;60;Player%-6065%-044C2423;5;;$"), "se anuncia a sí mismo (versiones vacías sin metadatos)")
-- Vincular anuncia el personaje como pedido de vinculación (L).
sentAddon = {}
click("Vincular personaje")
assert(sentWith("^K;%d+;L;us;Nightslayer;Roguebash"), "anuncia el vínculo")
-- Lo que anuncia otro miembro se guarda; lo de afuera de la guild o mal formado no.
local before = #g.known
fire("CHAT_MSG_ADDON", "RTK1", "K;1792530100;S;us;Nightslayer;Healz;PRIEST;58;Player-6065-0411;5", "GUILD", "Healz-Nightslayer")
fire("CHAT_MSG_ADDON", "RTK1", "K;1792530100;S;us;Nightslayer;Intruso;MAGE;10;Player-1-1;5", "WHISPER", "Intruso-Nightslayer")
fire("CHAT_MSG_ADDON", "RTK1", "K;roto;S;us", "GUILD", "Healz-Nightslayer")
fire("CHAT_MSG_ADDON", "OTRO", "K;1792530100;S;us;Nightslayer;X;MAGE;10;Player-1-2;5", "GUILD", "X-Nightslayer")
assert(#g.known == before + 1, "guarda solo el anuncio válido de la guild")
assert(g.known[#g.known]:match("^k1;1792530100;S;us;Nightslayer;Healz;PRIEST;58;Player%-6065%-0411;5$"), g.known[#g.known])
-- Uno más viejo no pisa al más nuevo, y quien pidió vincular queda marcado aunque después se anuncie.
fire("CHAT_MSG_ADDON", "RTK1", "K;1792530000;S;us;Nightslayer;Healz;PRIEST;50;Player-6065-0411;5", "GUILD", "Healz-Nightslayer")
assert(g.known[#g.known]:find(";58;", 1, true), "no pisa con un dato viejo")
-- Alguien entra con datos viejos: se le responde con lo más nuevo.
sentAddon = {}
fire("CHAT_MSG_ADDON", "RTK1", "H;0", "GUILD", "Nuevo-Nightslayer")
assert(sentWith("^K;1792530100;S;us;Nightslayer;Healz"), "le responde con lo que tiene")
sentAddon = {}
fire("CHAT_MSG_ADDON", "RTK1", "H;9999999999", "GUILD", "Nuevo-Nightslayer")
for i = #sentAddon, 1, -1 do if sentAddon[i][2]:match("^N;") then table.remove(sentAddon, i) end end -- (el saludo de Shared.lua, encolado al entrar)
assert(#sentAddon == 0, "si ya está al día no responde")
print("canal de addons OK", #g.known)

-- Rangos (oficiales): con el código del sitio, cada miembro que cambia tiene su botón y cada clic
-- hace un solo paso (como exige el juego).
rt("rangos")
rt("rangos RTR1:Healz=2,Otro=3,Nadie=4,Roguebash=1")
assert(RebirthTrackDB.rankCode == "RTR1:Healz=2,Otro=3,Nadie=4,Roguebash=1", "guarda el código tal cual (con mayúsculas)")
click("Subir a Caballero")
assert(promoted[1] == "Healz-Nightslayer", "Healz sube un paso (Miembro → Caballero)")
assert(#promoted == 1 and #demoted == 0, "un clic, un cambio")
click("Subir a Miembro")
assert(promoted[2] == "Otro-Dreamscythe", "Otro sube un paso (Recluta → Miembro)")
rt("rangos RTR1:Healz=4")
click("Bajar a Recluta")
assert(demoted[1] == "Healz-Nightslayer", "bajar también es de a un paso")
rt("rangos nada")
print("rangos OK", #promoted, #demoted)

-- ── Datos (Collect.lua) ────────────────────────────────────────────────────────────────
local ME = "Player-6065-044C2423"
local C = ns._collect
local D = RebirthTrackDB.data
local function has(list, pat) for _, l in ipairs(list) do if l:match(pat) then return l end end end
local function events(pat) local out = {} for _, l in ipairs(RebirthTrackDB.events) do if l:match(pat) then out[#out + 1] = l end end return out end

-- Al entrar se anota el personaje (sin «|») y se comparte por el canal; el oro no se comparte.
assert(D[ME] and D[ME].p1 and D[ME].p1:match("^p1;Player%-6065%-044C2423;%d+;Roguebash;Nightslayer;us;5;ROGUE;"), tostring(D[ME] and D[ME].p1))
for _, l in pairs(D[ME]) do assert(not l:find("|", 1, true), l) end
sentAddon = {}
C.put(ME, "p1", "Roguebash;Nightslayer;us;5;ROGUE;Orc;61;Horde;Rebirth Knights", true)
assert(sentWith("^D;%x+;1;1;p1;Player%-6065%-044C2423;%d+;Roguebash;"), "comparte el personaje")
sentAddon = {}
C.put(ME, "rep1", "529=4:1200")
assert(#sentAddon == 0, "las reputaciones no salen por el canal")
-- Sin cambios no se vuelve a anotar ni a mandar.
assert(C.put(ME, "p1", "Roguebash;Nightslayer;us;5;ROGUE;Orc;61;Horde;Rebirth Knights", true) == false)
print("personaje OK", D[ME].p1)

-- Lo que manda otro miembro, en partes, se arma y se guarda con quién lo mandó.
fire("CHAT_MSG_ADDON", "RTK1", "D;1a;1;2;sk1;Player-6065-0411;17925", "GUILD", "Healz-Nightslayer")
assert(not (D["Player-6065-0411"] and D["Player-6065-0411"].sk1), "espera la última parte")
fire("CHAT_MSG_ADDON", "RTK1", "D;1a;2;2;30100;Alquimia=300/300", "GUILD", "Healz-Nightslayer")
assert(D["Player-6065-0411"].sk1 == "@Healz;sk1;Player-6065-0411;1792530100;Alquimia=300/300", tostring(D["Player-6065-0411"].sk1))
-- Uno más viejo no pisa; lo privado, lo de otro canal y lo que dice ser mío no se guardan.
fire("CHAT_MSG_ADDON", "RTK1", "D;1b;1;1;sk1;Player-6065-0411;1792530000;Alquimia=1/300", "GUILD", "Healz-Nightslayer")
assert(D["Player-6065-0411"].sk1:find("300/300", 1, true), "no pisa con un dato viejo")
fire("CHAT_MSG_ADDON", "RTK1", "D;1c;1;1;mo1;Player-6065-0411;1792530200;999", "GUILD", "Healz-Nightslayer")
assert(not D["Player-6065-0411"].mo1, "el oro de otro no se acepta")
fire("CHAT_MSG_ADDON", "RTK1", "D;1d;1;1;sk1;Player-6065-0412;1792530200;Minería=1/75", "WHISPER", "Intruso-Nightslayer")
assert(not D["Player-6065-0412"], "solo por el canal de la guild")
fire("CHAT_MSG_ADDON", "RTK1", "D;1e;1;1;eq1;" .. ME .. ";1792539999;1=1", "GUILD", "Healz-Nightslayer")
assert(not (D[ME].eq1 or ""):find("1=1$"), "nadie pisa lo propio")
-- Alguien entra y pide lo que cambió: se le manda lo propio y lo recibido.
sentAddon = {}
fire("CHAT_MSG_ADDON", "RTK1", "E;0", "GUILD", "Nuevo-Nightslayer")
assert(sentWith("^D;%x+;%d+;%d+;sk1;Player%-6065%-0411;1792530100;Alquimia"), "reenvía lo recibido")
assert(sentWith("^D;%x+;1;1;p1;" .. ME:gsub("%-", "%%-")), "manda lo propio")
assert(not sentWith(";rep1;"), "lo privado no")
print("canal de datos OK")

-- Profesiones (Classic): recetas, cooldowns y las que se ven después se suman.
local recipes = {
  { "Pociones", "header" },
  { "Poción de maná superior", "optimal", "|cffffffff|Hitem:13443:0:0:0|h[Poción de maná superior]|h|r", 0 },
  { "Transmutar: arcanita", "medium", "|cffffffff|Hitem:12360:0:0:0|h[Barra de arcanita]|h|r", 3600 },
}
function GetTradeSkillLine() return "Alquimia", 290, 300 end
function GetNumTradeSkills() return #recipes end
function GetTradeSkillInfo(i) return recipes[i][1], recipes[i][2] end
function GetTradeSkillItemLink(i) return recipes[i][3] end
function GetTradeSkillCooldown(i) return recipes[i][4] end
function IsTradeSkillLinked() return false end
fire("TRADE_SKILL_SHOW")
assert(D[ME]["r1:Alquimia"] == "r1;" .. ME .. ";1792530000;Alquimia;290;300;i12360,i13443", tostring(D[ME]["r1:Alquimia"]))
assert(D[ME]["cd1:Alquimia"]:match("^cd1;Player%-6065%-044C2423;%d+;Alquimia;i12360=%d+$"), D[ME]["cd1:Alquimia"])
table.remove(recipes, 2) -- con un filtro puesto se ve una sola
fire("TRADE_SKILL_UPDATE")
assert(D[ME]["r1:Alquimia"]:find("i12360,i13443", 1, true), "no se pierden las que no se ven")
-- Al pasar a otra profesión el juego avisa la nueva antes de cambiar la lista: no se anota mezclado.
local line, calls = { "Primeros auxilios", 40, 75 }, 0
function GetTradeSkillLine() calls = calls + 1; return table.unpack(calls <= 2 and line or { "Alquimia", 290, 300 }) end
fire("TRADE_SKILL_UPDATE")
assert(not D[ME]["r1:Primeros auxilios"], "la lista de Alquimia no se anota como de Primeros auxilios")
-- Ya con la lista nueva, sí.
recipes[#recipes + 1] = { "Venda de lino", "optimal", "|cffffffff|Hitem:1251:0:0:0|h[Venda de lino]|h|r", 0 }
function GetTradeSkillLine() return table.unpack(line) end
fire("TRADE_SKILL_UPDATE")
assert(D[ME]["r1:Primeros auxilios"]:match(";Primeros auxilios;40;75;i12360,i1251$"), D[ME]["r1:Primeros auxilios"])
recipes[#recipes] = nil
function GetTradeSkillLine() return "Alquimia", 290, 300 end
-- Encantamiento usa la ventana de «craft».
function GetCraftDisplaySkillLine() return "Encantamiento", 120, 150 end
function GetNumCrafts() return 1 end
function GetCraftInfo() return "Encantar brazales: aguante", "", "optimal" end
function GetCraftItemLink() return "|cffffffff|Henchant:13501|h[Encantar brazales: aguante]|h|r" end
fire("CRAFT_SHOW")
assert(D[ME]["r1:Encantamiento"]:match(";Encantamiento;120;150;s13501$"), D[ME]["r1:Encantamiento"])
assert(D[ME]["rd1:Encantamiento"]:match(";Encantamiento;120;150;s13501:0:1:1:o::Encantar brazales  aguante$"), D[ME]["rd1:Encantamiento"])
-- Cooldowns sin abrir la ventana: recetas con GetSpellCooldown y el Salero de Peletería (un ítem).
do
  local saveCd = D[ME]["cd1:Alquimia"]
  D[ME]["r1:Sastrería"] = "r1;" .. ME .. ";1792530000;Sastrería;300;300;s18560,s3915"
  local spellCds = { [18560] = { GetTime(), 4 * 86400 } }
  function GetSpellCooldown(id) local v = spellCds[id]; if v then return v[1], v[2], 1 end return 0, 0, 1 end
  function GetSpellInfo(id) return ({ [2108] = "Peletería" })[id] end
  local bags = { [15846] = 1 }
  function GetItemCount(id) return bags[id] or 0 end
  local saltCd = { GetTime(), 3 * 86400 }
  function GetItemCooldown(id) if id == 15846 then return saltCd[1], saltCd[2], 1 end return 0, 0, 1 end
  ns._collect.scanCooldowns()
  assert(D[ME]["cd1:Sastrería"] and D[ME]["cd1:Sastrería"]:match(";Sastrería;s18560=%d+$"), tostring(D[ME]["cd1:Sastrería"]))
  assert(D[ME]["cd1:Peletería"] and D[ME]["cd1:Peletería"]:match(";Peletería;i15846=%d+$"), tostring(D[ME]["cd1:Peletería"]))
  local readyAt = tonumber(D[ME]["cd1:Peletería"]:match("i15846=(%d+)"))
  assert(readyAt > time() + 2 * 86400, "el Salero vuelve en 3 días")
  -- Abrir la ventana de Peletería (sin recetas con cooldown) no borra el del Salero.
  local saveRecipes = recipes
  recipes = { { "Armadura ligera", "optimal", "|cffffffff|Hitem:2304:0|h[Armadura ligera]|h|r", 0 } }
  function GetTradeSkillLine() return "Peletería", 260, 300 end
  fire("TRADE_SKILL_UPDATE")
  assert(D[ME]["cd1:Peletería"]:find("i15846=" .. readyAt, 1, true), "la ventana no pisa el Salero: " .. D[ME]["cd1:Peletería"])
  recipes = saveRecipes
  function GetTradeSkillLine() return "Alquimia", 290, 300 end
  -- Pasó el cooldown: queda «lista» (hora ya pasada), no desaparece.
  spellCds[18560] = nil
  saltCd = { 0, 0 }
  ns._collect.scanCooldowns()
  local t = tonumber(D[ME]["cd1:Sastrería"]:match("s18560=(%d+)"))
  assert(t and t <= time(), "Paño lunar queda lista: " .. D[ME]["cd1:Sastrería"])
  assert(tonumber(D[ME]["cd1:Peletería"]:match("i15846=(%d+)")) <= time(), "el Salero queda listo")
  -- Sin el Salero en las bolsas no se toca.
  bags[15846] = nil
  ns._collect.scanCooldowns()
  -- La ventana de Alquimia sin cooldown en la transmutación la deja «lista».
  recipes[2][4] = 0
  fire("TRADE_SKILL_UPDATE")
  assert(tonumber(D[ME]["cd1:Alquimia"]:match("i12360=(%d+)")) <= time(), D[ME]["cd1:Alquimia"])
  recipes[2][4] = 3600
  fire("TRADE_SKILL_UPDATE")
  assert(tonumber(D[ME]["cd1:Alquimia"]:match("i12360=(%d+)")) > time(), "vuelve a tener cooldown")
  GetSpellCooldown, GetItemCount, GetItemCooldown, GetSpellInfo = nil, nil, nil, nil
  D[ME]["r1:Sastrería"], D[ME]["cd1:Sastrería"], D[ME]["cd1:Peletería"], D[ME]["r1:Peletería"], D[ME]["rd1:Peletería"] = nil, nil, nil, nil, nil
  print("cooldowns de profesión OK")
end
-- La definición real de las recetas (rd1): qué fabrica, cuántos, dificultad y componentes; se comparte.
function GetTradeSkillNumReagents(i) return i == 2 and 2 or 0 end
function GetTradeSkillReagentInfo(i, j) return "x", nil, j == 1 and 3 or 1 end
function GetTradeSkillReagentItemLink(i, j) return j == 1 and "|Hitem:13463:0|h[Pétalo]|h" or "|Hitem:18256:0|h[Vial]|h" end
function GetTradeSkillNumMade() return 1, 2 end
sentAddon = {}
fire("TRADE_SKILL_UPDATE")
local rd = D[ME]["rd1:Alquimia"]
assert(rd and rd:find(";Alquimia;290;300;i12360:12360:1:2:y:13463x3.18256x1:Transmutar  arcanita", 1, true), tostring(rd))
local sharedRd = false
for _, m in ipairs(sentAddon) do if m[2]:find(";rd1;", 1, true) then sharedRd = true end end
assert(sharedRd, "rd1 se comparte por el canal")
-- Subir un punto no la vuelve a mandar (cambian solo los colores).
sentAddon = {}
recipes[2][2] = "easy"
function GetTradeSkillLine() return "Alquimia", 291, 300 end
fire("TRADE_SKILL_UPDATE")
for _, m in ipairs(sentAddon) do assert(not m[2]:find(";rd1;", 1, true), "un punto más no se manda de nuevo") end
function GetTradeSkillLine() return "Alquimia", 290, 300 end
print("profesiones OK")

-- El balance, las bolsas y el banco de cada persona no se anotan (solo los de la guild), y al entrar
-- se borra lo que haya dejado una versión anterior.
local bags = { [0] = { { 6948, 1 } } }
function GetContainerNumSlots(b) return bags[b] and #bags[b] or 0 end
function GetContainerItemInfo(b, s) local x = bags[b][s]; return "tex", x[2], false, 1, false, false, "|Hitem:" .. x[1] .. "|h", false, false, x[1] end
function GetMoney() return 5000000 end
fire("BAG_UPDATE"); fire("BANKFRAME_OPENED"); fire("PLAYER_MONEY")
assert(not D[ME].mo1 and not D[ME]["inv1:bags"] and not D[ME]["inv1:bank"], "ni balance ni bolsas ni banco personal")
D[ME].mo1, D[ME]["inv1:bags"] = "mo1;" .. ME .. ";1792530000;123", "inv1;" .. ME .. ";1792530000;bags;6948:1" -- de la 0.3.1
fire("PLAYER_LOGIN")
assert(not D[ME].mo1 and not D[ME]["inv1:bags"], "al entrar se borra lo que había")
print("sin balance ni bolsas personales OK")

-- Subasta: lo publicado, la compra al precio de compra y las facturas del correo (una vez cada una).
local owned = { { "Barra de arcanita", "", 2, 1, true, 55, "", 900000, 1000, 1200000, 0, false, nil, "Roguebash", "Roguebash-Nightslayer", 0, 12360 } }
local browse = { { "Poción de maná superior", "", 5, 1, true, 49, "", 20000, 100, 30000, 0, false, nil, "Vende", "Vende-Nightslayer", 0, 13443 } }
function GetNumAuctionItems(list) return #(list == "owner" and owned or browse) end
function GetAuctionItemInfo(list, i) return table.unpack((list == "owner" and owned or browse)[i]) end
function GetAuctionItemTimeLeft() return 4 end
fire("AUCTION_OWNED_LIST_UPDATE")
assert(D[ME].aho1:match(";12360:2:900000:1200000:0:4:0$"), D[ME].aho1)
PlaceAuctionBid("list", 1, 30000)
assert(has(RebirthTrackDB.events, "^ahb1;Player%-6065%-044C2423;%d+;13443;5;30000;Vende%-Nightslayer;Poción de maná superior$"), "anota la compra")
PlaceAuctionBid("list", 1, 25000) -- una oferta (no compra) no se anota
assert(#events("^ahb1;") == 1)
function GetInboxNumItems() return 2 end
function GetInboxInvoiceInfo(i) if i == 1 then return "seller", "Barra de arcanita", "Comprador", 1200000, 1200000, 6000, 60000, 0, 0, 0, 2 end return nil end
function GetInboxHeaderInfo() return nil, nil, "Casa de subastas", "Subasta vendida", 0, 0, 29.5 end
fire("MAIL_INBOX_UPDATE"); fire("MAIL_INBOX_UPDATE")
local inv = events("^ahi1;")
assert(#inv == 1 and inv[1]:match("^ahi1;Player%-6065%-044C2423;%d+;seller;Barra de arcanita;Comprador;1200000;1200000;6000;60000;2$"), inv[1])
print("subasta OK")

-- Botín en instancias (de verde para arriba), con el texto del juego en el idioma del cliente.
LOOT_ITEM, LOOT_ITEM_MULTIPLE = "%s recibe botín: %s.", "%s recibe botín: %sx%d."
LOOT_ITEM_SELF, LOOT_ITEM_SELF_MULTIPLE = "Recibes botín: %s.", "Recibes botín: %sx%d."
function IsInInstance() return true, "raid" end
function GetInstanceInfo() return "Núcleo de Magma", "raid", 9, "40 jugadores", 40, 0, false, 409 end
fire("CHAT_MSG_LOOT", "Healz recibe botín: |cffa335ee|Hitem:19019:0:0:0|h[Furia de los vientos]|h|r.")
fire("CHAT_MSG_LOOT", "Recibes botín: |cff0070dd|Hitem:16800:0:0:0|h[Brazales arcanos]|h|rx2.")
fire("CHAT_MSG_LOOT", "Healz recibe botín: |cffffffff|Hitem:2589:0:0:0|h[Lino]|h|r.") -- blanco: no
fire("CHAT_MSG_LOOT", "Healz recibe botín: |cff1eff00|Hitem:2039:0:0:0|h[Anillo]|h|r.") -- verde: sí
local loot = events("^lt1;")
assert(#loot == 3, #loot)
assert(loot[3]:match(";Healz;409;9;2039;1;"), loot[3])
assert(loot[1]:match("^lt1;;%d+;Healz;409;9;19019;1;Núcleo de Magma$"), loot[1])
assert(loot[2]:match("^lt1;Player%-6065%-044C2423;%d+;Roguebash;409;9;16800;2;"), loot[2])
assert(C.pattern("%1$s gana: %2$s") == "^(.+) gana: (.+)$", C.pattern("%1$s gana: %2$s"))
-- Buffs al empezar un jefe.
function UnitBuff(u, i) if u == "player" and i <= 2 then return "Buff", "", 1, nil, 0, 0, "player", false, false, ({ 22888, 17628 })[i] end end
fire("ENCOUNTER_START", 663, "Lucifron", 9, 40)
assert(has(RebirthTrackDB.events, "^bf1;Player%-6065%-044C2423;%d+;663;Lucifron;22888,17628$"), "anota los buffs")
-- Botín maestro: lo que el maestro levanta queda a su nombre hasta que lo entrega por intercambio (ld1).
do
  local lm, un, ug, gp, gt, err = GetLootMethod, UnitName, UnitGUID, GetTradePlayerItemLink, GetTradeTargetItemLink, ERR_TRADE_COMPLETE
  ERR_TRADE_COMPLETE = ERR_TRADE_COMPLETE or "Intercambio completo."
  local with, give, get, gunOld = "Healz", {}, {}, GetUnitName
  GetUnitName = function(u) if u == "NPC" then return with end return gunOld and gunOld(u, true) end
  UnitName = function(u) if u == "NPC" then return with end return un(u) end
  UnitGUID = function(u) if u == "NPC" then return "Player-6065-0000AAAA" end return ug(u) end
  GetTradePlayerItemLink = function(i) return give[i] end
  GetTradeTargetItemLink = function(i) return get[i] end
  local link = function(id) return "|cffa335ee|Hitem:" .. id .. ":0:0:0|h[X]|h|r" end
  local function doTrade(g, r, done)
    give, get = g, r
    fire("TRADE_SHOW"); fire("TRADE_PLAYER_ITEM_CHANGED", 1); fire("TRADE_ACCEPT_UPDATE", 1, 1)
    if done then fire("UI_INFO_MESSAGE", 0, ERR_TRADE_COMPLETE) end
    fire("TRADE_CLOSED")
  end
  GetLootMethod = function() return "master", 0, nil end -- el maestro soy yo
  local before = #events("^ld1;")
  fire("CHAT_MSG_LOOT", "Recibes botín: " .. link(19019) .. ".")
  fire("CHAT_MSG_LOOT", "Recibes botín: " .. link(19020) .. ".")
  fire("CHAT_MSG_LOOT", "Recibes botín: " .. link(19021) .. ".")
  assert(#C.pendingML() == 3, #C.pendingML())
  doTrade({ link(19019) }, {}, true) -- entregado a Healz
  local ld = events("^ld1;")
  assert(#ld == before + 1 and ld[#ld]:match("^ld1;Player%-6065%-0000AAAA;%d+;Roguebash;Healz;409;19019$"), ld[#ld])
  doTrade({ link(19020) }, {}, false) -- intercambio cancelado: no se entregó
  assert(#events("^ld1;") == before + 1, "un intercambio cancelado no entrega")
  fire("UI_INFO_MESSAGE", 0, ERR_TRADE_COMPLETE) -- un «completado» suelto después no cuenta
  assert(#events("^ld1;") == before + 1)
  doTrade({ link(19019) }, {}, true) -- lo ya entregado no se entrega dos veces
  assert(#events("^ld1;") == before + 1)
  assert(#C.pendingML() == 2, "19020 y 19021 siguen en el maestro")
  -- Lo que levanta otro maestro y me lo da a mí: lo anoto yo (dueño = yo).
  GetLootMethod = function() return "master", nil, 3 end
  local raidU = UnitName; UnitName = function(u) if u == "raid3" then return "Healz" end return raidU(u) end
  fire("CHAT_MSG_LOOT", "Healz recibe botín: " .. link(19030) .. ".")
  doTrade({}, { link(19030) }, true)
  ld = events("^ld1;")
  assert(ld[#ld]:match("^ld1;Player%-6065%-044C2423;%d+;Healz;Roguebash;409;19030$"), ld[#ld])
  -- Si el que levanta no es el maestro (o no hay botín maestro), no queda pendiente.
  fire("CHAT_MSG_LOOT", "Tankz recibe botín: " .. link(19031) .. ".")
  GetLootMethod = function() return "group" end
  fire("CHAT_MSG_LOOT", "Recibes botín: " .. link(19032) .. ".")
  local p = C.pendingML()
  for _, x in ipairs(p) do assert(x.item ~= 19031 and x.item ~= 19032, x.item) end
  -- Forever: el juego da «Healz» en unas funciones y «Healz Lopez» en otras; se anota siempre completo.
  local gun, me0 = GetUnitName, UnitGUID
  GetUnitName = function(u) if u == "NPC" then return "Healz Lopez" end return "Roguebash Dwimorberg" end
  GetLootMethod = function() return "master", nil, 3 end
  fire("CHAT_MSG_LOOT", "Healz Lopez recibe botín: " .. link(19040) .. ".")
  doTrade({}, { link(19040) }, true)
  ld = events("^ld1;")
  assert(ld[#ld]:match(";Healz Lopez;Roguebash Dwimorberg;409;19040$"), ld[#ld])
  -- Las casillas se vacían justo antes del «completado»: igual cuenta. Y a las 3 h también.
  GetLootMethod = function() return "master", 0, nil end
  fire("CHAT_MSG_LOOT", "Recibes botín: " .. link(19041) .. ".")
  p = C.pendingML(); p[#p].at = p[#p].at - 3 * 3600
  give, get = { link(19041) }, {}
  fire("TRADE_SHOW"); fire("TRADE_PLAYER_ITEM_CHANGED", 1)
  give = {}
  fire("TRADE_PLAYER_ITEM_CHANGED", 1); fire("UI_INFO_MESSAGE", 0, ERR_TRADE_COMPLETE)
  ld = events("^ld1;")
  assert(ld[#ld]:match(";Roguebash Dwimorberg;Healz Lopez;409;19041$"), ld[#ld])
  GetUnitName, UnitGUID = gun, me0
  -- (el reenvío del canal tiene tope y más abajo se prueba con lo de antes)
  for l in pairs(C.relayIndex()) do if l:match(";1904[01]$") or l:match(";1904[01];") then C.relayIndex()[l] = nil end end
  -- Pasadas las 8 h deja de estar pendiente.
  for _, x in ipairs(C.pendingML()) do x.at = x.at - 9 * 3600 end
  assert(#C.pendingML() == 0)
  GetLootMethod, UnitName, UnitGUID, GetTradePlayerItemLink, GetTradeTargetItemLink, ERR_TRADE_COMPLETE = lm, un, ug, gp, gt, err
  GetUnitName = gunOld
end
print("botín maestro: entregas OK")
function IsInInstance() return false end
print("banda OK")

-- Tiradas de botín en mazmorras: quién eligió qué, qué sacó y quién ganó (textos del cliente en español,
-- uno con los argumentos en otro orden).
LOOT_ROLL_NEED = "%s ha seleccionado Necesidad para: %s"
LOOT_ROLL_GREED = "%s ha seleccionado Codicia para: %s"
LOOT_ROLL_DISENCHANT = "%s ha seleccionado Desencantar para: %s"
LOOT_ROLL_PASSED = "%s ha pasado de: %s"
LOOT_ROLL_PASSED_AUTO = "%s ha pasado automáticamente de: %s porque no puede despojar ese objeto."
LOOT_ROLL_NEED_SELF = "Has seleccionado Necesidad para: %s"
LOOT_ROLL_GREED_SELF = "Has seleccionado Codicia para: %s"
LOOT_ROLL_PASSED_SELF = "Has pasado de: %s"
LOOT_ROLL_ROLLED_NEED = "Tirada de Necesidad - %d por %s de %s"
LOOT_ROLL_ROLLED_GREED = "Tirada de Codicia - %3$s saca %1$d por %2$s"
LOOT_ROLL_WON = "%s gana: %s"
LOOT_ROLL_YOU_WON = "Has ganado: %s"
LOOT_ROLL_ALL_PASSED = "Todos han pasado de: %s"
function IsInInstance() return true, "party" end
function GetInstanceInfo() return "Minas de la Muerte", "party", 1, "Normal", 5, 0, false, 36 end
local ring = "|cff1eff00|Hitem:2039:0:0:0:0:0:1017|h[Anillo de la Bestia del mono]|h|r"
local cloak = "|cff0070dd|Hitem:5193:0:0:0|h[Capa del mar]|h|r"
local linen = "|cffffffff|Hitem:2589:0:0:0|h[Lino]|h|r"
assert(select(2, C.fmtPattern("%1$s gana: %3$s (Necesidad - %2$d)"))[3] == 2)
fire("ENCOUNTER_END", 1144, "Edwin VanCleef", 1, 5, 1)
fire("CHAT_MSG_LOOT", "Has seleccionado Codicia para: " .. ring)
fire("CHAT_MSG_LOOT", "Healz ha seleccionado Necesidad para: " .. ring)
fire("CHAT_MSG_LOOT", "Tankz ha pasado de: " .. ring)
fire("CHAT_MSG_LOOT", "Tirada de Codicia - Roguebash saca 40 por " .. ring)
fire("CHAT_MSG_LOOT", "Tirada de Necesidad - 87 por " .. ring .. " de Healz")
fire("CHAT_MSG_LOOT", "Healz gana: " .. ring)
fire("CHAT_MSG_LOOT", "Healz recibe botín: " .. ring .. ".")
-- Todos pasan; y lo blanco no entra.
fire("CHAT_MSG_LOOT", "Has pasado de: " .. cloak)
fire("CHAT_MSG_LOOT", "Healz ha pasado automáticamente de: " .. cloak .. " porque no puede despojar ese objeto.")
fire("CHAT_MSG_LOOT", "Todos han pasado de: " .. cloak)
fire("CHAT_MSG_LOOT", "Has seleccionado Necesidad para: " .. linen)
-- Dos iguales a la vez: cada número va a su tirada y el ganador cierra la suya.
fire("CHAT_MSG_LOOT", "Healz ha seleccionado Codicia para: " .. ring)
fire("CHAT_MSG_LOOT", "Healz ha seleccionado Codicia para: " .. ring)
fire("CHAT_MSG_LOOT", "Tirada de Codicia - Healz saca 12 por " .. ring)
fire("CHAT_MSG_LOOT", "Tirada de Codicia - Healz saca 99 por " .. ring)
fire("CHAT_MSG_LOOT", "Has ganado: " .. ring)
local rl = events("^rl1;")
assert(#rl == 3, #rl)
assert(rl[1]:match("^rl1;Player%-6065%-044C2423;%d+;36;1;Minas de la Muerte;2039;2;Anillo de la Bestia del mono;w;Healz;n;87;Edwin VanCleef;Roguebash:g:40,Healz:n:87,Tankz:p:$"), rl[1])
assert(rl[2]:match("^rl1;[^;]*;%d+;36;1;Minas de la Muerte;5193;3;Capa del mar;p;;;;Edwin VanCleef;Roguebash:p:,Healz:a:$"), rl[2])
-- «Has ganado» sin haber elegido: cierra la primera que encuentra; el otro, la que queda.
assert(rl[3]:match(";w;Roguebash;;;Edwin VanCleef;Healz:g:12,Roguebash::$"), rl[3])
assert(#C.openRolls() == 1)
fire("CHAT_MSG_LOOT", "Healz gana: " .. ring)
rl = events("^rl1;")
assert(#rl == 4 and rl[4]:match(";w;Healz;g;99;"), rl[4])
assert(#C.openRolls() == 0)
-- Sin cierre (te fuiste del grupo): a los 15 minutos se anota igual, sin ganador.
fire("CHAT_MSG_LOOT", "Healz ha seleccionado Necesidad para: " .. cloak)
local realTime = time
time = function() return realTime() + 3600 end
fire("CHAT_MSG_LOOT", "Has pasado de: " .. ring)
time = realTime
rl = events("^rl1;")
assert(#rl == 5 and rl[5]:match(";5193;3;Capa del mar;%?;;;;Edwin VanCleef;Healz:n:$"), rl[5])
assert(#C.openRolls() == 1)
C.openRolls()[1] = nil
function IsInInstance() return false end
fire("CHAT_MSG_LOOT", "Healz ha seleccionado Necesidad para: " .. ring)
assert(#C.openRolls() == 0, "fuera de instancias no se anota")
print("tiradas OK")

-- WoW Forever (motor nuevo): los links vienen coloreados con «|cnIQ<calidad>:» en vez del hex. Antes
-- quedaban con calidad 0 y no se anotaba ni el botín ni ninguna tirada.
function IsInInstance() return true, "party" end
function GetInstanceInfo() return "Stratholme", "party", 1, "Normal", 5, 0, false, 329 end
local evBefore = #events("^lt1;") + #events("^rl1;")
local helm = "|cnIQ3:|Hitem:13359::::::::60:::::|h[Yelmo de Balnazzar]|h|r"
local boots = "|cnIQ4:|Hitem:18721::::::::60:::::|h[Botas de Barón]|h|r"
local greens = "|cnIQ2:|Hitem:10087::::::::60:::::|h[Guantes de baron]|h|r"
fire("CHAT_MSG_LOOT", "Healz recibe botín: " .. boots .. ".")
fire("CHAT_MSG_LOOT", "Recibes botín: " .. greens .. ".") -- verde: también se anota
fire("ENCOUNTER_END", 472, "Barón Osahendido", 1, 5, 1)
fire("CHAT_MSG_LOOT", "Healz ha seleccionado Necesidad para: " .. helm)
fire("CHAT_MSG_LOOT", "Has seleccionado Codicia para: " .. helm)
fire("CHAT_MSG_LOOT", "Tirada de Necesidad - 63 por " .. helm .. " de Healz")
fire("CHAT_MSG_LOOT", "Tirada de Codicia - Roguebash saca 18 por " .. helm)
fire("CHAT_MSG_LOOT", "Healz gana: " .. helm)
fire("CHAT_MSG_LOOT", "Has seleccionado Codicia para: " .. greens)
fire("CHAT_MSG_LOOT", "Has ganado: " .. greens)
local flt = events("^lt1;")
assert(flt[#flt - 1]:match("^lt1;;%d+;Healz;329;1;18721;1;Stratholme$"), flt[#flt - 1])
local frl = events("^rl1;")
assert(frl[#frl - 1]:match(";329;1;Stratholme;13359;3;Yelmo de Balnazzar;w;Healz;n;63;Barón Osahendido;Healz:n:63,Roguebash:g:18$"), frl[#frl - 1])
assert(frl[#frl]:match(";10087;2;Guantes de baron;w;Roguebash;g;;"), frl[#frl])
assert(#events("^lt1;") + #events("^rl1;") == evBefore + 4)
-- Un link sin color reconocible: la calidad se le pregunta al juego.
local savedCItem = C_Item
C_Item = { GetItemQualityByID = function(id) return id == 22691 and 4 or nil end }
fire("CHAT_MSG_LOOT", "Healz recibe botín: |cnPURE_RED_COLOR:|Hitem:22691::::::::60:::::|h[Corrupción]|h|r.")
C_Item = savedCItem
flt = events("^lt1;")
assert(flt[#flt]:match(";22691;1;Stratholme$"), flt[#flt])
assert(#C.openRolls() == 0)
function IsInInstance() return false end
function GetInstanceInfo() return "Minas de la Muerte", "party", 1, "Normal", 5, 0, false, 36 end
print("Forever (|cnIQ) OK")

-- Forever: el propio nombre va con apellido, como lo nombra el chat a los demás. Antes quedaba
-- «Roguebash» (lo propio) y «Roguebash Piedrafría» (el ganador) en la misma tirada, y el sitio
-- la tomaba por otra distinta de la que anotó el resto del grupo: el ítem salía dos veces.
do
  local savedGUN = GetUnitName
  GetUnitName = function(u, withRealm) return u == "player" and "Roguebash Piedrafría" or nil end
  function IsInInstance() return true, "party" end
  function GetInstanceInfo() return "Stratholme", "party", 1, "Normal", 5, 0, false, 329 end
  local shield = "|cnIQ3:|Hitem:13358::::::::60:::::|h[Escudo de Balnazzar]|h|r"
  fire("CHAT_MSG_LOOT", "Has seleccionado Codicia para: " .. shield)
  fire("CHAT_MSG_LOOT", "Tirada de Codicia - Roguebash Piedrafría saca 81 por " .. shield)
  fire("CHAT_MSG_LOOT", "Roguebash Piedrafría gana: " .. shield)
  fire("CHAT_MSG_LOOT", "Recibes botín: " .. shield .. ".")
  local r = events("^rl1;")
  assert(r[#r]:match(";13358;3;Escudo de Balnazzar;w;Roguebash Piedrafría;g;81;[^;]*;Roguebash Piedrafría:g:81$"), r[#r])
  local l = events("^lt1;")
  assert(l[#l]:match(";Roguebash Piedrafría;329;1;13358;1;Stratholme$"), l[#l])
  GetUnitName = savedGUN
  function IsInInstance() return false end
  function GetInstanceInfo() return "Minas de la Muerte", "party", 1, "Normal", 5, 0, false, 36 end
end
print("Forever: nombre propio con apellido OK")

-- Motor nuevo: cada texto de tirada empieza con el link al historial de botín («|HlootHistory:%d|h…»),
-- que corre todos los argumentos uno. Antes no se entendía ninguno y las tiradas quedaban abiertas.
do
  local saved = {}
  local H = "|HlootHistory:%d|h[Botín]|h: "
  local T = { LOOT_ROLL_NEED = H .. "%s ha seleccionado Necesidad para: %s", LOOT_ROLL_GREED = H .. "%s ha seleccionado Codicia para: %s",
    LOOT_ROLL_PASSED = H .. "%s ha pasado de: %s", LOOT_ROLL_GREED_SELF = H .. "Has seleccionado Codicia para: %s",
    LOOT_ROLL_ROLLED_NEED = H .. "Tirada de Necesidad - %d por %s de %s", LOOT_ROLL_ROLLED_GREED = H .. "Tirada de Codicia - %4$s saca %2$d por %3$s",
    LOOT_ROLL_WON = H .. "%s gana: %s", LOOT_ROLL_YOU_WON = H .. "Has ganado: %s", LOOT_ROLL_ALL_PASSED = H .. "Todos han pasado de: %s" }
  for k, v in pairs(T) do saved[k] = _G[k]; _G[k] = v end
  C.resetPatterns()
  function IsInInstance() return true, "party" end
  function GetInstanceInfo() return "Minas de la Muerte", "party", 1, "Normal", 5, 0, false, 36 end
  local gloves = "|cnIQ3:|Hitem:5195::::::::20:::::|h[Guantes con motas de oro]|h|r"
  local before = #events("^rl1;")
  local h = function(id) return "|HlootHistory:" .. id .. "|h[Botín]|h: " end
  fire("CHAT_MSG_LOOT", h(7) .. "Has seleccionado Codicia para: " .. gloves)
  fire("CHAT_MSG_LOOT", h(7) .. "Ogadrak Awinor ha seleccionado Necesidad para: " .. gloves)
  fire("CHAT_MSG_LOOT", h(7) .. "Tirada de Codicia - Roguebash saca 33 por " .. gloves)
  fire("CHAT_MSG_LOOT", h(7) .. "Tirada de Necesidad - 91 por " .. gloves .. " de Ogadrak Awinor")
  fire("CHAT_MSG_LOOT", h(7) .. "Ogadrak Awinor gana: " .. gloves)
  local rl = events("^rl1;")
  assert(#rl == before + 1, #rl - before)
  assert(rl[#rl]:match(";5195;3;Guantes con motas de oro;w;Ogadrak Awinor;n;91;[^;]*;Roguebash:g:33,Ogadrak Awinor:n:91$"), rl[#rl])
  fire("CHAT_MSG_LOOT", h(8) .. "Todos han pasado de: " .. gloves)
  rl = events("^rl1;")
  assert(rl[#rl]:match(";5195;3;Guantes con motas de oro;p;"), rl[#rl])
  -- Un texto que no se entiende queda de muestra (sin colores ni links), sin repetir.
  RebirthTrackDB.lootUnmatched = nil
  fire("CHAT_MSG_LOOT", h(9) .. "Algo nuevo con " .. gloves)
  fire("CHAT_MSG_LOOT", h(9) .. "Algo nuevo con " .. gloves)
  local u = RebirthTrackDB.lootUnmatched
  assert(u and #u == 1 and u[1] == "[Botín]: Algo nuevo con [Guantes con motas de oro]", u and u[1])
  for k in pairs(T) do _G[k] = saved[k] end
  C.resetPatterns()
  function IsInInstance() return false end
  assert(#C.openRolls() == 0)
  print("tiradas con historial de botín OK")
end

-- Reenvío: las tiradas y el botín salen por el canal; lo recibido se guarda una vez con quién lo mandó
-- y se le reenvía al que entra si lo conocimos después de su última salida.
function IsInInstance() return true, "party" end
sentAddon = {}
fire("CHAT_MSG_LOOT", "Healz ha seleccionado Necesidad para: " .. cloak)
fire("CHAT_MSG_LOOT", "Healz gana: " .. cloak)
assert(sentWith("^D;%x+;1;%d;rl1;Player%-6065%-044C2423;%d+;36;1;Minas de la Muerte;5193;"), "la tirada sale por el canal")
function IsInInstance() return false end
local before = #RebirthTrackDB.events
local far = "rl1;Player-6065-0411;1792529000;43;1;Cuevas de los Lamentos;6505;2;Botas;w;Healz;n;55;;Healz:n:55"
fire("CHAT_MSG_ADDON", "RTK1", "D;7a;1;1;" .. far, "GUILD", "Healz-Nightslayer")
fire("CHAT_MSG_ADDON", "RTK1", "D;7b;1;1;" .. far, "GUILD", "Otro-Nightslayer") -- repetida: no se guarda otra vez
assert(#RebirthTrackDB.events == before + 1, #RebirthTrackDB.events - before)
assert(RebirthTrackDB.events[#RebirthTrackDB.events] == "@Healz;" .. far, RebirthTrackDB.events[#RebirthTrackDB.events])
assert(C.relayIndex()[far], "queda para reenviar")
-- Vieja (más de 14 días), del futuro o con dueño raro: no.
fire("CHAT_MSG_ADDON", "RTK1", "D;7c;1;1;rl1;Player-6065-0411;1790000000;43;1;X;6505;2;B;p;;;;;", "GUILD", "Healz-Nightslayer")
fire("CHAT_MSG_ADDON", "RTK1", "D;7d;1;1;lt1;guild:Otra;1792529000;Healz;409;9;19019;1;MC", "GUILD", "Healz-Nightslayer")
assert(#RebirthTrackDB.events == before + 1, "descarta lo viejo y lo que no es de un jugador")
-- El botín sin GUID (lt1 con dueño vacío) sí viaja.
fire("CHAT_MSG_ADDON", "RTK1", "D;7e;1;1;lt1;;1792529500;Tankz;409;9;19019;1;Núcleo de Magma", "GUILD", "Tankz-Nightslayer")
assert(#RebirthTrackDB.events == before + 2)
-- Entra alguien que salió antes: se le manda lo propio y lo recibido.
sentAddon = {}
fire("CHAT_MSG_ADDON", "RTK1", "E;1792500000", "GUILD", "Nuevo-Nightslayer")
assert(sentWith("^D;%x+;%d;%d;rl1;Player%-6065%-0411;1792529000;43;"), "reenvía la tirada recibida")
assert(sentWith("^D;%x+;%d;%d;rl1;Player%-6065%-044C2423;"), "y la propia")
assert(sentWith(";lt1;;1792529500;Tankz;"), "y el botín recibido")
-- El que salió después de conocerlas no las recibe de nuevo.
sentAddon = {}
fire("CHAT_MSG_ADDON", "RTK1", "E;1792540000", "GUILD", "Nuevo-Nightslayer")
assert(not sentWith(";rl1;"), "ya las tiene")
-- A los 14 días se olvidan.
local realTime2 = time
time = function() return realTime2() + 15 * 86400 end
C.pruneRelay()
time = realTime2
assert(next(C.relayIndex()) == nil, "se olvidan a los 14 días")
print("reenvío OK")

-- Guild: banco (pestañas que se pueden ver), mensaje del día e historial sin repetir.
function GetNumGuildBankTabs() return 2 end
function GetGuildBankTabInfo(t) return t == 1 and "Mats" or "Oficiales", "", t == 1 end
function GetCurrentGuildBankTab() return 1 end
function GetGuildBankItemLink(t, s) if t == 1 and s <= 2 then return "|Hitem:" .. (s == 1 and 12360 or 13443) .. "|h" end end
function GetGuildBankItemInfo(t, s) return "tex", s == 1 and 4 or 10 end
function GetGuildBankMoney() return 777 end
function QueryGuildBankTab() end
fire("GUILDBANKFRAME_OPENED")
local GK = "guild:Rebirth Knights"
assert(D[GK]["gb1:1"]:match("^gb1;guild:Rebirth Knights;%d+;1;Mats;12360:4,13443:10;1=12360:4,2=13443:10$"), D[GK]["gb1:1"])
assert(not D[GK]["gb1:2"], "la pestaña que no se puede ver, no")
assert(D[GK].gbm1:match(";777$"))

-- Registro de oro: cada movimiento una vez, aunque se lea de nuevo horas después; dos iguales cuentan dos.
local moneyLog = {
  { "deposit", "Akuma", 10000, 0, 0, 0, 2 },
  { "deposit", "Akuma", 10000, 0, 0, 0, 2 },
  { "withdraw", "Healz", 5000, 0, 0, 1, 0 },
  { "repair", "Roguebash", 1234, 0, 0, 0, 0 },
}
function GetNumGuildBankMoneyTransactions() return #moneyLog end
function GetGuildBankMoneyTransaction(i) return table.unpack(moneyLog[i]) end
function QueryGuildBankLog() end
fire("GUILDBANKLOG_UPDATE")
local gm = events("^gm1;")
assert(#gm == 4, #gm)
assert(has(RebirthTrackDB.events, "^gm1;guild:Rebirth Knights;%d+;deposit;Akuma;10000$"))
assert(has(RebirthTrackDB.events, "^gm1;guild:Rebirth Knights;%d+;repair;Roguebash;1234$"))
moneyLog[1][7], moneyLog[2][7] = 5, 5 -- leído 3 h más tarde
table.insert(moneyLog, 1, { "deposit", "Akuma", 10000, 0, 0, 0, 0 }) -- uno nuevo, igual a los otros
fire("GUILDBANKLOG_UPDATE")
assert(#events("^gm1;") == 5, #events("^gm1;"))
print("registro de oro del banco OK")
function GetGuildRosterMOTD() return "Raid jueves 21 h; traer pociones" end
function GetGuildInfoText() return "Reglas en\nel Discord" end
fire("GUILD_ROSTER_UPDATE")
assert(D[GK].gx1:match(";Raid jueves 21 h  traer pociones;Reglas en el Discord$"), D[GK].gx1)
function GetNumGuildEvents() return 1 end
function GetGuildEventInfo() return "promote", "Roguebash", "Healz", "Caballero", 0, 0, 1, 3 end
fire("GUILD_EVENT_LOG_UPDATE"); fire("GUILD_EVENT_LOG_UPDATE")
local ge = events("^ge1;")
assert(#ge == 1 and ge[1]:match("^ge1;guild:Rebirth Knights;%d+;promote;Roguebash;Healz;Caballero$"), ge[1])
print("guild OK")

-- Nada de lo anotado lleva «|» (WoW lo escapa al guardar y el sitio lee las líneas tal cual).
for _, c in pairs(D) do for _, l in pairs(c) do assert(not l:find("|", 1, true), l) end end
for _, l in ipairs(RebirthTrackDB.events) do assert(not l:find("|", 1, true), l) end
rt("datos")
print("datos OK")

-- Plan del personaje (RTP1): el texto que arma el sitio (shared/planText.ts) se lee con la misma
-- suma de control; lo copiado a medias no. Avance con lo que ve el juego.
local PLAN = table.concat({
  "RTP1;ab12;Roguebash;nightslayer;Orco;Rogue;pve;1", "P;mining;Minería",
  "S;mining;1;65;70;2657;Fundir cobre", "S;mining;65;125;60;2659;Fundir bronce", "M;mining;2770;70;Mena de cobre",
  "B;0;Asesinato", "B;1;Combate", "B;2;Sutileza", "T;0;1;1;3;3;Remate mejorado", "T;1;1;2;5;5;Precisión",
  "L;Aventura;2;3;Descanso profundo", "N;main de banda", "Z;f4d8b72e" }, "\n")
assert(ns.planCrc32("123456789") == "cbf43926", "crc32 como el de zip")
local blocks = ns.planParse("basura\n" .. PLAN .. "\n")
assert(#blocks == 1, "lee el plan del sitio")
local p = blocks[1].plan
assert(p.name == "Roguebash" and p.main and #p.profs == 1 and #p.profs[1].steps == 2 and #p.talents == 2 and #p.legacy == 1 and p.notes == "main de banda")
assert(#ns.planParse(PLAN:gsub("Fundir cobre", "Fundir plata")) == 0, "suma mal: no se lee")
function GetNumSkillLines() return 2 end
function GetSkillLineInfo(i) if i == 1 then return "Profesiones", true end return "Minería", false, nil, 80, 0, 0, 150 end
function GetNumTalentTabs() return 3 end
function GetNumTalents() return 1 end
function GetTalentInfo(tab) if tab == 1 then return "Remate mejorado", "", 1, 1, 3, 3 end if tab == 3 then return "Otro", "", 1, 1, 1, 5 end return "Precisión", "", 1, 2, 2, 5 end
function GetItemCount() return 12 end
local pr = ns.planProgress(p)
assert(pr.profs[1].rank == 80 and pr.profs[1].step == 2, "paso 2 con 80 de minería")
assert(pr.tal.planned == 8 and pr.tal.matched == 5 and pr.tal.spent == 6 and pr.tal.off == 1, "talentos contra el plan")
assert(pr.tal.next.t.name == "Precisión", "el próximo a tocar")
rt("plan " .. PLAN:gsub("\n", " ")) -- en una línea no es válido: abre la ventana igual y avisa
SlashCmdList.REBIRTHTRACK("plan")
assert(not RebirthTrackDB.plans or not next(RebirthTrackDB.plans), "nada pegado todavía")
click("Pegar plan")
for _, fr in ipairs(__frames or {}) do end
ns.openPlan(PLAN)
assert(RebirthTrackDB.plans.ab12, "queda guardado el pegado")
RebirthTrackPlans = { at = 1, plans = { (PLAN:gsub("ab12", "zz99"):gsub("Z;f4d8b72e", "Z;00000000")) } }
ns.planRefresh() -- uno de la app con la suma mal no rompe nada
for _, k in ipairs({ "Profesiones", "Talentos", "Legado", "Resumen" }) do click(k) end
-- Talentos como árbol: las ramas del juego con lo planeado encima (el plan es de pícaro, como el personaje).
function GetTalentTabInfo(tab) return ({ "Asesinato", "Combate", "Sutileza" })[tab], "icon" .. tab end
function GetNumTalents(tab) return tab == 1 and 2 or 1 end
function GetTalentInfo(tab, i)
  if tab == 1 and i == 1 then return "Remate mejorado", "ic1", 1, 1, 3, 3 end
  if tab == 1 and i == 2 then return "Golpes letales", "ic2", 3, 1, 0, 5 end
  if tab == 3 then return "Otro", "ic3", 1, 1, 1, 5 end
  return "Precisión", "ic4", 1, 2, 2, 5
end
function GetTalentPrereqs(tab, i) if tab == 1 and i == 2 then return 1, 1 end end
ns.openPlan(PLAN)
ns.openPlan(nil, "talents")
local D2 = ns._planDraw
assert(D2.canDraw(blocks[1].plan), "mismo pícaro: se dibuja")
local g = D2.grid()
assert(g.shown and #g.trees == 3, "tres ramas")
local c1 = g.trees[1].cells
assert(c1[1].rank.text == "3/3" and c1[2].rank.text == "", "Remate mejorado listo; Golpes letales sin plan")
assert(g.trees[2].cells[1].rank.text == "2/5", "Precisión a medias")
assert(g.trees[3].cells[1].rank.text == "1", "Otro: fuera del plan")
assert(g.trees[1].lines[1] and g.trees[1].lines[1].shown, "flecha del requisito")
assert(g.trees[1].title.text:find("Asesinato", 1, true), "nombre de la rama")
-- Otra clase: el árbol sale del plan (sin lo gastado, que es de otro personaje).
local realUnitClass = UnitClass
UnitClass = function() return "Mago", "MAGE" end
ns.planRefresh()
assert(g.shown and g.trees[1].cells[1].rank.text == "0/3", "otra clase: árbol armado con el plan")
-- Con el plan completo del sitio (0.9.56): también los de rango 0, con ícono y requisito.
local FULL = table.concat({
  "RTP1;ff01;Roguebash;nightslayer;Orco;Rogue;pve;1",
  "B;0;Asesinato", "T;0;1;1;3;3;Remate mejorado;;Improved Eviscerate;ability_warrior_decisivestrike;",
  "T;0;2;1;0;5;Golpes letales;;Lethality;ability_criticalstrike;1.1",
  "L;Aventura;2;5;Bien descansado;Well Rested;spell_nature_sleep", "L;Aventura;0;2;Alerta;High Alert;ability_hunter_eagleeye" }, "\n")
FULL = FULL .. "\nZ;" .. ns.planCrc32(FULL)
local fp = ns.planParse(FULL)[1].plan
assert(fp.talents[2].icon == "ability_criticalstrike" and fp.talents[2].pre == "0-1-1" and fp.legacy[2].icon == "ability_hunter_eagleeye", "lee ícono y requisito")
D2.drawLegacy(fp)
local lg = D2.lgrid().trees[1].cells
local sawIcon = false
for _, cb in ipairs(lg) do if cb.icon and cb.icon.shown and cb.c and cb.c.pk.en == "Well Rested" then sawIcon = true; assert(cb.rank.text == "2/5", "sin leer el juego: lo planeado") end end
assert(sawIcon, "el Legado con el ícono del plan")
UnitClass = realUnitClass
ns.openPlan(nil, "summary")
assert(not g.shown, "otra pestaña: sin árbol")
click("Borrar pegados"); assert(not next(RebirthTrackDB.plans))
print("plan OK")

-- Consejo de botín con botín maestro: el looter levanta todo (cada rareza a su destino), pide
-- intenciones, cada uno responde BiS (con nota), Mejora menor o Paso según las reglas de la guild, el
-- consejo elige y el looter entrega por intercambio (en rango) o queda pendiente; todo queda anotado.
local LC = ns._council; ns.debug = true
local ITEMS = {
  [19019] = { "Furia de los vientos", "|cffff8000|Hitem:19019::::::::60:::::|h[Furia de los vientos]|h|r", 5, 80, "", "", "", 1, "INVTYPE_WEAPON", 1, 0, 2, 7 },
  [16866] = { "Yelmo de ira", "|cffa335ee|Hitem:16866::::::::60:::::|h[Yelmo de ira]|h|r", 4, 76, "", "", "", 1, "INVTYPE_HEAD", 1, 0, 4, 4 },
  [16800] = { "Botas arcanas", "|cffa335ee|Hitem:16800::::::::60:::::|h[Botas arcanas]|h|r", 4, 66, "", "", "", 1, "INVTYPE_FEET", 1, 0, 4, 1 },
  [16830] = { "Brazales de cuero", "|cffa335ee|Hitem:16830::::::::60:::::|h[Brazales de cuero]|h|r", 4, 66, "", "", "", 1, "INVTYPE_WRIST", 1, 0, 4, 2 },
  [12345] = { "Espada vieja", "|cff0070dd|Hitem:12345|h[Espada vieja]|h|r", 3, 60, "", "", "", 1, "INVTYPE_WEAPON", 1, 0, 2, 7 },
  [18256] = { "Receta rara", "|cff0070dd|Hitem:18256|h[Receta rara]|h|r", 3, 60, "", "", "", 1, "", 1, 0, 9, 0 },
  [7076] = { "Esencia de tierra", "|cff1eff00|Hitem:7076|h[Esencia de tierra]|h|r", 2, 55, "", "", "", 1, "", 1, 0, 7, 0 },
}
function GetItemInfo(s) local d = ITEMS[tonumber(tostring(s):match("item:(%d+)"))]; if d then return table.unpack(d) end end
function GetInventoryItemLink(_, slot) if slot == 16 or slot == 17 then return ITEMS[12345][2] end end
function IsInRaid() return true end
function IsInGroup() return true end
function UnitIsGroupLeader() return true end
function GetLootMethod() return "master" end
function IsInInstance() return true, "raid" end
function GetInstanceInfo() return "Núcleo de Magma", "raid", 9, "40 jugadores", 40, 0, false, 409 end
local loot = { 19019, 16866, 16800, 12345, 18256, 7076 }
function GetNumLootItems() return #loot end
function GetLootSlotLink(i) return ITEMS[loot[i]][2] end
function GetLootThreshold() return 2 end
function GetLootSourceInfo() return "Creature-0-1-409-1-12056-1" end
given = {}
function GiveMasterLoot(slot, i) table.insert(given, { slot, i }) end
function GetMasterLootCandidate(slot, i) return ({ "Tanque", "Roguebash", "Healz" })[i] end
said = {}
function SendChatMessage(msg, chan) table.insert(said, { msg, chan }) end
local classes = { Roguebash = "ROGUE", Healz = "PRIEST", Tanque = "WARRIOR", Druidito = "DRUID" }
function UnitClass(u) local n = (u == "player" or not u) and "Roguebash" or tostring(u):gsub("%-.*", ""); return "x", classes[n] end
local raid = { "Roguebash", "Healz", "Tanque", "Druidito" }
function GetNumGroupMembers() return #raid end
function GetRaidRosterInfo(i) return raid[i] end
local realUnitName = UnitName
function UnitName(u) local i = tostring(u or ""):match("^raid(%d+)$"); if i then return raid[tonumber(i)] end; if u == "NPC" then return tradeWith end; return realUnitName(u) end
local near = { Tanque = true }
function CheckInteractDistance(u, d) local i = tostring(u):match("^raid(%d+)$"); return d == 2 and i and near[raid[tonumber(i)]] or false end
traded = {}
function InitiateTrade(u) table.insert(traded, u) end
local bags = { [0] = { [3] = ITEMS[19019][2], [4] = ITEMS[16866][2], [5] = ITEMS[16800][2] } }
C_Container = { GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end, GetContainerItemLink = function(b, s) return bags[b] and bags[b][s] end,
  PickupContainerItem = function(b, s) picked = { b, s } end }
tradeSlots = {}
function ClickTradeButton(i) table.insert(tradeSlots, { i, picked }) end
ERR_TRADE_COMPLETE = "Intercambio completo."
local function lc(prefix) local out = {}; for _, l in ipairs(RebirthTrackDB.council) do if l:match(prefix) then out[#out + 1] = l end end; return out end
local function sentLC(kind) local out = {}; for _, m in ipairs(sentAddon) do if m[1] == "RTLC" and m[2]:sub(1, 2) == kind .. ";" then out[#out + 1] = m end end; return out end

-- Reglas por defecto: armadura principal, la más liviana con límite, la más pesada no; armas de la clase.
local R0 = LC.rules()
assert(R0.council == 4 and R0.de == 2 and R0.rest == "bank", "umbrales por defecto: épico al consejo, poco común a desencantar")
assert(LC.verdict("item:16866", "WARRIOR") == 2 and LC.verdict("item:16866", "ROGUE") == 0, "placas: guerrero sí, pícaro no")
assert(LC.verdict("item:16800", "ROGUE") == 1 and LC.verdict("item:16800", "PRIEST") == 2, "tela para un pícaro: solo Mejora menor")
assert(LC.verdict("item:19019", "PRIEST") == 0 and LC.verdict("item:19019", "ROGUE") == 2, "espada de una mano: sacerdote no")
-- WoW Forever / Retail 12.0: sin la global GetItemInfo, solo C_Item.GetItemInfo.
do
  local g, ci = GetItemInfo, C_Item
  C_Item = setmetatable({ GetItemInfo = g }, { __index = ci or {} }); GetItemInfo = nil
  assert(LC.verdict("item:16866", "ROGUE") == 0 and LC.verdict("item:16800", "ROGUE") == 1, "sin GetItemInfo global: usa C_Item")
  GetItemInfo, C_Item = g, ci
end
local enc = LC.encodeRules(R0)
local back = LC.decodeRules(enc)
assert(LC.encodeRules(back) == enc and enc:match("^v1\tWARRIOR=1112"), enc)
-- Destino por rareza (las reglas compartidas, sx1 lr): legendario/épico al consejo, raro y poco común a desencantar,
-- salvo recetas y materiales (al banco).
assert(LC.destination("item:19019") == "council" and LC.destination("item:12345") == "de", "raro: desencantar")
assert(LC.destination("item:18256") == "bank" and LC.destination("item:7076") == "bank", "recetas y materiales nunca se desencantan")
local r2 = LC.decodeRules(enc); r2.ov[3] = "looter"; r2.enchanter = "Druidito-Nightslayer"; r2.always[12345] = true
ns.shared.put("lr", "rules", LC.encodeRules(r2), { force = true })
assert(LC.rules().enchanter == "Druidito-Nightslayer" and LC.destination("item:12345") == "council", "siempre al consejo gana")
assert(#ns.shared.list("lr") == 1, "las reglas van por los datos compartidos (sx1 lr)")

fire("ENCOUNTER_END", 663, "Lucifron", 9, 40, 1)
fire("LOOT_OPENED")
assert(#LC.pending() == 6, "lo que salió, a levantar")
click("Levantar todo (6)")
assert(#given == 6 and given[1][2] == 2, "el looter se da todo a sí mismo")
local s = LC.current()
assert(s and s.mlName == "Roguebash-Nightslayer" and s.boss == "Lucifron", "abre el consejo con el jefe")
assert(#lc("^ld1;") == 6 and lc("^ld1;")[1]:match(";1;item:19019::::::::60;80;INVTYPE_WEAPON;Roguebash%-Nightslayer;c$"), lc("^ld1;")[1])
-- La receta (rara: «al looter» por rareza) y el material (no se desencanta: al banco), al instante; la espada
-- rara, «siempre al consejo».
assert(s.items[5].award.how == "self" and s.items[5].delivered and s.items[6].award.how == "bank" and s.items[6].delivered, "al looter y al banco, entregado")
assert(not s.items[4].award and s.items[4].dest == "council", "siempre al consejo")
assert(#LC.unasked(s) == 4 and not s.items[1].asked, "nada pedido todavía")

-- Pedir intenciones: Alt+clic sobre el ítem (bolsas o cadáver) o desde la ventana. Mayús+Alt no.
function IsAltKeyDown() return true end
function IsShiftKeyDown() return true end
LC.shiftClick(ITEMS[19019][2])
assert(not s.items[1].asked, "Mayús+Alt+clic no hace nada (Mayús es el link al chat)")
IsShiftKeyDown = nil
LC.shiftClick(ITEMS[19019][2])
assert(s.items[1].asked and #lc("^lp1;") == 1 and #sentLC("P") == 1, "Alt+clic pide por ese ítem")
LC.shiftClick("|cffa335ee|Hitem:16830::::::::60:::::|h[Brazales de cuero]|h|r") -- de las bolsas: se suma y se pide
assert(s.items[7] and s.items[7].asked and s.items[7].dest == "council", "lo de las bolsas también")
IsAltKeyDown = nil
LC.refresh(true, 2)
click("Pedir todos (3)")
assert(s.items[2].asked and s.items[3].asked and s.items[4].asked, "pedir todos")

-- Lo propio: lo que tengo puesto, y BiS con la nota (hasta 300 letras).
local eq, delta = LC.equippedFor("INVTYPE_WEAPON", 80)
assert(eq == "12345@60,12345@60" and delta == 20, eq .. " " .. tostring(delta))
LC.respond(s, 1, "bis", "para; mi | main")
assert(lc("^lr1;")[1]:match(";1;Roguebash%-Nightslayer;bis;20;12345@60,12345@60;para  mi   main$"), lc("^lr1;")[1])
LC.respond(s, 2, "bis", ""); assert(not s.items[2].responses["Roguebash-Nightslayer"], "un pícaro no pide placas")
LC.respond(s, 2, "upgrade", ""); assert(not s.items[2].responses["Roguebash-Nightslayer"], "ni Mejora menor")
LC.respond(s, 2, "pass", ""); assert(s.items[2].responses["Roguebash-Nightslayer"].kind == "pass", "pasar se puede siempre")
LC.respond(s, 3, "bis", ""); assert(not s.items[3].responses["Roguebash-Nightslayer"], "tela: un pícaro no pide BiS")
LC.respond(s, 3, "upgrade", "no va"); assert(s.items[3].responses["Roguebash-Nightslayer"].note == "", "Mejora menor sí, sin nota")
local long = string.rep("á", 320)
assert(LC.letters(LC.note(long)) == 300, "la nota se corta en 300 letras (no bytes)")
local before = #sentLC("C")
LC.respond(s, 7, "bis", long)
assert(#sentLC("C") - before >= 3, "una nota larga va en trozos")
for _, m in ipairs(sentAddon) do if m[1] == "RTLC" then assert(#m[2] <= 255, "cada mensaje entra en 255: " .. #m[2]) end end

-- Lo de otros por el canal (con la nota larga en trozos), y lo que no les toca no entra.
local sid = s.sid
fire("CHAT_MSG_ADDON", "RTLC", "R;" .. sid .. ";1;Tanque-Nightslayer;upgrade;30;;", "RAID", "Tanque-Nightslayer")
fire("CHAT_MSG_ADDON", "RTLC", "R;" .. sid .. ";1;Otro-Nightslayer;bis;;;", "RAID", "Healz-Nightslayer") -- se hace pasar por otro
fire("CHAT_MSG_ADDON", "RTLC", "R;" .. sid .. ";2;Healz-Nightslayer;bis;10;;", "RAID", "Healz-Nightslayer") -- placa: no
fire("CHAT_MSG_ADDON", "RTLC", "R;" .. sid .. ";3;Healz-Nightslayer;bis;10;;;2", "RAID", "Healz-Nightslayer") -- con nota en 2 trozos
assert(not s.items[3].responses["Healz-Nightslayer"], "espera los trozos de la nota")
fire("CHAT_MSG_ADDON", "RTLC", "C;" .. sid .. ";3;Healz-Nightslayer;2;2;del BiS.", "RAID", "Healz-Nightslayer")
fire("CHAT_MSG_ADDON", "RTLC", "C;" .. sid .. ";3;Healz-Nightslayer;1;2;Son las últimas ", "RAID", "Healz-Nightslayer")
assert(s.items[3].responses["Healz-Nightslayer"].note == "Son las últimas del BiS.", tostring(s.items[3].responses["Healz-Nightslayer"] and s.items[3].responses["Healz-Nightslayer"].note))
fire("CHAT_MSG_ADDON", "RTLC", "R;" .. sid .. ";2;Tanque-Nightslayer;bis;8;;", "RAID", "Tanque-Nightslayer")
assert(not s.items[2].responses["Healz-Nightslayer"] and s.items[2].responses["Tanque-Nightslayer"], "la placa solo la pide quien usa placas")
assert(not s.items[1].responses["Otro-Nightslayer"])
LC.openToAll(s, 2) -- el looter la libera a todos
fire("CHAT_MSG_ADDON", "RTLC", "R;" .. sid .. ";2;Healz-Nightslayer;upgrade;10;;", "RAID", "Healz-Nightslayer")
assert(s.items[2].open and s.items[2].responses["Healz-Nightslayer"], "liberado: cualquiera pide")

-- El consejo lo arma el looter (y se recuerda para la próxima noche).
LC.setCouncil(s, { "Healz-Nightslayer" }, true)
assert(#lc("^lm1;") == 1 and RebirthTrackDB.councilMembers[1] == "Healz-Nightslayer", "consejo anotado y recordado")
fire("CHAT_MSG_ADDON", "RTLC", "A;" .. sid .. ";1;Tanque-Nightslayer;upgrade;trade;Tanque-Nightslayer", "RAID", "Tanque-Nightslayer")
assert(not s.items[1].award, "elige solo el consejo")

-- Lo que sabe la web (Plans.lua) y el orden: BiS primero, después la prioridad del sitio.
RebirthTrackCouncil = { at = 1, ranks = { 0, 1 }, players = { anniversary = { "Tanque-Nightslayer;knight;4;0", "Healz-Night slayer;recruit;4;3" } } }
local c = LC.candidates(s, s.items[1])
assert(c[1].name == "Roguebash-Nightslayer" and c[2].name == "Tanque-Nightslayer" and c[2].rank == "knight", c[1].name .. c[2].name)
local P = ns.councilPriorityLess
assert(P({ rank = "knight", delta = 5, today = 0, received = 0, attended = 1 }, { rank = "renegade", delta = 50, today = 0, received = 0, attended = 1 }), "el Renegado último")

-- Elegir: alguien del consejo elige; si el ganador está en rango, el looter abre el intercambio con el ítem puesto.
fire("CHAT_MSG_ADDON", "RTLC", "A;" .. sid .. ";1;Tanque-Nightslayer;upgrade;trade;Healz-Nightslayer", "RAID", "Healz-Nightslayer")
assert(s.items[1].award.to == "Tanque-Nightslayer" and s.items[1].award.by == "Healz-Nightslayer" and not s.items[1].delivered, "eligió el consejo")
LC.refresh(true, 1)
click("Entregar")
assert(traded[#traded] == "raid3", "abre el intercambio con Tanque")
tradeWith = "Tanque"
fire("TRADE_SHOW")
assert(tradeSlots[1][1] == 1 and tradeSlots[1][2][2] == 3, "pone el ítem en el intercambio")
fire("UI_INFO_MESSAGE", 0, ERR_TRADE_COMPLETE)
assert(s.items[1].delivered and #lc("^lg1;") == 1, "entregado")
-- Fuera de rango: queda anotado y la entrega pendiente.
LC.award(s, 3, "Healz-Nightslayer", "bis")
assert(s.items[3].award.how == "trade" and not s.items[3].delivered and #traded == 1, "Healz lejos: pendiente")
near.Healz = true
assert(LC.deliver(s, 3) and #traded == 2, "cuando entra en rango, se entrega")
-- El looter se lo queda: registrado al instante, sin intercambio.
LC.award(s, 7, "Roguebash-Nightslayer", "bis")
assert(s.items[7].award.how == "self" and s.items[7].delivered, "se lo queda el looter")
-- Desencantar: al encantador de las reglas.
LC.refresh(true, 4)
click("Desencantar")
assert(s.items[4].award.how == "de" and s.items[4].award.to == "Druidito-Nightslayer", "al encantador")

-- Con botín maestro, las tiradas no cuentan (el consejo decide).
assert(ns.councilRoll("Tanque", 50, 1, 100).none)

-- Si el juego rechaza los mensajes de addon: anuncia en el chat y se responde por susurro.
C_ChatInfo.SendAddonMessage = function() return 3 end
fire("CHAT_MSG_ADDON", "RTLC", "Q;" .. sid, "RAID", "Healz-Nightslayer")
assert(said[#said][1]:find("Consejo", 1, true), "anuncia los ítems en la banda: " .. said[#said][1])
fire("CHAT_MSG_WHISPER", "2 mejora la quiero", "Druidito-Nightslayer")
assert(s.items[2].responses["Druidito-Nightslayer"].kind == "upgrade", "por susurro")
C_ChatInfo.SendAddonMessage = function(p, msg, chan, to) table.insert(sentAddon, { p, msg, chan, to }) end
LC.setBlocked(false)

-- Mientras se esperan respuestas: quiénes faltan, recordarles y cerrar las respuestas (lz1 / Z).
local _, nn = LC.addItems({ { item = "item:16800", looter = "Roguebash-Nightslayer", dest = "council" } })
local k = nn[1]
LC.ask(s, { k })
local _, miss = LC.eligible(s, s.items[k])
assert(#miss == 3, "faltan 3: " .. #miss)
local nW = #sentLC("W"); LC.remind(s, k)
assert(#sentLC("W") == nW + 1, "recordar a los que faltan")
LC.stopAnswers(s, k)
assert(s.items[k].stopped and #lc("^lz1;") == 1 and #sentLC("Z") == 1, "cerrar respuestas")
fire("CHAT_MSG_ADDON", "RTLC", "R;" .. sid .. ";" .. k .. ";Tanque-Nightslayer;upgrade;;;", "RAID", "Tanque-Nightslayer")
assert(not s.items[k].responses["Tanque-Nightslayer"], "cerradas: no entra nada más")
local noans = 0
for _, x in ipairs(LC.candidates(s, s.items[k])) do if x.kind == "noans" then noans = noans + 1 end end
assert(noans == 3, "los que faltan salen «sin respuesta»")
-- Ajustes de la sesión (los guarda el looter).
assert(LC.opt("hide") and LC.opt("chat") and LC.opt("trade"), "ajustes por defecto")
LC.setOpt("chat", false)
assert(not LC.opt("chat") and RebirthTrackDB.councilOpts.chat == false, "avisar en el chat: apagado")
LC.setOpt("chat", true)
-- Las 2 h para intercambiar: 10 min antes, aviso al looter y al ganador (V).
local function pendN(n) for _, e in ipairs(LC.allPending()) do if e.n == n then return true end end return false end
assert(pendN(3) and pendN(4), "lo de Healz (y lo del encantador) sigue pendiente")
s.items[3].addedAt = time() - 7200 + 300
LC.checkExpiry(); LC.checkExpiry()
assert(#sentLC("V") == 1, "avisa una sola vez")
assert(LC.summaryText(s):find("Healz", 1, true) and LC.summaryText(s):find("\n", 1, true), LC.summaryText(s))

-- Cerrar (desde el resumen de la noche), y tras un /reload el estado se arma de nuevo con lo anotado.
click("Cerrar consejo")
assert(LC.current(), "el botón abre el resumen; todavía no cierra")
click("Terminar el consejo")
assert(not LC.current(), "cerrado")
assert(pendN(3), "lo pendiente sigue después de cerrar")
LC.rebuild()
local again = LC.state.sessions[sid]
assert(again and again.closed and again.items[1].delivered and again.items[3].award.to == "Healz-Nightslayer" and again.items[2].open, "se rearma igual")
assert(again.council[1] == "Healz-Nightslayer" and again.items[3].responses["Healz-Nightslayer"].note == "Son las últimas del BiS.")
for _, l in ipairs(RebirthTrackDB.council) do assert(not l:find("|", 1, true), l) end
-- La próxima noche, el consejo recordado.
rt("loot pedir |cffa335ee|Hitem:16866::::::::60:::::|h[Yelmo de ira]|h|r")
local s2 = LC.current()
assert(s2 and s2.sid ~= sid and s2.council[1] == "Healz-Nightslayer" and s2.items[1].asked, "/rt loot pedir abre otro con el consejo recordado")
-- Ventanas de reglas y del consejo.
do -- la ventana de reglas abre achicada si no entra en la pantalla (y respeta la escala guardada)
  local gw, gh = UIParent.GetWidth, UIParent.GetHeight
  UIParent.GetWidth = function() return 1365 end; UIParent.GetHeight = function() return 600 end
  local f = { GetWidth = function() return 724 end, GetHeight = function() return 734 end, SetScale = function(self, v) self.sc = v end }
  ns.ui.fitScreen(f, "pruebaFit")
  assert(f.sc and math.abs(f.sc - 540 / 734) < 0.001, "fitScreen achica a lo que entra: " .. tostring(f.sc))
  RebirthTrackDB.winScale = RebirthTrackDB.winScale or {}; RebirthTrackDB.winScale.pruebaFit = 1.2; f.sc = nil
  ns.ui.fitScreen(f, "pruebaFit"); assert(f.sc == nil, "con escala guardada no la toca")
  RebirthTrackDB.winScale.pruebaFit = nil
  UIParent.GetWidth, UIParent.GetHeight = gw, gh
end
ns.openLootRules(); click("Guardar")
do
  local mw = ns.openCouncilMembers()
  local first = mw.checks[1]
  assert(first.who and LC.current() and first.who == LC.current().mlName and first:GetChecked(), "el botín maestro, primero y marcado")
end
-- Dado sin «Adjudicar»: por intercambio a mano o desde la ventana de botín, queda en quien lo recibió.
do
  local s = LC.current()
  local _, g = LC.addItems({ { item = "item:16830", dest = "council" }, { item = "item:16830", dest = "council" }, { item = "item:7076", dest = "council" } })
  ns.councilTraded("Tanque", { 16830 })
  local a, b, c3 = s.items[g[1]], s.items[g[2]], s.items[g[3]]
  assert(a.award.to == "Tanque-Nightslayer" and a.award.how == "trade" and a.delivered and not b.award, "una entrega, una copia")
  ns.councilLooted("Healz", 7076)
  assert(c3.award.to == "Healz-Nightslayer" and c3.award.how == "ml" and c3.delivered, "botín maestro directo")
  -- Era para uno y se lo dio a otro: queda el que lo recibió.
  LC.award(s, g[2], "Healz-Nightslayer", "bis")
  ns.councilTraded("Druidito", { 16830 })
  assert(b.award.to == "Druidito-Nightslayer" and b.delivered, b.award.to)
  ns.councilTraded("Tanque", { 16830, 99999 }) -- ya no queda ninguno pendiente
  assert(b.award.to == "Druidito-Nightslayer" and a.award.to == "Tanque-Nightslayer")
  -- Se lo quedó y más tarde se lo dio a otro.
  local _, g2 = LC.addItems({ { item = "item:16831", dest = "council" } })
  local k = s.items[g2[1]]
  LC.award(s, g2[1], s.mlName, "bis")
  assert(k.award.how == "self" and k.delivered)
  ns.councilTraded("Tanque", { 16831 })
  assert(k.award.to == "Tanque-Nightslayer" and k.award.how == "trade" and k.delivered, k.award.to)
end
UnitName = realUnitName; GetNumGroupMembers = function() return 0 end
-- Modo demo: un consejo de prueba vacío, que se llena con Alt+clic; no se guarda nada.
local before = #RebirthTrackDB.council
ns.councilCommand("demo")
local ds = LC.current()
assert(ds and ds.sid == "demo" and LC.state.sessions.demo and not next(ds.items), "demo abierto y vacío")
assert(ns.councilCanRun(), "en el demo llevo el consejo")
ns.councilCommand("demo off")
assert(not LC.state.sessions.demo and #RebirthTrackDB.council == before, "demo apagado, sin guardar")
-- WoW Forever: «Nombre Apellido». El looter (UnitName da solo «Roguebash») y la lista del grupo
-- («Roguebash Dwimorberg») son la misma persona: aparece una vez, marcado, y con el nombre completo.
do
  local gun, gn, gri, inr = GetUnitName, GetNumGroupMembers, GetRaidRosterInfo, IsInRaid
  GetUnitName = function(u) if u == "player" or u == "raid1" then return "Roguebash Dwimorberg" end if u == "raid2" then return "Healz Lopez" end end
  local un = UnitName
  UnitName = function(u) if u == "raid1" then return "Roguebash" end if u == "raid2" then return "Healz" end return un(u) end
  IsInRaid = function() return true end
  GetNumGroupMembers = function() return 2 end
  GetRaidRosterInfo = function(i) if i == 1 then return "Roguebash Dwimorberg", 2, 1, 60, "Pícaro", "ROGUE" end return "Healz Lopez", 0, 1, 60, "Sacerdote", "PRIEST" end
  local mw = ns.openCouncilMembers()
  local shownN, mlRow = 0, nil
  for _, c in ipairs(mw.checks) do if c:IsShown() then shownN = shownN + 1 end end
  mlRow = mw.checks[1].shown and mw.checks[1]:GetChecked() and mw.checks[1]
  assert(shownN == 2, "el looter no aparece dos veces: " .. shownN)
  assert(mlRow and mlRow.text == "Roguebash Dwimorberg", "con el nombre completo: " .. tostring(mlRow and mlRow.text))
  GetUnitName, GetNumGroupMembers, GetRaidRosterInfo, IsInRaid, UnitName = gun, gn, gri, inr, un
  mw:Hide()
end
-- Lista de integrantes: una columna con la rueda del mouse; lo marcado se mantiene al desplazar.
do
  local gn, gri = GetNumGroupMembers, GetRaidRosterInfo
  GetNumGroupMembers = function() return 30 end
  GetRaidRosterInfo = function(i) if i == 1 then return "Roguebash", 2, 1, 60, "Pícaro", "ROGUE" end return "Miembro" .. i, 0, 1, 60, "Guerrero", "WARRIOR" end
  local mw = ns.openCouncilMembers()
  local shown = 0
  for _, c in ipairs(mw.checks) do if c:IsShown() then shown = shown + 1 end end
  assert(shown > 3 and shown < 30, "solo las filas que entran: " .. shown)
  local second = mw.checks[2]
  local who2 = second.who
  second.scripts.OnClick(second)
  mw.scripts.OnMouseWheel(mw, -1)
  assert(mw.checks[2].who ~= who2, "la rueda desplaza la lista")
  mw.scripts.OnMouseWheel(mw, 1)
  assert(mw.checks[2].who == who2 and mw.checks[2]:GetChecked(), "lo marcado sigue marcado al volver")
  mw.save.scripts.OnClick(mw.save)
  local found = false
  for _, c in ipairs(LC.current().council or {}) do if c == who2 then found = true end end
  assert(found, "se guarda lo marcado: " .. tostring(who2))
  GetNumGroupMembers, GetRaidRosterInfo = gn, gri
end
-- Al pasar a botín maestro (siendo yo el botín maestro) sale un aviso: a la escucha de Alt+clic.
do
  local said = {}
  local oldSay = ns.say; ns.say = function(m) said[#said + 1] = m end
  ns._councilModeOn = nil
  ns._councilModeCheck()
  assert(said[1] and said[1]:find("Alt+clic", 1, true), "avisa el modo consejo: " .. tostring(said[1]))
  ns._councilModeCheck()
  assert(#said == 1, "no repite el aviso")
  local m = GetLootMethod; GetLootMethod = function() return "group" end
  UnitIsGroupLeader = function() return false end
  ns._councilModeCheck()
  assert(said[2] and said[2]:find("apagado", 1, true), "y avisa al salir")
  GetLootMethod = m; UnitIsGroupLeader = function() return true end
  ns.say = oldSay
  -- «Recordar»: un cartel con a quiénes; al aceptar se manda.
  local shownTxt, dlg
  local oldDlgs, oldShow = StaticPopupDialogs, StaticPopup_Show
  StaticPopupDialogs = {}; StaticPopup_Show = function(k, txt, _, data) shownTxt = txt; dlg = { k = k, data = data } end
  local gn, gri = GetNumGroupMembers, GetRaidRosterInfo
  GetNumGroupMembers = function() return 2 end
  GetRaidRosterInfo = function(i) if i == 1 then return "Roguebash", 2, 1, 60, "Pícaro", "ROGUE" end return "Faltón", 0, 1, 60, "Guerrero", "WARRIOR" end
  local s0, nums0 = LC.addItems({ { item = "item:16866", dest = "council" } })
  LC.ask(s0, nums0)
  local n0 = nums0[1]
  do
    sentAddon = {}
    ns._councilConfirmRemind(s0, n0)
    assert(shownTxt and shownTxt:find("faltan", 1, true) and dlg.k == "RT_COUNCIL_REMIND", "cartel antes de recordar")
    assert(#sentAddon == 0, "sin aceptar no se manda nada")
    StaticPopupDialogs.RT_COUNCIL_REMIND.OnAccept(nil, dlg.data)
    local w = false; for _, m in ipairs(sentAddon) do if m[2]:match("^W;") then w = true end end
    assert(w, "al aceptar se recuerda")
    assert(shownTxt:find("Faltón", 1, true), "lista a los que faltan")
  end
  -- Fuera del grupo: quien estaba al pedirse el ítem y después salió sigue recibiendo el pedido y respondiendo.
  do
    local inG = 3
    GetNumGroupMembers = function() return inG end
    GetRaidRosterInfo = function(i)
      local r = ({ { "Roguebash", 2, 1, 60, "Pícaro", "ROGUE" }, { "Faltón", 0, 1, 60, "Guerrero", "WARRIOR" }, { "Healz", 0, 1, 60, "Sacerdote", "PRIEST" } })[i]
      if r then return table.unpack(r) end
    end
    local s1, ns1 = LC.addItems({ { item = "item:16866", dest = "council" } })
    local k = ns1[1]
    LC.ask(s1, ns1)
    inG = 1 -- Faltón (de afuera de la hermandad) y Healz (de la hermandad) se van
    local _, miss = LC.eligible(s1, s1.items[k])
    local missTxt = table.concat(miss, ",")
    assert(missTxt:find("Faltón", 1, true), "los de afuera siguen faltando: " .. missTxt)
    sentAddon = {}
    LC.remind(s1, k)
    local byWho = {}
    for _, m in ipairs(sentAddon) do
      local to = m[2]:match("^Y;([^;]*);")
      if to then byWho[to] = byWho[to] or {}; table.insert(byWho[to], { msg = m[2], chan = m[3], to = m[4] }) end
    end
    local fal, hea = byWho["Faltón-Nightslayer"], byWho["Healz-Nightslayer"]
    assert(fal and fal[1].chan == "WHISPER" and fal[1].to, "a quien no es de la hermandad, por susurro")
    assert(hea and hea[1].chan == "GUILD", "a la hermandad, por el canal de la hermandad")
    local kinds = ""
    for _, e in ipairs(fal) do kinds = kinds .. e.msg:match("^Y;[^;]*;(%u)") end
    assert(kinds:find("^SIP") and kinds:find("W"), "primero el consejo, el ítem y el pedido, después el recordatorio: " .. kinds)
    -- Responde de afuera: se anota y el botín maestro la reenvía al grupo.
    sentAddon = {}
    LC.onMessage("RTLC", "Y;Roguebash-Nightslayer;R;" .. s1.sid .. ";" .. k .. ";Faltón-Nightslayer;pass;;;", "WHISPER", "Faltón-Nightslayer")
    assert(s1.items[k].responses["Faltón-Nightslayer"], "la respuesta de afuera cuenta")
    local relayed = false
    for _, m in ipairs(sentAddon) do if m[2]:match("^R;" .. s1.sid .. ";" .. k .. ";Faltón") and m[3] ~= "WHISPER" and m[3] ~= "GUILD" then relayed = true end end
    assert(relayed, "el botín maestro reenvía la respuesta al grupo")
    -- De afuera, sin haber estado: nada. Por la hermandad sin sobre o con otro destinatario: nada.
    LC.onMessage("RTLC", "Y;Roguebash-Nightslayer;R;" .. s1.sid .. ";" .. k .. ";Intruso-Nightslayer;pass;;;", "WHISPER", "Intruso-Nightslayer")
    assert(not s1.items[k].responses["Intruso-Nightslayer"], "quien no estuvo no puede responder de afuera")
    LC.onMessage("RTLC", "R;" .. s1.sid .. ";" .. k .. ";Healz-Nightslayer;bis;;;", "GUILD", "Healz-Nightslayer")
    assert(not s1.items[k].responses["Healz-Nightslayer"], "por la hermandad solo valen los mensajes con sobre")
    LC.onMessage("RTLC", "Y;Otro-Nightslayer;R;" .. s1.sid .. ";" .. k .. ";Healz-Nightslayer;bis;;;", "GUILD", "Healz-Nightslayer")
    assert(not s1.items[k].responses["Healz-Nightslayer"], "un sobre para otro no se lee")
    -- Del lado de quien salió: le llega por susurro y responde directo al botín maestro.
    local G = "Player-6065-0ABC"
    sentAddon = {}
    for _, m in ipairs({ "S;fa1;Lootero-Nightslayer;0;0;0;;;" .. G, "I;fa1;1;item:16866;66;INVTYPE_HEAD;Lootero-Nightslayer;c", "P;fa1;1" }) do
      LC.onMessage("RTLC", "Y;Roguebash-Nightslayer;" .. m, "WHISPER", "Lootero-Nightslayer")
    end
    local rs = LC.current()
    assert(rs and rs.sid == "fa1" and rs.items[1] and rs.items[1].asked, "el pedido llega fuera del grupo")
    sentAddon = {}
    LC.respond(rs, 1, "pass")
    local out = sentAddon[#sentAddon]
    assert(out and out[2]:match("^Y;Lootero%-Nightslayer;R;fa1;1;") and (out[3] == "WHISPER" or out[3] == "GUILD"), "la respuesta va directo al botín maestro: " .. tostring(out and out[2]))
    LC.onMessage("RTLC", "Y;Roguebash-Nightslayer;X;fa1", "WHISPER", "Lootero-Nightslayer")
  end
  -- El consejo va atado a una instancia: afuera no arranca uno nuevo.
  do
    local cur = LC.current()
    if cur and cur.ml == UnitGUID("player") then LC.closeSession(cur) end
    local inst = IsInInstance
    IsInInstance = function() return false end
    local before = #LC.state.order
    local sx = LC.addItems({ { item = "item:16866", dest = "council" } })
    assert(sx == nil and #LC.state.order == before, "afuera de una instancia no se arranca el consejo")
    assert(not ns.councilCanRun(), "afuera, sin consejo abierto, no lleva el consejo")
    IsInInstance = function() return true, "party" end
    local sy = LC.addItems({ { item = "item:16866", dest = "council" } })
    assert(sy and sy.ml == UnitGUID("player"), "adentro de la mazmorra, sí")
    IsInInstance = function() return false end
    assert(ns.councilCanRun(), "con el consejo abierto, afuera sigue pudiendo terminarlo")
    IsInInstance = inst
  end
  -- Quitar un ítem del consejo: pide confirmación, deja de estar y el número no se reusa.
  do
    local s2, ns2 = LC.addItems({ { item = "item:11135", dest = "council" } })
    local k = ns2[1]
    local shownK
    local oldShow = StaticPopup_Show
    StaticPopupDialogs = StaticPopupDialogs or {}
    StaticPopup_Show = function(key, txt, _, data) shownK = key; StaticPopupDialogs[key].OnAccept(nil, data) end
    sentAddon = {}
    LC.confirmRemove(s2, k)
    StaticPopup_Show = oldShow
    assert(shownK == "RT_COUNCIL_REMOVE" and not s2.items[k].item and s2.items[k].removed, "se quita con confirmación")
    local sentK = false
    for _, m in ipairs(sentAddon) do if m[2] == "K;" .. s2.sid .. ";" .. k then sentK = true end end
    assert(sentK, "se avisa al grupo que se quitó")
    local _, ns3 = LC.addItems({ { item = "item:11135", dest = "council" } })
    assert(ns3[1] == k + 1, "el número del quitado no se reusa")
    local found = false
    for _, l in ipairs(RebirthTrackDB.council) do if l:match("^lk1;[^;]*;%d+;" .. s2.sid .. ";" .. k .. "$") then found = true end end
    assert(found, "queda anotado como lk1")
    -- Del otro lado: lo quita también.
    local G = "Player-6065-0ABD"
    for _, m in ipairs({ "S;fb2;Lootero-Nightslayer;0;0;0;;;" .. G, "I;fb2;1;item:11135;35;;Lootero-Nightslayer;c", "K;fb2;1" }) do
      LC.onMessage("RTLC", m, "RAID", "Lootero-Nightslayer")
    end
    local rs = LC.current()
    assert(rs.sid == "fb2" and rs.items[1] and not rs.items[1].item, "al resto también se le quita")
    LC.onMessage("RTLC", "X;fb2", "RAID", "Lootero-Nightslayer")
  end
  -- A quien no decide, pedir o recordar le abre la lista de lo que le piden; a un integrante, el consejo.
  do
    local oldMy, opened, oldRun = ns.openMyLoot, nil, ns.councilCanRun
    ns.openMyLoot = function(tab) opened = tab end
    ns.councilCanRun = function() return false end -- acá no lleva el consejo
    local G = "Player-6065-0ABE"
    for _, m in ipairs({ "S;fc3;Lootero-Nightslayer;0;0;0;;;" .. G, "I;fc3;1;item:16866;66;INVTYPE_HEAD;Lootero-Nightslayer;c", "P;fc3;1" }) do
      LC.onMessage("RTLC", m, "RAID", "Lootero-Nightslayer")
    end
    assert(opened == "tonight", "a quien no decide se le abre «Mi botín»: " .. tostring(opened))
    opened = nil
    local cw = _G.RebirthTrackCouncilFrame
    if cw then cw:Hide() end
    LC.onMessage("RTLC", "W;fc3;1", "RAID", "Lootero-Nightslayer")
    cw = _G.RebirthTrackCouncilFrame
    assert(opened == nil and cw and cw.shown, "el recordatorio abre directo la ventana para responder")
    opened = nil
    ns.openCouncil("")
    assert(opened == "tonight", "/rt loot a quien no decide le abre su lista, no la vista del consejo")
    opened = nil
    LC.onMessage("RTLC", "M;fc3;Roguebash-Nightslayer", "RAID", "Lootero-Nightslayer")
    LC.onMessage("RTLC", "I;fc3;2;item:16866;66;INVTYPE_HEAD;Lootero-Nightslayer;c", "RAID", "Lootero-Nightslayer")
    LC.onMessage("RTLC", "P;fc3;2", "RAID", "Lootero-Nightslayer")
    assert(opened == nil and shownWindow and true, "a un integrante del consejo no se le abre «Mi botín»")
    -- La nota es de cada ítem: al pasar a otro no se arrastra.
    LC.refresh(true, 1)
    local w = _G.RebirthTrackCouncilFrame
    w.note:SetText("me falta el casco")
    LC.refresh(true, 2)
    assert(w.note:GetText() == "", "en otro ítem la nota arranca vacía: " .. tostring(w.note:GetText()))
    LC.refresh(true, 1)
    assert(w.note:GetText() == "me falta el casco", "al volver está lo que había escrito")
    LC.onMessage("RTLC", "X;fc3", "RAID", "Lootero-Nightslayer")
    -- «Abrir sola» apagado desde la ventana: pedir no la abre; el recordatorio y /rt loot, sí.
    ns.openMyLoot = oldMy
    -- 25 ítems que el juego todavía no cargó: nombre legible, se completan al llegar y se llega a todos con la rueda.
    do
      LC.onMessage("RTLC", "S;fc6;Lootero-Nightslayer;0;0;0;;;" .. G, "RAID", "Lootero-Nightslayer")
      for i = 1, 25 do
        LC.onMessage("RTLC", ("I;fc6;%d;item:%d::::::::60:1490;66;INVTYPE_HEAD;Lootero-Nightslayer;c"):format(i, 990000 + i), "RAID", "Lootero-Nightslayer")
        LC.onMessage("RTLC", "P;fc6;" .. i, "RAID", "Lootero-Nightslayer")
      end
      local mw = oldMy("tonight")
      local function txt(i) return mw.rows[i].name:GetText() end
      assert(txt(1):find("990001", 1, true) and not txt(1):find("item:", 1, true), "sin cargar no muestra el código: " .. txt(1))
      local after = C_Timer.After
      C_Timer.After = function(_, fn) fn() end
      ITEMS[990001] = { "Casco de prueba", "[Casco de prueba]", 4, 66, 60, "", "", 1, "INVTYPE_HEAD", 1, 1, 4, 2 }
      LC.event("GET_ITEM_INFO_RECEIVED", 990001, true)
      assert(txt(1) == "[Casco de prueba]", "al llegar el ítem se completa solo: " .. txt(1))
      LC.event("GET_ITEM_INFO_RECEIVED", 990002, false)
      C_Timer.After = after
      ITEMS[990001] = nil
      for _ = 1, 20 do mw.scripts.OnMouseWheel(mw, -1) end
      local last
      for _, r in ipairs(mw.rows) do if r.shown and r.n then last = r.n end end
      assert(last == 25, "con la rueda se llega al último: " .. tostring(last))
      LC.onMessage("RTLC", "X;fc6", "RAID", "Lootero-Nightslayer")
      mw:Hide()
    end
    local mw = ns.openMyLoot("tonight")
    mw.autoBtn.scripts.OnClick(mw.autoBtn)
    assert(ns.db().settings.myLootAuto == false, "el botón apaga la apertura automática")
    local oldAfter = C_Timer.After
    C_Timer.After = function(_, fn) fn() end
    ns.openMyLoot = function(tab) opened = tab or "sola" end
    opened = nil
    cw:Hide()
    for _, m in ipairs({ "S;fc4;Lootero-Nightslayer;0;0;0;;;" .. G, "I;fc4;1;item:16866;66;INVTYPE_HEAD;Lootero-Nightslayer;c", "P;fc4;1" }) do
      LC.onMessage("RTLC", m, "RAID", "Lootero-Nightslayer")
    end
    assert(opened == nil and not cw.shown, "apagado no se abre nada solo: " .. tostring(opened))
    LC.onMessage("RTLC", "W;fc4;1", "RAID", "Lootero-Nightslayer")
    assert(cw.shown, "el recordatorio se abre igual")
    ns.openCouncil("")
    assert(opened == "tonight", "/rt loot la abre igual")
    LC.onMessage("RTLC", "X;fc4", "RAID", "Lootero-Nightslayer")
    mw.autoBtn.scripts.OnClick(mw.autoBtn)
    assert(ns.db().settings.myLootAuto == true, "se vuelve a prender")
    opened = nil
    for _, m in ipairs({ "S;fc5;Lootero-Nightslayer;0;0;0;;;" .. G, "I;fc5;1;item:16866;66;INVTYPE_HEAD;Lootero-Nightslayer;c" }) do
      LC.onMessage("RTLC", m, "RAID", "Lootero-Nightslayer")
    end
    assert(opened == "sola", "prendido se abre con el primer ítem")
    LC.onMessage("RTLC", "X;fc5", "RAID", "Lootero-Nightslayer")
    C_Timer.After = oldAfter
    mw:Hide()
    ns.openMyLoot, ns.councilCanRun = oldMy, oldRun
  end
  GetNumGroupMembers, GetRaidRosterInfo = gn, gri
  StaticPopupDialogs, StaticPopup_Show = oldDlgs, oldShow
end
-- Quién lleva el consejo: con botín maestro, el botín maestro; sin él, el líder del grupo o banda.
do
  local m, lead, grp = GetLootMethod, UnitIsGroupLeader, IsInGroup
  GetLootMethod = function() return "group" end
  UnitIsGroupLeader = function() return true end
  assert(ns.councilCanRun(), "sin botín maestro, el líder lleva el consejo")
  UnitIsGroupLeader = function() return false end
  assert(not ns.councilCanRun(), "sin botín maestro, el que no es líder no")
  IsInGroup = function() return false end; UnitIsGroupLeader = function() return true end
  assert(not ns.councilCanRun(), "solo no hay consejo")
  GetLootMethod, UnitIsGroupLeader, IsInGroup = m, lead, grp
end
-- Esc en combate: SetPropagateKeyboardInput está bloqueada; la ventana armada peleando lo prepara al salir.
do
  local U = ns.ui
  local oldIC = InCombatLockdown
  local combat = true
  InCombatLockdown = function() return combat end
  local calls = 0
  local w = CreateFrame("Frame")
  w.SetPropagateKeyboardInput = function() if combat then error("ADDON_ACTION_BLOCKED") end calls = calls + 1 end
  w.EnableKeyboard = function() if combat then error("teclado tomado en combate") end end
  U.escClose(w)
  assert(calls == 0 and not w.scripts.OnKeyDown, "en combate no toca el teclado")
  combat = false
  fire("PLAYER_REGEN_ENABLED")
  assert(calls == 1 and w.scripts.OnKeyDown, "al salir de combate prepara el Esc")
  InCombatLockdown = oldIC
end
-- Brillo en las bolsas: lo saqueado en la instancia brilla para quien lleva el consejo, hasta sumarlo.
do
  local cc = C_Container
  C_Container = { GetContainerItemID = function(b, sl) return sl == 1 and 19019 or 5 end }
  local G = ns._lootGlow
  ns.lootGlowAdd(19019)
  local b1, b2 = CreateFrame("Button"), CreateFrame("Button")
  G.decorate(b1, 0, 1); G.decorate(b2, 0, 2)
  assert(G.glow(b1) and G.glow(b1):IsShown() and not G.glow(b2) and not rawget(b1, "rtGlow"), "brilla lo saqueado y nada más, sin escribir en el botón")
  local lead = UnitIsGroupLeader; local m = GetLootMethod
  GetLootMethod = function() return "group" end; UnitIsGroupLeader = function() return false end
  G.decorate(b1, 0, 1)
  assert(not G.glow(b1):IsShown(), "a quien no lleva el consejo no le brilla")
  GetLootMethod, UnitIsGroupLeader = m, lead
  RebirthTrackDB.lootGlow[19019] = time() - 7300
  G.decorate(b1, 0, 1)
  assert(not G.glow(b1):IsShown() and not RebirthTrackDB.lootGlow[19019], "pasadas las 2 h deja de brillar")
  C_Container = cc
end
-- Prueba con el grupo: en el demo, «Recordar» le abre la ventana al grupo con los ítems de mentira.
do
  local savedN = #RebirthTrackDB.council
  local function rtlc() local out = {} for _, m in ipairs(sentAddon) do if m[1] == "RTLC" then out[#out + 1] = m[2] end end return out end
  sentAddon = {}
  ns.councilCommand("demo")
  local d = LC.current()
  -- Alt+clic sobre cualquier ítem en el demo de looter: entra al consejo de prueba, pedido, y deja de brillar.
  ns.lootGlowAdd(4306)
  IsAltKeyDown = function() return true end
  LC.shiftClick("|cff1eff00|Hitem:4306::::::::60:::::|h[Paño de seda]|h|r")
  LC.shiftClick("|cffa335ee|Hitem:18048::::::::60:::::|h[Martillo de maestro forjador]|h|r")
  IsAltKeyDown = nil
  assert(d.items[1] and d.items[1].asked and tostring(d.items[1].item):match("^item:4306") and d.items[2].asked, "Alt+clic en el demo suma al consejo de prueba")
  assert(not ns._lootGlow.marks()[4306], "lo que se suma al consejo deja de brillar")
  local asked1 = false
  for _, m in ipairs(rtlc()) do if m == "T;demo;ask;1" then asked1 = true end end
  assert(asked1, "pedir intenciones en el demo ya le abre la ventana al grupo")
  sentAddon = {}
  LC.remind(d, 2)
  local got = rtlc()
  assert(got[1] and got[1]:match("^T;demo;start;"), "manda la prueba: " .. tostring(got[1]))
  local items = 0
  for _, m in ipairs(got) do if m:match("^T;demo;item;") then items = items + 1 end end
  assert(items == 2 and got[#got] == "T;demo;ask;2", "con los ítems pedidos y el que se recuerda")
  -- Del otro lado (otro addon): la recibe como «demo jugador», con el looter de verdad.
  local msgs = got
  ns.councilCommand("demo off")
  assert(rtlc()[#rtlc()] == "T;demo;end", "al salir del demo se le cierra al grupo")
  local oldIn, oldAfter = UnitInParty, C_Timer.After
  UnitInParty = function(n) return n == "Lootero" end
  C_Timer.After = function(t, fn) if t < 60 then fn() end end -- el apagado a los 15 min no corre ya
  sentAddon = {}
  for _, m in ipairs(msgs) do LC.onMessage("RTLC", m, "PARTY", "Lootero-Nightslayer") end
  local r = LC.current()
  assert(r and r.sid == "demo" and r.mlName == "Lootero-Nightslayer" and r.items[2] and r.items[2].asked, "la prueba llega con los ítems pedidos")
  LC.respond(r, 2, "pass")
  local back = rtlc()
  LC.onMessage("RTLC", "T;demo;start;Lootero-Nightslayer", "PARTY", "Lootero-Nightslayer")
  assert(LC.current().items[2] and next(LC.current().items[2].responses), "si el looter pide más, no se borra lo respondido")
  assert(back[1] and back[1]:match("^R;demo;2;.-;pass"), "la respuesta vuelve al looter: " .. tostring(back[1]))
  assert(#RebirthTrackDB.council == savedN, "la prueba no guarda nada")
  LC.onMessage("RTLC", "T;demo;start;Intruso", "PARTY", "Intruso-Nightslayer") -- de fuera del grupo: nada
  assert(LC.current().mlName == "Lootero-Nightslayer", "solo el grupo")
  LC.onMessage("RTLC", "T;demo;end", "PARTY", "Lootero-Nightslayer")
  assert(not LC.state.sessions.demo, "se cierra cuando el looter sale")
  UnitInParty, C_Timer.After = oldIn, oldAfter
end
print("consejo de botín OK")

-- Posición: el mapa de la zona y el del continente, compartida por el canal; dentro de una instancia
-- va solo la instancia. Se comparte siempre.
local function vec(x, y) return { GetXY = function() return x, y end } end
Enum = Enum or {}
C_Map = {
  GetBestMapForUnit = function() return 1429 end,
  GetPlayerMapPosition = function(id) if id == 1429 then return vec(0.41234, 0.6) end; if id == 1415 then return vec(0.4, 0.795) end end,
  GetMapInfo = function(id)
    return ({ [1429] = { name = "Bosque de Elwynn", mapType = 3, parentMapID = 1415 }, [1415] = { name = "Reinos del Este", mapType = 2, parentMapID = 947 } })[id]
  end,
}
function IsInInstance() return false end
local CP = ns._collect
local function pos1() return RebirthTrackDB.data["Player-6065-044C2423"].pos1 end
sentAddon = {}
assert(RebirthTrackDB.settings.sharePos == nil, "compartida por defecto (sin tocar la opción)")
CP.collectPosition()
assert(pos1():match("^pos1;Player%-6065%-044C2423;%d+;1429;0%.412;0%.6;1415;0%.4;0%.795;Bosque de Elwynn;0;Reinos del Este$"), pos1())
local function sharedPos() for _, s in ipairs(sentAddon) do if s[1] == "RTK1" and s[2]:find(";pos1;", 1, true) then return s[2] end end end
assert(sharedPos(), "se comparte con la guild")
sentAddon = {}
CP.collectPosition()
assert(not sharedPos(), "si no se movió no se manda de nuevo")
function IsInInstance() return true, "party" end
CP.collectPosition()
assert(pos1():match(";0;0;0;0;0;0;[^;]+;%d+;$"), "en instancias solo la instancia: " .. pos1())
function IsInInstance() return false end
-- Desde la 0.12.0 no se puede apagar: un «sharePos = false» de antes no cuenta y no hay botón.
RebirthTrackDB.settings.sharePos = false
rt("posicion")
CP.resetPosition()
CP.collectPosition()
assert(pos1():match("Bosque de Elwynn;0;Reinos del Este$"), "se comparte siempre: " .. pos1())
assert(not pcall(click, "Posición"), "ya no hay botón de Posición")
rt("opciones") -- sin panel de opciones en este cliente: no falla
do -- en combate no abre (el panel del juego es protegido): avisa y espera a que termine
  local opened, combat = 0, true
  local oldIC, oldS = InCombatLockdown, Settings
  InCombatLockdown = function() return combat end
  rt("opciones")
  combat = false
  fire("PLAYER_REGEN_ENABLED")
  InCombatLockdown, Settings = oldIC, oldS
  print("opciones en combate OK")
end
print("posición OK")

-- Banco personal: se anota al abrir el banco, por personaje (RebirthTrackBank) y NUNCA en
-- RebirthTrackDB (lo que sube la app) ni por el canal de la guild.
NUM_BAG_SLOTS, NUM_BANKBAGSLOTS = 4, 7
local bank = {
  [-1] = { n = 24, items = { [1] = { 13444, 5, "item:13444" }, [7] = { 12360, 1, "item:12360" } } },
  [5] = { n = 16, items = { [2] = { 13444, 3, "item:13444" } } },
}
C_Container = {
  GetContainerNumSlots = function(bag) return bank[bag] and bank[bag].n or 0 end,
  GetContainerItemInfo = function(bag, slot)
    local it = bank[bag] and bank[bag].items[slot]
    if it then return { itemID = it[1], stackCount = it[2], hyperlink = "|cff1eff00|H" .. it[3] .. "|h[Item " .. it[1] .. "]|h|r", iconFileID = 134000, quality = 2 } end
  end,
  ContainerIDToInventoryID = function(bag) return 70 + bag end,
}
function GetInventoryItemLink(_, inv) if inv == 75 then return "|cffffffff|Hitem:14156|h[Bolsa de tela de luna]|h|r" end end
function GetInventoryItemTexture(_, inv) if inv == 75 then return 133650 end end
function GetNumBankSlots() return 2, false end
sentAddon = {}
local before = RebirthTrackDB.data and #(RebirthTrackDB.events or {})
fire("BANKFRAME_OPENED")
local B = RebirthTrackBank
assert(B and B.v == 2 and B.bagSlots == 2, "anota el banco al abrirlo")
assert(B.containers[1].id == -1 and B.containers[1].slots == 24 and B.containers[1].items[1].n == 5 and B.containers[1].items[7].id == 12360)
assert(B.containers[2].id == 5 and B.containers[2].name == "Bolsa de tela de luna" and B.containers[2].items[2].n == 3)
assert(B.containers[3].id == 6 and B.containers[3].slots == 0, "hueco comprado sin bolsa")
for _, s in ipairs(sentAddon) do assert(not s[2]:find("13444", 1, true), "el banco no va por el canal") end
for k in pairs(RebirthTrackDB) do assert(k ~= "bank" and k ~= "RebirthTrackBank", "el banco no va en RebirthTrackDB") end
for _, c in pairs(RebirthTrackDB.data or {}) do for key in pairs(c) do assert(not key:match("^inv"), key) end end
fire("BANKFRAME_CLOSED")
bank[-1].items = {}
fire("BAG_UPDATE", 5)
assert(RebirthTrackBank.containers[1].items[1], "con el banco cerrado no se pisa lo anotado")
-- WoW Forever: el cliente conoce las pestañas del banco de Retail, pero el banco es el clásico.
Enum.BagIndex = { Bank = -1, CharacterBankTab_1 = 6, BankBag_1 = 5 }
bank[-1].items = { [3] = { 13444, 2, "item:13444" } }
fire("BANKFRAME_OPENED")
local F = RebirthTrackBank
assert(not F.tabbed, "con casilleros clásicos no usa pestañas")
assert(F.containers[1].id == -1 and F.containers[2].id == 5 and F.containers[2].name == "Bolsa de tela de luna", "banco + bolsa 5")
for _, c in ipairs(F.containers) do assert(not c.tab, "sin «Pestaña N»") end
assert(#F.containers == 1 + 7, "banco + 7 huecos de bolsa: " .. #F.containers)
-- WoW Forever de verdad (visto en el juego): el -1 trae 32 casilleros vacíos, lo del banco está en la
-- «pestaña» 1 y la bolsa comprada (10) en la 2. Se ve como banco + bolsa, sin el -1.
local saved1 = bank[-1]
bank[-1] = { n = 32, items = {} }
bank[6] = { n = 48, items = { [1] = { 13444, 4, "item:13444" }, [48] = { 12360, 1, "item:12360" } } }
bank[7] = { n = 10, items = {} }
function GetInventoryItemLink(_, inv) if inv == 77 then return "|cffffffff|Hitem:4245|h[Bolsa de seda]|h|r" end end
fire("BANKFRAME_OPENED")
local FV = RebirthTrackBank
assert(FV.v == 2 and not FV.tabbed, "Forever: no son pestañas")
assert(FV.containers[1].id == 6 and FV.containers[1].main and FV.containers[1].slots == 48 and FV.containers[1].items[48].id == 12360, "el banco es la 1")
assert(FV.containers[2].id == 7 and FV.containers[2].slots == 10 and FV.containers[2].name == "Bolsa de seda", "la bolsa de 10 es la 2")
for _, c in ipairs(FV.containers) do assert(c.id ~= -1, "el -1 vacío no se muestra") end
bank[-1], bank[6], bank[7] = saved1, nil, nil
-- Retail 11.2+: sin casilleros clásicos, las pestañas.
local saved = bank[-1]; bank[-1] = nil
bank[6] = { n = 98, items = { [1] = { 12360, 1, "item:12360" } } }
fire("BANKFRAME_OPENED")
assert(RebirthTrackBank.tabbed and RebirthTrackBank.containers[1].tab == 1 and RebirthTrackBank.containers[1].items[1].id == 12360, "pestañas de Retail")
bank[-1], bank[6] = saved, nil
Enum.BagIndex = nil
fire("BANKFRAME_OPENED")
rt("banco")
local pg0 = ns._bank.page()
assert(pg0 and pg0.shown, "/rt banco abre la ventana")
click("Banco personal") -- el botón de la ventana del addon la cierra (y vuelve a abrir)
assert(not pg0.shown, "el botón alterna la ventana")
-- La vista: 24 casilleros + la fila de 7 huecos de bolsa + 16 de la bolsa = 47 botones.
local pg = ns._bank.page()
assert(pg, "la página del banco existe")
pg.shown = true
pg.scripts.OnShow(pg)
assert(ns._bank.used() == 24 + 7 + 16, "casilleros dibujados: " .. ns._bank.used())
print("banco OK")

-- Versión del addon y de la app en el anuncio (k1): la del .toc y la que deja la app en Plans.lua.
C_AddOns = { GetAddOnMetadata = function(a, k) if a == "RebirthTrack" and k == "Version" then return "0.7.0" end end }
assert(ns.addonVersion() == "0.7.0" and ns.appVersion() == "", "sin la app, vacía")
RebirthTrackApp = { version = "0.6.3" }
assert(ns.appVersion() == "0.6.3")
RebirthTrackApp = { version = "0.6.3; malo" }
assert(ns.appVersion() == "", "solo versiones con forma X.Y.Z")
RebirthTrackApp = { version = "0.6.3" }
sentAddon = {}
local realTime = time
time = function() return 1792540000 end -- un rato después (si no, el anuncio no es más nuevo)
rt("vincular") -- vuelve a anunciar el personaje (L)
time = realTime
local k
for _, s in ipairs(sentAddon) do if s[2]:match("^K;") then k = s[2] end end
assert(k and k:match(";0%.7%.0;0%.6%.3$"), "el anuncio lleva las dos versiones: " .. tostring(k))
local mine
for _, rec in ipairs(RebirthTrackDB.guild.known) do if rec:find("Player-6065-044C2423", 1, true) then mine = rec end end
assert(mine:match(";0%.7%.0;0%.6%.3$"), mine)
print("versiones OK")

-- Posiciones de la guild: lo que llega por el canal va como punto al mapa (lo propio no) y a la lista.
NUM_BAG_SLOTS = 4
C_Map = {
  GetBestMapForUnit = function() return 1429 end,
  GetPlayerMapPosition = function(id) if id == 1429 then return { GetXY = function() return 0.4, 0.6 end } end; if id == 1415 then return { GetXY = function() return 0.42, 0.78 end } end end,
  GetMapInfo = function(id) return ({ [1429] = { name = "Bosque de Elwynn", mapType = 3, parentMapID = 1415 }, [1415] = { name = "Reinos del Este", mapType = 2, parentMapID = 947 } })[id] end,
}
function IsInInstance() return false end
ns._collect.resetPosition()
ns._collect.collectPosition()
local CPut = ns._collect.putPeer
assert(CPut("pos1;Player-6065-0411;" .. time() .. ";1454;0.502;0.684;1414;0.583;0.455;Orgrimmar;0;Kalimdor", "Healz"), "llega la de Healz")
assert(CPut("pos1;Player-6065-0099;" .. (time() - 3600) .. ";1453;0.5;0.5;1415;0.4;0.6;Ventormenta;0;Reinos del Este", "Otro"), "una vieja")
ns.refreshPositions()
local placed = {}
for _, v in pairs(mapPins) do placed[#placed + 1] = v end
assert(#placed == 1 and placed[1].map == 1454 and placed[1].x == 0.502 and placed[1].flag == 3, "solo Healz en el mapa (lo propio no, la vieja tampoco): " .. #placed)
assert(placed[1].p.who.name == "Healz" and placed[1].p.who.class == "PRIEST", "con nombre y clase de la lista de la guild")
for _, d in pairs(ns._positions.dots) do assert(d.pingAnim, "el destello se arma (SetLooping con un valor válido)") end
for _, d in pairs(ns._positions.dots) do assert(not d.shown, "con el mapa cerrado el punto no queda flotando en la pantalla") end
-- Clic derecho en un punto: menú con «Susurrar» e «Invitar al grupo».
do
  local d = next(mapPins)
  local told, invited
  local oldTell, oldInv = ChatFrame_SendTell, InviteUnit
  local oldCPI = C_PartyInfo
  ChatFrame_SendTell = function(n) told = n end
  C_PartyInfo = nil
  InviteUnit = function(n) invited = n end
  d.scripts.OnClick(d, "LeftButton")
  assert(not (ns._positions.menu() and ns._positions.menu().shown), "el clic izquierdo no abre el menú")
  d.scripts.OnClick(d, "RightButton")
  local m = ns._positions.menu()
  assert(m and m.shown, "el clic derecho abre el menú")
  m.whisper.scripts.OnClick(m.whisper)
  assert(told == "Healz" and not m.shown, "susurrar a Healz y cerrar el menú: " .. tostring(told))
  d.scripts.OnClick(d, "RightButton")
  m.invite.scripts.OnClick(m.invite)
  assert(invited == "Healz" and not m.shown, "invitar a Healz: " .. tostring(invited))
  ChatFrame_SendTell, InviteUnit, C_PartyInfo = oldTell, oldInv, oldCPI
end
local list = ns._positions.positions()
assert(#list == 3, "la lista tiene las 3: " .. #list)
-- Apagar los puntos los saca del mapa.
RebirthTrackDB.settings.mapPins = false
ns.refreshPositions()
assert(next(mapPins) == nil, "sin puntos")
RebirthTrackDB.settings.mapPins = nil
-- La ventana: /rt posiciones y el botón de la ventana del addon.
rt("posiciones")
local w = ns._positions.window()
assert(w and w.shown, "abre la lista")
w.scripts.OnShow(w)
local shownRows = 0
for _, r in ipairs(ns._positions.rows()) do if r.shown then shownRows = shownRows + 1 end end
assert(shownRows == 3, "una fila por posición: " .. shownRows)
-- «Mapa»: abre el mapa del mundo (arranca cerrado y al abrirse vuelve a la zona propia) en la zona
-- de esa fila y cierra la lista.
local mapSet = {}
WorldMapFrame = { shown = false, IsShown = function(self) return self.shown end,
  SetMapID = function(self, id) table.insert(mapSet, id) end }
function ShowUIPanel(f) f.shown = true; f:SetMapID(1429) end -- el juego pone la zona propia al abrir
local target
for _, r in ipairs(ns._positions.rows()) do if r.shown and r.map.p and r.map.p.zone == "Orgrimmar" then target = r end end
assert(target, "fila de Healz en Orgrimmar")
target.map.scripts.OnClick(target.map)
assert(WorldMapFrame.shown, "abre el mapa")
assert(mapSet[#mapSet] == 1454, "termina en Orgrimmar (1454), no en la zona propia: " .. tostring(mapSet[#mapSet]))
assert(not w.shown, "cierra la lista para no tapar el mapa")
WorldMapFrame, ShowUIPanel = nil, nil
rt("posiciones")
rt("posiciones")
assert(not w.shown, "otra vez el comando la cierra")
-- Quieto: se vuelve a avisar cada minuto (con la hora nueva), para no desaparecer del mapa de los demás.
sentAddon = {}
ns._collect.resetPosition()
ns._collect.collectPosition()
local function sentPos() local n = 0; for _, m in ipairs(sentAddon) do if m[2]:find(";pos1;", 1, true) then n = n + 1 end end; return n end
local first = sentPos()
ns._collect.collectPosition()
assert(sentPos() == first, "quieto y antes del minuto, no manda")
print("posiciones en el mapa OK")

-- Invitador: el mensaje de la web partido en mensajes de chat, gritado o al canal de Mundo, e invitar.
local R = ns._recruit
RebirthTrackDB.settings.lang = "es"
local def = R.defaultText()
assert(def:find("<Rebirth Knights>", 1, true) and def:find("rebirthknights.fun", 1, true) and def:find("discord.gg/Qvy8qeJmmv", 1, true), "mensaje con guild, web y Discord")
assert(def:find("PvP y PvE", 1, true), "dice PvP y PvE")
local ps = R.parts(def)
assert(#ps == 2, "un mensaje por renglón: " .. #ps)
for _, m in ipairs(ps) do assert(#m <= 255, "cada uno entra en el chat: " .. #m) end
local long = R.parts(string.rep("palabra ", 80) .. "|cff")
assert(#long == 3, "un renglón largo se parte en palabras: " .. #long)
for _, m in ipairs(long) do assert(#m <= 255 and not m:find("|", 1, true), "sin pasarse ni «|»") end
assert(#R.parts("  \n \n") == 0, "vacío no manda nada")
-- Canales: de a tres (id, nombre, desactivado); toma el de Mundo y «Canal ▸» rota entre los abiertos.
chat = {}
function SendChatMessage(msg, kind, _, target) table.insert(chat, { msg, kind, target }) end
function GetChannelList() return 1, "General", false, 2, "Comercio", false, 4, "Mundo", false end
assert(R.channel().name == "Mundo", "elige Mundo")
rt("invitar")
local rw = R.window()
assert(rw and rw.shown, "abre el invitador")
assert(rw.edit:GetText() == def, "con el texto armado")
click("Mandar a Mundo")
assert(#chat == 2 and chat[1][2] == "CHANNEL" and chat[1][3] == 4, "manda los 2 al canal 4")
click("Mandar a Mundo")
assert(#chat == 2, "no se repite enseguida (anti-spam)")
click("Gritar")
assert(#chat == 4 and chat[3][2] == "YELL", "grita los 2")
click("Canal »")
assert(RebirthTrackDB.settings.recruitChannel == "General", "rota al siguiente (vuelve al primero)")
R.resetCooldown(); click("Mandar a General")
assert(chat[#chat][3] == 1, "ahora a General")
RebirthTrackDB.settings.recruitChannel = nil
function GetChannelList() return 1, "General", false end
chat = {}; R.resetCooldown(); R.sendChannel()
assert(#chat == 0, "sin canal de Mundo no manda a cualquiera")
-- Texto propio: se guarda y «Texto original» lo vuelve atrás.
rw.edit:SetText("Hola\nChau"); rw.edit.scripts.OnTextChanged(rw.edit, true)
assert(RebirthTrackDB.settings.recruitText == "Hola\nChau" and #R.parts(R.text()) == 2, "guarda el texto propio")
click("Texto original")
assert(RebirthTrackDB.settings.recruitText == nil and rw.edit:GetText() == def, "vuelve al de la web")
-- En inglés el cuadro sigue al idioma.
rt("idioma en")
assert(rw.edit:GetText():find("Horde PvP and PvE", 1, true), "texto en inglés")
rt("idioma es")
-- Invitar: al nombre escrito o al objetivo, si el rango puede.
invitedTo = {}
function GuildInvite(n) table.insert(invitedTo, n) end
function CanGuildInvite() return true end
function UnitExists() return true end
function UnitIsPlayer() return true end
local realUnitName = UnitName
UnitName = function(u) if u == "target" then return "Nuevito", nil end return realUnitName(u) end
rw.name:SetText("Fulano"); click("Invitar a la guild")
assert(invitedTo[1] == "Fulano" and rw.name:GetText() == "", "invita al nombre escrito")
click("Invitar a la guild")
assert(invitedTo[2] == "Nuevito", "vacío: invita al objetivo")
function CanGuildInvite() return false end
assert(not R.invite("Otro") and #invitedTo == 2, "sin permiso no invita")
UnitName = realUnitName
rt("invitar")
assert(not rw.shown, "/rt invitar la cierra")
click("Invitador")
assert(rw.shown, "el botón de la ventana la abre")
print("invitador OK")

-- Recetas con lo del banco: (+Banco n) (total), parcial y nada si el banco no suma.
do
  local C = ns._bankCraft
  local r = C.calc({ { id = 1, name = "Paño de lana", need = 2, have = 2, bank = 6 } })
  assert(r and r.bags == 1 and r.total == 4 and r.extra == 3 and not r.partial, "1 del bolso + 3 del banco")
  assert(C.label(r):find("+Banco 3", 1, true) and C.label(r):find("(4)", 1, true), C.label(r))
  assert(r.lines[1]:find("Paño de lana: 6 del banco", 1, true), r.lines[1])
  local p = C.calc({ { id = 1, name = "Paño de lana", need = 2, have = 0, bank = 1 }, { id = 2, name = "Hilo", need = 1, have = 5, bank = 0 } })
  assert(p and p.partial and p.extra == 0, "parcial")
  assert(C.label(p):find("+Parcial Banco", 1, true))
  assert(p.lines[1]:find("Paño de lana: 1 en el banco", 1, true) and p.lines[2]:find("Paño de lana: faltan 1", 1, true), table.concat(p.lines, " / "))
  assert(C.calc({ { id = 1, name = "x", need = 1, have = 3, bank = 0 } }) == nil, "sin banco, nada")
  assert(C.calc({ { id = 1, name = "x", need = 1, have = 3, bank = 2 }, { id = 2, name = "y", need = 5, have = 5, bank = 0 } }) == nil, "lo del banco no sirve: nada")
  -- En la ventana: una fila con su receta y el banco anotado.
  RebirthTrackBank = { v = 2, at = time(), containers = { { id = 6, slots = 2, items = { { id = 2592, n = 6 }, { id = 2592, n = 2 } } } } }
  assert(C.totals()[2592] == 8)
  TradeSkillFrame = CreateFrame("Frame")
  TradeSkillSkill1 = CreateFrame("Button"); TradeSkillSkill1.GetID = function() return 3 end; TradeSkillSkill1.GetName = function() return "TradeSkillSkill1" end
  function GetTradeSkillInfo(i) return "Venda de lana gruesa", "medium", 1 end
  function GetTradeSkillNumReagents() return 1 end
  function GetTradeSkillReagentInfo() return "Paño de lana", "tex", 2, 2 end
  function GetTradeSkillReagentItemLink() return "|cffffffff|Hitem:2592::::::::|h[Paño de lana]|h|r" end
  local hooked = 0
  function TradeSkillFrame_Update() hooked = hooked + 1 end
  C.hookAll()
  TradeSkillFrame_Update()
  local t = TradeSkillSkill1.rtBank
  assert(hooked == 1 and t and t:IsShown(), "pone la etiqueta al actualizar la ventana")
  assert(t.text:GetText():find("+Banco 4", 1, true) and t.text:GetText():find("(5)", 1, true), t.text:GetText())
  t.scripts.OnEnter(t)
  RebirthTrackBank = nil
  TradeSkillFrame_Update()
  assert(not t:IsShown(), "sin banco anotado, no hay etiqueta")
  print("recetas con banco OK")
end

-- Ventana nueva (Forever): filas del ScrollBox con recipeInfo y componentes de GetRecipeSchematic.
do
  local C = ns._bankCraft
  RebirthTrackBank = { v = 2, at = time(), containers = { { id = 6, slots = 1, items = { { id = 10938, n = 3 } } } } }
  local row = CreateFrame("Button"); row.Label = row:CreateFontString(); row.Count = row:CreateFontString()
  row.GetElementData = function() return { GetData = function() return { recipeInfo = { recipeID = 7428, learned = true } } end } end
  local header = CreateFrame("Button"); header.Label = header:CreateFontString()
  header.GetElementData = function() return { GetData = function() return { categoryInfo = { name = "Brazales" } } end } end
  ProfessionsFrame = CreateFrame("Frame")
  ProfessionsFrame.HookScript = function(self, ev, fn) self.scripts[ev] = fn end
  ProfessionsFrame.CraftingPage = { RecipeList = { ScrollBox = { ForEachFrame = function(_, fn) fn(row); fn(header) end } } }
  C_TradeSkillUI = C_TradeSkillUI or {}
  C_TradeSkillUI.GetRecipeSchematic = function(id)
    return { reagentSlotSchematics = { { reagentType = 1, quantityRequired = 1, reagents = { { itemID = 10938 } } } } }
  end
  C_Item = C_Item or {}
  C_Item.GetItemCount = function(id) return id == 10938 and 1 or 0 end
  C_Item.GetItemNameByID = function() return "Esencia mágica inferior" end
  C.hookAll()
  C.refreshModern()
  local t = row.rtBank
  assert(t and t:IsShown(), "etiqueta en la ventana nueva")
  assert(t.text:GetText():find("+Banco 3", 1, true) and t.text:GetText():find("(4)", 1, true), t.text:GetText())
  assert(t.res.lines[1]:find("Esencia mágica inferior: 3 del banco", 1, true), t.res.lines[1])
  assert(not header.rtBank or not header.rtBank:IsShown(), "las categorías no llevan etiqueta")
  ProfessionsFrame.scripts.OnShow(); assert(C.ticker:IsShown(), "repasa mientras está abierta")
  ProfessionsFrame.scripts.OnHide(); assert(not C.ticker:IsShown())
  print("recetas con banco (ventana nueva) OK")
end

-- «(+Vendedor)»: lo que falta se compra y lo demás está en el bolso o el banco; costo en el tooltip.
do
  local C, V = ns._bankCraft, ns._vendors
  V.remember(4291, 500, "Proveedora", "Ventormenta", false) -- Hilo de seda a 5p, visto en un vendedor
  assert(ns.vendorCoins(1000) == "10p")
  -- Cinturón de seda azur: la madeja del banco + hilo (con precio) y tinte (lista fija, sin precio).
  local r = C.calc({
    { id = 4305, name = "Madeja", need = 4, have = 2, bank = 6 },
    { id = 4291, name = "Hilo de seda", need = 1, have = 0, bank = 0 },
    { id = 2604, name = "Tinte rojo", need = 2, have = 0, bank = 0 },
  })
  assert(r and r.vendor and r.total == 2 and r.usesBank and not r.partial, "banco + vendedor: hacés 2")
  assert(C.label(r):find("+Banco +Vendedor", 1, true) and C.label(r):find("(2)", 1, true), C.label(r))
  local all = table.concat(r.lines, " / ")
  assert(all:find("Madeja: 6 del banco", 1, true) and all:find("Hilo de seda: comprar 2 (10p)", 1, true) and all:find("Tinte rojo: comprar 4", 1, true), all)
  assert(r.cost == 1000 and r.unknownCost, "suma lo que tiene precio y avisa lo que no")
  -- Solo con el bolso: «(+Vendedor) (1)», sin banco.
  local b = C.calc({ { id = 4305, name = "Madeja", need = 4, have = 4, bank = 0 }, { id = 4291, name = "Hilo de seda", need = 1, have = 0, bank = 0 } })
  assert(b and b.vendor and b.total == 1 and not b.usesBank and b.cost == 500 and not b.unknownCost, "bolso + vendedor")
  assert(C.label(b):find("(+Vendedor)", 1, true) and not C.label(b):find("Banco", 1, true), C.label(b))
  -- Todo de vendedor: sin tope, la marca sola y el costo de una.
  local v = C.calc({ { id = 4291, name = "Hilo de seda", need = 1, have = 0, bank = 0 } })
  assert(v and v.vendor and v.total == nil and v.target == 1 and v.cost == 500 and not C.label(v):find("%(%d"), C.label(v))
  -- Falta algo que no se vende: no se marca (sin banco, nada).
  assert(C.calc({ { id = 4305, name = "Madeja", need = 4, have = 1, bank = 0 }, { id = 4291, name = "Hilo de seda", need = 1, have = 0, bank = 0 } }) == nil, "falta la madeja: nada")
  -- Ya alcanza sin comprar: el vendedor no suma.
  assert(C.calc({ { id = 4305, name = "Madeja", need = 4, have = 4, bank = 0 }, { id = 4291, name = "Hilo de seda", need = 1, have = 3, bank = 0 } }) == nil, "ya alcanza: nada")
  -- En la ventana clásica, sin banco anotado: la etiqueta igual sale, contra el borde derecho de la fila.
  RebirthTrackBank = nil
  TradeSkillFrame = CreateFrame("Frame")
  local btn = CreateFrame("Button"); btn.GetID = function() return 4 end; btn.GetName = function() return "TradeSkillSkill1" end
  btn.GetWidth = function() return 293 end
  TradeSkillSkill1 = btn
  local name = { w = 270 }
  name.GetWidth = function() return name.w end; name.SetWidth = function(_, w) name.w = w end
  name.GetStringWidth = function() return 250 end; name.IsShown = function() return true end
  TradeSkillSkill1Text, TradeSkillSkill1Count = name, nil
  function GetTradeSkillInfo() return "Cinturón de seda azur", "medium", 0 end
  function GetTradeSkillNumReagents() return 2 end
  function GetTradeSkillReagentInfo(_, i) if i == 1 then return "Madeja", "tex", 4, 4 end return "Hilo de seda", "tex", 1, 0 end
  function GetTradeSkillReagentItemLink(_, i) return ("|cffffffff|Hitem:%d::::::::|h[x]|h|r"):format(i == 1 and 4305 or 4291) end
  C.refresh("trade")
  local t = btn.rtBank
  assert(t and t:IsShown() and t.text:GetText():find("+Vendedor", 1, true), "sin banco anotado igual marca el vendedor")
  local pt = {}
  t.SetPoint = function(_, ...) pt = { ... } end
  t.text.GetStringWidth = function() return 70 end
  C.refresh("trade")
  assert(pt[1] == "RIGHT" and pt[2] == btn and pt[3] == "RIGHT", "alineada al borde derecho de la fila")
  assert(name.w < 270 and name.w + 24 + 72 + 6 + 4 <= 293, "el nombre se achica para no pisar la etiqueta: " .. name.w)
  t.scripts.OnEnter(t)
  TradeSkillFrame:Hide()
  TradeSkillSkill1, TradeSkillSkill1Text = nil, nil
  ns.db().vendors[4291] = nil -- que no se mezcle con la prueba de Vendedores
  print("recetas con vendedor OK")
end

-- Ventana nueva más ancha (medidas de Forever, Blizzard_Professions/Camelot): ventana 750, lista
-- 304, formulario 360, fondo de tamaño fijo y huecos de 160 en una grilla de 4 por columna.
do
  local C = ns._bankCraft
  local SCREEN = 768 * 16 / 9 -- ancho de UIParent en 1920×1080 con la escala por defecto
  assert(C.widenBy(750, 16, SCREEN) == 160, "entra entera")
  assert(16 + 750 + C.widenBy(750, 16, SCREEN) <= SCREEN - 8, "no se sale de la pantalla")
  assert(C.widenBy(942, 16, 1024) == 58, "pantalla chica: lo que entra")
  assert(C.widenBy(1100, 16, 1024) == 0 and C.widenBy(nil, 0, SCREEN) == 0, "no entra: nada")
  local sp = C.widenSplit(160)
  assert(sp.list == 40 and sp.form == 120 and sp.slot == 60, "reparto: lista 40, formulario 120, cada hueco 60")
  -- 2 columnas de huecos de 160+60 entran en el formulario de 360+120.
  assert(1 + 2 * (160 + sp.slot) + 5 <= 360 + sp.form, "las 2 columnas entran en el formulario")
  assert(C.columnX(1, 4, 1, 220, 5) == 1 and C.columnX(4, 4, 1, 220, 5) == 1 and C.columnX(5, 4, 1, 220, 5) == 226, "grilla de arriba abajo")

  local function box(w, points)
    local f = { w = w, points = points or 1 }
    f.GetWidth = function() return f.w end; f.SetWidth = function(_, v) f.w = v end
    f.GetNumPoints = function() return f.points end
    return f
  end
  local bg = box(780); bg.GetAtlas = function() return "Profession-Background-Template2" end
  local other = box(50); other.GetAtlas = function() return "otra-cosa" end
  local frameBg = box(360); frameBg.GetAtlas = function() return "common-insideframe" end
  local pf = box(750); pf.GetLeft = function() return 16 end; pf.IsShown = function() return true end
  local list = box(304); list.IsShown = function() return true end
  local form = box(360)
  form.GetRegions = function() return frameBg end
  local page = { RecipeList = list, SchematicForm = form, GetRegions = function() return bg, other end, IsShown = function() return true end }
  pf.CraftingPage = page
  -- 5 componentes: 4 en la 1ª columna y 1 en la 2ª (x = 1 y 166, como los pone el juego).
  local slots = {}
  for i = 1, 5 do
    local sl = box(160)
    sl.pt = { "TOPLEFT", "Reagents", "TOPLEFT", i <= 4 and 1 or 166, -20 - ((i - 1) % 4) * 45 }
    sl.GetPoint = function() return table.unpack(sl.pt) end
    sl.ClearAllPoints = function() end
    sl.SetPoint = function(_, ...) sl.pt = { ... } end
    slots[i] = sl
  end
  form.reagentSlots = { [1] = slots }
  local oldPF = ProfessionsFrame
  ProfessionsFrame = pf
  UIParent.GetWidth = function() return SCREEN end
  C.widenModern()
  assert(pf.w == 750, "fuera de Forever no se toca")
  local oldProject = WOW_PROJECT_ID
  WOW_PROJECT_ID = 18 -- Forever (Camelot)
  C.widenModern()
  assert(pf.w == 910 and bg.w == 940 and other.w == 50, ("ventana y fondo juntos: %d %d"):format(pf.w, bg.w))
  assert(list.w == 344 and form.w == 480 and frameBg.w == 480, ("lista y formulario con su marco: %d %d %d"):format(list.w, form.w, frameBg.w))
  assert(slots[1].w == 220 and slots[5].w == 220, "huecos más anchos")
  assert(slots[1].pt[4] == 1 and slots[4].pt[4] == 1 and slots[5].pt[4] == 226 and slots[5].pt[5] == -20, "la 2ª columna se corre, misma fila")
  C.widenModern()
  assert(pf.w == 910 and form.w == 480 and slots[1].w == 220 and slots[5].pt[4] == 226, "no vuelve a ensanchar")
  -- El juego vuelve a poner sus anchos (Refresh del formulario, otra pestaña): se reaplica.
  form.w, pf.w = 360, 750
  C.widenModern()
  assert(pf.w == 910 and form.w == 480 and list.w == 344, "se reaplica sin agrandar de más")
  -- Otra receta con 3 componentes (1 columna): los huecos vuelven a 160.
  form.reagentSlots = { [1] = { slots[1], slots[2], slots[3] } }
  C.widenModern()
  assert(slots[1].w == 160 and slots[3].w == 160, "1 columna: huecos como los pone el juego")
  -- Minimizada (sin lista): no se toca.
  list.IsShown = function() return false end
  pf.w = 500
  C.widenModern()
  assert(pf.w == 500, "minimizada: como la deja el juego")
  UIParent.GetWidth = nil
  WOW_PROJECT_ID = oldProject
  ProfessionsFrame = oldPF
  print("ventana de profesión más ancha OK")
end

-- Plan: en Forever las profesiones salen de GetProfessions (no hay GetSkillLineInfo).
do
  local oldN, oldI = GetNumSkillLines, GetSkillLineInfo
  GetNumSkillLines, GetSkillLineInfo = nil, nil
  GetProfessions = function() return 1, 2, nil, 3, 4 end
  GetProfessionInfo = function(i)
    local t = { { "Encantamiento", 1, 137, 150, 0, 0, 333 }, { "Sastrería", 1, 80, 150, 0, 0, 197 }, { "Pesca", 1, 1, 75, 0, 0, 356 }, { "Cocina", 1, 40, 75, 0, 0, 185 } }
    return table.unpack(t[i])
  end
  local r, m = ns._skillOf("enchanting"); assert(r == 137 and m == 150, "encantamiento por GetProfessions")
  assert(ns._skillOf("cooking") == 40 and ns._skillOf("fishing") == 1)
  assert(ns._skillOf("alchemy") == nil)
  GetNumSkillLines, GetSkillLineInfo = oldN, oldI
  ns.planDiag()
  SlashCmdList.REBIRTHTRACK("diag")
  print("plan con GetProfessions OK")
end

-- Plan en WoW Forever: talentos y Legado por C_ClassTalents + C_Traits (sin filas ni columnas).
do
  local body = table.concat({
    "RTP1;ff01;Lonos;nightslayer;Orco;Mage;pve;1",
    "B;0;Arcano", "B;1;Fuego", "B;2;Escarcha",
    "T;0;1;2;5;5;Concentración arcana;11213,12574,12575,12576,12577;Arcane Focus",
    "T;1;1;3;2;2;Impacto;11103,12357;Impact",
    "T;2;2;1;3;3;Escarcha penetrante;;Piercing Ice",
    "L;Aventura;2;3;Descanso profundo;Deep Rest",
  }, "\n")
  local plan = ns.planParse(body .. "\nZ;" .. ns.planCrc32(body))[1].plan
  assert(plan.talents[1].spells[2] == 12574 and plan.talents[3].en == "Piercing Ice" and plan.legacy[1].en == "Deep Rest", "lee hechizos e inglés")
  local saved = { GetNumTalentTabs, GetNumTalents, GetTalentInfo }
  GetNumTalentTabs, GetNumTalents, GetTalentInfo = nil, nil, nil
  -- Configuración activa 585381 (talentos) y el sistema 7 (Legado) con su propia configuración.
  local NODES = {
    [585381] = { tree = 1, nodes = {
      { id = 1, spell = 11213, rank = 3, max = 5 },           -- Concentración arcana, a medias
      { id = 2, spell = 11103, rank = 2, max = 2 },           -- Impacto, completo
      { id = 3, spell = 99999, rank = 1, max = 3, name = "Piercing Ice" }, -- sin ID en el plan: por nombre inglés
      { id = 4, spell = 55555, rank = 2, max = 2 },           -- fuera del plan
      { id = 5, spell = 44444, rank = 0, max = 1 },
    } },
    [700] = { tree = 9, nodes = { { id = 9, spell = 77777, rank = 2, max = 3, name = "Deep Rest" } } },
  }
  local byNode = {}
  for cfg, c in pairs(NODES) do for _, n in ipairs(c.nodes) do byNode[cfg .. ":" .. n.id] = n end end
  C_ClassTalents = { GetActiveConfigID = function() return 585381 end }
  C_Traits = {
    GetConfigInfo = function(cfg) return NODES[cfg] and { name = "cfg" .. cfg, treeIDs = { NODES[cfg].tree } } end,
    GetTreeNodes = function(tree) for _, c in pairs(NODES) do if c.tree == tree then local ids = {}; for _, n in ipairs(c.nodes) do ids[#ids + 1] = n.id end; return ids end end end,
    GetNodeInfo = function(cfg, id) local n = byNode[cfg .. ":" .. id]; return n and { ranksPurchased = n.rank, maxRanks = n.max, activeEntry = { entryID = cfg .. ":" .. id } } end,
    GetEntryInfo = function(cfg, entry) return { definitionID = entry } end,
    GetDefinitionInfo = function(def) return { spellID = byNode[def].spell } end,
    GetConfigIDBySystemID = function(sys) if sys == 7 then return 700 end if sys == 1 then return 585381 end return 0 end,
  }
  C_Spell = { GetSpellName = function(id) for _, n in pairs(byNode) do if n.spell == id then return n.name or ("Hechizo " .. id) end end end }
  local pr = ns.planProgress(plan)
  assert(pr.tal.planned == 10 and pr.tal.matched == 3 + 2 + 1, "cruza por hechizo y por nombre: " .. pr.tal.matched)
  assert(pr.tal.spent == 8 and pr.tal.off == 1, "gastados y fuera del plan")
  assert(pr.tal.next and pr.tal.next.t.en == "Arcane Focus" and pr.tal.next.have == 3, "próximo a tocar")
  local st = ns._planTraits.state()
  local lg = ns._planTraits.legacy(st)
  local n = ns._planTraits.nodeFor(lg, plan.legacy[1])
  assert(n and n.rank == 2, "Legado por el sistema de C_Traits")
  ns.planDiag()
  GetNumTalentTabs, GetNumTalents, GetTalentInfo = saved[1], saved[2], saved[3]
  C_ClassTalents, C_Traits, C_Spell = nil, nil, nil
  print("plan con C_Traits OK")
end

-- Pedidos de materiales a la guild (Requests.lua).
do
  local R = ns._requests
  local function lastSent(pat) for i = #sentAddon, 1, -1 do local s = sentAddon[i]; if s[1] == "RTK1" and s[2]:match(pat) then return s[2] end end end
  local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
  RebirthTrackDB.requests = nil
  RebirthTrackDB.settings.requests = nil
  C_Item = C_Item or {}
  C_Item.GetItemNameByID = function(id) return ({ [1001] = "Morning Glory Dew", [1002] = "Mountain Silversage" })[id] end

  -- Ida y vuelta de la línea; la receta se acorta para que entre en un mensaje.
  local r0 = { id = "abc", who = "Healz", created = 100, at = 110, status = "p", by = "Healz-Nightslayer", expires = 0, recipe = "Sage's Tea",
    items = { { id = 1001, n = 1 }, { id = 1002, n = 2 } } }
  local line = R.build(r0)
  assert(line == "rq1;abc;Healz-Nightslayer;100;110;p;Healz-Nightslayer;0;Sage's Tea;1001:1,1002:2", line)
  local back = R.parse(line)
  assert(back.who == "Healz-Nightslayer" and back.items[2].n == 2 and back.recipe == "Sage's Tea")
  local long = R.build({ id = "x", who = "Nombre Apellido", created = 1792530000, at = 1792530000, status = "p", by = "Nombre Apellido-Nightslayer", expires = 0,
    recipe = string.rep("Receta larguísima ", 20), items = { { id = 111111, n = 20 }, { id = 222222, n = 20 }, { id = 333333, n = 20 }, { id = 444444, n = 20 }, { id = 555555, n = 20 }, { id = 666666, n = 20 }, { id = 777777, n = 20 }, { id = 888888, n = 20 } } })
  assert(#("Q;" .. long) <= 255 and R.parse(long), "entra en un mensaje: " .. #long)

  -- La cantidad que propone: lo que falta para hacerla una vez (o lo que pide, si ya lo tenés).
  assert(R.suggested({ need = 2, have = 1, bank = 0 }) == 1 and R.suggested({ need = 3, have = 9, bank = 0 }) == 3, "propuesta")

  -- Pedir un componente: queda guardado y sale por el canal como «Q;».
  local mine = R.setItem("Sage's Tea", 1001, 1)
  assert(mine and mine.status == "p" and mine.who == "Roguebash-Nightslayer" and #mine.items == 1, "pedido propio")
  assert(lastSent("^Q;rq1;" .. mine.id .. ";Roguebash%-Nightslayer;"), "sale por el canal")
  assert(R.mineFor("Sage's Tea"), "el checkbox lo ve tildado")
  -- Otro componente de la misma receta va en el mismo pedido; cambiar la cantidad lo actualiza.
  local again = R.setItem("Sage's Tea", 1002, 2)
  assert(again.id == mine.id and #again.items == 2 and again.items[2].n == 2, "dos componentes")
  again = R.setItem("Sage's Tea", 1002, 6)
  assert(again.id == mine.id and #again.items == 2 and again.items[2].n == 6, "cantidad nueva")
  -- Destildar uno deja el otro; destildar el último cierra el pedido.
  again = R.setItem("Sage's Tea", 1001, nil)
  assert(again.status == "p" and #again.items == 1 and again.items[1].id == 1002, "queda el otro")
  R.setItem("Sage's Tea", 1002, nil)
  assert(not R.mineFor("Sage's Tea"), "y se cierra")

  -- De otro miembro, por el canal: lo manda su autor (Q) o un reenvío (W) si el autor podía.
  local hz = R.build({ id = "hz1", who = "Healz", created = 200, at = 200, status = "p", by = "Healz", expires = 0, recipe = "Sage's Tea", items = { { id = 1001, n = 1 }, { id = 1002, n = 2 } } })
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. hz, "GUILD", "Otro-Dreamscythe")
  assert(not R.store().lines.hz1, "un Q de otro que no es el autor no vale")
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. hz, "GUILD", "Healz-Nightslayer")
  assert(R.store().lines.hz1, "el pedido de Healz entra")
  -- Forever: «Nombre Apellido» y el remitente llega con otro reino que el que da el juego acá.
  local fv = R.build({ id = "fv1", who = "Baldor Dwimorberg", created = 205, at = 205, status = "p", by = "Baldor Dwimorberg", expires = 0, recipe = "Venda", items = { { id = 1001, n = 3 } } })
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. fv, "GUILD", "Baldor Dwimorberg-OtroReino")
  assert(R.store().lines.fv1, "el pedido de Forever entra aunque el reino del remitente sea otro")
  R.store().lines.fv1 = nil
  -- Healz (rango 3) no puede trasladarlo ni ponerle vencimiento.
  local up = R.build({ id = "hz1", who = "Healz", created = 200, at = 210, status = "g", by = "Healz", expires = 0, recipe = "Sage's Tea", items = { { id = 1001, n = 1 } } })
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. up, "GUILD", "Healz-Nightslayer")
  assert(R.parse(R.store().lines.hz1).status == "p", "un miembro no traslada")
  local exp = R.build({ id = "hz1", who = "Healz", created = 200, at = 211, status = "p", by = "Healz", expires = 999999999999, recipe = "Sage's Tea", items = { { id = 1001, n = 1 } } })
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. exp, "GUILD", "Healz-Nightslayer")
  assert(R.parse(R.store().lines.hz1).expires == 0, "ni le pone vencimiento")
  -- Lo pendiente: el revisor lo ve; un miembro no.
  local tabs = R.tabRows("pending")
  assert(#tabs == 1 and tabs[1].id == "hz1", "pendientes del revisor")
  assert(#R.forItem(1002) == 1, "el revisor lo ve en el tooltip (pendiente)")
  local realName = GetUnitName
  GetUnitName = function() return "Otro-Dreamscythe" end
  assert(#R.forItem(1002) == 0, "un miembro no ve lo pendiente")
  GetUnitName = realName

  -- Trasladar (un oficial, rango 1): ahora lo ve toda la guild.
  local moved = R.setStatus(R.parse(R.store().lines.hz1), "g")
  assert(moved.status == "g" and moved.by == "Roguebash-Nightslayer", "trasladado")
  assert(lastSent("^Q;rq1;hz1;Healz%-Nightslayer;%d+;%d+;g;Roguebash%-Nightslayer;"), "el traslado sale por el canal")
  GetUnitName = function() return "Otro-Dreamscythe" end
  assert(#R.forItem(1002) == 1 and #R.tabRows("guild") == 1, "ya trasladado, lo ve cualquiera")
  GetUnitName = realName
  -- El que pidió cambia la cantidad sin perder el traslado.
  local qty = R.build({ id = "hz1", who = "Healz", created = 200, at = moved.at + 5, status = "g", by = "Healz", expires = 0, recipe = "Sage's Tea", items = { { id = 1002, n = 4 } } })
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. qty, "GUILD", "Healz-Nightslayer")
  local now = R.parse(R.store().lines.hz1)
  assert(now.status == "g" and now.items[1].n == 4, "cantidad nueva, sigue en la guild")

  -- Tooltip: «Requerido por la guild» con los nombres; en el vendedor, el aviso de no venderlo.
  local tt = { lines = {} }
  function tt:AddLine(t) self.lines[#self.lines + 1] = t end
  function tt:Show() end
  R.addLines(tt, 1002)
  assert(tt.lines[1] == "Requerido por la guild:" and tt.lines[2]:find("Healz ×4", 1, true), table.concat(tt.lines, " / "))
  MerchantFrame = CreateFrame("Frame")
  tt.lines = {}; R.addLines(tt, 1002)
  assert(tt.lines[3]:find("No lo vendas", 1, true), table.concat(tt.lines, " / "))
  MerchantFrame = nil
  tt.lines = {}; R.addLines(tt, 4242)
  assert(#tt.lines == 0, "ítem que nadie pide: nada")

  -- Vencimiento: nunca → 7 → 14 → 30 → nunca (solo revisores).
  local e = R.cycleExpiry(now); assert(e.expires == time() + 7 * 86400, "7 días")
  e = R.cycleExpiry(e); assert(e.expires == time() + 14 * 86400)
  e = R.cycleExpiry(e); assert(e.expires == time() + 30 * 86400)
  e = R.cycleExpiry(e); assert(e.expires == 0, "vuelve a nunca")

  -- Avisos al vender (bolsas) y al destruir.
  C_Container = { GetContainerNumSlots = function(b) return b == 0 and 2 or 0 end, GetContainerItemID = function(b, s) return s == 1 and 1002 or 5 end }
  local w = R.warnBags()
  assert(w and w:find("Mountain Silversage (Healz)", 1, true), tostring(w))
  local dialogText = CreateFrame("Frame"); dialogText:SetText("¿Destruir Mountain Silversage?")
  function GetCursorInfo() return "item", 1002 end
  function StaticPopup_FindVisible() return { text = dialogText } end
  R.onDeletePopup("DELETE_ITEM")
  assert(dialogText:GetText():find("Alguien de la guild necesita este ítem: Healz", 1, true), dialogText:GetText())
  C_Container, GetCursorInfo, StaticPopup_FindVisible = nil, nil, nil

  -- Alt+clic: los nombres listos para copiar.
  assert(R.showCopy(1002), "abre la ventanita")
  assert(not R.showCopy(4242), "si nadie lo pide, no")

  -- El que pidió lo cierra destildando; un miembro no cierra pedidos ajenos.
  local otherClose = R.build({ id = "hz1", who = "Healz", created = 200, at = e.at + 5, status = "c", by = "Otro", expires = 0, recipe = "Sage's Tea", items = { { id = 1002, n = 4 } } })
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. otherClose, "GUILD", "Otro-Dreamscythe")
  assert(R.parse(R.store().lines.hz1).status == "g", "Otro no lo cierra")
  local close = R.build({ id = "hz1", who = "Healz", created = 200, at = e.at + 6, status = "c", by = "Healz", expires = 0, recipe = "Sage's Tea", items = { { id = 1002, n = 4 } } })
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. close, "GUILD", "Healz-Nightslayer")
  assert(R.parse(R.store().lines.hz1).status == "c" and #R.forItem(1002) == 0, "cerrado: ya no aparece")
  assert(R.parse(R.store().lines.hz1).how == nil, "cerrado al estilo viejo: sin decir cómo")

  -- Cerrar como «Resuelto» o «Cancelado»: el GM y los oficiales cualquier pedido; un miembro, solo el suyo.
  local function hzLine(at, status, how, by)
    return R.build({ id = "hz2", who = "Healz", created = 220, at = at, status = status, by = by or "Healz", expires = 0, recipe = "Venda", items = { { id = 2592, n = 5 } }, how = how })
  end
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. hzLine(230, "p"), "GUILD", "Healz-Nightslayer")
  assert(R.store().lines.hz2, "pedido nuevo de Healz")
  assert(hzLine(240, "c", "r"):match(";Venda;2592:5;r$") and hzLine(240, "p", "r"):match(";2592:5$"), "«cómo» va al final y solo cerrado")
  local res = R.setStatus(R.parse(R.store().lines.hz2), "c", "r") -- Roguebash es oficial (rango 1)
  assert(res and res.status == "c" and res.how == "r", "el oficial lo marca resuelto")
  assert(lastSent("^Q;rq1;hz2;.*;c;Roguebash%-Nightslayer;.*;r$"), "sale por el canal con «r»")
  assert(#R.tabRows("closed") >= 1 and #R.tabRows("pending") == 0, "pasa a Cerrados")
  local back2 = R.parse("rq1;zz;A-B;1;2;c;A-B;0;X;1:1") -- addon viejo
  assert(back2 and back2.how == nil, "una línea vieja sigue valiendo")
  -- Reabrir (revisor) y cancelar.
  local re = R.setStatus(res, "g")
  assert(re.status == "g" and re.how == nil and #R.tabRows("guild") >= 1, "reabierto en la guild")
  local can = R.setStatus(re, "c", "x")
  assert(can.how == "x" and lastSent(";c;Roguebash%-Nightslayer;.*;x$"), "cancelado")
  -- Un miembro no cierra (ni resuelve) un pedido ajeno; el que pidió sí, y lo ven todos.
  local reo = R.setStatus(can, "g")
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. hzLine(reo.at + 5, "c", "r", "Otro"), "GUILD", "Otro-Dreamscythe")
  assert(R.parse(R.store().lines.hz2).status == "g", "Otro no lo resuelve")
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. hzLine(reo.at + 6, "c", "r"), "GUILD", "Healz-Nightslayer")
  assert(R.parse(R.store().lines.hz2).how == "r", "Healz lo da por resuelto")
  -- Cerrado en el sitio: llega por Plans.lua con «x».
  local webClose = "rq1;hz2;Healz-Nightslayer;220;" .. (reo.at + 50) .. ";c;@web;0;Venda;2592:5;x"
  RebirthTrackRequests = { at = 1, lines = { anniversary = { webClose } } }
  assert(R.loadWeb() == 1 and R.parse(R.store().lines.hz2).how == "x", "cancelado en el sitio")
  RebirthTrackRequests = nil
  -- Destildar el propio lo cancela.
  local own = R.setItem("Té de prueba", 2592, 2)
  R.setItem("Té de prueba", 2592, nil)
  assert(R.parse(R.store().lines[own.id]).how == "x", "destildar = cancelado")
  -- La ventana: en «En la guild» los botones Resuelto y Cancelar, y en Cerrados el estado.
  local g3 = R.build({ id = "hz3", who = "Healz", created = 300, at = 300, status = "g", by = "Roguebash", expires = 0, recipe = "Poción", items = { { id = 1001, n = 1 } } })
  R.accept(g3, false)
  ns.openRequests("guild")
  click("Resuelto")
  assert(R.parse(R.store().lines.hz3).how == "r", "botón Resuelto")
  ns.openRequests("closed")
  local nClosed = #R.tabRows("closed")
  click("Reabrir")
  assert(#R.tabRows("closed") == nClosed - 1, "botón Reabrir")
  local nGuild = #R.tabRows("guild")
  ns.openRequests("guild")
  click("Cancelar")
  assert(#R.tabRows("guild") == nGuild - 1, "botón Cancelar")
  print("pedidos: resueltos y cancelados OK")

  -- Lo del sitio (Plans.lua) entra solo desde el archivo; por el canal, solo si lo reenvía un revisor.
  local web = "rq1;wb1;Healz-Nightslayer;300;400;g;@web;0;Poción;1001:5"
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. web, "GUILD", "Healz-Nightslayer")
  assert(not R.store().lines.wb1, "un miembro no puede hacerse pasar por el sitio")
  RebirthTrackRequests = { at = 400, lines = { anniversary = { web } } }
  local before = #sentAddon
  assert(R.loadWeb() == 1 and R.parse(R.store().lines.wb1).status == "g", "lo trasladado en el sitio llega al juego")
  assert(#sentAddon > before and lastSent("^Q;rq1;wb1;"), "y un revisor lo reenvía a la guild")
  assert(R.loadWeb() == 0, "dos veces no")
  RebirthTrackRequests = nil

  -- Al entrar: «R;desde» y se le reenvía lo más nuevo («W;»), que vale si el autor podía.
  fire("CHAT_MSG_ADDON", "RTK1", "R;0", "GUILD", "Otro-Dreamscythe")
  assert(lastSent("^W;rq1;"), "reenvía lo que tiene")
  local relay = R.build({ id = "rl1", who = "Healz", created = 500, at = 500, status = "p", by = "Healz", expires = 0, recipe = "Venda", items = { { id = 2592, n = 3 } } })
  fire("CHAT_MSG_ADDON", "RTK1", "W;" .. relay, "GUILD", "Otro-Dreamscythe")
  assert(R.store().lines.rl1, "un reenvío del pedido de Healz vale")
  -- El que entra ya tiene cambios más nuevos que mi pedido abierto: igual se lo reenvío.
  local mio = R.setItem("Té viejo", 2592, 4)
  local n0 = #sentAddon
  fire("CHAT_MSG_ADDON", "RTK1", "R;" .. (mio.at + 100000), "GUILD", "Otro-Dreamscythe")
  local got
  for i = n0 + 1, #sentAddon do if sentAddon[i][2]:find("^W;rq1;" .. mio.id .. ";") then got = true end end
  assert(got, "mis pedidos abiertos llegan al que entra aunque su «desde» sea más nuevo")
  R.setItem("Té viejo", 2592, nil)

  -- Revisores: solo el GM cambia la lista; los que agrega revisan.
  assert(not R.setReviewers({ "Otro-Dreamscythe" }), "Roguebash (rango 1) no es GM")
  local realRoster = GetGuildRosterInfo
  GetGuildRosterInfo = function(i) if i == 3 then return "Otro-Dreamscythe", "Guild Master", 0 end return realRoster(i) end
  fire("CHAT_MSG_ADDON", "RTK1", "Y;rv1;600;Healz-Nightslayer;Healz-Nightslayer", "GUILD", "Healz-Nightslayer")
  assert(not R.store().reviewers, "la lista de alguien que no es GM no vale")
  fire("CHAT_MSG_ADDON", "RTK1", "Y;rv1;600;Otro-Dreamscythe;Healz-Nightslayer", "GUILD", "Otro-Dreamscythe")
  GetGuildRosterInfo = realRoster
  assert(R.store().reviewers and R.isReviewer("Healz-Nightslayer"), "Healz ahora revisa")

  -- Ventana con pestañas.
  ns.openRequests("guild")
  assert(_G.RebirthTrackRequestsFrame == nil or true)
  R.refreshWin()
  ns.openRequests("reviewers")
  SlashCmdList.REBIRTHTRACK("pedidos")

  -- Apagado desde las opciones: ni tooltip ni canal ni ventana.
  RebirthTrackDB.settings.requests = false
  local n = count(R.store().lines)
  fire("CHAT_MSG_ADDON", "RTK1", "Q;" .. R.build({ id = "off1", who = "Healz", created = 700, at = 700, status = "p", by = "Healz", expires = 0, recipe = "X", items = { { id = 1, n = 1 } } }), "GUILD", "Healz-Nightslayer")
  assert(count(R.store().lines) == n, "apagado no recibe")
  tt.lines = {}; R.addLines(tt, 2592); assert(#tt.lines == 0, "apagado no muestra")
  RebirthTrackDB.settings.requests = nil

  -- Se olvidan los cerrados hace más de 30 días.
  R.store().lines.old = "rq1;old;Healz-Nightslayer;1;2;c;Healz-Nightslayer;0;Vieja;1:1"
  R.prune()
  assert(not R.store().lines.old and R.store().lines.rl1, "limpia lo viejo")
  print("pedidos a la guild OK")
end

-- Opción «Mostrar lo del banco en las recetas»: apagada, no hay etiquetas.
do
  local C = ns._bankCraft
  RebirthTrackBank = { v = 2, at = time(), containers = { { id = 6, slots = 2, items = { { id = 2592, n = 6 } } } } }
  TradeSkillFrame = CreateFrame("Frame")
  TradeSkillSkill1 = CreateFrame("Button"); TradeSkillSkill1.GetID = function() return 3 end; TradeSkillSkill1.GetName = function() return "TradeSkillSkill1" end
  function GetTradeSkillInfo() return "Venda de lana gruesa", "medium", 1 end
  function GetTradeSkillNumReagents() return 1 end
  function GetTradeSkillReagentInfo() return "Paño de lana", "tex", 2, 2 end
  function GetTradeSkillReagentItemLink() return "|cffffffff|Hitem:2592::::::::|h[Paño de lana]|h|r" end
  C.refresh("trade")
  assert(TradeSkillSkill1.rtBank:IsShown(), "prendida por defecto")
  RebirthTrackDB.settings.bankCraft = false
  C.refresh("trade")
  assert(not TradeSkillSkill1.rtBank:IsShown(), "apagada: sin etiqueta")
  RebirthTrackDB.settings.bankCraft = nil
  -- Lo que pide la receta elegida, para «Solicitar a la Guild».
  local rs = ns.recipeReagents("trade", 3)
  assert(#rs == 1 and rs[1].id == 2592 and rs[1].need == 2 and rs[1].bank == 6, "componentes con el banco")
  -- El checkbox «Solicitar a la Guild» al lado de cada componente de la receta elegida.
  local R = ns._requests
  ProfessionsFrame = nil
  TradeSkillReagent1 = CreateFrame("Button")
  function GetTradeSkillSelectionIndex() return 3 end
  function GetTradeSkillReagentInfo() return "Paño de lana", "tex", 2, 0 end
  R.updatePickers()
  local p = R.pickers[1]
  assert(p and p:IsShown() and p.id == 2592 and p.n:GetText() == "2", "se ve al lado del componente (con el banco alcanza: propone lo que pide la receta)")
  assert(not R.pickers[2], "uno por componente")
  p.n:SetText("5")
  p.check.GetChecked = function() return true end
  p.check.scripts.OnClick(p.check)
  local mine = R.mineFor("Venda de lana gruesa")
  assert(mine and mine.items[1].id == 2592 and mine.items[1].n == 5, "pide ese componente con la cantidad del cuadrito")
  p.check.GetChecked = function() return false end
  p.check.scripts.OnClick(p.check)
  assert(not R.mineFor("Venda de lana gruesa"), "destildar lo cierra")
  -- Ventana nueva (Forever): los huecos de SchematicForm.reagentSlots.
  TradeSkillFrame:Hide()
  local slot = CreateFrame("Frame"); slot.Name = slot:CreateFontString()
  slot.GetReagentSlotSchematic = function() return { reagents = { { itemID = 10938 } } } end
  ProfessionsFrame = CreateFrame("Frame")
  ProfessionsFrame.CraftingPage = { SchematicForm = { reagentSlots = { [1] = { slot } }, GetRecipeInfo = function() return { recipeID = 77, name = "Esencia" } end } }
  C_TradeSkillUI = { GetRecipeSchematic = function() return { reagentSlotSchematics = { { reagentType = 1, quantityRequired = 2, reagents = { { itemID = 10938 } } } } } end }
  R.updatePickers()
  assert(R.pickers[1]:IsShown() and R.pickers[1].id == 10938 and R.pickers[1].lastFrame == slot and not R.pickers[2], "hueco de la ventana nueva")
  ProfessionsFrame, C_TradeSkillUI = nil, nil
  TradeSkillFrame:Show()
  RebirthTrackDB.settings.requests = false
  R.updatePickers(); assert(not R.pickers[1]:IsShown(), "apagado: sin checkbox")
  RebirthTrackDB.settings.requests = nil
  RebirthTrackBank = nil
  print("opción banco en recetas OK")
end

-- Checkbox de pedidos con los componentes en 2 columnas (ventana nueva de Forever): cada uno queda
-- pegado a su fila, dentro de su columna y de la ventana; con 1 columna no cambia nada.
do
  local R = ns._requests
  local PICK_W, PAD = 52, 4
  -- Como la captura (Cinturón de seda azur): 4 a la izquierda, la Hebilla sola a la derecha.
  local WIN_RIGHT, COL1, COL2, BTN, NAME_W = 700, 300, 480, 44, 180
  local names = { { "Madeja de paño de seda", 150 }, { "Agua elemental", 90 }, { "Tinte azul", 60 }, { "Hilo refinado", 80 }, { "Hebilla de hierro", 100 } }
  local rows = {}
  for i, n in ipairs(names) do
    local left = i <= 4 and COL1 or COL2
    rows[i] = { left = left, nameLeft = left + BTN, nameRight = left + BTN + NAME_W, textW = n[2] }
  end
  local lay = R.pickerLayout(rows, WIN_RIGHT)
  assert(lay and #lay == 5, "con 2 columnas calcula una posición por componente")
  for i, r in ipairs(rows) do
    local limit = i <= 4 and COL2 or WIN_RIGHT
    local x0 = r.nameLeft + lay[i].x
    local drawn = lay[i].w
    assert(x0 + PICK_W <= limit - PAD, ("%s: el checkbox no se mete en la columna de al lado ni sale de la ventana (%d > %d)"):format(names[i][1], x0 + PICK_W, limit - PAD))
    assert(x0 > r.nameLeft + drawn, names[i][1] .. ": el checkbox va después del texto, sin pisarlo")
    assert(x0 > r.left, names[i][1] .. ": el checkbox queda en su propia fila/columna")
  end
  assert(lay[1].x == lay[2].x and lay[2].x == lay[3].x and lay[3].x == lay[4].x, "los checkbox de una columna quedan alineados")
  assert(rows[1].nameLeft + lay[1].x + PICK_W == COL2 - PAD, "al final de su columna")
  assert(rows[5].nameLeft + lay[5].x + PICK_W == WIN_RIGHT - PAD, "la última columna, contra el borde de la ventana")
  -- Una sola columna: no cambia (se ancla como siempre).
  local one = {}
  for i = 1, 4 do one[i] = { left = COL1, nameLeft = COL1 + BTN, nameRight = COL1 + BTN + NAME_W, textW = 150 } end
  assert(R.pickerLayout(one, WIN_RIGHT) == nil, "1 columna: sin cambios")
  assert(R.pickerLayout({ { left = 1 }, { left = 400 } }, WIN_RIGHT) == nil, "sin geometría: sin cambios")

  -- En la ventana nueva con geometría simulada: anclado al nombre de su fila y nombre achicado.
  local function fs(left, w, textW)
    local f = { w = w }
    f.GetLeft = function() return left end
    f.GetRight = function() return left + f.w end
    f.GetWidth = function() return f.w end
    f.SetWidth = function(_, v) f.w = v end
    f.GetStringWidth = function() return textW end
    return f
  end
  local slots, byIndex = {}, {}
  for i, n in ipairs(names) do
    local left = i <= 4 and COL1 or COL2
    local slot = CreateFrame("Frame")
    slot.GetLeft = function() return left end
    slot.Name = fs(left + BTN, NAME_W, n[2])
    local id = 20000 + i
    slot.GetReagentSlotSchematic = function() return { reagents = { { itemID = id } } } end
    slots[i], byIndex[i] = slot, { reagentType = 1, quantityRequired = 2, reagents = { { itemID = id } } }
  end
  ProfessionsFrame = CreateFrame("Frame"); ProfessionsFrame.GetRight = function() return WIN_RIGHT end
  ProfessionsFrame.CraftingPage = { SchematicForm = { reagentSlots = { [1] = slots }, GetRecipeInfo = function() return { recipeID = 88, name = "Cinturón de seda azur" } end } }
  C_TradeSkillUI = { GetRecipeSchematic = function() return { reagentSlotSchematics = byIndex } end }
  local prevTrade = TradeSkillFrame; TradeSkillFrame = nil
  R.updatePickers()
  for i = 1, 5 do
    local p = R.pickers[i]
    assert(p and p:IsShown() and p.lastFrame == slots[i], "picker en el hueco " .. i)
    assert(p.spec and p.spec:match("^col:"), "anclado por columna en el hueco " .. i)
  end
  assert(slots[1].Name.w == 74 and R.shrunk[slots[1].Name] == NAME_W, "el nombre ocupa lo que queda de su columna")
  assert(slots[5].Name.w == 114 and R.pickers[5].spec == "col:120", "la Hebilla: checkbox al final, dentro de la ventana " .. slots[5].Name.w .. " " .. tostring(R.pickers[5].spec))
  -- Si pasa a una sola columna (otra receta), el nombre vuelve a su ancho y el anclaje al de siempre.
  for i = 1, 5 do slots[i].GetLeft = function() return COL1 end; slots[i].Name.GetLeft = function() return COL1 + BTN end end
  R.updatePickers()
  assert(slots[1].Name.w == NAME_W and slots[5].Name.w == NAME_W and not next(R.shrunk), "1 columna: los nombres vuelven a su ancho")
  assert(R.pickers[1].spec == "row", "1 columna: anclaje de siempre")
  ProfessionsFrame, C_TradeSkillUI, TradeSkillFrame = nil, nil, prevTrade
  R.updatePickers()
  print("pedidos en 2 columnas OK")
end

-- ── Profesiones de la guild (/rt profesiones) ─────────────────────────────────────────────
do
  local P = ns._professions
  local D = RebirthTrackDB.data
  local now = time()
  -- Lo propio de las pruebas de antes (Collect.lua) se aparta: acá solo cuentan los de abajo.
  local MEc, saved = D["Player-6065-044C2423"], {}
  for k, v in pairs(MEc) do if k:match("^r1") or k:match("^cd1") or k == "sk1" then saved[k] = v; MEc[k] = nil end end
  D["Player-6065-0411"] = {
    p1 = "@Healz;p1;Player-6065-0411;" .. now .. ";Healz;Nightslayer;us;5;PRIEST;Human;60;Alliance;Rebirth Knights",
    sk1 = "@Healz;sk1;Player-6065-0411;" .. now .. ";Alquimia=300/300,Herboristería=280/300",
    ["r1:Alquimia"] = "@Healz;r1;Player-6065-0411;" .. now .. ";Alquimia;300;300;s3450,s2330,s99999,s2835",
    ["cd1:Alquimia"] = "@Healz;cd1;Player-6065-0411;" .. now .. ";Alquimia;s11479=" .. (now + 7200),
  }
  D["Player-6065-0500"] = { -- de otra guild: no cuenta
    p1 = "@Mole;p1;Player-6065-0500;" .. now .. ";Mole;Nightslayer;us;5;MAGE;Gnome;60;Alliance;Otra guild",
    ["r1:Alquimia"] = "@Mole;r1;Player-6065-0500;" .. now .. ";Alquimia;150;300;s2330",
  }
  D["Player-6065-0600"] = { -- lista mezclada de una versión vieja: la receta de Alquimia en Primeros auxilios
    p1 = "@Thal;p1;Player-6065-0600;" .. now .. ";Thal;Nightslayer;us;5;HUNTER;Dwarf;60;Alliance;Rebirth Knights",
    ["r1:Primeros auxilios"] = "@Thal;r1;Player-6065-0600;" .. now .. ";Primeros auxilios;150;225;s3450,s3275",
  }
  RebirthTrackCatalog = { at = now, games = { anniversary = {
    recipes = {
      alchemy = {
        "3450;3825;1;2;175;175,190,205,220;inv_potion_43;Elixir de fortaleza;3355:1,3372:1;3830:1:Receta Elixir de fortaleza;trainer:::1800~vendorAt:Kendor Kabonka:Ventormenta:",
        "2330;118;1;1;1;1,55,75,95;inv_potion_49;Poción de sanación menor;2447:1,765:1;;trainer:::10",
        "11479;7068;1;2;225;;inv_misc_stonetablet_05;Transmutar: hierro a oro;3575:1;;trainer:::5000",
      },
      firstaid = { "3275;1251;1;1;1;;inv_misc_bandage_15;Venda de lino;2589:1;;starter" },
    },
    items = { [3355] = "Raíz de ira;inv_misc_herb_07;1", [3372] = "Vial;inv_drink_06;1" },
  } } }
  P.resetCatalog()
  local profs, byGuid = P.build()
  local alc = profs.alchemy
  assert(alc and #alc.members == 1 and alc.members[1].guid == "Player-6065-0411", "Alquimia: solo Healz (Mole es de otra guild)")
  assert(alc.members[1].rank == 300 and alc.members[1].max == 300, "nivel del sk1")
  assert(alc.members[1].recipes == 3, "sin el veneno y con la que no está en el catálogo: " .. alc.members[1].recipes)
  assert(#alc.members[1].cds == 1, "cooldown")
  assert(profs.firstaid and profs.firstaid.members[1].recipes == 1, "la de Alquimia anotada en Primeros auxilios se saca")
  assert(profs.herbalism and profs.herbalism.members[1].rank == 280, "las de recolección salen del sk1")
  local rows = P.recipeRows(alc, "alchemy")
  assert(#rows == 4, "las 3 del catálogo y la que no está: " .. #rows)
  local byKey = {}
  for _, r in ipairs(rows) do byKey[r.key] = r end
  assert(#byKey.s3450.who == 1 and #byKey.s11479.who == 0 and byKey.s99999.loose, "quién sabe cada una")
  local f = P.filterRows(rows, { onlyKnown = true, sort = "level" })
  assert(#f == 3 and f[1].key == "s2330", "solo adquiridas, de la más simple a la más compleja")
  assert(#P.filterRows(rows, { q = "fortaleza" }) == 1, "buscador")
  assert(#P.filterRows(rows, { rank = 2 }) == 1 and P.filterRows(rows, { rank = 2 })[1].key == "s3450", "nivel Experto (150–224)")
  assert(#P.filterRows(rows, { picks = { ["Player-6065-0411"] = true } }) == 3, "por personaje")
  assert(P.targetName(byGuid["Player-6065-0411"]) == "Healz", "mismo reino: sin reino")
  -- La ventana: el mosaico la abre, las dos pestañas se dibujan y el clic derecho en un nombre ofrece susurrar.
  click("Profesiones")
  local w = P.window()
  assert(w and w:IsShown(), "se abre desde la principal")
  ns.openProfessions("members", "alchemy")
  assert(not w.err, "por profesión se dibuja: " .. tostring(w.err))
  click("Healz") -- clic en la fila: sus recetas
  assert(RebirthTrackDB.ui.profs.tab == "recipes" and RebirthTrackDB.ui.profs.picks["Player-6065-0411"], "pasa a recetas con Healz elegido")
  RebirthTrackDB.ui.profs.picks = nil
  ns.openProfessions("recipes", "alchemy")
  assert(not w.err, "recetas se dibuja: " .. tostring(w.err))
  click("Elixir de fortaleza")
  assert(not w.err and w.selRow and w.selRow.key == "s3450", "el detalle se dibuja: " .. tostring(w.err))
  local told
  ChatFrame_SendTell = function(n) told = n end
  P.nameMenu(byGuid["Player-6065-0411"])
  click("Susurrar")
  assert(told == "Healz", "susurra a Healz")
  -- Sin el catálogo de la web: solo las que sabe alguien.
  RebirthTrackCatalog = nil
  P.resetCatalog()
  profs = P.build()
  rows = P.recipeRows(profs.alchemy, "alchemy")
  assert(#rows == 3, "sin catálogo, las 3 anotadas (sin el veneno): " .. #rows)
  ns.openProfessions("recipes", "alchemy")
  assert(not w.err, "sin catálogo se dibuja: " .. tostring(w.err))
  ns.openProfessions("members", "herbalism")
  assert(not w.err, tostring(w.err))
  rt("profesiones")
  for _, g in ipairs({ "Player-6065-0411", "Player-6065-0500", "Player-6065-0600" }) do D[g] = nil end
  for k, v in pairs(saved) do MEc[k] = v end
  print("profesiones de la guild OK")
end

-- Plan › materiales: «Solo lo que falta» con los componentes del catálogo y filtro por profesión.
do
  local x = { rank = 80, prof = { key = "mining", name = "Minería", mats = { { item = 2770, count = 130, name = "Mena de cobre" } },
    steps = { { from = 1, to = 65, crafts = 70, spell = 2657 }, { from = 65, to = 125, crafts = 60, spell = 2659 } } } }
  RebirthTrackCatalog = nil; ns._professions.resetCatalog()
  assert(ns._planRemaining(x) == nil, "sin catálogo no se puede calcular (va el total)")
  RebirthTrackCatalog = { games = { anniversary = { recipes = { mining = {
    "2657;2840;1;1;1;;inv_ingot_02;Fundir cobre;2770:1;;trainer:::",
    "2659;2841;1;1;65;;inv_ingot_bronze;Fundir bronce;2770:1,2771:1;;trainer:::" } }, items = { [2771] = "Mena de estaño;inv_ore_tin_01;1" } } } }
  ns._professions.resetCatalog()
  local left = ns._planRemaining(x)
  assert(left and #left == 2, "lo que falta desde 80: el resto del paso 2")
  assert(left[1].item == 2770 and left[1].count == 45 and left[2].item == 2771 and left[2].count == 45 and left[2].name == "Mena de estaño", "45 de cada uno (de 80 a 125)")
  x.rank = 200
  assert(#ns._planRemaining(x) == 0, "pasada la ruta no falta nada")
  ns.openPlan()
  ns.openPlan(nil, "summary")
  click("Solo lo que falta")
  assert(RebirthTrackDB.ui.planMats.left, "queda prendido")
  click("Solo lo que falta")
  assert(not RebirthTrackDB.ui.planMats.left, "y se apaga")
  RebirthTrackCatalog = nil; ns._professions.resetCatalog()
  print("plan › materiales que faltan OK")
end

-- El árbol de talentos real de la clase (tt1): cada rama con todos sus talentos, se comparte.
do
  local D = RebirthTrackDB.data
  local ME = "Player-6065-044C2423"
  local oldN, oldT, oldI = GetNumTalentTabs, GetNumTalents, GetTalentInfo
  function GetNumTalentTabs() return 2 end
  function GetTalentTabInfo(tab) return tab == 1 and "Asesinato" or "Combate", "", 0 end
  function GetNumTalents(tab) return tab == 1 and 2 or 1 end
  function GetTalentInfo(tab, i)
    if tab == 1 and i == 1 then return "Remate mejorado", 132292, 1, 1, 2, 3 end
    if tab == 1 and i == 2 then return "Golpes despiadados", 132109, 2, 2, 0, 3 end
    return "Precisión", 132222, 1, 2, 0, 5
  end
  function GetTalentPrereqs(tab, i) if tab == 1 and i == 2 then return 1, 1 end end
  function GetTalentLink(tab, i) return tab == 1 and i == 1 and "|cff4e96f7|Htalent:276:2|h[Remate mejorado]|h|r" or nil end
  sentAddon = {}
  ns._collect.collectTalentTree()
  assert(D[ME]["tt1:1"] == "tt1;" .. ME .. ";" .. time() .. ";1;ROGUE;Asesinato;1:1:3:276:0:0:Remate mejorado:132292,2:2:3:0:1:1:Golpes despiadados:132109", tostring(D[ME]["tt1:1"]))
  assert(D[ME]["tt1:2"]:match(";2;ROGUE;Combate;1:2:5:0:0:0:Precisión:132222$"), D[ME]["tt1:2"])
  local n = 0
  for _, m in ipairs(sentAddon) do if m[2]:find(";tt1;", 1, true) then n = n + 1 end end
  assert(n == 2, "las dos ramas se comparten")
  GetNumTalentTabs, GetNumTalents, GetTalentInfo = oldN, oldT, oldI
  print("árbol de talentos real OK")
end

-- Plan pegado viejo de otro personaje de la misma clase (Brujo) en WoW Forever (C_Traits, sin
-- GetTalentInfo): el árbol cruza lo gastado con el juego, sale entero (las tres ramas) con el árbol de
-- la clase de Plans.lua y los íconos del juego; sin ese árbol, avisa que hay que volver a copiarlo.
do
  local saved = { GetNumTalentTabs, GetNumTalents, GetTalentInfo, UnitClass }
  GetNumTalentTabs, GetNumTalents, GetTalentInfo = nil, nil, nil
  UnitClass = function() return "Brujo", "WARLOCK", 9 end
  -- Texto viejo (antes del sitio 0.9.56): solo lo planeado, sin ícono ni requisito, sin Destrucción.
  local body = table.concat({
    "RTP1;cj01;Cj;bearg;Orco;Warlock;pve;1",
    "B;0;Aflicción", "B;1;Demonología", "B;2;Destrucción",
    "T;0;1;2;4;4;Supresión;18174;Suppression",
    "T;0;2;3;5;5;Corrupción mejorada;1;Improved Corruption", -- hechizo que no es el del juego: por nombre inglés
    "T;1;1;2;1;1;Abrazo demoníaco;18697;Demonic Embrace",
  }, "\n")
  local plan = ns.planParse(body .. "\nZ;" .. ns.planCrc32(body))[1].plan
  local NODES = {
    { id = 1, spell = 18174, rank = 4, max = 4, icon = 136230 },
    { id = 2, spell = 17810, rank = 5, max = 5, name = "Improved Corruption", icon = 136118 },
    { id = 3, spell = 18697, rank = 1, max = 1, icon = 136172 },
    { id = 4, spell = 17815, rank = 2, max = 5, name = "Improved Immolate", icon = 135817 }, -- fuera del plan
  }
  local by = {}
  for _, n in ipairs(NODES) do by[n.id] = n end
  C_ClassTalents = { GetActiveConfigID = function() return 42 end }
  C_Traits = {
    GetConfigInfo = function(cfg) return cfg == 42 and { treeIDs = { 7 } } or nil end,
    GetTreeNodes = function() local ids = {}; for _, n in ipairs(NODES) do ids[#ids + 1] = n.id end; return ids end,
    GetNodeInfo = function(_, id) local n = by[id]; return n and { ranksPurchased = n.rank, maxRanks = n.max, activeEntry = { entryID = id } } end,
    GetEntryInfo = function(_, e) return { definitionID = e } end,
    GetDefinitionInfo = function(d) return { spellID = by[d].spell } end,
    GetConfigIDBySystemID = function() return 0 end,
  }
  C_Spell = {
    GetSpellName = function(id) for _, n in ipairs(NODES) do if n.spell == id then return n.name or ("Hechizo " .. id) end end end,
    GetSpellTexture = function(id) for _, n in ipairs(NODES) do if n.spell == id then return n.icon end end end,
  }
  local st = ns._planTraits.state()
  -- Sin el árbol de la clase: lo planeado con lo gastado del juego (antes salía todo en 0) y el aviso.
  RebirthTrackTalents = nil
  local trees, partial = ns._planDraw.planTrees(plan, st)
  assert(partial, "plan viejo sin árbol de la clase: incompleto")
  assert(trees[1].talents[1].rank == 4 and trees[1].talents[1].want == 4, "Supresión 4/4 cruzado por hechizo")
  assert(trees[1].talents[2].rank == 5, "Corrupción mejorada 5/5 cruzada por nombre inglés")
  assert(trees[1].talents[2].icon == 136118, "el ícono del juego")
  assert(#trees == 3 and trees[3].name == "Destrucción" and #trees[3].talents == 0, "las tres ramas aunque una no tenga nada planeado")
  ns.openPlan(body .. "\nZ;" .. ns.planCrc32(body))
  ns.openPlan(nil, "talents")
  local note = ns._planDraw.note()
  assert(note and note.shown and note.text:find("Volvé a copiarlo", 1, true), "avisa que el plan es viejo")
  local g = ns._planDraw.grid()
  assert(g.trees[1].cells[1].rank.text == "4/4" and g.trees[1].cells[2].rank.text == "5/5", "el árbol marca lo aprendido")
  -- Con el árbol de la clase de Plans.lua: entero, con ícono y requisito, y lo planeado encima.
  RebirthTrackTalents = { games = { forever = { WARLOCK = {
    "B;0;Aflicción", "B;1;Demonología", "B;2;Destrucción",
    "T;0;1;2;0;4;Supresión;18174;Suppression;spell_shadow_unsummonbuilding;",
    "T;0;1;3;0;5;Corrupción mejorada;17810;Improved Corruption;spell_shadow_abominationexplosion;",
    "T;0;2;3;0;2;Toque persistente;18265;Lingering Touch;spell_shadow_lifedrain;1.3",
    "T;1;1;2;0;1;Abrazo demoníaco;18697;Demonic Embrace;spell_shadow_metamorphosis;",
    "T;2;1;2;0;5;Inmolar mejorado;17815;Improved Immolate;spell_fire_immolation;",
  } } } }
  trees, partial = ns._planDraw.planTrees(plan, st)
  assert(not partial and #trees == 3, "entero con el árbol de la clase")
  local aff = trees[1].talents
  assert(#aff == 3 and aff[2].name == "Corrupción mejorada" and aff[2].row == 1 and aff[2].col == 3, "la posición del árbol de la clase")
  assert(aff[2].want == 5 and aff[2].rank == 5, "lo planeado por nombre aunque el plan viejo lo tenga en otro lugar")
  assert(aff[3].want == 0 and aff[3].pre == "0-1-3" and aff[3].icon == "Interface\\Icons\\spell_shadow_lifedrain", "rango 0 con ícono y requisito")
  assert(trees[3].talents[1].rank == 2 and trees[3].talents[1].want == 0, "Destrucción con lo gastado fuera del plan")
  ns.planRefresh()
  assert(not note.shown, "sin aviso")
  assert(g.trees[3].shown and g.trees[3].cells[1].rank.text == "2", "Destrucción dibujada")
  assert(g.trees[1].count.text:find("9", 1, true), "Aflicción 9 gastados")
  -- Otra clase: sin lo gastado (es de otro personaje), con el árbol entero igual.
  UnitClass = function() return "Mago", "MAGE", 8 end
  trees = ns._planDraw.planTrees(plan, st)
  assert(trees[1].talents[1].rank == 0 and trees[1].talents[1].want == 4, "otra clase: solo lo planeado")
  click("Borrar pegados")
  RebirthTrackTalents, C_ClassTalents, C_Traits, C_Spell = nil, nil, nil, nil
  GetNumTalentTabs, GetNumTalents, GetTalentInfo, UnitClass = saved[1], saved[2], saved[3], saved[4]
  print("plan pegado viejo con C_Traits OK")
end

-- Personaje ya vinculado (Plans.lua › RebirthTrackLinked): sin «Vincular» y con «✓ Vinculado».
do
  assert(not ns.isLinked(), "sin la lista y sin recordarlo: no vinculado")
  assert(pcall(click, "Vincular"), "sin vincular, está el mosaico")
  RebirthTrackLinked = { games = { anniversary = { "Player-6065-044C2423;Roguebash;Nightslayer" } } }
  assert(ns.isLinked(), "por guid")
  RebirthTrackLinked = { games = { anniversary = { ";roguebash;Nightslayer" } } }
  assert(ns.isLinked(), "por nombre y reino")
  RebirthTrackLinked = { games = { anniversary = { ";Roguebash;OtroReino" } } }
  assert(not ns.isLinked(), "otro reino no")
  RebirthTrackLinked = { games = { anniversary = { "Player-6065-044C2423;Roguebash;Nightslayer" } } }
  ns.refreshMain()
  local tileShown, chip
  for _, f in ipairs(__frames or {}) do end
  -- Al actualizar el addon Plans.lua llega vacío (sin lista) hasta que la app lo reescribe: sigue vinculado.
  assert(ns.isLinked(), "con la lista")
  RebirthTrackLinked = nil
  assert(ns.isLinked(), "Plans.lua vacío tras actualizar: recuerda que estaba vinculado")
  ns.refreshMain()
  -- Con lista, manda la lista: si la app dice que ya no está, deja de estarlo (y se olvida).
  RebirthTrackLinked = { games = { anniversary = {} } }
  assert(not ns.isLinked(), "la lista sin él: desvinculado")
  RebirthTrackLinked = nil
  assert(not ns.isLinked(), "y no lo vuelve a recordar")
  RebirthTrackLinked = { games = {} }
  assert(not ns.isLinked(), "lista de la app sin este juego: no vinculado")
  ns.refreshMain()
  print("vinculado OK")
end

-- Lo que se compra en un vendedor: lo que vende el que abrís (solo stock infinito y por oro) se anota y
-- se comparte; lo que llega por el canal se guarda si no lo tenías; una lista fija para lo conocido.
do
  local merch = {
    { "|Hitem:2692:0|h[Especias picantes]|h", 100, 1, -1 },
    { "|Hitem:2320:0|h[Hilo basto]|h", 50, 5, -1 },
    { "|Hitem:9999:0|h[Limitado]|h", 500, 1, 3 },
  }
  function GetMerchantNumItems() return #merch end
  function GetMerchantItemInfo(i) return "x", nil, merch[i][2], merch[i][3], merch[i][4], true, true, nil end
  function GetMerchantItemLink(i) return merch[i][1] end
  local oldUN = UnitName
  UnitName = function(u) if u == "npc" then return "Tharynn Bouden" end return oldUN(u) end
  function GetZoneText() return "Bosque de Elwynn" end
  sentAddon = {}
  fire("MERCHANT_SHOW")
  assert(ns.vendorInfo(2692).price == 100 and ns.vendorInfo(2692).vendor == "Tharynn Bouden", "se anota con precio y vendedor")
  assert(ns.vendorInfo(2320).price == 10, "precio por unidad (50 por 5)")
  assert(not RebirthTrackDB.vendors[9999], "lo de stock limitado no")
  local sentV = 0
  for _, m in ipairs(sentAddon) do if m[2]:find("^V;") then sentV = sentV + 1 end end
  assert(sentV == 2, "se comparte lo nuevo: " .. sentV)
  sentAddon = {}
  fire("MERCHANT_SHOW")
  for _, m in ipairs(sentAddon) do assert(not m[2]:find("^V;"), "lo mismo no se vuelve a mandar") end
  UnitName = oldUN
  fire("CHAT_MSG_ADDON", "RTK1", "V;4291;400;Otro vendedor;Orgrimmar", "GUILD", "Healz-Nightslayer")
  assert(ns.vendorInfo(4291).vendor == "Otro vendedor", "lo que llega por el canal se guarda")
  fire("CHAT_MSG_ADDON", "RTK1", "V;2692;1;Pisador;X", "GUILD", "Healz-Nightslayer")
  assert(ns.vendorInfo(2692).price == 100, "no pisa lo que ya sabía")
  assert(ns.vendorText(2692):find("Tharynn Bouden", 1, true) and ns.vendorText(2692):find("1p", 1, true), ns.vendorText(2692))
  assert(ns.vendorText(3371) == "se vende en vendedores", "lista fija")
  assert(ns.vendorText(12345) == nil, "lo que no se vende")
  RebirthTrackDB.vendors = nil
  print("vendedores OK")
end

-- Oficiales fuera de los rangos del consejo (0 y 1 por defecto): el juego les da permisos de
-- oficial (chat de oficiales con corona) y el addon no los dejaba revisar. Y el checkbox de un
-- componente que no se tildaba.
do
  local R = ns._requests
  local realName, realRv = GetUnitName, R.store().reviewers
  R.store().reviewers = nil
  GetUnitName = function() return "Healz" end -- rango 3 en la lista
  assert(not R.isReviewer("Healz"), "rango 3 sin permisos: no revisa")
  IsGuildOfficer = function() return true end
  assert(R.isReviewer("Healz"), "con permisos de oficial en el juego, revisa")
  assert(R.officerRanks()[3] and R.officerRanks()[2], "su rango y los de arriba cuentan como oficiales")
  assert(not R.officerRanks()[4], "los de abajo no")
  IsGuildOfficer = nil
  CanViewOfficerNote = function() return true end
  assert(R.isReviewer("Healz"), "ver las notas de oficial también alcanza")
  CanViewOfficerNote = nil
  -- Los demás lo reconocen por la configuración de rangos (chat de oficiales), si tiene sentido.
  GetUnitName = realName
  GuildControlGetNumRanks = function() return 5 end
  GuildControlGetRankFlags = function(i) return true, true, i <= 4, i <= 4 end -- rangos 0..3 escuchan
  assert(R.isReviewer("Healz-Nightslayer"), "el rango 3 escucha el chat de oficiales: revisa")
  assert(not R.isReviewer("Otro-Dreamscythe"), "el 4 no")
  GuildControlGetRankFlags = function() return true, true, true, true end -- ignora el índice
  assert(not R.isReviewer("Healz-Nightslayer"), "si todos los rangos dan lo mismo, no se usa")
  GuildControlGetNumRanks, GuildControlGetRankFlags = nil, nil
  -- El checkbox alterna según lo guardado, aunque el widget diga otra cosa.
  local C = ns._bankCraft
  RebirthTrackBank = { v = 2, at = time(), containers = {} }
  TradeSkillFrame = TradeSkillFrame or CreateFrame("Frame"); TradeSkillFrame:Show()
  TradeSkillReagent1 = TradeSkillReagent1 or CreateFrame("Button")
  function GetTradeSkillSelectionIndex() return 3 end
  function GetTradeSkillInfo() return "Hoguera básica", "medium", 1 end
  function GetTradeSkillNumReagents() return 1 end
  function GetTradeSkillReagentInfo() return "Madera simple", "tex", 1, 0 end
  function GetTradeSkillReagentItemLink() return "|cffffffff|Hitem:4470::::::::|h[Madera simple]|h|r" end
  R.updatePickers()
  local p = R.pickers[1]
  assert(p.id == 4470, "checkbox de la madera")
  p.check.GetChecked = function() return false end -- una interfaz de reemplazo lo deja al revés
  p.check.scripts.OnClick(p.check)
  local mine = R.mineFor("Hoguera básica")
  assert(mine and mine.items[1].id == 4470 and mine.items[1].n == 1, "el clic pide igual")
  assert(#R.tabRows("mine") >= 1, "y aparece en Mis pedidos")
  p.check.GetChecked = function() return true end
  p.check.scripts.OnClick(p.check)
  assert(not R.mineFor("Hoguera básica"), "el segundo clic lo cancela")
  -- Si algo falla, se avisa en el chat.
  local said = {}
  local realSay = ns.say
  ns.say = function(m) said[#said + 1] = m end
  local realRecipe = ns.recipeReagents
  R.updatePickers()
  TradeSkillFrame:Hide()
  p.check.scripts.OnClick(p.check)
  assert(said[#said]:find("receta elegida", 1, true), "sin receta: lo dice")
  TradeSkillFrame:Show()
  local lines = ns.requestsDiag()
  assert(#lines == 3 and lines[1]:find("rango 1", 1, true) and lines[3]:find("Hoguera", 1, true), "diagnóstico: " .. table.concat(lines, " | "))
  ns.say, ns.recipeReagents = realSay, realRecipe
  RebirthTrackBank, R.store().reviewers = nil, realRv
  print("pedidos: oficiales por permisos y checkbox OK")
end

-- Forever: el reino viene vacío. El nombre propio quedaba «Nombre-» y cada línea rearmada sumaba un
-- guion: Mis pedidos 0, cada clic del checkbox creaba otro pedido y los botones no guardaban nada.
do
  local R = ns._requests
  local realName, realNorm, realRealm = GetUnitName, GetNormalizedRealmName, GetRealmName
  GetUnitName = function() return "Baldor Dwimorberg" end
  GetNormalizedRealmName = function() return nil end
  GetRealmName = function() return "" end
  assert(R.full("Baldor Dwimorberg") == "Baldor Dwimorberg" and R.full("Baldor Dwimorberg--") == "Baldor Dwimorberg", "sin reino: el nombre solo")
  -- Líneas viejas, con los guiones de más: siguen siendo mías.
  for i, who in ipairs({ "Baldor Dwimorberg-", "Baldor Dwimorberg--", "Baldor Dwimorberg---" }) do
    R.store().lines["old" .. i] = table.concat({ "rq1", "old" .. i, who, 300 + i, 300 + i, "p", who, 0, "Contraveneno", "1475:1" }, ";")
  end
  assert(#R.tabRows("mine") >= 3, "Mis pedidos los muestra")
  -- Al abrir la ventana (o tildar) se dejan uno solo.
  assert(R.dedupe() == 2, "se cierran los repetidos")
  local open = 0
  for _, r in ipairs(R.all()) do if r.recipe == "Contraveneno" and R.isOpen(r) then open = open + 1 end end
  assert(open == 1, "queda uno abierto")
  local cur = R.mineFor("Contraveneno")
  assert(cur, "el checkbox lo reconoce")
  -- Cerrarlo con el botón (lo pidió él) guarda.
  local saved = R.setStatus(cur, "c", "x")
  assert(saved and not R.mineFor("Contraveneno"), "el botón Cancelar guarda")
  -- El checkbox: un clic pide, el otro cancela; nunca duplica.
  assert(R.setItem("Contraveneno", 1475, 1), "pide")
  assert(R.setItem("Contraveneno", 1475, 1), "otro clic con el mismo material no crea otro")
  local n = 0
  for _, r in ipairs(R.all()) do if r.recipe == "Contraveneno" and R.isOpen(r) then n = n + 1 end end
  assert(n == 1, "un solo pedido abierto: " .. n)
  R.setItem("Contraveneno", 1475, nil)
  assert(not R.mineFor("Contraveneno"), "destildar lo cancela")
  -- Admin del sitio: cuenta como GM aunque en la guild sea oficial (o no figure).
  assert(not R.isGM("Baldor Dwimorberg"), "sin la marca de la web no es GM")
  RebirthTrackCouncil = { at = 1, ranks = { 0, 1 }, players = { "Baldor Dwimorberg-;knight;0;0;1", "Healz-Nightslayer;recruit;0;0;" } }
  assert(R.isGM("Baldor Dwimorberg") and R.isReviewer("Baldor Dwimorberg"), "admin de la web = GM")
  assert(not R.isGM("Healz-Nightslayer"), "los demás no")
  assert(R.setReviewers({ "Healz-Nightslayer" }), "como GM edita la lista de revisores")
  R.setReviewers({})
  RebirthTrackCouncil = nil
  GetUnitName, GetNormalizedRealmName, GetRealmName = realName, realNorm, realRealm
  print("pedidos: Forever sin reino, repetidos y admin = GM OK")
end

-- Eventos con inscripción (Events.lua): lo del sitio, anotarse, bajarse y el reenvío por la guild.
do
  local E = ns._events
  local function lastSent(pat) for i = #sentAddon, 1, -1 do local m = sentAddon[i]; if m[1] == "RTK1" and m[2]:match(pat) then return m[2] end end end
  RebirthTrackDB.eventsData = nil
  local now = time()
  -- La línea del sitio (shared/eventSignup.ts): ida y vuelta.
  local line = "ev1;54;" .. (now - 100) .. ";" .. (now + 86400) .. ";o;Onyxia;Guarida de Onyxia;3/7/30;1/0/2;Silver_Hands:t:protection:m,Don:d:combat:k"
  local e = E.parseEv(line)
  assert(e and e.id == 54 and e.slots[3] == 30 and e.counts[1] == 1 and #e.people == 2 and e.people[1].name == "Silver Hands" and e.people[2].spot == "k", "ev1")
  assert(not E.parseEv("ev1;x;1;2;o;a;b;1/1/1;0/0/0;"), "id inválido")
  -- Plans.lua: entra y se reenvía a la guild; una línea vieja después no lo pisa.
  RebirthTrackEvents = { at = now - 100, discord = "https://discord.com/channels/1/2", lines = { anniversary = { line } } }
  assert(E.loadWeb() == 1, "carga el evento del sitio")
  assert(lastSent("^A;ev1;54;"), "lo reenvía a la guild")
  assert(E.store().discord == "https://discord.com/channels/1/2", "toma el link del canal")
  assert(not E.acceptEv("ev1;54;" .. (now - 200) .. ";" .. (now + 86400) .. ";o;Viejo;X;1/1/1;0/0/0;"), "una versión vieja no pisa")
  assert(#E.events() == 1, "se ve el evento")
  -- Anotarse con el personaje conectado (pícaro): rama válida de su clase.
  assert(not E.signUp(54, "holy", false), "un pícaro no va de sanador")
  local r = E.signUp(54, "combat", false)
  assert(r and r.state == "a", "anotado")
  local sent = lastSent("^S;es1;54;")
  assert(sent == "S;es1;54;Player-6065-044C2423;Roguebash;Nightslayer;ROGUE;combat;" .. now .. ";a;0;y", tostring(sent))
  assert(E.mySignup(54).spec == "combat", "la ve como propia")
  assert(ns.eventsBadge() == 0, "ya anotado: sin aviso en el mosaico")
  -- Bajarse en el mismo segundo: gana igual (la hora sube uno).
  E.pick(54, "combat", true)
  local x = E.leave(54)
  assert(x and x.state == "x" and x.at == now + 1, "baja")
  local _, ps, pa = E.pick()
  assert(ps == nil and pa == false, "al bajarse se olvida la rama y el alternativo: al volver se pregunta todo")
  -- Asistencia (Raid-Helper): anotarse tarde, «no voy» y volver.
  local lt = E.signUp(54, "combat", false, "l")
  assert(lt and lt.intent == "l" and lt.at == now + 2, "anotado como tarde (gana a la baja del mismo segundo)")
  assert(lastSent("^S;es1;54;.*;a;0;l$"), "la intención viaja en el campo 11")
  local ab = E.absent(54)
  assert(ab and ab.state == "n", "no voy")
  assert(lastSent("^S;es1;54;.*;n;0;y$"), "la ausencia viaja por el canal")
  assert(E.myStatus(E.events()[1]).kind == "absent", "figura como ausente")
  assert(ns.eventsBadge() == 0, "ausente: no hay que avisarle que se anote")
  local back = E.signUp(54, "combat", false, "y")
  assert(back and back.state == "a" and E.myStatus(E.events()[1]).kind == "pending", "se vuelve a anotar")
  E.leave(54)
  assert(lastSent("^S;es1;54;Player%-6065%-044C2423;.*;x;0;y$"), "la baja sale por el canal")
  assert(ns.eventsBadge() == 1, "evento abierto sin anotarse")
  -- Del sitio: intenciones (campo 11) y ausentes (12); un addon viejo los ignora.
  local pe = E.parseEv("ev1;99;1;2;o;X;Y;1/1/3;0/0/1;Aa_Bb:t:protection:m,Cc:d:combat:b;yt;Dd_Ee,Ff")
  assert(pe.people[1].intent == "y" and pe.people[2].intent == "t", "intención por persona")
  assert(#pe.absent == 2 and pe.absent[1] == "Dd Ee", "ausentes")
  assert(E.parseEv("ev1;99;1;2;o;X;Y;1/1/3;0/0/1;Aa:t:protection:m").people[1].intent == "y", "sin campo 11: voy")
  -- Anotado con otro personaje de la cuenta (por Discord o la web): no le pide anotarse de nuevo.
  E.store().mine["Player-6065-0OTRO"] = "Mainz"
  local ev2 = "ev1;55;" .. (now - 10) .. ";" .. (now + 86400) .. ";o;Otro;Z;1/1/3;0/0/1;Mainz_Apellido:d:fire:m;y;"
  assert(E.acceptEv(ev2), "evento 55")
  local st
  for _, x in ipairs(E.events()) do if x.id == 55 then st = E.myStatus(x) end end
  assert(st and st.kind == "other" and st.name == "Mainz Apellido", "lo reconoce por otro personaje de la cuenta")
  E.store().mine["Player-6065-0OTRO"] = nil; E.store().defs["55"] = nil
  -- La de otro miembro, por el canal: se guarda con «@remitente;» (así el sitio sabe por dónde llegó).
  local other = "es1;54;Player-6065-0411;Healz;Nightslayer;PRIEST;holy;" .. (now - 50) .. ";a;1"
  fire("CHAT_MSG_ADDON", "RTK1", "S;" .. other, "GUILD", "Healz-Nightslayer")
  assert(E.store().signups["54:Player-6065-0411"] == "@Healz-Nightslayer;" .. other, tostring(E.store().signups["54:Player-6065-0411"]))
  fire("CHAT_MSG_ADDON", "RTK1", "S;es1;54;Player-6065-0411;Healz;Nightslayer;PRIEST;shadow;" .. (now - 60) .. ";a;0", "GUILD", "Otro-Dreamscythe")
  assert(E.parseSu(E.store().signups["54:Player-6065-0411"]).spec == "holy", "una más vieja no pisa")
  -- Alguien entra y pide: se le mandan el evento y las inscripciones abiertas.
  local before = #sentAddon
  fire("CHAT_MSG_ADDON", "RTK1", "G;0", "GUILD", "Otro-Dreamscythe")
  local gotA, gotS = false, 0
  for i = before + 1, #sentAddon do
    if sentAddon[i][2]:match("^A;ev1;54;") then gotA = true end
    if sentAddon[i][2]:match("^S;es1;54;") then gotS = gotS + 1 end
  end
  assert(gotA and gotS == 2, "responde con el evento y las 2 inscripciones")
  -- Por el canal, un evento borrado en el sitio (x) lo saca; uno más viejo no lo trae de vuelta.
  fire("CHAT_MSG_ADDON", "RTK1", "A;ev1;54;" .. now .. ";" .. (now + 86400) .. ";x;Onyxia;X;3/7/30;0/0/0;", "GUILD", "Otro-Dreamscythe")
  assert(#E.events() == 0, "borrado")
  fire("CHAT_MSG_ADDON", "RTK1", "A;" .. line, "GUILD", "Otro-Dreamscythe")
  assert(#E.events() == 0, "no vuelve")
  -- Plans.lua sin el evento (y más nuevo que él): se saca.
  E.acceptEv("ev1;77;" .. (now - 10) .. ";" .. (now + 3600) .. ";o;Molten;Núcleo de Magma;2/4/14;0/0/0;")
  assert(#E.events() == 1, "evento 77")
  RebirthTrackEvents = { at = now, lines = { anniversary = {} } }
  E.loadWeb()
  assert(#E.events() == 0, "el sitio ya no lo lista")
  -- El nombre viene de Discord: sin markdown ni emojis (el juego los dibuja como cuadrados), cortado.
  local dirty = "**¡SIGN UP ABIERTO!** 🛡️ Tank | 💚 Healer | 🗡️ DPS"
  assert(E.cleanText(dirty) == "¡SIGN UP ABIERTO! Tank Healer DPS", E.cleanText(dirty))
  assert(E.cleanText("__Onyxia__ <:tank:123> ~~jueves~~ ⚔️") == "Onyxia jueves", E.cleanText("__Onyxia__ <:tank:123> ~~jueves~~ ⚔️"))
  assert(E.cleanText("🔥 ** 🔥") == "", "solo emojis y markdown: nada")
  assert(E.cleanText("ñandú áéíóú ÁÉÍÓÚ ¿qué?") == "ñandú áéíóú ÁÉÍÓÚ ¿qué?", "los acentos quedan")
  local long = E.cleanText(("Guarida de Onyxia con ñandúes "):rep(3), 20)
  assert(long == "Guarida de Onyxia co…", long)
  assert(E.subtitle(E.parseEv("ev1;9;1;2;o;" .. dirty .. ";Guarida de Onyxia;3/7/30;0/0/0;")) == "¡SIGN UP ABIERTO! Tank Healer DPS")
  assert(E.subtitle(E.parseEv("ev1;9;1;2;o;guarida de onyxia;Guarida de Onyxia;3/7/30;0/0/0;")) == nil, "igual a la instancia: no se repite")
  -- La ventana: abre con un evento, entra al detalle y se anota con el botón.
  RebirthTrackEvents = { at = now, lines = { anniversary = { "ev1;78;" .. (now + 1) .. ";" .. (now + 7200) .. ";o;Onyxia;Guarida de Onyxia;3/7/30;0/0/0;" } } }
  rt("eventos")
  assert(#E.events() == 1, "abre y carga")
  assert(not E.win().foot:IsShown(), "en la lista no hay pie vacío")
  click("Anotarme") -- el de la fila: entra al detalle
  click("DPS Combate")
  click("Alternativo")
  click("Anotarme: DPS Combate") -- el del detalle
  local mine = E.mySignup(78)
  assert(mine and mine.spec == "combat" and mine.alt, "anotado desde la ventana como alternativo")
  local w = E.win()
  assert(not w.tip:GetText():find("https://", 1, true), "la cabecera no muestra el link entero")
  assert(w.foot:IsShown(), "en el detalle, el pie con «Volver»")
  click("Copiar link")
  assert(w.copy:GetText() == "https://discord.com/channels/1/2", "el link entero va al cuadro para copiar")
  -- La lista del detalle, como el anuncio de Discord: tanques, sanadores, DPS melee y DPS a distancia,
  -- con el número de orden de llegada.
  RebirthTrackEvents = { at = now + 5, lines = { anniversary = { "ev1;78;" .. (now + 5) .. ";" .. (now + 7200) .. ";o;Onyxia;Guarida de Onyxia;3/7/30;1/1/3;"
    .. "Tanky:t:protection:k,Healz:h:holy:m,Don:d:combat:m,Mago:d:frost:m,Bicho:d:feral:b" } } }
  E.loadWeb(); E.refresh()
  local cols = w.cols
  local function cell(c, i) local b = cols[c].rows[i]; return b.shown and b.fs:GetText() or nil end
  assert(cols[3].head:GetText():find("DPS melee", 1, true) and cell(3, 1) and cell(3, 2) and not cell(3, 3), "melee: Don y Bicho")
  assert(cell(4, 1):find("Mago", 1, true) and not cell(4, 2), "rango: Mago")
  assert(cell(3, 1):find("3|r", 1, true) and cell(3, 1):find("Don", 1, true), "orden de llegada: Don es el 3º")
  assert(cell(3, 2):find("(B)", 1, true), "Bicho en la banca")
  assert(cols[1].head:GetText():find("1/3", 1, true) and cell(1, 1):find("Tanky", 1, true), "cupo de tanques y el confirmado")
  rt("idioma en"); E.refresh(); rt("idioma es")

  -- Organizar desde el juego (ed1): solo GM/oficiales, viaja por la guild y se ve en el momento.
  local function sentO() local out = {} for _, m in ipairs(sentAddon) do if m[1] == "RTK1" and m[2]:match("^O;") then out[#out + 1] = m[2] end end return out end
  RebirthTrackEvents = { at = now + 6, lines = { anniversary = { "ev1;78;" .. (now + 6) .. ";" .. (now + 7200) .. ";o;Onyxia;Guarida de Onyxia;3/7/30;1/1/3;"
    .. "Tanky:t:protection:k,Healz:h:holy:m,Don:d:combat:m,Mago:d:frost:m,Bicho:d:feral:b;yyyly;;11,12,13,14,15" } } }
  E.loadWeb()
  local ev = E.parseEv(E.store().defs["78"])
  assert(ev.people[3].sid == 13 and ev.people[4].intent == "l", "ids de las inscripciones (campo 13)")
  assert(E.parseEv("ev1;9;1;2;o;a;b;1/1/1;0/0/0;X:d:combat:m").people[1].sid == nil, "sin campo 13 (sitio viejo): sin id")
  local was = #sentO()
  assert(not E.decide(78, 13, "b") and #sentO() == was, "sin ser oficial no se decide")
  assert(#E.menuItems(ev.people[3]) == 3, "menú de un miembro: susurrar, invitar, cancelar")
  CanViewOfficerNote = function() return true end
  assert(#E.menuItems(ev.people[3]) == 10, "menú de oficial: + confirmar, banca, restablecer, subir, bajar, rechazar, quitar")
  local d = E.decide(78, 13, "b")
  assert(d and sentO()[#sentO()]:match("^O;ed1;78;13;b;%d+;Player%-6065%-044C2423;Roguebash$"), tostring(sentO()[#sentO()]))
  local view = E.withDecisions(ev)
  assert(view[3].name == "Don" and view[3].spot == "b" and view[3].pending, "Don pasa a la banca en el momento")
  assert(E.decide(78, 15, "x") and #E.withDecisions(ev) == 4, "quitar lo saca de la lista")
  assert(E.decide(78, 14, "u") and E.withDecisions(ev)[3].name == "Mago", "subir lo cambia de lugar")
  assert(not E.acceptEd(sentO()[#sentO()]:sub(3)), "la misma decisión no entra dos veces")
  fire("CHAT_MSG_ADDON", "RTK1", "O;ed1;78;12;c;" .. (now + 7) .. ";Player-6065-0411;Healz", "GUILD", "Healz-Nightslayer")
  assert(E.withDecisions(E.parseEv(E.store().defs["78"]))[2].spot == "k", "la de otro oficial también se ve")
  assert(not E.parseEd("ed1;78;0;c;1;Player-1-2;X") and not E.parseEd("ed1;78;3;z;1;Player-1-2;X"), "inválidas")
  E.refresh()
  assert(w.invK:IsShown() and w.invK.text == "Invitar confirmados", "oficial: botones de invitar")
  -- El sitio ya lo aplicó (versión más nueva): la lista del sitio manda otra vez.
  RebirthTrackEvents = { at = now + 20, lines = { anniversary = { "ev1;78;" .. (now + 20) .. ";" .. (now + 7200) .. ";o;Onyxia;Guarida de Onyxia;3/7/30;1/1/3;"
    .. "Tanky:t:protection:k,Healz:h:holy:k,Don:d:combat:b;yyy;;11,12,13" } } }
  E.loadWeb()
  local fresh = E.withDecisions(E.parseEv(E.store().defs["78"]))
  assert(#fresh == 3 and not fresh[1].pending and not fresh[3].pending, "sin decisiones pendientes")
  -- Invitar: los confirmados que no están en el grupo (sin grupo, hasta 4 por ahora).
  local invited = {}
  InviteUnit = function(n) invited[#invited + 1] = n end
  local list = E.inviteList(E.parseEv(E.store().defs["78"]), true)
  assert(#list == 2 and list[1] == "Tanky", "confirmados: Tanky y Healz")
  local oldRaid, oldGroup, oldNum = IsInRaid, IsInGroup, GetNumGroupMembers
  IsInRaid, IsInGroup = function() return false end, function() return false end
  assert(E.invite({ "Tanky", "Healz", "Don", "Mago", "Bicho", "Roguebash" }) == 4 and invited[1] == "Tanky" and #invited == 4, "sin grupo: 4 primeros, sin uno mismo")
  -- Ya en banda: el resto entra apenas se actualiza el grupo.
  IsInRaid, IsInGroup, GetNumGroupMembers = function() return true end, function() return true end, function() return 5 end
  E.pumpInvites() -- (lo que hace GROUP_ROSTER_UPDATE)
  assert(#invited == 5 and invited[5] == "Bicho", "el que esperaba se invita con la banda armada")
  IsInRaid, IsInGroup, GetNumGroupMembers = oldRaid, oldGroup, oldNum
  InviteUnit, CanViewOfficerNote = nil, nil
  RebirthTrackEvents = nil
  print("eventos: sitio, anotarse, bajarse, reenvío, ventana y organizar desde el juego OK")
end


-- Tiradas (Rolls.lua): /roll con el ítem anunciado, Necesidad/Codicia desde Collect y el botón de tirar.
do
  local R = ns._rolls
  RebirthTrackDB.rollsLog = nil
  local link = "|cffa335ee|Hitem:19019::::::::60:::::|h[Trueno Furia]|h|r"
  fire("CHAT_MSG_RAID", "miren lo que tengo " .. link, "Alguien")
  assert(#R.log() == 0, "un link cualquiera en la banda no es una tirada")
  fire("CHAT_MSG_RAID_LEADER", "[Rebirth Track] Falta responder por " .. link .. ": Ana", "Lider-Nightslayer")
  assert(#R.log() == 0, "el aviso del consejo de botín no abre Tiradas")
  fire("CHAT_MSG_RAID_WARNING", link .. " tiren", "Lider-Nightslayer")
  fire("CHAT_MSG_RAID_WARNING", link .. " tiren", "Lider-Nightslayer")
  assert(#R.log() == 1 and R.log()[1].link == link and R.log()[1].by == "Lider", "el aviso repetido es el mismo ítem")
  for _, m in ipairs({ "Ana rolls 45 (1-100)", "Beto rolls 98 (1-100)", "Beto rolls 100 (1-100)", "Cris rolls 99 (1-50)" }) do fire("CHAT_MSG_SYSTEM", m) end
  local e = R.log()[1]
  assert(#e.ch == 4 and e.ch[3].rep and not e.ch[4].rep, "la repetida queda marcada")
  local who, n = R.winners(e)
  assert(#who == 1 and who[1] == "Beto" and n == 98, "gana la primera 1-100 más alta")
  fire("CHAT_MSG_SYSTEM", "Dani rolls 98 (1-100)")
  who = R.winners(e)
  assert(#who == 2, "empate")
  -- Necesidad/Codicia: llega por ns.rollsChanged.
  local r = { link = link, item = 19019, at = time(), rollID = 7, choices = {}, order = {} }
  ns.rollsChanged("open", r)
  r.choices.Ana = { c = "n", n = 77 }; r.order[1] = "Ana"; ns.rollsChanged("choice", r)
  r.result, r.winner = "w", "Ana"; ns.rollsChanged("close", r)
  local l = R.log()[#R.log()]
  assert(l.k == "loot" and l.done and l.win == "Ana" and select(2, R.winners(l)) == 77 and not R.isOpen(l), "ganó Ana con 77")
  -- La ventana y el botón de tirar.
  local rolled
  RandomRoll = function(a, b) rolled = a .. "-" .. b end
  rt("tiradas")
  local w = R.win()
  assert(w:IsShown() and w.rows[1].shown and w.rows[1].win:GetText():find("Ana", 1, true), "lo más nuevo arriba")
  assert(w.rows[1].lines[1].shown and w.rows[1].lines[1]:GetText():find("Ana", 1, true), "las tiradas, una por renglón")
  assert(w.rows[2].lines[2].shown and not w.rows[2].lines[#e.ch + 1].shown, "un renglón por tirada, ni uno más")
  assert(w.rows[2].y == w.rows[1].y + w.rows[1].h and w.rows[2].h > w.rows[1].h, "la de abajo empieza donde termina la de arriba y crece con sus tiradas")
  assert(w.rows[2].roll.shown, "el ítem que se está tirando tiene «Tirar»")
  w.rows[2].roll.scripts.OnClick(w.rows[2].roll)
  assert(rolled == "1-100", "tira 1-100")
  rolled = nil
  click("Tirar 1-100")
  assert(rolled == "1-100", "el botón de abajo también")
  rt("idioma en"); R.refresh(); rt("idioma es")
  RandomRoll = nil
  print("tiradas: /roll, Necesidad/Codicia, ganador, empate y botón de tirar OK")
end

-- Logros: nivel máximo y profesión al tope se anuncian a la guild y se muestran como aviso de BG.
do
  local M = ns._milestones
  local banners, sounds = {}, 0
  RaidBossEmoteFrame = {}
  ChatTypeInfo = { RAID_BOSS_EMOTE = { r = 1, g = 0.5, b = 0 } }
  function RaidNotice_AddMessage(frame, text) assert(frame == RaidBossEmoteFrame); banners[#banners + 1] = text end
  function PlaySound() sounds = sounds + 1 end
  local function sentM() local out = {} for _, s in ipairs(sentAddon) do if s[1] == "RTK1" and s[2]:match("^M;") then out[#out + 1] = s[2] end end return out end
  -- Al entrar ya era 60 y tenía Minería 80: solo se anota, sin aviso.
  assert(#sentM() == 0, "lo que ya se tenía al entrar no se anuncia")
  local st = M.state()
  assert(st.seen and st.l and st.p.mining == 80, "foto inicial")
  -- Herrería 299 → 300 avisa una vez; un arma a 300 no es profesión.
  local skills = { { "Profesiones", true }, { "Herrería", false, nil, 299, 0, 0, 300 }, { "Espadas", false, nil, 299, 0, 0, 300 } }
  local oldN, oldI = GetNumSkillLines, GetSkillLineInfo
  GetNumSkillLines = function() return #skills end
  GetSkillLineInfo = function(i) return table.unpack(skills[i], 1, 7) end
  fire("SKILL_LINES_CHANGED")
assert(#sentM() == 0 and st.p.blacksmithing == 299, "299: todavía no")
  skills[2][4], skills[3][4] = 300, 300
  fire("CHAT_MSG_SKILL", "Tu habilidad en Herrería ha aumentado a 300.")
  assert(#sentM() == 1 and sentM()[1] == "M;p;300;Roguebash;blacksmithing", tostring(sentM()[1]))
  assert(banners[1]:find("Roguebash llegó a 300 en Herrería", 1, true) and banners[1]:find("Trade_BlackSmithing", 1, true), banners[1])
  assert(sounds == 1, "con sonido")
  fire("SKILL_LINES_CHANGED")
  assert(#sentM() == 1, "no se repite")
  GetNumSkillLines, GetSkillLineInfo = oldN, oldI
  -- Nivel máximo: solo al subir (no si ya lo era).
  fire("PLAYER_LEVEL_UP", 60)
  assert(#sentM() == 1, "ya era 60: no se repite")
  st.l = nil
  fire("PLAYER_LEVEL_UP", 59)
  assert(#sentM() == 1 and not st.l, "59 no es el máximo")
  fire("PLAYER_LEVEL_UP", 60)
  assert(sentM()[2] == "M;l;60;Roguebash", tostring(sentM()[2]))
  assert(ns.lastMilestone == "Roguebash llegó a nivel 60", ns.lastMilestone)
  -- WoW Forever: profesiones por GetProfessions (línea de habilidad) y nombre «Nombre Apellido».
  local oldName = GetUnitName
  GetUnitName = function() return "Baldor Dwimorberg" end
  GetNumSkillLines, GetSkillLineInfo = nil, nil
  local profs = { [1] = { "Sastrería", nil, 295, 300, 0, 0, 197 } }
  GetProfessions = function() return 1 end
  GetProfessionInfo = function(i) return table.unpack(profs[i], 1, 7) end
  fire("SKILL_LINES_CHANGED")
  profs[1][3] = 300
  fire("SKILL_LINES_CHANGED")
  assert(sentM()[3] == "M;p;300;Baldor Dwimorberg;tailoring", tostring(sentM()[3]))
  GetProfessions, GetProfessionInfo, GetNumSkillLines, GetSkillLineInfo, GetUnitName = nil, nil, oldN, oldI, oldName
  -- Llega de otro por el canal: aviso, sonido y chat; repetido o roto, nada.
  local n = #banners
  fire("CHAT_MSG_ADDON", "RTK1", "M;l;60;Lunaria Albarrán", "GUILD", "Lunaria Albarrán")
  assert(#banners == n + 1 and banners[#banners]:find("Lunaria Albarrán llegó a nivel 60", 1, true), banners[#banners])
  fire("CHAT_MSG_ADDON", "RTK1", "M;l;60;Lunaria Albarrán", "GUILD", "Lunaria Albarrán")
  assert(#banners == n + 1, "el mismo aviso dos veces: uno solo")
  for _, bad in ipairs({ "M;p;300;Lunaria;espadas", "M;l;abc;Lunaria", "M;x;60;Lunaria", "M;l;60;", "M;l;999;Lunaria" }) do
    fire("CHAT_MSG_ADDON", "RTK1", bad, "GUILD", "Lunaria")
  end
  assert(#banners == n + 1, "mensajes inválidos no avisan")
  rt("idioma en")
  fire("CHAT_MSG_ADDON", "RTK1", "M;p;300;Lunaria Albarrán;firstaid", "GUILD", "Lunaria Albarrán")
  assert(banners[#banners]:find("Lunaria Albarrán reached 300 in First Aid", 1, true), banners[#banners])
  rt("idioma es")
  -- Prueba de alerta: solo el GM (rango 0) y Baldor Dwimorberg; los que reciben también lo comprueban.
  local before = #sentM()
  n = #banners
  rt("alerta")
  assert(#banners == n and #sentM() == before, "Roguebash es oficial (rango 1): no puede")
  GetUnitName = function() return "Baldor Dwimorberg" end
  rt("alerta")
  assert(banners[#banners]:find("[Prueba] Baldor Dwimorberg llegó a nivel 60", 1, true), banners[#banners])
  assert(sentM()[#sentM()] == "M;t;l;60;Baldor Dwimorberg", sentM()[#sentM()])
  rt("alerta profesion")
  assert(sentM()[#sentM()] == "M;t;p;300;Baldor Dwimorberg;blacksmithing", sentM()[#sentM()])
  assert(banners[#banners]:find("[Prueba] Baldor Dwimorberg llegó a 300 en Herrería", 1, true), banners[#banners])
  -- Eco: el juego le devuelve a Baldor sus propios mensajes (el remitente «Baldor Dwimorberg» no es
  -- UnitName, «Roguebash» acá): no se vuelve a mostrar.
  local mine = #banners
  fire("CHAT_MSG_ADDON", "RTK1", "M;t;l;60;Baldor Dwimorberg", "GUILD", "Baldor Dwimorberg")
  fire("CHAT_MSG_ADDON", "RTK1", "M;t;p;300;Baldor Dwimorberg;blacksmithing", "GUILD", "Baldor Dwimorberg")
  assert(#banners == mine, "el eco propio no se muestra dos veces")
  GetUnitName = oldName
  n = #banners
  fire("CHAT_MSG_ADDON", "RTK1", "M;t;l;60;Baldor Dwimorberg", "GUILD", "Baldor Dwimorberg")
  fire("CHAT_MSG_ADDON", "RTK1", "M;t;l;60;Baldor Dwimorberg", "GUILD", "Baldor-Dwimorberg")
  assert(#banners == n + 2, "las pruebas se ven siempre (sin dedupe)")
  fire("CHAT_MSG_ADDON", "RTK1", "M;t;l;60;Baldor Dwimorberg", "GUILD", "Otro-Dreamscythe")
  fire("CHAT_MSG_ADDON", "RTK1", "M;t;l;60;Otro", "GUILD", "Otro-Dreamscythe")
  assert(#banners == n + 2, "ni suplantando a Baldor ni sin permiso")
  local roster = _G.__roster
  -- Nombre completo: si GetUnitName da solo «Baldor», el apellido sale de la lista de la guild (GUID).
  local oldRoster1 = roster[1][1]
  roster[1][1] = "Baldor Dwimorberg"
  GetUnitName = function() return "Baldor" end
  rt("alerta")
  assert(sentM()[#sentM()] == "M;t;l;60;Baldor Dwimorberg", sentM()[#sentM()])
  assert(banners[#banners]:find("[Prueba] Baldor Dwimorberg llegó a nivel 60", 1, true), banners[#banners])
  local echo = #banners
  fire("CHAT_MSG_ADDON", "RTK1", "M;t;l;60;Baldor Dwimorberg", "GUILD", "Baldor-Dwimorberg")
  assert(#banners == echo, "tampoco el eco con el nombre sacado de la lista")
  roster[1][1], GetUnitName = oldRoster1, oldName
  roster[2][3] = 0 -- Healz pasa a GM
  fire("CHAT_MSG_ADDON", "RTK1", "M;t;p;300;Healz;fishing", "GUILD", "Healz-Nightslayer")
  assert(banners[#banners]:find("[Prueba] Healz llegó a 300 en Pesca", 1, true), banners[#banners])
  roster[2][3] = 3
  RaidBossEmoteFrame, RaidNotice_AddMessage, PlaySound, ChatTypeInfo = nil, nil, nil, nil
  print("logros: nivel máximo, profesión al tope y prueba de alerta OK")
end

-- ── Datos compartidos (Shared.lua) ─────────────────────────────────────────────────────────────
do
  local S = ns.shared
  CanViewOfficerNote = function() return true end -- Roguebash es oficial
  -- Codificación: ida y vuelta con los caracteres reservados.
  local raw = "a;b|c\"d\\e\nf\tg%h"
  assert(S.dec(S.enc(raw)) == raw, "enc/dec ida y vuelta")
  assert(not S.enc(raw):find("[;|\"\n\t]"), "sin reservados: " .. S.enc(raw))
  -- put guarda, manda por la guild (X;) y se lee con get/list.
  sentAddon = {}
  local r = S.put("bn", "Guarida de Onyxia|Onyxia", "FASE 1\nTanque: Roguebash\nDPS a los costados")
  assert(r and r.at == 1792530000, "guarda la nota")
  local sent
  for _, m in ipairs(sentAddon) do if m[2]:match("^Z;bn;") then sent = m[2] end end
  assert(sent, "la manda por el canal")
  assert(S.get("bn", "Guarida de Onyxia|Onyxia").data:find("Tanque: Roguebash", 1, true))
  -- Otra más nueva de un oficial por el canal la reemplaza; una más vieja no; la de alguien sin rango no.
  local function line(kind, key, at, name, data) return table.concat({ kind, S.enc(key), at, "Player-6065-044C2423", S.enc(name), S.enc(data) }, ";") end
  fire("CHAT_MSG_ADDON", "RTK1", "Z;" .. line("bn", "Guarida de Onyxia|Onyxia", 1792530100, "Roguebash", "nueva"), "GUILD", "Roguebash-Nightslayer")
  -- (el propio mensaje se ignora: lo mandamos como si fuera otro oficial con el mismo nombre de pila no sirve)
  ns.onComm.Z(line("bn", "Guarida de Onyxia|Onyxia", 1792530100, "Roguebash", "nueva"), "Roguebash-Nightslayer")
  assert(S.get("bn", "Guarida de Onyxia|Onyxia").data == "nueva", "gana la más nueva")
  ns.onComm.Z(line("bn", "Guarida de Onyxia|Onyxia", 1792530050, "Roguebash", "vieja"), "Roguebash-Nightslayer")
  assert(S.get("bn", "Guarida de Onyxia|Onyxia").data == "nueva", "la vieja no pisa")
  ns.onComm.Z(line("bn", "Guarida de Onyxia|Onyxia", 1792530200, "Otro", "intruso"), "Otro-Dreamscythe")
  assert(S.get("bn", "Guarida de Onyxia|Onyxia").data == "nueva", "un recluta no escribe notas")
  -- Una reserva (rs) la puede mandar cualquiera; la revisión (rv) solo el propio.
  ns.onComm.Z(line("rs", "77|Player-6066-0099", 1792530010, "Otro", "18423,17067"), "Otro-Dreamscythe")
  assert(S.get("rs", "77|Player-6066-0099"), "la reserva de un recluta entra")
  ns.onComm.Z(line("rv", "20261206|Healz", 1792530010, "Healz", "1"), "Otro-Dreamscythe")
  assert(not S.get("rv", "20261206|Healz"), "la revisión de otro no entra")
  -- Larga: va en trozos (Y;) y se arma al llegar todos.
  local long = string.rep("Línea de la nota con bastante texto. ", 30)
  sentAddon = {}
  S.put("bn", "Guarida de Onyxia|", long)
  local chunks = {}
  for _, m in ipairs(sentAddon) do if m[2]:match("^U;") then chunks[#chunks + 1] = m[2] end end
  assert(#chunks >= 2, "la larga va en trozos")
  for _, c in ipairs(chunks) do assert(#c <= 255, "cada trozo entra en un mensaje") end
  RebirthTrackDB.shared["bn:" .. S.enc("Guarida de Onyxia|")] = nil
  for i = #chunks, 1, -1 do ns.onComm.U(chunks[i]:sub(3), "Roguebash-Nightslayer") end
  assert(S.get("bn", "Guarida de Onyxia|").data == long, "se arma en cualquier orden")
  -- Al entrar alguien con J;0 se le mandan las más nuevas.
  sentAddon = {}
  ns.onComm.N("0", "Nuevo-Nightslayer")
  local n = 0
  for _, m in ipairs(sentAddon) do if m[2]:match("^[ZU];") then n = n + 1 end end
  assert(n >= 3, "responde con lo que tiene: " .. n)
  -- Lo de la web (Plans.lua) entra sin chequear permisos, gana si es más nuevo y se reenvía.
  RebirthTrackShared = { at = 1792530300, lines = { anniversary = { "sx1;pr;3;1792530300;;" .. S.enc("Web") .. ";" .. S.enc("2\t21\t75"), "sx1;pr;inactive;1792530300;;Web;45", "basura" } } }
  sentAddon = {}
  assert(S.loadWeb() == 2, "toma las 2 válidas")
  assert(S.get("pr", "inactive").data == "45")
  print("datos compartidos OK")
end

-- ── Banda (Raid.lua) ─────────────────────────────────────────────────────────────────────────
do
  local R = ns._raid
  -- Mi parte de la nota: las líneas que me nombran.
  local mine = R.myLines("FASE 1\nTanque: Roguebash · respaldo Healz\nDPS a los costados\nroguebash interrumpe")
  assert(#mine == 2 and mine[1]:find("Tanque"), "mis líneas")
  assert(R.highlight("Tanque: Roguebash"):find("ChatFrameExpandArrow", 1, true), "resalta lo mío")
  -- Revisión: lo que se ve por los buffs y el ida y vuelta del mensaje.
  UnitBuff = function(_, i) return ({ "Well Fed", "Flask of the Titans", "Elixir of the Mongoose", "Power Word: Fortitude", "Blessing of Kings", "Mark of the Wild" })[i] end
  local b = R.buffCheck("player")
  assert(b.food and b.flask and b.elix == 1 and b.buffs == 3, "comida, frasco, elixir y 3 buffs")
  local d = R.decode(R.encode({ food = true, flask = false, elix = 2, buffs = 5, ench = 1, dur = 38, ready = "y" }))
  assert(d.food and not d.flask and d.elix == 2 and d.buffs == 5 and d.ench == 1 and d.dur == 38 and d.ready == "y" and d.addon, "R; ida y vuelta")
  local miss = R.missingOf(d)
  assert(#miss == 3, "le falta frasco, encantamiento y reparar: " .. table.concat(miss, ","))
  UnitBuff = nil
  -- Disposición según el evento: tanques y sanadores repartidos, la banca al 8.
  local e = { people = {
    { name = "Tanque Uno", role = "TANK", spot = "k" }, { name = "Tanque Dos", role = "TANK", spot = "k" },
    { name = "Sana Uno", role = "HEALING", spot = "k" }, { name = "Sana Dos", role = "HEALING", spot = "k" },
    { name = "Dps Uno", role = "DPS", spot = "m" }, { name = "Dps Dos", role = "DPS", spot = "m" }, { name = "Dps Tres", role = "DPS", spot = "k" },
    { name = "Dps Cuatro", role = "DPS", spot = "k" }, { name = "Dps Cinco", role = "DPS", spot = "k" }, { name = "Banca Uno", role = "DPS", spot = "b" },
  } }
  local members = {}
  for _, p in ipairs(e.people) do members[#members + 1] = { name = p.name, subgroup = 1 } end
  local want = R.layoutFromEvent(e, members)
  assert(want["Tanque Uno"] ~= want["Tanque Dos"], "tanques en grupos distintos")
  assert(want["Sana Uno"] ~= want["Sana Dos"], "sanadores repartidos")
  assert(want["Banca Uno"] == 8, "la banca al grupo 8")
  -- Guardar y restaurar: ida y vuelta.
  local data = R.layoutData({ { name = "A B", subgroup = 1 }, { name = "C D", subgroup = 2 }, { name = "E F", subgroup = 8 } })
  local back = R.layoutFromData(data)
  assert(back["A B"] == 1 and back["C D"] == 2 and back["E F"] == 8, "disposición ida y vuelta")
  -- Enfriamientos: los que se siguen (por defecto y los que elige un oficial) y el uso por el registro de combate.
  assert(R.tracked().rebirth and not R.tracked().evocation, "por defecto")
  R.setTracked("evocation", true)
  assert(R.tracked().evocation and R.tracked().rebirth, "un oficial suma uno")
  R.onCast("Druida-Nightslayer", 20484, "Rebirth")
  IsInRaid = function() return true end
  GetNumGroupMembers = function() return 2 end
  GetRaidRosterInfo = function(i) return ({ { "Druida", 0, 1, 60, "Druida", "DRUID", "", true }, { "Mago", 0, 2, 60, "Mago", "MAGE", "", true } })[i][1], 0, i, 60, "x", ({ "DRUID", "MAGE" })[i], "", true end
  local rows = R.cdRows()
  local reb
  for _, r in ipairs(rows) do if r.spell.key == "rebirth" then reb = r end end
  assert(reb and #reb.who == 1 and reb.who[1].left == 1800, "renacer en uso 30 min")
  -- La ventana abre en todas las pestañas sin errores (dentro de una banda).
  R.open("note"); R.refresh()
  for _, t in ipairs({ "check", "cds", "groups", "att", "note" }) do R.open(t) end
  -- Nota rediseñada (0.19.11): la instancia en la cabecera, sin nota se explica qué hacer y el pie
  -- tiene una sola acción principal, que sin nota no se puede usar (y dice por qué).
  do
    local w = R.win()
    R.rememberBoss("Zahúrda Rajacieno", "Glotón")
    local saveGII = GetInstanceInfo
    GetInstanceInfo = function() return "Zahúrda Rajacieno", "raid" end
    R.open("note"); R.refresh()
    w.instBtn.scripts.OnClick(w.instBtn) -- abre el menú de instancias
    assert(w.instMenu:IsShown(), "menú de instancias")
    for _, b in ipairs(w.instItems) do if b:IsShown() and b.text == "Zahúrda Rajacieno" then b.scripts.OnClick(b) end end
    assert(not w.instMenu:IsShown(), "elegir cierra el menú")
    assert(w.instBtn:IsShown() and w.instBtn.text:find("Zahúrda Rajacieno", 1, true), "instancia en la cabecera: " .. tostring(w.instBtn.text))
    assert(w.empty:IsShown() and not w.noteScroll:IsShown(), "sin nota: el panel explica")
    local show
    for _, b in ipairs(w.ftKids) do if b.text == "Mostrar a la banda" then show = b end end
    assert(show and show.tip and show.tip:find("tiene que haber nota", 1, true), "dice por qué no se puede mostrar")
    local glo
    for _, b in ipairs(w.bossBtns) do if b:IsShown() and b.text:find("Glotón", 1, true) then glo = b end end
    assert(glo, "el jefe en la lista")
    R.open("check")
    assert(not w.instBtn:IsShown(), "el selector de instancia es solo de las notas")
    GetInstanceInfo = saveGII
  end
  -- El cartel aparece al empezar el jefe si hay líneas mías.
  GetInstanceInfo = function() return "Guarida de Onyxia", "raid" end
  ns.shared.put("bn", "Guarida de Onyxia|Onyxia", "Tanque: Roguebash\nResto: lejos")
  fire("ENCOUNTER_START", 1084, "Onyxia")
  assert(R.overlay() and R.overlay():IsShown(), "muestra el cartel")
  assert(R.overlay().text:GetText():find("Roguebash", 1, true) and not R.overlay().text:GetText():find("lejos", 1, true), "solo mi parte")
  -- Pedido de revisión por la banda: responde con R;
  sentAddon = {}
  fire("CHAT_MSG_ADDON", "RTK1", "C;", "RAID", "Druida")
  local got
  for _, m in ipairs(sentAddon) do if m[2]:match("^R;") and m[3] == "RAID" then got = true end end
  assert(got, "responde la revisión")
  fire("CHAT_MSG_ADDON", "RTK1", "R;1,1,2,6,0,95,y", "RAID", "Druida")
  assert(R.checks()["Druida"] and R.checks()["Druida"].dur == 95, "anota la revisión de otro")
  -- En combate, Forever no deja leer los beneficios: pedirlos da error. No se corta la revisión ni se acusa a nadie.
  do
    local saveUA, saveSecret = C_UnitAuras, issecretvalue
    local hidden = function(why)
      sentAddon = {}
      fire("READY_CHECK", "Druida")
      local n, rr
      for _, m in ipairs(sentAddon) do if m[2]:match("^N;") then n = m[2] elseif m[2]:match("^R;") then rr = true end end
      assert(n and not rr, why .. ": avisa que no los pudo leer")
      local mine = R.selfCheck()
      assert(mine.unknown and mine.dur and mine.ench, why .. ": lo del equipo se revisa igual")
      for _, x in ipairs(R.missingOf(mine)) do assert(not x:lower():find("comida"), why .. ": no dice que falta comida") end
      R.open("check"); R.refresh()
    end
    C_UnitAuras = { GetBuffDataByIndex = function() error("Auras cannot be accessed when secret while tainted") end }
    hidden("error")
    C_UnitAuras = { GetBuffDataByIndex = function() return { name = "x" } end }
    issecretvalue = function(v) return v == "x" end
    hidden("secreto")
    C_UnitAuras, issecretvalue = saveUA, saveSecret
    fire("CHAT_MSG_ADDON", "RTK1", "N;0,0,0,0,0,40,y", "RAID", "Druida")
    local d = R.checks()["Druida"]
    assert(d.unknown and d.dur == 40 and #R.missingOf(d) == 1, "del otro solo se sabe la durabilidad")
    R.open("check"); R.refresh()
  end
  IsInRaid = function() return false end
  GetNumGroupMembers = function() return 0 end
  GetInstanceInfo = function() return "Sima Ígnea", "party", 1, "Normal", 5, 0, false, 389 end
  print("banda OK")
end

-- ── Guild (Guild.lua) ────────────────────────────────────────────────────────────────────────
do
  local Gd = ns._guild
  -- Alts: por la nota «Alt de X» y por el sitio.
  local web = { }
  assert(Gd.mainOf({ full = "Healz-Nightslayer", note = "Alt de Roguebash" }, web) == "Roguebash", "alt por la nota")
  RebirthTrackGuildWeb = { members = { anniversary = { "gw1;Otro-Dreamscythe;Roguebash-Nightslayer;3;4;@otro;Sastrería 300" } } }
  local w = Gd.webMembers()
  assert(w["otro-dreamscythe"].main == "Roguebash-Nightslayer" and w["otro-dreamscythe"].raids == 4, "lo del sitio")
  -- Registro: diferencias entre fotos.
  local prev = {}
  local list = Gd.members()
  for _, m in ipairs(list) do prev[m.full] = table.concat({ m.rank, m.level, #m.note, (m.note:gsub("[^%w]", "")):sub(1, 30), #m.officerNote }, ";") end
  prev["Viejo-Nightslayer"] = "4;60;0;;0"
  prev["Otro-Dreamscythe"] = nil
  prev["Healz-Nightslayer"] = "4;50;16;AltdeRoguebash;15"
  Gd.diff(prev, list, { [3] = "Miembro", [4] = "Recluta" })
  local kinds = {}
  for _, e in ipairs(Gd.logOf()) do kinds[e.kind .. ":" .. e.name] = e end
  assert(kinds["j:Otro-Dreamscythe"], "entró Otro")
  assert(kinds["l:Viejo-Nightslayer"], "se fue Viejo")
  assert(kinds["p:Healz-Nightslayer"] and kinds["p:Healz-Nightslayer"].detail == "Recluta → Miembro", "ascenso de Healz")
  -- Avisos del juego: quién lo hizo.
  ERR_GUILD_PROMOTE_SSS = "%s has promoted %s to %s."
  ERR_GUILD_REMOVE_SS = "%s has been kicked out of the guild by %s."
  local m = Gd.match("Roguebash has promoted Otro to Miembro.", ERR_GUILD_PROMOTE_SSS)
  assert(m and m[1] == "Roguebash" and m[2] == "Otro" and m[3] == "Miembro", "patrón del aviso")
  local pos = Gd.match("Otro fue ascendido por Roguebash", "%2$s fue ascendido por %1$s")
  assert(pos and pos[1] == "Roguebash" and pos[2] == "Otro", "patrón con posiciones")
  fire("CHAT_MSG_SYSTEM", "Viejo has been kicked out of the guild by Roguebash.")
  local k
  for _, e in ipairs(Gd.logOf("Viejo")) do if e.kind == "k" then k = e end end
  assert(k and k.by == "Roguebash", "expulsado por Roguebash")
  -- Reglas (de la web: pr 3 → 2, 21 días y 75 %) y sugerencias.
  ns.shared.accept("sx1;pr;4;1792530400;;Web;" .. ns.shared.enc("3\t0\t50"), nil, true)
  local rs = Gd.rules()
  assert(#rs >= 1, "lee las reglas")
  local sug = Gd.suggestions(Gd.members(), Gd.webMembers())
  assert(type(sug) == "table", "sugerencias")
  -- Inactivos: con 45 días de la web, nadie (los del stub se conectaron hace 2 días).
  assert(#Gd.inactives(Gd.members(), Gd.webMembers()) == 0, "nadie inactivo")
  Gd.open("members"); Gd.select("Healz-Nightslayer"); Gd.refresh()
  for _, t in ipairs({ "log", "inactive", "promo", "members" }) do Gd.open(t) end
  -- Títulos de columna y la casilla «Incluir desconectados».
  assert(Gd.win().offChk.text == "Incluir desconectados", "casilla de desconectados")
  -- Juntar alts a mano (4º campo del gm): Otro pasa a ser alt de Roguebash; separar lo vuelve principal.
  Gd.pick("Otro-Dreamscythe", true); Gd.pick("Roguebash-Nightslayer", true)
  Gd.mergeInto("Roguebash-Nightslayer")
  local byName = {}
  for _, m in ipairs(Gd.members()) do byName[m.full] = m end
  assert(Gd.mainOf(byName["Otro-Dreamscythe"], {}) == "Roguebash-Nightslayer", "Otro es alt de Roguebash")
  assert(Gd.manualMain("Roguebash-Nightslayer") == "!", "el principal queda marcado")
  Gd.pick("Healz-Nightslayer", true); Gd.splitPicked()
  assert(Gd.mainOf(byName["Healz-Nightslayer"], {}) == nil, "separar gana a la nota «Alt de»")
  -- Guardar la nota de la ficha no pierde el principal.
  assert(Gd.manualMain("Otro-Dreamscythe") == "Roguebash-Nightslayer")
  Gd.setOffline(true); Gd.open("members")
  print("guild OK")
end

-- ── Botín (Loot.lua) ─────────────────────────────────────────────────────────────────────────
do
  local L = ns._loot
  ns._events.events = function() return { { id = 77, starts = 1792530000 + 3600, instance = "Guarida de Onyxia", name = "Ony", people = {} } } end
  assert(L.reserve("|cffa335ee|Hitem:18423::::|h[Cabeza de Onyxia]|h|r", 77), "reserva por link")
  assert(L.reserve(17067, 77), "reserva por id")
  assert(not L.reserve(19019, 77), "más de 2 no")
  local mine = L.myReserves(77)
  assert(#mine == 2 and mine[1] == 18423, "mis 2 reservas")
  local res = L.reservesOf(77)
  assert(res[18423] and #res[18423] == 2, "la reservó también Otro (por el canal)")
  local tag = ns.loot.reservedTag(18423)
  assert(tag == "reservado ×2", tostring(tag))
  L.unreserve(17067, 77)
  assert(#L.myReserves(77) == 1, "sacar una")
  -- Historial del sitio + tooltip.
  RebirthTrackLootHistory = { anniversary = {
    "lh1;Healz-Nightslayer;18423;BiS;4/5;consejo;1792520000;1",
    "lh1;Otro-Dreamscythe;18423;BiS;2/5;consejo;1792520000;0",
  } }
  local h = L.history()
  assert(#h >= 2, "lee el historial")
  local tl = table.concat(L.tooltipLines(18423), "\n")
  assert(tl:find("Reservado por", 1, true) and tl:find("Ya lo tienen", 1, true) and tl:find("Lo pidieron", 1, true), tl)
  L.openReserves(77); L.openHistory("Healz-Nightslayer")
  -- Cada ítem del historial va con su ícono, el nombre y debajo fecha y cómo fue (como BiS).
  do
    local hw0 = L.hwin()
    local r1 = hw0.drow[1]
    assert(r1 and r1.icon and r1.icon.id == 18423, "la fila lleva el ícono del ítem")
    assert(r1.info:GetText():find("BiS", 1, true) and r1.info:GetText():find("consejo", 1, true), r1.info:GetText())
    L.openHistory("Otro-Dreamscythe")
    assert(hw0.drow[1].tag:IsShown() and hw0.drow[1].tag.fs:GetText() == "no le tocó", "lo que no le tocó va marcado")
    L.openHistory("Healz-Nightslayer")
  end
  -- Filtro por rareza del historial: de entrada épicos o más; lo que el juego no conoce se muestra.
  local gq = C_Item.GetItemQualityByID
  C_Item.GetItemQualityByID = function(id) return ({ [1] = 2, [2] = 4, [3] = 5 })[id] end
  RebirthTrackDB.lootHistQ = nil
  assert(not L.qualityShown(1) and L.qualityShown(2) and L.qualityShown(3) and L.qualityShown(99), "épicos o más por defecto")
  local hw = L.hwin()
  hw.qbtn[2].scripts.OnClick(hw.qbtn[2])
  assert(L.qualityShown(1) and RebirthTrackDB.lootHistQ[2], "prender Poco común lo muestra y queda guardado")
  hw.qbtn[4].scripts.OnClick(hw.qbtn[4])
  assert(not L.qualityShown(2), "apagar Épico lo oculta")
  RebirthTrackDB.lootHistQ = nil; C_Item.GetItemQualityByID = gq
  print("botín OK")
end

-- La fuente del juego no trae «→»: en pantalla va como textura.
do
  local s = ns.ui.arrows("Recluta → Miembro")
  assert(not s:find("→", 1, true) and s:find("|T", 1, true), s)
  print("flechas OK")
end

-- Forever y Retail 12.0: registrar el registro de combate da ADDON_ACTION_FORBIDDEN. Banda no lo pide.
do
  local saveCF, saveId, events = CreateFrame, WOW_PROJECT_ID, {}
  CreateFrame = function(...)
    local fr = saveCF(...)
    local reg = fr.RegisterEvent
    fr.RegisterEvent = function(self, e, ...) events[e] = true; return reg(self, e, ...) end
    return fr
  end
  WOW_PROJECT_ID = 18
  assert(loadfile("RebirthTrack/Raid.lua"))("RebirthTrack", ns)
  assert(not events.COMBAT_LOG_EVENT_UNFILTERED, "en Forever no se pide el registro de combate")
  assert(events.UNIT_SPELLCAST_SUCCEEDED, "los enfriamientos salen de los lanzamientos")
  CreateFrame, WOW_PROJECT_ID = saveCF, saveId
  print("banda sin registro de combate OK")
end

-- Esc: las ventanas lo toman ellas (UISpecialFrames contamina el menú del juego en Forever/Retail).
do
  UISpecialFrames = {}
  local w = ns.ui.window("RebirthTrackPruebaEsc", 200, 100, "Prueba")
  assert(#UISpecialFrames == 0, "no se toca UISpecialFrames")
  w:Show()
  w.scripts.OnKeyDown(w, "A")
  assert(w:IsShown(), "otras teclas pasan")
  w.scripts.OnKeyDown(w, "ESCAPE")
  assert(not w:IsShown(), "Esc la cierra")
  -- Mensajes del sistema «secretos»: la Guild no los lee (antes: attempt to index a secret string).
  local secret = setmetatable({}, { __index = function() error("secret string") end })
  issecretvalue = function(v) return v == secret end
  ns._guild.onSystem(secret)
  issecretvalue = nil
  print("Esc y valores secretos OK")
end

-- Tiradas: en el orden en que se hicieron (no de mayor a menor), con hora, y la última resaltada.
do
  RebirthTrackDB.rollsLog = nil
  local R = ns._rolls
  local method = GetLootMethod; GetLootMethod = function() return "group" end -- sin botín maestro: las sueltas cuentan
  R.onRoll("Ana rolls 91 (1-100)"); R.onRoll("Beto rolls 12 (1-100)"); R.onRoll("Ceci rolls 50 (1-100)")
  R.open()
  local t = R.log()[#R.log()]
  assert(t.ch[1].at and t.ch[3].at, "cada tirada con su hora")
  local lines = R.summary(t)
  assert(#lines == 3, "una tirada por renglón")
  local s = table.concat(lines, "\n")
  local a, b, c = s:find("Ana", 1, true), s:find("Beto", 1, true), s:find("Ceci", 1, true)
  assert(a and b and c and a < b and b < c, "orden cronológico: " .. s)
  assert(s:find("ChatFrameExpandArrow", 1, true) > b, "la última (Ceci) va resaltada")
  assert(s:find(date("%H:%M", t.ch[1].at), 1, true), "con la hora")
  GetLootMethod = method
  R.onRoll("Dani rolls 77 (1-100)")
  local d = R.log()[#R.log()].ch
  assert(d[#d].nc == "none", "con botín maestro, una suelta no cuenta")
  print("tiradas en orden OK")
end

-- Forever: aunque GetMaxPlayerLevel() diga 90 (motor de Retail), el máximo es 60 y avisa al llegar.
do
  local saveId, saveMax = WOW_PROJECT_ID, GetMaxPlayerLevel
  WOW_PROJECT_ID = 18
  GetMaxPlayerLevel = function() return 90 end
  assert(loadfile("RebirthTrack/Milestones.lua"))("RebirthTrack", ns)
  local M = ns._milestones
  assert(M.profTop() == 300, "Forever: tope 300")
  local st = M.state(); st.l = nil; st.seen = true
  ns.lastMilestone = nil
  M.checkLevel(60)
  assert(ns.lastMilestone and ns.lastMilestone:find("60", 1, true), "avisa el 60 en Forever: " .. tostring(ns.lastMilestone))
  -- Profesión: de 299 a 300 avisa.
  st.p.leatherworking = 299
  local saveRead = GetNumSkillLines
  GetNumSkillLines, GetSkillLineInfo = function() return 1 end, function() return "Peletería", false, nil, 300 end
  ns.lastMilestone = nil
  M.checkProfessions()
  assert(ns.lastMilestone and ns.lastMilestone:find("300", 1, true) and ns.lastMilestone:find("Peletería", 1, true), tostring(ns.lastMilestone))
  GetNumSkillLines = saveRead
  WOW_PROJECT_ID, GetMaxPlayerLevel = saveId, saveMax
  print("logros en Forever OK")
end

-- Cola del canal (0.19.9): lo que cambia en vivo (un cooldown recién usado) sale antes que las
-- respuestas a quien entra, y una respuesta que otro ya mandó no se repite.
do
  local timers, saveAfter = {}, C_Timer.After
  C_Timer.After = function(_, fn) timers[#timers + 1] = fn end
  local function run() local n = 0; while #timers > 0 and n < 5000 do n = n + 1; table.remove(timers, 1)() end end
  local c = D[ME]
  c["cd1:Sastrería"] = nil
  sentAddon = {}
  fire("CHAT_MSG_ADDON", "RTK1", "E;0", "GUILD", "Nuevo-Nightslayer")
  table.remove(timers, 1)() -- la espera al azar de onHello: encola las respuestas en la cola de atrás
  ns._collect.put(ME, "cd1", "Sastrería;s18560=" .. (time() + 3600), true) -- y justo usa el Paño lunar
  run()
  local firstCd, firstReply
  for i, s in ipairs(sentAddon) do
    if s[2]:find(";cd1;", 1, true) and s[2]:find("Sastrería", 1, true) and not firstCd then firstCd = i end
    if s[2]:match("^D;") and not s[2]:find(";cd1;", 1, true) and not firstReply then firstReply = i end
  end
  assert(firstCd and firstReply and firstCd < firstReply, "el cooldown sale antes que las respuestas: " .. tostring(firstCd) .. " " .. tostring(firstReply))
  -- Otro ya mandó lo que yo iba a responder: no lo repito.
  sentAddon = {}
  fire("CHAT_MSG_ADDON", "RTK1", "E;0", "GUILD", "Nuevo-Nightslayer")
  table.remove(timers, 1)()
  local mine = c.p1
  fire("CHAT_MSG_ADDON", "RTK1", "D;5f;1;1;" .. mine, "GUILD", "Otro-Nightslayer")
  run()
  assert(not sentWith(";p1;" .. ME:gsub("%-", "%%-")), "lo propio que ya mandó otro no se repite")
  assert(sentWith(";cd1;"), "lo demás sí")
  C_Timer.After = saveAfter
  c["cd1:Sastrería"] = nil
  print("cola del canal OK")
end

-- Al cerrar sesión el juego ya no dice la guild: el personaje no queda anotado «sin guild» (0.19.9).
do
  local c = D[ME]
  assert(c.p1 and c.p1:find(";Rebirth Knights$"), "con guild: " .. tostring(c.p1))
  local before, saveG, saveIn = c.p1, GetGuildInfo, IsInGuild
  GetGuildInfo = function() return nil end
  fire("PLAYER_LOGOUT")
  assert(c.p1 == before, "al salir no se borra la guild: " .. tostring(c.p1))
  IsInGuild = function() return false end
  fire("PLAYER_LOGOUT")
  assert(c.p1 == before, "tampoco si el juego ya dice que no está en una guild")
  GetGuildInfo, IsInGuild = saveG, saveIn
  -- Un personaje propio guardado sin guild (versiones anteriores) igual aparece en Profesiones.
  local ALT = "Player-6065-0ALT0001"
  D[ALT] = {
    p1 = "p1;" .. ALT .. ";1792530000;Altito;Nightslayer;us;" .. (WOW_PROJECT_ID or 2) .. ";MAGE;Human;60;Alliance;",
    sk1 = "sk1;" .. ALT .. ";1792530000;Minería=150/150",
  }
  local found
  for _, ch in ipairs(ns._professions.chars()) do if ch.guid == ALT then found = true end end
  assert(found, "el alter propio sin guild aparece")
  D[ALT].p1 = "@Otro;" .. D[ALT].p1 -- de otro (recibido), sin guild: no
  found = false
  for _, ch in ipairs(ns._professions.chars()) do if ch.guid == ALT then found = true end end
  assert(not found, "lo recibido sin guild no")
  D[ALT] = nil
  print("guild al cerrar sesión OK")
end

-- Calendario del juego: el GM/oficial (o un rango «Dungeon Master») crea el evento de guild listo.
do
  local E = ns._events
  local now = time()
  local e = E.parseEv("ev1;77;" .. (now - 100) .. ";" .. (now + 2 * 86400) .. ";o;Onyxia;Guarida de Onyxia;2/5/33;0/0/0;")
  local calls, dayEvents = {}, {}
  C_Calendar = {
    CreateGuildSignUpEvent = function() calls.create = (calls.create or 0) + 1 end,
    EventSetTitle = function(t) calls.title = t end,
    EventSetDescription = function(t) calls.desc = t end,
    EventSetType = function(t) calls.type = t end,
    EventGetTextures = function() return { { title = "Núcleo de Magma" }, { title = "Guarida de Onyxia" } } end,
    EventSetTextureID = function(i) calls.tex = i end,
    EventSetDate = function(m, d, y) calls.date = { m, d, y } end,
    EventSetTime = function(h, mi) calls.time = { h, mi } end,
    AddEvent = function() calls.add = (calls.add or 0) + 1; dayEvents[#dayEvents + 1] = { title = calls.title } end,
    SetAbsMonth = function() end,
    GetNumDayEvents = function() return #dayEvents end,
    GetDayEvent = function(_, _, i) return dayEvents[i] end,
  }
  local saveOff, saveGI = ns.iAmOfficer, GetGuildInfo
  -- Un miembro común no puede.
  ns.iAmOfficer = function() return false end
  GetGuildInfo = function() return "Rebirth Knights", "Miembro", 5 end
  assert(not ns._canCalendar(), "un miembro no")
  assert(not ns._createCalendarEvent(e) and not calls.create, "no crea nada")
  -- El rango «Dungeon Master», sí.
  GetGuildInfo = function() return "Rebirth Knights", "Dungeon Master", 3 end
  assert(ns._canCalendar(), "el Dungeon Master sí")
  assert(ns._createCalendarEvent(e), "lo crea")
  local d = os.date("*t", e.starts)
  assert(calls.create == 1 and calls.add == 1 and calls.title == "Guarida de Onyxia", tostring(calls.title))
  assert(calls.date[1] == d.month and calls.date[2] == d.day and calls.date[3] == d.year, "día")
  assert(calls.time[1] == d.hour and calls.time[2] == d.min, "hora")
  assert(calls.tex == 2, "ícono de la instancia")
  assert(calls.desc:find("Tanques 2", 1, true) and calls.desc:find("raids/77", 1, true), calls.desc)
  -- Otra vez: ya está ese día, no se duplica.
  assert(not ns._createCalendarEvent(e) and calls.add == 1, "no se duplica")
  -- Un oficial también puede; uno que ya empezó, no.
  GetGuildInfo = function() return "Rebirth Knights", "Oficial", 1 end
  ns.iAmOfficer = function() return true end
  assert(ns._canCalendar(), "oficial")
  e.starts = now - 60
  assert(not ns._createCalendarEvent(e), "ya empezó")
  -- Sin la API del calendario (versión del juego que no la tiene), el botón no aparece.
  C_Calendar = nil
  assert(not ns._canCalendar(), "sin calendario")
  ns.iAmOfficer, GetGuildInfo = saveOff, saveGI
  print("calendario del juego OK")
end

-- BiS de tier (solo WoW Forever): arranca con tu spec según los talentos y muestra la lista de wowtbc.
do
  local B = ns._bis
  local saveProj, saveClass = WOW_PROJECT_ID, UnitClass
  local saveTabs, saveN, saveInfo = GetNumTalentTabs, GetNumTalents, GetTalentInfo
  local said
  local saveSay = ns.say
  ns.say = function(m) said = (said and (said .. "\n") or "") .. m end
  -- Fuera de Forever: ni ventana ni botón.
  WOW_PROJECT_ID = 5
  ns.openBis()
  assert(said and said:find("Forever"), "avisa que es solo para Forever: " .. tostring(said))
  assert(not B.window(), "no arma la ventana")
  assert(not ns.bisAvailable(), "sin el botón BiS")
  -- En Forever, un sacerdote con 31 puntos en Sagrado.
  WOW_PROJECT_ID = 18
  UnitClass = function() return "Sacerdote", "PRIEST" end
  GetNumTalentTabs = function() return 3 end
  GetNumTalents = function() return 2 end
  local pts = { { 5, 0 }, { 5, 5 }, { 1, 0 } }
  GetTalentInfo = function(tab, i) return "t", "i", 1, i, pts[tab][i] end
  assert(ns.bisAvailable(), "en Forever hay botón")
  assert(B.mySpec() == "holy-priest", "la rama con más puntos: " .. tostring(B.mySpec()))
  ns.db().bis = nil
  ns.openBis()
  local w = B.window()
  assert(w and w.shown, "abre la ventana")
  assert(B.cur.spec == "holy-priest" and B.cur.auto, "preseleccionado desde los talentos")
  assert(w.heroName.text:find("Sagrado", 1, true), w.heroName.text)
  -- T0.5 por defecto: las piezas del set Virtuous resaltadas.
  local shown, tagged = 0, 0
  for _, r in ipairs(B.rows()) do if r.shown then shown = shown + 1; if r.tag.shown then tagged = tagged + 1 end end end
  assert(shown >= 15, "un ítem por slot: " .. shown)
  local bis = B.counts(B.cur and (function() for _, s in ipairs(ns.BIS.specs) do if s.key == "holy-priest" then return s end end end)(), "T0.5")
  assert(tagged == bis and bis >= 5, ("las piezas del T0.5 marcadas: %d de %d"):format(tagged, bis))
  -- Cómo se consigue.
  local kind, where = B.how({ s = "Tailoring", st = "Crafted" })
  assert(kind == "craft" and where == "Tailoring")
  assert(B.howText({ s = "Tailoring", st = "Crafted" }):find("Sastrería", 1, true), "la profesión en castellano")
  local k2, w2, zone, _, chance = B.how({ s = "General Drakkisath", st = "Blackrock Spire: Upper", dc = 12.5 })
  assert(k2 == "drop" and w2 == "General Drakkisath" and zone == "Blackrock Spire: Upper" and chance == 12.5)
  assert(select(4, B.how({ s = "X", st = "Quest (Horde)" })) == "horde")
  local _, _, where = B.howText({ s = "Darkmaster Gandling", st = "Scholomance", dc = 9.5 })
  assert(where == "Scholomance · 9.5% de botín", "la instancia en su propia línea: " .. tostring(where))
  local holyRows = 0
  for _, r in ipairs(B.rows()) do if r.shown and r.where.text:find("% de botín", 1, true) then holyRows = holyRows + 1 end end
  assert(holyRows >= 1, "alguna fila dice en qué instancia cae")
  -- Cada slot despliega la lista entera de wowtbc con lo que se pierde con cada opción.
  local function firstRow() for _, r in ipairs(B.rows()) do if r.shown and r.more.shown then return r end end end
  local function openSubs() local c = 0; for _, o in ipairs(B.subs()) do if o.shown then c = c + 1 end end; return c end
  local first = firstRow()
  assert(first and first.more.text:find("opciones", 1, true), "botón de opciones: " .. tostring(first and first.more.text))
  local nOpts = tonumber(first.more.text:match("(%d+) opciones"))
  assert(nOpts and nOpts >= 3, "más de 2 opciones: " .. tostring(nOpts))
  assert(openSubs() == 0, "arranca plegada")
  first.more.scripts.OnClick(first.more)
  assert(openSubs() == nOpts, ("despliega todas: %d de %d"):format(openSubs(), nOpts))
  -- Sagrado: wowtbc no mide el % de los sanadores, solo el orden («—», nunca «BiS»).
  for _, o in ipairs(B.subs()) do if o.shown then assert(o.deltaValue == nil and o.delta.text:find("—", 1, true), "sin % en sanadores: " .. o.delta.text) end end
  first.more.scripts.OnClick(first.more)
  assert(openSubs() == 0, "se vuelve a plegar")
  -- Sombra: cada opción con el % que se pierde, de menor a mayor pérdida.
  B.cur.spec = "shadow-priest"; ns.refreshBis()
  first = firstRow()
  first.more.scripts.OnClick(first.more)
  local prev, withPct = 0, 0
  for _, o in ipairs(B.subs()) do
    if o.shown and o.deltaValue then
      assert(o.deltaValue <= prev + 1e-9, "ordenadas de menor a mayor pérdida")
      prev = o.deltaValue
      if o.delta.text:find("%-[%d%.]+%%") then withPct = withPct + 1 end
    end
  end
  assert(withPct >= 3, "muestra el % que se pierde: " .. withPct)
  first.more.scripts.OnClick(first.more)
  B.cur.spec = "holy-priest"; ns.refreshBis()
  -- Cambiar a T0 (se recuerda) y a otra clase.
  w.tabs.byKey["T0"].scripts.OnClick(w.tabs.byKey["T0"])
  assert(ns.db().bis.tier == "T0", "se recuerda el tier")
  for _, b in ipairs(w.classBtns) do if b.cls == "warrior" then b.scripts.OnClick(b) end end
  assert(B.cur.spec == "arms-warrior" and not B.cur.auto, "otra clase: su primera spec, elegida a mano")
  assert(w.mine.shown, "aparece «Mi spec»")
  w.mine.scripts.OnClick(w.mine)
  assert(B.cur.spec == "holy-priest" and B.cur.auto, "vuelve a la tuya")
  assert(w.web.text:find("spec=holy-priest&tier=T0", 1, true), w.web.text)
  -- /rt bis la cierra.
  SlashCmdList.REBIRTHTRACK("bis")
  assert(not w.shown, "/rt bis la cierra")
  -- WoW Forever de verdad: sin GetTalentInfo (C_Traits). Sombra activo (doble spec con Sagrado): sale
  -- por los talentos firma que conoce, no por la primera rama.
  GetNumTalentTabs, GetNumTalents, GetTalentInfo = nil, nil, nil
  local known = { [15473] = true, [15286] = true, [14751] = true }
  IsPlayerSpell = function(id) return known[id] or false end
  assert(B.detectSpec() == "shadow-priest", "sombra por Forma de las Sombras: " .. tostring(B.detectSpec()))
  ns.openBis()
  assert(B.cur.spec == "shadow-priest" and B.cur.auto, "abre en Sombra")
  SlashCmdList.REBIRTHTRACK("bis")
  -- Cambia a la segunda spec (Sagrado): lo sigue.
  known = { [20711] = true, [724] = true, [14751] = true }
  assert(B.detectSpec() == "holy-priest", "segunda spec: Sagrado")
  -- Sin nada que lo delate: la última que elegiste con este personaje (no la primera rama).
  known = {}
  assert(B.detectSpec() == nil, "no se sabe")
  ns.openBis()
  for _, b in ipairs(w.specBtns) do if b.key == "shadow-priest" then b.scripts.OnClick(b) end end
  SlashCmdList.REBIRTHTRACK("bis")
  ns.openBis()
  assert(B.cur.spec == "shadow-priest" and not B.cur.auto, "recuerda la elegida: " .. tostring(B.cur.spec))
  SlashCmdList.REBIRTHTRACK("bis")
  said = nil
  SlashCmdList.REBIRTHTRACK("bis diag")
  assert(said and said:find("abre con: shadow-priest", 1, true), tostring(said))
  IsPlayerSpell = nil
  -- Guía de mazmorras: jefe por nombre, bichos solo la mazmorra, cliente en castellano por el botín.
  local EJ = {
    { id = 246, name = "Scholomance", enc = { { 684, "Darkmaster Gandling", { 16693 } }, { 685, "Ras Frostwhisper", { 13314 } } } },
    { id = 236, name = "Stratholme", enc = { { 449, "Baron Rivendare", { 13340 } } } },
    { id = 229, name = "Cumbre de Roca Negra Superior", enc = { { 700, "General Drakkisath", { 12345 } } } },
  }
  local selInst, selEnc, opened = nil, nil, nil
  EJ_GetNumTiers = function() return 1 end
  EJ_SelectTier = function() end
  EJ_GetInstanceByIndex = function(i, raid) if raid then return nil end local x = EJ[i]; if x then return x.id, x.name end end
  EJ_SelectInstance = function(id) selInst = id end
  EJ_GetEncounterInfoByIndex = function(j, id)
    for _, x in ipairs(EJ) do if x.id == id then local e = x.enc[j]; if e then return e[2], "", e[1] end end end
  end
  EJ_SelectEncounter = function(id) selEnc = id end
  local function loot() for _, x in ipairs(EJ) do for _, e in ipairs(x.enc) do if e[1] == selEnc then return e[3] end end end return {} end
  EJ_GetNumLoot = function() return #loot() end
  EJ_GetLootInfoByIndex = function(k) return "n", "i", "slot", "armor", loot()[k] end
  EncounterJournal_OpenJournal = function(diff, inst, enc) opened = { inst = inst, enc = enc } end
  B.resetJournal()
  -- Jefe: Scholomance en Darkmaster Gandling.
  local ok = B.openJournal({ id = 16693, name = "Devout Crown", s = "Darkmaster Gandling", st = "Scholomance" })
  assert(ok and opened.inst == 246 and opened.enc == 684, "jefe en la guía")
  -- Bichos: solo la mazmorra.
  opened = nil
  B.openJournal({ id = 1, name = "x", s = "Trash drop", st = "Stratholme" })
  assert(opened and opened.inst == 236 and opened.enc == nil, "de bichos: solo la mazmorra")
  -- Cliente en castellano: «Blackrock Spire: Upper» no coincide por nombre; lo encuentra por el botín.
  opened = nil
  B.openJournal({ id = 12345, name = "y", s = "Drakkisath", st = "Blackrock Spire: Upper" })
  assert(opened and opened.inst == 229 and opened.enc == 700, "por el botín")
  -- No está en la guía (zona abierta): avisa y no abre.
  opened, said = nil, nil
  assert(not B.openJournal({ id = 2, name = "z", s = "Lord Kazzak", st = "Blasted Lands" }))
  assert(not opened and said and said:find("Blasted Lands", 1, true), tostring(said))
  -- La fila de un ítem que cae abre la guía con un clic.
  ns.openBis()
  local row
  for _, r in ipairs(B.rows()) do if r.shown and r.ej then row = r; break end end
  assert(row, "alguna fila lleva a la guía")
  opened = nil
  row.scripts.OnClick(row)
  assert(opened, "clic en la fila abre la guía")
  SlashCmdList.REBIRTHTRACK("bis")
  -- Sin la guía en el cliente: no se ofrece.
  EJ_GetInstanceByIndex = nil
  said = nil
  assert(not B.openJournal({ id = 16693, name = "Devout Crown", s = "Darkmaster Gandling", st = "Scholomance" }) and said:find("guía", 1, true))
  EJ_GetNumTiers, EJ_SelectTier, EJ_SelectInstance, EJ_GetEncounterInfoByIndex, EJ_SelectEncounter, EJ_GetNumLoot, EJ_GetLootInfoByIndex, EncounterJournal_OpenJournal = nil, nil, nil, nil, nil, nil, nil, nil
  -- DungeonJournal (ForeverDungeonJournal): abre el ítem que está en el tooltip; si no lo tiene
  -- (bichos), abre la guía y dice qué buscar.
  local opened, jumped, toggled = nil, nil, 0
  ForeverDungeonJournalFrame = CreateFrame("Frame"); ForeverDungeonJournalFrame:Hide()
  local djLoot = { [16693] = true }
  ForeverDungeonJournal_NS = {
    OpenItemSource = function(id) if djLoot[id] then opened = id; ForeverDungeonJournalFrame:Show(); return true end return false end,
    JumpToBossDrop = function(id) jumped = id; return true end,
  }
  ForeverDungeonJournal_Toggle = function() toggled = toggled + 1; ForeverDungeonJournalFrame:SetShown(not ForeverDungeonJournalFrame:IsShown()) end
  assert(B.openJournal({ id = 16693, name = "Devout Crown", s = "Darkmaster Gandling", st = "Scholomance" }), "abre DungeonJournal")
  assert(opened == 16693 and jumped == 16693 and toggled == 0, "abre la fuente y marca el ítem, sin el toggle")
  ForeverDungeonJournalFrame:Hide(); said = nil; jumped = nil
  assert(B.openJournal({ id = 5, name = "w", s = "Trash drop", st = "Dire Maul" }), "de bichos: abre la guía igual")
  assert(toggled == 1 and jumped == nil and said and said:find("Dire Maul", 1, true), tostring(said))
  ns.openBis()
  local any
  for _, r in ipairs(B.rows()) do if r.shown and r.ej then any = r end end
  assert(any, "con DungeonJournal las filas de botín llevan a la guía")
  SlashCmdList.REBIRTHTRACK("bis")
  ForeverDungeonJournal_NS, ForeverDungeonJournal_Toggle, ForeverDungeonJournalFrame = nil, nil, nil
  WOW_PROJECT_ID, UnitClass = saveProj, saveClass
  GetNumTalentTabs, GetNumTalents, GetTalentInfo = saveTabs, saveN, saveInfo
  ns.say = saveSay
  -- Modo realista (como wowtbc): de entrada T0 lo usa y T0.5 no; el botón lo cambia y queda guardado.
  do
    local B3 = ns._bis
    local st = B3.state()
    local keepT, keepR = st.tier, st.real
    B3.window():Show()
    st.real = nil
    assert(B3.phaseFor("T0") == "real" and B3.phaseFor("T0.5") == "pre" and B3.phaseFor("T1") == "t1", "por defecto como antes")
    st.tier = "T0.5"; ns.refreshBis()
    local rb = B3.window().real
    assert(rb.text and rb.text:find("Realista", 1, true), "el botón dice Realista: " .. tostring(rb.text))
    rb.scripts.OnClick(rb)
    assert(st.real == true and B3.phaseFor("T0.5") == "real" and B3.phaseFor("T0") == "real", "prendido: la lista realista")
    rb.scripts.OnClick(rb)
    assert(st.real == false and B3.phaseFor("T0") == "pre", "apagado: la pre-raid")
    st.tier = "T1"; ns.refreshBis(); rb.scripts.OnClick(rb)
    assert(st.real == false and B3.phaseFor("T1") == "t1", "en T1 no hace nada")
    st.tier, st.real = keepT, keepR; ns.refreshBis(); B3.window():Hide()
  end
  -- Todas las specs se dibujan (las de dos palabras, «feral dps» o «beast mastery», rompían).
  do
    local B2 = ns._bis
    local keep = B2.cur.spec
    B2.window():Show()
    local drawn = 0
    for _, sp in ipairs(ns.BIS.specs) do
      B2.cur.spec = sp.key
      local ok, err = pcall(ns.refreshBis)
      assert(ok, sp.key .. ": " .. tostring(err))
      drawn = drawn + 1
    end
    assert(drawn >= 30, "se dibujaron " .. drawn)
    B2.cur.spec = keep; ns.refreshBis(); B2.window():Hide()
  end
  -- Tooltip del ítem (la C, las bolsas): en qué lista de BiS está, por tier y clase - spec, como la lista
  -- de opciones («BiS» / «Opción N · -x%»). Pasa por el gancho real del tooltip, no solo por la función.
  do
    local B4 = ns._bis
    local st = B4.state()
    local keepR, keepProj, keepClass = st.real, WOW_PROJECT_ID, UnitClass
    local keepTDP, keepEnum = TooltipDataProcessor, Enum
    WOW_PROJECT_ID = 18
    UnitClass = function() return "Sacerdote", "PRIEST" end
    B4.resetTipCache()
    st.real = nil
    local sp
    for _, s in ipairs(ns.BIS.specs) do if s.key == "shadow-priest" then sp = s end end
    local function shadowLine(lines)
      for _, l in ipairs(lines) do if l.left:find("Sacerdote - Sombra", 1, true) then return l end end
    end
    -- El BiS de la cabeza en T0.5 (lista pre-raid).
    local head = sp.pre[1][1]
    local l1 = shadowLine(B4.tooltipLines(head))
    assert(l1 and l1.right:find("T0.5", 1, true) and l1.right:find("BiS", 1, true), "BiS en T0.5: " .. tostring(l1 and l1.right))
    -- Una alternativa: «Opción 2» con el % como en la lista.
    local alt = sp.pre[1][3]
    local l2 = shadowLine(B4.tooltipLines(alt))
    assert(l2 and l2.right:find("Opción 2", 1, true), "alternativa: " .. tostring(l2 and l2.right))
    local d = sp.pre[1].d and tonumber(sp.pre[1].d[3])
    if d and d ~= 0 then assert(l2.right:find(tostring(d), 1, true), "con el %: " .. l2.right) end
    -- Las de mi clase van primero.
    local first = B4.tooltipLines(head)[1]
    assert(first.left:find("Sacerdote", 1, true), "primero mi clase: " .. first.left)
    -- De las otras clases, primero las que lo tienen de BiS (antes que una «Opción 7»).
    local prism = sp.t1[13][1]
    local seenOpt = false
    for _, l in ipairs(B4.tooltipLines(prism)) do
      if not l.left:find("Sacerdote", 1, true) and l.right then
        local bis = l.right:find("BiS", 1, true) ~= nil
        assert(not (bis and seenOpt), "un BiS quedó después de una opción: " .. l.left)
        if not bis then seenOpt = true end
      end
    end
    -- Realista prendido: T0 y T0.5 miran la misma lista y se juntan.
    st.real = true
    local l3 = shadowLine(B4.tooltipLines(sp.real[1][1]))
    assert(l3 and l3.right:find("T0/T0.5", 1, true), "misma lista junta: " .. tostring(l3 and l3.right))
    st.real = nil
    -- Un ítem que no está en ninguna lista no agrega nada; fuera de Forever tampoco.
    assert(#B4.tooltipLines(2589) == 0, "sin BiS, nada")
    WOW_PROJECT_ID = 5
    assert(#B4.tooltipLines(head) == 0, "solo en Forever")
    WOW_PROJECT_ID = 18
    -- El gancho real: TooltipDataProcessor llama con el ítem del tooltip.
    local cb
    TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) cb = fn end }
    Enum = { TooltipDataType = { Item = 0 } }
    B4.resetHook(); B4.hookTooltips()
    assert(cb, "se engancha al tooltip")
    local got = {}
    local tt = { AddLine = function(_, t) got[#got + 1] = t end, AddDoubleLine = function(_, a, b) got[#got + 1] = a .. " | " .. b end, Show = function() end }
    cb(tt, { id = head })
    local txt = table.concat(got, "\n")
    assert(txt:find("BiS de tier", 1, true) and txt:find("Sacerdote - Sombra", 1, true) and txt:find("T0.5", 1, true), "tooltip: " .. txt)
    got = {}; cb(tt, { id = 2589 })
    assert(#got == 0, "ítem sin BiS: tooltip intacto")
    TooltipDataProcessor, Enum = keepTDP, keepEnum
    st.real, WOW_PROJECT_ID, UnitClass = keepR, keepProj, keepClass
    B4.resetHook(); B4.resetTipCache()
  end
  print("BiS de tier OK")
end

-- TBC (solo WoW Forever): talentos, rotación y consumibles en la ventana del BiS, en el idioma del addon.
do
  local X, B, D = ns._tbc, ns._bis, ns.TBC
  local saveProj, saveClass, saveLoc = WOW_PROJECT_ID, UnitClass, GetLocale
  local saveSay, saveLang = ns.say, ns.db().settings.lang
  local saveTip = GameTooltip
  ns.say = function() end
  WOW_PROJECT_ID = 18
  UnitClass = function() return "Sacerdote", "PRIEST" end
  -- Un tooltip que anota lo que muestra: el texto propio o el del juego, por ID.
  local tip = {}
  GameTooltip = setmetatable({
    SetOwner = function() tip = { lines = {} } end,
    AddLine = function(_, t) assert(type(t) == "string" and t ~= "", "línea vacía en el tooltip"); tip.lines[#tip.lines + 1] = t end,
    SetSpellByID = function(_, id) assert(type(id) == "number"); tip.spell = id end,
    SetItemByID = function(_, id) assert(type(id) == "number"); tip.item = id end,
  }, { __index = function() return function() end end })
  local function shown(kind)
    local out = {}
    for _, o in ipairs(X.pools[kind] or {}) do if o.shown then out[#out + 1] = o end end
    return out
  end
  local function clean(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end

  -- Los comandos abren cada vista; repetirlo cierra; cambiar de vista no.
  if B.window() then B.window():Hide() end
  SlashCmdList.REBIRTHTRACK("talentos")
  local w = B.window()
  assert(w.shown and B.cur.view == "talentos" and w.tbcBody.shown and not w.bisBody.shown, "/rt talentos")
  SlashCmdList.REBIRTHTRACK("rotación")
  assert(w.shown and B.cur.view == "rotacion", "/rt rotación pasa de vista sin cerrar")
  SlashCmdList.REBIRTHTRACK("rotation")
  assert(not w.shown, "repetirlo la cierra")
  SlashCmdList.REBIRTHTRACK("tbc")
  assert(w.shown and B.cur.view == "bis" and w.bisBody.shown and not w.tbcBody.shown, "/rt tbc abre en el BiS")
  assert(w.web.text:find("/tbc/bis?spec=", 1, true), w.web.text)

  -- Todas las specs, en las tres vistas y los dos idiomas, con el cliente en el mismo idioma y en otro.
  local hovered, drawn, plain = 0, 0, 0
  for _, lg in ipairs({ "es", "en" }) do
    ns.db().settings.lang = lg
    for _, loc in ipairs({ "esMX", "enUS", "ptBR" }) do
      GetLocale = function() return loc end
      local match = loc:sub(1, 2) == lg
      assert(X.clientMatches() == match, lg .. " " .. loc)
      for _, sp in ipairs(ns.BIS.specs) do
        B.cur.spec = sp.key
        local g, start = X.guideFor(sp.key)
        assert(g and g.builds[start], sp.key .. " sin guía")
        for _, view in ipairs({ "talentos", "rotacion", "bis" }) do
          B.cur.view = view; ns.refreshBis()
          drawn = drawn + 1
          assert(w.web.text:find("/tbc/" .. view .. "?spec=" .. sp.key, 1, true), w.web.text)
          -- Cada build de la vista.
          for n = 1, view == "bis" and 0 or math.max(1, #shown("build")) do
            local btn = shown("build")[n]
            if btn then btn.scripts.OnClick(btn) end
            local bd = g.builds[X.cur.build]
            assert(bd, sp.key .. " build")
            if view == "talentos" then
              local pts, cells = 0, 0
              for _, f in ipairs(shown("tree")) do
                for _, c in ipairs(f.cells) do
                  if c.shown then
                    cells = cells + 1; pts = pts + c.points
                    c.scripts.OnEnter(c); hovered = hovered + 1
                    if tip.spell then assert(match and c.talent.m == 1 and tip.spell == c.talent.id)
                    else
                      assert(tip.lines[1] == c.talent[lg], "nombre en el idioma del addon")
                      assert(#tip.lines == 3 and #tip.lines[3] > 5, sp.key .. " " .. c.talent.en .. ": sin texto")
                    end
                    assert(X.pools.detail[1].name.text:find(c.talent[lg], 1, true), "el detalle sigue al mouse")
                  end
                end
              end
              assert(cells == #D.talents[g.cls], sp.key .. ": todos los talentos de la clase")
              assert(pts == 51 or (sp.key == "restoration-druid" and pts == 48), sp.key .. ": " .. pts)
              assert(#shown("line") == #bd.path, "el orden de los puntos")
            else
              assert(bd.rot, "la rotación nunca queda en la build de subir de nivel")
            end
            for _, r in ipairs(shown("line")) do
              local text = clean(r.fs.text)
              assert(text ~= "" and not text:find("[%[%]]"), sp.key .. ": " .. text)
              tip = { lines = {} }
              r.scripts.OnEnter(r); r.box.scripts.OnEnter(r.box); hovered = hovered + 1
              if r.itemID then
                assert(text:find(D.items[r.itemID][lg], 1, true), text)
                assert((tip.item == r.itemID) == match, "el del juego solo si el cliente está en el idioma del addon")
              end
              if (tip.spell or tip.item) then assert(match, "tooltip del cliente en otro idioma") end
              -- Solo los pasos que no nombran ningún hechizo van sin tooltip.
              if not (tip.spell or tip.item or #tip.lines >= 2) then
                assert(view == "rotacion" and not r.fs.text:find("|cff", 1, true), sp.key .. ": sin tooltip: " .. text); plain = plain + 1
              end
            end
            for _, h in ipairs(shown("hot")) do h.scripts.OnEnter(h) end
          end
        end
      end
    end
  end
  assert(drawn == 30 * 3 * 2 * 3, "vistas dibujadas: " .. drawn)

  -- Shockadin y Supervivencia melé abren en su build de la guía compartida.
  assert(X.guideFor("shockadin-paladin") == X.guideFor("retribution-paladin") and select(2, X.guideFor("shockadin-paladin")) == 2)
  assert(select(2, X.guideFor("survival-melee-hunter")) == 1 and select(2, X.guideFor("survival-hunter")) == 2)

  -- Cambiar el idioma con la ventana abierta la redibuja (y los ítems del BiS también cambian).
  GetLocale = function() return "enUS" end
  B.cur.spec = "shadow-priest"; ns.db().settings.lang = "en"
  ns.openTbc("rotacion", true)
  assert(shown("line")[1].tag.text:find("Use", 1, true), shown("line")[1].tag.text)
  local function sourceLine() return w.source.note:GetText() end
  assert(sourceLine():find(D.at, 1, true), sourceLine())
  assert(w.source.rows[1].url.text == "https://wowtbc.gg/warcraftforever/class-guides/shadow-priest/", "el enlace de wowtbc es el de esa guía: " .. w.source.rows[1].url.text)
  assert(w.web.text:find("https://rebirthknights.fun/tbc/rotacion?spec=shadow-priest", 1, true), "y el de la guild")
  SlashCmdList.REBIRTHTRACK("idioma es")
  assert(sourceLine():find("el %d%d/%d%d/%d%d%d%d%."), "fecha día/mes/año en castellano: " .. sourceLine())
  assert(shown("line")[1].tag.text:find("Usar", 1, true), "pasa a castellano sin cerrarla")
  local id, es = next(D.bisEs)
  assert(B.item(id).name == es, "ítem del BiS en castellano")
  ns.db().settings.lang = "en"
  assert(B.item(id).name == ns.BIS.items[id][1], "y en inglés")
  ns.db().settings.lang = "es"

  ns.shell.frame().list = nil -- (se armó antes, cuando la prueba no era WoW Forever)
  -- Plan y guías comparten la columna: cada vista abre la suya y queda marcada.
  w:Hide()
  assert(not ns.shell.isOpen(), "cerrar la sección cierra la ventana única")
  for _, v in ipairs({ "bis", "talentos", "rotacion", "botin", "profesiones", "armado", "ranking", "attune" }) do
    ns.shell.openGuide("g:" .. v)
    assert(w.shown and ns.shell.isOpen() and ns.shell.current() == "guide" and B.cur.view == v, "guía: " .. v)
    local url = w.source.rows[1].url.text
    assert(url:find("^https://wowtbc%.gg/warcraftforever/") and url:sub(-1) == "/", "enlace de " .. v .. ": " .. url)
    local on
    for _, it in ipairs(ns.shell.frame().list.items) do if it.line.shown then on = it.at end end
    assert(on == "g:" .. v, "marcada en la columna: " .. tostring(on))
  end
  ns.shell.openGuide("p:summary")
  assert(not w.shown and RebirthTrackPlanFrame.shown and ns.shell.isOpen(), "del plan a la guía sin cerrar")
  ns.shell.openGuide("g:bis"); assert(w.shown and not RebirthTrackPlanFrame.shown)
  -- Sin los datos (los otros clientes) la ventana sigue siendo la del BiS.
  ns.TBC = nil
  B.cur.view = "talentos"; ns.refreshBis()
  assert(w.bisBody.shown and not w.tbcBody.shown, "sin datos: solo BiS")
  ns.TBC = D
  B.cur.view = "bis"; w:Hide()
  WOW_PROJECT_ID, UnitClass, GetLocale, ns.say, GameTooltip = saveProj, saveClass, saveLoc, saveSay, saveTip
  ns.db().settings.lang = saveLang
  print(("TBC OK: %d vistas, %d tooltips (%d pasos sin hechizo)"):format(drawn, hovered, plain))
end

-- Ranking de DPS (solo WoW Forever): las specs de wowtbc en orden, con la elegida resaltada.
do
  local X, B, D = ns._tbc, ns._bis, ns.FOREVER_EXTRAS
  local saveProj, saveClass, saveSay, saveLang = WOW_PROJECT_ID, UnitClass, ns.say, ns.db().settings.lang
  ns.say = function() end
  WOW_PROJECT_ID = 18
  UnitClass = function() return "Sacerdote", "PRIEST" end
  local function shown(kind)
    local out = {}
    for _, o in ipairs(X.pools[kind] or {}) do if o.shown then out[#out + 1] = o end end
    return out
  end
  local function clean(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
  assert(D and #D.rankings >= 20, "datos del ranking")
  for i = 2, #D.rankings do assert(D.rankings[i][2] <= D.rankings[i - 1][2], "ordenado por DPS") end
  if B.window() then B.window():Hide() end
  ns.db().settings.lang = "es"
  SlashCmdList.REBIRTHTRACK("ranking")
  local w = B.window()
  B.cur.spec, B.cur.auto = "shadow-priest", false; ns.refreshBis()
  assert(w.shown and B.cur.view == "ranking" and w.tbcBody.shown, "/rt ranking")
  assert(w.web.text:find("/tbc/ranking?spec=shadow-priest", 1, true), w.web.text)
  local rows = shown("line")
  assert(#rows == #D.rankings and #shown("rankBar") == #D.rankings, #rows .. " filas")
  local mine = 0
  for i, r in ipairs(rows) do
    local spec = D.rankings[i][1]
    local label = ns.bisSpecLabel(spec)
    local t = clean(r.fs.text)
    assert(t:find(label, 1, true) and t:find("DPS", 1, true), t)
    assert(r.n.text == tostring(i))
    if t:find("la spec elegida", 1, true) then mine = mine + 1; assert(spec == "shadow-priest") end
  end
  assert(mine == 1, "resalta la spec elegida")
  assert(clean(rows[1].fs.text):find(",", 1, true), "decimales con coma en castellano")
  ns.db().settings.lang = "en"; ns.refreshBis()
  assert(clean(shown("line")[1].fs.text):find("%d%.%d DPS"), "y con punto en inglés: " .. shown("line")[1].fs.text)
  local keep = ns.FOREVER_EXTRAS
  ns.FOREVER_EXTRAS = nil; ns.refreshBis()
  local warned = false
  for _, o in ipairs(shown("para")) do if o.text:find("ExtrasData", 1, true) then warned = true end end
  assert(warned, "sin datos: avisa")
  ns.FOREVER_EXTRAS = keep
  B.cur.view = "bis"; w:Hide()
  WOW_PROJECT_ID, UnitClass, ns.say = saveProj, saveClass, saveSay
  ns.db().settings.lang = saveLang
  print(("Ranking OK: %d specs"):format(#D.rankings))
end

-- Sintonización de Onyxia (solo WoW Forever): la facción del personaje, los pasos marcados por las misiones
-- completadas (y los anteriores que piden), y los textos en el idioma del addon.
do
  local X, B, D = ns._tbc, ns._bis, ns.FOREVER_EXTRAS
  local saveProj, saveClass, saveSay, saveLang, saveFac, saveQL = WOW_PROJECT_ID, UnitClass, ns.say, ns.db().settings.lang, UnitFactionGroup, C_QuestLog
  ns.say = function() end
  WOW_PROJECT_ID = 18
  UnitClass = function() return "Guerrero", "WARRIOR" end
  UnitFactionGroup = function() return "Horde" end
  local completed = {}
  C_QuestLog = { IsQuestFlaggedCompleted = function(id) return completed[id] == true end }
  local function shown(kind)
    local out = {}
    for _, o in ipairs(X.pools[kind] or {}) do if o.shown then out[#out + 1] = o end end
    return out
  end
  local function clean(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
  local function steps() local o = {}; for _, r in ipairs(shown("line")) do if r.step then o[#o + 1] = r end end; return o end
  assert(D and #D.attunes == 2, "dos facciones")
  for _, a in ipairs(D.attunes) do
    assert(#a.steps >= 15 and a.steps[#a.steps].last, a.key)
    for _, s in ipairs(a.steps) do
      assert(s.en and #s.en > 0 and s.es and #s.es > 0, a.key .. " paso " .. s.n .. " sin texto")
      for _, r in ipairs(s.req) do assert(r < s.n, "los pasos piden anteriores") end
    end
  end
  if B.window() then B.window():Hide() end
  X.cur.faction = nil
  ns.db().settings.lang = "es"
  SlashCmdList.REBIRTHTRACK("sintonizacion")
  local w = B.window()
  assert(w.shown and B.cur.view == "attune" and w.tbcBody.shown, "/rt sintonizacion")
  assert(X.cur.faction == "horde" and w.web.text:find("/tbc/attune?", 1, true) and w.web.text:find("&faccion=horda", 1, true), w.web.text)
  local H = X.attuneFor("horde")
  local rows = steps()
  assert(#rows == #H.steps, #rows .. " pasos")
  for i, r in ipairs(rows) do
    local t = clean(r.fs.text)
    assert(not t:find("hecho", 1, true), "nada hecho todavía")
    -- Los nombres oficiales en castellano van en el texto, en su color.
    for _, g in ipairs(H.steps[i].es) do assert(t:find(g[1], 1, true), t) end
  end
  assert(clean(rows[1].fs.text):find("Hablá con", 1, true), rows[1].fs.text)
  -- Completar la misión del paso 7 marca del 1 al 7 (los anteriores que pide), y nada más.
  completed[H.steps[7].quest] = true
  ns.refreshBis()
  for i, r in ipairs(steps()) do
    local t = clean(r.fs.text)
    assert((t:find("hecho", 1, true) ~= nil) == (i <= 7), i .. ": " .. t)
  end
  -- Las tres «Prueba de los cráneos» van en cualquier orden.
  local any = 0
  for _, r in ipairs(steps()) do if clean(r.fs.text):find("en cualquier orden", 1, true) then any = any + 1 end end
  assert(any == 3, any .. " en cualquier orden")
  -- La última: todo hecho.
  completed[H.steps[#H.steps].quest] = true
  ns.refreshBis()
  local all = 0
  for _, r in ipairs(steps()) do if clean(r.fs.text):find("hecho", 1, true) then all = all + 1 end end
  assert(all == #H.steps, all .. " hechos")
  local okMsg = false
  for _, o in ipairs(shown("para")) do if o.text:find("Ya podés entrar", 1, true) then okMsg = true end end
  assert(okMsg, "avisa que ya podés entrar")
  -- La Alianza, en inglés: otro texto, link sin facción.
  ns.db().settings.lang = "en"
  local clicked = 0
  for _, b in ipairs(shown("attFac")) do if b.key == "alliance" then b.scripts.OnClick(b); clicked = clicked + 1 end end
  assert(clicked == 1, "un botón por facción")
  assert(X.cur.faction == "alliance" and not w.web.text:find("faccion", 1, true), w.web.text)
  local A = X.attuneFor("alliance")
  rows = steps()
  assert(#rows == #A.steps and clean(rows[1].fs.text):find("Talk to", 1, true), rows[1].fs.text)
  local keep = ns.FOREVER_EXTRAS
  ns.FOREVER_EXTRAS = nil; ns.refreshBis()
  local warned = false
  for _, o in ipairs(shown("para")) do if o.text:find("ExtrasData", 1, true) then warned = true end end
  assert(warned, "sin datos: avisa")
  ns.FOREVER_EXTRAS = keep
  B.cur.view = "bis"; w:Hide()
  WOW_PROJECT_ID, UnitClass, ns.say, UnitFactionGroup, C_QuestLog = saveProj, saveClass, saveSay, saveFac, saveQL
  ns.db().settings.lang = saveLang
  print(("Sintonización OK: %d + %d pasos"):format(#H.steps, #A.steps))
end

-- Botín (solo WoW Forever): qué suelta cada jefe de cada raid y mazmorra, con el puesto en la lista BiS de la spec.
do
  local X, B, D = ns._tbc, ns._bis, ns.LOOT_TABLES
  local saveProj, saveClass, saveLoc = WOW_PROJECT_ID, UnitClass, GetLocale
  local saveSay, saveLang, saveTip = ns.say, ns.db().settings.lang, GameTooltip
  ns.say = function() end
  WOW_PROJECT_ID = 18
  UnitClass = function() return "Sacerdote", "PRIEST" end
  local tip = {}
  GameTooltip = setmetatable({
    SetOwner = function() tip = { lines = {} } end,
    AddLine = function(_, t) assert(type(t) == "string" and t ~= "", "línea vacía en el tooltip"); tip.lines[#tip.lines + 1] = t end,
    SetItemByID = function(_, id) assert(type(id) == "number"); tip.item = id end,
  }, { __index = function() return function() end end })
  local function shown(kind)
    local out = {}
    for _, o in ipairs(X.pools[kind] or {}) do if o.shown then out[#out + 1] = o end end
    return out
  end
  local function clean(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")) end
  assert(D and #D.instances >= 30, "datos del botín")
  local raids, dungeons = 0, 0
  for _, x in ipairs(D.instances) do if x.kind == "raid" then raids = raids + 1 else dungeons = dungeons + 1 end end
  assert(raids == 3 and dungeons >= 30, raids .. " raids, " .. dungeons .. " mazmorras")

  if B.window() then B.window():Hide() end
  SlashCmdList.REBIRTHTRACK("drops")
  local w = B.window()
  assert(w.shown and B.cur.view == "botin" and w.tbcBody.shown and not w.bisBody.shown, "/rt drops abre el botín")
  assert(w.web.text:find("/tbc/botin?spec=", 1, true) and w.web.text:find("&i=hyjal-summit", 1, true), "arranca en Hyjal: " .. w.web.text)
  assert(#shown("lootInst") == 3 and #shown("lootDrop") == 1, "tres raids y el botón de mazmorras")

  -- Cada instancia, elegida con su botón, en los dos idiomas: todos los ítems, con nombre y tooltip.
  local lines, tips = 0, 0
  for _, lg in ipairs({ "es", "en" }) do
    ns.db().settings.lang = lg
    for _, loc in ipairs({ "esMX", "enUS" }) do
      GetLocale = function() return loc end
      local match = loc:sub(1, 2) == lg
      for _, x in ipairs(D.instances) do
        if x.kind == "dungeon" then
          local d = shown("lootDrop")[1]
          d.scripts.OnClick(d)
          assert(#shown("lootInst") == 3 + dungeons, "el botón despliega las mazmorras")
        end
        local btn
        for _, b in ipairs(shown("lootInst")) do if b.key == x.key then btn = b end end
        assert(btn, x.key)
        btn.scripts.OnClick(btn)
        assert(X.cur.inst == x.key and #shown("lootInst") == 3, "elegir una cierra la lista: " .. x.key)
        assert(w.web.text:find("&i=" .. x.key, 1, true), w.web.text)
        local want = 0
        for _, g in ipairs(x.bosses) do want = want + #g.items end
        for _, g in ipairs(x.quests) do want = want + #g.items end
        local rows = shown("line")
        assert(#rows == want, x.key .. ": " .. #rows .. " de " .. want)
        for _, r in ipairs(rows) do
          local it = D.items[r.itemID]
          local name = lg == "es" and it[2] or it[1]
          assert(clean(r.fs.text):find(name, 1, true), clean(r.fs.text))
          r.scripts.OnEnter(r); tips = tips + 1
          if match then assert(tip.item == r.itemID, "tooltip del juego")
          else assert(not tip.item and tip.lines[1] == name, "otro idioma: el nombre del addon, no el del cliente") end
        end
        lines = lines + #rows
        -- Los nombres de jefes y misiones, en el idioma del addon.
        local labels = {}
        for _, o in ipairs(shown("label")) do labels[#labels + 1] = clean(o.text) end
        local all = table.concat(labels, "\n")
        for _, g in ipairs(x.bosses) do assert(all:find(g[lg] or g.en, 1, true), x.key .. ": falta " .. (g[lg] or g.en)) end
      end
    end
  end

  -- Con una spec: el puesto de cada ítem en su lista y el filtro «solo lo de la lista BiS».
  ns.db().settings.lang = "es"; GetLocale = function() return "esMX" end
  local hit
  for _, x in ipairs(D.instances) do
    for _, g in ipairs(x.bosses) do
      for _, id in ipairs(g.items) do
        for _, b in ipairs(D.bis[id] or {}) do if b[3] == 0 and not hit then hit = { inst = x, id = id, spec = b[1], phase = b[2] } end end
      end
    end
  end
  assert(hit, "algún ítem de las instancias es BiS de alguien")
  B.cur.spec, X.cur.inst = hit.spec, hit.inst.key
  ns.refreshBis()
  local row
  for _, r in ipairs(shown("line")) do if r.itemID == hit.id then row = r end end
  assert(row and clean(row.tag.text):find("BiS en", 1, true), "marca el BiS de la spec: " .. (row and row.tag.text or "?"))
  local total = #shown("line")
  local chk = shown("lootOnly")[1]
  chk.scripts.OnClick(chk)
  assert(X.cur.only, "el filtro queda prendido")
  local inList = 0
  for _, r in ipairs(shown("line")) do
    inList = inList + 1
    assert(X.lootRank(r.itemID, hit.spec) and r.tag.text ~= "", "filtrado: solo los de la lista")
  end
  assert(inList >= 1 and inList < total, inList .. " de " .. total)
  ns.db().settings.lang = "en"; ns.refreshBis()
  for _, r in ipairs(shown("line")) do if r.itemID == hit.id then assert(clean(r.tag.text):find("BiS in", 1, true), r.tag.text) end end
  ns.db().settings.lang = "es"
  chk = shown("lootOnly")[1]; chk.scripts.OnClick(chk); assert(not X.cur.only)

  -- Sin los datos del botín la vista lo avisa, sin romper.
  local keep = ns.LOOT_TABLES
  ns.LOOT_TABLES = nil; ns.refreshBis()
  local warned = false
  for _, o in ipairs(shown("para")) do if o.text:find("LootTablesData", 1, true) then warned = true end end
  assert(warned, "sin datos: avisa")
  ns.LOOT_TABLES = keep
  B.cur.view = "bis"; w:Hide()
  WOW_PROJECT_ID, UnitClass, GetLocale, ns.say, GameTooltip = saveProj, saveClass, saveLoc, saveSay, saveTip
  ns.db().settings.lang = saveLang
  print(("Botín OK: %d instancias, %d ítems dibujados, %d tooltips"):format(#D.instances, lines, tips))
end

-- Profesiones (solo WoW Forever): las recetas de cada profesión por categoría, con colores según el nivel.
do
  local X, B, D = ns._tbc, ns._bis, ns.PROFESSIONS
  local saveProj, saveClass, saveLoc = WOW_PROJECT_ID, UnitClass, GetLocale
  local saveSay, saveLang, saveTip, saveRanks = ns.say, ns.db().settings.lang, GameTooltip, ns.myProfessionRanks
  ns.say = function() end
  WOW_PROJECT_ID = 18
  UnitClass = function() return "Sacerdote", "PRIEST" end
  local tip = {}
  GameTooltip = setmetatable({
    SetOwner = function() tip = { lines = {} } end,
    AddLine = function(_, t) assert(type(t) == "string" and t ~= "", "línea vacía en el tooltip"); tip.lines[#tip.lines + 1] = t end,
    SetItemByID = function(_, id) assert(type(id) == "number"); tip.item = id end,
  }, { __index = function() return function() end end })
  local function shown(kind)
    local out = {}
    for _, o in ipairs(X.pools[kind] or {}) do if o.shown then out[#out + 1] = o end end
    return out
  end
  local function clean(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")) end
  local function click(b) b.scripts.OnClick(b) end
  assert(D and #D.profs == 8, "las 8 profesiones")

  -- Las cuentas: colores como en el juego (aunque se aprenda ya amarilla), costo y monedas.
  assert(X.skillColor({ 100, 120, 140, 160 }, 99) == "none" and X.skillColor({ 100, 120, 140, 160 }, 100) == "orange"
    and X.skillColor({ 100, 120, 140, 160 }, 120) == "yellow" and X.skillColor({ 100, 120, 140, 160 }, 140) == "green"
    and X.skillColor({ 100, 120, 140, 160 }, 160) == "grey" and X.skillColor({ 205, 200, 212, 225 }, 205) == "yellow", "colores")
  assert(clean(X.money(12345)) == "1 23 45" and clean(X.money(0)) == "0" and clean(X.money(500)) == "5", clean(X.money(12345)))
  local priced, unknown
  for _, p in ipairs(D.profs) do for _, c in ipairs(p.cats) do for _, r in ipairs(c.recipes) do
    local sum, ok = 0, true
    for i = 1, #r[8], 2 do local it = D.items[r[8][i]]; if not it or not it[5] or r[8][i + 1] < 1 then ok = false else sum = sum + it[5] * r[8][i + 1] end end
    assert(X.recipeCost(r) == (ok and sum or nil), "costo de " .. r[2])
    if ok then priced = true end
    for i = 2, #r[8], 2 do if r[8][i] == 0 then unknown = r end end
  end end end
  assert(priced and unknown and X.recipeCost(unknown) == nil, "sin la cantidad de un material no hay costo")

  ns.myProfessionRanks = function() return {} end
  ns.db().settings.lang = "es"; GetLocale = function() return "esMX" end
  if B.window() then B.window():Hide() end
  SlashCmdList.REBIRTHTRACK("oficios")
  local w = B.window()
  assert(w.shown and B.cur.view == "profesiones" and w.tbcBody.shown, "/rt oficios abre las profesiones")
  assert(w.web.text:find("/tbc/profesiones?spec=", 1, true) and w.web.text:find("&p=alchemy", 1, true) and not w.web.text:find("&cat=", 1, true), "abre con todas las categorías (la web también): " .. w.web.text)
  assert(#shown("profBtn") == 8 and #shown("profCatBtn") == 1 and #shown("profUp") == 0, "8 profesiones, la categoría y sin filtro (no la tiene)")
  local notYours = false
  for _, o in ipairs(shown("label")) do if o.text:find("No tenés esta profesión", 1, true) then notYours = true end end
  assert(notYours, "avisa que no tiene la profesión")

  -- Cada profesión y cada categoría, en los dos idiomas y con el cliente en otro: todas las recetas, con su
  -- nombre en el idioma del addon y su tooltip.
  local rows, tips = 0, 0
  for _, lg in ipairs({ "es", "en" }) do
    ns.db().settings.lang = lg
    GetLocale = function() return "esMX" end
    local match = lg == "es"
    for _, p in ipairs(D.profs) do
      local btn
      for _, b in ipairs(shown("profBtn")) do if b.key == p.key then btn = b end end
      assert(btn, p.key); click(btn)
      assert(X.cur.prof == p.key and X.cur.cat == 0, "elegir otra profesión arranca con todas las categorías: " .. p.key .. " " .. tostring(X.cur.cat))
      -- Todas: cada receta de la profesión, con el nombre de cada categoría arriba de las suyas.
      local total, heads = 0, 0
      for _, c in ipairs(p.cats) do total = total + #c.recipes end
      assert(#shown("line") == total, p.key .. " todas: " .. #shown("line") .. " de " .. total)
      for _, o in ipairs(shown("label")) do for _, c in ipairs(p.cats) do if clean(o.text) == (c[lg] or c.en) then heads = heads + 1 end end end
      assert(heads >= #p.cats, p.key .. ": el título de cada categoría (" .. heads .. ")")
      local all = clean(shown("profCatBtn")[1].fs.text)
      assert(all:find((lg == "es" and "Categoría: Todas las categorías  " or "Category: All categories  ") .. total, 1, true), all)
      for ci, c in ipairs(p.cats) do
        click(shown("profCatBtn")[1])
        assert(#shown("profCat") == #p.cats + 1, "despliega «Todas» y las categorías")
        assert(clean(shown("profCat")[1].fs.text):find(lg == "es" and "Todas las categorías" or "All categories", 1, true), "«Todas» primero")
        click(shown("profCat")[ci + 1])
        assert(X.cur.cat == ci and #shown("profCat") == 0, "elegir una la cierra")
        assert(w.web.text:find("&p=" .. p.key .. "&cat=" .. (ci - 1), 1, true), w.web.text)
        local list = shown("line")
        assert(#list == #c.recipes, p.key .. "/" .. c.en .. ": " .. #list .. " de " .. #c.recipes)
        for i, r in ipairs(list) do
          local rec = c.recipes[i]
          local name = lg == "es" and (rec[3] or rec[2]) or rec[2]
          assert(r.recipe == rec[1] and clean(r.fs.text):find(name, 1, true), clean(r.fs.text))
          if rec[14] then assert(clean(r.fs.text):find(lg == "es" and (rec[14][2] or rec[14][1]) or rec[14][1], 1, true), "la descripción, en el idioma del addon: " .. rec[2]) end
          assert(clean(r.fs.text):find(lg == "es" and (rec[11] and "" or "Entrenador") or (rec[11] and "" or "Trainer"), 1, true), "cómo se aprende")
          r.scripts.OnEnter(r); tips = tips + 1
          if match and rec[6] then assert(tip.item == rec[6], "tooltip del juego")
          else assert(not tip.item and clean(tip.lines[1]) == name, "otro idioma: el nombre del addon: " .. tostring(tip.lines[1])) end
        end
        rows = rows + #list
        local cb = clean(shown("profCatBtn")[1].fs.text)
        assert(cb:find((lg == "es" and "Categoría: " or "Category: ") .. (c[lg] or c.en), 1, true), "la categoría elegida, en el idioma del addon: " .. cb)
      end
      -- Volver a «Todas» desde la lista.
      click(shown("profCatBtn")[1]); click(shown("profCat")[1])
      assert(X.cur.cat == 0 and #shown("line") == total and not w.web.text:find("&cat=", 1, true), "vuelve a todas")
    end
  end

  -- Con el nivel del personaje: el filtro de lo que todavía sube deja solo naranjas, amarillas y verdes.
  ns.db().settings.lang = "es"
  local alch = X.profByKey("alchemy")
  ns.myProfessionRanks = function() return { [alch.id] = 150 } end
  X.cur.prof, X.cur.cat, X.cur.up = "alchemy", 1, false
  local best, bi = 0, 1
  for i, c in ipairs(alch.cats) do
    local n = 0
    for _, r in ipairs(c.recipes) do local k = X.skillColor(r[5], 150); if k ~= "orange" and k ~= "yellow" and k ~= "green" then n = n + 1 end end
    if n > 0 and n < #c.recipes and #c.recipes > best then best, bi = #c.recipes, i end
  end
  X.cur.cat = bi; ns.refreshBis()
  local yours = false
  for _, o in ipairs(shown("label")) do if clean(o.text) == "Tu nivel: 150" then yours = true end end
  assert(yours and #shown("profUp") == 1, "muestra el nivel y el filtro")
  local total = #shown("line")
  click(shown("profUp")[1])
  assert(X.cur.up, "filtro prendido")
  local up = shown("line")
  assert(#up > 0 and #up < total, #up .. " de " .. total)
  local byId = {}
  for _, r in ipairs(alch.cats[bi].recipes) do byId[r[1]] = r end
  for _, r in ipairs(up) do local k = X.skillColor(byId[r.recipe][5], 150); assert(k == "orange" or k == "yellow" or k == "green", k) end
  click(shown("profUp")[1]); assert(not X.cur.up)

  -- Lo que se fabrica y es BiS de la spec elegida va marcado.
  local hit
  for _, p in ipairs(D.profs) do for ci, c in ipairs(p.cats) do for _, r in ipairs(c.recipes) do
    for _, b in ipairs(r[6] and D.bis[r[6]] or {}) do if b[3] == 0 and not hit then hit = { p = p.key, cat = ci, id = r[1], spec = b[1] } end end
  end end end
  assert(hit, "algo de lo que se fabrica es BiS")
  B.cur.spec, B.cur.auto, X.cur.prof, X.cur.cat = hit.spec, false, hit.p, hit.cat
  ns.refreshBis()
  local tagged
  for _, r in ipairs(shown("line")) do if r.recipe == hit.id then tagged = r end end
  assert(tagged and clean(tagged.tag.text):find("BiS", 1, true), "marca el BiS de la spec")

  -- En inglés, los textos fijos también.
  ns.db().settings.lang = "en"; ns.myProfessionRanks = function() return { [alch.id] = 150 } end
  X.cur.prof, X.cur.cat = "alchemy", 1; ns.refreshBis()
  local en = false
  for _, o in ipairs(shown("label")) do if clean(o.text) == "Your skill: 150" then en = true end end
  assert(en and clean(shown("profCatBtn")[1].fs.text):find("Category: ", 1, true) and clean(shown("profUp")[1].fs.text) == "Only what still gives me skill", "en inglés")
  ns.db().settings.lang = "es"

  -- Sin los datos la vista lo avisa, sin romper.
  local keep = ns.PROFESSIONS
  ns.PROFESSIONS = nil; ns.refreshBis()
  local warned = false
  for _, o in ipairs(shown("para")) do if o.text:find("ProfessionsData", 1, true) then warned = true end end
  assert(warned, "sin datos: avisa")
  ns.PROFESSIONS = keep
  B.cur.view = "bis"; w:Hide()
  WOW_PROJECT_ID, UnitClass, GetLocale, ns.say, GameTooltip, ns.myProfessionRanks = saveProj, saveClass, saveLoc, saveSay, saveTip, saveRanks
  ns.db().settings.lang = saveLang
  print(("Profesiones OK: %d profesiones, %d recetas dibujadas, %d tooltips"):format(#D.profs, rows, tips))
end

-- BiS con lo que llevás puesto: BiS, opción, fuera de la lista y vacío; anillos en cualquier lugar.
do
  local B, D = ns._bis, ns.BIS
  local saveProj, saveClass, saveLink, saveLang, saveInstant = WOW_PROJECT_ID, UnitClass, GetInventoryItemLink, ns.db().settings.lang, GetItemInfoInstant
  local saveTier, saveReal = B.state().tier, B.state().real
  WOW_PROJECT_ID = 18
  UnitClass = function() return "Sacerdote", "PRIEST" end
  ns.db().settings.lang = "es"
  local gear = {}
  GetInventoryItemLink = function(_, inv) local id = gear[inv]; return id and ("|cff1eff00|Hitem:" .. id .. "::::|h[Pieza " .. id .. "]|h|r") or nil end
  local sp
  for _, s in ipairs(D.specs) do if s.key == "shadow-priest" then sp = s end end
  local L = sp.real
  B.state().tier, B.state().real = "T0.5", true
  if B.window():IsShown() then B.window():Hide() end
  ns.openTbc("bis")
  B.cur.spec = "shadow-priest"
  -- Cabeza: una opción; cuello: el BiS; espalda: algo de afuera; muñecas: empata; manos: nada. Los anillos,
  -- cruzados (el BiS del 2 puesto en el 1) y un abalorio BiS del 2 puesto en el 1.
  gear = { [1] = L[1][3], [2] = L[2][1], [15] = 2589, [9] = L[6][2], [11] = L[12][1], [12] = L[11][2], [13] = L[14][1] }
  fire("PLAYER_EQUIPMENT_CHANGED", 1, false)
  local w = B.window()
  local function rowOf(slot) for _, r in ipairs(B.rows()) do if r.shown and r.slot == slot then return r end end end
  local function wornOf(slot) for _, r in ipairs(B.worns()) do if r.shown and r.slot == slot then return r end end end
  assert(rowOf("neck").worn.shown and rowOf("neck").tick.shown and not wornOf("neck"), "el BiS puesto: en su propia fila")
  assert(rowOf("neck").worn.fs.text:find("Lo tenés puesto", 1, true))
  local head = wornOf("head")
  assert(head.state == "opt" and not rowOf("head").worn.shown and head.name.text:find(B.item(L[1][3]).name, 1, true), "la opción, debajo del BiS")
  assert(head.tag.fs.text == tostring(L[1].d[3]) .. "%", "con lo que se pierde: " .. head.tag.fs.text)
  assert(wornOf("wrist").tag.fs.text == "Igual de bueno", wornOf("wrist").tag.fs.text)
  local back = wornOf("back")
  assert(back.state == "out" and back.tag.fs.text == "Fuera de la lista" and back.name.text:find("Pieza 2589", 1, true), "fuera de la lista, con el nombre del juego")
  assert(wornOf("hands").state == "none" and not wornOf("hands").icon.shown, "sin nada")
  assert(rowOf("finger 2").worn.shown and wornOf("finger 1").state == "opt", "anillos: cada uno donde mejor calza")
  assert(rowOf("trinket 2").worn.shown and wornOf("trinket 1").state == "none", "abalorios: igual")
  assert(w.summary.text:find("3 BiS puestas", 1, true) and w.summary.text:find("3 opciones", 1, true) and w.summary.text:find("11 por mejorar", 1, true), w.summary.text)
  local segs = 0; for _, t in ipairs(w.prog) do if t.shown then segs = segs + 1 end end
  assert(segs == 17 and w.progHot.shown, "un tramo por lugar: " .. segs)
  -- Desplegada, la que llevás queda marcada (y solo esa).
  local r = rowOf("head"); r.more.scripts.OnClick(r.more)
  local marked = 0
  for _, o in ipairs(B.subs()) do if o.shown and o.worn.shown then marked = marked + 1; assert(o.id == L[1][3]) end end
  assert(marked == 1, "marcada: " .. marked)
  r.more.scripts.OnClick(r.more)
  -- Cambiar de pieza la redibuja sola.
  gear[1] = L[1][1]; fire("PLAYER_EQUIPMENT_CHANGED", 1, false)
  assert(rowOf("head").worn.shown and not wornOf("head"), "te pusiste el BiS")
  assert(w.summary.text:find("4 BiS puestas", 1, true) and w.summary.text:find("2 opciones", 1, true), w.summary.text)
  -- Arma de dos manos: la izquierda no está «vacía».
  gear[16] = 2589
  GetItemInfoInstant = function() return 2589, "", "", "INVTYPE_2HWEAPON" end
  ns.refreshBis()
  assert(wornOf("off hand").cap.text == "Tu arma es de dos manos", wornOf("off hand").cap.text)
  -- En inglés.
  ns.db().settings.lang = "en"; ns.refreshBis()
  assert(rowOf("neck").worn.fs.text:find("Equipped", 1, true) and wornOf("hands").cap.text == "Nothing equipped in this slot")
  ns.db().settings.lang = "es"
  -- Sanadores: sin %, el número de opción.
  for _, s in ipairs(D.specs) do if s.key == "holy-priest" then gear[1] = s.real[1][3] end end
  B.cur.spec = "holy-priest"; ns.refreshBis()
  assert(wornOf("head").tag.fs.text == "Opción 2", wornOf("head").tag.fs.text)
  -- Otra clase: nada de lo tuyo.
  B.cur.spec = "arms-warrior"; ns.refreshBis()
  for _, o in ipairs(B.worns()) do assert(not o.shown, "otra clase: sin lo puesto") end
  for _, x in ipairs(B.rows()) do assert(not (x.shown and x.worn.shown)) end
  assert(not w.progHot.shown and not w.prog[1].shown, "ni la barra")
  -- Todas las specs con equipo, haciéndose pasar por su clase, en los tres tiers.
  for _, s in ipairs(D.specs) do
    UnitClass = function() return s.cls, s.cls:upper() end
    for _, t in ipairs({ "T0", "T0.5", "T1" }) do
      for _, real in ipairs({ true, false }) do
        B.state().tier, B.state().real = t, real
        B.cur.spec = s.key; ns.refreshBis()
        local n, m = 0, 0
        for _, x in ipairs(B.rows()) do if x.shown then n = n + 1; if x.worn.shown then m = m + 1 end end end
        for _, x in ipairs(B.worns()) do if x.shown then m = m + 1 end end
        assert(n > 0 and n == m, s.key .. ": cada lugar dice qué llevás: " .. n .. " / " .. m)
      end
    end
  end
  w:Hide()
  WOW_PROJECT_ID, UnitClass, GetInventoryItemLink, GetItemInfoInstant = saveProj, saveClass, saveLink, saveInstant
  ns.db().settings.lang = saveLang
  B.state().tier, B.state().real = saveTier, saveReal
  print("BiS con lo equipado OK")
end

-- El tooltip se redibuja varias veces por segundo (al comparar, tres a la vez): no puede releer los datos
-- compartidos, el historial ni los pedidos en cada uno, ni llamar a Show() si ya lo hace el juego. Y un
-- cambio tiene que verse en el acto.
do
  local db, S, L, R, B = ns.db(), ns.shared, ns._loot, ns._requests, ns._bis
  local keepProj, keepTDP, keepEnum, keepHist, keepShared, keepUp = WOW_PROJECT_ID, TooltipDataProcessor, Enum, RebirthTrackLootHistory, db.shared, ns._events.events
  WOW_PROJECT_ID = 18
  db.shared = {}
  ns._events.events = function() return { { id = 77, starts = time() + 3600, name = "X", instance = "X" } } end
  local hist = {}
  for i = 1, 600 do hist[i] = ("lh1;Jugador %d;%d;BiS;4/5;consejo;%d;1"):format(i, 18000 + i % 50, time() - i * 5000) end
  RebirthTrackLootHistory = { forever = hist }
  S.put("rs", "77|Player-1-1", "18001", { force = true })
  local cbs, shows = {}, 0
  TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) cbs[#cbs + 1] = fn end }
  Enum = { TooltipDataType = { Item = 0 } }
  B.resetHook(); B.hookTooltips()
  local tt = { AddLine = function() end, AddDoubleLine = function() end, Show = function() shows = shows + 1 end }
  local head = ns.BIS.specs[1].pre[1][1]
  local function draw() for _, id in ipairs({ head, 18001, 2589 }) do cbs[1](tt, { id = id }); L.tooltipLines(id); R.addLines(tt, id) end end
  draw()
  -- Cuántas líneas guardadas se interpretan: se cuentan los string.match/gmatch.
  local n, gm, m = 0, string.gmatch, string.match
  string.gmatch = function(...) n = n + 1; return gm(...) end
  string.match = function(...) n = n + 1; return m(...) end
  for _ = 1, 20 do draw() end
  string.gmatch, string.match = gm, m
  -- (quedan los repartos del consejo de esta noche, que son pocos y cambian en vivo; antes eran ~39.000)
  assert(n < 1000, "el tooltip relee los datos en cada redibujado: " .. n .. " búsquedas en 20")
  assert(shows == 0, "Show() lo llama el juego: " .. shows)
  -- Una reserva nueva y una que se saca se ven en el próximo redibujado.
  assert(#(L.tooltipLines(18049)) > 0 and not table.concat(L.tooltipLines(18049)):find("Reservado", 1, true), "sin reservas")
  S.put("rs", "77|Player-1-2", "18049", { force = true })
  assert(table.concat(L.tooltipLines(18049)):find("Reservado", 1, true), "la reserva nueva se ve al instante")
  S.put("rs", "77|Player-1-1", "", { force = true })
  assert(not table.concat(L.tooltipLines(18001)):find("Reservado", 1, true), "la que se sacó desaparece")
  WOW_PROJECT_ID, TooltipDataProcessor, Enum, RebirthTrackLootHistory, db.shared, ns._events.events = keepProj, keepTDP, keepEnum, keepHist, keepShared, keepUp
  B.resetHook(); B.resetTipCache()
  print("tooltip liviano OK (" .. n .. " búsquedas en 20 redibujados)")
end

-- Mayús+clic en cualquier cosa de TBC o del BiS: su enlace al chat (ítems, talentos, hechizos de la
-- rotación, recetas y misiones de la sintonización); sin Mayús, el clic hace lo de siempre.
do
  local B, X = ns._bis, ns._tbc
  local function shown(kind)
    local out = {}
    for _, o in ipairs(X.pools[kind] or {}) do if o.shown then out[#out + 1] = o end end
    return out
  end
  local sent, shift = {}, false
  local keep = { ChatEdit_InsertLink, IsModifiedClick, GetItemInfo, GetSpellLink, C_QuestLog, ChatFrame_OpenChat, C_Item, GetLocale, WOW_PROJECT_ID, UnitClass, ns.say, GameTooltip, ns.myProfessionRanks }
  WOW_PROJECT_ID, ns.say = 18, function() end
  UnitClass = function() return "Sacerdote", "PRIEST" end
  ns.myProfessionRanks = function() return {} end
  GameTooltip = setmetatable({}, { __index = function() return function() end end })
  C_Item = nil
  ChatEdit_InsertLink = function(l) sent[#sent + 1] = l; return true end
  IsModifiedClick = function(k) return k == "CHATLINK" and shift end
  GetItemInfo = function(id) id = tonumber(id); return "Ítem " .. id, "|cffa335ee|Hitem:" .. id .. "::::::::60:::::|h[Ítem " .. id .. "]|h|r" end
  GetSpellLink = function(id) return "|cff71d5ff|Hspell:" .. id .. "|h[Hechizo " .. id .. "]|h|r" end
  C_QuestLog = { GetTitleForQuestID = function(id) return id == 4182 and "Dragonkin Menace" or nil end }
  local function shiftClick(o, which)
    shift = true; local before = #sent
    if which == "box" then o.box.scripts.OnClick(o.box) else o.scripts.OnClick(o) end
    shift = false
    return #sent > before and sent[#sent] or nil
  end
  ns.db().settings.lang = "es"; GetLocale = function() return "esMX" end
  B.cur.spec, B.cur.auto = "shadow-priest", false
  local n = {}
  -- Talentos: el orden y las celdas del árbol (sin Mayús, la celda se elige como siempre).
  ns.openTbc("talentos", true)
  -- El orden de talentos está en las builds para subir de nivel (fuego: la 3).
  B.cur.spec, B.cur.auto = "fire-mage", false; ns.refreshBis()
  X.cur.build = 3; ns.refreshBis()
  local r = shown("line")[1]
  assert(r and r.share and r.share[1] == "spell", "fila del orden de talentos")
  assert(shiftClick(r):find("|Hspell:" .. r.share[2] .. "|h", 1, true), "talento al chat")
  assert(shiftClick(r, "box"):find("|Hspell:", 1, true), "también desde el ícono")
  local cell
  for _, f in ipairs(shown("tree")) do for _, c in ipairs(f.cells) do if c.shown and c.talent and c.talent.id then cell = c end end end
  assert(cell, "una celda con talento")
  assert(shiftClick(cell):find("|Hspell:" .. cell.talent.id .. "|h", 1, true), "celda del árbol al chat")
  local before = #sent
  cell.scripts.OnClick(cell)
  assert(#sent == before and X.cur.sel == cell.index, "sin Mayús elige el talento y no manda nada")
  n.talent = true
  -- Rotación: los pasos con hechizo y los consumibles.
  B.cur.spec = "shadow-priest"
  ns.openTbc("rotacion", true)
  for _, o in ipairs(shown("line")) do
    if o.share and o.share[1] == "spell" and not n.spell then n.spell = assert(shiftClick(o):find("|Hspell:" .. o.share[2] .. "|h", 1, true), "paso al chat") end
    if o.itemID and not n.cons then n.cons = assert(shiftClick(o):find("|Hitem:" .. o.itemID .. ":", 1, true), "consumible al chat") end
  end
  -- Botín.
  ns.openTbc("botin", true)
  for _, o in ipairs(shown("line")) do
    if o.itemID and not n.loot then n.loot = assert(shiftClick(o):find("|Hitem:" .. o.itemID .. ":", 1, true), "botín al chat") end
  end
  -- Profesiones: el ítem que fabrica o, si no fabrica nada (encantamientos), la receta.
  ns.openTbc("profesiones", true)
  X.cur.prof, X.cur.cat = "enchanting", 0; ns.refreshBis()
  for _, o in ipairs(shown("line")) do
    if o.itemID and not n.craft then n.craft = assert(shiftClick(o):find("|Hitem:" .. o.itemID .. ":", 1, true), "lo que fabrica al chat") end
    if not o.itemID and o.recipe and not n.recipe then n.recipe = assert(shiftClick(o):find("|Hspell:" .. o.recipe .. "|h", 1, true), "la receta al chat") end
  end
  -- Sintonización: la misión de cada paso, con el nombre del cliente si lo sabe y si no el del addon.
  ns.openTbc("attune", true)
  local steps = shown("line")
  local l1 = shiftClick(steps[1])
  assert(l1 == "|cffffff00|Hquest:4182:-1|h[Dragonkin Menace]|h|r", tostring(l1))
  local l2 = shiftClick(steps[2])
  assert(l2 and l2:find("|Hquest:4183:-1|h[Los verdaderos maestros]|h", 1, true), "sin el nombre del cliente, el del paso: " .. tostring(l2))
  n.quest = true
  -- BiS: la fila y el ícono.
  ns.openTbc("bis", true)
  local row
  for _, x in ipairs(B.rows()) do if x.shown and x.icon.id then row = x; break end end
  shift = true; local b0 = #sent; row.scripts.OnClick(row); row.icon.scripts.OnClick(row.icon); shift = false
  assert(#sent == b0 + 2 and sent[#sent]:find("|Hitem:" .. row.icon.id .. ":", 1, true), "BiS al chat")
  n.bis = true
  -- Sin la caja del chat abierta, la abre con el enlace.
  local opened
  ChatEdit_InsertLink = function() return false end
  ChatFrame_OpenChat = function(l) opened = l end
  shiftClick(row)
  assert(opened and opened:find("|Hitem:", 1, true), "abre el chat con el enlace")
  for _, k in ipairs({ "talent", "spell", "cons", "loot", "craft", "recipe", "quest", "bis" }) do assert(n[k], "faltó probar: " .. k) end
  B.cur.view = "bis"; if B.window() then B.window():Hide() end
  ChatEdit_InsertLink, IsModifiedClick, GetItemInfo, GetSpellLink, C_QuestLog, ChatFrame_OpenChat, C_Item, GetLocale, WOW_PROJECT_ID, UnitClass, ns.say, GameTooltip, ns.myProfessionRanks = table.unpack(keep, 1, 13)
  print("enlaces al chat OK (" .. #sent .. " enlaces)")
end

-- Armado de raid (WoW Forever): la banda de verdad por subgrupo, la spec de cada uno (la tuya, la elegida
-- arriba; la de los demás con clic, guardada) y qué buffs y debuffs hay, con lo dudoso como «puede ser».
do
  local B, X, D = ns._bis, ns._tbc, ns.RAID_COMP
  local function shown(kind)
    local out = {}
    for _, o in ipairs(X.pools[kind] or {}) do if o.shown then out[#out + 1] = o end end
    return out
  end
  local function clean(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T[^|]*|t ", "")) end
  local keep = { WOW_PROJECT_ID, UnitClass, ns.say, GameTooltip, GetLocale, IsInRaid, GetNumGroupMembers, GetRaidRosterInfo, Ambiguate, IsModifiedClick, ChatEdit_InsertLink, GetSpellLink, ns.db().settings.lang }
  WOW_PROJECT_ID, ns.say = 18, function() end
  UnitClass = function() return "Sacerdote", "PRIEST" end
  local tip = {}
  GameTooltip = setmetatable({
    SetOwner = function() tip = { lines = {} } end,
    AddLine = function(_, t) tip.lines[#tip.lines + 1] = t end,
    SetSpellByID = function(_, id) tip.spell = id end,
  }, { __index = function() return function() end end })
  ns.db().settings.lang = "es"; GetLocale = function() return "enUS" end
  ns.db().compSpecs = nil
  -- La banda: yo (sacerdote) y un guerrero en el 1; paladín, chamán y brujo en el 2; un druida en el 4.
  local raid = {
    { "Roguebash", 1, "PRIEST" }, { "Gruñon-Otroreino", 1, "WARRIOR" },
    { "Luzia", 2, "PALADIN" }, { "Totemo", 2, "SHAMAN" }, { "Pactito", 2, "WARLOCK" }, { "Osito", 4, "DRUID" },
  }
  IsInRaid = function() return true end
  GetNumGroupMembers = function() return #raid end
  GetRaidRosterInfo = function(i) local r = raid[i]; if r then return r[1], 0, r[2], 60, "x", r[3] end end
  Ambiguate = function(n) return (n:gsub("%-.*$", "")) end
  if B.window() then B.window():Hide() end
  SlashCmdList.REBIRTHTRACK("armado")
  local w = B.window()
  assert(w.shown and B.cur.view == "armado", "/rt armado abre el armado")
  B.cur.spec, B.cur.auto = "shadow-priest", false; ns.refreshBis()
  local heads = {}
  for _, h in ipairs(shown("compHead")) do heads[#heads + 1] = h.text end
  assert(table.concat(heads, ",") == "Grupo 1,Grupo 2,Grupo 4", table.concat(heads, ","))
  local mem = shown("compMem")
  assert(#mem == 6, "un botón por jugador")
  local function btn(n) for _, b in ipairs(shown("compMem")) do if b.who == n then return b end end end
  assert(clean(btn("Roguebash").fs.text):find("Roguebash  Sombra", 1, true) and btn("Roguebash").kind == "sel", "yo, con la spec de arriba: " .. clean(btn("Roguebash").fs.text))
  assert(clean(btn("Gruñon-Otroreino").fs.text) == "Gruñon  ¿spec?", "nombre corto y sin spec: " .. clean(btn("Gruñon-Otroreino").fs.text))
  local function rowOf(es) for _, r in ipairs(shown("line")) do if clean(r.fs.text):find(es, 1, true) == 1 then return r end end end
  local function tagOf(es) return clean(rowOf(es).tag.text) end
  -- Sin specs elegidas: lo de toda la clase cuenta; lo de una sola spec, «puede ser»; lo que nadie da, falta.
  assert(tagOf("Grito de batalla") == "1", "todos los guerreros: " .. tagOf("Grito de batalla"))
  assert(tagOf("Pacto de sangre") == "puede ser", "solo Demonología: " .. tagOf("Pacto de sangre"))
  assert(tagOf("Intelecto Arcano") == "Falta" and rowOf("Intelecto Arcano").tag.text:find(ns.ui.HEX.red, 1, true), "sin mago, falta en rojo")
  assert(tagOf("Inspiración oscura") == "1  grupo 1", "mi spec cuenta, en mi grupo: " .. tagOf("Inspiración oscura"))
  assert(tagOf("Tótem Fuente de maná") == "1  grupo 2", "buff de grupo: en qué grupo está: " .. tagOf("Tótem Fuente de maná"))
  -- Elegir specs con clic: Armas → Furia → Protección → sin spec; queda guardado por nombre.
  local g = btn("Gruñon-Otroreino")
  g.scripts.OnClick(g); assert(ns.db().compSpecs["Gruñon-Otroreino"] == "arms-warrior")
  g = btn("Gruñon-Otroreino"); g.scripts.OnClick(g); assert(ns.db().compSpecs["Gruñon-Otroreino"] == "fury-warrior")
  g = btn("Gruñon-Otroreino"); g.scripts.OnClick(g); assert(ns.db().compSpecs["Gruñon-Otroreino"] == "protection-warrior")
  g = btn("Gruñon-Otroreino"); g.scripts.OnClick(g); assert(ns.db().compSpecs["Gruñon-Otroreino"] == nil, "y vuelve a sin spec")
  local me = btn("Roguebash"); me.scripts.OnClick(me)
  assert(not (ns.db().compSpecs or {})["Roguebash"], "la mía no se cambia con clic (es la de arriba)")
  ns.db().compSpecs = { Pactito = "demonology-warlock", Osito = "feral-tank-druid", ["Gruñon-Otroreino"] = "fury-warrior" }
  ns.refreshBis()
  assert(tagOf("Pacto de sangre") == "1  grupo 2", "con Demonología, seguro: " .. tagOf("Pacto de sangre"))
  assert(tagOf("Líder de la manada") == "1", "feral tanque da Líder de la manada: " .. tagOf("Líder de la manada"))
  assert(tagOf("Forma de lechúcico lunar"):find("Falta", 1, true) and not rowOf("Forma de lechúcico lunar").tag.text:find(ns.ui.HEX.red, 1, true), "falta, pero su fila ya está cubierta: sin rojo")
  -- El enlace a la web arma el mismo código que /tbc/armado.
  local idx = {}
  for i, k in ipairs(D.specs) do idx[k] = i end
  local function c(k) return ("%02d"):format(k and idx[k] or 0) end
  want = c("shadow-priest") .. c("fury-warrior") .. "000000" .. "00" .. "00" .. c("demonology-warlock") .. "0000" .. "0000000000" .. c("feral-tank-druid") .. "00000000"
  assert(w.web.text:find("/tbc/armado?", 1, true) and w.web.text:find("&c=" .. want, 1, true), w.web.text .. " ≠ " .. want)
  -- Tooltip: con el cliente en otro idioma, el texto del addon; Mayús+clic, el hechizo al chat.
  local bs = rowOf("Grito de batalla")
  bs.scripts.OnEnter(bs)
  assert(tip.lines[1] == "Grito de batalla" and table.concat(tip.lines, "\n"):find("139 p.", 1, true) and table.concat(tip.lines, "\n"):find("Lo dan: ", 1, true), table.concat(tip.lines, " | "))
  local sent
  IsModifiedClick = function() return true end
  ChatEdit_InsertLink = function(l) sent = l; return true end
  GetSpellLink = function(id) return "|Hspell:" .. id .. "|h[x]|h" end
  bs.scripts.OnClick(bs)
  assert(sent == "|Hspell:" .. bs.share[2] .. "|h[x]|h", "buff al chat")
  IsModifiedClick = function() return false end
  -- Cambia la banda: se redibuja sola.
  raid[#raid + 1] = { "Magito", 4, "MAGE" }
  fire("GROUP_ROSTER_UPDATE")
  assert(#shown("compMem") == 7 and tagOf("Intelecto Arcano") == "1", "entró un mago: " .. tagOf("Intelecto Arcano"))
  -- En inglés.
  ns.db().settings.lang = "en"; ns.refreshBis()
  assert(shown("compHead")[1].text == "Group 1" and tagOf("Arcane Intellect") == "1" and tagOf("Moonkin Form"):find("Missing", 1, true), "en inglés")
  ns.db().settings.lang = "es"
  -- Solo, sin grupo: se ve solo uno mismo, con el aviso.
  IsInRaid = function() return false end
  GetNumGroupMembers = function() return 0 end
  ns.refreshBis()
  local solo = false
  for _, o in ipairs(shown("para")) do if o.text:find("No estás en un grupo", 1, true) then solo = true end end
  assert(#shown("compMem") == 1 and solo and w.web.text:find("&c=" .. c("shadow-priest") .. "00000000", 1, true), "solo: " .. w.web.text)
  -- Sin los datos, avisa.
  local keepD = ns.RAID_COMP
  ns.RAID_COMP = nil; ns.refreshBis()
  local warned = false
  for _, o in ipairs(shown("para")) do if o.text:find("RaidCompData", 1, true) then warned = true end end
  assert(warned, "sin datos: avisa")
  ns.RAID_COMP = keepD
  B.cur.view = "bis"; w:Hide()
  ns.db().compSpecs = nil
  WOW_PROJECT_ID, UnitClass, ns.say, GameTooltip, GetLocale, IsInRaid, GetNumGroupMembers, GetRaidRosterInfo, Ambiguate, IsModifiedClick, ChatEdit_InsertLink, GetSpellLink = table.unpack(keep, 1, 12)
  ns.db().settings.lang = keep[13]
  print("Armado de raid OK")
end

-- ── Ventana única, guía de jefes, voz y ajustes ─────────────────────────────────────────
do
  assert(loadfile("RebirthTrack/Records.lua"))("RebirthTrack", ns)
assert(loadfile("RebirthTrack/Perf.lua"))("RebirthTrack", ns)
  for _, f in ipairs({ "BossScenes", "BossGuides", "Bosses" }) do assert(loadfile("RebirthTrack/" .. f .. ".lua"))("RebirthTrack", ns) end
  assert(loadfile("RebirthTrack/Settings.lua"))("RebirthTrack", ns)
  local S, V, B = ns.shell, ns.voice, ns._bosses
  local combat, said, stopped = false, {}, 0
  InCombatLockdown = function() return combat end
  local later = {}
  local oldAfter = C_Timer.After
  C_Timer.After = function(t, fn) later[#later + 1] = fn end
  ns.db().settings.lang = "es"
  assert(ns.ui.upper("elaboración · niño") == "ELABORACIÓN · NIÑO", "mayúsculas con acentos")

  -- Voz: sin voces no habla; solo usa una del idioma del addon; en combate se calla.
  Enum = Enum or {}; Enum.VoiceTtsDestination = nil
  C_VoiceChat = { GetTtsVoices = function() return { { voiceID = 0, name = "Microsoft David - English (United States)" } } end,
    SpeakText = function(id, text) said[#said + 1] = { id, text } end, StopSpeakingText = function() stopped = stopped + 1 end }
  assert(V.mode() == nil and not V.say("a", "hola"), "castellano con voz inglesa: no")
  C_VoiceChat.GetTtsVoices = function() return { { voiceID = 0, name = "Microsoft David - English (United States)" }, { voiceID = 3, name = "Microsoft Sabina - Spanish (Mexico)" } } end
  assert(V.mode() == "tts" and V.name():find("Sabina") and V.say("a", "hola") and said[1][1] == 3)
  V.say("b", "después", true); assert(#said == 1, "la segunda espera"); later[#later](); assert(#said == 2 and said[2][2] == "después")
  combat = true; assert(not V.say("c", "no") and #said == 2, "callada en combate"); combat = false
  local played
  PlaySoundFile = function(f, ch) played = f .. "|" .. ch; return true, 9 end
  assert(RebirthTrack_AddVoice({ id = "prueba", name = "Narrador", lang = "es", path = "X\\", clips = { ["onyxia-1-1"] = 7 } }))
  assert(V.mode() == "pack" and V.length("onyxia-1-1", "x") == 7 and V.say("onyxia-1-1", "x") and played == "X\\onyxia-1-1.ogg|Dialog")
  V.say("otra", "frase que no está grabada"); assert(said[#said][2] == "frase que no está grabada", "lo que no trae el paquete, con la voz del juego")
  V.cfg().mode = "off"; assert(not V.say("a", "x")); V.cfg().mode = nil

  -- Guía de jefes: todas las peleas y fases, en los dos idiomas, dibujan sin salirse del plano y entran en su lugar.
  local function len(t) return #t:gsub("[\128-\191]", "") end
  for _, lg in ipairs({ "es", "en" }) do
    ns.db().settings.lang = lg
    for _, f in ipairs(B.fights) do for ph, p in ipairs(f.phases) do
      local where = ("%s %d %s"):format(f.key, ph, lg)
      ns.openBosses(f.key, ph)
      local w = B.win()
      assert(S.isOpen() and S.current() == "boss" and B.clock.step == 1 and B.cur.phase == ph and B.cur.boss == f.en, where)
      assert(len(p[lg][1]) <= 40, where .. ": título largo")
      for i, b in ipairs(w.tabsB) do assert((b.shown ~= false) == (f.phases[i] ~= nil), where .. ": pestañas") end
      for n = 1, 3 do
        B.startStep(n)
        assert(len(w.caption.text) > 10 and len(w.caption.text) <= 100 and B.clock.dur >= 5, where .. ": " .. w.caption.text)
        assert(len(p[lg][n + 1][1]) <= 20, where .. ": " .. p[lg][n + 1][1])
        for t = 0, 1, .1 do B.clock.t = B.clock.dur * t; B.draw() end
      end
      for _, o in ipairs(p.draw) do
        if o.move then for k = 2, #o.move do assert(o.move[k][1] >= o.move[k - 1][1], where .. ": recorrido desordenado") end end
        if o.show then for k = 2, #o.show do assert(o.show[k][1] >= o.show[k - 1][1], where .. ": aparición desordenada") end end
        for q = 0, 100, 2 do
          local dx, dy = 0, 0
          if o.move then dx, dy = B.at(o.move, q) end
          if o.cls then assert(o.x + dx > 10 and o.x + dx < 696 and o.y + dy > 10 and o.y + dy < 272, ("%s: %s se sale en %d"):format(where, o.cls, q)) end
        end
      end
      for _, c in ipairs(w.cards) do assert(len(c.text.text) > 10 and len(c.text.text) <= 150, where .. ": " .. c.text.text) end
    end end
  end
  assert(#B.fights == 23, "Onyxia, 9 del Túmulo y 13 de Hyjal")
  -- Todo jefe de las tres bandas de Forever tiene guía, con su enlace.
  for _, x in ipairs(ns.LOOT_TABLES.instances) do
    if x.key == "barrow-deeps" or x.key == "hyjal-summit" or x.key == "onyxia-s-lair" then
      for _, b in ipairs(x.bosses) do if b.en ~= "Trash" and b.en ~= "Unknown" then
        local found
        for _, f in ipairs(B.fights) do if f.inst == x.key and f.en == b.en then found = f end end
        assert(found and found.video:find("^https://wowfguides%.com/[%w%-/]+/$"), "sin guía: " .. b.en)
      end end
    end
  end
  ns.openBosses("onyxia", 1)
  ns.db().settings.lang = "es"
  assert(B.win().source.rows[1].url.text == "https://wowfguides.com/onyxias-lair/" and B.win().source.rows[2].url.text:find("wowtbc.gg/warcraftforever/loot-tables/raids/onyxia-s-lair/", 1, true) and B.win().source.rows[3].url.text:find("^https://rebirthknights.fun/"))
  for _, r in ipairs(B.win().items) do if r.shown then r.scripts.OnClick(r); assert(B.win().guide.shown == (r.inst == "onyxia-s-lair" or r.inst == "barrow-deeps" or r.inst == "hyjal-summit"), r.boss) end end
  -- Lo que pide el líder se abre aparte y nunca en combate.
  S.open("home"); B.win():Hide()
  combat = true; ns.bossFromRaid("onyxia;2"); assert(not B.win().shown); combat = false
  ns.bossFromRaid("onyxia;2"); assert(B.win().shown and not B.win().rtDocked and B.cur.phase == 2 and S.current() == "home", "suelta")
  B.win():Hide()

  -- Encuentros, Jugadores y Entregas.
  local R, d = ns._records, ns.db()
  local keepS, keepL, keepC = d.sessions, RebirthTrackLootHistory, RebirthTrackCouncil
  assert(R.same("Velka Grimtide-Reino", "velka grimtide") and R.same("Velka", "Velka Grimtide") and not R.same("Velka Grimtide", "Velka Ashford"), "nombre y apellido")
  local function texts(w) local o = {}; for _, l in pairs(w.pool) do for _, f in ipairs(l) do if f.shown ~= false then
    if type(f.text) == "string" then o[#o + 1] = f.text end; for _, c in pairs(f.cells or {}) do o[#o + 1] = tostring(c.text) end; if f.v then o[#o + 1] = tostring(f.v.text) end end end end return table.concat(o, "\n") end
  d.sessions = {}; ns.openEncounters()
  local ew = R.wins(); assert(S.current() == "encounters" and texts(ew):find("Todavía no se registró", 1, true), "sin bandas")
  d.sessions = { { instance = { name = "Guarida de Onyxia" }, startedAt = 1000, endedAt = 4700, roster = { a = { name = "Velka Grimtide", class = "ROGUE" }, b = { name = "Orlan Mistvale", class = "PRIEST" } },
    encounters = { { name = "Onyxia", start = 2000, finish = 2185 }, { name = "Onyxia", start = 3000, finish = 3400, kill = true }, { name = "Onyxia", start = 4600 } } } }
  ns.refreshRecords()
  local tx = texts(ew)
  assert(tx:find("1 h 01 min", 1, true) and tx:find("6:40", 1, true) and tx:find("3:05", 1, true) and tx:find("3 intentos  ·  mejor 6:40", 1, true) and tx:find("Muerto", 1, true) and tx:find("Sin terminar", 1, true) and tx:find("Velka Grimtide", 1, true), tx)
  if ns._loot then
    RebirthTrackLootHistory = { forever = { "lh1;Velka Grimtide;18205;BiS;;consejo;3000;1", "lh1;Velka Grimtide;18422;Mejora menor;;consejo;2000;0" } }
    RebirthTrackLootHistory.retail, RebirthTrackLootHistory.era, RebirthTrackLootHistory.anniversary, RebirthTrackLootHistory.classic = RebirthTrackLootHistory.forever, RebirthTrackLootHistory.forever, RebirthTrackLootHistory.forever, RebirthTrackLootHistory.forever
    local got, lost, raids = R.profile("Velka Grimtide")
    assert(#got == 1 and got[1].item == 18205 and #lost == 1 and raids == 1, #got .. "/" .. #lost .. "/" .. raids)
    ns.openPlayers("Velka Grimtide")
    local _, pw = R.wins(); assert(S.current() == "players" and texts(pw):find("Velka Grimtide", 1, true) and texts(pw):find("Fueron para otro", 1, true), texts(pw))
    -- Quien no es de la guild también tiene clase: sale de la banda guardada.
    ns.ui.forgetNames(); assert(ns.ui.classOf("Orlan Mistvale") == "PRIEST", tostring(ns.ui.classOf("Orlan Mistvale")))
  end
  -- Datos con solo el nombre: se muestran con apellido; si hay dos iguales manda el GUID y, sin él, no se inventa.
  if ns._loot then
    local U, keepU, keepG, keepR, keepL = ns.ui, GetUnitName, GetGuildRosterInfo, ns._rolls, RebirthTrackLootHistory
    local keepN = GetNumGuildMembers
    local G = { { "Velka Grimtide-Reino", "g1", "ROGUE" }, { "Orlan Mistvale", "g2", "PRIEST" }, { "Orlan Ashford", "g3", "MAGE" } }
    GetUnitName = function() return "Tolva Emberfall" end
    GetNumGuildMembers = function() return #G end
    GetGuildRosterInfo = function(i) local m = G[i]; return m[1], "", 3, 60, "", "", "", "", true, 0, m[3], 0, 0, false, false, 0, m[2] end
    U.forgetNames()
    assert(U.fullName("Velka") == "Velka Grimtide" and U.fullName("velka grimtide") == "Velka Grimtide", U.fullName("Velka"))
    assert(U.fullName("Orlan") == "Orlan" and U.fullName("Orlan", "g3") == "Orlan Ashford", "dos con el mismo nombre")
    local line = "lh1;Velka Grimtide;18205;;;roll;%d;1"
    local h = { line:format(5000), line:format(5000 + 200000) }
    RebirthTrackLootHistory = { forever = h, retail = h, era = h, anniversary = h, classic = h }
    ns._rolls = { log = function() return { { item = 18205, done = true, at = 4000 }, { item = 18205, done = true, at = 4100 } } end, winners = function() return { "Velka" } end }
    local got = R.profile("Velka Grimtide")
    assert(#got == 3, "la tirada que ya trajo el sitio no se repite y la otra copia queda: " .. #got)
    d.sessions = { { instance = { name = "x" }, startedAt = 1, roster = { g3 = { name = "Orlan", class = "MAGE" }, g1 = { name = "Velka", class = "ROGUE" } } } }
    local names = {}
    for _, p in ipairs(R.people()) do names[#names + 1] = p.name end
    names = table.concat(names, ",")
    assert(names:find("Orlan Ashford", 1, true) and names:find("Velka Grimtide", 1, true) and not (names .. ","):find("Velka,", 1, true), names)
    GetUnitName, GetGuildRosterInfo, GetNumGuildMembers, ns._rolls, RebirthTrackLootHistory = keepU, keepG, keepN, keepR, keepL
    U.forgetNames()
  end
  -- Asistencia: el sitio manda «Nombre-Apellido» (sin acentos) y el juego da «Nombre Apellido».
  RebirthTrackCouncil = { at = 987654, players = { "x" } }
  for _, g in ipairs({ "retail", "era", "anniversary", "classic", "forever" }) do RebirthTrackCouncil.players[g] = { "Velka-Grimtide;knight;7;3", "Nuez-Lu;recruit;2;0" } end
  assert(ns.councilWeb("Velka Grimtide").attended == 7 and ns.councilWeb("Nuez Lú").attended == 2 and not ns.councilWeb("Velka Ashford"), "asistencia con apellido")
  -- Rendimiento: lo que deja la app en Combat.lua.
  local pf = ns.perf
  assert(not pf.has() and not pf.of("Velka Grimtide") and not pf.merit("Velka Grimtide"), "sin la app no hay puntajes")
  local keepD = d.sessions
  d.sessions = { { instance = { name = "Guarida de Onyxia" }, startedAt = 900, endedAt = 4700, roster = {}, encounters = { { id = 1084, name = "Onyxia", start = 3002, finish = 3400, kill = true } } } }
  RebirthTrackCombat = { v = 1, players = { "Velka Grimtide;d;2;1;80;90;100;40;70", "Orlan Mistvale;h;1;1;95;100;90;-1;100", "roto" }, fights = {
    { "3000;1084;Onyxia;Guarida de Onyxia;40;400;1;1;200;1500,500;700,300", "Velka Grimtide;d;400000;0;9000;3000;1;380;360;2;0;80;90;100;40;70", "Orlan Mistvale;h;100;200000;5000;0;0;400;390;0;5;95;100;90;-1;100" },
    { "2000;672;Ragnaros;Núcleo de Magma;40;45;0;0", "Velka Grimtide;;1000;0;900;0;1;30;20;0;0;-1;-1;-1;-1;-1" } } }
  local v = pf.of("Velka Grimtide-Reino")
  assert(pf.has() and #pf.data().players == 2 and v.score == 80 and v.avo == 40 and pf.of("Orlan Mistvale").avo == nil)
  assert(math.abs(pf.merit("Velka Grimtide") - 92) < 1e-9 and not pf.merit("Orlan Mistvale"), "60 % asistencia (7 de 7) + 40 % rendimiento; sin asistencia no hay mérito")
  local lost, sum = pf.lost(v), 0
  for _, x in ipairs(lost) do sum = sum + x[3] end
  assert(#lost == 4 and lost[1][1] == "out" and math.abs(lost[1][3] - 5) < 1e-9 and math.abs(sum - 18.5) < 1e-9, sum)
  assert(#pf.lost(pf.of("Orlan Mistvale")) == 3, "sin lista de daño evitable esa parte no cuenta")
  assert(#pf.fightsOf("Velka Grimtide") == 2 and #pf.fightsOf("Velka Grimtide", 1) == 1)
  assert(pf.match({ id = 1084, start = 3002 }) == pf.data().fights[1] and not pf.match({ id = 1084, start = 3100 }) and not pf.match({ id = 672, start = 3000 }), "misma pelea")
  -- La que el addon no anotó aparece igual, y la que sí no se repite.
  local ss = R.allSessions(); assert(#ss == 2 and ss[2].fromLog and ss[2].instance.name == "Núcleo de Magma" and #ss[2].encounters == 1 and ss[2].roster["Velka Grimtide"], #ss)
  ns.openPlayers("Velka Grimtide")
  local _, pw2 = R.wins(); local pt = texts(pw2)
  assert(pt:find("Dónde pierde puntos", 1, true) and pt:find("-5,0 puntos", 1, true) and pt:find("Últimos jefes", 1, true) and pt:find("pesa 50 %", 1, true) and pt:find("92", 1, true), pt)
  local function tabOf(w, k) for _, b in ipairs(w.pool.tab) do if b.shown ~= false and b.key == k then b.scripts.OnClick(b); return true end end end
  assert(tabOf(pw2, "fights") and texts(pw2):find("1000/s", 1, true) and texts(pw2):find("Ragnaros", 1, true), texts(pw2))
  assert(tabOf(pw2, "raids") and tabOf(pw2, "loot") and texts(pw2):find("Recibió", 1, true) and tabOf(pw2, "sum"), "pestañas del jugador")
  ns.openEncounters()
  for _, b in ipairs(ew.items) do if b.shown ~= false and b.text == "Guarida de Onyxia" then b.scripts.OnClick(b) end end
  -- La pelea con registro se abre desde su intento, con el gráfico y la tabla.
  local fr; for _, r in ipairs(ew.pool.pull) do if r.shown ~= false and r.scripts.OnClick then fr = r end end
  fr.scripts.OnClick(fr); R.metric("mDamage"); assert(ew.back.shown ~= false and texts(ew):find("400,0 k", 1, true) and texts(ew):find("pico 1500  ·  promedio 1000", 1, true) and texts(ew):find("Velka Grimtide", 1, true), texts(ew))
  R.metric("mHeal"); assert(texts(ew):find("pico 700  ·  promedio 500", 1, true), "gráfico de sanación")
  for _, m in ipairs({ "mTaken", "mDeaths", "mUtil", "mScore" }) do R.metric(m); assert(texts(ew):find("Velka Grimtide", 1, true) and texts(ew):find("Orlan Mistvale", 1, true), m) end
  -- Ordena por el título que se toca, y al revés si se toca de nuevo.
  local function first() for _, r in ipairs(ew.pool.pj) do return r.cells.a.text end end
  local function col(k) for _, b in ipairs(ew.pool.col) do if b.shown ~= false and b.key == k then b.scripts.OnClick(b); return end end error("sin columna " .. k) end
  assert(first():find("Orlan", 1, true), "por puntaje: 95 arriba de 80"); col("score"); assert(first():find("Velka", 1, true), "al revés")
  col("avo"); assert(first():find("Velka", 1, true), "sin dato va al final"); col("avo"); assert(first():find("Velka", 1, true), "y al revés también")
  -- Por rol y al elegir a uno se ve su detalle.
  assert(tabOf(ew, "h")); local n = 0; for _, r in ipairs(ew.pool.pj) do if r.shown ~= false then n = n + 1 end end; assert(n == 1 and first():find("Orlan", 1, true), "solo sanadores")
  assert(tabOf(ew, "t") and texts(ew):find("Nadie en esta pelea", 1, true) and tabOf(ew, "all"), "sin tanques")
  local vr; for _, r in ipairs(ew.pool.pj) do if r.shown ~= false and r.cells.a.text:find("Velka", 1, true) then vr = r end end
  vr.scripts.OnClick(vr); assert(texts(ew):find("-9,0 puntos", 1, true), texts(ew))
  R.metric("mDamage"); ew.back.scripts.OnClick(ew.back); assert(not ew.back.shown and texts(ew):find("Quiénes estuvieron", 1, true) and texts(ew):find("Mejores puntajes de la noche", 1, true), "volver")
  assert(tabOf(ew, "pj") and texts(ew):find("Promedios de esa noche", 1, true) and tabOf(ew, "sum"), "promedios de la noche")
  d.settings.lang = "en"; ns.refreshRecords(); ns.openPlayers("Velka Grimtide"); assert(texts(pw2):find("Where points are lost", 1, true) and texts(pw2):find("-5.0 points", 1, true) and texts(pw2):find("counts 50%", 1, true) and ns.ui.className("ROGUE") == "Rogue"); d.settings.lang = "es"
  RebirthTrackCombat, d.sessions = nil, keepD; assert(not pf.has())
  -- Entregas: lo decidido espera, se vence a las 2 h y al anotarlo pasa a entregado.
  local st, me = ns._council.state, UnitGUID("player")
  local ks, ko = st.sessions, st.order
  st.order = { "zz" }
  st.sessions = { zz = { sid = "zz", ml = me, items = {
    { item = "item:18205", addedAt = time() - 600, award = { to = "Velka Grimtide", kind = "bis", how = "trade", at = time() }, responses = {} },
    { item = "item:18422", addedAt = time() - 8000, award = { to = "Orlan Mistvale", kind = "upgrade", how = "trade", at = time() }, responses = {} },
    { item = "item:18423", addedAt = time(), award = { to = "Orlan Mistvale", kind = "", how = "bank", at = time() }, delivered = time(), responses = {} } } } }
  local pend, done, late = R.deliveries()
  assert(#pend == 1 and #done == 0 and #late == 1 and ns.deliveriesBadge() == 1, #pend .. "/" .. #done .. "/" .. #late)
  ns.openDeliveries()
  local _, _, dw = R.wins(); assert(S.current() == "deliveries" and texts(dw):find("Velka Grimtide", 1, true) and texts(dw):find("BiS", 1, true), texts(dw))
  local r1 = dw.pool.row[1]; r1.b2.scripts.OnClick(r1.b2)
  pend, done = R.deliveries(); assert(#pend == 0 and #done == 1, "anotado a mano")
  R.tab("done"); assert(texts(dw):find("Velka Grimtide", 1, true)); R.tab("late"); assert(texts(dw):find("vencido", 1, true)); R.tab("pend"); assert(texts(dw):find("No hay nada por entregar", 1, true))
  d.settings.lang = "en"; ns.refreshRecords(); assert(texts(dw):find("Nothing to deliver", 1, true)); d.settings.lang = "es"
  st.sessions, st.order, d.sessions, RebirthTrackLootHistory, RebirthTrackCouncil = ks, ko, keepS, keepL, keepC

  -- Ajustes: cada opción cambia lo suyo y vuelve.
  ns.openSettings()
  local w = ns._settings.win()
  assert(S.current() == "options" and #w.rows == 9, #w.rows)
  for _, r in ipairs(w.rows) do if r.o then
    local was = r.o.get() and true or false
    assert(r.sw.checked == was); r.sw.scripts.OnClick(r.sw); assert((r.o.get() and true or false) ~= was, r.o.key); r.sw.scripts.OnClick(r.sw)
  end end
  assert(w.cr.text:find("game-icons.net", 1, true) and w.cr.text:find("CC BY 3.0", 1, true), "créditos de los íconos")

  -- Separar una sección, volver a ponerla y «Volver todo a su lugar».
  S.toggleFloat("positions"); S.open("positions")
  assert(RebirthTrackPositionsFrame.shown and not RebirthTrackPositionsFrame.rtDocked and S.current() == "options")
  S.reset(); assert(not RebirthTrackPositionsFrame.shown)
  S.open("positions"); assert(RebirthTrackPositionsFrame.rtDocked and S.current() == "positions" and not w.shown)
  -- Todas las secciones del menú abren y quedan marcadas.
  for _, m in ipairs(S.MENU) do
    if m[1] and not m.action and (not m.show or m.show()) then
      S.open(m[1]); assert(S.isOpen() and S.current() == m[1], "sección " .. m[1] .. ": " .. tostring(S.current()))
    end
  end
  S.close()
  C_Timer.After = oldAfter; C_VoiceChat = nil
  print("ventana única, jefes, voz y ajustes OK")
end

-- ── Dejar una profesión ───────────────────────────────────────────────────────────────────
-- Deja de figurar acá, para la guild (viaja por el canal) y para el sitio (queda en la base del addon).
do
  local D, C, P = RebirthTrackDB.data, ns._collect, ns._professions
  local ME, NOW = UnitGUID("player"), time()
  local saved = D[ME]
  local old = { GetNumSkillLines, GetSkillLineInfo, GetProfessions, GetProfessionInfo, GetTime, time, C_Timer.After }
  local clock, wall = GetTime() + 5000, NOW
  GetTime = function() return clock end
  time = function() return wall end
  local function sent(pat) for _, s in ipairs(sentAddon) do if s[1] == "RTK1" and s[2]:find(pat) then return s[2] end end end
  local function fresh(o)
    D[ME] = { p1 = "p1;" .. ME .. ";" .. NOW .. ";Roguebash;Nightslayer;us;5;ROGUE;Orc;60;Horde;Rebirth Knights" }
    for k, v in pairs(o) do D[ME][k] = v end
    sentAddon = {}
    wall = wall + 100
  end
  local function L(k, rest) return k .. ";" .. ME .. ";" .. NOW .. ";" .. rest end
  local function has(key) local pr = P.build()[key]; for _, m in ipairs(pr and pr.members or {}) do if m.guid == ME then return m end end end

  -- WoW Forever: profesiones por GetProfessions (y r1 siempre con nivel 0).
  local profs = {}
  GetNumSkillLines, GetSkillLineInfo = nil, nil
  GetProfessions = function() return profs[1] and 1, profs[2] and 2, nil, profs[4] and 4, profs[5] and 5 end
  GetProfessionInfo = function(i) return table.unpack(profs[i], 1, 4) end
  profs = { { "Sastrería", 1, 80, 150 }, nil, nil, nil, { "Cooking", 1, 40, 75 } }
  fresh({ sk1 = L("sk1", "Alquimia=290/300,Sastrería=80/150,Cocina=40/75"), ["r1:Alquimia"] = L("r1", "Alquimia;0;0;s2330"),
    ["cd1:Alquimia"] = L("cd1", "Alquimia;s11479=" .. (NOW + 7200)), ["r1:Cocina"] = L("r1", "Cocina;0;0;s2538"),
    ["r1:Venenos"] = L("r1", "Venenos;0;0;s2835"), ["r1:Sastrería"] = L("r1", "Sastrería;0;0;s3915") })
  assert(has("alchemy"), "antes figuraba")
  fire("SKILL_LINES_CHANGED")
  assert(D[ME]["r1:Alquimia"] == ("r1;%s;%d;Alquimia;0;0;"):format(ME, wall), D[ME]["r1:Alquimia"])
  assert(D[ME]["cd1:Alquimia"] == ("cd1;%s;%d;Alquimia;"):format(ME, wall), D[ME]["cd1:Alquimia"])
  assert(D[ME].sk1:match(";Sastrería=80/150,Cooking=40/75$"), D[ME].sk1)
  assert(sent(";r1;.*;Alquimia;0;0;$") and sent(";cd1;.*;Alquimia;$") and sent(";sk1;"), "la baja viaja por el canal")
  assert(D[ME]["r1:Cocina"]:find("s2538", 1, true), "cambiar el idioma del juego no es dejarla")
  assert(D[ME]["r1:Venenos"]:find("s2835", 1, true) and D[ME]["r1:Sastrería"]:find("s3915", 1, true), "lo demás queda igual")
  assert(not has("alchemy") and has("tailoring") and has("cooking").recipes == 1, "ya no figura")
  sentAddon = {}
  wall = wall + 100
  fire("SKILL_LINES_CHANGED")
  assert(not sent(";[srcd]+1;"), "sin cambios no se repite")
  -- Con la ventana todavía abierta el juego la sigue mostrando: no vuelve. Aprenderla de nuevo arranca de cero.
  local oldTL, oldRec = GetTradeSkillLine, recipes
  GetTradeSkillLine = function() return "Alquimia", 0, 0 end
  recipes = { { "Poción", "optimal", "|cffffffff|Hitem:118:0|h[Poción]|h|r", 0 } }
  C.readTradeSkill()
  assert(D[ME]["r1:Alquimia"]:match(";Alquimia;0;0;$"), "la ventana abierta no la revive")
  profs[2] = { "Alquimia", 1, 1, 75 }
  fire("SKILL_LINES_CHANGED")
  C.readTradeSkill()
  assert(D[ME]["r1:Alquimia"]:match(";Alquimia;0;0;i118$"), "sin las recetas de antes: " .. D[ME]["r1:Alquimia"])
  assert(has("alchemy").recipes == 1)
  GetTradeSkillLine, recipes = oldTL, oldRec
  -- Dejó las únicas que tenía: la lista queda vacía.
  profs = {}
  fresh({ sk1 = L("sk1", "Minería=80/150") })
  fire("SKILL_LINES_CHANGED")
  assert(D[ME].sk1 == ("sk1;%s;%d;"):format(ME, wall) and not has("mining"), D[ME].sk1)
  -- El juego tardó en cargarlas: a los 10 s están, no se borra nada.
  fresh({ sk1 = L("sk1", "Alquimia=290/300"), ["r1:Alquimia"] = L("r1", "Alquimia;0;0;s2330") })
  local wait = {}
  C_Timer.After = function(_, fn) wait[#wait + 1] = fn end
  C.collectSkills()
  profs = { { "Alquimia", 1, 290, 300 } }
  while #wait > 0 do table.remove(wait, 1)() end
  C_Timer.After = old[7]
  assert(D[ME]["r1:Alquimia"]:find("s2330", 1, true) and D[ME].sk1:find("290/300", 1, true), "una lectura a medias no borra")

  -- Classic: con otra sección plegada también se nota; con la suya plegada, no se toca.
  GetProfessions, GetProfessionInfo = nil, nil
  local skills
  GetNumSkillLines = function() return #skills end
  GetSkillLineInfo = function(i) return table.unpack(skills[i], 1, 7) end
  skills = { { "Profesiones", true, true }, { "Alquimia", false, nil, 290, 0, 0, 300 }, { "Minería", false, nil, 80, 0, 0, 150 }, { "Armas", true, true }, { "Dagas", false, nil, 300, 0, 0, 300 } }
  fresh({})
  fire("SKILL_LINES_CHANGED")
  D[ME]["r1:Alquimia"] = L("r1", "Alquimia;290;300;s2330")
  skills = { { "Profesiones", true, false }, { "Armas", true, true }, { "Dagas", false, nil, 300, 0, 0, 300 } }
  fire("SKILL_LINES_CHANGED")
  assert(D[ME].sk1:find("Alquimia=290/300", 1, true) and D[ME]["r1:Alquimia"]:find("s2330", 1, true), "plegada no es dejada")
  skills = { { "Profesiones", true, true }, { "Minería", false, nil, 80, 0, 0, 150 }, { "Armas", true, false } }
  fire("SKILL_LINES_CHANGED")
  assert(not D[ME].sk1:find("Alquimia", 1, true) and D[ME].sk1:find("Dagas=300/300", 1, true), D[ME].sk1)
  assert(D[ME]["r1:Alquimia"]:match(";0;0;$"), "las armas plegadas no la retienen")

  -- Alguien con un addon anterior: no manda la baja, pero su lista de habilidades es más nueva.
  local G = "Player-6065-0777"
  local function peer(line) fire("CHAT_MSG_ADDON", "RTK1", "D;7f;1;1;" .. line, "GUILD", "Velka-Nightslayer") end
  peer("p1;" .. G .. ";" .. NOW .. ";Velka;Nightslayer;us;5;MAGE;Gnome;60;Alliance;Rebirth Knights")
  peer("r1;" .. G .. ";" .. NOW .. ";Encantamiento;0;0;s13501")
  local function velka() local e = P.build().enchanting; for _, m in ipairs(e and e.members or {}) do if m.guid == G then return true end end end
  assert(velka(), "sin lista de habilidades vale la ventana")
  peer("sk1;" .. G .. ";" .. (NOW + 5) .. ";Minería=10/75")
  assert(not velka(), "la dejó")
  peer("r1;" .. G .. ";" .. (NOW + 9) .. ";Encantamiento;0;0;s13501")
  assert(velka(), "la aprendió después de esa lista")

  -- Ponerse al día: se anuncia lo último; al que le falta lo pide y el dueño lo manda una vez.
  sentAddon = {}
  C.announceMine()
  local inv = sent("^p;" .. ME:gsub("%-", "%%-") .. ";")
  assert(inv and inv:find("sk1=" .. wall, 1, true) and inv:find("r1:Alquimia=" .. wall, 1, true), tostring(inv))
  for _, s in ipairs(sentAddon) do assert(#s[2] <= 255, "entra en un mensaje") end
  local function net(m) fire("CHAT_MSG_ADDON", "RTK1", m, "GUILD", "Velka-Nightslayer") end
  sentAddon = {}
  net("q;" .. ME .. ";r1:Alquimia"); net("q;" .. ME .. ";r1:Alquimia"); net("q;" .. ME .. ";rep1"); net("q;" .. G .. ";sk1")
  local n = 0
  for _, s in ipairs(sentAddon) do if s[2]:match("^D;") then n = n + 1 end end
  assert(n == 1 and sent(";r1;.*;Alquimia;0;0;$"), "lo manda el dueño, una vez, y nada privado: " .. n)
  sentAddon = {}
  net("p;" .. G .. ";sk1=" .. (NOW + 5) .. ",r1:Encantamiento=" .. (NOW + 50) .. ",rep1=" .. (NOW + 50))
  local function asks() local out = {} for _, s in ipairs(sentAddon) do if s[2]:match("^q;") then out[#out + 1] = s[2] end end return out end
  assert(#asks() == 1 and asks()[1] == "q;" .. G .. ";r1:Encantamiento", "pide solo lo que tiene viejo")
  net("p;" .. G .. ";r1:Encantamiento=" .. (NOW + 50))
  assert(#asks() == 1, "no insiste enseguida")

  D[G], D[ME] = nil, saved
  GetNumSkillLines, GetSkillLineInfo, GetProfessions, GetProfessionInfo, GetTime, time, C_Timer.After = table.unpack(old, 1, 7)
  print("dejar una profesión OK")
end
