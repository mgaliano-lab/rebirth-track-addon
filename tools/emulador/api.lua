-- Emulador visual: API del juego (unidades, grupo, ítems, hechizos, chat, tiempo). El escenario (E.world)
-- dice quién sos, quiénes están en la banda, qué ítems hay y qué hora es.
local E = ...
local W = E.world
unpack = unpack or table.unpack
math.randomseed(7)
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
table.wipe = wipe
tinsert, tremove, sort, strsub, strlower, strupper, strfind, strlen, strmatch, gsub, gmatch, format, strrep, strbyte, strchar, floor, ceil, max, min, abs, mod =
  table.insert, table.remove, table.sort, string.sub, string.lower, string.upper, string.find, string.len, string.match, string.gsub, string.gmatch, string.format, string.rep, string.byte, string.char, math.floor, math.ceil, math.max, math.min, math.abs, math.fmod
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
string.trim = strtrim
function strsplit(d, s, n) local r = {}; local i = 1; while true do local a = (not n or #r < n - 1) and s:find(d, i, true); if not a then r[#r + 1] = s:sub(i); break end; r[#r + 1] = s:sub(i, a - 1); i = a + #d end return unpack(r) end
function strjoin(d, ...) return table.concat({ ... }, d) end
function tContains(t, v) for _, x in ipairs(t) do if x == v then return true end end return false end
function CopyTable(t) local r = {}; for k, v in pairs(t) do r[k] = type(v) == "table" and CopyTable(v) or v end return r end
function Mixin(o, ...) for _, m in ipairs({ ... }) do for k, v in pairs(m) do o[k] = v end end return o end
function securecall(f, ...) return f(...) end
function geterrorhandler() return E.error end
function seterrorhandler() end
function hooksecurefunc(t, n, fn)
  if type(t) == "string" then fn, n, t = n, t, _G end
  local o = t[n]; if type(o) ~= "function" then error("hooksecurefunc: no existe " .. tostring(n), 2) end
  t[n] = function(...) local r = { o(...) }; fn(...); return unpack(r) end
end
function issecretvalue() return false end
bit = require("bit")
if not table.getn then table.getn = function(t) return #t end end

-- tiempo
local t0 = os.time()
function E.now() return (W.now or t0) + os.time() - t0 + (E.skip or 0) end
time = function(t) if t then return os.time(t) end return E.now() end
date = function(f, t) return os.date(f, t or E.now()) end
GetServerTime = E.now
E.clock = 1000
function GetTime() return E.clock end
debugprofilestop = function() return os.clock() * 1000 end
local timers = {}
C_Timer = {
  After = function(s, fn) timers[#timers + 1] = { E.clock + s, fn } end,
  NewTimer = function(s, fn) local h = { E.clock + s, fn }; timers[#timers + 1] = h; h.Cancel = function() h.off = true end; h.IsCancelled = function() return h.off end; return h end,
  NewTicker = function(s, fn, n) local h = { E.clock + s, fn, every = s, n = n }; timers[#timers + 1] = h; h.Cancel = function() h.off = true end; h.IsCancelled = function() return h.off end; return h end,
}
function E.tick(dt)
  E.clock = E.clock + dt
  local due = {}
  for i = #timers, 1, -1 do local t = timers[i]; if t.off then table.remove(timers, i) elseif t[1] <= E.clock then table.insert(due, 1, t); if t.every then t[1] = E.clock + t.every; if t.n then t.n = t.n - 1; if t.n <= 0 then t.off = true end end else table.remove(timers, i) end end end
  for _, t in ipairs(due) do if not t.off or t.n then E.call(t[2], t) end end
  for f in pairs(E.updates) do if f:IsVisible() and f._scripts.OnUpdate then E.run(f, "OnUpdate", dt) end end
end

-- juego
WOW_PROJECT_MAINLINE, WOW_PROJECT_CLASSIC, WOW_PROJECT_BURNING_CRUSADE_CLASSIC, WOW_PROJECT_CAMELOT = 1, 2, 5, 18
WOW_PROJECT_ID = 18 -- WoW Forever
function GetBuildInfo() return "1.60.1", "65000", "Dec 15 2026", 16001 end
function GetLocale() return W.locale or "esMX" end
function GetCurrentRegion() return 1 end
function InCombatLockdown() return W.combat or false end
function IsEncounterInProgress() return false end
function ReloadUI() E.reload = true end
local log = false
function LoggingCombat(v) if v ~= nil then log = v end return log end
local cv = { advancedCombatLogging = "1", minimapZoom = "0", rotateMinimap = "0" }
function GetCVar(k) return cv[k] end
function SetCVar(k, v) cv[k] = tostring(v) return true end
C_CVar = { GetCVar = GetCVar, SetCVar = SetCVar, GetCVarBool = function(k) return cv[k] == "1" end }
function PlaySound() end
PlaySoundFile = PlaySound
SOUNDKIT = setmetatable({}, { __index = function() return 1 end })
Enum = { LootMethod = { Freeforall = 0, Roundrobin = 1, Masterlooter = 2, Group = 3, Needbeforegreed = 4 }, TooltipDataType = { Item = 0, Spell = 1 }, UIMapType = { Continent = 2, Zone = 3 }, BagIndex = { Bank = -1, Reagentbank = -3 }, CraftingReagentType = { Basic = 1 }, ItemQuality = {}, CalendarEventType = { Raid = 0 } }
BackdropTemplateMixin = {}
UISpecialFrames, StaticPopupDialogs, SlashCmdList = {}, {}, {}
OKAY, CANCEL, YES, NO, ACCEPT, DECLINE = "Aceptar", "Cancelar", "Sí", "No", "Aceptar", "Rechazar"
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
MAX_RAID_MEMBERS, NUM_BAG_SLOTS = 40, 4
ITEM_CLASSES_ALLOWED, ITEM_UNIQUE = "Clases: %s", "Único"
LOOT_ITEM, LOOT_ITEM_SELF, LOOT_ITEM_MULTIPLE, LOOT_ITEM_SELF_MULTIPLE = "%s recibe el botín: %s.", "Recibes botín: %s.", "%s recibe el botín: %sx%d.", "Recibes botín: %sx%d."
ERR_TRADE_COMPLETE = "Intercambio completado."
MAX_PLAYER_LEVEL = 60
function GetMaxPlayerLevel() return 60 end

-- clases
local CLS = { WARRIOR = { "Guerrero", "Warrior", .78, .61, .43 }, PALADIN = { "Paladín", "Paladin", .96, .55, .73 }, HUNTER = { "Cazador", "Hunter", .67, .83, .45 }, ROGUE = { "Pícaro", "Rogue", 1, .96, .41 }, PRIEST = { "Sacerdote", "Priest", 1, 1, 1 }, SHAMAN = { "Chamán", "Shaman", 0, .44, .87 }, MAGE = { "Mago", "Mage", .25, .78, .92 }, WARLOCK = { "Brujo", "Warlock", .53, .53, .93 }, DRUID = { "Druida", "Druid", 1, .49, .04 } }
RAID_CLASS_COLORS, LOCALIZED_CLASS_NAMES_MALE, CLASS_ICON_TCOORDS = {}, {}, {}
local ci = 0
for _, k in ipairs({ "WARRIOR", "MAGE", "ROGUE", "DRUID", "HUNTER", "SHAMAN", "PRIEST", "WARLOCK", "PALADIN" }) do
  local c = CLS[k]
  RAID_CLASS_COLORS[k] = { r = c[3], g = c[4], b = c[5], colorStr = ("ff%02x%02x%02x"):format(c[3] * 255, c[4] * 255, c[5] * 255), GetRGB = function(s) return s.r, s.g, s.b end }
  LOCALIZED_CLASS_NAMES_MALE[k] = GetLocale():sub(1, 2) == "es" and c[1] or c[2]
  local x, y = ci % 4, math.floor(ci / 4); CLASS_ICON_TCOORDS[k] = { x / 4, (x + 1) / 4, y / 4, (y + 1) / 4 }; ci = ci + 1
end
LOCALIZED_CLASS_NAMES_FEMALE = LOCALIZED_CLASS_NAMES_MALE
E.classInfo = CLS

-- unidades
local function unit(u)
  if type(u) ~= "string" then return nil end
  if u == "player" then return W.roster[W.me] end
  local i = tonumber(u:match("^raid(%d+)$")); if i then return W.group == "raid" and W.roster[i] or nil end
  i = tonumber(u:match("^party(%d+)$")); if i then local n = 0; for k, m in ipairs(W.roster) do if k ~= W.me then n = n + 1; if n == i then return W.group and m or nil end end end return nil end
  if u == "target" or u == "mouseover" then return W.target end
  for _, m in ipairs(W.roster) do if m.name:lower() == u:lower() or m.short == u then return m end end
end
E.unit = unit
-- WoW Forever: el personaje es «Nombre Apellido». UnitName da solo el nombre; GetUnitName(u, true) y las listas de grupo y guild, los dos.
function UnitName(u) local m = unit(u); if m then return m.first or m.name end end
function UnitFullName(u) local m = unit(u); if m then return m.first or m.name, W.realm end end
function GetUnitName(u, full) local m = unit(u); if m then return full and m.name or m.first or m.name end end
function UnitGUID(u) local m = unit(u); return m and m.guid end
function UnitClass(u) local m = unit(u); if m then return LOCALIZED_CLASS_NAMES_MALE[m.class], m.class end end
UnitClassBase = function(u) local m = unit(u); return m and m.class end
function UnitLevel(u) return 60 end
function UnitRace() return "Humano", "Human" end
function UnitFactionGroup() return "Horde", "Horda" end
function UnitExists(u) return unit(u) ~= nil end
function UnitIsPlayer(u) return unit(u) ~= nil end
function UnitIsUnit(a, b) return unit(a) ~= nil and unit(a) == unit(b) end
function UnitIsConnected(u) local m = unit(u); return m and not m.offline end
function UnitIsVisible(u) return unit(u) ~= nil end
function UnitIsDeadOrGhost() return false end
UnitIsDead = UnitIsDeadOrGhost
function UnitInRaid(u) local m = unit(u); return W.group == "raid" and m and 1 or nil end
function UnitInParty(u) return W.group and unit(u) ~= nil end
function UnitIsGroupLeader(u) local m = unit(u); return m and m.rank == 2 end
function UnitIsGroupAssistant(u) local m = unit(u); return m and m.rank == 1 end
function UnitGroupRolesAssigned(u) local m = unit(u); return m and m.role or "NONE" end
function UnitIsInMyGuild(u) return unit(u) ~= nil end
function UnitBuff() end
function UnitAura() end
C_UnitAuras = { GetBuffDataByIndex = function() end, GetAuraDataByIndex = function() end }
function CheckInteractDistance() return true end
function CanInspect() return false end
function NotifyInspect() end
function ClearInspectPlayer() end
function IsLoggedIn() return E.loggedIn or false end
function IsInRaid() return W.group == "raid" end
function IsInGroup() return W.group ~= nil end
function GetNumGroupMembers() return W.group and #W.roster or 0 end
function GetNumSubgroupMembers() return W.group and math.min(4, #W.roster - 1) or 0 end
function GetRaidRosterInfo(i) local m = W.roster[i]; if m then return m.name, m.rank or 0, math.floor((i - 1) / 5) + 1, 60, LOCALIZED_CLASS_NAMES_MALE[m.class], m.class, W.zone, not m.offline, false, nil, m.ml or false, m.role end end
function GetRealmName() return W.realm end
function GetNormalizedRealmName() return (W.realm:gsub("%s", "")) end
function Ambiguate(n) return (n:gsub("%-[^%s]*$", "")) end
function GetInstanceInfo() if W.instance then return W.instance.name, W.instance.type or "raid", W.instance.diff or 243, "Normal", W.instance.size or 10, 0, false, W.instance.map or 3052 end return W.zone, "none", 0, "", 0, 0, false, 0 end
function IsInInstance() return W.instance ~= nil, W.instance and (W.instance.type or "raid") or "none" end
function GetZoneText() return W.instance and W.instance.name or W.zone end
GetRealZoneText = GetZoneText
function GetLootMethod() local ml; for i, m in ipairs(W.roster) do if m.ml then ml = i end end if ml and W.group then return "master", ml == W.me and 0 or nil, ml end return "group" end
C_PartyInfo = { GetLootMethod = function() local a, b, c = GetLootMethod(); return a == "master" and 2 or 3, b, c end, InviteUnit = function() end, ConvertToRaid = function() end, DoCountdown = function() end }
function GetLootThreshold() return 2 end
function GetNumSavedInstances() return 0 end
function RequestRaidInfo() end
C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 86400 * 3 end }

-- guild
function IsInGuild() return true end
function GetGuildInfo(u) local m = unit(u or "player"); if m then return "Rebirth Knights", m.grank or "Miembro", m.gidx or 3 end end
function GetNumGuildMembers() return #W.roster, #W.roster, #W.roster end
function GetGuildRosterInfo(i) local m = W.roster[i]; if m then return m.name, m.grank or "Miembro", m.gidx or 3, 60, LOCALIZED_CLASS_NAMES_MALE[m.class], W.zone, m.note or "", "", not m.offline, 0, m.class, 0, 0, false, false, 0, m.guid end end
function GetGuildRosterLastOnline(i) local m = W.roster[i]; return 0, 0, m and m.days or 0, 2 end
function GuildRoster() end
C_GuildInfo = { GuildRoster = function() end, Invite = function() end }
function CanGuildPromote() return true end
CanGuildDemote, CanGuildInvite, CanViewOfficerNote, CanEditOfficerNote = CanGuildPromote, CanGuildPromote, CanGuildPromote, CanGuildPromote
function GuildPromote() end
GuildDemote, GuildInvite, GuildUninvite = GuildPromote, GuildPromote, GuildPromote
function GuildControlGetRankName(i) return ({ "Guild Master", "Oficial", "Caballero", "Miembro", "Recluta" })[i] end
function GuildControlGetNumRanks() return 5 end
function GetNumGuildEvents() return 0 end
function QueryGuildEventLog() end
function GetGuildRosterMOTD() return "" end

-- ítems
local Q = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000", "e6cc80" }
ITEM_QUALITY_COLORS = {}
for i, h in pairs(Q) do ITEM_QUALITY_COLORS[i] = { r = tonumber(h:sub(1, 2), 16) / 255, g = tonumber(h:sub(3, 4), 16) / 255, b = tonumber(h:sub(5, 6), 16) / 255, hex = "|cff" .. h } end
function GetItemQualityColor(q) local c = ITEM_QUALITY_COLORS[q or 1]; return c.r, c.g, c.b, "ff" .. Q[q or 1] end
local EQ = { head = "INVTYPE_HEAD", neck = "INVTYPE_NECK", shoulder = "INVTYPE_SHOULDER", shoulders = "INVTYPE_SHOULDER", back = "INVTYPE_CLOAK", chest = "INVTYPE_CHEST", wrist = "INVTYPE_WRIST", hands = "INVTYPE_HAND", waist = "INVTYPE_WAIST", legs = "INVTYPE_LEGS", feet = "INVTYPE_FEET", finger = "INVTYPE_FINGER", ring = "INVTYPE_FINGER", trinket = "INVTYPE_TRINKET", ["main hand"] = "INVTYPE_WEAPONMAINHAND", ["one hand"] = "INVTYPE_WEAPON", ["one-hand"] = "INVTYPE_WEAPON", ["two hand"] = "INVTYPE_2HWEAPON", ["two-hand"] = "INVTYPE_2HWEAPON", ["off hand"] = "INVTYPE_HOLDABLE", ranged = "INVTYPE_RANGED" }
local function itemID(v) return tonumber(v) or type(v) == "string" and tonumber(v:match("item:(%d+)")) end
function E.item(v)
  local id = itemID(v)
  if not id and type(v) == "string" then local n = v:match("%[(.-)%]") or v; id = E.byName and E.byName[n] end
  return id and E.items[id], id
end
function E.link(id) local d = E.items[id]; if d then return ("|cff%s|Hitem:%d::::::::60:::::|h[%s]|h|r"):format(Q[d[3] or 1], id, d[1]) end end
function GetItemInfo(v) local d, id = E.item(v); if d then return d[1], E.link(id), d[3] or 1, d[4] or 60, 60, "Armadura", d[6] or "", 1, EQ[d[5] or ""] or "", "Interface\\Icons\\" .. d[2], 0, d[7] or 4, d[8] or 0, 1 end end
function GetItemInfoInstant(v) local d, id = E.item(v); if d then return id, "Armadura", "", EQ[d[5] or ""] or "", "Interface\\Icons\\" .. d[2], d[7] or 4, d[8] or 0 end end
C_Item = { GetItemInfo = GetItemInfo, GetItemInfoInstant = GetItemInfoInstant, GetItemIconByID = function(v) local d = E.item(v); return d and "Interface\\Icons\\" .. d[2] end, GetItemNameByID = function(v) local d = E.item(v); return d and d[1] end,
  GetItemQualityByID = function(v) local d = E.item(v); return d and d[3] end, GetItemCount = function() return 0 end, GetDetailedItemLevelInfo = function(v) local d = E.item(v); return d and d[4] or 60 end, RequestLoadItemDataByID = function() end, DoesItemExistByID = function(v) return E.item(v) ~= nil end,
  GetItemStats = function() return {} end }
GetItemIcon, GetItemCount, GetDetailedItemLevelInfo, GetItemStats = C_Item.GetItemIconByID, C_Item.GetItemCount, C_Item.GetDetailedItemLevelInfo, C_Item.GetItemStats
if WOW_PROJECT_ID == 18 then GetItemInfo = nil end -- en Forever la global no existe
Item = { CreateFromItemID = function(_, id) return { ContinueOnItemLoad = function(_, fn) fn() end, GetItemLink = function() return E.link(id) end } end }
function GetInventoryItemLink(u, slot) local m = unit(u); local id = m and m.gear and m.gear[slot]; return id and E.link(id) end
function GetInventoryItemID(u, slot) local m = unit(u); return m and m.gear and m.gear[slot] end
function GetInventoryItemTexture(u, slot) local id = GetInventoryItemID(u, slot); return id and C_Item.GetItemIconByID(id) end
function GetInventoryItemQuality(u, slot) local id = GetInventoryItemID(u, slot); return id and C_Item.GetItemQualityByID(id) end
function IsEquippedItem() return false end
C_Container = { GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end, GetContainerItemLink = function(b, s) return b == 0 and W.bag and W.bag[s] and E.link(W.bag[s]) or nil end, GetContainerItemID = function(b, s) return b == 0 and W.bag and W.bag[s] or nil end,
  GetContainerItemInfo = function(b, s) local id = b == 0 and W.bag and W.bag[s]; if id then return { itemID = id, hyperlink = E.link(id), iconFileID = C_Item.GetItemIconByID(id), quality = C_Item.GetItemQualityByID(id), stackCount = 1, isBound = false } end end, PickupContainerItem = function() end, GetItemCooldown = function() return 0, 0, 1 end, ContainerIDToInventoryID = function(b) return 19 + b end }
function E.tipItem(tip, link)
  local d, id = E.item(link); tip:ClearLines(); if not d then tip:SetText("Objeto desconocido"); return end
  tip._item = { d[1], E.link(id) }
  local r, g, b = GetItemQualityColor(d[3]); tip:AddLine(d[1], r, g, b); tip:AddLine("Nivel de objeto " .. (d[4] or 60)); tip:AddLine(d[5] or "", 1, 1, 1); tip:Show()
  for _, f in ipairs(E.tipHooks) do E.call(f, tip, { id = id, hyperlink = E.link(id), type = 0 }) end
  E.run(tip, "OnTooltipSetItem"); tip:Show()
end
E.tipHooks = {}
TooltipDataProcessor = { AddTooltipPostCall = function(k, fn) if k == 0 then table.insert(E.tipHooks, fn) end end }
C_TooltipInfo = { GetHyperlink = function(l) local d = E.item(l); return d and { lines = { { leftText = d[1] } } } end }
function GetNumLootItems() return 0 end
function GetLootSlotLink() end
GetLootSlotInfo, GetLootSourceInfo, GetMasterLootCandidate, GiveMasterLoot, GetLootRollItemLink, RollOnLoot = GetLootSlotLink, GetLootSlotLink, GetLootSlotLink, GetLootSlotLink, GetLootSlotLink, GetLootSlotLink
function InitiateTrade() end
ClickTradeButton, PickupContainerItem, GetTradePlayerItemLink, GetTradeTargetItemLink = InitiateTrade, InitiateTrade, InitiateTrade, InitiateTrade
function GetCursorInfo() return nil end
function GetCursorPosition() return E.mx, E.H - E.my end
function MouseIsOver(f) return f:IsMouseOver() end
function IsShiftKeyDown() return E.shift or false end
function IsControlKeyDown() return E.ctrl or false end
function IsAltKeyDown() return E.alt or false end
function IsModifiedClick() return E.shift or false end
function HandleModifiedItemClick(l) if E.shift then ChatEdit_InsertLink(l) return true end end
function ChatEdit_InsertLink(l) if E.focus then E.focus:Insert(l) else E.say("[enlace] " .. l) end return true end
function ChatEdit_GetActiveWindow() return nil end

-- hechizos
local function sp(id) return E.spells[tonumber(id) or id] end
C_Spell = { GetSpellInfo = function(id) local s = sp(id); if s then return { name = s[1], iconID = "Interface\\Icons\\" .. s[2], spellID = tonumber(id) } end end, GetSpellName = function(id) local s = sp(id); return s and s[1] end,
  GetSpellTexture = function(id) local s = sp(id); return s and "Interface\\Icons\\" .. s[2] end, GetSpellCooldown = function() return { startTime = 0, duration = 0, isEnabled = true, modRate = 1 } end, GetSpellLink = function(id) local s = sp(id); return s and ("|cff71d5ff|Hspell:%s|h[%s]|h|r"):format(id, s[1]) end, IsSpellDataCached = function() return true end, RequestLoadSpellData = function() end }
function GetSpellInfo(id) local s = sp(id); if s then return s[1], nil, "Interface\\Icons\\" .. s[2] end end
GetSpellTexture, GetSpellLink = C_Spell.GetSpellTexture, C_Spell.GetSpellLink
function GetSpellCooldown() return 0, 0, 1 end
function IsPlayerSpell() return false end
IsSpellKnown = IsPlayerSpell
function E.tipSpell(tip, id) local s = sp(id); tip:SetText(s and s[1] or ("Hechizo " .. tostring(id)), 1, 1, 1) end
C_ClassTalents = { GetActiveConfigID = function() end }
C_Traits = { GetConfigInfo = function() end, HasValidInspectData = function() return false end, GetTreeNodes = function() return {} end, GetNodeInfo = function() end, ConfigHasStagedChanges = function() return false end }
function GetNumTalentTabs() return 0 end
function GetNumTalents() return 0 end
function GetTalentInfo() end
GetTalentTabInfo, GetTalentPrereqs, GetTalentLink = GetTalentInfo, GetTalentInfo, GetTalentInfo
function GetActiveTalentGroup() return 1 end

-- profesiones, reputación, misiones, mapa, banco, subasta, correo: vacíos
local function none() end
local function zero() return 0 end
for _, n in ipairs({ "GetProfessions", "GetProfessionInfo", "GetSkillLineInfo", "GetFactionInfo", "GetTradeSkillLine", "GetTradeSkillInfo", "GetCraftInfo", "GetInboxInvoiceInfo", "GetInboxHeaderInfo", "GetAuctionItemInfo", "PlaceAuctionBid", "QueryGuildBankTab", "QueryGuildBankLog", "SendChatMessage", "InviteUnit", "PlaceBid", "GetMinimapShape", "SetPortraitTexture", "UseContainerItem", "DeleteCursorItem", "SetGuildRosterSelection" }) do _G[n] = none end
for _, n in ipairs({ "GetNumSkillLines", "GetNumFactions", "GetNumTradeSkills", "GetNumCrafts", "GetInboxNumItems", "GetNumAuctionItems", "GetNumGuildBankTabs", "GetGuildBankMoney", "GetNumBankSlots", "GetMerchantNumItems", "GetMoney", "GetItemCooldown" }) do _G[n] = zero end
SendChatMessage = function(t, ch) E.say("[" .. tostring(ch) .. "] " .. tostring(t)) end
C_ChatInfo = { RegisterAddonMessagePrefix = function() return true end, SendAddonMessage = function(p, m, ch, to) E.sent[#E.sent + 1] = { p, m, ch, to }; return 0 end, InChatMessagingLockdown = function() return false end, SendChatMessage = SendChatMessage }
E.sent = {}
C_QuestLog = { IsQuestFlaggedCompleted = function() return false end, GetTitleForQuestID = function() end, GetAllCompletedQuestIDs = function() return {} end }
C_Map = { GetBestMapForUnit = function() return 1 end, GetMapInfo = function() return { name = W.zone, mapType = 3, parentMapID = 0 } end, GetPlayerMapPosition = function() end, GetMapChildrenInfo = function() return {} end, GetWorldPosFromMapPos = function() return 0, CreateVector2D(0, 0) end }
C_AddOns = { LoadAddOn = none, IsAddOnLoaded = function() return false end, GetAddOnMetadata = function(a, k) return E.meta and E.meta[k] end }
GetAddOnMetadata, IsAddOnLoaded, LoadAddOn = C_AddOns.GetAddOnMetadata, C_AddOns.IsAddOnLoaded, none
C_RandomRoll = { RandomRoll = function() end }
function RandomRoll() end
function IsReagentBankUnlocked() return false end
function GetChannelList() end
DEFAULT_CHAT_FRAME = { AddMessage = function(_, t) E.say(t) end }
ChatFrame1 = DEFAULT_CHAT_FRAME
print = function(...) local t = {}; for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end E.say(table.concat(t, " ")) end
UIErrorsFrame = { AddMessage = function(_, t) E.say(t) end }
RaidWarningFrame = UIErrorsFrame; RaidBossEmoteFrame = UIErrorsFrame; ChatTypeInfo = setmetatable({}, { __index = function() return { r = 1, g = .3, b = .1 } end })
function RaidNotice_AddMessage(_, t) E.say("[aviso] " .. tostring(t)) end
function ChatFrame_OpenChat(t) E.say("[escribir] " .. tostring(t)) end
ChatFrame_SendTell = ChatFrame_OpenChat
function ChatFrame_AddMessageEventFilter() end
Settings = { RegisterCanvasLayoutCategory = function(f, n) return { GetID = function() return 1 end, ID = 1 } end, RegisterAddOnCategory = none, OpenToCategory = none }
function ToggleWorldMap() end
function ShowUIPanel(f) f:Show() end
function HideUIPanel(f) f:Hide() end
WorldMapFrame = CreateFrame("Frame", "WorldMapFrame", UIParent); WorldMapFrame:Hide(); WorldMapFrame.GetMapID = function() return 1 end; WorldMapFrame.SetMapID = none; WorldMapFrame.AddDataProvider = none; WorldMapFrame.GetCanvas = function(f) return f end; WorldMapFrame.pinPools = {}
CharacterFrame = CreateFrame("Frame", "CharacterFrame", UIParent); CharacterFrame:Hide()

-- diálogo de confirmación
local popup = CreateFrame("Frame", "StaticPopup1", UIParent); popup:SetSize(360, 130); popup:SetPoint("TOP", 0, -140); popup:SetFrameStrata("TOOLTIP"); popup._bd = {}; popup:SetBackdropColor(.05, .05, .07, .97); popup:SetBackdropBorderColor(.6, .5, .25, 1); popup:EnableMouse(true); popup:Hide()
popup.text = popup:CreateFontString(nil, "ARTWORK", "GameFontHighlight"); popup.text:SetPoint("TOPLEFT", 16, -16); popup.text:SetPoint("TOPRIGHT", -16, -16)
popup.editBox = CreateFrame("EditBox", nil, popup, "InputBoxTemplate"); popup.editBox:SetSize(300, 22); popup.editBox:SetPoint("BOTTOM", 0, 48); popup.EditBox = popup.editBox
popup.button1 = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate"); popup.button1:SetSize(130, 24); popup.button1:SetPoint("BOTTOMLEFT", 40, 14)
popup.button2 = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate"); popup.button2:SetSize(130, 24); popup.button2:SetPoint("BOTTOMRIGHT", -40, 14)
popup.GetEditBox = function() return popup.editBox end; popup.GetButton1 = function() return popup.button1 end
function StaticPopup_Show(which, a, b, data)
  local d = StaticPopupDialogs[which]; if not d then E.say("popup desconocido " .. tostring(which)) return end
  popup.which, popup.data = which, data
  popup.text:SetText((tostring(d.text):gsub("%%s", function() local v = a; a = b; return tostring(v or "") end)))
  popup.editBox:SetShown(d.hasEditBox and true or false); popup.editBox:SetText("")
  popup.button1:SetText(d.button1 or OKAY); popup.button2:SetShown(d.button2 ~= nil); popup.button2:SetText(d.button2 or "")
  popup.button1:SetScript("OnClick", function() local keep = d.OnAccept and d.OnAccept(popup, popup.data); if not keep then popup:Hide() end end)
  popup.button2:SetScript("OnClick", function() if d.OnCancel then d.OnCancel(popup, popup.data) end popup:Hide() end)
  popup:Show(); if d.hasEditBox then popup.editBox:SetFocus() end; if d.OnShow then d.OnShow(popup, data) end
  popup:SetHeight(popup.text:GetStringHeight() + (d.hasEditBox and 100 or 66))
  return popup
end
function StaticPopup_Hide() popup:Hide() end
function StaticPopup_Visible(w) return popup:IsShown() and popup.which == w and "StaticPopup1", popup end
function StaticPopup_Resize() end
function StaticPopup_FindVisible() return popup:IsShown() and popup end

-- Mezclas y vectores que usa HereBeDragons (mapa).
function CreateFromMixins(...) return Mixin({}, ...) end
function CreateVector2D(x, y) return { x = x, y = y, GetXY = function(s) return s.x, s.y end, SetXY = function(s, a, b) s.x, s.y = a, b end } end
function CreateFramePool(kind, parent, tmpl, reset)
  local P = { free = {}, used = {} }
  function P:Acquire() local f = table.remove(self.free); local new = not f; f = f or CreateFrame(kind, nil, parent, tmpl); self.used[f] = true; return f, new end
  function P:Release(f) if self.used[f] then self.used[f] = nil; self.free[#self.free + 1] = f; if reset then reset(self, f) else f:Hide(); f:ClearAllPoints() end end end
  function P:ReleaseAll() for f in pairs(self.used) do self:Release(f) end end
  function P:EnumerateActive() return pairs(self.used) end
  return P
end
function securecallfunction(f, ...) return f(...) end
function UnitPosition() return 0, 0, 0, W.instance and W.instance.map or 0 end
WorldMapFrame.RemoveAllPinsByTemplate = function() end; WorldMapFrame.AcquirePin = function() return CreateFrame("Frame", nil, WorldMapFrame) end; WorldMapFrame.EnumeratePinsByTemplate = function() return pairs({}) end
MapCanvasDataProviderMixin = { GetMap = function() return WorldMapFrame end }
