-- Rebirth Track · Reparto de botín por consejo (estilo RCLootCouncil)
-- El master looter (en Retail, que no tiene botín maestro, el líder de banda) abre un reparto con
-- los ítems de un jefe (al lootear el cadáver, o agregándolos de las bolsas con /rt reparto agregar
-- <link>). Cada jugador ve el ítem y lo que tiene equipado en esa ranura, y responde BiS · Mejora ·
-- Off-spec · Transmog · Pasar con una nota. El consejo (los rangos de la guild que dice la web, y el
-- master looter siempre) ve las respuestas junto a lo que sabe la web de cada uno (rango, asistencia
-- y botín recibido en 8 semanas, lo que ya sacó hoy) ordenadas con la misma prioridad que el sitio
-- (shared/lootPriority.ts), vota, y el master looter adjudica: con botín maestro el addon entrega el
-- ítem (GiveMasterLoot); si no, avisa a quién comerciárselo. Lo que nadie pide va a desencantar o al
-- banco.
--
-- Todo viaja por el canal de addons de la banda (prefijo RTLC) y cada addon que lo oye lo anota en
-- RebirthTrackDB.council, así lo sube a rebirthknights.fun cualquiera que tenga la app (el sitio lo
-- junta por reparto e ítem y descarta lo repetido). El estado del reparto se arma de nuevo con esas
-- líneas, así que un /reload no lo pierde. La web devuelve sus datos en Plans.lua (RebirthTrackCouncil).
--
-- Líneas (sin «|», que WoW escapa; el dueño es el GUID del master looter):
--   lc1;ml;hora;reparto;nombre del ML;instancia;dificultad;encuentro;jefe;nombre de la instancia
--   ld1;ml;hora;reparto;n;ítem (item:…);ilvl;ranura (INVTYPE_…);quién lo looteó
--   lr1;ml;hora;reparto;n;jugador;respuesta;ilvl que gana;equipado (id@ilvl,…);nota
--   lv1;ml;hora;reparto;n;quién vota;a quién;1 (vota) | 0 (saca el voto)
--   la1;ml;hora;reparto;n;a quién (vacío = nadie);respuesta;ml | trade | de | bank;quién adjudicó
--   lo1;ml;hora;reparto;n          (el ML abrió el ítem a todos: cualquiera responde aunque no sea su armadura)
--   lx1;ml;hora;reparto                                                            (se cerró)
--   ln1;ml;hora;reparto;n;tirada;quiénes (nombres cortos en minúscula, «,»; vacío = toda la banda);segundos
--   le1;ml;hora;reparto;n;tirada                                       (el master looter cerró esa tirada)
--   lt1;ml;hora;reparto;n;tirada;quién;número;marca   (lo ve cada addon en el chat; «» cuenta, rep = otra vez,
--                                                      out = no habilitado, late = después del cierre, rng = otro rango)
-- Tiradas de dados: una por ítem que salió y no se entregó. Solo el master looter las habilita («D;…»), elige
-- quiénes tiran y cuenta la primera 1-100 de cada uno; para volver a tirar habilita otra («E;…» la cierra).
-- Por el canal va lo mismo sin tipo, dueño ni hora: "S;…" (lc1, con el GUID del ML al final), "I;…",
-- "R;…", "V;…", "A;…", "O;reparto;n", "X;reparto" y "Q;reparto" (el que llegó tarde pide que se lo manden de nuevo).
-- Los jugadores son «Nombre-Reino» (el reino sin espacios, como lo da el juego).
--
-- Retail y WoW Forever restringen los mensajes de addon en instancias: se mandan fuera de combate
-- (y fuera de un encuentro), y si el juego igual los rechaza, el master looter anuncia los ítems en
-- el chat de banda y cada uno responde por susurro («1 bis», «2 mejora con nota»).
local ADDON, ns = ...
ns = ns or {}

local PREFIX = "RTLC"
local KINDS = { "bis", "upgrade", "offspec", "transmog", "pass" }
local KIND_ORDER = { bis = 1, upgrade = 2, offspec = 3, transmog = 4, pass = 5 }
local MAX_LINES, MAX_ROWS, KEEP_OPEN = 4000, 20, 6 * 3600
local FOREVER = WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18) -- WoW Forever: no existe desencantar
local RESTRICTED = WOW_PROJECT_ID == (WOW_PROJECT_MAINLINE or 1) or WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18)

local TX = {
  es = {
    histBtn = "Historial", histClick = "Clic: ver su historial",
    title = "Reparto de botín", respond = "Botín: ¿lo querés?", item = "Ítem %d de %d", noItem = "Sin ítems.",
    bis = "BiS", upgrade = "Mejora", offspec = "Off-spec", transmog = "Transmog", pass = "Pasar",
    note = "Nota (opcional):", youHave = "Tenés: %s", nothing = "nada en esa ranura", answered = "Respondiste: %s",
    start = "Repartir (%d)", add = "agregado al reparto: %s", noLink = "pegá el link del ítem: /rt reparto agregar [ítem]",
    notML = "solo el master looter (o el líder de banda) abre el reparto.", none = "No hay un reparto abierto.",
    vote = "Votar", unvote = "Quitar", give = "Dar", de = "Desencantar", bank = "Al banco", close = "Cerrar reparto",
    awarded = "Adjudicado a %s (%s)", toDE = "A desencantar", toBank = "Al banco", noAnswers = "Nadie respondió todavía.",
    votes = "votos %d", today = "hoy %d", hist = "%d/%d", knight = "Caballero", recruit = "Recluta", renegade = "Renegado",
    opened = "%s abrió un reparto: %d ítem(s). /rt reparto para verlo.", closed = "Reparto cerrado.",
    tradeIt = "comerciale %s a %s.", lootIt = "abrí el cadáver para entregar %s a %s.",
    blocked = "el juego no deja mandar mensajes de addon acá: anuncio los ítems en el chat de banda y se responde por susurro.",
    chatItems = "[Rebirth Track] Reparto: %s · susurrame «número respuesta nota» (bis, mejora, off, transmo, paso).",
    chatAward = "[Rebirth Track] %s para %s (%s)", chatDE = "[Rebirth Track] %s: a desencantar", chatBank = "[Rebirth Track] %s: al banco de la guild",
    council = "Consejo", prev = "<", next = ">", whisperOk = "Anotado: %s para el ítem %d.",
    notYours = "No es tu tipo de armadura (%s): solo podés pasar, salvo que el master looter lo abra a todos.",
    openAll = "Abrir a todos", opened2 = "Abierto a todos", offArmor = "otra armadura",
    cloth = "tela", leather = "cuero", mail = "malla", plate = "placa",
    colPlayer = "Jugador", colResp = "Respuesta", colIlvl = "ilvl", colHas = "Tiene", colRecv = "Recib.", colVotes = "Votos",
    colDice = "Dados", roundBtn = "Habilitar tirada", roundAgain = "Habilitar otra tirada", closeRound = "Cerrar tirada",
    rAsked = "Los que pidieron (%d)", rBis = "Solo BiS (%d)", rTied = "Los empatados (%d)", rAll = "Toda la banda", rWho = "¿Quiénes tiran?",
    everyone = "toda la banda", chatRound = "[Rebirth Track] Tirada %d por %s: %s (%d s). Cuenta la primera de cada uno.",
    roundOpen = "Tirada %d abierta", roundClosed = "Tirada %d cerrada", waiting = "esperando…", outRound = "fuera",
    tip_bis = "Es lo mejor para tu personaje en esa ranura.", tip_upgrade = "Te mejora, aunque no sea lo mejor.",
    tip_offspec = "Para tu otro rol (off-spec).", tip_transmog = "Solo por la apariencia.", tip_pass = "No lo querés.",
    tipVote = "Tu voto (consejo) para darle el ítem a esta persona. Clic otra vez para sacarlo.",
    tipGive = "Le adjudica el ítem: con botín maestro se lo entrega; si no, avisa a quién comerciárselo.",
    tipOpenAll = "Deja que lo pida cualquiera, aunque no sea su tipo de armadura.",
    tipDe = "Nadie lo quiere: va a desencantar.", tipBank = "Nadie lo quiere: va al banco de la guild.",
    tipClose = "Termina el reparto para todos.", tipHist = "Lo que recibió cada uno en las últimas 8 semanas.",
    tipRound = "Habilita una tirada de dados para este ítem: elegís quiénes tiran y cuenta la primera de cada uno.",
    tipCloseRound = "Cierra la tirada: las que lleguen después no cuentan.",
  },
  en = {
    histBtn = "History", histClick = "Click: see their history",
    title = "Loot council", respond = "Loot: do you want it?", item = "Item %d of %d", noItem = "No items.",
    bis = "BiS", upgrade = "Upgrade", offspec = "Off-spec", transmog = "Transmog", pass = "Pass",
    note = "Note (optional):", youHave = "You have: %s", nothing = "nothing in that slot", answered = "You answered: %s",
    start = "Distribute (%d)", add = "added to the council: %s", noLink = "paste the item link: /rt loot add [item]",
    notML = "only the master looter (or the raid leader) opens the council.", none = "No council is open.",
    vote = "Vote", unvote = "Unvote", give = "Award", de = "Disenchant", bank = "To bank", close = "Close council",
    awarded = "Awarded to %s (%s)", toDE = "To disenchant", toBank = "To the bank", noAnswers = "No answers yet.",
    votes = "votes %d", today = "today %d", hist = "%d/%d", knight = "Knight", recruit = "Recruit", renegade = "Renegade",
    opened = "%s opened a council: %d item(s). /rt loot to see it.", closed = "Council closed.",
    tradeIt = "trade %s to %s.", lootIt = "open the corpse to hand %s to %s.",
    blocked = "the game blocks addon messages here: announcing the items in raid chat, answers by whisper.",
    chatItems = "[Rebirth Track] Council: %s · whisper me «number answer note» (bis, upgrade, off, transmog, pass).",
    chatAward = "[Rebirth Track] %s to %s (%s)", chatDE = "[Rebirth Track] %s: disenchant", chatBank = "[Rebirth Track] %s: guild bank",
    council = "Council", prev = "<", next = ">", whisperOk = "Noted: %s for item %d.",
    notYours = "Not your armor type (%s): you can only pass, unless the master looter opens it to everyone.",
    openAll = "Open to all", opened2 = "Open to everyone", offArmor = "other armor",
    cloth = "cloth", leather = "leather", mail = "mail", plate = "plate",
    colPlayer = "Player", colResp = "Response", colIlvl = "ilvl", colHas = "Has", colRecv = "Recv.", colVotes = "Votes",
    colDice = "Dice", roundBtn = "Open a roll", roundAgain = "Open another roll", closeRound = "Close roll",
    rAsked = "Those who asked (%d)", rBis = "BiS only (%d)", rTied = "The tied ones (%d)", rAll = "Whole raid", rWho = "Who rolls?",
    everyone = "the whole raid", chatRound = "[Rebirth Track] Roll %d for %s: %s (%d s). Only the first roll of each counts.",
    roundOpen = "Roll %d open", roundClosed = "Roll %d closed", waiting = "waiting…", outRound = "out",
    tip_bis = "Best in slot for your character.", tip_upgrade = "An upgrade, even if not the best.",
    tip_offspec = "For your other spec.", tip_transmog = "Only for the looks.", tip_pass = "You don't want it.",
    tipVote = "Your council vote to give the item to this player. Click again to remove it.",
    tipGive = "Awards the item: with master loot it hands it over; otherwise it says who to trade it to.",
    tipOpenAll = "Lets anyone ask for it, even if it's not their armor type.",
    tipDe = "Nobody wants it: disenchant.", tipBank = "Nobody wants it: guild bank.",
    tipClose = "Ends the council for everyone.", tipHist = "What everyone received in the last 8 weeks.",
    tipRound = "Opens a dice roll for this item: you pick who rolls and only each one's first roll counts.",
    tipCloseRound = "Closes the roll: later rolls don't count.",
  },
}
local function T(k) local l = ns.lang and ns.lang() or "es"; return (TX[l] or TX.es)[k] or TX.es[k] or k end
local function say(msg) if ns.say then ns.say(msg) else print(msg) end end

