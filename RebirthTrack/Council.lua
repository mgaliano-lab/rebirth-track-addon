-- Rebirth Track · Consejo de botín (con botín maestro)
-- Con botín maestro el looter levanta todo lo del cadáver y el addon reparte según la rareza (reglas de
-- la guild): lo que va al consejo, lo que se desencanta (se le comercia al encantador), lo que va al
-- banco o queda para el looter. Lo del consejo se pide: el looter pide intenciones (Alt+clic sobre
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
local KIND_ORDER = { bis = 1, upgrade = 2, offspec = 3, transmog = 4, pass = 5, noans = 6 }
local NOTE_MAX = 300
local MAX_LINES, MAX_ROWS, KEEP_OPEN = 6000, 20, 8 * 3600
local FOREVER = WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18) -- WoW Forever: no existe desencantar
local RESTRICTED = WOW_PROJECT_ID == (WOW_PROJECT_MAINLINE or 1) or WOW_PROJECT_ID == (WOW_PROJECT_CAMELOT or 18)

local TX = {
  es = {
    histBtn = "Historial", histClick = "Clic: ver su historial",
    title = "Consejo de botín", titleMine = "Tu intención", item = "Ítem %d de %d", noItem = "Sin ítems.", none = "No hay un consejo abierto.",
    bis = "BiS", upgrade = "Mejora menor", offspec = "Off-spec", transmog = "Transmog", pass = "Paso",
    note = "Por qué (opcional):", youHave = "Tenés: %s", nothing = "nada en esa ranura", inBags = "en las bolsas: %s", answered = "Mandaste: %s",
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
    demoOn = "modo demo: consejo de prueba vacío. Alt+clic en cualquier ítem para sumarlo; en grupo, «Recordar a los que faltan» les abre la ventana a los demás. No se guarda nada. /rt loot demo off para salir.",
    demoOff = "modo demo apagado.",
    mMl = "(botín maestro)", mMore = "%d–%d de %d · rueda del mouse para ver más",
    remindAsk = "¿Pedirle la intención por %s a los %d que faltan?\n\n%s", remindYes = "Pedir", remindNo = "Cancelar",
    needInstance = "El consejo de botín se arranca adentro de una instancia (mazmorra o banda).",
    modeOn = "modo consejo de botín: llevás el consejo. Alt+clic en un ítem (bolsas, cadáver o link) para sumarlo y pedir intenciones.",
    modeOff = "modo consejo de botín apagado.",
    altHint = "Alt+clic en un ítem (bolsas, cadáver o link) para sumarlo al consejo.",
    demoSent = "prueba: le abrí la ventana al grupo con %d ítems de mentira. Lo que respondan llega acá.",
    demoAlone = "prueba: no estás en un grupo, así que no hay a quién mandarle la ventana.",
    demoGot = "%s te abre una prueba del consejo de botín: respondé como en una raid (no se guarda nada).",
    demoTest = "Prueba",
    -- Resumen y cierre (looter)
    sTitle = "Resumen del consejo", sCopy = "Copiar resumen", sEnd = "Terminar el consejo", sPending = "Entregas pendientes",
    sNone = "Nada pendiente.", sMore = "… y %d más", sCopyHint = "Ctrl+C para copiar, Esc para cerrar.",
    sAfter = "Lo pendiente sigue acá (/rt loot pendientes) hasta que se entrega. La app sube todo a la web al cerrar sesión.",
    sNobody = "nadie", sHead = "Consejo de botín · %s · %s",
    -- Mi botín (jugador)
    myTitle = "Mi botín", myTonight = "Esta instancia", myHistory = "Historial", myNoSession = "No hay un consejo en curso.",
    myHead = "%s · %d ítems al consejo · %d sin responder", vFor = "Para vos", vLimited = "Solo Mejora menor", vNo = "No podés usarlo",
    stNotAsked = "todavía no se pidió", stAnswer = "falta tu respuesta", stDeciding = "el consejo está decidiendo",
    stYours = "¡Es tuyo! · esperá el intercambio", stGot = "¡Es tuyo! · recibido", stOther = "para %s (%s)", stNoAns = "sin respuesta",
    stPassed = "pasaste", stBank = "al banco", stDE = "a desencantar",
    answerBtn = "Responder", changeBtn = "Cambiar",
    myRecv = "Recibidos · 30 días", myAvg = "promedio de la banda: %s", myAtt = "Asistencia", myLost = "Pedidos sin suerte",
    myLostNote = "el consejo lo ve", mySame = "Estos números son los mismos que ve el consejo al decidir.",
    myAuto = "Abrir sola", myAutoTip = "Abre esta ventana cuando hay ítems nuevos o te piden la intención. Apagado, solo avisa en el chat; un recordatorio para vos se abre igual.",
    myAutoHow = "para responder: /rt loot o el botón «Mi botín».",
    myNoHist = "Todavía no hay historial (lo trae la app desde la web).", won = "recibido", lost = "no le tocó",
    itemLoading = "Ítem %d (cargando…)", itemNoData = "Ítem %d", myShown = "%d–%d de %d",
    previewNote = "Es un adelanto: la ventana para responder aparece cuando el looter pide intenciones.",
    -- ¡Es tuyo!
    yTitle = "¡Es tuyo!", yBy = "El consejo te lo dio como %s.", yTrade = "%s te lo pasa por intercambio.",
    yNear = "Está en rango: aceptá el intercambio cuando se abra (el addon no acepta por vos).", yFar = "Acercate a %s: todavía no está en rango.",
    yDone = "Recibido. ¡Que lo disfrutes!", yOk = "Listo", yMine = "Mi botín",
    lostTo = "%s fue para %s (%s). Habías pedido %s.",
    yoursSince = "tuyo desde el %s (consejo, %s)",
    rsnUnique = "es Único y ya lo tenés puesto", hiddenN = "ocultos: %d no pueden usarlo",
    answered2 = "Respondieron %d de %d", missing = "faltan: %s", andMore = "%s y %d más", noAnswer = "Sin respuesta",
    remind = "Recordar a los que faltan (%d)", stopAns = "Cerrar respuestas", stopped = "Respuestas cerradas",
    tipRemind = "Les vuelve a abrir la ventana a los que todavía no respondieron (y lo avisa en el chat de banda).",
    tipStop = "No se aceptan más respuestas para este ítem: quien no respondió queda «Sin respuesta».",
    remindYou = "%s te recuerda que falta tu respuesta por %s.", chatMissing = "[Rebirth Track] Falta responder por %s: %s",
    askSel = "Pedir seleccionados (%d)", tipSel = "Marcá ítems en la tira de arriba para pedir solo esos.",
    oTitle = "Ajustes de la sesión", oHide = "Ocultar a quien no puede usarlo", oChat = "Avisar en el chat de banda",
    oTrade = "Abrir el intercambio solo al dar",
    expireSoon = "el intercambio de %s con %s vence en %d min: entregalo antes.", expireYou = "%s: el intercambio vence en %d min. Acercate a %s.",
    expiresIn = "vence en %d min",
    blocked = "el juego no deja mandar mensajes de addon acá: anuncio los ítems en el chat de banda y se responde por susurro.",
    chatItems = "[Rebirth Track] Consejo: %s · susurrame «número respuesta nota» (bis, mejora, paso).",
    chatAward = "[Rebirth Track] %s para %s (%s)", chatDE = "[Rebirth Track] %s: al encantador (%s)", chatBank = "[Rebirth Track] %s: al banco de la guild",
    prev = "<", next = ">", whisperOk = "Anotado: %s para el ítem %d.",
    blockedFor = "No te sirve (%s): solo podés pasar, salvo que el looter lo libere a todos.",
    limitedFor = "%s: solo Mejora menor o Paso.", freed = "Liberado a todos", free = "Liberar a todos", remove = "Quitar", remindYes2 = "Quitar",
    tipRemove = "Lo saca del consejo: deja de pedirse y no queda en el registro del consejo.",
    removeAsk = "¿Quitar %s del consejo?\n\nDeja de pedirse, se descarta lo que respondieron y no queda en el registro del consejo.",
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
    tipClose = "Abre el resumen del consejo: copiarlo, ver lo pendiente de entregar y terminar el consejo para todos.", tipHist = "Lo que recibió cada uno en las últimas 8 semanas.",
    tipMembers = "Quiénes deciden con vos.", tipRules = "Quién puede llevar qué y a dónde va cada rareza.",
    -- Consejo (quiénes)
    mTitle = "Consejo de esta instancia", mRemember = "Recordar para las próximas instancias", mSave = "Guardar", mNone = "No estás en una banda.",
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
    title = "Loot council", titleMine = "Your intention", item = "Item %d of %d", noItem = "No items.", none = "No council is open.",
    bis = "BiS", upgrade = "Minor upgrade", offspec = "Off-spec", transmog = "Transmog", pass = "Pass",
    note = "Why (optional):", youHave = "You have: %s", nothing = "nothing in that slot", inBags = "in your bags: %s", answered = "You sent: %s",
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
    demoOn = "demo mode: an empty test council. Alt+click any item to add it; in a group, «Remind the missing» opens the window for the others. Nothing is saved. /rt loot demo off to leave.",
    demoOff = "demo mode off.",
    mMl = "(master looter)", mMore = "%d–%d of %d · scroll for more",
    remindAsk = "Ask for the intention on %s from the %d missing?\n\n%s", remindYes = "Ask", remindNo = "Cancel",
    needInstance = "The loot council starts inside an instance (dungeon or raid).",
    modeOn = "loot council mode: you run the council. Alt+click an item (bags, corpse or link) to add it and ask for intentions.",
    modeOff = "loot council mode off.",
    altHint = "Alt+click an item (bags, corpse or link) to add it to the council.",
    demoSent = "test: opened the window for your group with %d fake items. Their answers come back here.",
    demoAlone = "test: you're not in a group, so there's no one to send the window to.",
    demoGot = "%s opens a loot council test for you: answer like in a raid (nothing is saved).",
    demoTest = "Test",
    sTitle = "Council summary", sCopy = "Copy summary", sEnd = "End the council", sPending = "Pending deliveries",
    sNone = "Nothing pending.", sMore = "… and %d more", sCopyHint = "Ctrl+C to copy, Esc to close.",
    sAfter = "Pending items stay here (/rt loot pending) until delivered. The app uploads everything to the web on logout.",
    sNobody = "nobody", sHead = "Loot council · %s · %s",
    myTitle = "My loot", myTonight = "This instance", myHistory = "History", myNoSession = "No council going on.",
    myHead = "%s · %d council items · %d unanswered", vFor = "For you", vLimited = "Minor upgrade only", vNo = "You can't use it",
    stNotAsked = "not asked yet", stAnswer = "your answer is missing", stDeciding = "the council is deciding",
    stYours = "It's yours! · wait for the trade", stGot = "It's yours! · received", stOther = "to %s (%s)", stNoAns = "no answer",
    stPassed = "you passed", stBank = "to the bank", stDE = "to disenchant",
    answerBtn = "Answer", changeBtn = "Change",
    myRecv = "Received · 30 days", myAvg = "raid average: %s", myAtt = "Attendance", myLost = "Asked without luck",
    myLostNote = "the council sees it", mySame = "These are the same numbers the council sees when deciding.",
    myAuto = "Auto-open", myAutoTip = "Opens this window when there are new items or you are asked for your intention. When off, it only tells you in chat; a reminder for you still opens.",
    myAutoHow = "to answer: /rt loot or the \"My loot\" button.",
    myNoHist = "No history yet (the app brings it from the web).", won = "received", lost = "didn't get it",
    itemLoading = "Item %d (loading…)", itemNoData = "Item %d", myShown = "%d–%d of %d",
    previewNote = "Just a preview: the answer window shows up when the looter asks for intentions.",
    yTitle = "It's yours!", yBy = "The council gave it to you as %s.", yTrade = "%s will trade it to you.",
    yNear = "In range: accept the trade when it opens (the addon won't accept for you).", yFar = "Get close to %s: not in range yet.",
    yDone = "Received. Enjoy it!", yOk = "Done", yMine = "My loot",
    lostTo = "%s went to %s (%s). You had asked %s.",
    yoursSince = "yours since %s (council, %s)",
    rsnUnique = "it's Unique and you already wear it", hiddenN = "hidden: %d can't use it",
    answered2 = "%d of %d answered", missing = "missing: %s", andMore = "%s and %d more", noAnswer = "No answer",
    remind = "Remind the missing (%d)", stopAns = "Close answers", stopped = "Answers closed",
    tipRemind = "Reopens the window for whoever hasn't answered yet (and says so in raid chat).",
    tipStop = "No more answers for this item: whoever didn't answer stays «No answer».",
    remindYou = "%s reminds you to answer for %s.", chatMissing = "[Rebirth Track] Still missing answers for %s: %s",
    askSel = "Ask selected (%d)", tipSel = "Tick items in the strip above to ask only for those.",
    oTitle = "Session settings", oHide = "Hide who can't use it", oChat = "Announce in raid chat",
    oTrade = "Open the trade right when giving",
    expireSoon = "the trade of %s with %s ends in %d min: deliver it before.", expireYou = "%s: the trade ends in %d min. Get close to %s.",
    expiresIn = "ends in %d min",
    blocked = "the game blocks addon messages here: announcing the items in raid chat, answers by whisper.",
    chatItems = "[Rebirth Track] Council: %s · whisper me «number answer note» (bis, upgrade, pass).",
    chatAward = "[Rebirth Track] %s to %s (%s)", chatDE = "[Rebirth Track] %s: to the enchanter (%s)", chatBank = "[Rebirth Track] %s: guild bank",
    prev = "<", next = ">", whisperOk = "Noted: %s for item %d.",
    blockedFor = "Not for you (%s): you can only pass, unless the looter frees it to everyone.",
    limitedFor = "%s: only Minor upgrade or Pass.", freed = "Freed to everyone", free = "Free to all", remove = "Remove", remindYes2 = "Remove",
    tipRemove = "Takes it out of the council: no longer asked and not kept in the council record.",
    removeAsk = "Remove %s from the council?\n\nIt is no longer asked, the answers are dropped and it is not kept in the council record.",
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
    tipClose = "Opens the council summary: copy it, see what's left to deliver and end the council for everyone.", tipHist = "What everyone received in the last 8 weeks.",
    tipMembers = "Who decides with you.", tipRules = "Who can take what, and where each rarity goes.",
    mTitle = "This instance's council", mRemember = "Remember for the next instances", mSave = "Save", mNone = "You're not in a raid.",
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
-- WoW Forever: el personaje es «Nombre Apellido» (GetUnitName(…, true) y la lista del grupo lo dan
-- así), pero UnitName y a veces el remitente traen solo «Nombre», y el reino del remitente no
-- siempre es el propio. Ahí todo nombre se lleva a «Nombre Apellido» (buscando el apellido en el
-- grupo) y el reino se ignora: si no, el looter y la lista del grupo eran dos personas distintas.
local function forever()
  local g = GetUnitName and GetUnitName("player", true)
  return type(g) == "string" and g:find(" ", 1, true) and true or false
end
local function withSurname(n)
  if n:find(" ", 1, true) or not GetUnitName or not UnitName then return n end
  local want = n:lower()
  local function try(u)
    local un = UnitName(u)
    if un and un:lower() == want then
      local g = GetUnitName(u, true)
      if type(g) == "string" and g:find(" ", 1, true) then return (g:gsub("%-[^%s]*$", "")) end
    end
  end
  local hit = try("player")
  if hit then return hit end
  local raid = IsInRaid and IsInRaid()
  for i = 1, raid and 40 or 4 do
    hit = try((raid and "raid" or "party") .. i)
    if hit then return hit end
  end
  return n
end
-- «Nombre-Reino» siempre con reino (el juego lo omite para el propio). En Forever, «Nombre Apellido-Reino propio».
local function full(name)
  if not name or name == "" then return "" end
  if forever() then
    local base = withSurname((tostring(name):gsub("%-[^%s]*$", "")))
    return base .. "-" .. realm()
  end
  if name:find("-", 1, true) then return name end
  return name .. "-" .. realm()
end
local function same(a, b) return full(a):lower() == full(b):lower() end
-- Para mostrar: sin el reino y, en Forever, siempre «Nombre Apellido».
local function short(name)
  local n = full(tostring(name or "")):gsub("%-[^%s]*$", "")
  return n ~= "" and ns.ui and ns.ui.fullName(n) or n -- sin apellido en el grupo: lo busca en la guild y lo guardado
end
local function meFull() return full(UnitName("player")) end
local function itemString(link)
  local s = tostring(link or ""):match("(item:[%-%d:]+)")
  return s and s:gsub(":+$", "") or nil
end
local function itemId(s) return tonumber(tostring(s or ""):match("item:(%d+)")) end
local function itemInfo(s)
  -- En WoW Forever (y Retail 12.0) no existe la global GetItemInfo: solo C_Item.GetItemInfo.
  local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if not s or not get then return nil end
  local ok, name, link, q, ilvl, _, _, _, _, equipLoc, icon, _, classID, subclassID = pcall(get, s)
  if not ok or not name then return nil end
  local detailed = (C_Item and C_Item.GetDetailedItemLevelInfo and C_Item.GetDetailedItemLevelInfo(link))
    or (GetDetailedItemLevelInfo and GetDetailedItemLevelInfo(link))
  return { name = name, link = link, quality = q, ilvl = detailed or ilvl or 0, equipLoc = equipLoc or "", icon = icon,
    classID = classID, subclassID = subclassID }
end
-- El juego no tiene el ítem hasta que lo pide al servidor: mientras llega (GET_ITEM_INFO_RECEIVED), un texto legible.
ns._itemMissing = {}
local function linkOf(s)
  local i, id = itemInfo(s), itemId(s)
  if not i and id then i = itemInfo("item:" .. id) end
  if i then return i.link end
  return id and T(ns._itemMissing[id] and "itemNoData" or "itemLoading"):format(id) or s or "?"
end
local function equipLocOf(s)
  local i = itemInfo(s)
  if i and i.equipLoc ~= "" then return i.equipLoc end
  local inst = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  local id = itemId(s)
  if inst and id then local ok, _, _, _, loc = pcall(inst, id); if ok and loc then return loc end end
  return ""
end

local function classOf(name)
  if not UnitClass then return nil end
  if same(name, UnitName("player")) then return select(2, UnitClass("player")) end
  -- De la lista del grupo (en Forever «Nombre Apellido» no sirve como unidad).
  for i = 1, (GetNumGroupMembers and GetNumGroupMembers()) or 0 do
    local rn, _, _, _, _, cls = GetRaidRosterInfo(i)
    if rn and cls and same(rn, name) then return cls end
  end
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
local function tooltipText(link)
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
  return lines
end
local function tooltipClasses(link)
  if not link or not ITEM_CLASSES_ALLOWED then return nil end
  local pattern = "^" .. ITEM_CLASSES_ALLOWED:gsub("([%(%)%.%-%+%?%[%]%^%$])", "%%%1"):gsub("%%%%s", "(.+)") .. "$"
  for _, l in ipairs(tooltipText(link)) do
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

-- «Único» y ya lo tengo puesto (solo se sabe del propio personaje).
local function uniqueWorn(link)
  if not ITEM_UNIQUE or not IsEquippedItem then return false end
  local id = itemId(link)
  if not id or not IsEquippedItem(id) then return false end
  for _, l in ipairs(tooltipText(link)) do
    if type(l) == "string" and (l == ITEM_UNIQUE or l:sub(1, #ITEM_UNIQUE + 1) == ITEM_UNIQUE .. " ") then return true end
  end
  return false
end

-- Qué puede pedir esa clase: 2 todo, 1 solo Mejora menor o Paso, 0 solo Paso, nil = no se sabe (todo).
-- Devuelve también el motivo (para mostrarlo). `mine`: es el propio personaje (mira lo que tiene puesto).
local function verdict(item, cls, mine)
  local info = itemInfo(item)
  if not info or not cls then return nil end
  if mine and uniqueWorn(info.link) then return 0, "rsnUnique" end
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
  -- En Forever el sitio manda «Nombre-Apellido» y el juego da «Nombre Apellido-Reino»: los dos quedan «nombre-apellido».
  local first, last = (n or ""):match("^(%S+)%s+(.+)$")
  if first then n, r = first, last end
  r = ns.ui.fold(r or ""):gsub("[%s%-'%.]", "")
  return ((n or "") .. "-" .. r):lower()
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
  if kind == "lk1" then -- quitado del consejo: el número queda ocupado para no reusarlo
    it.removed, it.item, it.award, it.delivered = at, nil, nil, nil
    return
  end
  if it.removed then return end
  if kind == "ld1" then
    it.item, it.ilvl, it.equipLoc, it.looter = f[3], tonumber(f[4]) or 0, f[5], f[6]
    it.dest = CODE_DEST[f[7] or ""] or "council"
    it.addedAt = it.addedAt or at -- se puede intercambiar 2 h desde que se saqueó
  elseif kind == "lp1" then
    it.asked = it.asked or at
  elseif kind == "lr1" then
    local who = full(f[3])
    local old = it.responses[who]
    if not old or (old.at or 0) <= at then
      it.responses[who] = { kind = f[4], delta = tonumber(f[5]), eq = f[6], note = f[7], at = at }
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
  elseif kind == "lz1" then
    it.stopped = it.stopped or at
  end
end

-- Anota una línea (si no estaba) y la aplica.
local REPEATS = { lr1 = true, la1 = true }
local replaying = false -- rebuild(): no avisar lo que ya pasó
local onLive -- (más abajo) avisos de lo que acaba de pasar: «¡Es tuyo!», «fue para otro»
local function record(kind, owner, payload, at)
  local key = kind .. ";" .. owner .. ";" .. payload
  if REPEATS[kind] then key = key .. ";" .. (at or time()) end -- respuestas y elecciones se repiten
  if seen[key] then return false end
  seen[key] = true
  local t = math.floor(at or time())
  local f = split(payload)
  if not demo then
    local L = lines()
    L[#L + 1] = kind .. ";" .. owner .. ";" .. t .. ";" .. payload
    while #L > MAX_LINES do table.remove(L, 1) end
  end
  apply(kind, owner, t, f)
  if onLive and not replaying then pcall(onLive, kind, f) end
  return true
end

-- Al cargar (o tras un /reload) se rearma el estado con lo anotado.
local function rebuild()
  state.sessions, state.order, seen = {}, {}, {}
  replaying = true
  for _, line in ipairs(lines()) do
    local kind, owner, at, payload = line:match("^(l%a1);([^;]*);(%d+);(.*)$")
    if kind then
      local key = kind .. ";" .. owner .. ";" .. payload
      if REPEATS[kind] then key = key .. ";" .. at end
      seen[key] = true
      apply(kind, owner, tonumber(at), split(payload))
    end
  end
  replaying = false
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
local function rawSend(msg, chan, to)
  local ok, res
  if C_ChatInfo and C_ChatInfo.SendAddonMessage then ok, res = pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, chan, to)
  elseif SendAddonMessage then ok, res = pcall(SendAddonMessage, PREFIX, msg, chan, to)
  else return false end
  if not ok or res == false then return false end
  if type(res) == "number" and res ~= 0 then return false end
  return true
end
local pump
function pump()
  if #queue == 0 then pumping = false; return end
  if paused() then C_Timer.After(3, pump); return end
  local m = table.remove(queue, 1)
  local chan = m.chan or channel()
  if not chan then C_Timer.After(0, pump); return end -- salió del grupo: lo del grupo ya no va
  if rawSend(m.msg, chan, m.to) then
    failures = 0
  else
    failures = failures + 1
    m.tries = (m.tries or 0) + 1
    if m.tries < 3 then table.insert(queue, 1, m) end
    if failures >= 2 and not blocked then blocked = true; if ns.councilOnBlocked then ns.councilOnBlocked() end end
  end
  C_Timer.After(0.25, pump)
end
-- En el demo no sale nada, salvo la prueba con el grupo (force) y las respuestas de quien la recibe.
local function send(msg, force)
  if (demo and demo ~= "remote" and not force) or not channel() or #queue >= 600 then return end
  queue[#queue + 1] = { msg = msg }
  if not pumping then pumping = true; C_Timer.After(0, pump) end
end

-- ── Fuera del grupo ───────────────────────────────────────────────────────────────────────
-- Quien estaba en el grupo al saquearse o pedirse un ítem y después salió sigue recibiendo el pedido
-- y respondiendo. Va por la hermandad si es de la hermandad y, si no, por susurro; siempre en un
-- sobre «Y;destinatario;mensaje», porque en la hermandad lo recibe todo el mundo.
local P = { contacted = {}, guildAt = 0, told = {} }
-- El consejo va atado a una instancia: solo se arranca adentro de una mazmorra o una banda.
function P.inInstance()
  if not IsInInstance then return true end
  local inside, kind = IsInInstance()
  return inside and (kind == "party" or kind == "raid") and true or false
end
function P.inGuild(name)
  if not (IsInGuild and IsInGuild()) or not GetNumGuildMembers or not GetGuildRosterInfo then return false end
  if not P.guild or time() - P.guildAt > 60 then
    P.guild, P.guildAt = {}, time()
    for i = 1, GetNumGuildMembers() or 0 do
      local n = GetGuildRosterInfo(i)
      if n then P.guild[full(n):lower()] = true end
    end
  end
  return P.guild[full(name):lower()] or false
end
-- A quién se le susurra: en Forever el nombre del personaje (sin apellido); si no, Nombre-Reino.
function P.whisperName(name)
  if FOREVER then return (tostring(name):match("^[^%s%-]+")) end
  return full(name)
end
ns.whisperName = P.whisperName
function P.over(name) return 3 + #tok(full(name)) end -- lo que ocupa el sobre
function P.direct(name, msg)
  if demo or not name or name == "" or #queue >= 600 then return end
  local m = "Y;" .. tok(full(name)) .. ";" .. msg
  if #m > 255 then return end
  if P.inGuild(name) then queue[#queue + 1] = { msg = m, chan = "GUILD" }
  else queue[#queue + 1] = { msg = m, chan = "WHISPER", to = P.whisperName(name) } end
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

-- Ajustes de la sesión (los guarda el looter): ocultar a quien no puede usarlo, avisar en el chat de
-- banda y abrir el intercambio apenas se elige (si no, con «Entregar»).
local OPT_DEFAULT = { hide = true, chat = true, trade = true }
local function opt(k)
  local o = saved().councilOpts
  if type(o) == "table" and o[k] ~= nil then return o[k] and true or false end
  return OPT_DEFAULT[k]
end
local function setOpt(k, v)
  local d = saved()
  d.councilOpts = type(d.councilOpts) == "table" and d.councilOpts or {}
  d.councilOpts[k] = v and true or false
end
local function announce(msg) if opt("chat") then chat(msg) end end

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
  if not demo and not P.inInstance() then say(T("needInstance")); return nil end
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
  if not s then return nil, {} end
  local guid, nums = s.ml, {}
  local n = 0
  for k in pairs(s.items) do n = math.max(n, k) end
  for _, it in ipairs(items) do
    n = n + 1
    local info = itemInfo(it.item) or {}
    local row = { item = it.item, ilvl = info.ilvl or 0, equipLoc = equipLocOf(it.item), looter = it.looter or meFull(), dest = it.dest or "council" }
    local p = ld1(s, n, row)
    record("ld1", guid, p); send("I;" .. p)
    P.mark(s, n)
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
      P.mark(s, n); P.relay(s, n, "P;" .. p)
      links[#links + 1] = linkOf(it.item)
    end
  end
  -- En el demo de looter, pedir también le abre la ventana al grupo (como en una raid).
  if demo == "ml" and #links > 0 and ns._councilTestInvite then ns._councilTestInvite(s, nums[1], true) end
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
  if not KIND_ORDER[kind] or kind == "noans" then return false end
  if kind == "pass" or it.open then return true end
  local v = verdict(it.item, classOf(name), same(name, meFull()))
  if v == 0 then return false end
  if v == 1 then return kind ~= "bis" end
  return true
end

local function openToAll(s, n)
  local it = s and s.items[n]
  if not it or not isML(s) or it.open then return end
  local p = s.sid .. ";" .. n
  record("lo1", s.ml, p)
  send("O;" .. p); P.relay(s, n, "O;" .. p)
end

-- La banda con su clase (en el demo, la gente del demo).
local demoRoster
local function raidRoster()
  if demoRoster then return demoRoster end
  local out = {}
  for i = 1, (GetNumGroupMembers and GetNumGroupMembers()) or 0 do
    local name, _, _, _, _, cls = GetRaidRosterInfo(i)
    if name then out[#out + 1] = { name = full(name), cls = cls } end
  end
  if #out == 0 then out[1] = { name = meFull(), cls = select(2, UnitClass("player")) } end
  return out
end
-- Quién estaba en el grupo al saquearse o pedirse cada ítem (solo lo lleva el botín maestro; se guarda
-- para sobrevivir un /reload y se olvida a las 8 h).
function P.inGroup(name)
  if same(name, meFull()) then return true end
  for i = 1, (GetNumGroupMembers and GetNumGroupMembers()) or 0 do
    local n = GetRaidRosterInfo(i)
    if n and same(n, name) then return true end
  end
  return false
end
function P.entry(s, n)
  local d = saved()
  d.lcPresent = d.lcPresent or {}
  return d.lcPresent, s.sid .. ":" .. n
end
function P.mark(s, n)
  if demo or not s or not isML(s) or not n then return end
  local all, key = P.entry(s, n)
  local e = all[key] or { at = time(), who = {} }
  for i = 1, (GetNumGroupMembers and GetNumGroupMembers()) or 0 do
    local name, _, _, _, _, cls = GetRaidRosterInfo(i)
    if name then e.who[full(name)] = cls or e.who[full(name)] or "" end
  end
  all[key] = e
  for k, v in pairs(all) do if time() - (v.at or 0) > KEEP_OPEN then all[k] = nil end end
end
function P.was(s, n, name)
  local all, key = P.entry(s, n)
  for k in pairs(all[key] and all[key].who or {}) do if same(k, name) then return true end end
  return false
end
-- Los que estaban y ya no están en el grupo.
function P.absent(s, n)
  local out = {}
  if demo or not s or not isML(s) then return out end
  local all, key = P.entry(s, n)
  for name, cls in pairs(all[key] and all[key].who or {}) do
    if not P.inGroup(name) then out[#out + 1] = { name = name, cls = cls ~= "" and cls or nil } end
  end
  table.sort(out, function(a, b) return a.name < b.name end)
  return out
end
-- Quiénes pueden pedirlo (no bloqueados) y quiénes de ellos todavía no respondieron.
local function eligible(s, it)
  local can, missing = {}, {}
  local people = {}
  for _, p in ipairs(raidRoster()) do people[#people + 1] = p end
  for _, p in ipairs(P.absent(s, it.n)) do people[#people + 1] = p end
  for _, p in ipairs(people) do
    local v = it.open and 2 or verdict(it.item, p.cls, same(p.name, meFull()))
    if v ~= 0 then
      can[#can + 1] = p.name
      if not it.responses[full(p.name)] and not same(p.name, s.mlName) then missing[#missing + 1] = p.name end
    end
  end
  return can, missing
end
-- Le pone al día un ítem a alguien fuera del grupo (la primera vez, también el consejo).
function P.intro(s, n, name)
  local it = s.items[n]
  if not it or not it.item then return end
  local key = s.sid .. ";" .. full(name):lower()
  if not P.contacted[key] then P.contacted[key] = true; P.direct(name, "S;" .. lc1(s) .. ";" .. s.ml) end
  if P.contacted[key .. ";" .. n] then return end
  P.contacted[key .. ";" .. n] = true
  P.direct(name, "I;" .. ld1(s, n, it))
  if it.asked then P.direct(name, "P;" .. s.sid .. ";" .. n) end
  if it.open then P.direct(name, "O;" .. s.sid .. ";" .. n) end
  if it.stopped then P.direct(name, "Z;" .. s.sid .. ";" .. n) end
  if it.award then P.direct(name, "A;" .. table.concat({ s.sid, n, tok(it.award.to), it.award.kind or "", it.award.how or "", tok(it.award.by) }, ";")) end
  if it.delivered and it.award and (it.award.how == "trade" or it.award.how == "de") then P.direct(name, "G;" .. table.concat({ s.sid, n, tok(it.award.to) }, ";")) end
end
-- El botín maestro reenvía a los de afuera lo que acaba de mandar al grupo (n = nil: todo el consejo).
function P.relay(s, n, msg)
  if demo or not s or not isML(s) then return end
  local nums = {}
  if n then nums[1] = n else for k in pairs(s.items) do nums[#nums + 1] = k end end
  local done = {}
  for _, k in ipairs(nums) do
    for _, p in ipairs(P.absent(s, k)) do
      P.intro(s, k, p.name)
      local key = p.name:lower()
      if not done[key] then done[key] = true; P.direct(p.name, msg) end
    end
  end
end
-- Demo como looter y en grupo: «Recordar» le abre la prueba a la gente del grupo con los ítems del
-- demo (a ellos les llega como «demo jugador»); lo que respondan vuelve acá. Nada se guarda.
function ns._councilTestInvite(s, n, quiet)
  if not channel() then if not quiet then say(T("demoAlone")) end return end
  -- La gente real del grupo también cuenta en «faltan N».
  for i = 1, (GetNumGroupMembers and GetNumGroupMembers()) or 0 do
    local name, _, _, _, _, cls = GetRaidRosterInfo(i)
    local known = false
    for _, p in ipairs(demoRoster or {}) do if same(p.name, name or "") then known = true end end
    if name and demoRoster and not known then demoRoster[#demoRoster + 1] = { name = full(name), cls = cls } end
  end
  local msgs, k = { "T;demo;start;" .. tok(s.mlName) }, 0
  for m, it in pairs(s.items) do
    if it.item and it.asked and not it.award and not it.stopped and (it.dest or "council") == "council" then
      k = k + 1
      msgs[#msgs + 1] = table.concat({ "T;demo;item", m, it.item, it.ilvl or 0, it.equipLoc or "", it.open and 1 or 0 }, ";")
    end
  end
  msgs[#msgs + 1] = "T;demo;ask;" .. (n or 0)
  for _, m in ipairs(msgs) do send(m, true) end
  ns._councilTestSent = true
  if not quiet then say(T("demoSent"):format(k)) end
end
local function remind(s, n)
  local it = s and s.items[n]
  if not it or not isML(s) or not it.asked or it.award or it.stopped then return end
  if demo then if demo == "ml" then ns._councilTestInvite(s, n) end return end
  local _, missing = eligible(s, it)
  if #missing == 0 then return end
  send("W;" .. s.sid .. ";" .. n); P.relay(s, n, "W;" .. s.sid .. ";" .. n)
  local names = {}
  for i, m in ipairs(missing) do if i <= 8 then names[i] = short(m) end end
  announce(T("chatMissing"):format(linkOf(it.item), table.concat(names, ", ") .. (#missing > 8 and " …" or "")))
end
-- «Recordar a los que faltan»: antes, un cartel con a quiénes se les va a pedir.
function ns._councilConfirmRemind(s, n)
  local it = s and s.items[n]
  if not it then return end
  local _, missing = eligible(s, it)
  if #missing == 0 then return end
  local names = {}
  for i, m in ipairs(missing) do if i <= 15 then names[i] = short(m) end end
  local txt = T("remindAsk"):format(linkOf(it.item), #missing, table.concat(names, "\n") .. (#missing > 15 and "\n…" or ""))
  if not (StaticPopupDialogs and StaticPopup_Show) then remind(s, n); if refresh then refresh() end; return end
  StaticPopupDialogs.RT_COUNCIL_REMIND = StaticPopupDialogs.RT_COUNCIL_REMIND or {
    text = "%s", button1 = T("remindYes"), button2 = T("remindNo"), timeout = 0, whileDead = true, hideOnEscape = true,
    OnAccept = function(self, data) if data then remind(data.s, data.n); if refresh then refresh() end end end,
  }
  StaticPopup_Show("RT_COUNCIL_REMIND", txt, nil, { s = s, n = n })
end
local function stopAnswers(s, n)
  local it = s and s.items[n]
  if not it or not isML(s) or not it.asked or it.stopped then return end
  local p = s.sid .. ";" .. n
  record("lz1", s.ml, p)
  send("Z;" .. p); P.relay(s, n, "Z;" .. p)
end

-- Se puede intercambiar 2 h desde que se saqueó: 10 min antes se avisa al looter y al ganador.
local TRADE_WINDOW, WARN_BEFORE = 7200, 600
local warned = {}
local function minutesLeft(it) return it.addedAt and math.floor((it.addedAt + TRADE_WINDOW - time()) / 60) or nil end
local function checkExpiry()
  for _, sid in ipairs(state.order) do
    local s = state.sessions[sid]
    for n, it in pairs(s and isML(s) and s.items or {}) do
      local a = it.award
      local left = it.addedAt and (it.addedAt + TRADE_WINDOW - time())
      if a and not it.delivered and (a.how == "trade" or a.how == "de") and left and left > 0 and left <= WARN_BEFORE and not warned[sid .. ":" .. n] then
        warned[sid .. ":" .. n] = true
        say(T("expireSoon"):format(linkOf(it.item), short(a.to), math.ceil(left / 60)))
        if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING) end
        send("V;" .. sid .. ";" .. n); P.relay(s, n, "V;" .. sid .. ";" .. n)
      end
    end
  end
end

local CHUNK = 180
local function respond(s, n, kind, txt)
  local it = s and s.items[n]
  if not it or not it.item or it.award or it.stopped or s.closed or not allowed(it, meFull(), kind) then return end
  local eq, delta = (ns._councilEquipped or function() return "", nil end)(it.equipLoc, it.ilvl)
  local nt = kind == "bis" and note(txt) or ""
  local p = table.concat({ s.sid, n, meFull(), kind, delta or "", eq, nt }, ";")
  record("lr1", s.ml, p)
  local out = P.toML(s)
  local over = out == send and 0 or P.over(s.mlName)
  if #p + 2 + over <= 250 then out("R;" .. p); return end
  -- La nota no entra en un mensaje: la respuesta va con cuántos trozos vienen y la nota aparte.
  local parts, rest = {}, nt
  while #rest > 0 do
    local piece = rest:sub(1, CHUNK - over)
    -- no cortar una letra con tilde por la mitad
    while #piece > 0 and #piece < #rest and rest:byte(#piece + 1) and rest:byte(#piece + 1) >= 128 and rest:byte(#piece + 1) < 192 do piece = piece:sub(1, -2) end
    parts[#parts + 1] = piece
    rest = rest:sub(#piece + 1)
  end
  out("R;" .. table.concat({ s.sid, n, meFull(), kind, delta or "", eq, "", #parts }, ";"))
  for i, piece in ipairs(parts) do out("C;" .. table.concat({ s.sid, n, meFull(), i, #parts, piece }, ";")) end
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
-- Al botín maestro: por el grupo si está en el grupo; si no, directo.
function P.toML(s)
  if demo == "remote" or (channel() and (unitOf(s.mlName) or P.inGroup(s.mlName))) then return send end
  return function(msg) P.direct(s.mlName, msg) end
end
-- Fuera del grupo solo se lo puede intercambiar teniéndolo en el objetivo.
function P.unit(name)
  local u = unitOf(name)
  if u then return u end
  if UnitExists and UnitExists("target") and UnitIsPlayer and UnitIsPlayer("target") then
    local un = (GetUnitName and GetUnitName("target", true)) or UnitName("target")
    if un and same(un, name) then return "target" end
  end
  return nil
end
local function inRange(name)
  local u = P.unit(name)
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
  if InitiateTrade then pcall(InitiateTrade, P.unit(to)) end
  return true
end
local function markDelivered(s, n, to)
  local p = table.concat({ s.sid, n, tok(to) }, ";")
  record("lg1", s.ml, p); send("G;" .. p); P.relay(s, n, "G;" .. p)
  say(T("deliveredMsg"):format(linkOf(s.items[n].item), short(to)))
end
local function onTradeShow()
  placed, P.justDone = {}, nil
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
  P.justDone = {}
  for _, e in ipairs(placed) do
    local it = e.s.items[e.n]
    if it and it.award and not it.delivered then
      markDelivered(e.s, e.n, it.award.to)
      P.justDone[#P.justDone + 1] = itemId(it.item)
    end
  end
  placed, trade = {}, nil
  if refresh then refresh() end
end

-- Lo que el botín maestro dio sin pasar por «Adjudicar» (a mano por intercambio, o desde la ventana de
-- botín): queda para quien lo recibió. Avisa Collect.lua, que ve todos los intercambios y el botín.
function P.gave(id, to, how)
  local s = not demo and current()
  if not s or not isML(s) or same(to, meFull()) then return end
  local best, bestRank
  for n, it in pairs(s.items) do
    local a = it.award
    local kept = it.delivered and a and a.how == "self" and how == "trade" -- se lo quedó y después lo dio
    if it.item and (kept or not it.delivered) and itemId(it.item) == id and (how == "trade" or time() - (it.addedAt or 0) <= 900) then
      -- El que ya era para esa persona, después uno sin adjudicar, uno que era para otro y uno que se quedó.
      local r = kept and 4 or a and same(a.to, to) and 1 or not a and 2 or a.how == "trade" and 3 or nil
      if r and (not best or r < bestRank or (r == bestRank and n < best)) then best, bestRank = n, r end
    end
  end
  if not best then return end
  if bestRank > 1 then
    local resp = s.items[best].responses[full(to)]
    local p = table.concat({ s.sid, best, tok(full(to)), resp and resp.kind or "", how, meFull() }, ";")
    record("la1", s.ml, p)
    send("A;" .. p); P.relay(s, best, "A;" .. p)
  end
  if not s.items[best].delivered then markDelivered(s, best, full(to)) end -- con «ml» ya queda entregado
  if refresh then refresh() end
end
function ns.councilLooted(who, id) P.gave(id, who, "ml") end
function ns.councilTraded(who, ids)
  -- El aviso del juego le llega antes a Collect.lua: primero se marca lo que puso «Entregar».
  if #placed > 0 then onTradeDone() end
  local skip = P.justDone or {}
  P.justDone = nil
  for _, id in ipairs(ids) do
    local done
    for i, x in ipairs(skip) do if x == id then table.remove(skip, i); done = true; break end end
    if not done then P.gave(id, who, "trade") end
  end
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
  send("A;" .. p); P.relay(s, n, "A;" .. p)
  if not isML(s) then return end
  local link = linkOf(it.item)
  if how == "de" then announce(T("chatDE"):format(link, short(winner)))
  elseif how == "bank" then announce(T("chatBank"):format(link))
  elseif how == "trade" or how == "self" then
    announce(T("chatAward"):format(link, short(winner), T(kind ~= "" and kind or "pass")))
  end
  if (how == "trade" or how == "de") and winner ~= "" then
    if not inRange(winner) then say(T("notInRange"):format(short(winner)))
    elseif opt("trade") then deliver(s, n) end
  end
end

-- Quitar un ítem del consejo (lo sumaron por error, por ejemplo).
function P.remove(s, n)
  local it = s and s.items[n]
  if not it or not it.item or not isML(s) or s.closed then return end
  local p = s.sid .. ";" .. n
  record("lk1", s.ml, p)
  send("K;" .. p); P.relay(s, n, "K;" .. p)
end
function P.confirmRemove(s, n)
  local it = s and s.items[n]
  if not it or not it.item then return end
  if not (StaticPopupDialogs and StaticPopup_Show) then P.remove(s, n); if refresh then refresh() end; return end
  StaticPopupDialogs.RT_COUNCIL_REMOVE = StaticPopupDialogs.RT_COUNCIL_REMOVE or {
    text = "%s", button1 = T("remindYes2"), button2 = T("remindNo"), timeout = 0, whileDead = true, hideOnEscape = true,
    OnAccept = function(self, data) if data then P.remove(data.s, data.n); if refresh then refresh() end end end,
  }
  StaticPopup_Show("RT_COUNCIL_REMOVE", T("removeAsk"):format(linkOf(it.item)), nil, { s = s, n = n })
end

local function closeSession(s)
  if not s or not isML(s) then return end
  record("lx1", s.ml, s.sid)
  send("X;" .. s.sid); P.relay(s, nil, "X;" .. s.sid)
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
local requested, notes, autoOpened = {}, {}, {}
local function onMessage(prefix, msg, chan, sender)
  if prefix ~= PREFIX or type(msg) ~= "string" then return end
  sender = full(sender)
  if same(sender, meFull()) then return end
  local kind, rest = msg:match("^(%u);(.*)$")
  if not kind then return end
  local direct = false
  if kind == "Y" then -- dirigido a alguien (fuera del grupo)
    local to, inner = rest:match("^([^;]*);(.*)$")
    if not to or not same(to, meFull()) then return end
    kind, rest = inner:match("^(%u);(.*)$")
    if not kind or kind == "T" then return end
    direct = true
  elseif chan == "GUILD" or chan == "WHISPER" then return end
  local f = split(rest)
  if kind == "T" then if ns.councilTest then ns.councilTest(f, sender) end return end
  if kind == "S" then
    local guid = f[8]
    if demo == "remote" and ns.councilTest then ns.councilTest({ "demo", "end" }, sender, true) end
    if not guid or not guid:match("^Player%-[%w%-]+$") or not same(f[2], sender) then return end
    local isNew = not state.sessions[f[1]]
    record("lc1", guid, table.concat(f, ";", 1, 7))
    if isNew then say(T("opened"):format(short(sender))) end
    return
  end
  local s = state.sessions[f[1]]
  if not s then
    if kind ~= "Q" and not requested[f[1]] then
      requested[f[1]] = true
      if direct then P.direct(sender, "Q;" .. f[1]) else send("Q;" .. f[1]) end
    end
    return
  end
  local fromML = same(sender, s.mlName)
  -- Lo que llega directo al botín maestro: solo de quien estuvo al saquearse o pedirse ese ítem.
  if direct and isML(s) and kind ~= "Q" and not P.was(s, tonumber(f[2]) or 0, sender) then return end
  if kind == "I" and fromML then
    local isNew = record("ld1", s.ml, rest)
    if isNew then itemInfo(f[4]) end -- lo va pidiendo: así ya tiene nombre cuando haya que responder
    if isNew and not isML(s) and (f[7] or "c") == "c" and not autoOpened[s.sid] and ns.openMyLoot then
      autoOpened[s.sid] = true
      if P.myAuto() then C_Timer.After(1, function() ns.shell.loose("myloot", ns.openMyLoot) end) end
    end
  elseif kind == "P" and fromML then
    local n = tonumber(f[2]) or 0
    local it = s.items[n]
    local isNew = it and not it.asked
    record("lp1", s.ml, s.sid .. ";" .. n)
    if isNew and it.item then
      say(T("askedYou"):format(short(s.mlName), linkOf(it.item)))
      -- «Abrir sola» apagado: queda el aviso en el chat y, una vez por consejo, cómo responder.
      if P.decides(s) or P.myAuto() then ns._councilOpenFor(s, n)
      elseif not P.told[s.sid] then P.told[s.sid] = true; say(T("myAutoHow")) end
    end
  elseif kind == "R" and (same(f[3], sender) or fromML) then -- (el botín maestro reenvía las de afuera)
    local it = s.items[tonumber(f[2]) or 0]
    if not it or it.stopped or not allowed(it, f[3], f[4]) then return end
    if direct and isML(s) then send("R;" .. rest) end
    local chunks = tonumber(f[8])
    if chunks and chunks > 0 and chunks <= 6 then
      local key = f[1] .. ";" .. f[2] .. ";" .. full(f[3]):lower()
      notes[key] = { fields = { f[1], f[2], f[3], f[4], f[5], f[6] }, total = chunks, parts = {}, got = 0, at = time() }
    else
      record("lr1", s.ml, table.concat(f, ";", 1, 7))
    end
  elseif kind == "C" and (same(f[3], sender) or fromML) then
    if direct and isML(s) then send("C;" .. rest) end
    local key = f[1] .. ";" .. f[2] .. ";" .. full(f[3]):lower()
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
  elseif kind == "Z" and fromML then record("lz1", s.ml, s.sid .. ";" .. (tonumber(f[2]) or 0))
  elseif kind == "K" and fromML then record("lk1", s.ml, s.sid .. ";" .. (tonumber(f[2]) or 0))
  elseif kind == "W" and fromML then
    local n = tonumber(f[2]) or 0
    local it = s.items[n]
    if it and it.asked and not it.award and not it.stopped and not it.responses[meFull()] then
      say(T("remindYou"):format(short(s.mlName), linkOf(it.item)))
      -- El recordatorio abre directo la ventana para responder ese ítem (que no quede solo en el chat).
      if refresh then refresh(true, n) end
    end
  elseif kind == "V" and fromML then
    local it = s.items[tonumber(f[2]) or 0]
    if it and it.award and same(it.award.to, meFull()) and not it.delivered then
      say(T("expireYou"):format(linkOf(it.item), math.max(1, minutesLeft(it) or 10), short(s.mlName)))
      if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING) end
    end
  elseif kind == "A" and (fromML or (same(f[6], sender) and isCouncil(s, sender))) then
    record("la1", s.ml, rest)
    if isML(s) then P.relay(s, tonumber(f[2]) or 0, "A;" .. rest) end
  elseif kind == "G" and fromML then record("lg1", s.ml, rest)
  elseif kind == "M" and fromML then record("lm1", s.ml, rest)
  elseif kind == "X" and fromML then record("lx1", s.ml, s.sid)
  elseif kind == "Q" and isML(s) and direct then
    P.contacted[s.sid .. ";" .. sender:lower()] = nil
    for n in pairs(s.items) do
      P.contacted[s.sid .. ";" .. sender:lower() .. ";" .. n] = nil
      if P.was(s, n, sender) then P.intro(s, n, sender) end
    end
  elseif kind == "Q" and isML(s) then
    send("S;" .. lc1(s) .. ";" .. s.ml)
    if #(s.council or {}) > 0 then send("M;" .. membersPayload(s)) end
    for n, it in pairs(s.items) do
      if it.removed then send("K;" .. s.sid .. ";" .. n) end
      if it.item then send("I;" .. ld1(s, n, it)) end
      if it.asked then send("P;" .. s.sid .. ";" .. n) end
      if it.open then send("O;" .. s.sid .. ";" .. n) end
      if it.stopped then send("Z;" .. s.sid .. ";" .. n) end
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
  if not kind or not n or not s.items[n] or not s.items[n].item or s.items[n].award or s.items[n].stopped then return end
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
-- Lo mejor que tengo en las bolsas para esa ranura (por nivel de objeto).
local function bagBest(equipLoc)
  local want = SLOTS[equipLoc or ""]
  local numSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  local getLink = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
  if not want or not numSlots or not getLink then return nil end
  local hit = {}
  for _, sl in ipairs(want) do hit[sl] = true end
  local best, bestLvl
  for bag = 0, 4 do
    for slot = 1, numSlots(bag) or 0 do
      local link = getLink(bag, slot)
      local i = link and itemInfo(link)
      local slots = i and SLOTS[i.equipLoc]
      local match = false
      for _, sl in ipairs(slots or {}) do if hit[sl] then match = true end end
      if match and (i.ilvl or 0) > (bestLvl or -1) then best, bestLvl = i.link, i.ilvl or 0 end
    end
  end
  return best, bestLvl
end

-- ── Botín maestro: el cadáver ────────────────────────────────────────────────────────────
local function masterLoot()
  local method
  if C_PartyInfo and C_PartyInfo.GetLootMethod then method = C_PartyInfo.GetLootMethod()
  elseif GetLootMethod then method = GetLootMethod() end
  return method == "master" or (Enum and Enum.LootMethod and method == Enum.LootMethod.Masterlooter) or false
end
-- ¿Llevo yo el consejo? Con botín maestro, el botín maestro (sin el dato, el líder); sin botín
-- maestro, el líder del grupo o de la banda.
local function iAmLooter()
  if masterLoot() and GetLootMethod then
    local _, party, raid = GetLootMethod()
    if raid and UnitIsUnit then return UnitIsUnit("raid" .. raid, "player") and true or false end
    if party then return party == 0 end
  end
  if not (IsInGroup and IsInGroup()) then return false end
  return UnitIsGroupLeader and UnitIsGroupLeader("player") and true or false
end
-- Para el botón de la ventana principal: quien lleva el consejo (o el demo de looter).
-- Afuera de la instancia solo si ya hay un consejo propio abierto (para terminar de entregar).
function ns.councilCanRun()
  if demo == "ml" then return true end
  if not iAmLooter() then return false end
  if P.inInstance() then return true end
  local s = current()
  return s and isML(s) and true or false
end
-- Al pasar a botín maestro (siendo yo el botín maestro), un aviso en el chat: el addon queda a la
-- escucha de Alt+clic. Al dejarlo, otro.
function ns._councilModeCheck()
  local on = masterLoot() and iAmLooter() and P.inInstance() or false
  if on ~= (ns._councilModeOn or false) then
    ns._councilModeOn = on
    say(T(on and "modeOn" or "modeOff"))
  end
end

local pendingLoot, lootedFrom = {}, {}
local function onLootOpened()
  if not masterLoot() or not iAmLooter() or not P.inInstance() or not GetNumLootItems then return end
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

-- Alt+clic sobre cualquier ítem (bolsas, cadáver o un link) de quien lleva el consejo: lo suma y pide
-- intenciones. En el demo de looter va al consejo de prueba (después «Recordar» se lo manda al grupo).
local function shiftClick(link)
  if not IsAltKeyDown or not IsAltKeyDown() or (IsShiftKeyDown and IsShiftKeyDown()) or (IsControlKeyDown and IsControlKeyDown()) then return end
  if not ns.councilCanRun() then return end
  local is = itemString(link)
  if not is then return end
  local s = current()
  for n, it in pairs(s and isML(s) and s.items or {}) do
    if it.item == is and not it.award then ask(s, { n }); if refresh then refresh(true, n) end; return end
  end
  if ns.lootGlowDone then pcall(ns.lootGlowDone, itemId(is)) end -- ya está en el consejo: sin brillo
  local s2, nums = addItems({ { item = is, looter = meFull(), dest = "council" } })
  if not s2 then return end
  ask(s2, nums)
  say(T("add"):format(linkOf(is)))
  if refresh then refresh(true, nums[1]) end
end
if hooksecurefunc and HandleModifiedItemClick then
  pcall(hooksecurefunc, "HandleModifiedItemClick", function(link) pcall(shiftClick, link) end)
end

-- ── Modo demo: un consejo de prueba, vacío, para armarlo con ítems de verdad ─────────────────
-- /rt loot demo: sos el looter de un consejo de prueba. Lo llenás con Alt+clic sobre cualquier ítem
-- y, si estás en grupo, «Recordar a los que faltan» les abre la ventana a los demás (ver councilTest).
-- No se guarda nada ni se avisa en el chat; no abre intercambios.
local function startDemo()
  demo, demoRoster = "ml", nil
  rebuild() -- saca un demo anterior
  local now = time()
  apply("lc1", UnitGUID("player"), now, { "demo", meFull(), 0, 0, 0, T("demoTest"), "" })
  say(T("demoOn"))
  if refresh then refresh(true) end
end
local function stopDemo()
  if not demo then return end
  if demo == "ml" and ns._councilTestSent then send("T;demo;end", true) end
  ns._councilTestSent = nil
  demo, demoRoster = nil, nil
  rebuild()
  say(T("demoOff"))
end

-- La prueba que me abre el looter de mi grupo: un demo con sus ítems, solo en pantalla. Mis respuestas
-- le llegan a él; no se guarda ni se sube nada. Se apaga cuando él sale del demo o a los 15 minutos.
function ns.councilTest(f, sender, force)
  if f[1] ~= "demo" then return end
  local u = short(sender)
  if not force and not (unitOf(sender) or (UnitInRaid and UnitInRaid(u)) or (UnitInParty and UnitInParty(u))) then return end
  local sub = f[2]
  if sub == "end" then
    if demo == "remote" then stopDemo() end
    return
  end
  if demo and demo ~= "remote" then return end -- mi propio demo manda
  local now = time()
  if sub == "start" then
    -- Otra vez el mismo looter (pidió más ítems): se suman, sin borrar lo que ya respondí.
    local cur = demo == "remote" and state.sessions.demo
    if cur and same(cur.mlName, sender) then
      ns._councilTestAt = now
      C_Timer.After(900, function() if demo == "remote" and ns._councilTestAt == now then stopDemo() end end)
      return
    end
    demo, demoRoster = "remote", nil
    rebuild()
    apply("lc1", "demo-remote", now, { "demo", sender, 0, 0, 0, T("demoTest"), "" })
    ns._councilTestAt = now
    C_Timer.After(900, function() if demo == "remote" and ns._councilTestAt == now then stopDemo() end end)
  elseif demo ~= "remote" then return
  elseif sub == "item" then
    local n = tonumber(f[3]) or 0
    apply("ld1", "demo-remote", now, { "demo", n, f[4], f[5], f[6], sender, "c" })
    apply("lp1", "demo-remote", now, { "demo", n })
    if f[7] == "1" then apply("lo1", "demo-remote", now, { "demo", n }) end
  elseif sub == "ask" then
    say(T("demoGot"):format(short(sender)))
    ns._councilOpenFor(current(), tonumber(f[3]))
  end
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
  elseif sub == "pendientes" or sub == "pending" or sub == "resumen" or sub == "summary" then
    if ns.openCouncilSummary then ns.openCouncilSummary() end
    return
  elseif sub == "mio" or sub == "mío" or sub == "mine" or sub == "mi" then
    if ns.openMyLoot then ns.openMyLoot() end
    return
  elseif sub == "demo" then
    local arg = rest:lower():match("^%s*%S+%s+(%S+)") or ""
    if arg == "off" or arg == "salir" then stopDemo()
    else startDemo() end
  elseif sub == "reglas" or sub == "rules" then
    if ns.openLootRules then ns.openLootRules() end
    return
  end
  if refresh then refresh(true) end
end

-- ── Ventanas ──────────────────────────────────────────────────────────────────────────────
local win, sel = nil, 1
local picked = {} -- ítems marcados en la tira para «Pedir seleccionados»
local function itemTip(frame, getItem)
  frame:SetScript("OnEnter", function(self)
    local is = getItem(self)
    if not is or not GameTooltip.SetHyperlink then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink(is); GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local KIND_COLOR = { bis = "ff8000", upgrade = "1eff00", offspec = "0070dd", transmog = "a335ee", pass = "9d9d9d", noans = "6b7280" }
local function kindText(k) return k == "noans" and T("noAnswer") or T(k) end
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
  local hidden = 0
  for name, r in pairs(it.responses) do
    local info = w[playerKey(name)] or {}
    if r.kind == "pass" and opt("hide") and not it.open and verdict(it.item, classOf(name), same(name, meFull())) == 0 then
      hidden = hidden + 1
    else
      out[#out + 1] = { name = name, kind = r.kind, delta = r.delta, eq = r.eq, note = r.note, at = r.at,
        rank = info.rank, attended = info.attended or 0, received = info.received or 0, today = today[name:lower()] or 0 }
    end
  end
  if it.stopped then
    local _, missing = eligible(s, it)
    for _, name in ipairs(missing) do
      local info = w[playerKey(name)] or {}
      out[#out + 1] = { name = name, kind = "noans", eq = "", rank = info.rank, attended = info.attended or 0,
        received = info.received or 0, today = today[name:lower()] or 0 }
    end
  end
  table.sort(out, function(a, b)
    local ka, kb = KIND_ORDER[a.kind] or 9, KIND_ORDER[b.kind] or 9
    if ka ~= kb then return ka < kb end
    if priorityLess(a, b) then return true end
    if priorityLess(b, a) then return false end
    return a.name < b.name
  end)
  return out, hidden
end

-- Botón de intención: el color en el texto y el borde; el elegido, con fondo.
-- Botón de intención: el elegido, con fondo, borde y texto de su color; los otros, neutros (borde gris,
-- texto claro). Así se ve uno solo marcado, o ninguno si todavía no respondiste.
local RESP_ICON = { bis = "star", upgrade = "up", pass = "cross" }
local function respStyle(self)
  local c, on = self.col, self.active
  local C = ns.ui.C
  if self.bgT.SetVertexColor then
    if on then self.bgT:SetVertexColor(c[1] * 0.35, c[2] * 0.35, c[3] * 0.35, 1) else self.bgT:SetVertexColor(C.btn[1], C.btn[2], C.btn[3], 1) end
  end
  if on then self.edgeT:SetColor(c[1], c[2], c[3], 1) else self.edgeT:SetColor(C.btnLine[1], C.btnLine[2], C.btnLine[3], 1) end
  local t = on and c or C.text
  if self.fs.SetTextColor then self.fs:SetTextColor(t[1], t[2], t[3]) end
end

local WIN_W = 860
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
    ic.pick = U.check(ic, "", function(on, b) if b.n then picked[b.n] = on or nil; refresh() end end, 10)
    ic.pick:SetPoint("TOPLEFT", -3, 3); ic.pick:SetFrameLevel((ic:GetFrameLevel() or 1) + 3)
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
      if s then
        respond(s, win.curN, k, win.note:GetText())
        if win.drafts and win.noteKey then win.drafts[win.noteKey] = nil end
        refresh()
      end
    end, { h = RESP_H, min = 96, font = "GameFontNormal" })
    b.resp, b.col = k, rgb(KIND_COLOR[k])
    b.tip = T("tip_" .. k)
    b.SetKind = function(self) respStyle(self) end -- al sacar el mouse vuelve a su estado (no al de un botón común)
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
    -- Todo va anclado a la primera línea: si la respuesta trae nota, va en una segunda línea abajo.
    local MID = -ROW_H / 2
    local function cell(key, c)
      local fs = U.font(r, "GameFontHighlightSmall", c or C.text, pos[key].justify)
      fs:SetPoint("LEFT", r, "TOPLEFT", 8 + pos[key].x, MID); fs:SetWidth(pos[key].w - 8)
      if fs.SetWordWrap then fs:SetWordWrap(false) end
      return fs
    end
    r.dot = U.dot(r, 10, C.text); r.dot:SetPoint("LEFT", r, "TOPLEFT", 8, MID)
    r.name = U.font(r, "GameFontNormalSmall", C.text, "LEFT"); r.name:SetPoint("LEFT", r.dot, "RIGHT", 6, 0)
    r.info = U.font(r, "GameFontHighlightSmall", C.muted, "LEFT")
    r.info:SetPoint("LEFT", r.name, "RIGHT", 6, 0); r.info:SetPoint("RIGHT", r, "TOPLEFT", pos.resp.x, MID)
    if r.info.SetWordWrap then r.info:SetWordWrap(false) end
    r.respT = cell("resp"); r.ilvl = cell("ilvl"); r.recv = cell("recv")
    r.has = U.icon(r, 16); r.has:SetPoint("LEFT", r, "TOPLEFT", 8 + pos.has.x, MID)
    -- La nota de la intención (BiS), entera en una línea debajo.
    r.noteT = U.font(r, "GameFontHighlightSmall", C.muted, "LEFT")
    r.noteT:SetPoint("TOPLEFT", r, "TOPLEFT", 24, -ROW_H + 2); r.noteT:SetPoint("RIGHT", r, "TOPRIGHT", -100, 0)
    if r.noteT.SetWordWrap then r.noteT:SetWordWrap(false) end
    r.choose = U.button(r, T("choose"), "pri", function()
      local s = current()
      if s and r.c then award(s, win.curN, r.c.name, r.c.kind); refresh() end
    end, { h = 18 })
    r.choose:SetPoint("RIGHT", r, "TOPRIGHT", -8, MID)
    r.choose.tip = T("tipChoose")
    win.rows[i] = r
  end

  -- Barra de abajo: lo que decide el looter.
  win.footer = U.footer(win, 36)
  win.askBtn = U.button(win.footer, T("ask"), "pri", function() local s = current(); if s then ask(s, { win.curN }); refresh() end end)
  win.askAllBtn = U.button(win.footer, "", nil, function()
    local s = current()
    if not s then return end
    local list = {}
    for _, n in ipairs(unasked(s)) do if picked[n] then list[#list + 1] = n end end
    ask(s, #list > 0 and list or unasked(s)); picked = {}; refresh()
  end)
  win.remindBtn = U.button(win.footer, "", nil, function() local s = current(); if s and ns._councilConfirmRemind then ns._councilConfirmRemind(s, win.curN) end end)
  win.stopBtn = U.button(win.footer, T("stopAns"), nil, function() local s = current(); if s then stopAnswers(s, win.curN); refresh() end end)
  win.remindBtn.tip, win.stopBtn.tip = T("tipRemind"), T("tipStop")
  win.free = U.button(win.footer, T("free"), nil, function() local s = current(); if s then openToAll(s, win.curN); refresh() end end)
  win.keep = U.button(win.footer, T("keep"), nil, function() local s = current(); if s then award(s, win.curN, meFull(), "", "self"); refresh() end end)
  win.de = U.button(win.footer, T("de"), nil, function()
    local s = current()
    local ench = rules().enchanter
    if ench == "" then say(T("noEnchanter")); if ns.openLootRules then ns.openLootRules() end; return end
    if s then award(s, win.curN, full(ench), "", "de"); refresh() end
  end)
  win.bank = U.button(win.footer, T("bank"), nil, function() local s = current(); if s then award(s, win.curN, meFull(), "", "bank"); refresh() end end)
  win.removeBtn = U.button(win.footer, T("remove"), "dng", function() local s = current(); if s then P.confirmRemove(s, win.curN) end end)
  win.removeBtn.tip = T("tipRemove")
  win.closeAll = U.button(win.footer, T("close"), "dng", function() ns.openCouncilSummary() end)
  win.closeAll:SetPoint("RIGHT", -24, 0)
  win.histBtn = U.button(win.footer, T("histBtn"), nil, function() if ns.openLootHistory then ns.openLootHistory() end end)
  win.histBtn:SetPoint("RIGHT", win.closeAll, "LEFT", -6, 0)
  win.removeBtn:SetPoint("RIGHT", win.histBtn, "LEFT", -18, 0)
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
    else
      txt = txt .. " · " .. T("pendingDel") .. (isML(s) and not inRange(a.to) and (" (" .. T("outRange") .. ")") or "")
      local left = minutesLeft(it)
      if left and left >= 0 then txt = txt .. " · " .. T("expiresIn"):format(left) end
    end
  end
  return txt
end

-- Botón «Consejo de botín» de la ventana principal.
-- Quien decide (el que lleva el consejo y los integrantes) ve la herramienta del consejo; el resto,
-- la lista de lo que le piden («Mi botín», esta noche). Lo mismo cuando le piden o le recuerdan.
function P.decides(s) return ns.councilCanRun() or (s and (isML(s) or isCouncil(s, meFull()))) and true or false end
-- ¿«Mi botín» se abre sola? (se apaga desde la misma ventana)
function P.myAuto() return ns.db().settings.myLootAuto ~= false end
function ns.openCouncilTool()
  if P.decides(current()) or not ns.openMyLoot then refresh(true) else ns.openMyLoot("tonight") end
end
function ns._councilOpenFor(s, n) -- (se abre sola: en su ventana aparte, sin traer la ventana entera)
  if P.decides(s) or not ns.openMyLoot then if refresh then ns.shell.loose("council", function() refresh(true, n) end) end
  else ns.shell.loose("myloot", function() ns.openMyLoot("tonight") end) end
end
function ns.councilDecides() return P.decides(current()) end
function refresh(open, focusN)
  if not win and not open then return end
  createWindow()
  if open then win:Show() end
  if not win:IsShown() then return end
  local U, C = ns.ui, ns.ui.C
  local s = current()
  local ml = s and isML(s)
  local council = s and isCouncil(s, meFull())
  -- Quien no decide ve solo lo suyo: sin el título del consejo ni sus botones.
  local decider = ml or council or ns.councilCanRun()
  win.title:SetText(decider and T("title") or T("titleMine"))
  win.rulesBtn:SetShown(decider and true or false)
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
  win.count:SetText(has and T("item"):format(sel, total) or (ns.councilCanRun() and T("altHint") or (s and T("noItem") or T("none"))))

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
      local pickable = ml and not s.closed and not other.asked and not other.award and (other.dest or "council") == "council"
      ic.pick.n = pickable and items[p] or nil
      ic.pick:SetShown(pickable and true or false)
      if pickable then ic.pick:SetChecked(picked[items[p]] or false) end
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
  local loc = has and ((it.equipLoc or "") ~= "" and it.equipLoc or equipLocOf(it.item)) or ""
  if has then eq, delta = equippedFor(loc, it.ilvl) end
  local mineTxt = {}
  for part in eq:gmatch("[^,]+") do
    local id, lvl = part:match("^(%d+)@(%d+)$")
    if id then mineTxt[#mineTxt + 1] = linkOf("item:" .. id) .. " " .. lvl end
  end
  local bagLink, bagLvl = nil, nil
  if has then bagLink, bagLvl = bagBest(loc) end
  win.mine:SetText(has and (T("youHave"):format(#mineTxt > 0 and table.concat(mineTxt, ", ") or T("nothing"))
    .. (delta and delta ~= 0 and ((delta > 0 and "  |cff5fd49b+" or "  |cffff7a7e") .. delta .. "|r") or "")
    .. (bagLink and ("  ·  " .. T("inBags"):format(bagLink .. " " .. bagLvl)) or "")) or "")

  -- Responder (lo pedido y sin resolver).
  local mine = has and it.responses[meFull()]
  local canAnswer = has and it.asked and not it.award and not s.closed and true or false
  local v, why = nil, nil
  if has then v, why = verdict(it.item, classOf(meFull()), true) end
  if has and it.open then v = nil end
  for _, b in ipairs(win.kinds) do
    b:SetText(U.ICON[RESP_ICON[b.resp]] .. " " .. T(b.resp)); b:SetShown(canAnswer)
    b.active = mine and mine.kind == b.resp or false
    respStyle(b)
    local ok = b.resp == "pass" or v == nil or v == 2 or (v == 1 and b.resp == "upgrade")
    if b.SetEnabled then b:SetEnabled(ok) end
  end
  -- La nota es de cada ítem: al cambiar de ítem se guarda lo escrito y se muestra la de este (lo que
  -- estaba escribiendo, o la que ya mandó, o vacía).
  local noteKey = has and (s.sid .. ":" .. n) or ""
  if win.noteKey ~= noteKey then
    win.drafts = win.drafts or {}
    if win.noteKey then win.drafts[win.noteKey] = win.note:GetText() end
    win.noteKey = noteKey
    win.note:SetText(win.drafts[noteKey] or (mine and mine.note) or "")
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
  win.councilTitle:SetText(council and ns.ui.upper(T("council")) or ""); win.councilTitle:SetShown(council and true or false)
  win.councilLine:SetShown(council and true or false); win.thead:SetShown(council and has and true or false)
  local list, hidden = {}, 0
  if council and has then list, hidden = candidates(s, it) end
  if council and has and it.asked and not it.award then
    local can, miss = eligible(s, it)
    local parts = { ns.ui.upper(T("council")), T("answered2"):format(#can - #miss, #can) }
    if it.stopped then parts[#parts + 1] = T("stopped")
    elseif #miss > 0 then
      local names = {}
      for i, m in ipairs(miss) do if i <= 4 then names[i] = short(m) end end
      local txt = table.concat(names, ", ")
      if #miss > 4 then txt = T("andMore"):format(txt, #miss - 4) end
      parts[#parts + 1] = T("missing"):format(txt)
    end
    if hidden > 0 then parts[#parts + 1] = T("hiddenN"):format(hidden) end
    win.councilTitle:SetText(table.concat(parts, " · "))
  elseif council and has and it.asked and #list == 0 then win.councilTitle:SetText(ns.ui.upper(T("council")) .. " · " .. T("noAnswers")) end
  -- Filas de alto variable: las que traen nota ocupan dos líneas.
  local y, room, full_ = Y_ROWS, -((win:GetHeight() or WIN_H) + Y_ROWS - 41), false
  for i, r in ipairs(win.rows) do
    local c = not full_ and list[i] or nil
    local withNote = c and c.note and c.note ~= ""
    local h = withNote and (ROW_H + 14) or ROW_H
    if c and (y - h) - Y_ROWS < room - 0.5 and i > 1 then c = nil; full_ = true end
    r.c = c
    r:SetShown(c and true or false)
    if c then
      r:ClearAllPoints(); r:SetPoint("TOPLEFT", 1, y); r:SetPoint("TOPRIGHT", -1, y); r:SetHeight(h)
      y = y - h
      r.noteT:SetShown(withNote and true or false)
      r.noteT:SetText(withNote and ("«" .. cut(c.note, 140) .. (letters(c.note) > 140 and "…" or "") .. "»") or "")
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
      r.respT:SetText(hexText(KIND_COLOR[c.kind] or "ffffff", kindText(c.kind)))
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
      r.choose:SetShown(not it.delivered and not s.closed and c.kind ~= "pass" and c.kind ~= "noans")
    end
  end

  -- Barra de abajo (looter).
  local mlOpen = ml and has and not it.award and not s.closed and true or false
  local un = ml and unasked(s) or {}
  win.askBtn:SetShown(mlOpen and not it.asked and true or false)
  local npick = 0
  for _, k in ipairs(un) do if picked[k] then npick = npick + 1 end end
  win.askAllBtn:SetText(npick > 0 and T("askSel"):format(npick) or T("askAll"):format(#un))
  win.askAllBtn.tip = npick > 0 and T("tipAskAll") or (T("tipAskAll") .. " " .. T("tipSel"))
  win.askAllBtn:SetShown(ml and not s.closed and (#un > 1 or npick > 0) and true or false)
  local _, miss = nil, {}
  if mlOpen and it.asked and not it.stopped then _, miss = eligible(s, it) end
  win.remindBtn:SetText(T("remind"):format(#miss)); win.remindBtn:SetShown(#miss > 0)
  win.stopBtn:SetShown(mlOpen and it.asked and not it.stopped and true or false)
  win.free:SetShown(mlOpen and it.asked and not it.open and true or false)
  win.keep:SetShown(mlOpen)
  win.de:SetShown(mlOpen and not FOREVER)
  win.bank:SetShown(mlOpen)
  win.closeAll:SetShown(ml and not s.closed and true or false)
  win.removeBtn:SetShown(ml and has and not s.closed and true or false)
  local x = 12
  for _, b in ipairs({ win.askBtn, win.askAllBtn, win.remindBtn, win.stopBtn, win.free, win.keep, win.de, win.bank }) do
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
  local ROW, TOP, BOTTOM = 20, -44, 176 -- la lista va de TOP hasta BOTTOM (desde abajo: ajustes y pie)
  if not mwin then
    mwin = U.window("RebirthTrackCouncilMembersFrame", 380, 600, T("mTitle"), { point = { "CENTER", 120, 40 } })
    mwin.sel, mwin.off = {}, 0
    -- Todos en una columna, con la rueda del mouse; las filas se reusan al desplazar.
    mwin.checks = {}
    for i = 1, 60 do
      local c = U.check(mwin, "", function(on, self) if self.who then mwin.sel[full(self.who):lower()] = on end end)
      c:SetPoint("TOPLEFT", 14, TOP - (i - 1) * ROW)
      c.fs = U.font(c, "GameFontHighlightSmall", C.text, "LEFT"); c.fs:SetPoint("LEFT", c, "LEFT", 20, 0)
      if c.fs.SetWordWrap then c.fs:SetWordWrap(false) end
      mwin.checks[i] = c
    end
    mwin.more = U.font(mwin, "GameFontHighlightSmall", C.muted, "RIGHT")
    mwin.more:SetPoint("BOTTOMRIGHT", -14, BOTTOM - 14)
    if mwin.EnableMouseWheel then mwin:EnableMouseWheel(true) end
    mwin:SetScript("OnMouseWheel", function(_, d) mwin.off = mwin.off - d * 3; mwin.fill() end)
    mwin.remember = U.check(mwin, T("mRemember"), nil)
    mwin.remember:SetPoint("BOTTOMLEFT", 14, 48)
    -- Ajustes de la sesión (se guardan al tocarlos).
    mwin.optTitle = U.font(mwin, "GameFontNormalSmall", C.muted, "LEFT")
    mwin.optTitle:SetPoint("BOTTOMLEFT", 14, 136); mwin.optTitle:SetText(ns.ui.upper(T("oTitle")))
    mwin.opts = {}
    for i, k in ipairs({ "hide", "chat", "trade" }) do
      local key = k
      local c = U.check(mwin, T("o" .. k:sub(1, 1):upper() .. k:sub(2)), function(on) setOpt(key, on); if refresh then pcall(refresh) end end)
      c:SetPoint("BOTTOMLEFT", 14, 136 - i * 20)
      mwin.opts[key] = c
    end
    mwin.footer = U.footer(mwin, 36)
    mwin.save = U.button(mwin.footer, T("mSave"), "pri", function()
      local names = {}
      for _, who in ipairs(mwin.list or {}) do
        if not same(who, s.mlName) and mwin.sel[full(who):lower()] then names[#names + 1] = who end
      end
      setCouncil(current(), names, mwin.remember:GetChecked())
      mwin:Hide(); refresh()
    end)
    mwin.save:SetPoint("RIGHT", -12, 0)
    -- Las filas que entran según el alto de la ventana.
    function mwin.fill()
      local list, cur = mwin.list or {}, current()
      local h = mwin.GetHeight and mwin:GetHeight() or 600
      local w = mwin.GetWidth and mwin:GetWidth() or 380
      local fit = math.max(3, math.min(#mwin.checks, math.floor(((type(h) == "number" and h or 600) + TOP - BOTTOM - 14) / ROW)))
      mwin.off = math.max(0, math.min(mwin.off, #list - fit))
      for i, c in ipairs(mwin.checks) do
        local who = i <= fit and list[mwin.off + i] or nil
        c.who = who
        c:SetShown(who and true or false)
        if who then
          local isMl = cur and same(who, cur.mlName)
          c.fs:SetText(short(who) .. (isMl and ("  " .. hexText(U.HEX.muted, T("mMl"))) or ""))
          if c.fs.SetWidth and type(w) == "number" then c.fs:SetWidth(math.max(100, w - 60)) end
          c.text = short(who)
          local cc = U.classColor(classOf(who) or U.classOf(who))
          if c.fs.SetTextColor then c.fs:SetTextColor(cc[1], cc[2], cc[3]) end
          c:SetChecked(isMl or mwin.sel[full(who):lower()] or false)
          if c.SetEnabled then pcall(c.SetEnabled, c, not isMl) end
        end
      end
      local hidden = #list - fit
      mwin.more:SetText(hidden > 0 and T("mMore"):format(mwin.off + 1, math.min(#list, mwin.off + fit), #list) or "")
    end
    U.resizable(mwin, "councilMembers", 340, 360, function() pcall(mwin.fill) end)
  end
  -- El botín maestro va primero, marcado y fijo: siempre es del consejo.
  local list = { s.mlName }
  for _, who in ipairs(roster()) do if not same(who, s.mlName) then list[#list + 1] = who end end
  mwin.list, mwin.sel, mwin.off = list, {}, 0
  for _, c in ipairs(s.council or {}) do mwin.sel[full(c):lower()] = true end
  mwin.fill()
  mwin.remember:SetChecked(type(saved().councilMembers) == "table")
  for k, c in pairs(mwin.opts) do c:SetChecked(opt(k)) end
  mwin:Show()
  return mwin
end

-- ── Reglas: quién puede llevar qué y a dónde va cada rareza ──────────────────────────────
local rwin, draft
local CELL, LABEL_W = 40, 96 -- celdas anchas: los encabezados («Espada 2M») entran en dos líneas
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
    -- Ancho según lo que hay adentro: la grilla de armas (la más ancha) o la parte de rareza.
    local w = math.max(14 + LABEL_W + (NCOL - 4) * CELL + 14, 800)
    rwin = U.window("RebirthTrackLootRulesFrame", w, 600, T("rTitle"), { point = { "CENTER", 0, 40 } })
    rwin.who = U.font(rwin, "GameFontHighlightSmall", C.amber, "LEFT"); rwin.who:SetPoint("TOPLEFT", 14, -42)
    rwin.hint = U.font(rwin, "GameFontHighlightSmall", C.muted, "LEFT"); rwin.hint:SetPoint("LEFT", rwin.who, "RIGHT", 12, 0)
    rwin.cells, rwin.heads = {}, {}
    local function group(title, y, from, to)
      local t = U.font(rwin, "GameFontNormal", C.gold, "LEFT"); t:SetPoint("TOPLEFT", 14, y); t:SetText(title)
      for col = from, to do
        local h = U.font(rwin, "GameFontHighlightSmall", C.muted, "CENTER")
        -- Anclado abajo: si el nombre ocupa dos líneas crece hacia arriba y no pisa las casillas.
        h:SetPoint("BOTTOM", rwin, "TOPLEFT", 14 + LABEL_W + (col - from) * CELL + (CELL - 4) / 2, y - 42); h:SetWidth(CELL + 2)
        if h.SetWordWrap then h:SetWordWrap(true) end
        rwin.heads[col] = h
      end
      for ci, cls in ipairs(CLASSES) do
        local ry = y - 46 - (ci - 1) * 18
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
    group(T("rWeapons"), -62 - 46 - #CLASSES * 18 - 10, 5, NCOL)
    local yr = -62 - 2 * (46 + #CLASSES * 18 + 10)
    local yq = -62 -- la rareza va a la derecha de la armadura
    rwin.legend = U.font(rwin, "GameFontHighlightSmall", C.muted, "LEFT"); rwin.legend:SetPoint("TOPLEFT", 14, yr + 6)
    local rt = U.font(rwin, "GameFontNormal", C.gold, "LEFT"); rt:SetPoint("TOPLEFT", 310, yq); rt:SetText(T("rRarity"))
    local function qtxt(q) local c = U.QUALITY[q] or C.text; return string.format("|cff%02x%02x%02x%s|r", math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255), T("quality")[q] or q) end
    rwin.qtxt = qtxt
    local function cycler(label, y, x, get, set)
      local l = U.font(rwin, "GameFontHighlightSmall", C.text, "LEFT"); l:SetPoint("TOPLEFT", x, y); l:SetText(label)
      local b = U.button(rwin, "", nil, function() if canEditRules() then set(); rulesRefresh() end end, { h = 18, w = 130 })
      b:SetPoint("TOPLEFT", x + 140, y + 3)
      b.get = get
      return b
    end
    rwin.cCouncil = cycler(T("rCouncil"), yq - 46, 310, function() return qtxt(draft.council) end, function() draft.council = draft.council >= 5 and 2 or draft.council + 1 end)
    rwin.cDE = cycler(T("rDE"), yq - 68, 310, function() return qtxt(draft.de) end, function() draft.de = draft.de >= 4 and 0 or draft.de + 1 end)
    rwin.cRest = cycler(T("rRest"), yq - 90, 310, function() return T(DEST_LABEL[draft.rest]) end, function() draft.rest = nextDest(draft.rest) end)
    local ot = U.font(rwin, "GameFontHighlightSmall", C.text, "LEFT"); ot:SetPoint("TOPLEFT", 598, yq - 28); ot:SetText(T("rOverride"))
    rwin.ov = {}
    for q = 0, 5 do
      local b = U.button(rwin, "", nil, function() if canEditRules() then draft.ov[q] = nextDest(draft.ov[q], true); rulesRefresh() end end, { h = 18, w = 188 })
      b:SetPoint("TOPLEFT", 598, yq - 44 - q * 22)
      rwin.ov[q] = b
    end
    local el = U.font(rwin, "GameFontHighlightSmall", C.text, "LEFT"); el:SetPoint("TOPLEFT", 14, yr - 20); el:SetText(T("rEnch"))
    rwin.ench = U.input(rwin, 200, 20, ns.ui.nameHint()); rwin.ench:SetPoint("TOPLEFT", 184, yr - 16)
    local al = U.font(rwin, "GameFontHighlightSmall", C.text, "LEFT"); al:SetPoint("TOPLEFT", 14, yr - 44); al:SetText(T("rAlways"))
    rwin.always = U.input(rwin, w - 184 - 14, 20, "19019,16866"); rwin.always:SetPoint("TOPLEFT", 184, yr - 40)
    rwin.never = U.font(rwin, "GameFontHighlightSmall", C.muted, "LEFT"); rwin.never:SetPoint("TOPLEFT", 14, yr - 68)
    rwin:SetHeight(-(yr - 68) + 20 + 40)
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
    -- Diseño fijo: se agranda o achica entera desde la esquina; la primera vez entra en la pantalla.
    U.scalable(rwin, "lootRules")
    U.fitScreen(rwin, "lootRules")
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

local X = {} -- lo de este bloque que usan las pruebas
-- (en una función aparte: el archivo ya roza el tope de 200 variables locales)
;(function()
-- ── Resumen del consejo y entregas pendientes (looter) ────────────────────────────────────
-- Lo pendiente de entregar de todos mis consejos (también los cerrados), mientras se pueda intercambiar.
local function allPending()
  local out = {}
  for _, sid in ipairs(state.order) do
    local s = state.sessions[sid]
    if s and isML(s) then
      for n, it in pairs(s.items) do
        local a, left = it.award, minutesLeft(it)
        if a and not it.delivered and (a.how == "trade" or a.how == "de") and (left == nil or left >= 0) then out[#out + 1] = { s = s, n = n } end
      end
    end
  end
  table.sort(out, function(a, b) if a.s.sid ~= b.s.sid then return a.s.sid < b.s.sid end return a.n < b.n end)
  return out
end
local function plainName(item) local i = itemInfo(item); return i and i.name or ("item:" .. (itemId(item) or "?")) end
-- Una línea por ítem: «Ítem → Nombre (BiS) · pendiente».
local function itemLine(s, it, plain)
  local U_ARROW = plain and "->" or ns.ui.ICON.arrow
  local a = it.award
  local name = plain and plainName(it.item) or linkOf(it.item)
  if not a then return name .. " " .. U_ARROW .. " " .. (it.asked and T("stDeciding") or T("stNotAsked")) end
  local who
  if a.how == "bank" then who = T("stBank")
  elseif a.how == "de" then who = T("stDE") .. " (" .. short(a.to) .. ")"
  else who = short(a.to) .. ((a.kind or "") ~= "" and (" (" .. kindText(a.kind) .. ")") or "") end
  local st = ""
  if a.how == "trade" or a.how == "de" then st = " · " .. (it.delivered and T("delivered") or T("pendingDel")) end
  return name .. " " .. U_ARROW .. " " .. who .. st
end
local function summaryText(s)
  local out = { T("sHead"):format(s.boss ~= "" and s.boss or (s.instance or ""), date("%d/%m/%Y", s.at or time())) }
  local nums = {}
  for n, it in pairs(s.items) do if it.item then nums[#nums + 1] = n end end
  table.sort(nums)
  for _, n in ipairs(nums) do out[#out + 1] = "- " .. itemLine(s, s.items[n], true) end
  return table.concat(out, "\n")
end

local swin
local SUM_ROWS, PEND_ROWS = 12, 6
local function summaryRefresh()
  if not swin or not swin:IsShown() then return end
  local s = current()
  local nums = {}
  for n, it in pairs(s and s.items or {}) do if it.item then nums[#nums + 1] = n end end
  table.sort(nums)
  for i, fs in ipairs(swin.lines) do
    local n = nums[i]
    if i == SUM_ROWS and #nums > SUM_ROWS then fs:SetText(T("sMore"):format(#nums - SUM_ROWS + 1))
    else fs:SetText(n and itemLine(s, s.items[n]) or "") end
  end
  if #nums == 0 then swin.lines[1]:SetText(T("noItem")) end
  local pend = allPending()
  for i, r in ipairs(swin.pend) do
    local e = pend[i]
    r.e = e
    r:SetShown(e and true or false)
    if e then
      local it = e.s.items[e.n]
      local left = minutesLeft(it)
      r.fs:SetText(linkOf(it.item) .. " " .. ns.ui.ICON.arrow .. " " .. short(it.award.to) .. (left and (" · " .. T("expiresIn"):format(left)) or ""))
      r.btn:SetEnabled(inRange(it.award.to))
    end
  end
  swin.noPend:SetShown(#pend == 0)
  swin.endBtn:SetShown(s and isML(s) and true or false)
  swin.copyBtn:SetShown(s and true or false)
end
function ns.openCouncilSummary()
  local U, C = ns.ui, ns.ui.C
  if not swin then
    swin = U.window("RebirthTrackCouncilSummaryFrame", 520, 470, T("sTitle"), { point = { "CENTER", 60, 40 } })
    swin.lines = {}
    for i = 1, SUM_ROWS do
      local fs = U.font(swin, "GameFontHighlightSmall", C.text, "LEFT")
      fs:SetPoint("TOPLEFT", 14, swin.top - 10 - (i - 1) * 16); fs:SetPoint("RIGHT", swin, "RIGHT", -14, 0)
      if fs.SetWordWrap then fs:SetWordWrap(false) end
      swin.lines[i] = fs
    end
    local y = swin.top - 18 - SUM_ROWS * 16
    U.hline(swin, y, 0)
    swin.pendTitle = U.font(swin, "GameFontNormalSmall", C.muted, "LEFT")
    swin.pendTitle:SetPoint("TOPLEFT", 14, y - 8); swin.pendTitle:SetText(ns.ui.upper(T("sPending")))
    swin.noPend = U.font(swin, "GameFontHighlightSmall", C.muted, "LEFT")
    swin.noPend:SetPoint("TOPLEFT", 14, y - 28); swin.noPend:SetText(T("sNone"))
    swin.pend = {}
    for i = 1, PEND_ROWS do
      local r = CreateFrame("Frame", nil, swin)
      r:SetHeight(22); r:SetPoint("TOPLEFT", 1, y - 24 - (i - 1) * 24); r:SetPoint("RIGHT", swin, "RIGHT", -1, 0)
      r.fs = U.font(r, "GameFontHighlightSmall", C.text, "LEFT"); r.fs:SetPoint("LEFT", 13, 0); r.fs:SetPoint("RIGHT", r, "RIGHT", -100, 0)
      if r.fs.SetWordWrap then r.fs:SetWordWrap(false) end
      r.btn = U.button(r, T("deliver"), "pri", function() if r.e then deliver(r.e.s, r.e.n); summaryRefresh() end end, { h = 20 })
      r.btn:SetPoint("RIGHT", -12, 0); r.btn.tip = T("tipDeliver")
      swin.pend[i] = r
    end
    swin.after = U.font(swin, "GameFontHighlightSmall", C.muted, "LEFT")
    swin.after:SetPoint("BOTTOMLEFT", 14, 46); swin.after:SetPoint("RIGHT", swin, "RIGHT", -14, 0); swin.after:SetText(T("sAfter"))
    swin.footer = U.footer(swin, 36)
    swin.endBtn = U.button(swin.footer, T("sEnd"), "dng", function()
      local s = current()
      if s and isML(s) then closeSession(s) end
      summaryRefresh(); if refresh then refresh() end
    end)
    swin.endBtn:SetPoint("RIGHT", -12, 0)
    -- Copiar: el texto en un cuadro, ya seleccionado (Ctrl+C).
    swin.copy = CreateFrame("EditBox", nil, swin)
    swin.copy:SetPoint("TOPLEFT", 12, swin.top - 6); swin.copy:SetPoint("BOTTOMRIGHT", -12, 44)
    if swin.copy.SetMultiLine then swin.copy:SetMultiLine(true) end
    swin.copy:SetAutoFocus(false)
    swin.copy:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
    U.fill(swin.copy, C.input, 1)
    swin.copy:SetScript("OnEscapePressed", function(self) self:ClearFocus(); self:Hide() end)
    swin.copy:Hide()
    swin.copyBtn = U.button(swin.footer, T("sCopy"), nil, function()
      local s = current()
      if not s then return end
      swin.copy:SetText(summaryText(s)); swin.copy:Show(); swin.copy:SetFocus(); swin.copy:HighlightText()
      say(T("sCopyHint"))
    end)
    swin.copyBtn:SetPoint("RIGHT", swin.endBtn, "LEFT", -6, 0)
    swin.tick = 0
    swin:SetScript("OnUpdate", function(_, dt)
      swin.tick = swin.tick + (dt or 0)
      if swin.tick >= 1 then swin.tick = 0; pcall(summaryRefresh) end
    end)
  end
  swin.copy:Hide()
  swin:Show()
  summaryRefresh()
  return swin
end

-- ── Mi botín (jugador): lo de esta noche y mi historial ───────────────────────────────────
local function myVerdict(it)
  if it.open then return 2 end
  return (verdict(it.item, classOf(meFull()), true))
end
local VERDICT = { [2] = { "vFor", "5fd49b" }, [1] = { "vLimited", "f0b64f" }, [0] = { "vNo", "8a909d" } }
local function myStatus(s, it)
  local me, a, r = meFull(), it.award, it.responses[meFull()]
  if a then
    if same(a.to, me) and (a.how == "trade" or a.how == "self" or a.how == "ml") then return it.delivered and T("stGot") or T("stYours"), "5fd49b" end
    if a.how == "bank" then return T("stBank"), "8a909d" end
    if a.how == "de" then return T("stDE"), "8a909d" end
    return T("stOther"):format(short(a.to), kindText(a.kind ~= "" and a.kind or "pass")), "8a909d"
  end
  if r then
    if r.kind == "pass" then return T("stPassed"), "8a909d" end
    return T("stDeciding") .. " · " .. kindText(r.kind), KIND_COLOR[r.kind] or "e6e8ec"
  end
  if it.stopped then return T("stNoAns"), "8a909d" end
  if it.asked then return T("stAnswer"), "f0b64f" end
  return T("stNotAsked"), "8a909d"
end
-- Lo que me toca ver: los ítems del consejo de la noche (también los que todavía no se pidieron).
local function myItems(s)
  local out = {}
  for n, it in pairs(s and s.items or {}) do
    if it.item and (it.dest or "council") == "council" then out[#out + 1] = n end
  end
  table.sort(out)
  return out
end
local function unansweredCount(s)
  local c = 0
  for _, n in ipairs(myItems(s)) do
    local it = s.items[n]
    if it.asked and not it.award and not it.stopped and not s.closed and not it.responses[meFull()] then c = c + 1 end
  end
  return c
end
-- El mosaico «Reparto» de la ventana principal: lo que me pidieron y todavía no respondí.
function ns.councilBadge()
  local s = current()
  if not s or isML(s) then return 0 end
  return unansweredCount(s)
end

-- Mi historial (lo que trae la app de la web + lo de esta noche).
local DAY = 86400
local function myHistory()
  local me = short(meFull()):lower()
  local got, lost = {}, {}
  local since = time() - 30 * DAY
  for _, x in ipairs(ns._loot and ns._loot.history() or {}) do
    if short(x.name):lower() == me and x.at >= since then
      if x.won then got[#got + 1] = x elseif x.resp ~= "" then lost[#lost + 1] = x end
    end
  end
  -- Esta noche: lo que pedí y fue para otro.
  local s = current()
  for _, n in ipairs(myItems(s)) do
    local it = s.items[n]
    local r = it.responses[meFull()]
    if r and r.kind ~= "pass" and it.award and not same(it.award.to, meFull()) and (it.award.how == "trade" or it.award.how == "self") then
      lost[#lost + 1] = { item = itemId(it.item), resp = kindText(r.kind), at = it.award.at or time(), tonight = true }
    end
  end
  table.sort(lost, function(a, b) return a.at > b.at end)
  return got, lost
end

local pwin, ptab = nil, "tonight"
local function myRefresh()
  if not pwin or not pwin:IsShown() then return end
  local U = ns.ui
  pwin.tabs:Update(ptab, { tonight = ns.councilBadge(), hot = "tonight" }, nil, { tonight = T("myTonight"), history = T("myHistory") })
  local s = current()
  for _, r in ipairs(pwin.rows) do r:Hide() end
  for _, fs in ipairs(pwin.hl) do fs:SetText("") end
  pwin.note:SetText(""); pwin.more:SetText("")
  local auto = P.myAuto()
  pwin.autoBtn:SetLabel((auto and ns.ui.ICON.check or "") .. T("myAuto")); pwin.autoBtn:SetKind(auto and "on" or "off")
  if ptab == "tonight" then
    local nums = myItems(s)
    -- Entran las filas que dé el alto de la ventana; el resto, con la rueda del mouse.
    local fit = math.max(1, math.floor(((pwin:GetHeight() or 470) + pwin.top - 60 - 34) / 34))
    pwin.off = math.max(0, math.min(pwin.off or 0, #nums - fit))
    for i = #pwin.rows + 1, math.min(fit, #nums) do pwin.addRow(i) end
    pwin.more:SetText(#nums > fit and T("myShown"):format(pwin.off + 1, math.min(pwin.off + fit, #nums), #nums) or "")
    pwin.head:SetText(s and T("myHead"):format(s.boss ~= "" and s.boss or (s.instance or ""), #nums, unansweredCount(s)) or T("myNoSession"))
    local anyPreview = false
    for i, r in ipairs(pwin.rows) do
      local n = i <= fit and nums[i + pwin.off] or nil
      local it = n and s.items[n]
      if it then
        r.n = n
        local info = itemInfo(it.item)
        r.icon:SetItem(itemId(it.item), nil, info and info.icon)
        r.item = it.item
        r.name:SetText(linkOf(it.item))
        local v = VERDICT[myVerdict(it)] or VERDICT[2]
        local stTxt, stCol = myStatus(s, it)
        r.info:SetText(hexText(v[2], T(v[1])) .. "  ·  " .. hexText(stCol, stTxt))
        local can = it.asked and not it.award and not it.stopped and not s.closed
        r.btn:SetText(it.responses[meFull()] and T("changeBtn") or T("answerBtn"))
        r.btn:SetShown(can and true or false)
        r:Show()
      end
    end
    for _, n in ipairs(nums) do local it = s.items[n]; if not it.asked and not it.award then anyPreview = true end end
    if anyPreview then pwin.note:SetText(T("previewNote")) end
  else
    pwin.head:SetText(T("myHistory"))
    local got, lost = myHistory()
    local w = web()
    local mine = w[playerKey(meFull())] or { attended = 0, received = 0 }
    local tr, ta, np = 0, 0, 0
    for _, p in pairs(w) do if (p.attended or 0) > 0 then tr, ta, np = tr + (p.received or 0), ta + p.attended, np + 1 end end
    local avg = np > 0 and string.format("%.1f", tr / np) or "—"
    local L, i = pwin.hl, 0
    local function line(t) i = i + 1; if L[i] then L[i]:SetText(t or "") end end
    line(hexText(U.HEX.gold, ns.ui.upper(T("myRecv"))) .. "  " .. #got .. "  ·  " .. hexText(U.HEX.muted, T("myAvg"):format(avg)))
    for k = 1, math.min(#got, 5) do
      local x = got[k]
      line("  " .. date("%d/%m", x.at) .. "  " .. linkOf("item:" .. x.item) .. (x.resp ~= "" and (" " .. hexText(U.HEX.muted, x.resp)) or ""))
    end
    line(hexText(U.HEX.gold, ns.ui.upper(T("myAtt"))) .. "  " .. (mine.attended or 0) .. "  ·  " .. hexText(U.HEX.muted, T("hist"):format(mine.received or 0, mine.attended or 0)))
    line(hexText(U.HEX.gold, ns.ui.upper(T("myLost"))) .. "  " .. #lost .. "  ·  " .. hexText(U.HEX.muted, T("myLostNote")))
    for k = 1, math.min(#lost, 5) do
      local x = lost[k]
      line("  " .. date("%d/%m", x.at) .. "  " .. linkOf("item:" .. x.item) .. " " .. hexText(U.HEX.muted, x.resp or ""))
    end
    if #got == 0 and #lost == 0 and np == 0 then line(hexText(U.HEX.muted, T("myNoHist"))) end
    pwin.note:SetText(T("mySame"))
  end
end
function ns.openMyLoot(tab)
  local U, C = ns.ui, ns.ui.C
  if not pwin then
    pwin = U.window("RebirthTrackMyLootFrame", 520, 470, T("myTitle"), { point = { "CENTER", 260, 40 } })
    pwin.tabs = U.tabs(pwin, pwin.top, { { "tonight", T("myTonight") }, { "history", T("myHistory") } }, function(k) ptab = k; myRefresh() end)
    pwin.head = U.font(pwin, "GameFontNormalSmall", C.muted, "LEFT")
    pwin.head:SetPoint("TOPLEFT", 14, pwin.top - 42); pwin.head:SetPoint("RIGHT", pwin, "RIGHT", -110, 0)
    pwin.more = U.font(pwin, "GameFontHighlightSmall", C.muted, "RIGHT"); pwin.more:SetPoint("TOPRIGHT", -14, pwin.top - 42)
    if pwin.EnableMouseWheel then pwin:EnableMouseWheel(true) end
    pwin:SetScript("OnMouseWheel", function(_, d) if ptab == "tonight" then pwin.off = (pwin.off or 0) - d * 3; myRefresh() end end)
    pwin:SetScript("OnSizeChanged", function() myRefresh() end)
    pwin.rows = {}
    function pwin.addRow(i)
      local r = U.row(pwin, 34, i)
      local y = pwin.top - 60 - (i - 1) * 34
      r:SetPoint("TOPLEFT", 1, y); r:SetPoint("TOPRIGHT", -1, y)
      r.icon = U.icon(r, 26); r.icon:SetPoint("LEFT", 10, 0)
      itemTip(r.icon, function(self) return r.item end)
      r.name = U.font(r, "GameFontHighlightSmall", C.text, "LEFT"); r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, 0); r.name:SetPoint("RIGHT", r, "RIGHT", -100, 0)
      r.info = U.font(r, "GameFontHighlightSmall", C.muted, "LEFT"); r.info:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 0); r.info:SetPoint("RIGHT", r, "RIGHT", -100, 0)
      for _, fs in ipairs({ r.name, r.info }) do if fs.SetWordWrap then fs:SetWordWrap(false) end end
      r.btn = U.button(r, T("answerBtn"), "pri", function() if r.n then refresh(true, r.n) end end, { h = 20 })
      r.btn:SetPoint("RIGHT", -10, 0)
      r:Hide()
      pwin.rows[i] = r
    end
    pwin.hl = {}
    for i = 1, 16 do
      local fs = U.font(pwin, "GameFontHighlightSmall", C.text, "LEFT")
      fs:SetPoint("TOPLEFT", 14, pwin.top - 62 - (i - 1) * 18); fs:SetPoint("RIGHT", pwin, "RIGHT", -14, 0)
      if fs.SetWordWrap then fs:SetWordWrap(false) end
      pwin.hl[i] = fs
    end
    pwin.note = U.font(pwin, "GameFontHighlightSmall", C.muted, "LEFT")
    pwin.autoBtn = U.button(pwin, "", "off", function()
      ns.db().settings.myLootAuto = not P.myAuto()
      myRefresh()
    end, { h = 20 })
    pwin.autoBtn:SetPoint("BOTTOMRIGHT", -14, 8)
    pwin.autoBtn.tip = T("myAutoTip")
    pwin.note:SetPoint("BOTTOMLEFT", 14, 12); pwin.note:SetPoint("RIGHT", pwin.autoBtn, "LEFT", -10, 0)
  end
  if tab then ptab = tab end
  pwin:Show()
  myRefresh()
  return pwin
end

-- ── «¡Es tuyo!» y «fue para otro» ─────────────────────────────────────────────────────────
local ywin
local function yoursRefresh()
  if not ywin or not ywin:IsShown() or not ywin.e then return end
  local s, n = ywin.e.s, ywin.e.n
  local it = s.items[n]
  if not it then return end
  local C = ns.ui.C
  local c
  if it.delivered then ywin.range:SetText(T("yDone")); c = C.green
  elseif inRange(s.mlName) then ywin.range:SetText(T("yNear")); c = C.green
  else ywin.range:SetText(T("yFar"):format(short(s.mlName))); c = C.amber end
  if ywin.range.SetTextColor then ywin.range:SetTextColor(c[1], c[2], c[3]) end
end
local function showYours(s, n)
  local it = s.items[n]
  if not it or not it.item then return end
  local U, C = ns.ui, ns.ui.C
  if not ywin then
    ywin = U.window("RebirthTrackYoursFrame", 380, 176, T("yTitle"), { point = { "TOP", 0, -140 } })
    ywin.icon = U.icon(ywin, 40); ywin.icon:SetPoint("TOPLEFT", 14, ywin.top - 12)
    itemTip(ywin.icon, function() return ywin.e and ywin.e.s.items[ywin.e.n].item end)
    ywin.name = U.font(ywin, "GameFontNormalLarge", C.text, "LEFT"); ywin.name:SetPoint("TOPLEFT", ywin.icon, "TOPRIGHT", 10, -2); ywin.name:SetPoint("RIGHT", ywin, "RIGHT", -14, 0)
    ywin.by = U.font(ywin, "GameFontHighlightSmall", C.text, "LEFT"); ywin.by:SetPoint("TOPLEFT", ywin.name, "BOTTOMLEFT", 0, -4); ywin.by:SetPoint("RIGHT", ywin, "RIGHT", -14, 0)
    ywin.trade = U.font(ywin, "GameFontHighlightSmall", C.muted, "LEFT"); ywin.trade:SetPoint("TOPLEFT", 14, ywin.top - 62); ywin.trade:SetPoint("RIGHT", ywin, "RIGHT", -14, 0)
    ywin.range = U.font(ywin, "GameFontHighlightSmall", C.green, "LEFT"); ywin.range:SetPoint("TOPLEFT", 14, ywin.top - 80); ywin.range:SetPoint("RIGHT", ywin, "RIGHT", -14, 0)
    ywin.footer = U.footer(ywin, 36)
    ywin.ok = U.button(ywin.footer, T("yOk"), "pri", function() ywin:Hide() end)
    ywin.ok:SetPoint("RIGHT", -12, 0)
    ywin.mine = U.button(ywin.footer, T("yMine"), nil, function() ywin:Hide(); ns.openMyLoot("tonight") end)
    ywin.mine:SetPoint("RIGHT", ywin.ok, "LEFT", -6, 0)
    ywin.tick = 0
    ywin:SetScript("OnUpdate", function(_, dt)
      ywin.tick = ywin.tick + (dt or 0)
      if ywin.tick >= 1 then ywin.tick = 0; pcall(yoursRefresh) end
    end)
  end
  ywin.e = { s = s, n = n }
  local info = itemInfo(it.item)
  ywin.icon:SetItem(itemId(it.item), nil, info and info.icon)
  ywin.name:SetText(linkOf(it.item))
  local a = it.award
  ywin.by:SetText(T("yBy"):format(kindText((a.kind or "") ~= "" and a.kind or "pass")))
  ywin.trade:SetText(T("yTrade"):format(short(s.mlName)))
  ywin:Show()
  yoursRefresh()
  if PlaySound and SOUNDKIT and SOUNDKIT.READY_CHECK then pcall(PlaySound, SOUNDKIT.READY_CHECK) end
end
-- Llegaron los datos de algún ítem: «Mi botín» y «¡Es tuyo!» vuelven a escribir los nombres.
function P.itemsIn()
  myRefresh()
  local it = ywin and ywin:IsShown() and ywin.e and ywin.e.s.items[ywin.e.n]
  if it and it.item then
    local info = itemInfo(it.item)
    ywin.icon:SetItem(itemId(it.item), nil, info and info.icon)
    ywin.name:SetText(linkOf(it.item))
  end
end
-- Lo que acaba de pasar (no lo que se rearma al cargar).
function onLive(kind, f)
  local s = state.sessions[f[1] or ""]
  if not s or isML(s) then return end
  local n = tonumber(f[2]) or 0
  local it = s.items[n]
  if not it or not it.item then return end
  local me = meFull()
  if kind == "la1" then
    local a = it.award
    if not a then return end
    if same(a.to, me) and (a.how == "trade" or a.how == "ml") then showYours(s, n)
    elseif a.how == "trade" or a.how == "self" then
      local r = it.responses[me]
      if r and r.kind ~= "pass" and not same(a.to, me) then
        say(T("lostTo"):format(linkOf(it.item), short(a.to), kindText((a.kind or "") ~= "" and a.kind or "pass"), kindText(r.kind)))
      end
    end
  elseif kind == "lg1" then
    if ywin and ywin:IsShown() and ywin.e and ywin.e.s == s and ywin.e.n == n then yoursRefresh() end
  end
  if pwin and pwin:IsShown() then pcall(myRefresh) end
end
-- Para el tooltip (Loot.lua): desde cuándo es mío por el consejo de esta noche.
function ns.councilYours(id)
  for i = #state.order, 1, -1 do
    local s = state.sessions[state.order[i]]
    for _, it in pairs(s and s.items or {}) do
      local a = it.award
      if a and itemId(it.item) == id and same(a.to, meFull()) and (a.how == "trade" or a.how == "self" or a.how == "ml") and (it.delivered or a.how ~= "trade") then
        return { at = it.delivered or a.at, kind = (a.kind or "") ~= "" and kindText(a.kind) or "" }
      end
    end
  end
  return nil
end
X.allPending, X.summaryText, X.myStatus, X.unansweredCount = allPending, summaryText, myStatus, unansweredCount
end)()

function ns.openCouncil(rest)
  if rest and rest ~= "" then ns.councilCommand(rest) else ns.openCouncilTool() end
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
    if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(30, function() pcall(checkExpiry) end) end
    if ns.shared and ns.shared.on then ns.shared.on("lr", function() rulesCache = nil; if refresh then pcall(refresh) end end) end
  end,
  CHAT_MSG_ADDON = function(...) onMessage(...) end,
  CHAT_MSG_WHISPER = function(msg, sender) pcall(onWhisper, msg, sender) end,
  LOOT_OPENED = function() local ok, err = pcall(onLootOpened); if not ok and ns.debug then print(err) end end,
  LOOT_CLOSED = function() if #pendingLoot > 0 then pendingLoot = {}; if refresh then pcall(refresh) end end end,
  ENCOUNTER_END = function(id, name, _, _, success) if success == 1 then lastBoss = { id = id, name = name, at = time() } end end,
  -- Llegan de a muchos (y para todos los addons): se redibuja una vez por tanda. Si el servidor no lo tiene
  -- (ok = false) no se redibuja, para no volver a pedirlo sin parar.
  GET_ITEM_INFO_RECEIVED = function(id, ok)
    if id and ok == false then ns._itemMissing[id] = true elseif id then ns._itemMissing[id] = nil end
    if P.itemsSoon or ok == false then return end
    P.itemsSoon = true
    C_Timer.After(0.2, function()
      P.itemsSoon = nil
      if win and win:IsShown() then pcall(refresh) end
      pcall(P.itemsIn)
      if ns.refreshRecords then pcall(ns.refreshRecords) end
    end)
  end,
  TRADE_SHOW = function() pcall(onTradeShow) end,
  UI_INFO_MESSAGE = function(a, b) if isTradeDone(a, b) then pcall(onTradeDone) end end,
  -- Cambia quién lleva el consejo: el botón de la ventana principal.
  GROUP_ROSTER_UPDATE = function() if ns.refreshMain then ns.refreshMain() end; if ns._councilModeCheck then pcall(ns._councilModeCheck) end end,
  PARTY_LEADER_CHANGED = function() if ns.refreshMain then ns.refreshMain() end; if ns._councilModeCheck then pcall(ns._councilModeCheck) end end,
  PLAYER_ENTERING_WORLD = function()
    if ns.refreshMain then pcall(ns.refreshMain) end
    if ns._councilModeCheck then pcall(ns._councilModeCheck) end
  end,
  ZONE_CHANGED_NEW_AREA = function()
    if ns.refreshMain then pcall(ns.refreshMain) end
    if ns._councilModeCheck then pcall(ns._councilModeCheck) end
  end,
  PARTY_LOOT_METHOD_CHANGED = function()
    if ns.refreshMain then ns.refreshMain() end
    if ns._councilModeCheck then pcall(ns._councilModeCheck) end
  end,
  TRADE_CLOSED = function() C_Timer.After(2, function() if trade and #placed == 0 then trade = nil end end) end,
}
for e in pairs(ON) do pcall(ef.RegisterEvent, ef, e) end
ef:SetScript("OnEvent", function(_, e, ...) local fn = ON[e]; if fn then fn(...) end end)

-- Para las pruebas.
-- Asistencia y botín de alguien según el sitio (Jugadores).
function ns.councilWeb(name) return web()[playerKey(full(name))] end
function ns.councilTopAttended() -- la vara de la asistencia: quien más bandas fue
  local n = 0
  for _, p in pairs(web()) do n = math.max(n, p.attended or 0) end
  return n
end
ns._council = { markDelivered = markDelivered, state = state, rebuild = rebuild, current = current, candidates = candidates, onMessage = onMessage, event = function(e, ...) return ON[e](...) end,
  onWhisper = onWhisper, openSession = openSession, addItems = addItems, ask = ask, unasked = unasked, respond = respond,
  award = award, deliver = deliver, closeSession = closeSession, equippedFor = equippedFor, setCouncil = setCouncil,
  refresh = function(o, n) return refresh(o, n) end, pending = function() return pendingLoot end, liftAll = liftAll,
  shiftClick = shiftClick, openToAll = openToAll, allowed = allowed, verdict = verdict, destination = destination,
  rules = rules, encodeRules = encodeRules, decodeRules = decodeRules, defaultRules = defaultRules, columnOf = columnOf,
  onTradeShow = onTradeShow, onTradeDone = onTradeDone, inRange = inRange, note = note, letters = letters,
  setBlocked = function(v) blocked = v end, shiftClick = shiftClick, remind = remind, stopAnswers = stopAnswers, eligible = eligible, remove = P.remove, confirmRemove = P.confirmRemove, opt = opt, setOpt = setOpt,
  checkExpiry = checkExpiry, allPending = X.allPending, summaryText = X.summaryText, myStatus = X.myStatus, unansweredCount = X.unansweredCount,
  setRoster = function(r) demoRoster = r end, picked = function() return picked end }
