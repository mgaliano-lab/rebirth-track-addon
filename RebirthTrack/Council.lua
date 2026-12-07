-- Rebirth Track · Consejo de botín (con botín maestro)
-- Con botín maestro el looter levanta todo lo del cadáver y el addon reparte según la rareza (reglas de
-- la guild): lo que va al consejo, lo que se desencanta (se le comercia al encantador), lo que va al
-- banco o queda para el looter. Lo del consejo se pide: el looter pide intenciones (Shift+clic sobre
-- el ítem, en las bolsas o en el cadáver, o desde la ventana del consejo) y cada jugador responde
-- BiS (con una nota de hasta 300 letras), Mejora menor o Paso, sin límite de tiempo. Lo que puede
-- pedir cada uno sale de las reglas de la guild (clase × armadura y armas; se editan acá y en la web):
-- si no lo puede usar solo pasa; si es una armadura más liviana que la suya o con estadísticas que no
-- le sirven, solo Mejora menor o Paso. El looter puede liberar un ítem a todos.
-- No hay votos ni dados: el consejo (lo arma el looter) decide a su criterio y elige; el looter
-- entrega. Si el ganador está en rango se abre el intercambio con el ítem puesto; si no, queda la
-- intención anotada y la entrega pendiente hasta que esté en rango. Si se lo queda el looter, queda
-- registrado al instante.
--
-- Todo viaja por el canal de addons de la banda (prefijo RTLC) y cada addon que lo oye lo anota en
-- RebirthTrackDB.council: lo sube a rebirthknights.fun cualquiera que tenga la app, y el sitio arma el
-- registro completo de la noche (raid › Botín). El estado se arma de nuevo con esas líneas, así que un
-- /reload no lo pierde. Las reglas viajan como dato compartido (sx1 «lr», Shared.lua).
--
-- Líneas (sin «|», que WoW escapa; el dueño es el GUID del master looter):
--   lc1;ml;hora;reparto;nombre del ML;instancia;dificultad;encuentro;jefe;nombre de la instancia
--   ld1;ml;hora;reparto;n;ítem (item:…);ilvl;ranura (INVTYPE_…);quién lo looteó;destino (c|d|b|l)
--   lp1;ml;hora;reparto;n                    (el looter pidió intenciones por ese ítem)
--   lr1;ml;hora;reparto;n;jugador;respuesta (bis|upgrade|pass);ilvl que gana;equipado (id@ilvl,…);nota
--   la1;ml;hora;reparto;n;a quién;respuesta;cómo;quién eligió
--        cómo: trade (a entregar) · self (se lo queda el looter) · de (al encantador) · bank · ml (antes de 0.20)
--   lg1;ml;hora;reparto;n;a quién             (entregado: se completó el intercambio)
--   lm1;ml;hora;reparto;nombres del consejo («,»)
--   lo1;ml;hora;reparto;n                    (liberado a todos: cualquiera pide aunque no le toque)
--   lx1;ml;hora;reparto                       (se cerró)
-- (lv1/ln1/le1/lt1, de los votos y dados de antes de la 0.20, se ignoran.)
-- Por el canal va lo mismo sin tipo, dueño ni hora: "S;…" (lc1 + GUID del ML), "I;…", "P;…", "R;…"
-- (si la nota no entra: la nota va aparte en "C;reparto;n;jugador;i;total;trozo"), "A;…", "G;…",
-- "M;…", "O;…", "X;…" y "Q;reparto" (el que llegó tarde pide que se lo manden de nuevo).
-- Los jugadores son «Nombre-Reino» (el reino sin espacios, como lo da el juego).
--
-- Retail y WoW Forever restringen los mensajes de addon en instancias: se mandan fuera de combate
-- (y fuera de un encuentro), y si el juego igual los rechaza, el looter anuncia los ítems en el chat
-- de banda y cada uno responde por susurro («1 bis nota», «2 mejora», «3 paso»).
local ADDON, ns = ...
ns = ns or {}

local PREFIX = "RTLC"
local KINDS = { "bis", "upgrade", "pass" }
local KIND_ORDER = { bis = 1, upgrade = 2, offspec = 3, transmog = 4, pass = 5 }
local NOTE_MAX = 300
local MAX_LINES, MAX_ROWS, KEEP_OPEN = 6000, 20, 8 * 3600
local FOREVER = WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18) -- WoW Forever: no existe desencantar
local RESTRICTED = WOW_PROJECT_ID == (WOW_PROJECT_MAINLINE or 1) or WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18)

local TX = {
  es = {
    histBtn = "Historial", histClick = "Clic: ver su historial",
    title = "Consejo de botín", item = "Ítem %d de %d", noItem = "Sin ítems.", none = "No hay un consejo abierto.",
    bis = "BiS", upgrade = "Mejora menor", offspec = "Off-spec", transmog = "Transmog", pass = "Paso",
    note = "Por qué (opcional):", youHave = "Tenés: %s", nothing = "nada en esa ranura", answered = "Mandaste: %s",
    lift = "Levantar todo (%d)", add = "al consejo: %s", noLink = "pegá el link del ítem: /rt loot agregar [ítem]",
    notML = "solo el master looter pide intenciones.",
    ask = "Pedir intenciones", askAll = "Pedir todos (%d)", asked = "Pedidas", notAsked = "sin pedir",
    choose = "Elegir", chosen = "Elegido", deliver = "Entregar", keep = "Quedármelo", de = "Desencantar", bank = "Al banco",
    close = "Cerrar consejo", council = "Consejo", rules = "Reglas", members = "Consejo (%d)",
    awardedTo = "Para %s (%s) · eligió %s", toDE = "Al encantador: %s", toBank = "Al banco", toSelf = "Se lo quedó %s",
    pendingDel = "Entrega pendiente", delivered = "Entregado", outRange = "fuera de rango",
    noAnswers = "Nadie respondió todavía.", today = "hoy %d", hist = "%d/%d",
    knight = "Caballero", recruit = "Recluta", renegade = "Renegado",
    opened = "%s abrió el consejo de botín. /rt loot para verlo.", closed = "Consejo cerrado.",
    askedYou = "%s pide intenciones: %s", tradeIt = "abro el intercambio con %s para %s.",
    notInRange = "%s no está en rango: queda anotado y la entrega pendiente.",
    deliveredMsg = "Entregado: %s a %s.", noEnchanter = "no hay encantador elegido en las reglas.",
    demoOn = "modo demo: consejo de mentira solo en tu pantalla, no se manda ni se guarda nada. /rt loot demo off para salir.",
    demoOff = "modo demo apagado.",
    blocked = "el juego no deja mandar mensajes de addon acá: anuncio los ítems en el chat de banda y se responde por susurro.",
    chatItems = "[Rebirth Track] Consejo: %s · susurrame «número respuesta nota» (bis, mejora, paso).",
    chatAward = "[Rebirth Track] %s para %s (%s)", chatDE = "[Rebirth Track] %s: al encantador (%s)", chatBank = "[Rebirth Track] %s: al banco de la guild",
    prev = "<", next = ">", whisperOk = "Anotado: %s para el ítem %d.",
    blockedFor = "No te sirve (%s): solo podés pasar, salvo que el looter lo libere a todos.",
    limitedFor = "%s: solo Mejora menor o Paso.", freed = "Liberado a todos", free = "Liberar a todos",
    rsnArmor = "armadura de otra clase", rsnLight = "armadura más liviana que la tuya", rsnWeapon = "tu clase no lo usa",
    rsnClasses = "es de otras clases", rsnStats = "estadísticas que no te sirven",
    colPlayer = "Jugador", colResp = "Intención", colIlvl = "ilvl", colHas = "Tiene", colRecv = "Recib.",
    noteCount = "%d/%d",
    tip_bis = "Es lo mejor para tu personaje en esa ranura. Podés contar por qué.", tip_upgrade = "Te mejora, aunque no sea lo mejor.",
    tip_pass = "No lo querés.",
    tipChoose = "El consejo decide a su criterio: elige a quién va. Si sos el looter y está en rango, se abre el intercambio.",
    tipDeliver = "Abre el intercambio con el ítem puesto (tiene que estar en rango).",
    tipKeep = "Te lo quedás vos: queda registrado al instante.", tipFree = "Deja que lo pida cualquiera, aunque no le toque.",
    tipDe = "Va al encantador (se le comercia).", tipBank = "Va al banco de la guild.", tipAsk = "Pide a la banda qué quiere hacer cada uno con este ítem.",
    tipAskAll = "Pide intenciones por todos los ítems del consejo que no pediste.",
    tipClose = "Termina el consejo para todos.", tipHist = "Lo que recibió cada uno en las últimas 8 semanas.",
    tipMembers = "Quiénes deciden con vos.", tipRules = "Quién puede llevar qué y a dónde va cada rareza.",
    -- Consejo (quiénes)
    mTitle = "Consejo de esta noche", mRemember = "Recordar para las próximas noches", mSave = "Guardar", mNone = "No estás en una banda.",
    -- Reglas
    rTitle = "Reglas de botín", rArmor = "Armadura", rWeapons = "Armas", rEdit = "Tocá una casilla para cambiarla",
    rOnly = "Editan: oficiales y GM", rReset = "Restablecer", rSave = "Guardar", rSaved = "reglas guardadas y compartidas con la guild.",
    rLegend = "verde: puede pedir · ámbar: solo Mejora menor o Paso · gris: solo Paso",
    rRarity = "Rareza (solo con botín maestro)", rCouncil = "Al consejo desde", rDE = "Se desencanta desde", rRest = "Lo demás",
    rOverride = "Por rareza", rAuto = "auto", rEnch = "Encantador", rAlways = "Siempre al consejo (ids)",
    rNever = "Nunca se desencantan recetas, materiales ni ítems de misión.",
    dCouncil = "Consejo", dDE = "Desencantar", dBank = "Banco", dLooter = "Al looter",
    cols = { "Tela", "Cuero", "Malla", "Placas", "Daga", "Puño", "Hacha 1M", "Maza 1M", "Espada 1M", "Hacha 2M", "Maza 2M",
      "Espada 2M", "Asta", "Bastón", "A distancia", "Arrojad.", "Varita", "Escudo", "Reliquia" },
    quality = { [0] = "Pobre", "Común", "Poco común", "Raro", "Épico", "Legendario" },
  },
  en = {
    histBtn = "History", histClick = "Click: see their history",
    title = "Loot council", item = "Item %d of %d", noItem = "No items.", none = "No council is open.",
    bis = "BiS", upgrade = "Minor upgrade", offspec = "Off-spec", transmog = "Transmog", pass = "Pass",
    note = "Why (optional):", youHave = "You have: %s", nothing = "nothing in that slot", answered = "You sent: %s",
    lift = "Loot all (%d)", add = "to the council: %s", noLink = "paste the item link: /rt loot add [item]",
    notML = "only the master looter asks for intentions.",
    ask = "Ask intentions", askAll = "Ask all (%d)", asked = "Asked", notAsked = "not asked",
    choose = "Choose", chosen = "Chosen", deliver = "Deliver", keep = "Keep it", de = "Disenchant", bank = "To bank",
    close = "Close council", council = "Council", rules = "Rules", members = "Council (%d)",
    awardedTo = "To %s (%s) · chosen by %s", toDE = "To the enchanter: %s", toBank = "To the bank", toSelf = "%s kept it",
    pendingDel = "Delivery pending", delivered = "Delivered", outRange = "out of range",
    noAnswers = "No answers yet.", today = "today %d", hist = "%d/%d",
    knight = "Knight", recruit = "Recruit", renegade = "Renegade",
    opened = "%s opened the loot council. /rt loot to see it.", closed = "Council closed.",
    askedYou = "%s asks for intentions: %s", tradeIt = "opening a trade with %s for %s.",
    notInRange = "%s is out of range: noted, delivery pending.",
    deliveredMsg = "Delivered: %s to %s.", noEnchanter = "no enchanter picked in the rules.",
    demoOn = "demo mode: a fake council only on your screen, nothing is sent or saved. /rt loot demo off to leave.",
    demoOff = "demo mode off.",
    blocked = "the game blocks addon messages here: announcing the items in raid chat, answers by whisper.",
    chatItems = "[Rebirth Track] Council: %s · whisper me «number answer note» (bis, upgrade, pass).",
    chatAward = "[Rebirth Track] %s to %s (%s)", chatDE = "[Rebirth Track] %s: to the enchanter (%s)", chatBank = "[Rebirth Track] %s: guild bank",
    prev = "<", next = ">", whisperOk = "Noted: %s for item %d.",
    blockedFor = "Not for you (%s): you can only pass, unless the looter frees it to everyone.",
    limitedFor = "%s: only Minor upgrade or Pass.", freed = "Freed to everyone", free = "Free to all",
    rsnArmor = "another class's armor", rsnLight = "lighter armor than yours", rsnWeapon = "your class can't use it",
    rsnClasses = "it's for other classes", rsnStats = "stats you don't use",
    colPlayer = "Player", colResp = "Intention", colIlvl = "ilvl", colHas = "Has", colRecv = "Recv.",
    noteCount = "%d/%d",
    tip_bis = "Best in slot for your character. You can say why.", tip_upgrade = "An upgrade, even if not the best.",
    tip_pass = "You don't want it.",
    tipChoose = "The council decides: pick who gets it. As the looter, if they're in range a trade opens.",
    tipDeliver = "Opens a trade with the item in it (they must be in range).",
    tipKeep = "You keep it: recorded right away.", tipFree = "Lets anyone ask for it.",
    tipDe = "Goes to the enchanter (traded).", tipBank = "Goes to the guild bank.", tipAsk = "Asks the raid what each one wants to do with this item.",
    tipAskAll = "Asks for intentions on every council item not asked yet.",
    tipClose = "Ends the council for everyone.", tipHist = "What everyone received in the last 8 weeks.",
    tipMembers = "Who decides with you.", tipRules = "Who can take what, and where each rarity goes.",
    mTitle = "Tonight's council", mRemember = "Remember for the next nights", mSave = "Save", mNone = "You're not in a raid.",
    rTitle = "Loot rules", rArmor = "Armor", rWeapons = "Weapons", rEdit = "Click a cell to change it",
    rOnly = "Editable by officers and GM", rReset = "Reset", rSave = "Save", rSaved = "rules saved and shared with the guild.",
    rLegend = "green: can ask · amber: only Minor upgrade or Pass · grey: only Pass",
    rRarity = "Rarity (master loot only)", rCouncil = "To council from", rDE = "Disenchant from", rRest = "The rest",
    rOverride = "Per rarity", rAuto = "auto", rEnch = "Enchanter", rAlways = "Always to council (ids)",
    rNever = "Recipes, materials and quest items are never disenchanted.",
    dCouncil = "Council", dDE = "Disenchant", dBank = "Bank", dLooter = "Looter",
    cols = { "Cloth", "Leather", "Mail", "Plate", "Dagger", "Fist", "1H Axe", "1H Mace", "1H Sword", "2H Axe", "2H Mace",
      "2H Sword", "Polearm", "Staff", "Ranged", "Thrown", "Wand", "Shield", "Relic" },
    quality = { [0] = "Poor", "Common", "Uncommon", "Rare", "Epic", "Legendary" },
  },
}
local function T(k) local l = ns.lang and ns.lang() or "es"; return (TX[l] or TX.es)[k] or TX.es[k] or k end
local function say(msg) if ns.say then ns.say(msg) else print(msg) end end

