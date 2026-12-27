-- Datos inventados para la banda inventada: lo que en el juego dejan la app (Plans.lua) y la red de addons.
-- Todos los personajes son «Nombre Apellido», como en WoW Forever.
local E, fase = ...
local W, now = E.world, E.world.now
local function p(i) return W.roster[i] end
if fase == "combate" then -- tres noches inventadas contra Onyxia
  local fights, tot = {}, {}
  for k = 1, 5 do
    local kill = k == 1 or k == 4
    local sec = kill and 380 + k * 12 or 140 + k * 20
    local step, d, h = math.ceil(sec / 60), {}, {}
    for i = 1, math.ceil(sec / step) do
      local t = i * step / sec
      d[i] = math.floor(9000 * math.min(1, i / 4) * (t > .35 and t < .6 and .55 or 1) * (1 + .22 * math.sin(i * 1.7 + k)) * (t > .85 and 1.2 or 1)); h[i] = math.floor(3200 * (1 + .5 * math.sin(i * .9 + k)) * (t > .6 and 1.5 or 1))
    end
    local f = { ("%d;1084;Onyxia;Guarida de Onyxia;40;%d;%d;1;%d;%s;%s"):format(now - (k > 2 and 7 * 86400 or 0) - k * 900, sec, kill and 1 or 0, step, table.concat(d, ","), table.concat(h, ",")) }
    for i, m in ipairs(W.roster) do if not m.offline then
      local r = i <= 2 and "t" or (m.class == "PRIEST" or m.class == "DRUID") and "h" or "d"
      local out, act, avo = 55 + (i * 17 + k * 7) % 46, 70 + (i * 11 + k * 5) % 31, 100 - (i * 23 + k * 31) % 90
      local dead = (i + k * 3) % 7 == 0
      local sur = dead and 40 + (i * 9) % 45 or 100
      local w = r == "d" and { 50, 20, 15, 15 } or r == "h" and { 50, 15, 15, 20 } or { 0, 35, 30, 35 }
      local sc = math.floor((out * w[1] + act * w[2] + avo * w[3] + sur * w[4]) / 100 + 0.5)
      f[#f + 1] = ("%s;%s;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d;%d"):format(m.name, r, (r == "h" and 4 or out * 6) * sec, (r == "h" and out * 5 or 3) * sec, r == "t" and sec * 400 or sec * 35, (100 - avo) * 90,
        dead and 1 or 0, math.floor(sec * sur / 100), math.floor(sec * sur * act / 10000), i % 9 == 0 and 2 or 0, r == "h" and k or 0, sc, r == "t" and -1 or out, act, avo, sur)
      local t = tot[m.name] or { m.name, r, 0, 0, 0, 0, 0, 0, 0 }; tot[m.name] = t
      t[3] = t[3] + 1; t[4] = t[4] + (kill and 1 or 0)
      for n, v in ipairs({ sc, out, act, avo, sur }) do t[4 + n] = t[4 + n] + v end
    end end
    fights[k] = f
  end
  local players = {}
  for _, t in pairs(tot) do
    for n = 5, 9 do t[n] = math.floor(t[n] / t[3] + 0.5) end
    if t[2] == "t" then t[6] = -1 end
    players[#players + 1] = table.concat(t, ";")
  end
  RebirthTrackCombat = { v = 1, players = players, fights = fights }
elseif fase == "app" then
  for id, x in pairs({ [13510] = { "Frasco de los titanes", "inv_potion_62", 1 }, [13511] = { "Frasco de sabiduría destilada", "inv_potion_97", 1 }, [13444] = { "Poción de maná sublime", "inv_potion_76", 1 }, [13446] = { "Poción de sanación sublime", "inv_potion_54", 1 },
    [13452] = { "Elixir de la mangosta", "inv_potion_32", 1 }, [12360] = { "Barra de arcanita", "inv_misc_stonetablet_05", 2 }, [13468] = { "Loto negro", "inv_misc_herb_blacklotus", 2 }, [14047] = { "Paño rúnico", "inv_fabric_purplefire_01", 1 }, [12359] = { "Barra de torio", "inv_ingot_07", 1 },
    [12363] = { "Cristal arcano", "inv_misc_gem_sapphire_02", 2 }, [13463] = { "Hojasueño", "inv_misc_herb_dreamfoil", 1 }, [13464] = { "Sansam dorado", "inv_misc_herb_sansamroot", 1 }, [13465] = { "Salviargenta de montaña", "inv_misc_herb_mountainsilversage", 1 },
    [13466] = { "Flor de peste", "inv_misc_herb_plaguebloom", 1 }, [13467] = { "Copo de hielo", "inv_misc_herb_icecap", 1 }, [8846] = { "Gromsanguina", "inv_misc_herb_14", 1 }, [2770] = { "Mena de cobre", "inv_ore_copper_01", 1 }, [18422] = { "Cabeza de Onyxia", "inv_misc_head_dragon_01", 4 } }) do
    if not E.items[id] then E.items[id] = { x[1], x[2], x[3], 60, "" } end
  end
  local gw, lh, cp = {}, {}, {}
  for i, m in ipairs(W.roster) do
    local a = 9 - (i * 7) % 6
    gw[i] = ("gw1;%s;%s;%d;9;@%s;%s"):format(m.name, i == 33 and p(1).name or i == 27 and p(8).name or "", a, m.first:lower(), ({ "Herrería 300", "Alquimia 300", "Sastrería 285", "Ingeniería 300", "" })[i % 5 + 1])
    cp[i] = ("%s;%s;%d;%d;%d"):format((m.name:gsub(" ", "-")), i % 6 == 0 and "recruit" or "knight", a, i % 3, i % 2)
  end
  local it = { 18205, 18422, 18813, 17078, 16939, 16963, 18423, 16921, 17064, 17107, 18404, 16908 }
  for i = 1, 30 do
    local k = (i * 5) % 22 + 1
    lh[i] = ("lh1;%s;%d;%s;%d/5;consejo;%d;%d"):format(p(k).name, it[i % #it + 1], ({ "BiS", "Mejora menor", "BiS" })[i % 3 + 1], 3 + i % 3, now - i * 86400 * 1.7, i % 4 == 0 and 0 or 1)
  end
  RebirthTrackGuildWeb = { at = now, members = { forever = gw } }
  RebirthTrackLootHistory = { at = now, forever = lh }
  RebirthTrackCouncil = { at = now, ranks = { 0, 1 }, players = { forever = cp } }
  local spec = { WARRIOR = "fury", PRIEST = "holy", MAGE = "fire", WARLOCK = "destruction", HUNTER = "marksmanship", ROGUE = "combat", DRUID = "restoration", PALADIN = "retribution", SHAMAN = "restoration" }
  local function ev(id, name, inst, days, n)
    local t, h, d, who, yt, sid = 0, 0, 0, {}, {}, {}
    for i = 1, n do
      local m = p(i); local r, s = "d", spec[m.class]
      if m.role == "TANK" then r, s = "t", "protection" elseif m.role == "HEALER" then r = "h" end
      if r == "t" then t = t + 1 elseif r == "h" then h = h + 1 else d = d + 1 end
      who[i] = (m.name:gsub(" ", "_")) .. ":" .. r .. ":" .. s .. ":" .. (i <= 24 and "k" or i <= 32 and "m" or "b"); yt[i] = i % 13 == 0 and "l" or i % 11 == 0 and "t" or "y"; sid[i] = 100 + i
    end
    return ("ev1;%d;%d;%d;o;%s;%s;3/8/29;%d/%d/%d;%s;%s;%s;%s"):format(id, now - 50, now + days * 86400, name, inst, t, h, d, table.concat(who, ","), table.concat(yt), n > 30 and (p(39).name:gsub(" ", "_")) or "", table.concat(sid, ","))
  end
  RebirthTrackEvents = { at = now, discord = "https://discord.com/channels/1/2", lines = { forever = { ev(71, "Onyxia del jueves", "Guarida de Onyxia", .02, 36), ev(72, "The Barrow Deeps", "The Barrow Deeps", 3, 21), ev(73, "Cumbre Hyjal", "Cumbre Hyjal", 6, 9) } } }
  RebirthTrackCatalog = { at = now, games = { forever = { recipes = { alchemy = {
    "17635;13510;1;5;300;300,315,322,330;inv_potion_62;Frasco de los titanes;8846:30,13423:10,13468:1,8925:1;;dropAt:General Drakkisath:Cumbre de Roca Negra:",
    "17636;13511;1;5;300;300,315,322,330;inv_potion_97;Frasco de sabiduría destilada;13463:30,13467:10,13468:1,8925:1;;dropAt:Balnazzar:Stratholme:",
    "17187;12360;1;3;275;275,275,282,290;inv_misc_stonetablet_05;Transmutar: arcanita;12359:1,12363:1;;vendorAt:Alquimista Pestlezugg:Gadgetzan:",
    "17580;13444;1;2;295;295,310,317,325;inv_potion_76;Poción de maná sublime;13463:3,13467:2,8925:1;;vendorAt:Ulthir:Darnassus:",
    "17556;13446;1;2;275;275,290,297,305;inv_potion_54;Poción de sanación sublime;13464:2,13465:1,8925:1;;trainer:::5000",
    "17571;13452;1;2;280;280,295,302,310;inv_potion_32;Elixir de la mangosta;13465:2,13466:2,8925:1;;dropAt:Celador de Jadefuego:Frondavil:" } },
    items = { [8846] = "Gromsanguina;inv_misc_herb_14;1", [13423] = "Escama de piedra;inv_misc_monsterscales_16;1", [13468] = "Loto negro;inv_misc_herb_blacklotus;2", [8925] = "Vial de cristal;inv_drink_06;1", [13463] = "Hojasueño;inv_misc_herb_dreamfoil;1", [13467] = "Copo de hielo;inv_misc_herb_icecap;1", [12359] = "Barra de torio;inv_ingot_07;1", [12363] = "Cristal arcano;inv_misc_gem_sapphire_02;2", [13464] = "Sansam dorado;inv_misc_herb_sansamroot;1", [13465] = "Salviargenta de montaña;inv_misc_herb_mountainsilversage;1", [13466] = "Flor de peste;inv_misc_herb_plaguebloom;1" } } } }
  local c = { { id = -1, slots = 28, main = true, items = {} }, { id = 5, slots = 16, name = "Mochila de piel de Onyxia", icon = "Interface\\Icons\\INV_Misc_Bag_22", items = {} }, { id = 6, slots = 14, name = "Bolsa de runas", icon = "Interface\\Icons\\INV_Misc_Bag_EnchantedRunecloth", items = {} } }
  for i, id in ipairs({ 13510, 13511, 13444, 13446, 13452, 12360, 13468, 14047, 12359, 12363, 18205, 18422 }) do c[1].items[i] = { id = id, n = ({ 1, 4, 20, 20, 12, 3, 5, 200, 40, 6, 1, 1 })[i], q = i > 10 and 4 or 1 } end
  for i, id in ipairs({ 13463, 13464, 13465, 13466, 13467 }) do c[2].items[i] = { id = id, n = 10 + i * 2, q = 1 } end
  RebirthTrackBank = { v = 2, at = now - 5400, bagSlots = 4, containers = c }
  return
end
-- fase «red»: lo que llega de los demás
local ns = NS
local S = ns.shared
S.put("bn", "Guarida de Onyxia|Onyxia", "FASE 1\nTanque: " .. p(1).name .. " de espaldas al muro norte\nSanadores de tanque: " .. p(3).name .. ", " .. p(8).name .. "\nFASE 2\nSepararse. Crías: " .. p(2).name .. " y " .. p(9).name .. "\nAliento profundo: salir de la línea del cuerpo\nFASE 3\nTótem de tremor: " .. p(10).name .. "\nNadie pega hasta que " .. p(1).name .. " tenga el jefe")
S.put("rs", "71|" .. p(1).guid, "18205,18813"); S.put("rs", "71|" .. p(7).guid, "18205"); S.put("rs", "71|" .. p(6).guid, "18422")
local gl = { { "j", 34, "" }, { "p", 6, "Miembro → Caballero" }, { "v", 21, "60" }, { "l", 40, "" }, { "n", 27, "Alt de " .. p(8).name }, { "j", 38, "" }, { "d", 12, "Caballero → Miembro" }, { "k", 33, "" } }
for i, x in ipairs(gl) do S.put("gl", "k" .. i, table.concat({ x[1], p(x[2]).name, x[3], p(5).name }, "\t"), { force = true }) end
S.put("pr", "3", "2\t14\t60", { force = true }); S.put("pr", "inactive", "14", { force = true })
for i = 1, 40 do if i % 6 ~= 0 then S.put("gm", p(i).name, (now - (i * 37 % 90 + 6) * 86400) .. "\t" .. p(1).name, { force = true }) end end
for i, m in ipairs(W.roster) do if i ~= 5 and i <= 32 then
  E.fire("CHAT_MSG_ADDON", "RTK1", ("R;%d,%d,%d,%d,%d,%d,%s"):format(i % 7 == 0 and 0 or 1, i % 5 == 0 and 0 or 1, i % 3, 4 + i % 3, i % 9 == 0 and 2 or 0, i % 11 == 0 and 38 or 100 - i, i % 8 == 0 and "n" or "y"), "RAID", m.name) end end
do
  local l = { "RTP1;ab12;" .. p(5).name .. ";;Orco;Warlock;pve;1", "P;alchemy;Alquimia", "S;alchemy;1;60;65;2330;Poción de sanación menor", "S;alchemy;60;140;85;2337;Poción de sanación inferior", "S;alchemy;140;225;90;3447;Poción de sanación", "S;alchemy;225;300;95;17556;Poción de sanación sublime",
    "M;alchemy;13464;190;Sansam dorado", "M;alchemy;13465;95;Salviargenta de montaña", "B;0;Aflicción", "B;1;Demonología", "B;2;Destrucción", "T;2;1;2;5;5;Cataclismo", "T;2;2;2;5;5;Maldición de las Sombras", "T;1;1;2;5;5;Intelecto demoníaco", "L;Aventura;2;3;Descanso profundo", "N;Brujo de destrucción para banda" }
  l[#l + 1] = "Z;" .. ns.planCrc32(table.concat(l, "\n"))
  RebirthTrackPlans = { at = now, plans = { table.concat(l, "\n") } }; pcall(ns.planRefresh)
end
local D = RebirthTrackDB.data or {}; RebirthTrackDB.data = D
local profs = { { "Alquimia", "17635,17636,17187,17580,17556,17571" }, { "Alquimia", "17187,17580,17556" }, { "Herrería", "" }, { "Sastrería", "" }, { "Alquimia", "17556,17571" }, { "Encantamiento", "" }, { "Ingeniería", "" } }
for i, x in ipairs(profs) do
  local m = p(i + 1); local g, who = m.guid, "@" .. m.name .. ";"
  D[g] = D[g] or {}
  D[g].p1 = who .. "p1;" .. g .. ";" .. now .. ";" .. m.first .. ";" .. m.surname .. ";us;18;" .. m.class .. ";Orc;60;Horde;Rebirth Knights"
  D[g].sk1 = who .. "sk1;" .. g .. ";" .. now .. ";" .. x[1] .. "=" .. (300 - i * 4) .. "/300,Herboristería=300/300,Cocina=" .. (150 + i * 20) .. "/300"
  D[g]["r1:" .. x[1]] = who .. "r1;" .. g .. ";" .. now .. ";" .. x[1] .. ";" .. (300 - i * 4) .. ";300;" .. x[2]:gsub("(%d+)", "s%1")
  if x[1] == "Alquimia" then D[g]["cd1:Alquimia"] = who .. "cd1;" .. g .. ";" .. now .. ";Alquimia;s17187=" .. (now + i * 40000) end
end
local z = { { 1, 1411, .502, .684, "Durotar", 60 }, { 3, 1454, .54, .62, "Orgrimmar", 20 }, { 6, 1448, .31, .45, "Frondavil", 45 }, { 7, 1452, .60, .38, "Cuna del Invierno", 90 }, { 10, 1423, .39, .87, "Tierras de la Peste del Este", 12 } }
for _, x in ipairs(z) do local m = p(x[1]); D[m.guid] = D[m.guid] or {}; D[m.guid].pos1 = "@" .. m.name .. ";pos1;" .. m.guid .. ";" .. (now - x[6]) .. ";" .. x[2] .. ";" .. x[3] .. ";" .. x[4] .. ";1414;0.5;0.5;" .. x[5] .. ";0;Kalimdor"; D[m.guid].p1 = D[m.guid].p1 or ("@" .. m.name .. ";p1;" .. m.guid .. ";" .. now .. ";" .. m.first .. ";" .. m.surname .. ";us;18;" .. m.class .. ";Orc;60;Horde;Rebirth Knights") end
RebirthTrackDB.requests = { lines = {
  a1 = "rq1;a1;" .. p(5).name .. "-;" .. (now - 7200) .. ";" .. (now - 7200) .. ";g;" .. p(5).name .. "-;0;Frasco de los titanes;13468:1,8846:30",
  a2 = "rq1;a2;" .. p(2).name .. "-;" .. (now - 9000) .. ";" .. (now - 9000) .. ";p;" .. p(2).name .. "-;0;Transmutar arcanita;12363:4,12359:4",
  a3 = "rq1;a3;" .. p(7).name .. "-;" .. (now - 90000) .. ";" .. (now - 9000) .. ";g;" .. p(5).name .. "-;0;Elixir de la mangosta;13465:20,13466:20" } }
local L = E.link
RebirthTrackDB.rollsLog = {
  { k = "roll", link = L(18423), item = 18423, at = now - 900, done = true, win = p(1).name, ch = { { w = p(1).name, n = 94, lo = 1, hi = 100 }, { w = p(9).name, n = 61, lo = 1, hi = 100 }, { w = p(2).name, n = 12, lo = 1, hi = 100 } } },
  { k = "loot", link = L(17064), item = 17064, at = now - 500, done = true, win = p(7).name, ch = { { w = p(7).name, c = "need", n = 77 }, { w = p(6).name, c = "need", n = 40 }, { w = p(4).name, c = "greed", n = 90 }, { w = p(3).name, c = "pass" } } },
  { k = "roll", link = L(18813), item = 18813, at = now - 60, ch = { { w = p(4).name, n = 88, lo = 1, hi = 100 }, { w = p(3).name, n = 52, lo = 1, hi = 100 }, { w = p(8).name, n = 7, lo = 1, hi = 100 } } } }
-- Consejo: ítems en las bolsas del botín maestro y lo que respondió la banda.
function NS_CONSEJO()
  local C = ns._council
  local s = C.openSession(); C.setCouncil(s, { p(1).name, p(3).name, p(8).name })
  local _, n = C.addItems({ { item = "item:18205" }, { item = "item:18813" }, { item = "item:18422" }, { item = "item:17078" } })
  s = C.current(); C.ask(s, { n[1], n[2] })
  local r = { { 7, "bis", 7, 18404, "Es mi BiS hasta Naxx" }, { 1, "bis", 5, 18404, "Reemplaza mi peor pieza" }, { 2, "upgrade", 3, 17107, "" }, { 6, "upgrade", 2, 17107, "" }, { 4, "pass", 0, 0, "" }, { 3, "pass", 0, 0, "" } }
  for _, x in ipairs(r) do C.onMessage("RTLC", ("R;%s;%d;%s;%s;%d;%s;%s"):format(s.sid, n[1], p(x[1]).name, x[2], x[3], x[4] > 0 and "item:" .. x[4] or "", x[5]), "RAID", p(x[1]).name) end
  return s, n
end
