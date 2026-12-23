-- Rebirth Track en una banda de Onyxia, con el botín en las bolsas del botín maestro.
-- Si existe .cache/mundo.lua (una banda real, no se sube al repo) usa esa; si no, una inventada.
local E, fase = ...
local DIR = debug.getinfo(1, "S").source:match("^@(.*)/escenarios/[^/]+$")
local ADDON = DIR .. "/../../RebirthTrack"
if fase == "mundo" then
  local f = loadfile(DIR .. "/.cache/mundo.lua")
  if f and not os.getenv("EMU_INVENTADO") then return f() end
  local W = { realm = "PvP-US", zone = "Guarida de Onyxia", now = os.time(), roster = {}, group = "raid", me = 5, locale = "esMX", instance = { name = "Guarida de Onyxia", type = "raid", diff = 9, size = 40, map = 249 }, inventada = true }
  local clases = { "WARRIOR", "WARRIOR", "PRIEST", "MAGE", "WARLOCK", "HUNTER", "ROGUE", "DRUID", "PALADIN", "SHAMAN" }
  local nombres = { "Sevrin Ashmantle", "Thoren Blackbriar", "Kaelis Dawnwhisper", "Mirelle Frostbane", "Corvin Hollowmere", "Nymara Duskleaf", "Velka Grimtide", "Orlan Stormhoof", "Isolde Ravencrest", "Tazrik Emberfall",
    "Baldor Ironmarch", "Dario Stonehand", "Lysa Moonwell", "Edric Winterhall", "Mael Nightbloom", "Rhea Swiftarrow", "Jorah Quickblade", "Fenna Oakheart", "Aldric Sunward", "Zuna Spiritcall",
    "Garrik Steelbrow", "Hadra Warsong", "Tomas Lightwell", "Elia Starfall", "Vesna Shadowmend", "Korrin Longshot", "Silas Mourngrave", "Brisa Thornmane", "Uther Goldmane", "Mokra Windtotem",
    "Dagna Hammerfell", "Rurik Bloodaxe", "Seline Hopebringer", "Ysolde Runeweaver", "Malric Voidbinder", "Talon Greywind", "Nyx Umbrawalk", "Rowan Wildroot", "Gavriel Dawnguard", "Zekka Earthfury" }
  for i, n in ipairs(nombres) do
    local c = clases[(i - 1) % 10 + 1]; local f, s = n:match("^(%S+) (.+)$")
    W.roster[i] = { name = n, first = f, surname = s, guid = "Player-1-" .. i, class = c, gear = {}, rank = i <= 3 and 1 or 0, gidx = i <= 4 and 1 or i % 6 == 0 and 4 or i % 2 == 0 and 2 or 3, offline = i > 32, days = i > 32 and (i - 32) * 5 or 0, note = i == 27 and "Alt de Orlan Stormhoof" or "", role = (c == "PRIEST" or c == "DRUID" or c == "SHAMAN") and "HEALER" or i <= 2 and "TANK" or "DAMAGER" }
    W.roster[i].grank = ({ [0] = "Guild Master", "Oficial", "Caballero", "Miembro", "Recluta" })[W.roster[i].gidx]
  end
  for i, id in ipairs({ 18404, 0, 16963, 0, 17107 }) do if id > 0 then W.roster[5].gear[({ 2, 0, 1, 0, 15 })[i]] = id end end
  local yo = W.roster[W.me]; yo.rank, yo.ml, yo.grank, yo.gidx = 2, true, "Guild Master", 0
  W.bag = { 18205, 18422, 18813, 17078 }
  return W
end
local d = {}
for _, f in ipairs({ "BisData", "LootTablesData" }) do assert(loadfile(ADDON .. "/" .. f .. ".lua"))("x", d) end
for id, i in pairs(d.BIS.items) do E.items[id] = { i[1], i[2], i[3], i[9] or 60, "" } end
for id, i in pairs(d.LOOT_TABLES.items) do E.items[id] = { i[1], i[3], i[4], i[5] or 60, i[6] or "" } end
E.byName = {}; for id, i in pairs(E.items) do E.byName[i[1]] = id end
local function datos(f) if E.world.inventada then assert(loadfile(DIR .. "/escenarios/datos.lua"))(E, f) end end
datos("app")
NS = E.addon(ADDON .. "/RebirthTrack_Camelot.toc") -- global a propósito: se usa desde la caja «Lua» de la página
do -- Combat.lua como lo deja Rebirth Track Uploader: .cache/Combat.lua (real) o el inventado de datos.lua
  local f = not E.world.inventada and loadfile(DIR .. "/.cache/Combat.lua")
  if f then f() end
end
datos("combate")
E.loggedIn = true; E.fire("PLAYER_LOGIN"); E.fire("PLAYER_ENTERING_WORLD"); E.fire("GROUP_ROSTER_UPDATE")
datos("red")

NS_RECT = E.rect