-- ── Utilidades ───────────────────────────────────────────────────────────────────────────
local function tok(s) return (tostring(s == nil and "" or s):gsub("[|;\n\r\"]", " ")) end
-- Hasta `max` letras (no bytes: las tildes ocupan dos).
local function cut(s, max)
  local out, n = {}, 0
  for ch in tostring(s or ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    n = n + 1
    if n > max then break end
    out[n] = ch
  end
  return table.concat(out), n
end
local function letters(s) local _, n = cut(s, 1e9); return n end
local function note(s) return (cut(tok(s):gsub("^%s+", ""):gsub("%s+$", ""), NOTE_MAX)) end
local function split(s, sep)
  sep = sep or ";"
  local out = {}
  for part in (s .. sep):gmatch("([^" .. sep .. "]*)" .. sep) do out[#out + 1] = part end
  return out
end
local function realm() return (GetNormalizedRealmName and GetNormalizedRealmName()) or (GetRealmName() or ""):gsub("[%s%-']", "") end
-- «Nombre-Reino» siempre con reino (el juego lo omite para el propio).
local function full(name)
  if not name or name == "" then return "" end
  if name:find("-", 1, true) then return name end
  return name .. "-" .. realm()
end
local function same(a, b) return full(a):lower() == full(b):lower() end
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

local function classOf(name)
  if not UnitClass then return nil end
  if same(name, UnitName("player")) then return select(2, UnitClass("player")) end
  local ok, _, token = pcall(UnitClass, short(name))
  if ok and token then return token end
  ok, _, token = pcall(UnitClass, name)
  return ok and token or nil
end

-- ── Reglas de la guild (sx1 «lr», clave «rules») ─────────────────────────────────────────
-- data (TAB entre campos): v1 ⇥ clases ⇥ consejo desde ⇥ desencantar desde ⇥ lo demás ⇥ por rareza ⇥ encantador ⇥ siempre al consejo
--   clases: «WARRIOR=2210…,PALADIN=…» — 19 casillas por clase (2 puede pedir, 1 solo Mejora menor o
--   Paso, 0 solo Paso): Tela, Cuero, Malla, Placas y las 15 armas de COLS. Lo mismo en el sitio
--   (shared/lootRules.ts). Destinos: council, de, bank, looter. Por rareza: «3:bank,5:council».
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "SHAMAN", "ROGUE", "DRUID", "PRIEST", "MAGE", "WARLOCK" }
local MAIN_ARMOR = { WARRIOR = 4, PALADIN = 4, DEATHKNIGHT = 4, HUNTER = 3, SHAMAN = 3, EVOKER = 3,
  ROGUE = 2, DRUID = 2, MONK = 2, DEMONHUNTER = 2, MAGE = 1, PRIEST = 1, WARLOCK = 1 }
local WEAPON_DEFAULT = {
  WARRIOR = "111111111111010", PALADIN = "001111111000011", HUNTER = "111011011111000", SHAMAN = "111101100100011",
  ROGUE = "110110000011000", DRUID = "110100100100001", PRIEST = "100100000100100", MAGE = "100010000100100", WARLOCK = "100010000100100",
}
local NCOL = 19
local DESTS = { council = true, de = true, bank = true, looter = true }
-- Columna (1-19) del ítem, o nil si no tiene restricción (capas, anillos, cuellos, abalorios…).
local ARMOR_SLOTS = { INVTYPE_HEAD = true, INVTYPE_SHOULDER = true, INVTYPE_CHEST = true, INVTYPE_ROBE = true,
  INVTYPE_WAIST = true, INVTYPE_LEGS = true, INVTYPE_FEET = true, INVTYPE_WRIST = true, INVTYPE_HAND = true }
local WEAPON_COL = { [15] = 5, [13] = 6, [0] = 7, [4] = 8, [7] = 9, [1] = 10, [5] = 11, [8] = 12, [6] = 13, [10] = 14,
  [2] = 15, [3] = 15, [18] = 15, [16] = 16, [19] = 17 }
local function columnOf(info)
  if not info then return nil end
  if info.classID == 4 then
    if ARMOR_SLOTS[info.equipLoc or ""] and (info.subclassID or 0) >= 1 and info.subclassID <= 4 then return info.subclassID end
    if info.subclassID == 6 then return 18 end -- escudo
    if (info.subclassID or 0) >= 7 and info.subclassID <= 11 then return 19 end -- libro, ídolo, tótem, sigilo, reliquia
    return nil
  end
  if info.classID == 2 then return WEAPON_COL[info.subclassID or -1] end
  return nil
end

local function defaultRow(cls)
  local main, out = MAIN_ARMOR[cls] or 0, {}
  for a = 1, 4 do out[a] = a == main and 2 or (a < main and 1 or 0) end
  local w = WEAPON_DEFAULT[cls] or string.rep("1", 15)
  for i = 1, 15 do out[4 + i] = w:sub(i, i) == "1" and 2 or 0 end
  return out
end
local function defaultRules()
  local r = { classes = {}, council = 4, de = 2, rest = "bank", ov = {}, enchanter = "", always = {} }
  for _, c in ipairs(CLASSES) do r.classes[c] = defaultRow(c) end
  return r
end
local function encodeRules(r)
  local cls = {}
  for _, c in ipairs(CLASSES) do
    local row = r.classes[c] or defaultRow(c)
    local d = {}
    for i = 1, NCOL do d[i] = tostring(row[i] or 0) end
    cls[#cls + 1] = c .. "=" .. table.concat(d)
  end
  local ov = {}
  for q = 0, 6 do if r.ov[q] then ov[#ov + 1] = q .. ":" .. r.ov[q] end end
  local always = {}
  for id in pairs(r.always or {}) do always[#always + 1] = id end
  table.sort(always)
  return table.concat({ "v1", table.concat(cls, ","), r.council, r.de, r.rest, table.concat(ov, ","), tok(r.enchanter or ""),
    table.concat(always, ",") }, "\t")
end
local function decodeRules(data)
  local r = defaultRules()
  local f = split(tostring(data or ""), "\t")
  if f[1] ~= "v1" then return r end
  for part in (f[2] or ""):gmatch("[^,]+") do
    local c, digits = part:match("^(%u+)=([012]+)$")
    if c and #digits == NCOL then
      local row = {}
      for i = 1, NCOL do row[i] = tonumber(digits:sub(i, i)) end
      r.classes[c] = row
    end
  end
  r.council = tonumber(f[3]) or r.council
  r.de = tonumber(f[4]) or r.de
  r.rest = DESTS[f[5] or ""] and f[5] or r.rest
  for q, d in (f[6] or ""):gmatch("(%d):(%a+)") do if DESTS[d] then r.ov[tonumber(q)] = d end end
  r.enchanter = f[7] or ""
  for id in (f[8] or ""):gmatch("%d+") do r.always[tonumber(id)] = true end
  return r
end
local rulesCache, rulesKey
local function rules()
  local rec = ns.shared and ns.shared.get and ns.shared.get("lr", "rules")
  local data = rec and rec.data or ""
  if rulesCache and rulesKey == data then return rulesCache end
  rulesCache, rulesKey = decodeRules(data), data
  return rulesCache
end

-- «Clases: …» del tooltip (ítems de conjunto, fichas): el nombre de la clase tiene que estar.
local scanTip
local function tooltipClasses(link)
  if not link or not ITEM_CLASSES_ALLOWED then return nil end
  local pattern = "^" .. ITEM_CLASSES_ALLOWED:gsub("([%(%)%.%-%+%?%[%]%^%$])", "%%%1"):gsub("%%%%s", "(.+)") .. "$"
  local lines = {}
  if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
    local ok, data = pcall(C_TooltipInfo.GetHyperlink, link)
    for _, l in ipairs(ok and data and data.lines or {}) do lines[#lines + 1] = l.leftText end
  elseif CreateFrame then
    if not scanTip then
      scanTip = CreateFrame("GameTooltip", "RebirthTrackCouncilScan", nil, "GameTooltipTemplate")
      if scanTip.SetOwner then scanTip:SetOwner(UIParent, "ANCHOR_NONE") end
    end
    pcall(function()
      scanTip:ClearLines(); scanTip:SetHyperlink(link)
      for i = 1, (scanTip:NumLines() or 0) do
        local fs = _G["RebirthTrackCouncilScanTextLeft" .. i]
        lines[#lines + 1] = fs and fs:GetText()
      end
    end)
  end
  for _, l in ipairs(lines) do
    local list = type(l) == "string" and l:match(pattern)
    if list then
      local set = {}
      for c in list:gmatch("[^,]+") do set[(c:gsub("^%s+", ""):gsub("%s+$", "")):lower()] = true end
      return set
    end
  end
  return nil
end
local function className(token)
  local t = (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token]) or nil
  local f = (LOCALIZED_CLASS_NAMES_FEMALE and LOCALIZED_CLASS_NAMES_FEMALE[token]) or nil
  return t, f
end

-- Estadísticas: si el ítem trae estadísticas principales y ninguna le sirve a la clase, solo Mejora menor.
local USEFUL = {
  WARRIOR = { STRENGTH = true, AGILITY = true }, ROGUE = { AGILITY = true, STRENGTH = true }, HUNTER = { AGILITY = true, INTELLECT = true },
  MAGE = { INTELLECT = true, SPIRIT = true }, PRIEST = { INTELLECT = true, SPIRIT = true }, WARLOCK = { INTELLECT = true, SPIRIT = true },
}
local function uselessStats(link, cls)
  local want = USEFUL[cls or ""]
  if not want or not GetItemStats then return false end
  local ok, stats = pcall(GetItemStats, link)
  if not ok or type(stats) ~= "table" then return false end
  local any = false
  for k in pairs(stats) do
    local s = k:match("^ITEM_MOD_(%u+)_SHORT$")
    if s == "STRENGTH" or s == "AGILITY" or s == "INTELLECT" or s == "SPIRIT" then
      any = true
      if want[s] then return false end
    end
  end
  return any
end

-- Qué puede pedir esa clase: 2 todo, 1 solo Mejora menor o Paso, 0 solo Paso, nil = no se sabe (todo).
-- Devuelve también el motivo (para mostrarlo).
local function verdict(item, cls)
  local info = itemInfo(item)
  if not info or not cls then return nil end
  local allowed = tooltipClasses(info.link)
  if allowed then
    local m, f = className(cls)
    if (m or f) and not allowed[(m or ""):lower()] and not allowed[(f or ""):lower()] then return 0, "rsnClasses" end
  end
  local col = columnOf(info)
  local row = col and rules().classes[cls]
  local v = row and row[col]
  if v == nil then return nil end
  if v == 0 then return 0, col <= 4 and "rsnArmor" or "rsnWeapon" end
  if v == 1 then return 1, col <= 4 and "rsnLight" or "rsnWeapon" end
  if col <= 4 and uselessStats(info.link, cls) then return 1, "rsnStats" end
  return 2
end

-- A dónde va un ítem que salió con botín maestro, según su rareza.
local NEVER_DE = { [7] = true, [9] = true, [12] = true } -- materiales, recetas, misión
local function destination(item)
  local info = itemInfo(item) or {}
  local r = rules()
  if r.always[itemId(item) or 0] then return "council" end
  local q = info.quality or 0
  local d = r.ov[q] or (q >= r.council and "council") or (q >= r.de and "de") or r.rest
  if d == "de" and (FOREVER or NEVER_DE[info.classID or -1] or (info.equipLoc or "") == "") then
    d = r.rest ~= "de" and r.rest or "bank"
  end
  return d
end
local DEST_CODE = { council = "c", de = "d", bank = "b", looter = "l" }
local CODE_DEST = { c = "council", d = "de", b = "bank", l = "looter" }

-- ── Lo que manda la web (Plans.lua → RebirthTrackCouncil) ────────────────────────────────
--   RebirthTrackCouncil = { at = hora, ranks = { 0, 1 }, players = { forever = { "Nombre-Reino;rango;asistidas;recibidos", … }, … } }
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

-- ── Prioridad (la misma que shared/lootPriority.ts del sitio) ────────────────────────────
-- 0) el Renegado va último siempre; 1) le sirve (mejora, o sin datos de equipo) antes que a quien no
-- le sube; 2) Caballero antes que Recluta; 3) no sacó nada hoy; 4) menos botín por raid asistida;
-- 5) más mejora. Acá además manda la intención: BiS antes que Mejora menor. Es una ayuda: decide el consejo.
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
local demo = nil -- modo demo (/rt loot demo): nada se manda por el canal ni se guarda
local state = { sessions = {}, order = {} } -- reparto → { ml, mlName, items = { [n] = {…} }, council, closed }
local seen = {}