-- ── Utilidades ───────────────────────────────────────────────────────────────────────────
local function tok(s) return (tostring(s == nil and "" or s):gsub("[|;\n\r\"]", " ")) end
local function note(s) return (tok(s):gsub("[,@]", " "):sub(1, 80)) end
local function split(s)
  local out = {}
  for part in (s .. ";"):gmatch("([^;]*);") do out[#out + 1] = part end
  return out
end
local function realm() return (GetNormalizedRealmName and GetNormalizedRealmName()) or (GetRealmName() or ""):gsub("[%s%-']", "") end
-- «Nombre-Reino» siempre con reino (el juego lo omite para el propio).
local function full(name)
  if not name or name == "" then return "" end
  if name:find("-", 1, true) then return name end
  return name .. "-" .. realm()
end
local function short(name) return (tostring(name or ""):gsub("%-.*", "")) end
local function meFull() return full(UnitName("player")) end
local function itemString(link)
  local s = tostring(link or ""):match("(item:[%-%d:]+)")
  return s and s:gsub(":+$", "") or nil
end
local function itemId(s) return tonumber(tostring(s or ""):match("item:(%d+)")) end
local function itemInfo(s)
  if not s or not GetItemInfo then return nil end
  local ok, name, link, q, ilvl, _, _, _, _, equipLoc, icon, _, classID, subclassID = pcall(GetItemInfo, s)
  if not ok or not name then return nil end
  local detailed = (C_Item and C_Item.GetDetailedItemLevelInfo and C_Item.GetDetailedItemLevelInfo(link))
    or (GetDetailedItemLevelInfo and GetDetailedItemLevelInfo(link))
  return { name = name, link = link, quality = q, ilvl = detailed or ilvl or 0, equipLoc = equipLoc or "", icon = icon,
    classID = classID, subclassID = subclassID }
end
local function linkOf(s) local i = itemInfo(s); return i and i.link or s or "?" end

-- Armadura: cada clase pide la de su tipo principal (la placa no es para un mago, ni la tela para un
-- guerrero). Si no es la suya solo puede pasar, salvo que el master looter abra el ítem a todos.
-- Capas, cuellos, anillos, abalorios, escudos y lo de la mano izquierda no cuentan.
local ARMOR = { 1, 2, 3, 4 } -- subclases de armadura (classID 4): tela, cuero, malla, placa
local ARMOR_NAMES = { [1] = "cloth", [2] = "leather", [3] = "mail", [4] = "plate" }
local CLASS_ARMOR = { WARRIOR = 4, PALADIN = 4, DEATHKNIGHT = 4, HUNTER = 3, SHAMAN = 3, EVOKER = 3,
  ROGUE = 2, DRUID = 2, MONK = 2, DEMONHUNTER = 2, MAGE = 1, PRIEST = 1, WARLOCK = 1 }
local ARMOR_SLOTS = { INVTYPE_HEAD = true, INVTYPE_SHOULDER = true, INVTYPE_CHEST = true, INVTYPE_ROBE = true,
  INVTYPE_WAIST = true, INVTYPE_LEGS = true, INVTYPE_FEET = true, INVTYPE_WRIST = true, INVTYPE_HAND = true }
-- Tipo de armadura que pide el ítem (1 a 4) o nil si no es armadura con tipo.
local function armorOf(info)
  if not info or info.classID ~= 4 or not ARMOR_SLOTS[info.equipLoc or ""] then return nil end
  return ARMOR[info.subclassID or 0] and info.subclassID or nil
end
-- ¿Esa clase (token del juego: WARRIOR, MAGE…) usa ese ítem? nil = no se sabe (se deja responder).
local function canUse(info, classToken)
  local need = armorOf(info)
  local has = classToken and CLASS_ARMOR[classToken]
  if not need or not has then return nil end
  return need == has
end
local function classOf(name)
  if not UnitClass then return nil end
  if full(name):lower() == full(UnitName("player")):lower() then return select(2, UnitClass("player")) end
  local ok, _, token = pcall(UnitClass, short(name))
  if ok and token then return token end
  ok, _, token = pcall(UnitClass, name)
  return ok and token or nil
end

-- Ranuras del personaje por tipo de ítem.
local SLOTS = {
  INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_BODY = { 4 }, INVTYPE_CHEST = { 5 },
  INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 },
  INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
  INVTYPE_WEAPON = { 16, 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
  INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_HOLDABLE = { 17 }, INVTYPE_RANGED = { 18, 16 }, INVTYPE_RANGEDRIGHT = { 18, 16 },
  INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
-- Lo que tengo puesto en la ranura del ítem: "id@ilvl,…" y cuánto ilvl gano contra lo peor de ahí
-- (sin ranura, como los tokens: nil).
local function equippedFor(equipLoc, ilvl)
  local slots = SLOTS[equipLoc or ""]
  if not slots or not GetInventoryItemLink then return "", nil end
  local parts, worst = {}, nil
  for _, slot in ipairs(slots) do
    local link = GetInventoryItemLink("player", slot)
    local i = link and itemInfo(link)
    if i then
      parts[#parts + 1] = (itemId(link) or 0) .. "@" .. (i.ilvl or 0)
      worst = math.min(worst or math.huge, i.ilvl or 0)
    elseif slot ~= 18 or #slots == 1 then
      worst = 0 -- ranura vacía: todo es mejora
    end
  end
  if not ilvl or ilvl == 0 then return table.concat(parts, ","), nil end
  return table.concat(parts, ","), math.floor(ilvl - (worst or 0))
end

-- ── Lo que manda la web (Plans.lua → RebirthTrackCouncil) ────────────────────────────────
--   RebirthTrackCouncil = { at = hora, ranks = { 0, 1 }, players = { forever = { "Nombre-Reino;rango;asistidas;recibidos", … }, … } }
-- Por versión de WoW (la propia sale de WOW_PROJECT_ID); rango = knight | recruit | renegade, como en
-- la prioridad del sitio. El reino se compara sin espacios, guiones ni apóstrofos.
local GAMES = { [1] = "retail", [2] = "era", [5] = "anniversary", [11] = "classic", [14] = "classic", [19] = "classic", [18] = "forever" }
local function playerKey(name)
  local n, r = tostring(name or ""):match("^([^%-]+)%-?(.*)$")
  return ((n or "") .. "-" .. (r or ""):gsub("[%s%-'%.]", "")):lower()
end
local webPlayers, webAt
local function web()
  local src = RebirthTrackCouncil
  if type(src) ~= "table" or type(src.players) ~= "table" then return {} end
  if webPlayers and webAt == src.at then return webPlayers end
  webPlayers, webAt = {}, src.at
  local list = src.players[GAMES[WOW_PROJECT_ID or 0] or ""] or (src.players[1] and src.players) or {}
  for _, line in ipairs(list) do
    local f = split(tostring(line))
    if f[1] and f[1] ~= "" then
      webPlayers[playerKey(f[1])] = { rank = f[2] ~= "" and f[2] or nil, attended = tonumber(f[3]) or 0, received = tonumber(f[4]) or 0 }
    end
  end
  return webPlayers
end

-- Rango en la guild de alguien («Nombre-Reino») con la lista de miembros del juego.
local function guildRank(name)
  if not GetNumGuildMembers or not IsInGuild or not IsInGuild() then return nil end
  local want = full(name):lower()
  for i = 1, GetNumGuildMembers() or 0 do
    local n, _, rankIndex = GetGuildRosterInfo(i)
    if n and full(n):lower() == want then return rankIndex end
  end
  return nil
end
local function councilRanks()
  local src = RebirthTrackCouncil
  local out = {}
  for _, r in ipairs(type(src) == "table" and src.ranks or { 0, 1 }) do out[tonumber(r) or -1] = true end
  return out
end

-- ── Prioridad (la misma que shared/lootPriority.ts del sitio) ────────────────────────────
-- 0) el Renegado va último siempre; 1) le sirve (mejora, o sin datos de equipo) antes que a quien no
-- le sube; 2) Caballero antes que Recluta; 3) no sacó nada hoy; 4) menos botín por raid asistida;
-- 5) más mejora. Acá además manda la respuesta: BiS antes que Mejora, etc.
local RANK_ORDER = { knight = 0, recruit = 1, renegade = 2 }
local function priorityLess(a, b)
  local function rank(c) return RANK_ORDER[c.rank or "recruit"] or 1 end
  local function renegade(c) return c.rank == "renegade" and 1 or 0 end
  local function tier(c) return (c.delta == nil or c.delta > 0) and 0 or 1 end
  local function ratio(c) return c.received / math.max(1, c.attended) end
  local keys = {
    { renegade(a), renegade(b) }, { tier(a), tier(b) }, { rank(a), rank(b) }, { a.today, b.today },
    { ratio(a), ratio(b) }, { -(a.delta or 0), -(b.delta or 0) },
  }
  for _, k in ipairs(keys) do if k[1] ~= k[2] then return k[1] < k[2] end end
  return false
