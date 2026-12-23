-- Rebirth Track · Guías de Las Cavernas del Túmulo y La Cima Hyjal (WoW Forever)
-- Textos propios. Las mecánicas se contrastaron el 2026-12-22 entre las guías de method.gg y mmonerds.com; donde
-- no coinciden no se da el número. `one = true`: solo había una fuente. En castellano se describe lo que hace
-- cada golpe, sin traducir los nombres de las habilidades: el cliente en español los muestra a su manera.
-- Cada fase: { opciones del dibujo, { paso 1, paso 2, paso 3 }, castellano, inglés }.
local _, ns = ...
ns = ns or {}
local scene = ns.bossScene
local G = {}
ns.bossGuides = G

local function W(title, a, b, c, tank, heal, dps) return { title, a, b, c, tank = tank, heal = heal, dps = dps } end
local function fight(key, inst, en, page, place, phases, one)
  local f = { key = key, inst = inst, en = en, video = "https://wowfguides.com/" .. page .. "/", scene = place, one = one, phases = {}, sourced = true }
  for i, p in ipairs(phases) do f.phases[i] = { draw = scene(p[1], p[2]), es = p[3], en = p[4], shaman = p[1].shaman } end
  G[#G + 1] = f
end
local function barrow(key, en, page, phases, one) fight(key, "barrow-deeps", en, "barrow-deeps/" .. page, "tumulo", phases, one) end
local function hyjal(key, en, page, phases) fight(key, "hyjal-summit", en, "hyjal-summit/" .. page, "claro", phases) end

-- ── Las Cavernas del Túmulo (10 jugadores) ───────────────────────────────────────────────
barrow("chillhowl", "Chillhowl", "chillhowl", {
  { { color = "ice" }, { { { "wall" }, { "tank", color = "ice" } }, { { "spread", color = "ice" } }, { { "marked", n = 1, color = "ice" } } },
    W("Golpes y relevos", { "Contra el borde", "El tanque lo lleva al borde: cada golpe suma daño recibido y no se va." }, { "Separados", "Brotan estalagmitas debajo de cualquiera: 5 metros o más entre ustedes." }, { "Bola de nieve", "Al que apunta la bola de nieve se corre solo: empuja y le pega a los de al lado." },
      "Dos tanques. Cambien cuando las marcas de frío ya no se aguanten.", "Al tanque sin parar; a la banda, después de las estalagmitas.", "Es una carrera contra las marcas del tanque: pegá siempre que puedas."),
    W("Hits and swaps", { "Against the edge", "The tank takes him to the edge: every hit adds damage taken, and it never drops." }, { "Spread out", "Stalagmites erupt under anyone: stay 5 yards or more apart." }, { "Snowball", "If Snowlder Toss targets you, step away: it knocks back and hits whoever is near." },
      "Two tanks. Swap when the Bitter Cold stacks get too heavy.", "Tank all the time; the raid right after the stalagmites.", "It's a race against the tank's stacks: hit whenever you can.") },
  { { color = "ice" }, { { { "pull", color = "ice" } }, { { "away", color = "ice" } }, { { "drag", color = "ice" } } },
    W("Ventisca y charcos", { "Te atrae", "La ráfaga tira a todos hacia él: empezá a correr para afuera enseguida." }, { "Lejos", "Cuando termina hay que estar a más de 20 metros: ahí cae el golpe fuerte." }, { "Charcos", "El golpe deja un charco. Por eso se pelea en el borde: el centro queda libre." },
      "Movelo de a poco por el borde para que los charcos no tapen la sala.", "Banda llena antes de la ventisca; guardá algo para la salida.", "Corré primero y pegá después. Nadie se queda a terminar un hechizo."),
    W("Blizzard and puddles", { "Pull-in", "Frigid Squall drags everyone to him: start running out right away." }, { "Get far", "Be more than 20 yards away when it ends: that's where the big smash lands." }, { "Puddles", "The smash leaves a puddle. That's why you fight on the edge: the middle stays clear." },
      "Move him slowly along the edge so the puddles don't fill the room.", "Raid topped before the Blizzard; save something for the way out.", "Run first, hit later. Nobody stays to finish a cast.") },
})
barrow("khalith", "Khalith the Dreadspinner", "khalith", {
  { { tanks = 1, bosses = { { "Arrax", 353, 128, "nature" } } }, { { { "kite", text = "Khalith" } }, { { "trapped", color = "light" } }, { { "dispel", n = 5 }, { "wave", color = "nature" } } },
    W("Las dos arañas", { "Dar vueltas", "Khalith persigue a uno: ese corre en círculos alrededor de Arrax, que está quieta." }, { "Capullo", "Si te alcanza, te envuelve: los de cerca rompen el capullo al instante." }, { "Veneno", "Golpea a toda la banda y deja veneno: disipalo y levantá la vida." },
      "Alcanza con uno: Arrax quieta en el medio. A Khalith no se la puede tanquear.", "Veneno afuera rápido. Seguí con la vida al que está corriendo.", "Khalith siempre ralentizada. Bajalas parejas: la que queda sola enloquece."),
    W("Both spiders", { "Run circles", "Khalith chases one player, who runs circles around Arrax. Arrax stays still." }, { "Webbed", "If she catches you, you get wrapped: whoever is near breaks the web at once." }, { "Poison", "Ruinous Blight hits everyone and leaves a poison: remove it and heal up." },
      "One is enough: Arrax still, in the middle. Khalith can't be tanked.", "Poison off fast. Keep an eye on whoever is running.", "Khalith always slowed. Bring both down evenly: the last one goes berserk.") },
})
barrow("tangleclaw", "Elder Tangleclaw", "tangleclaw", {
  { { tanks = 1, color = "stone" }, { { { "objects", { text = { es = "Fuego", en = "Fire" }, ring = "fire" }, { text = { es = "Viento", en = "Wind" } } } }, { { "trapped", color = "water" } }, { { "spread", color = "water" } } },
    W("Hasta el 30 %", { "Tótem de fuego", "Pone tótems de a dos. El de fuego va primero: cada pulso hace que duela más." }, { "Burbuja", "El de agua encierra a uno: rompé la burbuja, matar el tótem no lo libera." }, { "Relámpago", "El relámpago salta de uno a otro: 5 metros o más entre ustedes." },
      "Con uno alcanza. Usá defensas si el tótem de viento lo aceleró mucho.", "Al que está en la burbuja y al tanque cuando el jefe pega rápido.", "Burbuja de un sanador, fuego, viento, agua, tierra y recién ahí el jefe."),
    W("Down to 30%", { "Fire totem", "He drops totems in pairs. Fire goes first: every pulse makes the next one hurt more." }, { "Bubble", "Water locks someone in: break the bubble, killing the totem won't free them." }, { "Lightning", "Chain Lightning jumps between players: stay 5 yards or more apart." },
      "One is enough. Use defensives when the Wind totem has sped him up.", "Whoever is in the bubble, and the tank when the boss is hitting fast.", "A healer's bubble, then Fire, Wind, Water, Earth, and only then the boss.") },
  { { tanks = 1, color = "stone" }, { { { "objects", { text = { es = "Fuego", en = "Fire" }, ring = "fire" }, { text = { es = "Viento", en = "Wind" } }, { text = { es = "Agua", en = "Water" } }, { text = { es = "Tierra", en = "Earth" } } } }, { { "adds", n = 6, color = "stone" } }, { { "tank" } } },
    W("Del 30 % al final", { "Los cuatro juntos", "Al 30 % pone los cuatro tótems y cura los que seguían en pie: llegá sin ninguno." }, { "Piedritas", "Del tótem de tierra salen bichos: desaparecen cuando el tótem cae." }, { "Rematar", "Con el fuego y el viento abajo, todo al jefe." },
      "Guardá tu mejor defensa para acá: el viento lo acelera golpe a golpe.", "Acá van los enfriamientos de grupo.", "Guardá los enfriamientos para el 30 %. A los tótems solo les entra daño a un objetivo."),
    W("30% to the end", { "All four at once", "At 30% he drops all four totems and heals any still up: get there with none standing." }, { "Rumblers", "The Earth totem spawns small adds: they vanish when the totem dies." }, { "Finish him", "Once Fire and Wind are down, everything on the boss." },
      "Save your best defensive for this: Wind speeds him up hit after hit.", "Raid cooldowns go here.", "Save cooldowns for 30%. Totems only take single-target damage.") },
})
barrow("well", "Well of Sorrow", "well", {
  { { color = "water" }, { { { "spread", color = "ice" } }, { { "adds", n = 3, w = 26, color = "water" } }, { { "wave", color = "ice" } } },
    W("El ciclo", { "Poder", "Tres reciben poder: hechizos gratis y más velocidad, pero queman a los de al lado." }, { "Lágrimas", "Salen tres lágrimas: juntalas rápido y matalas separadas, así sus charcos no se pisan." }, { "Ola", "La ola le pega a toda la banda: vida llena antes de que salga." },
      "Agarrá las lágrimas apenas salen. Siempre alguien pegado al jefe.", "Banda llena antes de la ola. Mirá a los tres con poder.", "Los del poder, a más de 8 metros del resto. Lágrimas primero."),
    W("The cycle", { "Power", "Three players get power: free spells and more haste, but they burn anyone near them." }, { "Tears", "Three Tears spawn: grab them fast and kill them apart so their puddles don't overlap." }, { "Flood", "Merciless Flood hits the whole raid: be full before it goes out." },
      "Pick up the Tears as they spawn. Someone always in melee range of the boss.", "Raid full before the Flood. Watch the three with power.", "If you have power, stay 8+ yards from everyone. Tears first.") },
  { { color = "water" }, { { { "safe", color = "nature", text = { es = "Charco verde", en = "Green puddle" } } }, { { "tank", color = "ice" } }, { { "wave", n = 2, color = "ice" } } },
    W("Marcas y final", { "Limpiarse", "Los charcos verdes de las lágrimas borran las marcas: entrá cuando ya no las aguantes." }, { "Nunca solo", "Si no hay nadie cuerpo a cuerpo, el jefe le pega a todos una y otra vez." }, { "Por debajo del 30 %", "No te limpies más: las marcas dan velocidad y hay que ganarle al reloj." },
      "No te despegues del jefe. Pedí ayuda en los golpes de escarcha.", "La resistencia a la escarcha ayuda mucho con el golpe y con la ola.", "Hay tiempo límite, de 4 o 5 minutos. No te limpies antes de tiempo."),
    W("Stacks and finish", { "Clear stacks", "The Tears' green puddles wipe your stacks: step in when you can't take any more." }, { "Never alone", "If nobody is in melee range, the boss hits everyone over and over." }, { "Below 30%", "Stop clearing: stacks give haste and you have to beat the clock." },
      "Don't leave the boss. Call for help on the frost hits.", "Frost resistance helps a lot with both the tank hit and the Flood.", "There is an enrage at 4 or 5 minutes. Don't clear your stacks too early.") },
})
barrow("amethrax", "Amethrax", "amethrax", {
  { { color = "arcane" }, { { { "wave", n = 2, color = "arcane" } }, { { "wall" }, { "swap", color = "arcane" } }, { { "pools", color = "arcane" } } },
    W("Una sola fase", { "Pulsos", "Dos pulsos seguidos a toda la banda, con daño que queda unos segundos." }, { "Tres golpes", "Después, tres golpes de frente que empujan y borran la amenaza: relevo en cada uno." }, { "Cristales", "Aparecen cristales en el piso: la banda se corre junta, siempre para el mismo lado." },
      "Espalda contra la pared, cada uno en su lugar. Provocá apenas le pega al otro.", "Vida llena antes de los pulsos. Cuidá al tanque en el segundo golpe.", "Nadie adelante del jefe. Si la sala se llena de cristales, se terminó."),
    W("Single phase", { "Pulses", "Two pulses in a row on the whole raid, with damage that lingers a few seconds." }, { "Three hits", "Then three frontal hits that knock back and wipe threat: swap on each one." }, { "Crystals", "Crystals appear on the floor: the raid moves together, always the same way around." },
      "Back against the wall, each in your own spot. Taunt as soon as the other gets hit.", "Full health before the pulses. Watch the tank on the second hit.", "Nobody in front of the boss. If the room fills with crystals, it's over.") },
})
barrow("dellynar", "Del'lynar Songwood", "dellynar", {
  { { color = "arcane" }, { { { "orb" } }, { { "lane", color = "arcane" } }, { { "marked", n = 1, color = "arcane" } } },
    W("Orbes y carrera", { "El orbe", "Un orbe va al tanque: cada uno que lo cruza le saca fuerza. Crucen tres o cuatro." }, { "Avanza", "Cada dos orbes cruza la sala con sus imágenes: corré al lado contrario." }, { "Tormenta", "Al que le cae la tormenta se aleja 5 metros o más y usa defensas." },
      "El que tiene el orbe se aparta; el otro agarra al jefe. Turnen en cada orbe.", "Prepará curación de banda para cuando llega el orbe.", "Dos grupos para cruzar orbes, por turnos: el que cruzó recibe mucho más del siguiente."),
    W("Orbs and dash", { "The orb", "An orb flies at the tank: each player it crosses weakens it. Send three or four." }, { "Advance", "Every second orb he crosses the room with his images: run to the opposite side." }, { "Tempest", "If Runic Tempest lands on you, move 5 yards or more away and use defensives." },
      "The one with the orb steps away; the other takes the boss. Swap on every orb.", "Have raid healing ready for when the orb lands.", "Two orb groups, taking turns: whoever soaked takes far more from the next one.") },
  { { color = "arcane" }, { { { "objects", avoid = true, { tex = "jefe", color = "arcane", w = 44, h = 44, ring = "arcane" }, { tex = "jefe", color = "arcane", w = 44, h = 44, ring = "arcane" }, { tex = "jefe", color = "arcane", w = 44, h = 44, ring = "arcane" }, { tex = "jefe", color = "arcane", w = 44, h = 44, ring = "arcane" } } }, { { "spread", color = "arcane" } }, { { "wave", color = "arcane" } } },
    W("Imágenes y final", { "Cuatro imágenes", "Al empezar salen cuatro imágenes que lastiman alrededor: no te quedes cerca." }, { "Embestida", "Después se tiran sobre cualquiera: separados y atentos." }, { "Termina al 10 %", "Al 10 % detiene el tiempo, todos quedan quietos y se va: ganaron." },
      "Jefe en el centro; movelo solo por las imágenes y la carrera.", "La detención del final no mata: no gastes nada ahí.", "Al jefe todo el tiempo. Solo hay que llevarlo al 10 %."),
    W("Images and finish", { "Four images", "Four images appear on the pull and hurt everyone around them: don't stay close." }, { "Dash", "Then they dash at random players: spread out and stay alert." }, { "Ends at 10%", "At 10% he stops time, everyone freezes and he leaves: you won." },
      "Boss in the middle; move him only for the images and the dash.", "The final freeze doesn't kill: don't spend anything on it.", "Boss all the time. You only have to bring him to 10%.") },
})
barrow("ravus", "Ravus and Darlissa", "ravus", {
  { { mt = { 196, 52 }, ot = { 510, 52 }, at = { [6] = { 306, 226 }, [9] = { 400, 226 } }, bosses = { { "Ravus", 196, 128, "blood", 76 }, { "Darlissa", 510, 128, "arcane", 76 } } }, { { { "tank" } }, { { "charm" } }, { { "marked", n = 2, color = "shadow", puddle = true } } },
    W("Lejos uno del otro", { "Separados", "Comparten la vida. Si se juntan pegan mucho más: un tanque para cada uno, bien lejos." }, { "Hechizo de amor", "Hechizan al más alejado y camina hacia ellos: frenalo o bajalo a la mitad de vida." }, { "Marcados", "Dos marcados: 6 segundos para llevar el charco al borde de la sala." },
      "Uno cada uno, a 30 metros o más. Los dos golpean fuerte a la vez: usá defensas.", "Tanques primero. Banda llena antes de la onda de sombras.", "Si alguien camina hechizado, eso va antes que el jefe: raíces, freno o aturdir."),
    W("Keep them apart", { "Apart", "They share health. Together they hit much harder: one tank each, far from each other." }, { "Love charm", "They charm the farthest player, who walks to them: stop them or bring them to 50%." }, { "Marked", "Two marked players: 6 seconds to take the puddle to the edge of the room." },
      "One each, 30 yards or more apart. Both hit hard at the same time: use defensives.", "Tanks first. Raid full before Passion Nova.", "A charmed player comes before the boss: root, slow or stun them.") },
})
barrow("sonya", "Sonya Darkhallow", "sonya", {
  { { color = "shadow" }, { { { "wall" }, { "swap", color = "shadow" } }, { { "spread", color = "blood" } }, { { "tank", color = "shadow" } } },
    W("Fases 1 a 3", { "Patada y corte", "Patea al tanque y le deja la armadura en nada: relevo apenas entra el corte." }, { "Cuchillas", "Salta sobre cualquiera y corta alrededor: separados y lejos del cuerpo a cuerpo." }, { "Sin armadura", "El que recibió el corte no puede tanquear hasta que se le pase." },
      "De espaldas a la pared. Provocá justo después del corte, nunca antes.", "Mucho al tanque recién cortado y al que sangra por las cuchillas.", "Cuidá la amenaza en cada relevo."),
    W("Phases 1 to 3", { "Kick and strike", "She kicks the tank away and strips their armor: swap right after Shadow Strike." }, { "Knives", "She blinks to anyone and cuts around them: spread out, away from melee." }, { "No armor", "Whoever took the strike can't tank until it wears off." },
      "Back to a wall. Taunt right after the strike, never before.", "Heavy on the tank who just got struck and whoever bleeds from the knives.", "Watch your threat on every swap.") },
  { { color = "shadow" }, { { { "marked", n = 3, color = "shadow", puddle = true } }, { { "objects", avoid = true, { tex = "punto", color = "blood", w = 20, h = 20, text = { es = "Trampa", en = "Trap" }, ring = "shadow" }, { tex = "punto", color = "blood", w = 20, h = 20 }, { tex = "punto", color = "blood", w = 20, h = 20 }, { tex = "punto", color = "blood", w = 20, h = 20 } } }, { { "kite", color = "shadow", text = { es = "Rayo", en = "Beam" } } } },
    W("75, 50 y 25 %", { "Descarga", "Tres disparos a cualquiera: empujan y dejan un charco para siempre. Salí y volvé." }, { "Trampas", "El piso se llena de trampas: si pisás una, atrapa también a los de al lado." }, { "Rayo", "Después una efigie te sigue con un rayo: llevalo lejos y no se lo cruces a nadie." },
      "Aprovechá la pausa para volver a tu pared.", "Los empujones pueden tirar gente a los charcos: mirá los bordes.", "Todos giran para el mismo lado, marcado antes de empezar."),
    W("75, 50 and 25%", { "Barrage", "Three shots at random players: they knock back and leave a permanent pool. Out, then back." }, { "Traps", "The floor fills with traps: stepping on one also roots whoever is near you." }, { "Beam", "Then an effigy follows you with a beam: take it away and don't cross anyone with it." },
      "Use the break to go back to your wall.", "Knockbacks can throw people into pools: watch the edges.", "Everyone rotates the same way, agreed before the pull.") },
  { { ot = { 610, 66 }, bosses = { { "Avatar", 353, 128, "blood" }, { "Sonya", 610, 132, "shadow", 60 } } }, { { { "burn" } }, { { "wave" } }, { { "tank" } } },
    W("El avatar, al 25 %", { "Al avatar", "Cerca del 25 % aparece un avatar y a ella casi no le entra daño: todo al avatar." }, { "Esferas", "Mientras vive, los espíritus lanzan esferas: cada segundo de más cuesta caro." }, { "Rematar", "Con el avatar muerto, volvé a Sonya y seguí con los relevos." },
      "Uno al avatar y el otro con Sonya.", "Guardá los enfriamientos de grupo para este momento.", "Todos los enfriamientos acá, en el avatar."),
    W("The Avatar, at 25%", { "On the Avatar", "Near 25% an Avatar appears and she takes almost no damage: everything on the Avatar." }, { "Spheres", "While it lives, spirits throw Shadow Spheres: every extra second is costly." }, { "Finish her", "Once the Avatar is dead, go back to Sonya and keep swapping." },
      "One on the Avatar, the other on Sonya.", "Save raid cooldowns for this moment.", "All your cooldowns go here, on the Avatar.") },
})
barrow("umbrinoth", "Umbrinoth", "umbrinoth", {
  { { tanks = 1, color = "fire" }, { { { "soak" } }, { { "marked", who = { { 1, 440, 62 } }, color = "shadow" } }, { { "marked", n = 2, color = "fire", puddle = true } } },
    W("Todo el combate", { "Repartir el golpe", "Cada 20 segundos pega de frente y el daño se reparte: toda la banda adentro." }, { "Marca de muerte", "Marca al más cercano: se aparta unos pasos y recién ahí se le quita la maldición." }, { "Marca de fuego", "Al resto, el fuego se lleva al borde: ahí sale un infernal." },
      "Quedate más cerca que nadie: la marca de muerte tiene que ser tuya. Con fuego, no pares.", "Tres sanadores. Banda llena antes del derrumbe, que aturde a todos.", "Volvé siempre a tiempo para repartir el golpe."),
    W("The whole fight", { "Share the hit", "Every 20 seconds a frontal hit splits its damage: the whole raid stands in it." }, { "Mark of Doom", "It marks the closest player: step away, and only then get the curse removed." }, { "Mark of Chaos", "On anyone else, take the fire to the edge: an Infernal spawns there." },
      "Stay closest to it: Mark of Doom must be yours. With fire on you, keep moving.", "Three healers. Raid full before Cave In, which stuns everyone.", "Always be back in time to share the hit.") },
  { { tanks = 1, color = "fire" }, { { { "adds", n = 6, color = "fire", side = "left" } }, { { "kite", color = "blood", text = { es = "Guardia", en = "Felguard" } } }, { { "adds", n = 4, to = "boss", color = "nature", w = 24 } } },
    W("Portales: 80, 60 y 40 %", { "80 %: diablillos", "Dos tandas de seis diablillos: cortales la explosión o alejate." }, { "60 %: guardia vil", "Sale un guardia furioso: lo pasea alguien a distancia, frenado y aturdido." }, { "40 %: manáfagos", "Cuatro manáfagos le dan fuerza al jefe: aturdilos en cuanto salen." },
      "Vos seguí con el jefe: los portales son del resto.", "Mirá al que pasea al guardia.", "Repartan antes quién corta, quién pasea y quién aturde."),
    W("Portals: 80, 60 and 40%", { "80%: imps", "Two waves of six imps: interrupt their explosion or step away." }, { "60%: Felguard", "An enraged Felguard comes out: a ranged player kites it, slowed and stunned." }, { "40%: Felhunters", "Four Felhunters empower the boss: stun them as soon as they appear." },
      "Stay on the boss: portals belong to everyone else.", "Watch whoever is kiting the Felguard.", "Agree beforehand who interrupts, who kites and who stuns.") },
  { { tanks = 1, color = "fire" }, { { { "adds", n = 10, color = "fire", to = "boss" } }, { { "wave", n = 2, color = "fire" } }, { { "soak" } } },
    W("Del 20 % al final", { "Los tres portales", "Al 20 % se abren los tres portales juntos y el jefe pega más rápido." }, { "Lluvia", "La lluvia de fuego no para: acá va todo lo que guardaron los sanadores." }, { "Contra el reloj", "A los 8 minutos y medio enloquece. No dejen de repartir el golpe." },
      "Tus mejores defensas, para este tramo.", "Todos los enfriamientos de grupo, en orden.", "Guardá pociones y enfriamientos para el 20 %."),
    W("20% to the end", { "All three portals", "At 20% all three portals open together and the boss attacks faster." }, { "Rain", "The fire rain doesn't stop: healers spend everything they saved here." }, { "Beat the clock", "It goes berserk at 8 and a half minutes. Keep sharing the hit." },
      "Your best defensives go here.", "Every raid cooldown, in order.", "Save potions and cooldowns for 20%.") },
}, true)

-- ── La Cima Hyjal (20 jugadores) ─────────────────────────────────────────────────────────
hyjal("bandalar", "Bandalar", "bandalar", {
  { { color = "nature" }, { { { "adds", n = 7 } }, { { "dispel", n = 5 } }, { { "marked", n = 3, color = "light" } } },
    W("Una sola fase", { "Siete antárboles", "Salen siete antárboles cada minuto: el segundo tanque los junta al lado del jefe." }, { "Raíces", "Raíces a varios: disipalas ya, porque enseguida llegan las marcas." }, { "Marcados", "Tres marcados: 5 segundos para alejarse más de 10 metros de todos." },
      "Jefe de espaldas a la banda y defensa para el tajo. El otro, a los antárboles.", "Primero las raíces de los marcados. Dos o tres fijos con el tanque.", "Antárboles primero, pegando en área junto al jefe. No dejes que se junten dos tandas."),
    W("Single phase", { "Seven Treants", "Seven Treants every minute: the off-tank gathers them next to the boss." }, { "Roots", "Roots on several players: dispel them now, the marks come right after." }, { "Marked", "Three marked players: 5 seconds to get more than 10 yards from everyone." },
      "Boss facing away from the raid, defensive for Wild Slash. The other takes the Treants.", "Roots on marked players first. Two or three healers fixed on the tank.", "Treants first, with area damage next to the boss. Never let two waves stack.") },
})
hyjal("ancientofdecay", "Ancient of Decay", "ancientofdecay", {
  { { color = "nature" }, { { { "swap", color = "nature" } }, { { "marked", n = 2, color = "nature", puddle = true } }, { { "pools" } } },
    W("Una sola fase", { "Aliento", "Aliento de frente que baja la curación: relevo a las dos marcas." }, { "Micosis", "Dos infectados: van al lugar acordado y recién ahí se les quita, porque deja hongos." }, { "Hongos", "Hongos bajo los pies durante 7 segundos: toda la banda camina junta, pasos cortos." },
      "Siempre de espaldas a la banda. Un tercer tanque ayuda si las marcas se acumulan.", "No disipes la micosis en el medio. Curan sacerdotes, paladines y chamanes.", "Movete con el grupo. El camino libre vale más que un hechizo."),
    W("Single phase", { "Breath", "A frontal breath that lowers healing taken: swap at two stacks." }, { "Mycosis", "Two infected players: go to the agreed spot, then get cured. It leaves mushrooms." }, { "Mushrooms", "Mushrooms under your feet for 7 seconds: the raid walks together, short steps." },
      "Always facing away from the raid. A third tank helps if stacks pile up.", "Don't cure Mycosis in the middle. Priests, paladins and shamans can.", "Move with the group. A clear path is worth more than a cast.") },
})
hyjal("battalion", "Time-Lost Battalion", "battalion", {
  { { bosses = { { "Vaelorian", 353, 128, "fire" }, { "Basaltus", 646, 140, "stone", 50 }, { "Astraea", 60, 140, "arcane", 50 } } }, { { { "drag" } }, { { "dispel", n = 4, color = "fire" } }, { { "spread", color = "fire" } } },
    W("Vaelorian", { "Fuego en el piso", "Deja fuego donde pega: el tanque lo va corriendo." }, { "Quemados", "Cuatro se prenden fuego: disipalos al instante." }, { "Metamorfosis", "Se transforma 10 segundos y golpea a cualquiera: 10 metros entre ustedes." },
      "Cuando vuelve a su forma no recuerda la amenaza: provocá. El otro agarra a los soldados.", "Disipar va primero; después, la vida.", "Al 50 % de este entra el siguiente. Matá a los soldados pegándole también al jefe."),
    W("Vaelorian", { "Fire on the floor", "He leaves fire where he fights: the tank keeps moving him." }, { "Kindled", "Four players catch fire: dispel them instantly." }, { "Metamorphosis", "He transforms for 10 seconds and hits anyone: 10 yards between you." },
      "When he changes back his threat resets: taunt. The other tank takes the soldiers.", "Dispels first, health second.", "At 50% the next one joins. Kill the soldiers with cleave on the boss.") },
  { { bosses = { { "Basaltus", 353, 128, "stone" }, { "Vaelorian", 646, 140, "fire", 50 }, { "Astraea", 60, 140, "arcane", 50 } } }, { { { "wall" }, { "cone", color = "stone" } }, { { "dispel", n = 5, color = "shadow" } }, { { "wave", color = "stone" } } },
    W("Basaltus", { "Nunca adelante", "La roca sale hacia donde mira y mata: contra la pared y nadie adelante." }, { "Maldición", "Una maldición deja quietos a varios: sacala rápido." }, { "Avalancha", "La avalancha le pega a todos: vida llena enseguida." },
      "Mirando a la pared, siempre. No lo gires por nada.", "Maldiciones y después curación de banda.", "Pegá desde atrás o los costados."),
    W("Basaltus", { "Never in front", "Boulder Toss goes where he faces and kills: against a wall, nobody in front." }, { "Curse", "A curse roots several players: remove it fast." }, { "Avalanche", "Avalanche Wave hits everyone: top the raid right away." },
      "Facing the wall, always. Don't turn him for anything.", "Curses, then raid healing.", "Hit from behind or the sides.") },
  { { bosses = { { "Astraea", 353, 128, "arcane" }, { "Vaelorian", 646, 140, "fire", 50 }, { "Basaltus", 60, 140, "stone", 50 } } }, { { { "wave", n = 2, color = "arcane" } }, { { "marked", n = 1, color = "arcane" } }, { { "swap", color = "arcane" } } },
    W("Astraea y el final", { "Escudo", "Con el escudo puesto golpea a toda la banda: bajáselo con todo." }, { "Flor arcana", "Al marcado se le quita afuera de la banda: explota al disiparla." }, { "Los tres", "Al final vuelven los tres juntos: terminalos parejos." },
      "Relevo si se juntan marcas. En el final, uno solo mira a Basaltus contra la pared.", "Aguantá durante el escudo. La flor, nunca en el medio.", "Guardá los enfriamientos para el escudo."),
    W("Astraea and the end", { "Shield", "While shielded she hits the whole raid: burn the shield with everything." }, { "Arcane Bloom", "Take the marked player out of the raid first: it explodes when dispelled." }, { "All three", "All three come back at the end: finish them evenly." },
      "Swap if stacks build up. At the end, keep Basaltus facing a wall.", "Hold through the shield. Never dispel the Bloom in the middle.", "Save cooldowns for the shield.") },
})
hyjal("sylvestris", "Sylvestris Dusksong", "sylvestris", {
  { { color = "nature" }, { { { "wall" }, { "tank" } }, { { "spread", color = "stone" } }, { { "leave", who = { 10 }, color = "stone" } } },
    W("Sylvestris", { "Disparo cargado", "Carga un disparo que empuja y borra la amenaza: el otro tanque provoca mientras carga." }, { "Rebotes", "La flecha rebota de uno a otro: 10 metros o más entre ustedes." }, { "Lluvia de flechas", "Llueven flechas sobre uno durante 20 segundos: salí de esa zona." },
      "Contra la columna, con una defensa fuerte para cada disparo cargado.", "Al tanque antes del disparo. Los rebotes caen en los que están juntos.", "Cuerpo a cuerpo en dos grupos, al máximo de su alcance."),
    W("Sylvestris", { "Charged Shot", "She charges a shot that knocks back and wipes threat: the other tank taunts meanwhile." }, { "Ricochet", "The arrow bounces between players: 10 yards or more apart." }, { "Rain of Arrows", "Arrows rain on one spot for 20 seconds: get out of it." },
      "Against the pillar, with a big defensive for each Charged Shot.", "Tank before the shot. Ricochets punish whoever is stacked.", "Melee in two groups, at max range.") },
  { { bosses = { { "Stormwraith", 353, 128, "ice", 104 }, { "Sylvestris", 646, 140, "nature", 50 } } }, { { { "swap", color = "ice" } }, { { "dispel", n = 7, color = "shadow" } }, { { "spread", color = "ice" } } },
    W("Baja Stormwraith", { "Al ave", "Comparten la vida. La que brilla casi no recibe daño: pegale a la otra." }, { "Ruina", "Ocho maldecidos: si no se la sacás a tiempo, mueren. Es lo más importante de la pelea." }, { "Saltos", "El ave salta sobre la gente y ralentiza: sigan separados." },
      "Relevo cada dos o tres marcas de desgarro.", "Todos los que quitan maldiciones, con su grupo asignado.", "Cambiá de objetivo apenas brilla. Magos y druidas también limpian maldiciones."),
    W("Stormwraith lands", { "On the bird", "They share health. The glowing one takes almost no damage: hit the other." }, { "Ruination", "Eight cursed players: they die if it isn't removed in time. Nothing matters more here." }, { "Leaps", "The bird leaps on people and slows them: stay spread." },
      "Swap every two or three Rupture stacks.", "Everyone who can decurse, with an assigned group.", "Switch target as soon as it glows. Mages and druids decurse too.") },
  { { bosses = { { "Sylvestris", 353, 128, "ice" } } }, { { { "wave", n = 2, color = "ice" } }, { { "dispel", n = 7, color = "shadow" } }, { { "tank" } } },
    W("Las dos juntas", { "Aura", "Cerca del ave el aura golpea sin parar: curación constante al cuerpo a cuerpo." }, { "Más ruina", "Sigue la maldición: nadie deja de limpiar por hacer daño." }, { "Todo junto", "Vuelven los disparos y los desgarros: relevos y defensas en orden." },
      "El otro tanque provoca en cada disparo cargado, igual que al principio.", "Los enfriamientos de grupo van acá.", "Guardá algo para el final."),
    W("Both together", { "Aura", "Near the bird the aura keeps hitting: constant healing on melee." }, { "More Ruination", "The curse keeps coming: nobody stops decursing for damage." }, { "All at once", "Shots and Ruptures are back: swaps and defensives in order." },
      "The other tank taunts on each Charged Shot, just like at the start.", "Raid cooldowns go here.", "Save something for the end.") },
})
hyjal("gloomlurker", "Old Gloomlurker", "gloomlurker", {
  { { color = "shadow" }, { { { "adds", n = 1, w = 34, color = "blood", to = "boss" } }, { { "wave", color = "shadow" } }, { { "swap", color = "shadow" } } },
    W("Una sola fase", { "Horror en la niebla", "Casi no se ve. Sale un horror escondido: hay que encontrarlo y matarlo ya." }, { "Aullido", "Aúlla y le pega a todos los que están cerca: mantené la vida arriba." }, { "Golpe", "El golpe empuja al tanque y borra su amenaza: el otro provoca al instante." },
      "Jefe en el medio, y lejos del horror: si están cerca, el horror se cura.", "Dos con los que buscan al horror y dos con los tanques.", "El horror va siempre primero. Repartan la sala en sectores y avisen quién lo ve."),
    W("Single phase", { "Horror in the mist", "You can barely see. A hidden Horror spawns: find it and kill it now." }, { "Wail", "Gruesome Wail hits everyone near him: keep health high." }, { "Blow", "Mournful Blow knocks the tank back and wipes threat: the other taunts at once." },
      "Boss in the middle, away from the Horror: it heals itself when he is near.", "Two with the Horror hunters, two with the tanks.", "The Horror always comes first. Split the room into sectors and call it out.") },
})
hyjal("gharalis", "Gharalis the Abyssal", "gharalis", {
  { { color = "water" }, { { { "swap" } }, { { "wave", color = "blood" } }, { { "safe", text = { es = "Agua", en = "Water" } } } },
    W("Gharalis", { "Mordisco", "Muerde y deja un sangrado muy fuerte: relevo después de cada mordisco." }, { "Grito", "El grito alcanza a toda la banda y sigue doliendo medio minuto." }, { "Miasma", "Tres con miasma: no se disipa, se va metiéndose en el agua." },
      "Cerca del agua. Provocá después de cada mordisco.", "Banda llena antes de cada grito. Seguí al tanque que sangra.", "Salí de los charcos de ácido. Guardá los enfriamientos para el fantasma."),
    W("Gharalis", { "Bite", "Vicious Bite leaves a very heavy bleed: swap after every bite." }, { "Scream", "Boiling Scream hits the whole raid and keeps hurting for half a minute." }, { "Miasma", "Three players get Miasma: it can't be dispelled, the water removes it." },
      "Close to the water. Taunt after every bite.", "Raid full before every scream. Watch the bleeding tank.", "Leave the acid pools. Save cooldowns for the ghost.") },
  { { bosses = { { "Kathris", 353, 128, "ice" } } }, { { { "burn" } }, { { "tank" } }, { { "burn" } } },
    W("El fantasma", { "30 segundos", "Cuando Gharalis cae sale el fantasma de Kathris por 30 segundos: todo ahí." }, { "Vuelve entero", "Después Gharalis revive con toda la vida y se repite el ciclo." }, { "Cómo termina", "Termina cuando el fantasma llega al 40 %." },
      "Preparate para agarrar a Gharalis cuando revive.", "Usá esos segundos para levantar a la banda.", "Pociones y enfriamientos, solo con el fantasma afuera."),
    W("The ghost", { "30 seconds", "When Gharalis drops, Kathris's ghost comes out for 30 seconds: everything on her." }, { "Back to full", "Then Gharalis revives at full health and the cycle repeats." }, { "How it ends", "It ends when the ghost reaches 40%." },
      "Get ready to grab Gharalis when he revives.", "Use those seconds to top the raid.", "Potions and cooldowns only while the ghost is out.") },
})
hyjal("haunted", "Kathris the Haunted", "haunted", {
  { { color = "ice" }, { { { "kick" } }, { { "swap", color = "shadow" } }, { { "dispel", n = 7, color = "shadow" } } },
    W("Hasta el 30 %", { "Cortar el chillido", "El chillido deja mudos a todos: cortalo siempre, con turnos armados." }, { "Descarga", "Relevo de tanques después de cada descarga de sombras." }, { "Maldiciones", "Siete maldecidos: 12 segundos para limpiarlos a todos." },
      "Provocá después de cada descarga.", "Banda llena durante el asedio. Las maldiciones, repartidas por grupo.", "Los cortes van antes que el daño: armen la rotación."),
    W("Down to 30%", { "Kick the Shriek", "The Shriek silences everyone: always interrupt it, with a set rotation." }, { "Bolt", "Tanks swap after every Shrouding Bolt." }, { "Curses", "Seven cursed players: 12 seconds to clean them all." },
      "Taunt after every Shrouding Bolt.", "Raid topped during Haunt. Curses assigned by group.", "Interrupts come before damage: set the rotation.") },
  { { color = "ice" }, { { { "marked", n = 5, color = "ice", puddle = true } }, { { "adds", n = 5, to = "boss", color = "light", w = 26 } }, { { "kick" } } },
    W("30, 20 y 10 %", { "Arranca almas", "Le arranca el alma a 5, después a 8 y después a 10: dejá el charco en el borde." }, { "Fantasmas", "Cada alma camina hacia ella: aturdilas y matalas antes de que lleguen." }, { "Seguir cortando", "Los chillidos no paran: no pierdas la rotación de cortes." },
      "Tenela lejos de donde salen las almas.", "Si una llega, el golpe es a toda la banda: guardá algo.", "Almas primero. No se frenan, solo se aturden. Al 10 % también sirve rematarla."),
    W("30, 20 and 10%", { "Soul Rip", "She rips souls from 5 players, then 8, then 10: leave the pool on the edge." }, { "Ghosts", "Each soul walks to her: stun and kill them before they arrive." }, { "Keep kicking", "The Shrieks don't stop: keep the interrupt rotation going." },
      "Keep her away from where the souls spawn.", "If one gets there the whole raid is hit: save something.", "Souls first. They can't be slowed, only stunned. At 10% you can also just burn her.") },
})
hyjal("minderel", "Elder Minderel", "minderel", {
  { { bosses = { { "Ala'ro", 353, 128, "light" } }, tanks = 2 }, { { { "burn", who = { 6, 9 }, color = "light" } }, { { "swap", color = "arcane" } }, { { "kite", text = { es = "Druida", en = "Druid" } } } },
    W("Curar a Ala'ro", { "Curarlo, sin apuro", "La fase termina cuando Ala'ro queda con toda la vida. Antes, que caigan las cazadoras." }, { "Cazadoras", "A la mitad de la vida una cazadora se enfurece: cambiá de cazadora." }, { "Druida de la garra", "Mata de un golpe: nadie lo tanquea, se lo pasea frenado y aturdido." },
      "Cazadoras separadas. Al druida no lo agarres.", "Controlen el ritmo: si Ala'ro llega antes, se suma todo junto.", "Uno a distancia pasea al druida. El resto, cazadora por cazadora."),
    W("Heal Ala'ro", { "Heal, no rush", "The phase ends when Ala'ro is at full health. Kill the Huntresses before that." }, { "Huntresses", "At half health a Huntress goes into Lunar Rage: switch to another one." }, { "Druid of the Claw", "One-shots its target: nobody tanks it, kite it slowed and stunned." },
      "Huntresses apart. Don't pick up the druid.", "Control the pace: if Ala'ro fills too early, everything overlaps.", "One ranged kites the druid. Everyone else, Huntress by Huntress.") },
  { { color = "arcane" }, { { { "dispel", n = 7, color = "nature" } }, { { "boomerang" } }, { { "swap", color = "arcane" } } },
    W("Elder Minderel", { "Tres males", "Veneno, enfermedad y maldición a la vez: cada uno limpia lo que puede, rápido." }, { "Ciclón", "Lanza un ciclón hacia donde mira y después vuelve: salí de esa línea." }, { "Cristal", "Queda cristalizado 10 segundos: es el momento de pegar, y el fuego entra más." },
      "Relevo con el fuego feérico, que no se puede quitar. Mirando lejos de la banda.", "Repartan veneno, enfermedad y maldición antes de empezar.", "Enfriamientos para el cristal."),
    W("Elder Minderel", { "Three afflictions", "Poison, disease and curse at once: everyone removes what they can, fast." }, { "Cyclone", "He throws a Cyclone where he faces and it comes back: get off that line." }, { "Crystallize", "He freezes for 10 seconds: time to burn, and fire hits harder." },
      "Swap on Faerie Fire, which can't be removed. Facing away from the raid.", "Assign poison, disease and curse before the pull.", "Cooldowns for Crystallize.") },
})
hyjal("anara", "Anara Chillwind", "anara", {
  { { color = "light" }, { { { "marked", n = 6, color = "light", puddle = true } }, { { "pools", color = "light" } }, { { "swap", color = "light" } } },
    W("Fase lunar", { "Marca lunar", "Seis marcados: van al borde y recién ahí se les quita. En el medio, es un desastre." }, { "Lluvia de estrellas", "Cae donde estabas parado: la banda se corre junta." }, { "Fuego lunar", "El tanque prendido se aleja 20 metros para que lo limpien; el otro provoca." },
      "Relevo en cada fuego. No te limpies al lado de la banda.", "Primero mirá dónde está el marcado, después disipá.", "Si te marcan, corré vos: nadie te va a disipar en el medio."),
    W("Lunar phase", { "Lunar Mark", "Six marked players: go to the edge and only then get dispelled. Never in the middle." }, { "Starfall", "It lands where you were standing: the raid moves together." }, { "Lunar Fire", "The burning tank walks 20 yards away to be dispelled; the other taunts." },
      "Swap on every Fire. Don't get dispelled next to the raid.", "Look where the marked player is first, then dispel.", "If you're marked, run: nobody will dispel you in the middle.") },
  { { color = "shadow" }, { { { "wave", n = 3, color = "light" } }, { { "marked", n = 6, color = "shadow", puddle = true } }, { { "pull", color = "shadow" } } },
    W("Fase de sombras", { "El cambio", "Cerca de la mitad, tres olas empujan a todos: que no te tiren contra nada." }, { "Vacíos", "Ahora la marca deja un vacío que atrae y mata al tocarlo: bien al borde." }, { "Singularidad", "Una singularidad atrae a todos y mata al tocarla: arrancá lejos y corré." },
      "Lo mismo que antes, con fuego de sombras.", "Guardá curación para las olas y para la singularidad.", "Lejos del jefe antes de la singularidad, sin esperar a último momento."),
    W("Shadow phase", { "The shift", "Near half health three waves knock everyone back: watch what's behind you." }, { "Voids", "The mark now leaves a void that pulls and kills on touch: right on the edge." }, { "Singularity", "A Singularity pulls everyone in and kills on touch: start far away and run." },
      "Same as before, with Umbral Fire.", "Save healing for the waves and the Singularity.", "Be far from her before the Singularity, don't wait until the last moment.") },
})
hyjal("stillwind", "Tracker Stillwind", "stillwind", {
  { { color = "fire" }, { { { "swap" } }, { { "shot" } }, { { "dispel", n = 4, color = "blood" } } },
    W("Con fuego", { "Perforar", "Le arranca casi toda la armadura al tanque: relevo en cada uno." }, { "Disparo múltiple", "Dispara en abanico hacia uno: hacete a un costado. De cerca es más angosto." }, { "Púas", "Varios quedan sangrando mucho: curación directa a cada uno." },
      "Provocá siempre después de perforar.", "Los que sangran primero.", "Un paso al costado alcanza: no corras por toda la plataforma."),
    W("With fire", { "Pierce Armor", "It strips most of the tank's armor: swap on every cast." }, { "Multi-Shot", "He fires a cone at someone: sidestep it. It's narrower up close." }, { "Barbs", "Several players bleed heavily: direct heals on each one." },
      "Always taunt after Pierce Armor.", "Bleeding players first.", "One step to the side is enough: don't run across the platform.") },
  { { color = "ice" }, { { { "leave", who = { 7, 8 }, color = "ice" } }, { { "wind" } }, { { "swap", color = "ice" } } },
    W("Con escarcha", { "Trampas", "Deja trampas de hielo bajo dos jugadores: salí antes de que se armen." }, { "Viento", "El viento empuja hacia el vacío: caminá en contra desde el primer momento." }, { "Se repite", "Cambia de fuego a escarcha cada 45 segundos, más o menos." },
      "Siguen los relevos. Peleen lejos del borde.", "Cuidado con curar parado mientras sopla.", "Nadie cerca del borde cuando arranca el viento: caerse es morir."),
    W("With frost", { "Traps", "He drops ice traps under two players: step off before they arm." }, { "Wind", "Howling Wind pushes you off the platform: walk against it from the start." }, { "It repeats", "He switches between fire and frost about every 45 seconds." },
      "Keep swapping. Fight away from the edge.", "Careful with standing casts while it blows.", "Nobody near the edge when the wind starts: falling is death.") },
})
hyjal("council", "Council of Thorns", "council", {
  { { mt = { 150, 54 }, ot = { 556, 54 }, at = { [3] = { 286, 36 }, [5] = { 420, 36 }, [6] = { 262, 180 }, [9] = { 444, 180 } }, roles = { [3] = "T", [5] = "T" }, bosses = { { "Mave", 150, 128, "nature", 76 }, { "Baelin", 286, 104, "fire", 76 }, { "Starsong", 420, 104, "light", 76 }, { "Sendariel", 556, 128, "arcane", 76 } } }, { { { "kick", who = { 1 }, color = "nature" } }, { { "adds", n = 6 } }, { { "dispel", n = 7 } } },
    W("Los cuatro a la vez", { "Cortar a Mave", "Mave cura a todos con un hechizo corto: hay que cortarlo siempre, cada vez." }, { "Antárboles", "Sendariel llama antárboles: que no lleguen a los sanadores." }, { "Enjambre", "Veneno a media banda: limpialo rápido." },
      "Uno por jefe y separados: cada uno tiene un aura de 20 metros. Baelin, detrás de una columna.", "Sacale el fuego lunar a su tanque al instante. Después, el enjambre.", "Comparten la vida. No le pegues al que tiene piel de corteza."),
    W("All four at once", { "Kick Mave", "Mave heals everyone with a short cast: interrupt it every single time." }, { "Treants", "Sendariel calls Treants: don't let them reach the healers." }, { "Swarm", "Poison on half the raid: clean it fast." },
      "One per boss and apart: each has a 20-yard aura. Baelin goes behind a pillar.", "Moonfire off Starsong's tank instantly. Then the swarm.", "They share health. Don't hit whoever has Barkskin up.") },
  { { mt = { 150, 54 }, ot = { 556, 54 }, at = { [3] = { 286, 36 }, [5] = { 420, 36 }, [6] = { 262, 180 }, [9] = { 444, 180 } }, roles = { [3] = "T", [5] = "T" }, bosses = { { "Baelin", 286, 104, "fire", 76 }, { "Mave", 150, 128, "nature", 76 }, { "Starsong", 420, 104, "light", 76 }, { "Sendariel", 556, 128, "arcane", 76 } } }, { { { "kick", who = { 8 }, color = "fire" } }, { { "leave", who = { 5 }, color = "light" } }, { { "leave", who = { 7, 8 }, color = "ice" } } },
    W("Qué hace cada uno", { "Baelin", "La columna tapa su rugido. Un cazador le saca la furia con disparo tranquilizante." }, { "Lady Starsong", "Su fuego lunar deja una zona en el piso: el tanque sale de ahí." }, { "Sendariel", "Tira un huracán en el piso: salí de la zona." },
      "Mave es para un guerrero, por los cortes. El de Starsong necesita sanador propio.", "Un sanador fijo por tanque y el resto a la banda.", "Repartan antes: quién corta a Mave y quién tranquiliza a Baelin."),
    W("What each one does", { "Baelin", "The pillar blocks his roar. A hunter removes his fury with Tranquilizing Shot." }, { "Lady Starsong", "Her Moonfire leaves a zone on the floor: the tank steps out." }, { "Sendariel", "She drops a Hurricane on the floor: leave the zone." },
      "Mave suits a warrior, for the interrupts. Starsong's tank needs their own healer.", "One fixed healer per tank, the rest on the raid.", "Agree beforehand: who kicks Mave and who tranqs Baelin.") },
})
hyjal("wildking", "The Wild King", "wildking", {
  { { color = "stone", shaman = true }, { { { "swap" } }, { { "wave", color = "shadow" } }, { { "dispel", n = 5 } } },
    W("Cambia de forma", { "Desgarro", "Desgarra al tanque y le corta la curación a la mitad: relevo en cada uno." }, { "Cuervo y lagarto", "De cuervo, asusta. De lagarto, embiste y aturde a los de cerca: alejate." }, { "Araña", "De araña envenena a cinco y envuelve en capullos: limpiá y rompé." },
      "Provocá después de cada desgarro. Cambia de forma cada 30 segundos.", "Veneno afuera. Tótem de tremor para el chillido.", "Capullos primero. Mirá en qué forma está antes de acercarte."),
    W("He shifts form", { "Laceration", "Dire Laceration halves the tank's healing: swap on every one." }, { "Raven and lizard", "As a raven he fears. As a lizard he charges and stuns whoever is near: move away." }, { "Spider", "As a spider he poisons five players and wraps others: cleanse and break them out." },
      "Taunt after every Laceration. He changes form every 30 seconds.", "Poison off. Tremor Totem for the screech.", "Cocoons first. Check his form before getting close.") },
  { { color = "nature", shaman = true }, { { { "wave", n = 2, color = "nature" } }, { { "kite", color = "nature", text = { es = "Espíritu", en = "Spirit" } } }, { { "drag", color = "nature" } } },
    W("85, 65 y 45 %", { "85 %: sueño", "Daño a toda la banda por un rato: vida llena antes de llegar al 85 %." }, { "65 %: espíritus", "Los espíritus persiguen a uno y explotan si llegan: paseá el tuyo cruzando al jefe." }, { "45 %: salvaje", "Los charcos te lastiman y lo curan a él: no dejes ninguno pisado." },
      "Movelo fuera de los charcos: ahí se cura.", "Guardá maná para el 45 %: es el tramo más largo de curación.", "Espíritu tuyo, problema tuyo. Los enfriamientos, para después del 45 %."),
    W("85, 65 and 45%", { "85%: Dreamfall", "Damage on the whole raid for a while: be full before 85%." }, { "65%: spirits", "Spirits chase someone and explode on contact: kite yours through the boss." }, { "45%: Wild Form", "The pools hurt you and heal him: don't stand in any." },
      "Move him out of the pools: they heal him.", "Save mana for 45%: it's the longest healing stretch.", "Your spirit, your problem. Cooldowns after 45%.") },
})
hyjal("nythus", "Nythus the Dreambound", "nythus", {
  { { color = "nature" }, { { { "swap", color = "nature" } }, { { "trapped", n = 5, color = "nature" } }, { { "spread", color = "nature" } } },
    W("Todo el combate", { "Aliento", "Aliento de frente, larguísimo: relevo cada dos marcas, como mucho." }, { "Zarzas", "Cinco atrapados: rompé las zarzas antes de que terminen o mueren." }, { "Rayo", "El rayo va al más lejano y salta a los de al lado: separados." },
      "Siempre de espaldas a la banda.", "El daño a todos no para nunca: cuidá el maná desde el principio.", "Zarzas antes que el jefe. Uno a distancia se queda más lejos para atraer el rayo."),
    W("The whole fight", { "Breath", "A very long frontal breath: swap every two stacks at most." }, { "Brambles", "Five trapped players: break the brambles before the cast ends or they die." }, { "Lightning", "It hits the farthest player and chains to whoever is near: spread out." },
      "Always facing away from the raid.", "Raid damage never stops: pace your mana from the start.", "Brambles before the boss. One ranged stays farther out to bait the lightning.") },
  { { color = "nature" }, { { { "wave", color = "light" } }, { { "burn" } }, { { "trapped", n = 5, color = "nature" } } },
    W("El sueño y el 10 %", { "Sueño inestable", "En el sueño el maná vuelve solo y todo sale más rápido: gastá sin miedo." }, { "Despierta", "Al despertar queda aturdido 10 segundos y recibe el doble: todo ahí." }, { "Termina al 10 %", "Se rinde al 10 %. Hasta ahí, las zarzas siguen siendo lo primero." },
      "Aprovechá el aturdimiento para limpiar marcas.", "Durante el sueño, curá con los hechizos caros.", "Enfriamientos guardados para cuando despierta."),
    W("The dream and 10%", { "Unstable Dream", "In the dream your mana pours back and everything is faster: spend freely." }, { "Waking", "When he wakes he is stunned for 10 seconds and takes double damage: burn." }, { "Ends at 10%", "He gives up at 10%. Until then, brambles still come first." },
      "Use the stun to let your stacks drop.", "During the dream, use your expensive heals.", "Save cooldowns for the moment he wakes.") },
})