local function lines()
  local d = ns.db and ns.db() or {}
  d.council = d.council or {}
  return d.council
end
local function getItem(s, n)
  s.items[n] = s.items[n] or { n = n, responses = {} }
  return s.items[n]
end

-- Aplica una línea (tipo, dueño, hora, campos) al estado.
local function apply(kind, owner, at, f)
  local sid = f[1]
  if kind == "lc1" then
    if not state.sessions[sid] then state.order[#state.order + 1] = sid end
    state.sessions[sid] = state.sessions[sid] or { items = {}, council = {} }
    local s = state.sessions[sid]
    s.sid, s.ml, s.mlName, s.at = sid, owner, f[2], at
    s.instanceId, s.difficulty, s.encounterId, s.boss, s.instance = tonumber(f[3]), tonumber(f[4]), tonumber(f[5]), f[6], f[7]
    return
  end
  local s = state.sessions[sid]
  if not s then return end
  if kind == "lx1" then s.closed = true; return end
  if kind == "lm1" then
    s.council = {}
    for name in (f[2] or ""):gmatch("[^,]+") do s.council[#s.council + 1] = name end
    return
  end
  local it = getItem(s, tonumber(f[2]) or 0)
  if kind == "ld1" then
    it.item, it.ilvl, it.equipLoc, it.looter = f[3], tonumber(f[4]) or 0, f[5], f[6]
    it.dest = CODE_DEST[f[7] or ""] or "council"
  elseif kind == "lp1" then
    it.asked = it.asked or at
  elseif kind == "lr1" then
    local old = it.responses[f[3]]
    if not old or (old.at or 0) <= at then
      it.responses[f[3]] = { kind = f[4], delta = tonumber(f[5]), eq = f[6], note = f[7], at = at }
    end
  elseif kind == "la1" then
    if not it.award or (it.award.at or 0) <= at then
      it.award = { to = f[3], kind = f[4], how = f[5], by = f[6], at = at }
      it.delivered = nil
      if f[5] == "self" or f[5] == "bank" or f[5] == "ml" then it.delivered = at end
    end
  elseif kind == "lg1" then
    if it.award and same(it.award.to, f[3]) then it.delivered = at end
  elseif kind == "lo1" then
    it.open = true
  end
end

-- Anota una línea (si no estaba) y la aplica.
local REPEATS = { lr1 = true, la1 = true }
local function record(kind, owner, payload, at)
  local key = kind .. ";" .. owner .. ";" .. payload
  if REPEATS[kind] then key = key .. ";" .. (at or time()) end -- respuestas y elecciones se repiten
  if seen[key] then return false end
  seen[key] = true
  local t = math.floor(at or time())
  if demo then apply(kind, owner, t, split(payload)); return true end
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
      if REPEATS[kind] then key = key .. ";" .. at end
      seen[key] = true
      apply(kind, owner, tonumber(at), split(payload))
    end
  end
end

-- El consejo abierto más nuevo (de hace menos de 8 h).
local function current()
  for i = #state.order, 1, -1 do
    local s = state.sessions[state.order[i]]
    if s and not s.closed and time() - (s.at or 0) < KEEP_OPEN then return s end
  end
  return nil
end

local function isML(s) return s and s.ml == UnitGUID("player") end
local function isCouncil(s, name)
  if not s then return false end
  if same(s.mlName, name) then return true end
  for _, c in ipairs(s.council or {}) do if same(c, name) then return true end end
  return false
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
  if demo or not channel() or #queue >= 600 then return end
  queue[#queue + 1] = { msg = msg }
  if not pumping then pumping = true; C_Timer.After(0, pump) end
end

local function chat(msg)
  if demo or not channel() or not SendChatMessage then return end
  pcall(SendChatMessage, msg, channel())
end

-- ── Acciones (lo propio se anota al toque; lo de los demás llega por el canal) ───────────
local refresh -- ventanas

local function lc1(s) return table.concat({ s.sid, tok(s.mlName), s.instanceId or 0, s.difficulty or 0, s.encounterId or 0, tok(s.boss), tok(s.instance) }, ";") end
local function ld1(s, n, it)
  return table.concat({ s.sid, n, it.item, it.ilvl or 0, it.equipLoc or "", tok(it.looter or ""), DEST_CODE[it.dest or "council"] or "c" }, ";")
end
local function membersPayload(s) return s.sid .. ";" .. tok(table.concat(s.council or {}, ",")) end

local function saved()
  local d = ns.db and ns.db() or {}
  return d
end

local function setCouncil(s, names, remember)
  if not s or not isML(s) then return end
  local list = {}
  for _, n in ipairs(names or {}) do if n ~= "" and not same(n, s.mlName) then list[#list + 1] = full(n) end end
  table.sort(list)
  local p = s.sid .. ";" .. tok(table.concat(list, ","))
  record("lm1", s.ml, p)
  send("M;" .. p)
  if remember ~= nil then
    local d = saved()
    d.councilMembers = remember and list or nil
  end
end

-- Abre un consejo (uno por noche y por looter: si hay uno abierto, se suma a ese).
local lastBoss = {}
local function openSession()
  local s = current()
  if s and isML(s) then return s end
  local guid = UnitGUID("player")
  local name, _, difficulty, _, _, _, _, instanceId = GetInstanceInfo()
  local new = {
    sid = string.format("%x", time()), mlName = meFull(), instanceId = instanceId or 0, difficulty = difficulty or 0,
    encounterId = (time() - (lastBoss.at or 0) < 600) and lastBoss.id or 0,
    boss = (time() - (lastBoss.at or 0) < 600) and lastBoss.name or "", instance = name or "",
  }
  while state.sessions[new.sid] do new.sid = string.format("%x", tonumber(new.sid, 16) + 1) end
  record("lc1", guid, lc1(new))
  send("S;" .. lc1(new) .. ";" .. guid)
  s = state.sessions[new.sid]
  local remembered = saved().councilMembers
  if type(remembered) == "table" and #remembered > 0 then setCouncil(s, remembered) end
  return s
end

local function award(s, n, winner, kind, how) end -- (se define abajo)

-- Suma ítems al consejo ({ item = "item:…", looter = …, dest = … }) y devuelve sus números.
local function addItems(items)
  if #items == 0 then return nil, {} end
  local s = openSession()
  local guid, nums = s.ml, {}
  local n = 0
  for k in pairs(s.items) do n = math.max(n, k) end
  for _, it in ipairs(items) do
    n = n + 1
    local info = itemInfo(it.item) or {}
    local row = { item = it.item, ilvl = info.ilvl or 0, equipLoc = info.equipLoc or "", looter = it.looter or meFull(), dest = it.dest or "council" }
    local p = ld1(s, n, row)
    record("ld1", guid, p); send("I;" .. p)
    nums[#nums + 1] = n
    -- Lo que no va al consejo se resuelve solo: banco y looter al instante; desencantar, al encantador.
    if row.dest == "bank" then award(s, n, meFull(), "", "bank")
    elseif row.dest == "looter" then award(s, n, meFull(), "", "self")
    elseif row.dest == "de" then
      local ench = rules().enchanter
      if ench ~= "" then award(s, n, full(ench), "", "de") end
    end
  end
  if blocked and ns.councilAnnounceChat then ns.councilAnnounceChat(s) end
  return s, nums
end

-- Pide intenciones por esos ítems.
local function ask(s, nums)
  if not s or not isML(s) then return end
  local links = {}
  for _, n in ipairs(nums) do
    local it = s.items[n]
    if it and it.item and not it.asked and not it.award then
      local p = s.sid .. ";" .. n
      record("lp1", s.ml, p); send("P;" .. p)
      links[#links + 1] = linkOf(it.item)
    end
  end
  if blocked and #links > 0 and ns.councilAnnounceChat then ns.councilAnnounceChat(s) end
end
local function unasked(s)
  local out = {}
  for n, it in pairs(s and s.items or {}) do
    if it.item and not it.asked and not it.award and (it.dest or "council") == "council" then out[#out + 1] = n end
  end
  table.sort(out)
  return out
end

-- Si ese jugador puede mandar esa intención por el ítem.
local function allowed(it, name, kind)
  if kind == "pass" or it.open then return true end
  local v = verdict(it.item, classOf(name))
  if v == 0 then return false end
  if v == 1 then return kind ~= "bis" end
  return true
end

local function openToAll(s, n)
  local it = s and s.items[n]
  if not it or not isML(s) or it.open then return end
  local p = s.sid .. ";" .. n
  record("lo1", s.ml, p)
  send("O;" .. p)
end

local CHUNK = 180
local function respond(s, n, kind, txt)
  local it = s and s.items[n]
  if not it or not it.item or it.award or s.closed or not KIND_ORDER[kind] or not allowed(it, meFull(), kind) then return end
  local eq, delta = (ns._councilEquipped or function() return "", nil end)(it.equipLoc, it.ilvl)
  local nt = kind == "bis" and note(txt) or ""
  local p = table.concat({ s.sid, n, meFull(), kind, delta or "", eq, nt }, ";")
  record("lr1", s.ml, p)
  if #p + 2 <= 250 then send("R;" .. p); return end
  -- La nota no entra en un mensaje: la respuesta va con cuántos trozos vienen y la nota aparte.
  local parts, rest = {}, nt
  while #rest > 0 do
    local piece = rest:sub(1, CHUNK)
    -- no cortar una letra con tilde por la mitad
    while #piece > 0 and #piece < #rest and rest:byte(#piece + 1) and rest:byte(#piece + 1) >= 128 and rest:byte(#piece + 1) < 192 do piece = piece:sub(1, -2) end
    parts[#parts + 1] = piece
    rest = rest:sub(#piece + 1)
  end
  send("R;" .. table.concat({ s.sid, n, meFull(), kind, delta or "", eq, "", #parts }, ";"))
  for i, piece in ipairs(parts) do send("C;" .. table.concat({ s.sid, n, meFull(), i, #parts, piece }, ";")) end
end

-- ── Entregar: intercambio con el ítem puesto ─────────────────────────────────────────────
-- La unidad de la banda de ese jugador.
local function unitOf(name)
  if same(name, UnitName("player")) then return "player" end
  local n = GetNumGroupMembers and GetNumGroupMembers() or 0
  local raid = IsInRaid and IsInRaid()
  for i = 1, n do
    local u = raid and ("raid" .. i) or ("party" .. i)
    local un, ur = UnitName(u)
    if un and same(ur and ur ~= "" and (un .. "-" .. ur) or un, name) then return u end
  end
  return nil
end
local function inRange(name)
  local u = unitOf(name)
  if not u or u == "player" then return false end
  if CheckInteractDistance then
    local ok, res = pcall(CheckInteractDistance, u, 2) -- 2 = distancia de intercambio
    return ok and res and true or false
  end
  return false
end
-- Dónde está el ítem en las bolsas (por id; si hay varios, el primero).
local function findInBags(item)
  local id = itemId(item)
  local numSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  local getLink = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
  if not id or not numSlots or not getLink then return nil end
  for bag = 0, 4 do
    for slot = 1, numSlots(bag) or 0 do
      local link = getLink(bag, slot)
      if link and itemId(link) == id then return bag, slot end
    end
  end
  return nil
end

local trade = nil -- { to, list = { { s, n } } }: lo que hay que poner al abrir el intercambio
local placed = {} -- lo que quedó puesto en el intercambio abierto
local function pendingFor(s, name)
  local out = {}
  for n, it in pairs(s and s.items or {}) do
    if it.award and not it.delivered and same(it.award.to, name) and (it.award.how == "trade" or it.award.how == "de") then out[#out + 1] = n end
  end
  table.sort(out)
  return out
end
local function deliver(s, n)
  local it = s and s.items[n]
  if not it or not it.award or it.delivered or not isML(s) then return false end
  local to = it.award.to
  if demo or not inRange(to) then say(T("notInRange"):format(short(to))); return false end
  local list = {}
  for _, k in ipairs(pendingFor(s, to)) do if #list < 6 then list[#list + 1] = { s = s, n = k } end end
  trade = { to = to, list = list }
  say(T("tradeIt"):format(short(to), linkOf(it.item)))
  if InitiateTrade then pcall(InitiateTrade, unitOf(to)) end
  return true
end
local function markDelivered(s, n, to)
  local p = table.concat({ s.sid, n, tok(to) }, ";")
  record("lg1", s.ml, p); send("G;" .. p)
  say(T("deliveredMsg"):format(linkOf(s.items[n].item), short(to)))
end
local function onTradeShow()
  placed = {}
  if not trade then return end
  local target = UnitName and UnitName("NPC")
  if target and not same(target, trade.to) then trade = nil; return end
  local pickup = (C_Container and C_Container.PickupContainerItem) or PickupContainerItem
  for i, e in ipairs(trade.list) do
    local bag, slot = findInBags(e.s.items[e.n].item)
    if bag and pickup and ClickTradeButton then
      pickup(bag, slot); ClickTradeButton(i)
      placed[#placed + 1] = e
    end
  end
end
local function onTradeDone()
  for _, e in ipairs(placed) do
    local it = e.s.items[e.n]
    if it and it.award and not it.delivered then markDelivered(e.s, e.n, it.award.to) end
  end
  placed, trade = {}, nil
  if refresh then refresh() end
end

-- Elegir (consejo) y adjudicar. Si se lo queda el looter queda entregado al toque; si va a otro, el
-- looter lo entrega por intercambio (si está en rango, en el momento).
function award(s, n, winner, kind, how)
  local it = s and s.items[n]
  if not it or not it.item or it.delivered or s.closed then return end
  local me = meFull()
  if not isML(s) and not isCouncil(s, me) then return end
  winner = winner ~= "" and full(winner) or ""
  if not how then how = same(winner, s.mlName) and "self" or "trade" end
  if how == "trade" and same(winner, s.mlName) then how = "self" end
  local p = table.concat({ s.sid, n, tok(winner), kind or "", how, me }, ";")
  record("la1", s.ml, p)
  send("A;" .. p)
  if not isML(s) then return end
  local link = linkOf(it.item)
  if how == "de" then chat(T("chatDE"):format(link, short(winner)))
  elseif how == "bank" then chat(T("chatBank"):format(link))
  elseif how == "trade" or how == "self" then
    chat(T("chatAward"):format(link, short(winner), T(kind ~= "" and kind or "pass")))
  end
  if (how == "trade" or how == "de") and winner ~= "" then
    if inRange(winner) then deliver(s, n) else say(T("notInRange"):format(short(winner))) end
  end
end

local function closeSession(s)
  if not s or not isML(s) then return end
  record("lx1", s.ml, s.sid)
  send("X;" .. s.sid)
  say(T("closed"))
end

-- Con botín maestro, las tiradas (/roll) no cuentan: el consejo decide (Rolls.lua lo marca así).
function ns.councilRoll()
  local method
  if C_PartyInfo and C_PartyInfo.GetLootMethod then method = C_PartyInfo.GetLootMethod()
  elseif GetLootMethod then method = GetLootMethod() end
  if method == "master" or (Enum and Enum.LootMethod and method == Enum.LootMethod.Masterlooter) then return { none = true } end
  return nil
end
function ns.councilRoundState() return nil end

-- Mensaje de otro addon.
local requested, notes = {}, {}
local function onMessage(prefix, msg, chan, sender)
  if prefix ~= PREFIX or type(msg) ~= "string" then return end
  sender = full(sender)
  if same(sender, meFull()) then return end
  local kind, rest = msg:match("^(%u);(.*)$")
  if not kind then return end
  local f = split(rest)
  if kind == "S" then
    local guid = f[8]
    if not guid or not guid:match("^Player%-[%w%-]+$") or not same(f[2], sender) then return end
    local isNew = not state.sessions[f[1]]
    record("lc1", guid, table.concat(f, ";", 1, 7))
    if isNew then say(T("opened"):format(short(sender))) end
    return
  end
  local s = state.sessions[f[1]]
  if not s then
    if kind ~= "Q" and not requested[f[1]] then requested[f[1]] = true; send("Q;" .. f[1]) end
    return
  end
  local fromML = same(sender, s.mlName)
  if kind == "I" and fromML then record("ld1", s.ml, rest)
  elseif kind == "P" and fromML then
    local n = tonumber(f[2]) or 0
    local it = s.items[n]
    local isNew = it and not it.asked
    record("lp1", s.ml, s.sid .. ";" .. n)
    if isNew and it.item then
      say(T("askedYou"):format(short(s.mlName), linkOf(it.item)))
      if refresh then refresh(true, n) end
    end
  elseif kind == "R" and same(f[3], sender) then
    local it = s.items[tonumber(f[2]) or 0]
    if not it or not allowed(it, sender, f[4]) then return end
    local chunks = tonumber(f[8])
    if chunks and chunks > 0 and chunks <= 4 then
      local key = f[1] .. ";" .. f[2] .. ";" .. sender:lower()
      notes[key] = { fields = { f[1], f[2], f[3], f[4], f[5], f[6] }, total = chunks, parts = {}, got = 0, at = time() }
    else
      record("lr1", s.ml, table.concat(f, ";", 1, 7))
    end
  elseif kind == "C" and same(f[3], sender) then
    local key = f[1] .. ";" .. f[2] .. ";" .. sender:lower()
    local w = notes[key]
    local i = tonumber(f[4])
    if w and i and not w.parts[i] then
      w.parts[i] = table.concat(f, ";", 6)
      w.got = w.got + 1
      if w.got >= w.total then
        notes[key] = nil
        local fields = w.fields
        fields[7] = note(table.concat(w.parts))
        record("lr1", s.ml, table.concat(fields, ";"), w.at)
      end
    end
  elseif kind == "O" and fromML then record("lo1", s.ml, s.sid .. ";" .. (tonumber(f[2]) or 0))
  elseif kind == "A" and same(f[6], sender) and isCouncil(s, sender) then record("la1", s.ml, rest)
  elseif kind == "G" and fromML then record("lg1", s.ml, rest)
  elseif kind == "M" and fromML then record("lm1", s.ml, rest)
  elseif kind == "X" and fromML then record("lx1", s.ml, s.sid)
  elseif kind == "Q" and isML(s) then
    send("S;" .. lc1(s) .. ";" .. s.ml)
    if #(s.council or {}) > 0 then send("M;" .. membersPayload(s)) end
    for n, it in pairs(s.items) do
      if it.item then send("I;" .. ld1(s, n, it)) end
      if it.asked then send("P;" .. s.sid .. ";" .. n) end
      if it.open then send("O;" .. s.sid .. ";" .. n) end
      if it.award then send("A;" .. table.concat({ s.sid, n, tok(it.award.to), it.award.kind or "", it.award.how or "", tok(it.award.by) }, ";")) end
      if it.delivered and it.award and (it.award.how == "trade" or it.award.how == "de") then send("G;" .. table.concat({ s.sid, n, tok(it.award.to) }, ";")) end
    end
  end
  if refresh then refresh() end
end

-- Respuestas por susurro (cuando el juego bloquea los mensajes de addon): «1 bis», «2 mejora», «3 paso».
local WORDS = { bis = "bis", need = "bis", mejora = "upgrade", menor = "upgrade", upgrade = "upgrade", up = "upgrade",
  minor = "upgrade", paso = "pass", pass = "pass", pasar = "pass" }
local function onWhisper(msg, sender)
  local s = current()
  if not s or not isML(s) or type(msg) ~= "string" then return end
  local n, word, rest = msg:lower():match("^%s*(%d+)%s+(%a+)%s*(.-)%s*$")
  local kind = word and WORDS[word]
  n = tonumber(n)
  if not kind or not n or not s.items[n] or not s.items[n].item or s.items[n].award then return end
  local who = full(sender)
  if not allowed(s.items[n], who, kind) then return end
  local p = table.concat({ s.sid, n, who, kind, "", "", kind == "bis" and note(rest) or "" }, ";")
  record("lr1", s.ml, p)
  if #p + 2 <= 250 then send("R;" .. p) end
  if SendChatMessage then pcall(SendChatMessage, T("whisperOk"):format(T(kind), n), "WHISPER", nil, sender) end
  if refresh then refresh() end
end

function ns.councilAnnounceChat(s)
  if not s then return end
  local parts = {}
  for n = 1, 60 do local it = s.items[n]; if it and it.item and it.asked and not it.award then parts[#parts + 1] = n .. ") " .. linkOf(it.item) end end
  if #parts > 0 then chat(T("chatItems"):format(table.concat(parts, " "))) end
end
function ns.councilOnBlocked()
  say(T("blocked"))
  local s = current()
  if s and isML(s) then ns.councilAnnounceChat(s) end
end

-- ── Lo que tengo puesto en la ranura del ítem ────────────────────────────────────────────
local SLOTS = {
  INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_BODY = { 4 }, INVTYPE_CHEST = { 5 },
  INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 },
  INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
  INVTYPE_WEAPON = { 16, 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
  INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_HOLDABLE = { 17 }, INVTYPE_RANGED = { 18, 16 }, INVTYPE_RANGEDRIGHT = { 18, 16 },
  INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
-- "id@ilvl,…" y cuánto ilvl gano contra lo peor de ahí (sin ranura, como los tokens: nil).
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
ns._councilEquipped = equippedFor

-- ── Botín maestro: el cadáver ────────────────────────────────────────────────────────────
local function masterLoot()
  local method
  if C_PartyInfo and C_PartyInfo.GetLootMethod then method = C_PartyInfo.GetLootMethod()
  elseif GetLootMethod then method = GetLootMethod() end
  return method == "master" or (Enum and Enum.LootMethod and method == Enum.LootMethod.Masterlooter) or false
end
-- ¿Soy el master looter? (sin el dato, el líder de banda).
local function iAmLooter()
  if not masterLoot() then return false end
  if GetLootMethod then
    local _, party, raid = GetLootMethod()
    if raid and UnitIsUnit then return UnitIsUnit("raid" .. raid, "player") and true or false end
    if party then return party == 0 end
  end
  return UnitIsGroupLeader and UnitIsGroupLeader("player") and true or false
end

local pendingLoot, lootedFrom = {}, {}
local function onLootOpened()
  if not iAmLooter() or not GetNumLootItems then return end
  local source = GetLootSourceInfo and GetLootSourceInfo(1)
  if source and lootedFrom[source] then return end
  local threshold = (GetLootThreshold and GetLootThreshold()) or 2
  local found = {}
  for slot = 1, GetNumLootItems() or 0 do
    local link = GetLootSlotLink and GetLootSlotLink(slot)
    local is = itemString(link)
    local q = (itemInfo(link) or {}).quality -- GetLootSlotInfo cambia el orden según la versión
    if is and (q or 0) >= threshold then found[#found + 1] = { item = is, slot = slot, looter = meFull(), dest = destination(is) } end
  end
  if #found == 0 then return end
  if source then lootedFrom[source] = true end
  pendingLoot = found
  if refresh then refresh(true) end
end
-- Levantar todo: el looter se da cada ítem a sí mismo y quedan en el consejo según su destino.
local function liftAll()
  local items = pendingLoot
  pendingLoot = {}
  if GiveMasterLoot and GetMasterLootCandidate then
    for i = #items, 1, -1 do
      local slot = items[i].slot
      if slot then
        for c = 1, 40 do
          local cand = GetMasterLootCandidate(slot, c)
          if cand and same(cand, UnitName("player")) then pcall(GiveMasterLoot, slot, c); break end
        end
      end
    end
  end
  local s = addItems(items)
  if refresh then refresh(true) end
  return s
end

-- Shift+clic sobre un ítem (bolsas o cadáver) con botín maestro: el looter pide intenciones por él.
local function shiftClick(link)
  if not IsShiftKeyDown or not IsShiftKeyDown() or not iAmLooter() then return end
  if ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() then return end -- está escribiendo: es el link al chat
  local is = itemString(link)
  if not is then return end
  local s = current()
  for n, it in pairs(s and isML(s) and s.items or {}) do
    if it.item == is and not it.award then ask(s, { n }); if refresh then refresh(true, n) end; return end
  end
  local s2, nums = addItems({ { item = is, looter = meFull(), dest = "council" } })
  ask(s2, nums)
  say(T("add"):format(linkOf(is)))
  if refresh then refresh(true, nums[1]) end
end
if hooksecurefunc and HandleModifiedItemClick then
  pcall(hooksecurefunc, "HandleModifiedItemClick", function(link) pcall(shiftClick, link) end)
end

-- ── Modo demo: un consejo de mentira con todos los estados, para ver las pantallas sin raid ─────
-- «demo» = sos el botín maestro; «demo consejo» = sos del consejo; «demo jugador» = te piden intenciones.
-- Usa gente de tu guild (para que salgan con su clase) y no manda ni guarda nada.
local DEMO_ITEMS = {
  -- ítem, destino, estado
  { 18814, "c", "fresh" },     -- Gargantilla del Señor del Fuego: sin pedir
  { 17076, "c", "asked" },     -- Filo de Robahuesos: pedido, con respuestas (BiS con nota, mejora, paso, cambio de idea)
  { 16921, "c", "asked" },     -- Halo de trascendencia: pedido, todavía nadie respondió… salvo uno
  { 18832, "c", "pending" },   -- Hoja brutal: elegido, entrega pendiente (fuera de rango)
  { 16863, "c", "delivered" }, -- Guanteletes de poderío: elegido y entregado
  { 17069, "c", "open" },      -- Marca del golpeador: abierto a todos (cualquiera puede pedir BiS)
  { 16797, "c", "self" },      -- Manto de arcanista: se lo quedó el botín maestro
  { 18264, "b", "bank" },      -- Plano (receta): al banco
  { 17010, "d", "de" },        -- Núcleo ígneo: a desencantar
}
local function demoPeople()
  local out, me = {}, meFull()
  if IsInGuild and IsInGuild() and GetGuildRosterInfo then
    for i = 1, math.min((GetNumGuildMembers and GetNumGuildMembers()) or 0, 200) do
      local n = GetGuildRosterInfo(i)
      if n and not same(n, me) then out[#out + 1] = full(n) end
      if #out >= 8 then break end
    end
  end
  local fake = { "Demo-Guerrero", "Demo-Paladín", "Demo-Cazador", "Demo-Pícaro", "Demo-Sacerdote", "Demo-Mago", "Demo-Brujo", "Demo-Druida" }
  for i = #out + 1, 8 do out[i] = full(fake[i]) end
  return out
end
local function startDemo(role)
  demo = role
  rebuild() -- saca un demo anterior
  local p, me, now = demoPeople(), meFull(), time()
  local iAmML = role == "ml"
  local ml, mlName = iAmML and UnitGUID("player") or "demo-ml", iAmML and me or p[8]
  local sid = "demo"
  local council = iAmML and { p[1], p[2], p[3] } or (role == "council" and { me, p[1], p[2] } or { p[1], p[2], p[3] })
  apply("lc1", ml, now - 600, { sid, mlName, 0, 0, 0, "Ragnaros", "Núcleo de Magma" })
  apply("lm1", ml, now - 600, { sid, table.concat(council, ",") })
  for n, d in ipairs(DEMO_ITEMS) do
    local is = "item:" .. d[1]
    local info = itemInfo(is) or {}
    apply("ld1", ml, now - 590, { sid, n, is, info.ilvl or 0, info.equipLoc or "", mlName, d[2] })
    local st, t = d[3], now - 580 + n
    local function r(who, kind, delta, eq, nt, at) apply("lr1", ml, at or t + 5, { sid, n, who, kind, delta or "", eq or "", nt or "" }) end
    if st ~= "fresh" and st ~= "bank" and st ~= "de" and st ~= "self" then apply("lp1", ml, t, { sid, n }) end
    if st == "asked" and n == 2 then
      r(p[1], "upgrade", 6, "item:18822", "", t + 4)
      r(p[1], "bis", 12, "item:18822", "Es mi BiS de fase 1 y no tengo nada en esa mano desde Molten Core.", t + 30) -- cambió de idea
      r(p[2], "upgrade", 3, "item:18203")
      r(p[3], "pass", nil, "", "")
      r(p[4], "bis", 15, "", "Nunca me cayó en 6 semanas.")
      if not iAmML then r(me, "upgrade", 4, "") end
    elseif st == "asked" then
      r(p[5], "upgrade", 2, "item:16813")
    elseif st == "pending" then
      r(p[1], "bis", 9, "", "Para tanquear Ragnaros."); r(p[6], "upgrade", 3, "")
      apply("la1", ml, t + 60, { sid, n, p[1], "bis", "trade", mlName })
    elseif st == "delivered" then
      r(p[2], "bis", 7, ""); r(p[7], "pass")
      apply("la1", ml, t + 60, { sid, n, p[2], "bis", "trade", mlName })
      apply("lg1", ml, t + 90, { sid, n, p[2] })
    elseif st == "open" then
      apply("lo1", ml, t + 2, { sid, n })
      r(p[3], "bis", 5, "", "Nadie de mi clase lo necesita.")
    elseif st == "self" then
      apply("la1", ml, t + 10, { sid, n, mlName, "", "self", mlName })
    elseif st == "bank" then
      apply("la1", ml, t + 1, { sid, n, mlName, "", "bank", mlName })
    elseif st == "de" then
      apply("la1", ml, t + 1, { sid, n, p[5], "", "de", mlName })
    end
  end
  say(T("demoOn"))
end
local function stopDemo()
  if not demo then return end
  demo = nil
  rebuild()
  say(T("demoOff"))
end

-- ── Comando /rt loot ──────────────────────────────────────────────────────────────────────
function ns.councilCommand(rest)
  rest = rest or ""
  local sub = rest:lower():match("^%s*(%S*)")
  if sub == "agregar" or sub == "add" or sub == "añadir" or sub == "pedir" then
    local found = {}
    for link in rest:gmatch("|H(item:[^|]+)|h") do local is = itemString(link); if is then found[#found + 1] = is end end
    if #found == 0 then for is in rest:gmatch("(item:[%-%d:]+)") do found[#found + 1] = itemString(is) end end
    if #found == 0 then say(T("noLink"))
    else
      local items = {}
      for _, is in ipairs(found) do items[#items + 1] = { item = is, looter = meFull(), dest = "council" }; say(T("add"):format(linkOf(is))) end
      local s, nums = addItems(items)
      if sub == "pedir" then ask(s, nums) end
    end
  elseif sub == "cerrar" or sub == "close" then
    local s = current()
    if s and isML(s) then closeSession(s) else say(T("none")) end
  elseif sub == "demo" then
    local arg = rest:lower():match("^%s*%S+%s+(%S+)") or ""
    if arg == "off" or arg == "salir" then stopDemo()
    else startDemo((arg == "consejo" or arg == "council") and "council" or ((arg == "jugador" or arg == "player") and "player" or "ml")) end
  elseif sub == "reglas" or sub == "rules" then
    if ns.openLootRules then ns.openLootRules() end
    return
  end
  if refresh then refresh(true) end
end

-- ── Ventanas ──────────────────────────────────────────────────────────────────────────────
local win, sel = nil, 1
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
local function hexText(hex, s) return "|cff" .. hex .. s .. "|r" end
local STRIP_MAX, ROW_H = 12, 20

-- Lo que ve cada uno: el consejo (y el looter) todo; el resto, lo que se pidió.
local function visibleItems(s)
  local out = {}
  local council = s and isCouncil(s, meFull())
  for n, it in pairs(s and s.items or {}) do
    if it.item and (council or it.asked) then out[#out + 1] = n end
  end
  table.sort(out)
  return out
end

-- Candidatos de un ítem con lo que sabe la web, en orden (BiS, Mejora menor, Paso; después la prioridad).
local function candidates(s, it)
  local w, today, out = web(), {}, {}
  for _, other in pairs(s.items) do
    if other.award and other.award.to ~= "" and (other.award.how == "trade" or other.award.how == "self") then
      today[other.award.to:lower()] = (today[other.award.to:lower()] or 0) + 1
    end
  end
  for name, r in pairs(it.responses) do
    local info = w[playerKey(name)] or {}
    out[#out + 1] = { name = name, kind = r.kind, delta = r.delta, eq = r.eq, note = r.note, at = r.at,
      rank = info.rank, attended = info.attended or 0, received = info.received or 0, today = today[name:lower()] or 0 }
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

-- Botón de intención: el color en el texto y el borde; el elegido, con fondo.
local function respStyle(self)
  local c, on = self.col, self.active
  if self.bgT.SetVertexColor then
    if on then self.bgT:SetVertexColor(c[1], c[2], c[3], 0.18) else self.bgT:SetVertexColor(0.078, 0.090, 0.118, 1) end
  end
  local k = on and 1 or 0.5
  self.edgeT:SetColor(c[1] * k, c[2] * k, c[3] * k, 1)
  if self.fs.SetTextColor then self.fs:SetTextColor(c[1], c[2], c[3]) end
end

local WIN_W = 640
local TOP, STRIP_H, ITEM_H, RESP_H = 33, 42, 76, 30
local Y_STRIP = -TOP
local Y_ITEM = Y_STRIP - STRIP_H - 12
local Y_RESP = Y_STRIP - STRIP_H - ITEM_H
local Y_STATUS = Y_RESP - RESP_H - 8
local Y_COUNCIL = Y_STATUS - 30
local Y_THEAD = Y_COUNCIL - 24
local Y_ROWS = Y_THEAD - 22
local WIN_H = -Y_ROWS + 10 * ROW_H + 4 + 36 + 1

local function createWindow()
  if win then return win end
  local U, C = ns.ui, ns.ui.C
  win = U.window("RebirthTrackCouncilFrame", WIN_W, WIN_H, T("title"), { point = { "CENTER", -250, 60 } })
  win.count = U.font(win.header, "GameFontHighlightSmall", C.muted, "RIGHT")
  if win.close then win.count:SetPoint("RIGHT", win.close, "LEFT", -10, 0) else win.count:SetPoint("RIGHT", -10, 0) end
  win.rulesBtn = U.button(win.header, T("rules"), nil, function() if ns.openLootRules then ns.openLootRules() end end, { h = 20 })
  win.rulesBtn:SetPoint("RIGHT", win.count, "LEFT", -10, 0)
  win.membersBtn = U.button(win.header, "", nil, function() if ns.openCouncilMembers then ns.openCouncilMembers() end end, { h = 20 })
  win.membersBtn:SetPoint("RIGHT", win.rulesBtn, "LEFT", -6, 0)
  win.rulesBtn.tip, win.membersBtn.tip = T("tipRules"), T("tipMembers")

  -- Tira con los ítems del consejo (el elegido con borde dorado) y, a la derecha, levantar lo del cadáver.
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
    ic:SetScript("OnClick", function(self) if self.pos then sel = self.pos; refresh() end end)
    itemTip(ic, function(self) return self.item end)
    win.icons[i] = ic
  end
  win.nxt = U.iconButton(strip, 22, T("next"), function() sel = sel + 1; refresh() end)
  win.lift = U.button(strip, "", "pri", function() liftAll(); sel = 1; refresh(true) end)
  win.lift:SetPoint("RIGHT", -10, 0)

  -- El ítem elegido: ícono grande, nombre (con el color de su calidad) y lo que tengo puesto.
  local function selItem() return win.curItem end
  win.bigIcon = U.icon(win, 52); win.bigIcon:SetPoint("TOPLEFT", 12, Y_ITEM)
  itemTip(win.bigIcon, selItem)
  win.item = CreateFrame("Button", nil, win); win.item:SetHeight(18)
  win.item:SetPoint("TOPLEFT", win.bigIcon, "TOPRIGHT", 12, 0); win.item:SetPoint("RIGHT", win, "RIGHT", -12, 0)
  win.itemText = U.font(win.item, "GameFontNormalLarge", C.text, "LEFT")
  win.itemText:SetPoint("LEFT"); win.itemText:SetPoint("RIGHT")
  itemTip(win.item, selItem)
  win.restrict = U.font(win, "GameFontHighlightSmall", C.amber, "LEFT")
  win.restrict:SetPoint("LEFT", win.bigIcon, "RIGHT", 12, 0); win.restrict:SetPoint("RIGHT", win, "TOPRIGHT", -12, Y_ITEM - 26)
  win.mine = U.font(win, "GameFontHighlightSmall", C.text, "LEFT")
  win.mine:SetPoint("LEFT", win.bigIcon, "RIGHT", 12, -16); win.mine:SetPoint("RIGHT", win, "TOPRIGHT", -12, Y_ITEM - 42)

  -- Responder: BiS (con la nota a la derecha), Mejora menor, Paso.
  win.kinds = {}
  for i, k in ipairs(KINDS) do
    local b = U.button(win, T(k), nil, function()
      local s = current()
      if s then respond(s, win.curN, k, win.note:GetText()); refresh() end
    end, { h = RESP_H, min = 96, font = "GameFontNormal" })
    b.resp, b.col = k, rgb(KIND_COLOR[k])
    b.tip = T("tip_" .. k)
    if i == 1 then b:SetPoint("TOPLEFT", 12, Y_RESP) end
    win.kinds[i] = b
  end
  win.note = U.input(win, 250, RESP_H, T("note"))
  win.note:SetPoint("LEFT", win.kinds[1], "RIGHT", 6, 0)
  if win.note.SetMaxLetters then win.note:SetMaxLetters(NOTE_MAX) end
  win.noteCount = U.font(win, "GameFontHighlightSmall", C.muted, "RIGHT")
  win.noteCount:SetPoint("BOTTOMRIGHT", win.note, "TOPRIGHT", 0, 2)
  if win.note.HookScript then
    win.note:HookScript("OnTextChanged", function(self) win.noteCount:SetText(T("noteCount"):format(letters(self:GetText() or ""), NOTE_MAX)) end)
  end
  win.kinds[2]:SetPoint("LEFT", win.note, "RIGHT", 6, 0)
  win.kinds[3]:SetPoint("LEFT", win.kinds[2], "RIGHT", 6, 0)
  win.status = U.font(win, "GameFontNormalSmall", C.green, "LEFT")
  win.status:SetPoint("LEFT", win, "TOPLEFT", 12, Y_STATUS - 8); win.status:SetPoint("RIGHT", win, "TOPRIGHT", -140, Y_STATUS - 8)
  win.deliverBtn = U.button(win, T("deliver"), "pri", function() local s = current(); if s then deliver(s, win.curN); refresh() end end)
  win.deliverBtn:SetPoint("RIGHT", win, "TOPRIGHT", -12, Y_STATUS - 8)
  win.deliverBtn.tip = T("tipDeliver")

  -- Consejo: intenciones en orden, en tabla; «Elegir» a la derecha.
  win.councilLine = U.hline(win, Y_COUNCIL, 0)
  win.councilTitle = U.font(win, "GameFontNormalSmall", C.muted, "LEFT")
  win.councilTitle:SetPoint("LEFT", win, "TOPLEFT", 12, Y_COUNCIL - 12)
  local cols = { { "player", 0, T("colPlayer") }, { "resp", 210, T("colResp") }, { "ilvl", 40, T("colIlvl"), "RIGHT" },
    { "has", 44, T("colHas") }, { "recv", 50, T("colRecv"), "RIGHT" }, { "act", 86, "" } }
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
    r.respT = cell("resp"); r.ilvl = cell("ilvl"); r.recv = cell("recv")
    r.has = U.icon(r, 16); r.has:SetPoint("LEFT", 8 + pos.has.x, 0)
    r.choose = U.button(r, T("choose"), "pri", function()
      local s = current()
      if s and r.c then award(s, win.curN, r.c.name, r.c.kind); refresh() end
    end, { h = 18 })
    r.choose:SetPoint("RIGHT", -8, 0)
    r.choose.tip = T("tipChoose")
    win.rows[i] = r
  end

  -- Barra de abajo: lo que decide el looter.
  win.footer = U.footer(win, 36)
  win.askBtn = U.button(win.footer, T("ask"), "pri", function() local s = current(); if s then ask(s, { win.curN }); refresh() end end)
  win.askAllBtn = U.button(win.footer, "", nil, function() local s = current(); if s then ask(s, unasked(s)); refresh() end end)
  win.free = U.button(win.footer, T("free"), nil, function() local s = current(); if s then openToAll(s, win.curN); refresh() end end)
  win.keep = U.button(win.footer, T("keep"), nil, function() local s = current(); if s then award(s, win.curN, meFull(), "", "self"); refresh() end end)
  win.de = U.button(win.footer, T("de"), nil, function()
    local s = current()
    local ench = rules().enchanter
    if ench == "" then say(T("noEnchanter")); if ns.openLootRules then ns.openLootRules() end; return end
    if s then award(s, win.curN, full(ench), "", "de"); refresh() end
  end)
  win.bank = U.button(win.footer, T("bank"), nil, function() local s = current(); if s then award(s, win.curN, meFull(), "", "bank"); refresh() end end)
  win.closeAll = U.button(win.footer, T("close"), "dng", function() closeSession(current()); refresh() end)
  win.closeAll:SetPoint("RIGHT", -24, 0)
  win.histBtn = U.button(win.footer, T("histBtn"), nil, function() if ns.openLootHistory then ns.openLootHistory() end end)
  win.histBtn:SetPoint("RIGHT", win.closeAll, "LEFT", -6, 0)
  win.askBtn.tip, win.askAllBtn.tip, win.free.tip, win.keep.tip = T("tipAsk"), T("tipAskAll"), T("tipFree"), T("tipKeep")
  win.de.tip, win.bank.tip, win.closeAll.tip, win.histBtn.tip = T("tipDe"), T("tipBank"), T("tipClose"), T("tipHist")
  -- Se agranda desde abajo a la derecha: las filas del consejo que entran según el alto.
  win.fit = 10
  U.resizable(win, "council", WIN_W, -Y_ROWS + 3 * ROW_H + 41, function(f)
    win.fit = math.max(1, math.min(MAX_ROWS, math.floor(((f:GetHeight() or WIN_H) + Y_ROWS - 41) / ROW_H)))
    if refresh then pcall(refresh) end
  end)
  win.fit = math.max(1, math.min(MAX_ROWS, math.floor(((win:GetHeight() or WIN_H) + Y_ROWS - 41) / ROW_H)))
  -- Mientras hay entregas pendientes, ver cada segundo si el ganador entró en rango.
  win.tick = 0
  win:SetScript("OnUpdate", function(_, dt)
    win.tick = win.tick + (dt or 0)
    if win.tick >= 1 then win.tick = 0; if win.pending then pcall(refresh) end end
  end)
  return win
end

local function statusText(s, it)
  local a = it.award
  if not a then return nil end
  local txt
  if a.how == "de" then txt = T("toDE"):format(short(a.to))
  elseif a.how == "bank" then txt = T("toBank")
  elseif a.how == "self" then txt = T("toSelf"):format(short(a.to))
  else txt = T("awardedTo"):format(short(a.to), T(a.kind ~= "" and a.kind or "pass"), short(a.by)) end
  if a.how == "trade" or a.how == "de" or a.how == "ml" then
    if it.delivered then txt = txt .. " · " .. T("delivered")
    else txt = txt .. " · " .. T("pendingDel") .. (isML(s) and not inRange(a.to) and (" (" .. T("outRange") .. ")") or "") end
  end
  return txt
end

function refresh(open, focusN)
  if not win and not open then return end
  createWindow()
  if open then win:Show() end
  if not win:IsShown() then return end
  local U, C = ns.ui, ns.ui.C
  local s = current()
  local ml = s and isML(s)
  local council = s and isCouncil(s, meFull())
  win.title:SetText(T("title"))
  win.lift:SetText(T("lift"):format(#pendingLoot))
  win.lift:SetShown(#pendingLoot > 0)
  win.membersBtn:SetText(T("members"):format(#(s and s.council or {}) + (s and 1 or 0)))
  win.membersBtn:SetShown(ml and true or false)
  win.rulesBtn:SetText(T("rules"))
  local items = visibleItems(s)
  local total = #items
  if focusN then for i, n in ipairs(items) do if n == focusN then sel = i end end end
  sel = math.max(1, math.min(sel, math.max(total, 1)))
  local n = items[sel]
  local it = s and n and s.items[n]
  local has = it and it.item
  win.curN = n
  win.curItem = has and it.item or nil
  win.count:SetText(has and T("item"):format(sel, total) or (s and T("noItem") or T("none")))

  -- Tira de ítems (atenuado lo ya resuelto; lo no pedido, con el borde apagado).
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
      local info = itemInfo(other.item)
      ic:SetItem(itemId(other.item), nil, info and info.icon)
      ic.ring:SetShown(p == sel)
      ic:SetAlpha((other.award and other.delivered) and 0.4 or (other.asked or other.award) and 1 or 0.7)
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
  local mineTxt = {}
  for part in eq:gmatch("[^,]+") do
    local id, lvl = part:match("^(%d+)@(%d+)$")
    if id then mineTxt[#mineTxt + 1] = linkOf("item:" .. id) .. " " .. lvl end
  end
  win.mine:SetText(has and (T("youHave"):format(#mineTxt > 0 and table.concat(mineTxt, ", ") or T("nothing"))
    .. (delta and delta ~= 0 and ((delta > 0 and "  |cff5fd49b+" or "  |cffff7a7e") .. delta .. "|r") or "")) or "")

  -- Responder (lo pedido y sin resolver).
  local mine = has and it.responses[meFull()]
  local canAnswer = has and it.asked and not it.award and not s.closed and true or false
  local v, why = nil, nil
  if has then v, why = verdict(it.item, classOf(meFull())) end
  if has and it.open then v = nil end
  for _, b in ipairs(win.kinds) do
    b:SetText(T(b.resp)); b:SetShown(canAnswer)
    b.active = mine and mine.kind == b.resp or false
    respStyle(b)
    local ok = b.resp == "pass" or v == nil or v == 2 or (v == 1 and b.resp == "upgrade")
    if b.SetEnabled then b:SetEnabled(ok) end
  end
  win.note:SetShown(canAnswer and (v == nil or v == 2)); win.noteCount:SetShown(canAnswer and (v == nil or v == 2))
  win.noteCount:SetText(T("noteCount"):format(letters(win.note:GetText() or ""), NOTE_MAX))
  local rtxt = ""
  if has and it.open then rtxt = T("freed")
  elseif canAnswer and v == 0 then rtxt = T("blockedFor"):format(T(why or "rsnArmor"))
  elseif canAnswer and v == 1 then rtxt = T("limitedFor"):format(T(why or "rsnLight")) end
  win.restrict:SetText(rtxt)
  local rc = (has and it.open) and C.green or C.amber
  if win.restrict.SetTextColor then win.restrict:SetTextColor(rc[1], rc[2], rc[3]) end

  local st = has and statusText(s, it)
  win.status:SetText(st or (mine and T("answered"):format(T(mine.kind)) or (has and not it.asked and council and T("notAsked") or "")))
  local sc = st and C.gold or (mine and rgb(KIND_COLOR[mine.kind] or "5fd49b")) or C.muted
  if win.status.SetTextColor then win.status:SetTextColor(sc[1], sc[2], sc[3]) end
  local canDeliver = ml and has and it.award and not it.delivered and (it.award.how == "trade" or it.award.how == "de") or false
  win.deliverBtn:SetShown(canDeliver)
  if canDeliver and win.deliverBtn.SetEnabled then win.deliverBtn:SetEnabled(inRange(it.award.to)) end
  local anyPending = false
  for _, other in pairs(ml and s.items or {}) do
    if other.award and not other.delivered and (other.award.how == "trade" or other.award.how == "de") then anyPending = true end
  end
  win.pending = anyPending

  -- Consejo.
  win.councilTitle:SetText(council and T("council"):upper() or ""); win.councilTitle:SetShown(council and true or false)
  win.councilLine:SetShown(council and true or false); win.thead:SetShown(council and has and true or false)
  local list = (council and has) and candidates(s, it) or {}
  if council and has and it.asked and #list == 0 then win.councilTitle:SetText(T("council"):upper() .. " · " .. T("noAnswers")) end
  for i, r in ipairs(win.rows) do
    local c = i <= (win.fit or MAX_ROWS) and list[i] or nil
    r.c = c
    r:SetShown(c and true or false)
    if c then
      local cc = U.classColor(classOf(c.name) or U.classOf(c.name))
      r.dot:SetColor(cc)
      r.name:SetText(short(c.name))
      if r.name.SetTextColor then r.name:SetTextColor(cc[1], cc[2], cc[3]) end
      local info = {}
      if c.rank then info[#info + 1] = T(c.rank) end
      if c.today > 0 then info[#info + 1] = T("today"):format(c.today) end
      local plus = ns._loot and ns._loot.wonThisWeek()[short(c.name):lower()]
      if plus then info[#info + 1] = hexText(U.HEX.amber, "+1") end
      r.info:SetText(table.concat(info, " · "))
      local who, nt = c.name, c.note
      r.onEnter = function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(who)
        if nt and nt ~= "" then GameTooltip:AddLine(nt, 1, 0.82, 0, true) end
        local hl = ns.loot and it.item and ns.loot.tooltipLines(itemId(it.item) or 0) or {}
        for _, l in ipairs(hl) do GameTooltip:AddLine(l, 1, 1, 1, true) end
        GameTooltip:AddLine(T("histClick"), 0.54, 0.56, 0.62); GameTooltip:Show()
      end
      r:SetScript("OnClick", function() if ns.openLootHistory then ns.openLootHistory(who) end end)
      local ntxt = (c.note and c.note ~= "") and (" " .. hexText(U.HEX.muted, "«" .. cut(c.note, 34) .. (letters(c.note) > 34 and "…" or "") .. "»")) or ""
      r.respT:SetText(hexText(KIND_COLOR[c.kind] or "ffffff", T(c.kind)) .. ntxt)
      if c.delta == nil then r.ilvl:SetText(hexText(U.HEX.muted, "·"))
      elseif c.delta > 0 then r.ilvl:SetText(hexText(U.HEX.green, "+" .. c.delta))
      elseif c.delta < 0 then r.ilvl:SetText(hexText(U.HEX.red, tostring(c.delta)))
      else r.ilvl:SetText(hexText(U.HEX.muted, "0")) end
      local eqId = tonumber(tostring(c.eq or ""):match("^(%d+)@"))
      r.has:SetShown(eqId and true or false)
      if eqId then r.has:SetItem(eqId) end
      r.recv:SetText((c.attended > 0 or c.received > 0) and T("hist"):format(c.received, c.attended) or hexText(U.HEX.muted, "·"))
      local picked = it.award and same(it.award.to, c.name)
      r.choose:SetText(picked and T("chosen") or T("choose"))
      r.choose:SetKind(picked and "on" or "pri")
      r.choose:SetShown(not it.delivered and not s.closed and c.kind ~= "pass")
    end
  end

  -- Barra de abajo (looter).
  local mlOpen = ml and has and not it.award and not s.closed and true or false
  local un = ml and unasked(s) or {}
  win.askBtn:SetShown(mlOpen and not it.asked and true or false)
  win.askAllBtn:SetText(T("askAll"):format(#un)); win.askAllBtn:SetShown(ml and not s.closed and #un > 1 and true or false)
  win.free:SetShown(mlOpen and it.asked and not it.open and true or false)
  win.keep:SetShown(mlOpen)
  win.de:SetShown(mlOpen and not FOREVER)
  win.bank:SetShown(mlOpen)
  win.closeAll:SetShown(ml and not s.closed and true or false)
  local x = 12
  for _, b in ipairs({ win.askBtn, win.askAllBtn, win.free, win.keep, win.de, win.bank }) do
    if b:IsShown() then
      b:ClearAllPoints(); b:SetPoint("LEFT", win.footer, "LEFT", x, 0)
      x = x + (b:GetWidth() or 0) + 6
    end
  end
  return n
end

-- ── Consejo de la noche: quiénes deciden (lo arma el looter) ─────────────────────────────
local mwin
local function roster()
  local out = {}
  local n = GetNumGroupMembers and GetNumGroupMembers() or 0
  for i = 1, n do
    local name = GetRaidRosterInfo and GetRaidRosterInfo(i)
    if name then out[#out + 1] = full(name) end
  end
  if #out == 0 then out[1] = meFull() end
  table.sort(out)
  return out
end
function ns.openCouncilMembers()
  local s = current() or openSession()
  if not s or not isML(s) then say(T("notML")); return end
  local U, C = ns.ui, ns.ui.C
  if not mwin then
    mwin = U.window("RebirthTrackCouncilMembersFrame", 380, 470, T("mTitle"), { point = { "CENTER", 120, 40 } })
    mwin.checks = {}
    for i = 1, 40 do
      local c = U.check(mwin, "", nil)
      c:SetPoint("TOPLEFT", 14 + ((i - 1) % 2) * 180, -44 - math.floor((i - 1) / 2) * 18)
      mwin.checks[i] = c
    end
    mwin.remember = U.check(mwin, T("mRemember"), nil)
    mwin.remember:SetPoint("BOTTOMLEFT", 14, 48)
    mwin.footer = U.footer(mwin, 36)
    mwin.save = U.button(mwin.footer, T("mSave"), "pri", function()
      local names = {}
      for _, c in ipairs(mwin.checks) do if c:IsShown() and c:GetChecked() and c.who then names[#names + 1] = c.who end end
      setCouncil(current(), names, mwin.remember:GetChecked())
      mwin:Hide(); refresh()
    end)
    mwin.save:SetPoint("RIGHT", -12, 0)
  end
  local list = roster()
  local inCouncil = {}
  for _, c in ipairs(s.council or {}) do inCouncil[full(c):lower()] = true end
  for i, c in ipairs(mwin.checks) do
    local who = list[i]
    c.who = who
    c:SetShown(who and not same(who, s.mlName) and true or false)
    if who then
      if c.fs then c.fs:SetText(short(who)) else c.fs = U.font(c, "GameFontHighlightSmall", C.text, "LEFT"); c.fs:SetPoint("LEFT", c, "LEFT", 20, 0); c.fs:SetText(short(who)) end
      c.text = short(who)
      local cc = U.classColor(classOf(who) or U.classOf(who))
      if c.fs.SetTextColor then c.fs:SetTextColor(cc[1], cc[2], cc[3]) end
      c:SetChecked(inCouncil[who:lower()] or false)
    end
  end
  mwin.remember:SetChecked(type(saved().councilMembers) == "table")
  mwin:Show()
  return mwin
end

-- ── Reglas: quién puede llevar qué y a dónde va cada rareza ──────────────────────────────
local rwin, draft
local CELL, LABEL_W = 26, 76
local CELL_COL = { [2] = { 0.18, 0.42, 0.29 }, [1] = { 0.35, 0.27, 0.07 }, [0] = { 0.16, 0.17, 0.20 } }
local DEST_ORDER = { "council", "de", "bank", "looter" }
local DEST_LABEL = { council = "dCouncil", de = "dDE", bank = "dBank", looter = "dLooter" }
local function canEditRules()
  return (ns.iAmOfficer and ns.iAmOfficer()) or (ns.shared and ns.shared.isOfficer and ns.shared.isOfficer(ns.shared.myName())) or false
end
local function nextDest(d, withAuto)
  if withAuto and d == nil then return "council" end
  for i, x in ipairs(DEST_ORDER) do if x == d then return DEST_ORDER[i + 1] or (withAuto and nil or DEST_ORDER[1]) end end
  return DEST_ORDER[1]
end
local rulesRefresh
function ns.openLootRules()
  local U, C = ns.ui, ns.ui.C
  draft = decodeRules(encodeRules(rules()))
  if not rwin then
    local w = LABEL_W + NCOL * CELL + 40
    rwin = U.window("RebirthTrackLootRulesFrame", w, 600, T("rTitle"), { point = { "CENTER", 0, 40 } })
    rwin.who = U.font(rwin, "GameFontHighlightSmall", C.amber, "LEFT"); rwin.who:SetPoint("TOPLEFT", 14, -42)
    rwin.hint = U.font(rwin, "GameFontHighlightSmall", C.muted, "LEFT"); rwin.hint:SetPoint("LEFT", rwin.who, "RIGHT", 12, 0)
    rwin.cells, rwin.heads = {}, {}
    local function group(title, y, from, to)
      local t = U.font(rwin, "GameFontNormal", C.gold, "LEFT"); t:SetPoint("TOPLEFT", 14, y); t:SetText(title)
      for col = from, to do
        local h = U.font(rwin, "GameFontHighlightSmall", C.muted, "CENTER")
        h:SetPoint("TOPLEFT", 14 + LABEL_W + (col - from) * CELL - 6, y - 18); h:SetWidth(CELL + 12)
        rwin.heads[col] = h
      end
      for ci, cls in ipairs(CLASSES) do
        local ry = y - 34 - (ci - 1) * 18
        local lab = U.font(rwin, "GameFontHighlightSmall", U.classColor(cls), "LEFT"); lab:SetPoint("TOPLEFT", 14, ry)
        lab:SetText((LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[cls]) or cls)
        for col = from, to do
          local b = CreateFrame("Button", nil, rwin)
          b:SetSize(CELL - 4, 14); b:SetPoint("TOPLEFT", 14 + LABEL_W + (col - from) * CELL, ry + 1)
          b.bgT = U.fill(b, CELL_COL[0], 1); b.edgeT = U.edge(b, C.btnLine, 1)
          b.cls, b.col = cls, col
          b:SetScript("OnClick", function(self)
            if not canEditRules() then return end
            local row = draft.classes[self.cls] or defaultRow(self.cls)
            draft.classes[self.cls] = row
            row[self.col] = ((row[self.col] or 0) + 2) % 3 -- 2 → 1 → 0 → 2
            rulesRefresh()
          end)
          rwin.cells[#rwin.cells + 1] = b
        end
      end
    end
    group(T("rArmor"), -62, 1, 4)
    group(T("rWeapons"), -62 - 34 - #CLASSES * 18 - 10, 5, NCOL)
    local yr = -62 - 2 * (34 + #CLASSES * 18 + 10)
    rwin.legend = U.font(rwin, "GameFontHighlightSmall", C.muted, "LEFT"); rwin.legend:SetPoint("TOPLEFT", 14, yr + 6)
    local rt = U.font(rwin, "GameFontNormal", C.gold, "LEFT"); rt:SetPoint("TOPLEFT", 14, yr - 12); rt:SetText(T("rRarity"))
    local function qtxt(q) local c = U.QUALITY[q] or C.text; return string.format("|cff%02x%02x%02x%s|r", math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255), T("quality")[q] or q) end
    rwin.qtxt = qtxt
    local function cycler(label, y, x, get, set)
      local l = U.font(rwin, "GameFontHighlightSmall", C.text, "LEFT"); l:SetPoint("TOPLEFT", x, y); l:SetText(label)
      local b = U.button(rwin, "", nil, function() if canEditRules() then set(); rulesRefresh() end end, { h = 18, min = 90 })
      b:SetPoint("TOPLEFT", x + 120, y + 3)
      b.get = get
      return b
    end
    rwin.cCouncil = cycler(T("rCouncil"), yr - 34, 14, function() return qtxt(draft.council) end, function() draft.council = draft.council >= 5 and 2 or draft.council + 1 end)
    rwin.cDE = cycler(T("rDE"), yr - 56, 14, function() return qtxt(draft.de) end, function() draft.de = draft.de >= 4 and 0 or draft.de + 1 end)
    rwin.cRest = cycler(T("rRest"), yr - 78, 14, function() return T(DEST_LABEL[draft.rest]) end, function() draft.rest = nextDest(draft.rest) end)
    local ot = U.font(rwin, "GameFontHighlightSmall", C.text, "LEFT"); ot:SetPoint("TOPLEFT", 270, yr - 34); ot:SetText(T("rOverride"))
    rwin.ov = {}
    for q = 0, 5 do
      local b = U.button(rwin, "", nil, function() if canEditRules() then draft.ov[q] = nextDest(draft.ov[q], true); rulesRefresh() end end, { h = 18, w = 170 })
      b:SetPoint("TOPLEFT", 270 + (q % 2) * 176, yr - 50 - math.floor(q / 2) * 21)
      rwin.ov[q] = b
    end
    local el = U.font(rwin, "GameFontHighlightSmall", C.text, "LEFT"); el:SetPoint("TOPLEFT", 14, yr - 112); el:SetText(T("rEnch"))
    rwin.ench = U.input(rwin, 150, 20, "Nombre-Reino"); rwin.ench:SetPoint("TOPLEFT", 134, yr - 108)
    local al = U.font(rwin, "GameFontHighlightSmall", C.text, "LEFT"); al:SetPoint("TOPLEFT", 300, yr - 112); al:SetText(T("rAlways"))
    rwin.always = U.input(rwin, 150, 20, "19019,16866"); rwin.always:SetPoint("TOPLEFT", 446, yr - 108)
    rwin.never = U.font(rwin, "GameFontHighlightSmall", C.muted, "LEFT"); rwin.never:SetPoint("TOPLEFT", 14, yr - 136)
    rwin:SetHeight(-(yr - 136) + 20 + 40)
    rwin.footer = U.footer(rwin, 36)
    rwin.reset = U.button(rwin.footer, T("rReset"), nil, function() if canEditRules() then draft = defaultRules(); rulesRefresh() end end)
    rwin.reset:SetPoint("LEFT", 12, 0)
    rwin.save = U.button(rwin.footer, T("rSave"), "pri", function()
      if not canEditRules() then return end
      draft.enchanter = (rwin.ench:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
      draft.always = {}
      for id in (rwin.always:GetText() or ""):gmatch("%d+") do draft.always[tonumber(id)] = true end
      if ns.shared and ns.shared.put then ns.shared.put("lr", "rules", encodeRules(draft)) end
      rulesCache = nil
      say(T("rSaved"))
      rwin:Hide()
      refresh()
    end)
    rwin.save:SetPoint("RIGHT", -12, 0)
  end
  function rulesRefresh()
    local edit = canEditRules()
    rwin.who:SetText(T("rOnly")); rwin.hint:SetText(edit and T("rEdit") or "")
    for col = 1, NCOL do if rwin.heads[col] then rwin.heads[col]:SetText(T("cols")[col]) end end
    for _, b in ipairs(rwin.cells) do
      local row = draft.classes[b.cls] or defaultRow(b.cls)
      local c = CELL_COL[row[b.col] or 0]
      if b.bgT.SetVertexColor then b.bgT:SetVertexColor(c[1], c[2], c[3], 1) end
      b.value = row[b.col]
    end
    rwin.legend:SetText(T("rLegend"))
    for _, b in ipairs({ rwin.cCouncil, rwin.cDE, rwin.cRest }) do b:SetText(b.get()); b:SetEnabled(edit) end
    for q = 0, 5 do
      local d = draft.ov[q]
      rwin.ov[q]:SetText(rwin.qtxt(q) .. ": " .. (d and T(DEST_LABEL[d]) or T("rAuto")))
      rwin.ov[q]:SetEnabled(edit)
    end
    rwin.never:SetText(T("rNever"))
    rwin.reset:SetShown(edit); rwin.save:SetShown(edit)
  end
  rwin.ench:SetText(draft.enchanter or "")
  local ids = {}
  for id in pairs(draft.always) do ids[#ids + 1] = id end
  table.sort(ids)
  rwin.always:SetText(table.concat(ids, ","))
  rulesRefresh()
  rwin:Show()
  return rwin
end

function ns.openCouncil(rest)
  if rest and rest ~= "" then ns.councilCommand(rest) else refresh(true) end
end

-- ── Eventos ───────────────────────────────────────────────────────────────────────────────
local ef = CreateFrame("Frame")
local function isTradeDone(a, b)
  return ERR_TRADE_COMPLETE and (a == ERR_TRADE_COMPLETE or b == ERR_TRADE_COMPLETE) or false
end
local ON = {
  PLAYER_LOGIN = function()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    elseif RegisterAddonMessagePrefix then RegisterAddonMessagePrefix(PREFIX) end
    rebuild()
    if ns.shared and ns.shared.on then ns.shared.on("lr", function() rulesCache = nil; if refresh then pcall(refresh) end end) end
  end,
  CHAT_MSG_ADDON = function(...) onMessage(...) end,
  CHAT_MSG_WHISPER = function(msg, sender) pcall(onWhisper, msg, sender) end,
  LOOT_OPENED = function() local ok, err = pcall(onLootOpened); if not ok and ns.debug then print(err) end end,
  LOOT_CLOSED = function() if #pendingLoot > 0 then pendingLoot = {}; if refresh then pcall(refresh) end end end,
  ENCOUNTER_END = function(id, name, _, _, success) if success == 1 then lastBoss = { id = id, name = name, at = time() } end end,
  GET_ITEM_INFO_RECEIVED = function() if win and win:IsShown() then refresh() end end,
  TRADE_SHOW = function() pcall(onTradeShow) end,
  UI_INFO_MESSAGE = function(a, b) if isTradeDone(a, b) then pcall(onTradeDone) end end,
  TRADE_CLOSED = function() C_Timer.After(2, function() if trade and #placed == 0 then trade = nil end end) end,
}
for e in pairs(ON) do pcall(ef.RegisterEvent, ef, e) end
ef:SetScript("OnEvent", function(_, e, ...) local fn = ON[e]; if fn then fn(...) end end)

-- Para las pruebas.
ns._council = { state = state, rebuild = rebuild, current = current, candidates = candidates, onMessage = onMessage,
  onWhisper = onWhisper, openSession = openSession, addItems = addItems, ask = ask, unasked = unasked, respond = respond,
  award = award, deliver = deliver, closeSession = closeSession, equippedFor = equippedFor, setCouncil = setCouncil,
  refresh = function(o, n) return refresh(o, n) end, pending = function() return pendingLoot end, liftAll = liftAll,
  shiftClick = shiftClick, openToAll = openToAll, allowed = allowed, verdict = verdict, destination = destination,
  rules = rules, encodeRules = encodeRules, decodeRules = decodeRules, defaultRules = defaultRules, columnOf = columnOf,
  onTradeShow = onTradeShow, onTradeDone = onTradeDone, inRange = inRange, note = note, letters = letters,
  setBlocked = function(v) blocked = v end }