end
ns.councilPriorityLess = priorityLess

-- ── Estado: se arma con las líneas anotadas ──────────────────────────────────────────────
local state = { sessions = {}, order = {} } -- reparto → { ml, mlName, items = { [n] = {…} }, closed }
local seen = {}

local function lines()
  local d = ns.db and ns.db() or {}
  d.council = d.council or {}
  return d.council
end

local function getSession(sid) return state.sessions[sid] end
local function getItem(sid, n)
  local s = state.sessions[sid]
  if not s then return nil end
  s.items[n] = s.items[n] or { n = n, responses = {}, votes = {}, rounds = {} }
  s.items[n].rounds = s.items[n].rounds or {}
  return s.items[n]
end

-- Aplica una línea (tipo, dueño, hora, campos) al estado.
local function apply(kind, owner, at, f)
  local sid = f[1]
  if kind == "lc1" then
    if not state.sessions[sid] then state.order[#state.order + 1] = sid end
    state.sessions[sid] = state.sessions[sid] or { items = {} }
    local s = state.sessions[sid]
    s.sid, s.ml, s.mlName, s.at = sid, owner, f[2], at
    s.instanceId, s.difficulty, s.encounterId, s.boss, s.instance = tonumber(f[3]), tonumber(f[4]), tonumber(f[5]), f[6], f[7]
    return
  end
  local s = state.sessions[sid]
  if not s then return end
  if kind == "lx1" then s.closed = true; return end
  local it = getItem(sid, tonumber(f[2]) or 0)
  if kind == "ld1" then
    it.item, it.ilvl, it.equipLoc, it.looter = f[3], tonumber(f[4]) or 0, f[5], f[6]
  elseif kind == "lr1" then
    it.responses[f[3]] = { kind = f[4], delta = tonumber(f[5]), eq = f[6], note = f[7], at = at }
  elseif kind == "lv1" then
    it.votes[f[3]] = it.votes[f[3]] or {}
    it.votes[f[3]][f[4]] = f[5] == "1" or nil
  elseif kind == "la1" then
    it.award = { to = f[3], kind = f[4], how = f[5], by = f[6], at = at }
  elseif kind == "lo1" then
    it.open = true
  elseif kind == "ln1" then
    local who
    if (f[4] or "") ~= "" then who = {}; for w in f[4]:gmatch("[^,]+") do who[w] = true end end
    local r = tonumber(f[3]) or (#it.rounds + 1)
    it.rounds[r] = { r = r, who = who, at = at, secs = tonumber(f[5]) or 60, rolls = {} }
  elseif kind == "le1" then
    local r = it.rounds[tonumber(f[3]) or 0]
    if r then r.closed = r.closed or at end
  elseif kind == "lt1" then
    local r = it.rounds[tonumber(f[3]) or 0]
    if r then table.insert(r.rolls, { w = f[4], n = tonumber(f[5]) or 0, flag = f[6] or "", at = at }) end
  end
end

-- Anota una línea (si no estaba) y la aplica.
local function record(kind, owner, payload, at)
  local key = kind .. ";" .. owner .. ";" .. payload
  if kind == "lv1" or kind == "lr1" or kind == "lt1" then key = key .. ";" .. (at or time()) end -- votos, respuestas y dados se repiten
  if seen[key] then return false end
  seen[key] = true
  local t = math.floor(at or time())
  local L = lines()
  L[#L + 1] = kind .. ";" .. owner .. ";" .. t .. ";" .. payload
  while #L > MAX_LINES do table.remove(L, 1) end
  apply(kind, owner, t, split(payload))
  return true
end

-- Al cargar (o tras un /reload) se rearma el estado con lo anotado.
local function rebuild()
  state.sessions, state.order, seen = {}, {}, {}
  for _, line in ipairs(lines()) do
    local kind, owner, at, payload = line:match("^(l%a1);([^;]*);(%d+);(.*)$")
    if kind then
      local key = kind .. ";" .. owner .. ";" .. payload
      if kind == "lv1" or kind == "lr1" or kind == "lt1" then key = key .. ";" .. at end
      seen[key] = true
      apply(kind, owner, tonumber(at), split(payload))
    end
  end
end

-- El reparto abierto más nuevo (de hace menos de 6 h).
local function current()
  for i = #state.order, 1, -1 do
    local s = state.sessions[state.order[i]]
    if s and not s.closed and time() - (s.at or 0) < KEEP_OPEN then return s end
  end
  return nil
end

local function isML(s) return s and s.ml == UnitGUID("player") end
local function isCouncil(s, name)
  if s and full(s.mlName) == full(name) then return true end
  local r = guildRank(name)
  return r ~= nil and councilRanks()[r] == true
end

-- ── Canal de la banda ────────────────────────────────────────────────────────────────────
local queue, pumping, failures, blocked = {}, false, 0, false
local function channel()
  if IsInRaid and IsInRaid() then return "RAID" end
  if IsInGroup and IsInGroup() then return "PARTY" end
  return nil
end
local function paused()
  if InCombatLockdown and InCombatLockdown() then return true end
  return RESTRICTED and IsEncounterInProgress and IsEncounterInProgress() and true or false
end
-- Manda y devuelve si el juego lo aceptó (12.0 devuelve un código; 0 = bien; los clásicos, nada).
local function rawSend(msg, chan)
  local ok, res
  if C_ChatInfo and C_ChatInfo.SendAddonMessage then ok, res = pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, chan)
  elseif SendAddonMessage then ok, res = pcall(SendAddonMessage, PREFIX, msg, chan)
  else return false end
  if not ok or res == false then return false end
  if type(res) == "number" and res ~= 0 then return false end
  return true
end
local pump
function pump()
  if #queue == 0 then pumping = false; return end
  if paused() then C_Timer.After(3, pump); return end
  local chan = channel()
  if not chan then queue = {}; pumping = false; return end
  local m = table.remove(queue, 1)
  if rawSend(m.msg, chan) then
    failures = 0
  else
    failures = failures + 1
    m.tries = (m.tries or 0) + 1
    if m.tries < 3 then table.insert(queue, 1, m) end
    if failures >= 2 and not blocked then blocked = true; if ns.councilOnBlocked then ns.councilOnBlocked() end end
  end
  C_Timer.After(0.25, pump)
end
local function send(msg)
  if not channel() or #queue >= 400 then return end
  queue[#queue + 1] = { msg = msg }
  if not pumping then pumping = true; C_Timer.After(0, pump) end
end

-- ── Acciones (lo propio se anota al toque; lo de los demás llega por el canal) ───────────
local refresh -- ventanas

local function payloadS(s, guid)
  return table.concat({ s.sid, tok(s.mlName), s.instanceId or 0, s.difficulty or 0, s.encounterId or 0, tok(s.boss), tok(s.instance), guid }, ";")
end

local function lc1(s) return table.concat({ s.sid, tok(s.mlName), s.instanceId or 0, s.difficulty or 0, s.encounterId or 0, tok(s.boss), tok(s.instance) }, ";") end

-- Abre un reparto con los ítems (item:… y quién lo looteó).
local lastBoss = {}
local function openSession(items)
  if #items == 0 then return nil end
  local guid = UnitGUID("player")
  local name, _, difficulty, _, _, _, _, instanceId = GetInstanceInfo()
  local s = {
    sid = string.format("%x", time()), mlName = meFull(), instanceId = instanceId or 0, difficulty = difficulty or 0,
    encounterId = (time() - (lastBoss.at or 0) < 600) and lastBoss.id or 0,
    boss = (time() - (lastBoss.at or 0) < 600) and lastBoss.name or "", instance = name or "",
  }
  while state.sessions[s.sid] do s.sid = string.format("%x", tonumber(s.sid, 16) + 1) end
  record("lc1", guid, lc1(s))
  send("S;" .. payloadS(s, guid))
  for n, it in ipairs(items) do
    local info = itemInfo(it.item) or {}
    local p = table.concat({ s.sid, n, it.item, info.ilvl or 0, info.equipLoc or "", tok(it.looter or "") }, ";")
    record("ld1", guid, p)
    send("I;" .. p)
  end
  if blocked and ns.councilAnnounceChat then ns.councilAnnounceChat(state.sessions[s.sid]) end
  return state.sessions[s.sid]
end

-- Si ese jugador puede pedir el ítem (o solo pasar).
local function allowed(it, name, kind)
  if kind == "pass" or it.open then return true end
  return canUse(itemInfo(it.item), classOf(name)) ~= false
end

local function openToAll(s, n)
  local it = s and s.items[n]
  if not it or not isML(s) or it.open then return end
  local p = s.sid .. ";" .. n
  record("lo1", s.ml, p)
  send("O;" .. p)
end

local function respond(s, n, kind, txt)
  local it = s and s.items[n]
  if not it or not KIND_ORDER[kind] or not allowed(it, meFull(), kind) then return end
  local eq, delta = equippedFor(it.equipLoc, it.ilvl)
  local p = table.concat({ s.sid, n, meFull(), kind, delta or "", eq, note(txt) }, ";")
  record("lr1", s.ml, p)
  send("R;" .. p)
end

local function vote(s, n, candidate, on)
  local p = table.concat({ s.sid, n, meFull(), candidate, on and 1 or 0 }, ";")
  record("lv1", s.ml, p)
  send("V;" .. p)
end

-- Entrega con botín maestro si el cadáver está abierto; si no, queda pendiente para el próximo.
local pendingDelivery = {}
local function deliver(item, winner)
  if not GiveMasterLoot or not GetNumLootItems or not GetMasterLootCandidate then return false end
  local id = itemId(item)
  for slot = 1, GetNumLootItems() or 0 do
    local link = GetLootSlotLink and GetLootSlotLink(slot)
    if link and itemId(link) == id then
      for i = 1, 40 do
        local cand = GetMasterLootCandidate(slot, i)
        if cand and full(cand):lower() == full(winner):lower() then GiveMasterLoot(slot, i); return true end
      end
    end
  end
  return false
end
local function masterLoot()
  local method
  if C_PartyInfo and C_PartyInfo.GetLootMethod then method = C_PartyInfo.GetLootMethod()
  elseif GetLootMethod then method = GetLootMethod() end
  return method == "master" or (Enum and Enum.LootMethod and method == Enum.LootMethod.Masterlooter) or false
end

local function chat(msg)
  if not channel() or not SendChatMessage then return end
  pcall(SendChatMessage, msg, channel())
end

local function award(s, n, winner, kind, how)
  local it = s and s.items[n]
  if not it or not isML(s) then return end
  how = how or (winner ~= "" and (masterLoot() and "ml" or "trade")) or (FOREVER and "bank" or "de")
  local p = table.concat({ s.sid, n, tok(winner), kind or "", how, meFull() }, ";")
  record("la1", s.ml, p)
  send("A;" .. p)
  local link = linkOf(it.item)
  if how == "de" then chat(T("chatDE"):format(link))
  elseif how == "bank" then chat(T("chatBank"):format(link))
  else
    chat(T("chatAward"):format(link, short(winner), T(kind ~= "" and kind or "pass")))
    if how == "ml" then
      if not deliver(it.item, winner) then
        pendingDelivery[#pendingDelivery + 1] = { item = it.item, winner = winner }
        say(T("lootIt"):format(link, short(winner)))
      end
    else
      say(T("tradeIt"):format(link, short(winner)))
    end
  end
end

local function closeSession(s)
  if not s or not isML(s) then return end
  record("lx1", s.ml, s.sid)
  send("X;" .. s.sid)
  say(T("closed"))
end

-- ── Tiradas de dados que habilita el master looter ─────────────────────────────────────
local ROUND_SECS, LATE = 60, 30
local function lkey(name) return short(name):lower() end
local function roundIsOpen(r, now)
  return r and not r.closed and (now or time()) <= r.at + r.secs
end
-- La tirada abierta del reparto (hay una sola a la vez): reparto, n, ítem y tirada.
local function openRound(now)
  local s = current()
  if not s then return nil end
  for n, it in pairs(s.items) do
    for _, r in pairs(it.rounds or {}) do if roundIsOpen(r, now) then return s, n, it, r end end
  end
  return nil
end
-- La última que se cerró hace poco (para marcar «después del cierre»).
local function recentRound(now)
  local s = current()
  if not s then return nil end
  local best
  for n, it in pairs(s.items) do
    for _, r in pairs(it.rounds or {}) do
      local ends = r.closed or (r.at + r.secs)
      if now - ends <= LATE and (not best or ends > best.ends) then best = { n = n, it = it, r = r, ends = ends } end
    end
  end
  if best then return s, best.n, best.it, best.r end
end
-- Lo que sacó cada uno en esa tirada (la primera que cuenta) y quién va ganando.
local function roundResult(r)
  local by, best, top = {}, -1, {}
  for _, t in ipairs(r and r.rolls or {}) do
    if t.flag == "" and not by[t.w] then
      by[t.w] = t.n
      if t.n > best then best, top = t.n, { t.w } elseif t.n == best then top[#top + 1] = t.w end
    end
  end
  return by, top, best >= 0 and best or nil
end
local function closeRound(s, n, r)
  if not s or not isML(s) or not r or r.closed then return end
  local p = table.concat({ s.sid, n, r.r }, ";")
  record("le1", s.ml, p)
  send("E;" .. p)
  if refresh then refresh() end
end
-- Quiénes pueden tirar según lo que elige el master looter.
local function roundChoices(s, n)
  local it = s and s.items[n]
  if not it then return {} end
  local asked, bis = {}, {}
  for name, rr in pairs(it.responses) do
    if rr.kind ~= "pass" then asked[#asked + 1] = lkey(name) end
    if rr.kind == "bis" then bis[#bis + 1] = lkey(name) end
  end
  table.sort(asked); table.sort(bis)
  local out = {}
  if #asked > 0 then out[#out + 1] = { T("rAsked"):format(#asked), asked } end
  if #bis > 0 and #bis < #asked then out[#out + 1] = { T("rBis"):format(#bis), bis } end
  it.rounds = it.rounds or {}
  local last = it.rounds[#it.rounds]
  if last and not roundIsOpen(last) then
    local _, top = roundResult(last)
    if #top > 1 then out[#out + 1] = { T("rTied"):format(#top), top } end
  end
  out[#out + 1] = { T("rAll"), nil }
  return out
end
local function startRound(s, n, who)
  local it = s and s.items[n]
  if not it or not isML(s) or it.award or s.closed then return nil end
  it.rounds = it.rounds or {}
  local _, on, _, open = openRound()
  if open then closeRound(s, on, open) end
  local r = #it.rounds + 1
  local p = table.concat({ s.sid, n, r, who and table.concat(who, ",") or "", ROUND_SECS }, ";")
  record("ln1", s.ml, p)
  send("D;" .. p)
  local names = {}
  for _, w in ipairs(who or {}) do names[#names + 1] = w:sub(1, 1):upper() .. w:sub(2) end
  chat(T("chatRound"):format(r, linkOf(it.item), who and table.concat(names, ", ") or T("everyone"), ROUND_SECS))
  local round = it.rounds[r]
  C_Timer.After(ROUND_SECS + 1, function() if not round.closed and time() >= round.at + round.secs then closeRound(s, n, round) end end)
  if ns.rollsRound then pcall(ns.rollsRound, { s = s, n = n, it = it, r = round, link = linkOf(it.item) }) end
  if refresh then refresh() end
  return round
end
local function canRoll(r, name)
  if not roundIsOpen(r) then return false end
  local k = lkey(name or UnitName("player"))
  if r.who and not r.who[k] then return false end
  local by = roundResult(r)
  return by[k] == nil
end

-- Una tirada del chat (/roll) — Rolls.lua la pasa por acá antes que nada. Si hay una tirada habilitada,
-- se anota en ella con su marca; con botín maestro y sin tirada habilitada, no cuenta.
function ns.councilRoll(who, num, lo, hi)
  local now = time()
  local s, n, it, r = openRound(now)
  local flag
  if r then
    local k = lkey(who)
    if r.who and not r.who[k] then flag = "out"
    elseif lo ~= 1 or hi ~= 100 then flag = "rng"
    elseif roundResult(r)[k] ~= nil then flag = "rep"
    else flag = "" end
  else
    s, n, it, r = recentRound(now)
    if r then flag = "late" end
  end
  if not r then return masterLoot() and { none = true } or nil end
  record("lt1", s.ml, table.concat({ s.sid, n, r.r, lkey(who), num, flag }, ";"), now)
  if flag == "" and isML(s) and r.who then
    local by, all = roundResult(r), true
    for w in pairs(r.who) do if by[w] == nil then all = false end end
    if all then closeRound(s, n, r) end
  end
  if refresh then refresh() end
  return { s = s, n = n, it = it, r = r, flag = flag, link = linkOf(it.item) }
end
function ns.councilRoundState(sid, n, round)
  local s = state.sessions[sid]
  local it = s and s.items[n]
  local r = it and it.rounds[round]
  if not r then return nil end
  local by, top, best = roundResult(r)
  return { open = roundIsOpen(r), canRoll = canRoll(r), by = by, top = top, best = best, who = r.who, awarded = it.award ~= nil }
end

-- Mensaje de otro addon.
local asked = {}
local function onMessage(prefix, msg, chan, sender)
  if prefix ~= PREFIX or type(msg) ~= "string" then return end
  sender = full(sender)
  if sender:lower() == meFull():lower() then return end
  local kind, rest = msg:match("^(%u);(.*)$")
  if not kind then return end
  local f = split(rest)
  if kind == "S" then
    local guid = f[8]
    if not guid or not guid:match("^Player%-[%w%-]+$") or full(f[2]):lower() ~= sender then return end
    local isNew = not state.sessions[f[1]]
    record("lc1", guid, table.concat(f, ";", 1, 7))
    if isNew then C_Timer.After(1, function()
      local s = state.sessions[f[1]]
      local count = 0
      for _ in pairs(s and s.items or {}) do count = count + 1 end
      say(T("opened"):format(short(sender), count))
      if refresh then refresh(true) end
    end) end
    return
  end
  local s = state.sessions[f[1]]
  if not s then
    if kind ~= "Q" and not asked[f[1]] then asked[f[1]] = true; send("Q;" .. f[1]) end
    return
  end
  local fromML = sender == full(s.mlName):lower() or sender == full(s.mlName)
  if kind == "I" and fromML then record("ld1", s.ml, rest)
  elseif kind == "R" and full(f[3]):lower() == sender:lower() then
    local it = s.items[tonumber(f[2]) or 0]
    if it and allowed(it, sender, f[4]) then record("lr1", s.ml, rest) end
  elseif kind == "O" and fromML then record("lo1", s.ml, s.sid .. ";" .. (tonumber(f[2]) or 0))
  elseif kind == "V" and full(f[3]):lower() == sender:lower() and isCouncil(s, sender) then record("lv1", s.ml, rest)
  elseif kind == "A" and fromML then record("la1", s.ml, rest)
  elseif kind == "X" and fromML then record("lx1", s.ml, s.sid)
  elseif kind == "D" and fromML then
    local isNew = record("ln1", s.ml, rest)
    local it = s.items[tonumber(f[2]) or 0]
    local r = it and it.rounds[tonumber(f[3]) or 0]
    if isNew and r and ns.rollsRound then pcall(ns.rollsRound, { s = s, n = tonumber(f[2]), it = it, r = r, link = linkOf(it.item) }) end
  elseif kind == "E" and fromML then record("le1", s.ml, rest)
  elseif kind == "Q" and isML(s) then
    send("S;" .. payloadS(s, s.ml))
    for n, it in pairs(s.items) do
      if it.item then send("I;" .. table.concat({ s.sid, n, it.item, it.ilvl or 0, it.equipLoc or "", tok(it.looter or "") }, ";")) end
      if it.award then send("A;" .. table.concat({ s.sid, n, tok(it.award.to), it.award.kind or "", it.award.how or "", tok(it.award.by) }, ";")) end
    end
  end
  if refresh then refresh() end
end

-- Respuestas por susurro (cuando el juego bloquea los mensajes de addon): «1 bis», «2 mejora nota».
local WORDS = { bis = "bis", need = "bis", mejora = "upgrade", upgrade = "upgrade", up = "upgrade", off = "offspec",
  offspec = "offspec", transmo = "transmog", transmog = "transmog", tmog = "transmog", paso = "pass", pass = "pass", pasar = "pass" }
local function onWhisper(msg, sender)
  local s = current()
  if not s or not isML(s) or type(msg) ~= "string" then return end
  local n, word, rest = msg:lower():match("^%s*(%d+)%s+(%a+)%s*(.-)%s*$")
  local kind = word and WORDS[word]
  n = tonumber(n)
  if not kind or not n or not s.items[n] or not s.items[n].item then return end
  local who = full(sender)
  if not allowed(s.items[n], who, kind) then return end
  local p = table.concat({ s.sid, n, who, kind, "", "", note(rest) }, ";")
  record("lr1", s.ml, p)
  send("R;" .. p)
  if SendChatMessage then pcall(SendChatMessage, T("whisperOk"):format(T(kind), n), "WHISPER", nil, sender) end
  if refresh then refresh() end
end

function ns.councilAnnounceChat(s)
  if not s then return end
  local parts = {}
  for n = 1, #s.items do local it = s.items[n]; if it and it.item then parts[#parts + 1] = n .. ") " .. linkOf(it.item) end end
  chat(T("chatItems"):format(table.concat(parts, " ")))
end
function ns.councilOnBlocked()
  say(T("blocked"))
  local s = current()
  if s and isML(s) then ns.councilAnnounceChat(s) end
end

-- ── Botín del cadáver (master looter) y del jefe ─────────────────────────────────────────
local pendingLoot, lootedFrom = {}, {}
local function onLootOpened()
  for i = #pendingDelivery, 1, -1 do
    local d = pendingDelivery[i]
    if deliver(d.item, d.winner) then table.remove(pendingDelivery, i) end
  end
  if not masterLoot() or not GetNumLootItems then return end
  local s = current()
  local source = GetLootSourceInfo and GetLootSourceInfo(1)
  if source and lootedFrom[source] then return end
  local threshold = (GetLootThreshold and GetLootThreshold()) or 4
  local found = {}
  for slot = 1, GetNumLootItems() or 0 do
    local link = GetLootSlotLink and GetLootSlotLink(slot)
    local is = itemString(link)
    local q = (itemInfo(link) or {}).quality -- GetLootSlotInfo cambia el orden según la versión
    if is and (q or 0) >= threshold then
      local already = false
      for _, it in pairs(s and s.items or {}) do if it.item == is and not it.award then already = true end end
      if not already then found[#found + 1] = { item = is, looter = meFull() } end
    end
  end
  if #found == 0 then return end
  if source then lootedFrom[source] = true end
  pendingLoot = found
  if refresh then refresh(true) end
end

-- ── Comando /rt reparto ───────────────────────────────────────────────────────────────────
function ns.councilCommand(rest)
  rest = rest or ""
  local sub = rest:lower():match("^%s*(%S*)")
  if sub == "agregar" or sub == "add" or sub == "añadir" then
    local found = 0
    for link in rest:gmatch("|H(item:[^|]+)|h") do
      local is = itemString(link)
      if is then pendingLoot[#pendingLoot + 1] = { item = is, looter = meFull() }; found = found + 1; say(T("add"):format(linkOf(is))) end
    end
    if found == 0 then for is in rest:gmatch("(item:[%-%d:]+)") do pendingLoot[#pendingLoot + 1] = { item = itemString(is), looter = meFull() }; found = found + 1 end end
    if found == 0 then say(T("noLink")) end
  elseif sub == "cerrar" or sub == "close" then
    local s = current()
    if s and isML(s) then closeSession(s) else say(T("none")) end
  end
  if refresh then refresh(true) end
end

-- ── Ventanas ──────────────────────────────────────────────────────────────────────────────
local win, sel = nil, 1
local function viewSession() return current() end

-- Las piezas visuales salen del kit compartido (UI.lua, ns.ui): ventana, botones que se miden con su
-- texto, íconos con el borde de su calidad, tabla, barra y punto de color de clase.
local function itemTip(frame, getItem)
  frame:SetScript("OnEnter", function(self)
    local is = getItem(self)
    if not is or not GameTooltip.SetHyperlink then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink(is); GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local KIND_COLOR = { bis = "ff8000", upgrade = "1eff00", offspec = "0070dd", transmog = "a335ee", pass = "9d9d9d" }
local function rgb(hex) return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 } end
local STRIP_MAX, ROW_H = 10, 20


-- Candidatos de un ítem con lo que sabe la web, en orden.
local function candidates(s, it)
  local w, today, out = web(), {}, {}
  for _, other in pairs(s.items) do
    if other.award and other.award.to ~= "" then today[other.award.to:lower()] = (today[other.award.to:lower()] or 0) + 1 end
  end
  for name, r in pairs(it.responses) do
    local info = w[playerKey(name)] or {}
    local votes = 0
    for _, v in pairs(it.votes) do if v[name] then votes = votes + 1 end end
    out[#out + 1] = { name = name, kind = r.kind, delta = r.delta, eq = r.eq, note = r.note, votes = votes,
      rank = info.rank, attended = info.attended or 0, received = info.received or 0, today = today[name:lower()] or 0,
      offArmor = canUse(itemInfo(it.item), classOf(name)) == false }
  end
  table.sort(out, function(a, b)
    local ka, kb = KIND_ORDER[a.kind] or 9, KIND_ORDER[b.kind] or 9
    if ka ~= kb then return ka < kb end
    if priorityLess(a, b) then return true end
    if priorityLess(b, a) then return false end
    return a.name < b.name
  end)
  return out
end

-- Botón de respuesta: el color de la respuesta en el texto y el borde; el elegido, con fondo.
local function respStyle(self)
  local c, on = self.col, self.active
  if self.bgT.SetVertexColor then
    if on then self.bgT:SetVertexColor(c[1], c[2], c[3], 0.18) else self.bgT:SetVertexColor(0.078, 0.090, 0.118, 1) end
  end
  local k = on and 1 or 0.5
  self.edgeT:SetColor(c[1] * k, c[2] * k, c[3] * k, 1)
  if self.fs.SetTextColor then self.fs:SetTextColor(c[1], c[2], c[3]) end
end

local WIN_W = 560
local TOP, STRIP_H, ITEM_H, RESP_H, NOTE_H = 33, 42, 76, 30, 22
local Y_STRIP = -TOP
local Y_ITEM = Y_STRIP - STRIP_H - 12
local Y_RESP = Y_STRIP - STRIP_H - ITEM_H
local Y_NOTE = Y_RESP - RESP_H - 8
local Y_COUNCIL = Y_NOTE - NOTE_H - 10
local Y_THEAD = Y_COUNCIL - 24
local Y_ROWS = Y_THEAD - 22
local WIN_H = -Y_ROWS + MAX_ROWS * ROW_H + 4 + 36 + 1

local function createWindow()
  if win then return win end
  local U, C = ns.ui, ns.ui.C
  win = U.window("RebirthTrackCouncilFrame", WIN_W, WIN_H, T("title"), { point = { "CENTER", -250, 60 } })
  win.count = U.font(win.header, "GameFontHighlightSmall", C.muted, "RIGHT")
  if win.close then win.count:SetPoint("RIGHT", win.close, "LEFT", -10, 0) else win.count:SetPoint("RIGHT", -10, 0) end

  -- Tira con los ítems del reparto (el elegido con borde dorado) y, a la derecha, repartir lo suelto.
  local strip = CreateFrame("Frame", nil, win)
  strip:SetPoint("TOPLEFT", 1, Y_STRIP); strip:SetPoint("TOPRIGHT", -1, Y_STRIP); strip:SetHeight(STRIP_H)
  U.fill(strip, C.sub, 1)
  local sl = U.tex(strip, "ARTWORK", C.line); sl:SetHeight(1); sl:SetPoint("BOTTOMLEFT"); sl:SetPoint("BOTTOMRIGHT")
  win.strip = strip
  win.prev = U.iconButton(strip, 22, T("prev"), function() sel = math.max(1, sel - 1); refresh() end)
  win.prev:SetPoint("LEFT", 10, 0)
  win.icons = {}
  for i = 1, STRIP_MAX do
    local ic = U.icon(strip, 26)
    ic.ring = CreateFrame("Frame", nil, ic)
    ic.ring:SetPoint("TOPLEFT", -2, 2); ic.ring:SetPoint("BOTTOMRIGHT", 2, -2)
    U.edge(ic.ring, C.gold, 1, "OVERLAY")
    local inner = CreateFrame("Frame", nil, ic.ring)
    inner:SetPoint("TOPLEFT", 1, -1); inner:SetPoint("BOTTOMRIGHT", -1, 1)
    U.edge(inner, C.gold, 1, "OVERLAY")
    ic:SetScript("OnClick", function(self) if self.pos then sel = self.pos; refresh() end end)
    itemTip(ic, function(self) return self.item end)
    win.icons[i] = ic
  end
  win.nxt = U.iconButton(strip, 22, T("next"), function() sel = sel + 1; refresh() end)

  -- Ítems sueltos del cadáver, todavía sin reparto (solo el master looter).
  win.start = U.button(strip, "", "pri", function()
    local items = pendingLoot
    pendingLoot = {}
    local s = current()
    if s and isML(s) then
      local guid = s.ml
      local n = 0
      for k in pairs(s.items) do n = math.max(n, k) end
      for _, it in ipairs(items) do
        n = n + 1
        local info = itemInfo(it.item) or {}
        local p = table.concat({ s.sid, n, it.item, info.ilvl or 0, info.equipLoc or "", tok(it.looter or "") }, ";")
        record("ld1", guid, p); send("I;" .. p)
      end
    else
      openSession(items)
    end
    sel = 1
    refresh(true)
  end)
  win.start:SetPoint("RIGHT", -10, 0)

  -- El ítem elegido: ícono grande, nombre (con el color de su calidad) y lo que tengo puesto.
  local function selItem() return win.curItem end
  win.bigIcon = U.icon(win, 52); win.bigIcon:SetPoint("TOPLEFT", 12, Y_ITEM)
  itemTip(win.bigIcon, selItem)
  win.item = CreateFrame("Button", nil, win); win.item:SetHeight(18)
  win.item:SetPoint("TOPLEFT", win.bigIcon, "TOPRIGHT", 12, 0); win.item:SetPoint("RIGHT", win, "RIGHT", -12, 0)
  win.itemText = U.font(win.item, "GameFontNormalLarge", C.text, "LEFT")
  win.itemText:SetPoint("LEFT"); win.itemText:SetPoint("RIGHT")
  itemTip(win.item, selItem)
  win.armor = U.font(win, "GameFontHighlightSmall", C.amber, "LEFT")
  win.armor:SetPoint("LEFT", win.bigIcon, "RIGHT", 12, 0); win.armor:SetPoint("RIGHT", win, "TOPRIGHT", -12, Y_ITEM - 26)
  win.minePre = U.font(win, "GameFontHighlightSmall", C.muted, "LEFT")
  win.minePre:SetPoint("LEFT", win.bigIcon, "RIGHT", 12, -16)
  win.mineIcons = {}
  for i = 1, 2 do
    local ic = U.icon(win, 20)
    if i == 1 then ic:SetPoint("LEFT", win.minePre, "RIGHT", 6, 0) else ic:SetPoint("LEFT", win.mineIcons[1], "RIGHT", 4, 0) end
    win.mineIcons[i] = ic
  end
  win.mine = U.font(win, "GameFontHighlightSmall", C.text, "LEFT")

  -- Responder (todos): cinco botones grandes con el color de cada respuesta.
  win.kinds = {}
  for i, k in ipairs(KINDS) do
    local b = U.button(win, T(k), nil, function()
      local s = viewSession()
      if s then respond(s, sel, k, win.note:GetText()); refresh() end
    end, { h = RESP_H, min = 102, font = "GameFontNormal" })
    b.resp, b.col = k, rgb(KIND_COLOR[k])
    b.tip = T("tip_" .. k)
    b.SetKind = function(self, kk) self.kind = kk; respStyle(self) end
    b:SetKind(nil)
    if i == 1 then b:SetPoint("TOPLEFT", 12, Y_RESP) else b:SetPoint("LEFT", win.kinds[i - 1], "RIGHT", 6, 0) end
    win.kinds[i] = b
  end
  local noteY = Y_NOTE - NOTE_H / 2
  win.noteLabel = U.font(win, "GameFontHighlightSmall", C.muted, "LEFT"); win.noteLabel:SetPoint("LEFT", win, "TOPLEFT", 12, noteY)
  win.note = U.input(win, 240, NOTE_H, "")
  win.note:SetPoint("LEFT", win.noteLabel, "RIGHT", 8, 0)
  if win.note.SetMaxLetters then win.note:SetMaxLetters(80) end
  win.answered = U.font(win, "GameFontNormalSmall", C.green, "LEFT")

  -- Consejo: candidatos en orden, en tabla; votar y dar a la derecha.
  win.councilLine = U.hline(win, Y_COUNCIL, 0)
  win.councilTitle = U.font(win, "GameFontNormalSmall", C.muted, "LEFT")
  win.councilTitle:SetPoint("LEFT", win, "TOPLEFT", 12, Y_COUNCIL - 12)
  local cols = { { "player", 0, T("colPlayer") }, { "resp", 82, T("colResp") }, { "ilvl", 40, T("colIlvl"), "RIGHT" },
    { "has", 44, T("colHas") }, { "recv", 50, T("colRecv"), "RIGHT" }, { "votes", 66, T("colVotes") }, { "dice", 74, T("colDice") }, { "act", 118, "" } }
  win.thead = U.tableHeader(win, cols, WIN_W - 2, Y_THEAD)
  local pos = win.thead.pos
  win.rows = {}
  for i = 1, MAX_ROWS do
    local r = U.row(win, ROW_H, i)
    local ry = Y_ROWS - (i - 1) * ROW_H
    r:SetPoint("TOPLEFT", 1, ry); r:SetPoint("TOPRIGHT", -1, ry)
    local function cell(key, c)
      local fs = U.font(r, "GameFontHighlightSmall", c or C.text, pos[key].justify)
      fs:SetPoint("LEFT", r, "LEFT", 8 + pos[key].x, 0); fs:SetWidth(pos[key].w - 8)
      if fs.SetWordWrap then fs:SetWordWrap(false) end
      return fs
    end
    r.dot = U.dot(r, 10, C.text); r.dot:SetPoint("LEFT", 8, 0)
    r.name = U.font(r, "GameFontNormalSmall", C.text, "LEFT"); r.name:SetPoint("LEFT", r.dot, "RIGHT", 6, 0)
    r.info = U.font(r, "GameFontHighlightSmall", C.muted, "LEFT")
    r.info:SetPoint("LEFT", r.name, "RIGHT", 6, 0); r.info:SetPoint("RIGHT", r, "LEFT", pos.resp.x, 0)
    if r.info.SetWordWrap then r.info:SetWordWrap(false) end
    r.respT = cell("resp"); r.ilvl = cell("ilvl"); r.recv = cell("recv"); r.diceT = cell("dice")
    r.has = U.icon(r, 16); r.has:SetPoint("LEFT", 8 + pos.has.x, 0)
    r.bar = U.bar(r, 34, 4); r.bar:SetPoint("LEFT", 8 + pos.votes.x, 0)
    r.votesT = U.font(r, "GameFontHighlightSmall", C.text, "LEFT"); r.votesT:SetPoint("LEFT", r.bar, "RIGHT", 6, 0)
    r.onEnter = function(self)
      if not self.c or not GameTooltip.AddLine then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:AddLine(short(self.c.name), 1, 1, 1)
      if self.c.note and self.c.note ~= "" then GameTooltip:AddLine(self.c.note, 1, 0.82, 0, true) end
      for part in tostring(self.c.eq or ""):gmatch("[^,]+") do
        local id, lvl = part:match("^(%d+)@(%d+)$")
        if id then GameTooltip:AddLine(linkOf("item:" .. id) .. " (" .. lvl .. ")") end
      end
      GameTooltip:Show()
    end
    r.vote = U.button(r, T("vote"), nil, function()
      local s = viewSession()
      if s and r.c then vote(s, sel, r.c.name, not r.voted); refresh() end
    end, { h = 18 })
    r.give = U.button(r, T("give"), "pri", function()
      local s = viewSession()
      if s and r.c then award(s, sel, r.c.name, r.c.kind); refresh() end
    end, { h = 18 })
    r.give:SetPoint("RIGHT", -8, 0)
    r.vote.tip, r.give.tip = T("tipVote"), T("tipGive")
    win.rows[i] = r
  end

  -- Barra de abajo: lo que decide el master looter.
  win.footer = U.footer(win, 36)
  win.openAll = U.button(win.footer, T("openAll"), nil, function() local s = viewSession(); if s then openToAll(s, sel); refresh() end end)
  win.de = U.button(win.footer, T("de"), nil, function() local s = viewSession(); if s then award(s, sel, "", "", "de"); refresh() end end)
  win.bank = U.button(win.footer, T("bank"), nil, function() local s = viewSession(); if s then award(s, sel, "", "", "bank"); refresh() end end)
  win.closeAll = U.button(win.footer, T("close"), "dng", function() closeSession(viewSession()); refresh() end)
  -- Tiradas de dados (master looter): elegir quiénes tiran y cerrarla.
  win.roundMenu = CreateFrame("Frame", nil, win)
  win.roundMenu:SetFrameStrata("DIALOG"); win.roundMenu:SetSize(190, 10); win.roundMenu:Hide()
  U.fill(win.roundMenu, C.strip, 1); U.edge(win.roundMenu, C.gold, 1)
  win.roundMenu.title = U.font(win.roundMenu, "GameFontHighlightSmall", C.muted, "LEFT"); win.roundMenu.title:SetPoint("TOPLEFT", 8, -8)
  win.roundMenu.btns = {}
  win.roundBtn = U.button(win.footer, T("roundBtn"), "pri", function(self)
    local s = viewSession()
    local m = win.roundMenu
    if m:IsShown() then m:Hide(); return end
    local opts = roundChoices(s, win.curN)
    for _, b in ipairs(m.btns) do b:Hide() end
    m.title:SetText(T("rWho"))
    for i, o in ipairs(opts) do
      local b = m.btns[i] or U.button(m, "", nil, nil, { w = 174 }); m.btns[i] = b
      b:SetLabel(o[1]); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 8, -26 - (i - 1) * 24); b:Show()
      b:SetScript("OnClick", function() m:Hide(); startRound(viewSession(), win.curN, o[2]) end)
    end
    m:SetHeight(34 + #opts * 24)
    m:ClearAllPoints(); m:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 4); m:Show()
  end)
  win.closeRoundBtn = U.button(win.footer, T("closeRound"), nil, function()
    local s, n, _, r = openRound()
    if s then closeRound(s, n, r) end
  end)
  win.roundBtn.tip, win.closeRoundBtn.tip = T("tipRound"), T("tipCloseRound")
  win.roundInfo = U.font(win, "GameFontHighlightSmall", C.amber, "RIGHT")
  win.roundInfo:SetPoint("BOTTOMRIGHT", win.footer, "TOPRIGHT", -12, 6)
  win.closeAll:SetPoint("RIGHT", -24, 0)
  win.histBtn = U.button(win.footer, T("histBtn"), nil, function() if ns.openLootHistory then ns.openLootHistory() end end)
  win.histBtn:SetPoint("RIGHT", win.closeAll, "LEFT", -6, 0)
  win.openAll.tip, win.de.tip, win.bank.tip = T("tipOpenAll"), T("tipDe"), T("tipBank")
  win.closeAll.tip, win.histBtn.tip = T("tipClose"), T("tipHist")
  -- Se agranda desde abajo a la derecha: las filas del consejo que entran según el alto.
  win.fit = MAX_ROWS
  U.resizable(win, "council", WIN_W, -Y_ROWS + 3 * ROW_H + 41, function(f)
    win.fit = math.max(1, math.min(MAX_ROWS, math.floor(((f:GetHeight() or WIN_H) + Y_ROWS - 41) / ROW_H)))
    if refresh then pcall(refresh) end
  end)
  win.fit = math.max(1, math.min(MAX_ROWS, math.floor(((win:GetHeight() or WIN_H) + Y_ROWS - 41) / ROW_H)))
  return win
end

local function hexText(hex, s) return "|cff" .. hex .. s .. "|r" end
function refresh(open)
  if not win and not open then return end
  createWindow()
  if open then win:Show() end
  if not win:IsShown() then return end
  local U, C = ns.ui, ns.ui.C
  local s = viewSession()
  win.title:SetText(T("title"))
  win.start:SetText(T("start"):format(#pendingLoot))
  win.start:SetShown(#pendingLoot > 0)
  local items = {}
  for n in pairs(s and s.items or {}) do items[#items + 1] = n end
  table.sort(items)
  local total = #items
  sel = math.max(1, math.min(sel, math.max(total, 1)))
  local it = s and s.items[items[sel]]
  local n = items[sel]
  local has = it and it.item
  win.curItem = has and it.item or nil
  win.count:SetText(has and T("item"):format(sel, total) or (s and T("noItem") or T("none")))

  -- Tira de ítems.
  local arrows = total > 1
  win.prev:SetShown(arrows); win.nxt:SetShown(arrows)
  local first = 1
  if total > STRIP_MAX then first = math.max(1, math.min(sel - math.floor(STRIP_MAX / 2), total - STRIP_MAX + 1)) end
  local base, last = arrows and 38 or 12, nil
  for i, ic in ipairs(win.icons) do
    local p = first + i - 1
    local other = s and items[p] and s.items[items[p]]
    ic:ClearAllPoints(); ic:SetPoint("LEFT", win.strip, "LEFT", base + (i - 1) * 32, 0)
    if other then
      ic.pos, ic.item = p, other.item
      local info = other.item and itemInfo(other.item)
      ic:SetItem(other.item and itemId(other.item), nil, info and info.icon)
      ic.ring:SetShown(p == sel)
      ic:SetAlpha(other.award and 0.45 or 1)
      ic:Show(); last = ic
    else
      ic.pos, ic.item = nil, nil
      ic:Hide()
    end
  end
  win.nxt:ClearAllPoints()
  if last then win.nxt:SetPoint("LEFT", last, "RIGHT", 6, 0) else win.nxt:SetPoint("LEFT", win.strip, "LEFT", base, 0) end

  -- El ítem elegido.
  win.bigIcon:SetShown(has and true or false)
  if has then local info = itemInfo(it.item); win.bigIcon:SetItem(itemId(it.item), nil, info and info.icon) end
  win.itemText:SetText(has and (linkOf(it.item) .. (it.ilvl and it.ilvl > 0 and (" (" .. it.ilvl .. ")") or "")) or "")
  local eq, delta = "", nil
  if has then eq, delta = equippedFor(it.equipLoc, it.ilvl) end
  local mineTxt, mineIds = {}, {}
  for part in eq:gmatch("[^,]+") do
    local id, lvl = part:match("^(%d+)@(%d+)$")
    if id then mineTxt[#mineTxt + 1] = linkOf("item:" .. id) .. " " .. lvl; mineIds[#mineIds + 1] = tonumber(id) end
  end
  local pre, post = T("youHave"):match("^(.-)%%s(.*)$")
  pre, post = pre or "", post or ""
  win.minePre:SetText(has and pre:gsub("%s+$", "") or "")
  local anchor = win.minePre
  for i, ic in ipairs(win.mineIcons) do
    local id = has and mineIds[i]
    ic:SetShown(id and true or false)
    if id then ic:SetItem(id); anchor = ic end
  end
  win.mine:ClearAllPoints()
  win.mine:SetPoint("LEFT", anchor, "RIGHT", 6, 0)
  win.mine:SetPoint("RIGHT", win, "TOPRIGHT", -12, Y_ITEM - 42)
  win.mine:SetText(has and ((#mineTxt > 0 and table.concat(mineTxt, ", ") or T("nothing")) .. post
    .. (delta and delta ~= 0 and ((delta > 0 and "  |cff5fd49b+" or "  |cffff7a7e") .. delta .. "|r") or "")) or "")

  -- Responder.
  local mine = has and it.responses[meFull()]
  local canAnswer = has and not it.award and not s.closed
  local mayAsk = has and allowed(it, meFull(), "bis")
  for _, b in ipairs(win.kinds) do
    b:SetText(T(b.resp)); b:SetShown(canAnswer and true or false)
    b.active = mine and mine.kind == b.resp or false
    respStyle(b)
    if b.SetEnabled then b:SetEnabled(b.resp == "pass" or mayAsk and true or false) end
  end
  local need = has and armorOf(itemInfo(it.item))
  local notYours = canAnswer and not mayAsk and need
  win.armor:SetText(notYours and T("notYours"):format(T(ARMOR_NAMES[need])) or (has and it.open and T("opened2") or ""))
  local ac = notYours and C.amber or C.green
  if win.armor.SetTextColor then win.armor:SetTextColor(ac[1], ac[2], ac[3]) end
  win.noteLabel:SetText(T("note")); win.noteLabel:SetShown(canAnswer and true or false); win.note:SetShown(canAnswer and true or false)
  win.answered:SetText(has and (it.award and (it.award.to ~= "" and T("awarded"):format(short(it.award.to), T(it.award.kind ~= "" and it.award.kind or "pass"))
    or (it.award.how == "bank" and T("toBank") or T("toDE"))) or (mine and T("answered"):format(T(mine.kind)) or "")) or "")
  local anc = it and it.award and C.gold or (mine and rgb(KIND_COLOR[mine.kind] or "5fd49b")) or C.green
  if win.answered.SetTextColor then win.answered:SetTextColor(anc[1], anc[2], anc[3]) end
  win.answered:ClearAllPoints()
  if canAnswer then win.answered:SetPoint("LEFT", win.note, "RIGHT", 10, 0)
  else win.answered:SetPoint("LEFT", win, "TOPLEFT", 12, Y_NOTE - NOTE_H / 2) end
  win.answered:SetPoint("RIGHT", win, "TOPRIGHT", -12, Y_NOTE - NOTE_H / 2)

  -- Consejo.
  local council = s and isCouncil(s, meFull())
  local ml = s and isML(s)
  win.councilTitle:SetText(council and T("council"):upper() or ""); win.councilTitle:SetShown(council and true or false)
  win.councilLine:SetShown(council and true or false); win.thead:SetShown(council and has and true or false)
  local list = (council and has) and candidates(s, it) or {}
  if council and has and #list == 0 then win.councilTitle:SetText(T("council"):upper() .. " · " .. T("noAnswers")) end
  local maxVotes = 1
  for _, c in ipairs(list) do maxVotes = math.max(maxVotes, c.votes) end
  for i, r in ipairs(win.rows) do
    local c = i <= (win.fit or MAX_ROWS) and list[i] or nil
    r.c = c
    r:SetShown(c and true or false)
    if c then
      local myVotes = it.votes[meFull()] or {}
      r.voted = myVotes[c.name] and true or false
      local cc = U.classColor(classOf(c.name) or U.classOf(c.name))
      r.dot:SetColor(cc)
      r.name:SetText(short(c.name))
      if r.name.SetTextColor then r.name:SetTextColor(cc[1], cc[2], cc[3]) end
      local info = {}
      if c.rank then info[#info + 1] = T(c.rank) end
      if c.today > 0 then info[#info + 1] = T("today"):format(c.today) end
      if c.offArmor then info[#info + 1] = hexText(U.HEX.red, T("offArmor")) end
      -- Del historial (Loot.lua): +1 si ya ganó algo esta semana; clic en el nombre abre su historial.
      local plus = ns._loot and ns._loot.wonThisWeek()[short(c.name):lower()]
      if plus then info[#info + 1] = hexText(U.HEX.amber, "+1") end
      r.info:SetText(table.concat(info, " · "))
      local who = c.name
      r.onEnter = function(self)
        local lines = ns.loot and it.item and ns.loot.tooltipLines(tonumber(tostring(it.item):match("item:(%d+)") or tostring(it.item):match("^(%d+)")) or 0) or {}
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(who)
        for _, l in ipairs(lines) do GameTooltip:AddLine(l, 1, 1, 1, true) end
        GameTooltip:AddLine(T("histClick"), 0.54, 0.56, 0.62); GameTooltip:Show()
      end
      r:SetScript("OnClick", function() if ns.openLootHistory then ns.openLootHistory(who) end end)
      r.respT:SetText(hexText(KIND_COLOR[c.kind] or "ffffff", T(c.kind)) .. ((c.note and c.note ~= "") and hexText(U.HEX.muted, " *") or ""))
      if c.delta == nil then r.ilvl:SetText(hexText(U.HEX.muted, "·"))
      elseif c.delta > 0 then r.ilvl:SetText(hexText(U.HEX.green, "+" .. c.delta))
      elseif c.delta < 0 then r.ilvl:SetText(hexText(U.HEX.red, tostring(c.delta)))
      else r.ilvl:SetText(hexText(U.HEX.muted, "0")) end
      local eqId = tonumber(tostring(c.eq or ""):match("^(%d+)@"))
      r.has:SetShown(eqId and true or false)
      if eqId then r.has:SetItem(eqId) end
      r.recv:SetText((c.attended > 0 or c.received > 0) and T("hist"):format(c.received, c.attended) or hexText(U.HEX.muted, "·"))
      r.bar:SetValue(c.votes / maxVotes, C.gold)
      r.votesT:SetText(tostring(c.votes))
      local dice = {}
      for _, rd in ipairs(it.rounds or {}) do
        local by, top = roundResult(rd)
        local v = by[lkey(c.name)]
        local lead = v and #top >= 1 and top[1] == lkey(c.name) and rd == it.rounds[#it.rounds]
        if v then dice[#dice + 1] = lead and hexText(U.HEX.gold, tostring(v)) or tostring(v)
        elseif rd.who and not rd.who[lkey(c.name)] then dice[#dice + 1] = hexText(U.HEX.muted, "—")
        elseif roundIsOpen(rd) then dice[#dice + 1] = hexText(U.HEX.amber, "…")
        else dice[#dice + 1] = hexText(U.HEX.muted, "·") end
      end
      r.diceT:SetText(table.concat(dice, " "))
      r.vote:SetText(r.voted and T("unvote") or T("vote"))
      r.vote:SetKind(r.voted and "on" or nil)
      r.vote:SetShown(not it.award and not s.closed)
      r.give:SetText(T("give"))
      local giveShown = ml and not it.award and not s.closed and true or false
      r.give:SetShown(giveShown)
      r.vote:ClearAllPoints()
      if giveShown then r.vote:SetPoint("RIGHT", r.give, "LEFT", -4, 0) else r.vote:SetPoint("RIGHT", r, "RIGHT", -8, 0) end
    end
  end

  -- Barra de abajo (master looter).
  local mlOpen = ml and has and not it.award and not s.closed and true or false
  win.curN = n
  local rounds = has and it.rounds or {}
  local lastR = rounds[#rounds]
  local openNow = lastR and roundIsOpen(lastR)
  win.roundBtn:SetText(#rounds > 0 and T("roundAgain") or T("roundBtn"))
  win.roundBtn:SetShown(mlOpen and not openNow and true or false)
  win.closeRoundBtn:SetText(T("closeRound")); win.closeRoundBtn:SetShown(mlOpen and openNow and true or false)
  if not mlOpen then win.roundMenu:Hide() end
  if lastR then
    local _, top, best = roundResult(lastR)
    local tail = best and (" · " .. table.concat(top, ", ") .. " " .. best) or ""
    win.roundInfo:SetText((openNow and T("roundOpen") or T("roundClosed")):format(lastR.r) .. tail)
  else win.roundInfo:SetText("") end
  win.de:SetText(T("de")); win.de:SetShown(mlOpen and not FOREVER)
  win.openAll:SetText(T("openAll")); win.openAll:SetShown(mlOpen and need and not it.open and true or false)
  win.bank:SetText(T("bank")); win.bank:SetShown(mlOpen)
  win.closeAll:SetText(T("close")); win.closeAll:SetShown(ml and not s.closed and true or false)
  local x = 12
  for _, b in ipairs({ win.roundBtn, win.closeRoundBtn, win.openAll, win.de, win.bank }) do
    if b:IsShown() then
      b:ClearAllPoints(); b:SetPoint("LEFT", win.footer, "LEFT", x, 0)
      x = x + (b:GetWidth() or 0) + 6
    end
  end
  return n
end


function ns.openCouncil(rest)
  if rest and rest ~= "" then ns.councilCommand(rest) else refresh(true) end
end

-- ── Eventos ───────────────────────────────────────────────────────────────────────────────
local ef = CreateFrame("Frame")
local ON = {
  PLAYER_LOGIN = function()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    elseif RegisterAddonMessagePrefix then RegisterAddonMessagePrefix(PREFIX) end
    rebuild()
  end,
  CHAT_MSG_ADDON = function(...) onMessage(...) end,
  CHAT_MSG_WHISPER = function(msg, sender) pcall(onWhisper, msg, sender) end,
  LOOT_OPENED = function() local ok, err = pcall(onLootOpened); if not ok and ns.debug then print(err) end end,
  ENCOUNTER_END = function(id, name, _, _, success) if success == 1 then lastBoss = { id = id, name = name, at = time() } end end,
  GET_ITEM_INFO_RECEIVED = function() if win and win:IsShown() then refresh() end end,
}
for e in pairs(ON) do pcall(ef.RegisterEvent, ef, e) end
ef:SetScript("OnEvent", function(_, e, ...) local fn = ON[e]; if fn then fn(...) end end)

-- Para las pruebas.
ns._council = { state = state, rebuild = rebuild, current = current, candidates = candidates, onMessage = onMessage,
  onWhisper = onWhisper, openSession = openSession, respond = respond, vote = vote, award = award,
  closeSession = closeSession, equippedFor = equippedFor, refresh = function(o) return refresh(o) end,
  pending = function() return pendingLoot end, startRound = startRound, closeRound = closeRound, openRound = openRound,
  roundChoices = roundChoices, roundResult = roundResult, openToAll = openToAll, canUse = canUse, allowed = allowed, setBlocked = function(v) blocked = v end }
