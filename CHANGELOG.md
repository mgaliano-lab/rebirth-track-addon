# Changelog

Formato obligatorio (lo valida `scripts/changelog-check.sh` en CI): una sección por versión, de la
más nueva a la más vieja, titulada `## [X.Y.Z] - AAAA-MM-DD`, con dos partes y al menos un ítem en
cada una:

- `### Para todos`: lo que se anuncia en el canal de novedades de Discord y va como notas del
  archivo en CurseForge. Para jugadores, sin tecnicismos.
- `### Técnico`: el detalle real del cambio, para quien mantiene el código. Va, junto con lo de
  arriba, en las notas del GitHub Release.

Al taggear `vX.Y.Z` la versión tiene que estar arriba de todo y coincidir con `## Version:` de los
`.toc`. La 0.2.0 es el inicio de este changelog: resume todo lo que hace el addon hasta ahí. Lo
anterior está en [docs/CHANGELOG-anterior.md](docs/CHANGELOG-anterior.md).

## [0.35.6] - 2026-12-31

### Para todos

- **BiS al día con wowtbc.gg (31/12)**: cambian tres mejores ítems de la lista de T1:
  - Paladín Sagrado, piernas: Kilt of Eternal Devotion.
  - Chamán Restauración, cabeza: Circlet of Preserved Moments.
  - Chamán Restauración, mano izquierda: Despair's End.
- **Alternativas reordenadas** para sacerdote Disciplina y Sagrado, druida Restauración y chamán Restauración.
- El «BiS para…» del botín y de las profesiones acompaña esos cambios, y se actualizan los precios de los materiales.

### Técnico

- `BisData`, `TbcData`, `LootTablesData` y `ProfessionsData` regenerados con `raidtrack/scripts/gen-*.mjs` (cliente 1.60.1.71619).

## [0.35.5] - 2026-12-31

### Para todos

- **Si dejás una profesión, dejás de figurar**: en segundos sale de «Profesiones de la guild» para todos, con sus recetas
  y cooldowns. Los que la habían dejado antes y seguían apareciendo se corrigen solos.
- **Si la volvés a aprender, arrancás de cero**: ya no reaparecen las recetas de antes.
- **Nadie se queda con datos viejos**: al entrar, cada addon avisa qué tan al día está lo de tus personajes y, al que le
  falta algo, se le manda. Antes, si cambiabas de profesión sin nadie conectado, el resto podía no enterarse.
- Cambiar el idioma del juego ya no hace contar dos veces la misma receta.

### Técnico

- `Collect.lua`: al faltar una profesión en dos lecturas separadas por 10 s, `r1` y `cd1` se anotan vacíos con la hora de
  ahora y viajan por RTK1 (le ganan a lo viejo también en el sitio). `sk1` vacío si dejó todas (Forever). Gancho a `AbandonSkill`.
- Con un encabezado plegado solo se conserva lo que estaba en ese encabezado (`skillHeads`), no todo lo que falta.
- El Salero en la bolsa y la ventana todavía abierta ya no reviven la profesión.
- Mensajes nuevos `p` (hora de lo último de p1, sk1, r1 y cd1) y `q` (pedido de lo que falta); los addons anteriores los ignoran.
- `Professions.lua`: para quien tiene un addon anterior, no cuenta un `r1` de antes de su `sk1` que no está en él.

## [0.35.4] - 2026-12-28

### Para todos

- **El botín maestro ya no figura como dueño de lo que repartió**: si le da un ítem a alguien desde la ventana de botín
  o por intercambio, sin tocar «Adjudicar», el consejo lo anota solo a nombre de quien lo recibió.
- **Si era para uno y se lo dio a otro**, queda quien lo recibió.
- **Las entregas valen toda la noche**: antes se perdían las hechas más de 2 horas después de levantar el ítem.
- En WoW Forever, la entrega queda con nombre y apellido.

### Técnico

- `Collect.lua` avisa a `Council.lua` (`ns.councilTraded`, `ns.councilLooted`): sale un `la1` (`trade` o `ml`) y su `lg1`.
- `ld1`: ventana de 8 h; comparación por nombre de pila (en Forever el que recibía nunca lo anotaba); se conserva lo
  que había en el intercambio si el juego vacía las casillas justo antes de avisar que se completó.

## [0.35.3] - 2026-12-27

### Para todos

- **BiS al día con wowtbc.gg (27/12)**: cambió el mejor ítem en 12 lugares, casi todos en la lista de T1: guerrero
  Protección y Furia, paladín Protección, Reprensión y Shockadin, y mago Escarcha. También se ajustaron alternativas.
- **Talentos y hechizos con los valores del último parche**: Golpe mortal, Voluntad de hierro (ahora de 3 puntos),
  Enfurecer, Bola de Fuego, Explosión Arcana, venenos, Marca mortal, Juramento de Luz y más.
- **Druida feral**: se suma la build de tanque secundario.
- **Botín de Las Cavernas del Túmulo**: las piezas que figuraban como «Desconocido» ya dicen qué jefe las suelta.
- **Ranking de DPS, profesiones y armado de raid**, también actualizados.

### Técnico

- Datos regenerados con `raidtrack/scripts/gen-*.mjs` (cliente 1.60.1.71619). Varias plantillas en español tenían los
  números atados al orden del inglés anterior: corregidas en `tbc-es.mjs`.

## [0.35.2] - 2026-12-27

### Para todos

- **Arreglado un error en la revisión de la banda**: con un «¿Listos?» en combate, el addon daba error y no revisaba a
  nadie. El juego esconde los beneficios en ese momento: ahora se ve «?» en comida, frasco, elixires y beneficios, y el
  resto se revisa igual. Tampoco le avisa a nadie que le falta algo que no se pudo ver.

### Técnico

- `Raid.lua`: `auras` devuelve nil si `GetBuffDataByIndex` falla o da un valor secreto, y `buffCheck` marca `unknown`.
  Quien no puede leer los suyos responde `N;` en vez de `R;`: los addons anteriores lo ignoran.

## [0.35.1] - 2026-12-23

### Para todos

- **«Mi botín» muestra el nombre de cada ítem**: a veces quedaba un código en vez del nombre. Mientras el juego
  lo trae dice «cargando…» y se completa solo. También en «¡Es tuyo!», Jugadores y Entregas.
- **Ahora se ven todos los ítems**: antes la lista mostraba solo los primeros 10. Usa todo el alto de la ventana y
  el resto se ve con la rueda del mouse.
- **Jugadores y Encuentros, rehechos**: el puntaje en un anillo grande, columnas con los últimos jefes, cada parte
  del puntaje con lo que pesa y los puntos que costó, y pestañas para sus peleas, sus bandas y su botín.
- **Cada pelea, a fondo**: tabla con el ícono de la clase que se ordena tocando los títulos, filtro por rol, todos los
  intentos del jefe a un toque y, con Rebirth Track Uploader 0.7.1, el gráfico de daño y sanación por segundo.
- **Nombre y apellido en todo el addon**: Jugadores, Encuentros, Tiradas, Historial, Eventos, Pedidos y el consejo
  mostraban a veces solo el nombre. También se completan los de las bandas que ya estaban guardadas.
- **«Recibió» ya no repite ítems**: cada uno salía dos veces, una por la tirada y otra por el historial del sitio.

### Técnico

- `Records.lua`: `hero`, `cards`, `tabs`, `columns`, `parts`, `timeline`, `grid` y `entry`; en `UI.lua`, `U.medal`,
  `U.gauge`, `U.wash` y `U.className`. El anillo y el degradé se dibujan con `tools/arte/anillo.mjs`.
- `Perf.lua` lee tres datos nuevos de cada pelea (segundos por tramo, daño y sanación); sin ellos no hay gráfico.
- `U.classOf` también busca la clase en el grupo y en las bandas guardadas: antes solo conocía a los de la guild.
- `ns.ui.fullName(nombre, guid)`: el apellido sale del grupo, la guild, las bandas guardadas y lo que trae la app;
  si hay dos con el mismo nombre y no se sabe cuál es, no se inventa.
- `history()` descuenta de lo que trae el sitio las tiradas que anotó el addon (mismo ítem y jugador, hasta 24 h).
- `GET_ITEM_INFO_RECEIVED` redibuja todas las ventanas de botín, una vez por tanda (antes, solo la mesa del
  consejo); el ítem se pide al llegar (`I`). `openMyLoot` crea las filas según el alto.

## [0.35.0] - 2026-12-23

### Para todos

- **«Mi botín» ya no se abre sola si no querés**: abajo a la derecha tiene el botón «Abrir sola». Si lo
  apagás, los pedidos del consejo te llegan solo por el chat y la abrís vos con `/rt loot` o con el botón
  «Mi botín». Si el que reparte te manda un recordatorio, la ventana para responder se abre igual.

### Técnico

- `Council.lua`: `settings.myLootAuto` (prendido por defecto) corta las dos aperturas automáticas de quien no
  decide: con el primer ítem (`I`) y al pedirse la intención (`P`). Apagado, el chat dice una vez por consejo
  cómo responder. El recordatorio (`W`) y la ventana del consejo de quienes deciden no cambian.

## [0.34.0] - 2026-12-22

### Para todos

- **Una sola ventana**: todo Rebirth Track queda en una ventana con el menú a la izquierda (Banda, Botín,
  Guild y Personaje). Clic derecho en una sección la abre aparte; otro clic derecho la devuelve.
- Cada uno ve lo suyo: el botín maestro y el consejo tienen la mesa, las entregas y las reglas; el resto, su
  botín, las tiradas y el historial.
- **Jugadores**: asistencia, qué recibió cada uno en 8 semanas y qué pidió y fue para otro.
- **Encuentros**: tus bandas, con cada pelea, cuánto duró y quiénes estuvieron.
- **Rendimiento**: con Rebirth Track Uploader 0.7.0 o más nuevo en tu PC, cada jugador tiene su puntaje (daño
  o sanación, tiempo activo, daño evitable y tiempo vivo), dónde pierde puntos y sus últimos jefes. El mérito
  junta asistencia (60 %) y rendimiento (40 %). En Encuentros, tocá una pelea para ver a todos.
- **Entregas**: lo que falta entregar, a quién y cuánto tiempo queda para intercambiarlo.
- **Guía de jefes**: Onyxia, los 9 de Las Cavernas del Túmulo y los 13 de La Cima Hyjal, animados fase por fase,
  con lo que hace cada rol y el enlace al video 3D de wowfguides.com. Se puede escuchar si tu PC tiene una voz en
  tu idioma, y el líder se la puede mostrar a la banda.
- **Plan y guías** juntos: se ve qué es tuyo y qué viene de wowtbc.gg, con los enlaces para copiar.
- **Ajustes** en una sola pantalla.
- En WoW Forever, el consejo ahora muestra el rango, la asistencia y el botín recibido de cada uno.

### Técnico

- `Shell.lua` (ventana única, `ns.shell`), `Bosses.lua`, `Voice.lua`, `Records.lua` (Jugadores, Encuentros y
  Entregas) y `Settings.lua`, nuevos. Los módulos siguen armando su ventana con `U.window`; `WINDOWS` dice en
  qué sección se aloja cada una.
- `BossScenes.lua` arma las animaciones a partir de escenas con nombre (`cone`, `swap`, `spread`…) y
  `BossGuides.lua` trae las 22 guías, con mecánicas contrastadas entre method.gg y mmonerds.com al 2026-12-22
  (Umbrinoth, solo method.gg). De wowfguides.com solo se usa el enlace: sus términos no permiten copiar.
- `Perf.lua` lee `Combat.lua` (`RebirthTrackCombat`, lo escribe la app; viene vacío, igual que `Plans.lua`):
  puntajes, mérito, peleas y las bandas que el addon no anotó. `ns.councilTopAttended` da la vara de asistencia.
- `playerKey` (Council): el sitio manda «Nombre-Apellido» y el juego da «Nombre Apellido-Reino»; no coincidían
  y `RebirthTrackCouncil` quedaba sin efecto en Forever.
- `RebirthTrackDB.sessions[].roster[]` suma `full` (nombre con apellido).
- `RebirthTrack_AddVoice`: para sumar grabaciones de la guía desde otro addon. Sin grabaciones usa la voz del
  sistema, solo si hay una en el idioma del addon. En combate no habla.
- Mensaje de banda `J;<jefe>;<fase>`: abre la guía a los demás.
- `/rt jugadores`, `/rt encuentros`, `/rt entregas`, `/rt jefes`, `/rt ajustes`. `/rt banda` abre Banda.
- Íconos de game-icons.net (CC BY 3.0), con sus autores en Ajustes.
- `tools/emulador`: banda inventada con `EMU_INVENTADO=1`.

## [0.33.0] - 2026-12-22

### Para todos

- **Botín maestro**: lo que levanta el maestro queda a su nombre hasta que lo entrega. Cuando se lo da a
  alguien por intercambio, el addon anota la entrega y en el sitio el ítem pasa a quien lo recibió. Si no
  lo entrega (o pasan las 2 h en que el juego deja intercambiarlo), queda en el maestro.

### Técnico

- `Collect.lua`: con botín maestro, cada `lt1` del maestro queda pendiente (`RebirthTrackDB.mlPending`,
  2 h). El intercambio se lee mientras está abierto (`TRADE_SHOW`, `TRADE_*_ITEM_CHANGED`,
  `TRADE_ACCEPT_UPDATE`) y al «Intercambio completado» sale `ld1` (dador;receptor;instancia;ítem), con
  dueño = GUID del receptor. Lo anotan los dos lados y viaja por el canal como el botín (`RELAY`).
  Un intercambio cancelado o un ítem ya entregado no anota nada.

## [0.32.0] - 2026-12-22

### Para todos

- **Armado de raid** (`/rt armado`, nueva vista en el botón TBC): muestra tu grupo o banda de verdad, grupo
  por grupo, y qué buffs y debuffs tienen: cuántos dan cada uno, cuáles faltan y en qué grupo están los que
  solo alcanzan a su grupo (auras, tótems, Pacto de sangre…). Tu spec es la elegida arriba; la de los demás
  se elige tocando su nombre y queda guardada. Mientras no tengan spec elegida, cuenta lo que da toda su
  clase y lo que depende de la spec aparece como «puede ser». Se actualiza sola cuando alguien entra o
  sale, y el enlace a la web abre el mismo armado para compartirlo.
- **Compartir en el chat**: Mayús+clic en cualquier cosa de TBC y del BiS la enlaza en el chat, como en el
  juego: ítems del BiS, consumibles, botín, lo que fabrica cada receta (o la receta, si es un
  encantamiento), talentos, hechizos de la rotación, buffs del armado y misiones de la sintonización.
- **Profesiones**: abren con «Todas las categorías», con el nombre de cada categoría arriba de sus recetas.
- **Ya no pide vincular después de actualizar**: el addon recuerda que el personaje estaba vinculado
  mientras la app vuelve a escribir la lista.
- El menú del botón TBC es más bajo y ya no tapa los botones de abajo de la ventana.

### Técnico

- `RaidCompData.lua` (nuevo, en `RebirthTrack.toc` y `_Camelot.toc`), generado por
  `raidtrack/scripts/gen-raid-comp.mjs --lua`; trae `specs` en el orden del enlace `?c=` de la web.
- `Tbc.lua`: vista `armado` (`drawComp`): `compRoster` (GetRaidRosterInfo por subgrupo o
  player/party1-4), specs guardadas en `RebirthTrackDB.compSpecs`, `compCount` (seguro / puede ser por
  clase), filas de wowtbc agrupadas, `compCode` para el enlace; redibuja con `GROUP_ROSTER_UPDATE`.
- `UI.lua`: `U.share(kind, id, name)` / `U.linkOf` (ítem con `GetItemInfo`, y si no está en caché lo
  enlaza al cargar con `Item:ContinueOnItemLoad`; hechizo con `GetSpellLink`; misión con
  `C_QuestLog.GetTitleForQuestID` o el nombre del paso). `line()` de Tbc.lua lo usa con `row.share` o
  `row.itemID`; las celdas del árbol de talentos y las filas del BiS también.
- `isLinked()` guarda por personaje lo último que dijo la app (`RebirthTrackDB.linked`) y lo usa solo si
  `RebirthTrackLinked` no está (Plans.lua vacío recién instalado).
- Profesiones: `cur.cat = 0` es «todas» (por defecto), y el enlace a la web va sin `&cat=`.
- Alias `/rt armado · raidcomp · comp · banda`. Pruebas: armado (banda, specs con clic, puede ser, buffs de
  grupo, código del enlace, roster que cambia, inglés, solo, sin datos), enlaces al chat de cada vista,
  «todas las categorías» y el vínculo recordado.

## [0.31.0] - 2026-12-22

### Para todos

- **Profesiones de WoW Forever** (`/rt oficios`): nueva pestaña en la ventana de TBC con todas las
  recetas de las 8 profesiones, por categoría. Cada receta muestra sus niveles con los colores del juego,
  los materiales, qué hace (los encantamientos), qué hace falta (yunque, herramientas), cómo se aprende
  (entrenador o receta y a quién se compra), el costo aproximado y si es nueva de Forever o BiS de tu spec.
- Con tu nivel en esa profesión, las recetas llevan su color y podés ver solo las que todavía te suben.
- Las pestañas de la ventana de TBC ahora son íconos (con siete, los nombres no entraban): el nombre
  aparece al pasar el mouse.

### Técnico

- `ProfessionsData.lua` (`ns.PROFESSIONS`), generado por `raidtrack/scripts/gen-professions.mjs` desde
  wowtbc + tablas del cliente en esMX; los pares en/es que se repiten van una vez en una tabla `P`.
- `Tbc.lua`: vista `profesiones` (`drawProf`) con pools `profBtn`, `profCatBtn`, `profCat`, `profUp`;
  `skillColor`, `recipeCost` (nil si falta precio o cantidad) y `money` (con íconos de moneda).
  Cambiar de profesión vuelve a su primera categoría.
- `Milestones.lua`: `ns.myProfessionRanks()` devuelve el nivel por línea de habilidad.
- `/rt oficios`, `oficio`, `guiaprof`, `crafting`, `profguide`. `/rt profesiones` sigue siendo la de la guild.
- Pruebas: bloque «Profesiones OK» (las 2173 recetas en los dos idiomas con su tooltip, filtro por
  nivel, BiS, costo y sin datos); el submenú pasa a 7 vistas.

## [0.30.0] - 2026-12-22

### Para todos

- **Botín de WoW Forever** (`/rt drops`): nueva pestaña en la ventana de TBC con qué suelta cada jefe de
  las 3 raids y las 34 mazmorras, y las recompensas de misión. Con tu spec elegida, cada pieza dice si
  es BiS y en qué fase, y podés ver solo lo de tu lista. Los nombres van en el idioma del addon.
- **Ranking de DPS** (`/rt ranking`): qué specs hacen más daño en Forever según wowtbc, con tu spec
  resaltada.
- **Sintonización de Onyxia** (`/rt sintonizacion`): los pasos para entrar a la Guarida de Onyxia de tu
  facción, que se marcan solos con las misiones que tu personaje ya completó.

### Técnico

- Datos nuevos `LootTablesData.lua` (`ns.LOOT_TABLES`) y `ExtrasData.lua` (`ns.FOREVER_EXTRAS`),
  generados por `raidtrack/scripts/gen-loot-tables.mjs` y `gen-forever-extras.mjs`; se cargan solo en
  los `.toc` de Forever y Camelot.
- `Tbc.lua`: vistas `botin`, `ranking` y `attune` (sin guía de spec; dibujan su propio contenido). La
  sintonización lee `C_QuestLog.IsQuestFlaggedCompleted` y da por hechos los pasos que pide un paso hecho.
- `ns.bisSpecLabel(key)` en `Bis.lua` para el nombre de una spec en el idioma del addon.
- Tests «Botín OK», «Ranking OK» y «Sintonización OK» en `tests/run.lua`.
- `Collect.lua`: al contestar un «E;» se reenvían las tiradas y el botín más nuevos primero (antes salía
  un subconjunto al azar de `pairs` cuando había más que el tope, y el test de reenvío fallaba a veces).

## [0.29.1] - 2026-12-21

### Para todos

- **Arreglo de rendimiento**: al pasar el mouse por un ítem, y sobre todo al compararlo con lo que
  llevás puesto, el addon hacía bajar los FPS. Los tooltips muestran lo mismo que antes.
- **Listas BiS actualizadas** con lo último de wowtbc.gg: cambian 47 piezas BiS, casi todas en T1
  (por ejemplo, Buriza-Do Kyanon para los cazadores y Destructive Bindings en las muñecas de varias
  specs de melé), y en los sacerdotes sanadores el abalorio pasa a ser Burst of Knowledge.

### Técnico

- Cada redibujado del tooltip releía todos los datos compartidos, el historial de botín y los pedidos, y
  recorría las listas de BiS de todas las specs. Ahora hay índices por ítem que se rehacen solo cuando
  cambian los datos (`S.stamp()` en `Shared.lua`, `ns.eventsRev`, `rev` en `Requests.lua`).
- Con `TooltipDataProcessor` ya no se llama a `Show()` desde los ganchos: lo hace el juego al terminar.
- La spec propia se vuelve a mirar al cambiar talentos (o cada minuto), no cada 10 s.
- `BisData.lua` y `TbcData.lua` regenerados desde wowtbc.gg (2026-12-21). `TbcData.lua` con
  `--bis-lua`, para que `bisEs` tenga el nombre en español de todos los ítems de las listas largas.

## [0.29.0] - 2026-12-21

### Para todos

- La lista de BiS (WoW Forever) ahora muestra **lo que llevás puesto**: si ya tenés el BiS, la fila
  sale en verde con «Lo tenés puesto»; si llevás una de las opciones, aparece debajo del BiS que
  reemplaza, con lo que se pierde. También avisa si lo que llevás no está en la lista o si no tenés
  nada en ese lugar.
- Arriba de la lista, un resumen con una barra: cuántas BiS y cuántas opciones llevás.
- Al abrir las opciones de un lugar, la que llevás queda marcada como «Puesto». La lista se
  actualiza sola al cambiar de equipo.
- En español, la fecha de los datos de Talentos y Rotación sale como día/mes/año.

### Técnico

- `Bis.lua`: `wornFor(lista)` cruza `GetInventoryItemLink` con la lista que se ve, por ID. Los anillos
  y los abalorios se asignan al lugar donde mejor calzan. Solo se muestra mirando tu clase.
- `PLAYER_EQUIPMENT_CHANGED` redibuja la ventana si está abierta en el BiS, agrupado a 0,2 s.
- El nombre de una pieza que no está en los datos sale del link del juego, en el idioma del cliente.
- Mirando tu clase, el resumen del set pasa al tooltip de la barra.

## [0.28.0] - 2026-12-21

### Para todos

- En WoW Forever, el botón «BiS» ahora es **«TBC»** y abre un submenú con tres partes: **BiS**,
  **Talentos** y **Rotación**, para cada clase y spec según las guías de wowtbc.
- **Talentos**: la build de raid y la de subir de nivel sobre los tres árboles, con el orden en que
  se ponen los puntos (`/rt talentos`).
- **Rotación**: qué usar y en qué orden, qué cambia en Forever, las habilidades nuevas y los
  consumibles para la raid, con la opción más barata (`/rt rotacion`).
- Al pasar el mouse por un talento, un hechizo o un consumible se ve qué hace. Todo sale en el idioma
  que elegiste en el addon, aunque tu juego esté en otro. Los ítems del BiS también muestran su
  nombre en español, si el juego lo tiene.

### Técnico

- `Tbc.lua` dibuja Talentos y Rotación dentro de la ventana de `Bis.lua` (`ns.tbcTabs`, `tbcCreate`,
  `tbcDraw`), con piezas que se reusan entre specs. `ns.openTbc(vista)` abre o cambia de vista.
- `TbcData.lua` (`ns.TBC`) lo genera `raidtrack/scripts/gen-tbc-guides.mjs --lua`: IDs, nombres y
  textos en español e inglés, y `bisEs` con los nombres en español de los ítems del BiS. Solo lo
  cargan los `.toc` de Forever.
- El tooltip del juego (`SetSpellByID` / `SetItemByID`) se usa solo si `GetLocale()` está en el idioma
  del addon; si no, uno propio. En los talentos de varios rangos siempre es propio, porque el del
  juego muestra el primer rango y no el de la build.
- Cambiar el idioma redibuja la ventana abierta (`ns.tbcLang`). El link de la web pasa a `/tbc/<vista>`.

## [0.27.0] - 2026-12-19

### Para todos

- En WoW Forever, al pasar el mouse por un ítem (en tu personaje con la C, en las bolsas o en un
  link) el tooltip dice al final si está en alguna lista de BiS de tier. Muestra para qué clase y
  spec sirve y en qué tier, con el mismo formato que la lista de opciones: «BiS» si es el mejor, u
  «Opción N» con el % que se pierde. Primero aparece tu spec, después tu clase y después las demás.

### Técnico

- `Bis.lua`: `tooltipLines(id)` recorre las listas de cada spec con `phaseFor(tier)` (respeta el
  modo realista). Si dos tiers miran la misma lista con el mismo puesto, se juntan como «T0/T0.5».
  Muestra 6 specs como máximo y después «y N specs más». La spec propia se cachea 10 s para no
  recorrer los talentos en cada tooltip.
- Gancho en `PLAYER_LOGIN`: `TooltipDataProcessor` o, si no está, `OnTooltipSetItem` en
  GameTooltip, ItemRefTooltip y los de comparación. Solo actúa en Forever.
- Test: pasa por el callback real del tooltip con un tooltip falso. Cubre BiS, «Opción 2» con su
  %, el orden, la fusión T0/T0.5 en modo realista, que un ítem fuera de las listas no agrega nada y
  que fuera de Forever tampoco.

## [0.26.0] - 2026-12-19

### Para todos
- Ventana BiS: botón **«Realista»** al lado de T0 / T0.5 / T1, como el modo realista de wowtbc: cambia la lista pre-raid por la realista (sin épicos ni BoE de mundo: mazmorras, misiones y profesiones). Queda guardado. De entrada T0 la usa y T0.5 no; en T1 no aplica.
- `/rt bis diag` ahora muestra, para cada spec de tu clase, qué talentos «firma» ve el addon: sirve para saber por qué no reconoce tu spec.

### Técnico
- `Bis.lua`: `realOn(tier)` / `phaseFor(tier)` con `state().real` (nil = como antes: T0 → `real`, T0.5 → `pre`; T1 siempre `t1`). Botón en la barra de tiers (`win.real`). Con el modo cambiado, `counts()` cuenta las piezas del set en la lista que se ve (no en `use`). El diag imprime el puntaje por spec con cada ID `+`/`-`.
- Tests: defaults, prender/apagar y que en T1 no cambie, con la ventana abierta y dibujando.

## [0.25.1] - 2026-12-18

### Para todos
- Ventana BiS: las specs de dos palabras (Feral DPS, Feral tanque, Bestias, Superv. melé) tiraban un error de Lua y no se mostraban. Ya se ven como las demás.

### Técnico
- `Bis.lua`: los datos traen `spec = "feral dps"` / `"beast mastery"` (con espacio) y la tabla de textos usa `feral-dps`; `T("specs")[spec.spec]` daba nil y el `..` rompía en `refreshBis` (línea 459). Nuevo `specName()` que prueba la clave tal cual y con guiones, y cae al texto crudo. Test que dibuja las 30 specs.

## [0.25.0] - 2026-12-18

### Para todos
- Historial de botín: cada ítem ahora sale con **su ícono** (con el borde de su rareza), el nombre en su color y debajo la fecha y cómo se repartió, igual que en la ventana BiS. Lo que alguien pidió y no le tocó va marcado «no le tocó», y lo de esta noche, «esta noche». Pasando el mouse se ve el tooltip del ítem; Mayús+clic lo pega en el chat.
- La lista del jugador ahora tiene scroll: se ve todo su historial, no solo los últimos 14.

### Técnico
- `Loot.lua`: el panel derecho del historial pasa a un ScrollFrame (`RebirthTrackLootHistoryScroll`) con filas de 44 px (`itemRow`: `U.icon` 32 + nombre por calidad + línea de fecha · respuesta · votos · cómo + `U.pill` «no le tocó»/«esta noche»). Se saca el tope de 14 filas. Test en `tests/run.lua` (ícono, texto y marca de lo que no le tocó).

## [0.24.0] - 2026-12-18

### Para todos
- Ventana BiS: cada slot tiene un botón **«N opciones»** que despliega la lista entera de wowtbc (hasta 12 ítems) con **cuánto se pierde con cada opción** frente al BiS (verde hasta 1 %, ámbar hasta 3 %, rojo más). Las piezas del set del tier elegido salen marcadas, y el clic en cualquier opción la abre en DungeonJournal. Antes solo se veían 2 alternativas, sin el %.
- Los sanadores (Sagrado, Disciplina, Restauración) no tienen % en wowtbc, solo el orden: ahí la columna dice «—».

### Técnico
- `BisData.lua` (regenerado 2026-12-18): cada slot trae los IDs en el orden de wowtbc y, en `d`, el delta de cada uno (0 el BiS, `false` si wowtbc no lo mide). Más ítems en la tabla (`items`), ~425 KB.
- `Bis.lua`: la lista se arma con alturas variables (fila del slot + filas de opciones), `cur.open[slot]` recuerda qué está desplegado; `ns._bis.subs()` para las pruebas.

## [0.23.3] - 2026-12-18

### Para todos
- Ventana BiS: el clic en un ítem ahora abre DungeonJournal **en el jefe que lo tira y con el ítem marcado**. Si es de bichos o la guía no lo tiene, la abre igual y te dice en el chat dónde buscar.

### Técnico
- `Bis.lua`: usa `ForeverDungeonJournal_NS.OpenItemSource(id)` y, si devuelve true, `JumpToBossDrop(id)` (probados a mano en el juego). Se saca el intento con `OpenHoveredItem` y el tooltip; respaldo `ForeverDungeonJournal_Toggle` + aviso.

## [0.23.2] - 2026-12-18

### Para todos
- Ventana BiS: el clic en un ítem que cae ahora abre **DungeonJournal** (el addon de guía de mazmorras de Forever) en el jefe que lo tira. Si es de bichos o la guía no lo tiene, la abre igual y te dice en el chat qué mazmorra y jefe buscar. Antes decía «No está en la guía de mazmorras» y no abría nada.

### Técnico
- `Bis.lua`: con `ForeverDungeonJournal_OpenHoveredItem` se carga el ítem en `GameTooltip` (`SetItemByID`) y se lo llama (sin argumentos, después con el link y con el ID, mirando si `ForeverDungeonJournalFrame` quedó visible); si no, `ForeverDungeonJournal_Toggle` + aviso. La guía de Blizzard (`EJ_*`) queda de respaldo sin DungeonJournal. `/rt bis diag` dice si está DungeonJournal y lista las funciones de `ForeverDungeonJournal_NS`.

## [0.23.1] - 2026-12-17

### Para todos
- Arreglado (WoW Forever): la ventana BiS abría siempre en la primera rama (por ejemplo, Disciplina en un sacerdote Sombra). Ahora abre en la spec que tenés activa, también con doble spec, y si no la puede saber abre en la última que elegiste con ese personaje.
- Ventana BiS: cada ítem dice ahora en una línea propia dónde se consigue: la mazmorra o banda (y la probabilidad de botín), la zona del vendedor o la facción de la misión. Antes solo se veía en el tooltip.
- Ventana BiS: clic en un ítem que cae de una mazmorra o banda (en la fila o en su ícono, también las alternativas) y se abre la guía de mazmorras en ese lugar: en el jefe que lo tira o, si es de bichos, en la mazmorra.

### Técnico
- `Bis.lua`: Forever no tiene `GetTalentInfo` (usa C_Traits, sin ramas), así que todas las ramas sumaban 0 y ganaba la primera. La spec sale ahora de talentos «firma» por spec (Forma de las Sombras, Espíritu de redención, Infusión de poder…) que se conocen (`IsPlayerSpell`/`IsSpellKnown` o nodos comprados de la configuración activa de `C_ClassTalents`); los puntos por rama quedan de respaldo (con `GetActiveTalentGroup`). La última spec elegida de tu clase se guarda por personaje en `RebirthTrackDB.bis.last`. `/rt bis diag` muestra qué detecta.
- `Bis.lua`: filas de 52 px con tres líneas (ítem; slot y cómo se consigue; `howText` devuelve además el detalle: zona · facción · % de botín). La etiqueta del tier pasa arriba a la derecha y las alternativas abajo.
- `Bis.lua` (guía): `EJ_GetInstanceByIndex`/`EJ_GetEncounterInfoByIndex` por nombre normalizado (con «Blackrock Spire: Upper» → «Upper Blackrock Spire»); si no coincide (cliente en castellano o nombres distintos), busca el ID del ítem en el botín de cada jefe (`EJ_GetNumLoot` + `C_EncounterJournal.GetLootInfoByIndex`/`EJ_GetLootInfoByIndex`). Abre con `EncounterJournal_OpenJournal` (carga `Blizzard_EncounterJournal` si hace falta). Sin guía en el cliente, no se ofrece; `/rt bis diag` dice si la hay.

## [0.23.0] - 2026-12-17

### Para todos
- Nuevo botón **BiS** en la ventana del addon (solo WoW Forever, también con `/rt bis`): la lista BiS de wowtbc de tu spec, slot por slot, con las piezas del set T0, T0.5 o T1 resaltadas y cómo se consigue cada ítem (de qué jefe cae, qué misión o reputación lo da, qué profesión lo fabrica). Arranca con tu clase y la rama donde tenés más talentos; con los emblemas de clase y los botones de rama se ve cualquier otra. Abajo está el link a la página de la web, que además tiene los materiales y el Excel.

### Técnico
- `Bis.lua`: ventana nueva (tarjeta de la spec, 9 emblemas de clase con `UI-Classes-Circles`, ramas con su ícono, pestañas T0/T0.5/T1 con cuántas piezas BiS de cada una, lista con `U.icon` + tooltip del ítem y dos alternativas). El tier elegido se guarda en `RebirthTrackDB.bis.tier`; la spec sale de la rama con más puntos (`GetTalentInfo`), el druida feral arranca en DPS. Cada tier mira su lista de wowtbc: T0 la «pre-raid realista», T0.5 la «pre-raid», T1 la de fase T1.
- `BisData.lua` (`ns.BIS`): lo genera `raidtrack/scripts/gen-bis-forever.mjs --lua`; solo va en los `.toc` que carga Forever (`RebirthTrack.toc` y `_Camelot`). `Bis.lua` está en todos y fuera de Forever no muestra nada.
- `RebirthTrack.lua`: la fila «tu personaje» (Plan, Banco, BiS, Vincular) reparte el ancho entre los mosaicos visibles; `/rt bis` (alias `tier`).

## [0.22.8] - 2026-12-17

### Para todos
- Arreglado (WoW Forever): en el resumen de la instancia de la web, cada ítem ganado por tirada aparecía dos veces (una como «Baldor» y otra como «Baldor Dwimorberg»). Ahora tu propio nombre se anota con apellido, igual que el de los demás.

### Técnico
- `Collect.lua`: los mensajes propios del chat de botín («Has seleccionado…», «Has ganado…», «Recibes botín…») usan `selfName()` = `GetUnitName("player", true)` (en Forever «Nombre Apellido»), con `UnitName` como respaldo. Antes `UnitName("player")` daba solo el nombre: en el `rl1` del ganador quedaban «Baldor» y «Baldor Dwimorberg» como dos jugadores y el sitio no la juntaba con la que mandó el resto. El sitio también lo tolera desde su lado (compara por nombre de pila), para los clientes desactualizados.

## [0.22.7] - 2026-12-10

### Para todos
- Arreglado: cuando la ventana del consejo de botín se abría en pleno combate, salía el aviso «RebirthTrack ha intentado llamar a una función protegida». Ahora el Esc para cerrarla se activa al terminar la pelea.

### Técnico
- `UI.lua` (`U.escClose`): `SetPropagateKeyboardInput` está bloqueada en combate y da `ADDON_ACTION_BLOCKED` aunque vaya en `pcall`. Si la ventana se arma en combate (el consejo se abre al morir el jefe), no se toca el teclado y el Esc se prepara en `PLAYER_REGEN_ENABLED`.

## [0.22.6] - 2026-12-08

### Para todos
- Arreglado: usar ítems de las bolsas (tomar agua, comer, abrir cosas) podía quedar bloqueado con el aviso «RebirthTrack ha intentado llamar a una función protegida». Venía del brillo que marca en las bolsas lo saqueado para el consejo.

### Técnico
- `LootGlow.lua`: el brillo ya no escribe en los botones de Blizzard (`btn.rtGlow`) ni llama a sus métodos mixin (`EnumerateValidItems`, `GetBagID`) desde código de addon, que ensuciaba (taint) el `OnClick` de `ContainerFrameItemButton` y hacía bloquear `UseContainerItem`. Ahora los brillos viven en una tabla propia de claves débiles, son frames hijos de `UIParent` anclados al botón (se esconden solos cuando el botón deja de verse) y los botones se recorren solo leyendo `frame.Items` / `bagID` / `GetParent():GetID()`.

## [0.22.5] - 2026-12-07

### Para todos
- En el mapa del mundo, clic derecho sobre el punto de alguien de la guild abre un menú para susurrarle o invitarlo al grupo. El tooltip del punto lo recuerda.

### Técnico
- `Positions.lua`: los puntos registran `RightButtonUp` y abren `RebirthTrackPinMenu` (estrato FULLSCREEN_DIALOG, por encima del mapa), que se cierra al elegir, con Escape o al sacar el mouse 1,5 s. El nombre sale de `ns.targetName` (expuesto desde `Professions.lua`: en Forever «Nombre Apellido» si el apellido es otro). Prueba en `tests/run.lua`.

## [0.22.4] - 2026-12-07

### Para todos
- El consejo de botín va atado a una instancia: solo se arranca adentro de una mazmorra o una banda. Afuera, Alt+clic no suma nada, el botón de la ventana principal muestra «Mi botín» y el aviso de modo consejo sale al entrar a la instancia. Si ya hay un consejo abierto, quien lo lleva lo puede terminar de entregar aunque haya salido.

### Técnico
- `P.inInstance()` (`IsInInstance` de tipo `party` o `raid`): `openSession()` no crea un consejo nuevo afuera (avisa `needInstance`, salvo en el demo) y `addItems` devuelve `nil` en ese caso. `ns.councilCanRun()` pide estar en la instancia o tener un consejo propio abierto. `onLootOpened` y `_councilModeCheck` también lo piden; el aviso se vuelve a evaluar con `PLAYER_ENTERING_WORLD` y `ZONE_CHANGED_NEW_AREA`.

## [0.22.3] - 2026-12-07

### Para todos
- La nota de BiS es de cada ítem: al pasar a otro ítem el campo arranca vacío (o con la nota que ya mandaste por ese ítem), y al volver está lo que habías escrito.
- La ventana principal ya no tiene el mosaico «Reservas»: la guild no usa reservas de botín.
- En Banda › Grupos los botones de abajo ya no se salen de la ventana: si no entran en una fila, siguen en una segunda.

### Técnico
- `refresh()`: `win.noteKey` (reparto:n) y `win.drafts`; al cambiar de ítem se guarda el borrador y se carga el del nuevo, o la nota de la respuesta propia, o vacío. Responder borra el borrador de ese ítem.
- Sin el mosaico `tlReserves` (el código de reservas y `/rt reservas` siguen, sin entrada en la ventana principal).
- `Raid.lua`: `footerButtons`/`footerRight` pasan por `footerLayout`, que corta en filas según el ancho de la ventana, agranda el pie (28 px por fila) y reacomoda el panel.

## [0.22.2] - 2026-12-07

### Para todos
- La vista del consejo es solo para quienes deciden (quien lo lleva y los integrantes). En la ventana principal ellos tienen el botón «Consejo de botín»; el resto tiene «Mi botín», con la lista de los ítems por los que le piden la intención. Quien no decide tampoco llega a la vista del consejo con `/rt loot`, y al responder ve la ventana «Tu intención», solo con lo suyo y sin el botón «Reglas».
- Cuando el botín maestro pide intenciones, a quien no es del consejo se le abre esa misma lista para responder. El recordatorio, en cambio, abre directo la ventana para responder ese ítem, así no queda solo en el chat.
- En la ventana del consejo, quien lo lleva tiene el botón «Quitar» para sacar un ítem que se sumó por error. Pide confirmación, a los demás también se les quita y no queda en el registro del consejo.
- El consejo ya no habla de «la noche» sino de la instancia: «Consejo de esta instancia», «Resumen del consejo», «Terminar el consejo», la pestaña «Esta instancia» de Mi botín y «Recordar para las próximas instancias».
- La lista de integrantes del consejo muestra a todos uno debajo del otro, con la rueda del mouse para ver más, y la ventana se puede agrandar desde la esquina. El nombre del botín maestro ya no se encima con el de al lado.

### Técnico
- Nueva línea `lk1` (reparto; n) y mensaje `K`: el ítem queda con `removed` y sin `item`/`award`, así el número no se reusa y todo lo que recorre ítems lo saltea. Lo que llegue después para ese número se ignora. También va en la respuesta a `Q` y a los de fuera del grupo. La web lo entiende desde la 0.12.0.
- `W` abre siempre `refresh(true, n)` (la ventana de responder ese ítem). `ns._councilOpenFor(s, n)` (para `P` y la prueba en grupo) y `ns.openCouncilTool()`: si decide (`councilCanRun`, botín maestro o integrante) abre la ventana del consejo; si no, `ns.openMyLoot("tonight")`. `ns.councilDecides()` elige la etiqueta («Consejo de botín» o «Mi botín», `chipMine`) y el tooltip del botón `ui.council`. `/rt loot` sin argumentos pasa por `ns.openCouncilTool()`. En `refresh()`, quien no decide ve el título `titleMine` y no ve `rulesBtn`.
- Lista de integrantes (`mwin`): una columna virtual (60 filas reusadas, `mwin.off` con `OnMouseWheel`, `mwin.fill()` según el alto) y lo marcado en `mwin.sel` por nombre, así no se pierde al desplazar; «Guardar» toma `mwin.sel`. `U.resizable(mwin, "councilMembers", 340, 360)`; texto `mMore` con el rango visible.
- `decides` pasa a `P.decides`: como local, `Council.lua` superaba el tope de 200 variables locales (Lua 5.1/5.4). Para probarlo como en CI: `lua5.4 tests/run.lua`.
- `P.remove`/`P.confirmRemove` (StaticPopup `RT_COUNCIL_REMOVE`); botón `win.removeBtn` a la izquierda de «Historial».

## [0.22.1] - 2026-12-07

### Para todos
- Arreglado: al pedir intenciones con botín maestro se abría la ventana de Tiradas en vez de la del consejo.
- En Forever, el botín maestro aparece con su nombre completo y ya no sale repetido en la lista de integrantes. Las respuestas de cada uno se cruzan bien con la lista de la banda.
- Al pasar a botín maestro, el chat avisa que el addon está en modo consejo de botín y que podés sumar ítems con Alt+clic. Al salir, avisa que volvió a lo normal.
- «Recordar a los que faltan» pregunta antes y muestra la lista de quiénes faltan.
- Quien estaba en el grupo cuando se saqueó o se pidió un ítem y después se fue igual recibe el pedido y puede responder. Le llega por la hermandad o, si no es de la hermandad, por susurro, y también se entera si lo gana. Para entregárselo tiene que volver a estar cerca dentro de las 2 h: si no está en el grupo, hay que tenerlo en el objetivo para el intercambio.

### Técnico
- `Rolls.lua`: `onAnnounce` ignora los mensajes con `[Rebirth Track]`, que eran los anuncios del consejo leídos como llamados a tirar.
- `Council.lua`: en Forever, `full()` arma «Nombre Apellido-reino» con `GetUnitName(u, true)` buscando la unidad por `UnitName` (`withSurname`) e ignora el reino del remitente; `lr1`, `eligible`, `classOf` y la prueba en grupo comparan con esa forma.
- `ns._councilConfirmRemind`: StaticPopup `RT_COUNCIL_REMIND` con el ítem, la cantidad y hasta 15 nombres; sin StaticPopup recuerda directo.
- `ns._councilModeCheck`: mensajes `modeOn`/`modeOff` una sola vez por cambio, con `PARTY_LOOT_METHOD_CHANGED`, `GROUP_ROSTER_UPDATE` y `PARTY_LEADER_CHANGED`.
- Fuera del grupo (tabla `P` en `Council.lua`): el botín maestro anota quién estaba en el grupo al sumar y al pedir cada ítem (`RebirthTrackDB.lcPresent`, se olvida a las 8 h). A los que ya no están les reenvía `P`, `W`, `O`, `Z`, `A`, `G`, `V` y `X` en un sobre `Y;destinatario;mensaje`: por `GUILD` si es de la hermandad y, si no, por `WHISPER`. Antes del primer mensaje les manda `S` e `I` con el estado del ítem (`P.intro`). Por `GUILD` y `WHISPER` solo se leen mensajes con sobre para uno mismo.
- Quien está afuera responde (`R`/`C`) y pregunta (`Q`) al botín maestro con el sobre. El botín maestro solo acepta respuestas de quien estuvo en ese ítem y las reenvía al grupo; por eso `R`/`C` también se aceptan del botín maestro en nombre de otro, y `A` del botín maestro aunque la elección la haya hecho otro integrante. Las notas en trozos admiten hasta 6 (el sobre achica cada trozo).
- `P.unit`: si el ganador no está en el grupo, el intercambio usa el objetivo cuando coincide con su nombre.

## [0.22.0] - 2026-12-07

### Para todos
- El consejo de botín lo lleva el botín maestro y, si no hay botín maestro, el líder del grupo o de la banda. A esa persona le aparece el botón «Consejo de botín» en la ventana principal, que abre la herramienta.
- Para sumar un ítem al consejo y pedir intenciones ahora es **Alt+clic** sobre cualquier ítem (bolsas, cadáver o un link del chat). Mayús+clic vuelve a ser solo el link al chat.
- Lo que looteás en una instancia brilla en tus bolsas si llevás el consejo, hasta que lo sumás o pasan las 2 h para intercambiarlo.
- Las notas de BiS se ven enteras, en una línea debajo de cada intención.
- En la lista de integrantes del consejo el botín maestro aparece primero, marcado.
- El modo de prueba (`/rt loot demo`) ya no trae ítems inventados: arranca vacío y lo llenás con Alt+clic sobre ítems de verdad. En grupo, pedir intenciones o recordar le abre la ventana a todos.

### Técnico
- `iAmLooter()`: con botín maestro, el botín maestro; si no, `UnitIsGroupLeader` estando en grupo. Levantar del cadáver sigue pidiendo botín maestro real. `ns.councilCanRun()` (también en el demo de looter) decide el botón `ui.council` de la ventana principal, que se refresca con `GROUP_ROSTER_UPDATE`, `PARTY_LEADER_CHANGED` y `PARTY_LOOT_METHOD_CHANGED`.
- `shiftClick` pasa a Alt (sin Mayús ni Ctrl) sobre `HandleModifiedItemClick`.
- Nuevo `LootGlow.lua`: Collect avisa lo que lootea uno mismo en la instancia (`ns.lootGlowAdd`), se guarda por id en `RebirthTrackDB.lootGlow` (vence a las 2 h) y se dibuja un borde dorado latiendo sobre los botones de las bolsas (`ContainerFrame_Update` o `UpdateItems`/`EnumerateValidItems`). Sumarlo al consejo lo apaga (`ns.lootGlowDone`).
- Filas del consejo de alto variable: la nota va en una segunda línea (`r.noteT`, hasta 140 letras); los controles se anclan a la primera línea.
- Demo: se sacaron `DEMO_ITEMS`, `demoPeople` y los roles `consejo`/`jugador`. `ask()` en el demo también manda la prueba (`_councilTestInvite(s, n, quiet)`), y un `T;demo;start` repetido del mismo looter no rehace la sesión del que la recibe (no se pierden sus respuestas).

## [0.21.5] - 2026-12-07

### Para todos
- Modo de prueba como botín maestro (`/rt loot demo`): Mayús+clic sobre cualquier ítem (bolsas, cadáver o un link del chat) lo suma al consejo de prueba y pide intenciones. Después, «Recordar a los que faltan» se lo manda al grupo junto con el resto.

### Técnico
- `shiftClick` acepta `demo == "ml"` además de `iAmLooter()`; `addItems`/`ask` ya trabajan sobre la sesión `demo` sin guardar ni mandar nada. Exportado en `ns._council.shiftClick` para las pruebas.
- Release: las notas del release final (GitHub, CurseForge y Discord) juntan todo lo que salió desde el último release final, las de prueba incluidas (`scripts/changelog-section.sh X public|all --since-release`, que toma el último tag `vX.Y.Z` sin `-pre` del remoto). Lo técnico va agrupado por versión. El anuncio se corta en un ítem entero si pasa los 7600 caracteres (el sitio acepta hasta 8000).

## [0.21.4] - 2026-12-07

### Para todos
- Historial de botín: filtros por rareza al lado del buscador (Pobre, Común, Poco común, Raro, Épico, Legendario). De entrada muestra épicos o más; tocá un color para mostrarlo u ocultarlo, y la elección queda guardada. Los conteos de la izquierda siguen al filtro.
- Modo de prueba (`/rt loot demo`) estando en grupo: «Recordar a los que faltan» le abre la ventana del consejo a la gente del grupo con los ítems de mentira, y lo que responden te llega como en una raid. No se guarda ni se sube nada, y se les cierra cuando salís del demo (o solo, a los 15 minutos).

### Técnico
- `Loot.lua`: `itemQuality` (`C_Item.GetItemQualityByID`, si no la 3ª de `GetItemInfo`), `qualities()` en `RebirthTrackDB.lootHistQ` (default `{4,5}`) y `qualityShown`, que se aplica junto con la búsqueda antes de agrupar. Un ítem sin cache se muestra y se refiltra con `GET_ITEM_INFO_RECEIVED`.
- Prueba con el grupo: mensaje nuevo `T;demo;start|item|ask|end` (los addons viejos lo ignoran). En el demo de looter, `remind()` llama a `ns._councilTestInvite`, que manda con `send(msg, true)` los ítems pedidos sin elegir y suma la gente real del grupo al roster del demo. Quien la recibe (solo de alguien de su grupo) entra en `demo = "remote"`: arma la sesión `demo` con el looter real, no guarda líneas y sus `R` sí salen. Un `S` real o `T;demo;end` la apagan.
- Botones con borde y fondo del color de la rareza cuando están prendidos (override de `SetKind`, así `OnLeave` no les pisa el estilo).

## [0.21.3] - 2026-12-07

### Para todos
- La ventana de Reglas de botín ya no se desborda: los nombres de las armas entran en dos líneas y la parte de rareza, el encantador y los ítems «siempre al consejo» quedan dentro.
- Se agranda o achica desde la esquina de abajo a la derecha (doble clic vuelve al tamaño original), y la primera vez abre con un tamaño que entra en la pantalla.

### Técnico
- `openLootRules`: celdas de 40 px y etiquetas de 96; los encabezados se anclan abajo con salto de línea; el ancho sale de la grilla de armas (mínimo 724) y la parte de rareza se reacomodó en dos columnas sin superposición.
- `U.scalable(rwin, "lootRules")` y nuevo `U.fitScreen(f, key)`: si no hay escala guardada, la ventana se achica (hasta 0,6) para entrar en el 95 % × 90 % de `UIParent`.

## [0.21.2] - 2026-12-07

### Para todos

- **Consejo de botín en WoW Forever**: los ítems salían como «item:número», «Tenés» decía «nada en esa ranura» y las reglas no se aplicaban, así que a un sacerdote le salía «Para vos» en unas placas. Ahora se ven el nombre, la comparación con lo que tenés y lo que podés pedir.
- El mismo arreglo vale para nombres y tipos de ítem en Banco, Pedidos, Profesiones y la recolección de datos.

### Técnico

- En Forever (y en Retail 12.0) la global `GetItemInfo` no existe; solo está `C_Item.GetItemInfo`. `Council.lua` (`itemInfo`), `Bank`, `BankCraft`, `Collect`, `Professions`, `Requests` y `UI` usan `C_Item.GetItemInfo` y caen en la global solo si no está. `Loot.lua` ya lo hacía, y por eso el tooltip y el historial sí andaban.
- Prueba: `verdict` sin la global `GetItemInfo`.

## [0.21.1] - 2026-12-07

### Para todos

- **Botones BiS / Mejora menor / Paso**: ahora tienen ícono (estrella, flecha y cruz), y solo se marca el que elegiste. Si todavía no respondiste, no se marca ninguno.
- **«Tenés»** encuentra la ranura aunque el juego todavía no haya cargado el ítem, y muestra también lo mejor que tenés en las bolsas para esa ranura.
- **Demo del consejo**: usa ítems que ya cayeron en WoW Forever, así salen con su nombre y no como «item:número». Trae de todo para probar las reglas: placas, malla, cuero y tela; armas que un sacerdote puede usar (daga, maza de una mano, bastón) y armas que no (espada, arco, arma de asta).

### Técnico

- `respStyle`: los botones que no están elegidos usan `C.btn`/`C.btnLine` y texto claro. Los botones de intención pisan `SetKind`, porque si no el `OnLeave` de `U.button` les devolvía el estilo de botón común.
- `equipLocOf(item)`: si el ítem no está en cache, toma la ranura de `GetItemInfoInstant`. Se usa al anotar `ld1` y al comparar. `bagBest(equipLoc)` busca en las bolsas 0–4.
- `DEMO_ITEMS` sale de `raid_loot` de Forever (12 ítems, tres pedidos más).

## [0.21.0] - 2026-12-07

### Para todos

- **Mi botín**: una ventana nueva (`/rt loot mio`) con lo que va al consejo esta noche: si te sirve, si solo podés pedir Mejora menor o si no podés usarlo, y en qué está cada pedido tuyo. Se puede ver antes de que el looter pida intenciones. Se abre sola la primera vez que el looter suma ítems. En otra pestaña, tu historial: lo que recibiste en 30 días contra el promedio de la banda, tu asistencia y lo que pediste sin suerte.
- **¡Es tuyo!**: cuando el consejo te da un ítem aparece un aviso con lo que te tocó, quién te lo pasa y si ya está en rango para el intercambio. Si pediste algo y fue para otro, te avisa en el chat.
- **El mosaico «Reparto»** de la ventana principal muestra cuántos ítems te pidieron y todavía no respondiste.
- **Para el looter**:
  - Mientras se esperan respuestas, la ventana dice cuántos respondieron y quiénes faltan. Hay dos botones nuevos: «Recordar a los que faltan» y «Cerrar respuestas». Con las respuestas cerradas, los que faltan aparecen como «sin respuesta».
  - Casillas en la tira de ítems para pedir solo algunos («Pedir seleccionados»).
  - Ajustes de la sesión en la ventana del consejo: ocultar los «Paso» de quien no puede usar el ítem, avisar en el chat de banda y abrir el intercambio apenas se elige.
  - Aviso 10 minutos antes de que vencen las 2 h para intercambiar un ítem, al looter y al ganador.
  - «Cerrar consejo» abre ahora el resumen de la noche: se puede copiar, muestra las entregas pendientes (también de consejos ya cerrados, `/rt loot pendientes`) con su botón «Entregar», y desde ahí se termina la noche.
- **Regla «Único»**: si el ítem es Único y ya lo tenés puesto, no lo podés pedir.
- **Tooltip**: los ítems que recibiste dicen «Tuyo desde el D/M» y cómo te llegaron.
- **Demo**: `/rt loot demo jugador` muestra también «¡Es tuyo!» y «Mi botín», y un ítem con respuestas cerradas.

### Técnico

- Protocolo: línea `lz1;ml;at;sid;n` (respuestas cerradas; las `R`/`lr1` posteriores se descartan) y mensajes `Z;sid;n` (cerradas), `W;sid;n` (recordatorio) y `V;sid;n` (vence el intercambio). La resincronización `Q` reenvía `Z`. Requiere 0.21 en toda la banda para que los recordatorios y avisos lleguen; un addon 0.20 ignora esos mensajes sin romperse.
- `ld1` guarda `addedAt` (2 h de intercambio). Un ticker de 30 s (`checkExpiry`) avisa una vez por ítem.
- `record()` llama a `onLive(kind, f)` después de aplicar una línea (no durante `rebuild()`): de ahí salen «¡Es tuyo!» y «fue para otro».
- Ajustes en `RebirthTrackDB.councilOpts` (`hide`, `chat`, `trade`; por defecto, todos prendidos). `announce()` respeta `chat`; `award()` abre el intercambio solo con `trade`.
- `verdict(item, cls, mine)`: Único y puesto (`ITEM_UNIQUE` en el tooltip + `IsEquippedItem`) → 0, motivo `rsnUnique`.
- Resumen, Mi botín y ¡Es tuyo! viven en una función aparte en `Council.lua`: el archivo llegó al tope de 200 locales de Lua 5.1.
- `ns.councilBadge()` (mosaico `tlLoot`) y `ns.councilYours(id)` (tooltip de `Loot.lua`).
- Pruebas: recordatorio, respuestas cerradas, «sin respuesta», ajustes, aviso de vencimiento, resumen y cierre desde el resumen, demo como jugador.

## [0.20.1] - 2026-12-07

### Para todos

- **Íconos arreglados**: en Banda (notas por jefe y su leyenda) y en el historial salían cuadraditos en lugar de los puntos verde/gris y la cruz roja; ahora son íconos del juego.
- **Historial de botín**: la ventana que antes se llamaba «Historial del consejo» ahora se llama así, porque muestra todo el botín, no solo el del consejo. Y la primera vez que se abre ya no salen ítems como `[item:12345]`: se completan solos apenas el juego los carga.
- **Modo demo del consejo** (`/rt loot demo`): abre un consejo de mentira, solo en tu pantalla, con ítems en todos los estados (sin pedir, pedidos con respuestas y notas, entrega pendiente, entregado, abierto a todos, al banco, a desencantar) para ver cómo funciona sin estar en raid. `/rt loot demo consejo` lo muestra como miembro del consejo, `/rt loot demo jugador` como alguien a quien le piden intenciones, `/rt loot demo off` lo cierra.

### Técnico

- `U.ICON.dotOn/dotOff/dotRed/cross` (texturas `Interface\\COMMON\\Indicator-*` y `ReadyCheck-NotReady`): `●` y `✕` no existen en Friz Quadrata (sí la puntuación de cp1252 como `…`, `—`, `•`).
- `Loot.lua`: `GET_ITEM_INFO_RECEIVED` redibuja el historial (una vez cada 0,2 s como mucho).
- Modo demo: `apply` directo sobre una sesión `demo`; mientras está prendido `record` no escribe en `RebirthTrackDB.council`, `send`/`chat` no mandan y `deliver` no abre intercambios. Usa hasta 8 miembros de la guild para que salgan con su clase. Test en `tests/run.lua`.

## [0.20.0] - 2026-12-07

### Para todos

- **Consejo de botín nuevo (botín maestro)**: sin votos ni dados. El looter levanta todo lo del jefe y el addon lo reparte según la rareza: lo épico va al consejo, lo poco común y raro al encantador para desencantar, el resto al banco (lo configuran los oficiales). Por lo del consejo, el looter pide intenciones con Shift+clic sobre el ítem (en las bolsas o en el cadáver) o desde la ventana, y cada uno responde **BiS** (con una nota de hasta 300 letras para contar por qué), **Mejora menor** o **Paso**, sin apuro: no hay tiempo límite.
- **Lo que podés pedir sale de las reglas de la guild**: si es armadura de otra clase o un arma que tu clase no usa, solo podés pasar; si es una armadura más liviana que la tuya (o con estadísticas que no te sirven), solo Mejora menor o Paso. El looter puede liberar un ítem a todos. Las reglas las editan oficiales y GM en el juego (botón «Reglas») y los administradores en la web, y quedan iguales en todos lados.
- **El consejo decide y el looter entrega**: el looter elige quién integra el consejo (y puede recordarlo para las próximas noches). Al elegir, si el ganador está cerca se abre el intercambio con el ítem ya puesto; si no, queda anotado y la entrega pendiente hasta que esté en rango. Si el looter se lo queda, se registra al instante.
- **Todo queda en la web**: en la raid, pestaña Botín, se ve que fue por consejo, a quién fue cada ítem, por qué y quién lo eligió, lo que pidió cada uno (con sus notas) y si la entrega se completó.
- La ventana de Tiradas queda solo para el botín de grupo (Necesidad/Codicia y /roll); con botín maestro, las tiradas no cuentan.

### Técnico

- `Council.lua` reescrito: respuestas `bis|upgrade|pass` (las viejas `offspec|transmog` se leen igual); líneas nuevas `lp1` (pedido), `lg1` (entregado), `lm1` (consejo); `ld1` suma el destino (`c|d|b|l`) y `la1` el `cómo` `trade|self|de|bank` (`trade`/`de` quedan pendientes hasta `lg1`). Se ignoran `lv1/ln1/le1/lt1` (votos y dados). Canal RTLC: `P`, `G`, `M`; la nota que no entra en 255 bytes va en trozos `C;reparto;n;jugador;i;total;trozo`.
- Reglas como dato compartido sx1 `lr` (clave `rules`, solo oficiales): matriz clase × 19 columnas (Tela, Cuero, Malla, Placas + 15 armas; 2/1/0) y rareza (consejo desde, desencantar desde, lo demás, por rareza, encantador, ids siempre al consejo). Recetas, materiales y misión nunca a desencantar. «Clases:» del tooltip y estadísticas principales (`GetItemStats`) también restringen.
- Entrega: `InitiateTrade` + `TRADE_SHOW` (pone hasta 6 ítems pendientes del mismo ganador con `PickupContainerItem`/`ClickTradeButton`) y `UI_INFO_MESSAGE` = `ERR_TRADE_COMPLETE` → `lg1`. Rango con `CheckInteractDistance(unit, 2)`; la ventana revisa cada segundo mientras haya pendientes. Shift+clic: gancho a `HandleModifiedItemClick` (solo el master looter y sin un chat abierto).
- `ns.councilRoll` solo marca que con botín maestro las tiradas no cuentan; se fueron las tiradas habilitadas por el ML.

## [0.19.11] - 2026-12-07

### Para todos

- **Eventos al calendario del juego con un botón**: en el detalle de un evento (/rt eventos), el GM, los oficiales y el Dungeon Master tienen «Crear en el calendario». Crea el evento de guild ya listo: nombre, día y hora del reino, ícono de la instancia, cupos y dónde anotarse. Si ya está ese día, no lo repite.
- **Ventana de Banda más clara (pestaña Notas)**: la instancia se elige arriba, en la cabecera (antes parecía un jefe más). A la izquierda, «Nota general» y los jefes con un punto que dice si tienen nota; «Agregar jefe» es un botón. Si un jefe no tiene nota, el panel explica para qué sirve y ofrece escribirla. Abajo queda una sola acción principal, «Mostrar a la banda», que dice qué falta cuando no se puede usar. Chau a la barra de desplazamiento del juego (esos íconos sueltos a la derecha): el texto se mueve con la rueda.

### Técnico

- `Events.lua`: `createCalendarEvent(e)` con `C_Calendar` (CreateGuildSignUpEvent → título ≤31, descripción ≤255, tipo banda, textura por nombre de instancia, fecha/hora del reino vía `C_DateAndTime.GetCurrentCalendarTime` → AddEvent). Permiso: `ns.iAmOfficer()` o rango de guild «Dungeon Master»/«DM»; el botón no aparece si la versión del juego no tiene la API, si el evento ya empezó o se borró. Evita duplicados mirando los eventos de ese día (`GetDayEvent`).
- `Raid.lua` (pestaña Nota): selector de instancia con menú en `win.header`, estado de la banda al lado; lista con secciones y estado de nota por jefe; estado vacío (`win.empty`) con «Escribir nota»/«En la web»; `ScrollFrame` sin `UIPanelScrollFrameTemplate` (rueda del mouse); pie alineado a la derecha (`footerRight`) con la acción principal en la punta y tooltip con lo que falta. `UI.lua`: tipo de botón `sel` (elegido en una lista, borde dorado) en vez del verde de «activado».

## [0.19.10] - 2026-12-07

### Para todos

- **Ya no desaparecés de la lista de profesiones**: al cerrar sesión el addon anotaba tu personaje «sin guild», y por eso a veces no te veías desde tus otros personajes (y los demás tampoco te veían hasta que volvías a entrar). Ahora la guild se conserva.
- Si tenés plegado «Profesiones» en la ventana de Habilidades, ya no se pierden tus profesiones de recolección (Minería, Herboristería, Desuello, Pesca).

### Técnico

- `Collect.lua`: `collectPlayer(atLogout)` no reescribe `p1` sin guild al salir (en `PLAYER_LOGOUT` el juego ya no devuelve la guild; en Forever, los 12 `p1` subidos por su dueño estaban sin guild y los 50 recibidos por el canal la tenían). Al entrar, si `IsInGuild()` pero todavía no hay nombre, reintenta (`ns.retryPlayer`, hasta 30 veces cada 10 s).
- `Collect.lua`: `collectSkills` conserva lo anotado de los encabezados plegados (GetSkillLineInfo no lista lo de adentro).
- `Professions.lua`: tus otros personajes (líneas propias, sin «@») cuentan aunque tengan el `p1` sin guild (lo guardado por versiones anteriores).

## [0.19.9] - 2026-12-07

### Para todos

- **Cooldowns de profesión al instante para toda la guild**: cuando usás un cooldown (Paño lunar, transmutaciones, Salero…), los demás lo ven enseguida. Antes podía quedar esperando varios minutos detrás de lo que el addon les manda a los que van entrando, o directamente perderse con la guild llena, y cada uno veía bien el suyo pero no el de los demás.

### Técnico

- `RebirthTrack.lua`: la cola del canal RTK1 (1 mensaje/s) se parte en dos: `ns.send` (lo que cambia en vivo) sale siempre antes que `ns.sendBulk` (respuestas a quien entra). `sendBulk` recibe una función que se evalúa recién al salir, así se descarta lo que otro ya mandó mientras tanto. Antes, con una sola cola de 600, cada entrada hacía que todos encolaran cientos de mensajes (r1/rd1 en muchas partes) y un `cd1` nuevo quedaba minutos atrás o se caía al tope.
- `Collect.lua`: `onHello` ordena las respuestas (cd1, pos1, p1… primero; r1/rd1 al final; lo más nuevo primero) y las encola en la cola de atrás. `putPeer` cuenta como oída la misma línea repetida (y la propia reenviada por otro), que antes no se marcaba y cada addon la volvía a mandar.
- `Shared.lua`, `Events.lua`, `Requests.lua`: sus respuestas a quien entra también van por `sendBulk`, con el mismo chequeo de «ya la mandó otro» al salir.

## [0.19.8] - 2026-12-06

### Para todos

- **Tiradas en lista**: en la ventana de Tiradas, las tiradas de cada ítem ahora van una debajo de la otra (hora, nombre, número y si cuenta), en vez de un solo renglón que se cortaba de costado. Cada ítem ocupa lo que necesita y la rueda del mouse pasa de ítem en ítem.

### Técnico

- `Rolls.lua`: cada ítem es una tarjeta de alto variable (título + renglón de info opcional + un renglón de 14 px por tirada, hasta 25 con «… y N más»); se apilan hasta llenar el alto de la ventana. `summary()` devuelve la lista de renglones en vez de un texto unido con « · ».

## [0.19.7] - 2026-12-06

### Para todos

- **Todas las ventanas del addon se pueden agrandar o achicar** desde la esquina de abajo a la derecha, y recuerdan el tamaño. En **Pedidos** (como en Tiradas, Reparto y Guild) entran más filas; en el resto (principal, Eventos, Banda, Profesiones, Banco, Posiciones, Reclutamiento, Plan, Rangos, Mis reservas e Historial de botín) se agranda la ventana entera. Doble clic en la esquina vuelve al tamaño original.

### Técnico

- `UI.lua`: `U.scalable(win, clave)` escala la ventana con el agarre (0,6×–1,8×, guardado en `RebirthTrackDB.winScale`); al soltar la vuelve a anclar al centro para que las que guardan su posición la sigan guardando bien. El agarre de `U.resizable`/`U.scalable` ahora es de 12 px para no pisar los botones del pie.
- `Requests.lua`: `ROWS` según el alto (hasta 24) con `U.resizable`.

## [0.19.6] - 2026-12-06

### Para todos

- **Tiradas con master looter**: el master looter habilita cada tirada desde el reparto, para un ítem que salió y no se entregó, y elige quiénes tiran (los que lo pidieron, solo BiS, los empatados o toda la banda). Cuenta solo la **primera** tirada de cada uno: las repetidas, las de quien no estaba habilitado o las que llegan después del cierre se ven tachadas y no cuentan. Para volver a tirar (por ejemplo, un empate), el master looter habilita otra. El reparto muestra una columna **Dados** con lo que sacó cada uno.
- **Tiradas**: Necesidad, Codicia, Paso y Tirar ahora son **íconos** (Necesidad con espadas, ya no dados) y todos los botones tienen **tooltip** que explica qué hacen.
- En **WoW Forever** el reparto ya no ofrece desencantar (no existe): lo que nadie quiere va al banco.
- Las ventanas de **Tiradas**, **Reparto** y **Guild** se agrandan desde la esquina de abajo a la derecha, y recuerdan el tamaño.
- **Guild · Miembros**: títulos en las columnas (el **%** es la asistencia a bandas de las últimas 8 semanas), casilla **Incluir desconectados** (sin tildar se ven solo los conectados), la lista se desplaza con la rueda, y los oficiales pueden **tildar personajes y juntarlos como alts** eligiendo cuál es el principal, o separarlos. Se ve igual en todos los addons al instante.
- **Guild · Inactivos**: ahora son los que no se conectan hace **14 días** (antes 30), si la web no dice otra cosa.
- **Banda · Asistencia**: los eventos agrupados por instancia; con un clic se abre la lista de gente.

### Técnico

- `Council.lua`: líneas nuevas `ln1` (tirada habilitada: reparto;n;tirada;quiénes;segundos), `le1` (cerrada) y `lt1` (cada /roll visto en el chat con su marca: «» cuenta, `rep`, `out`, `late`, `rng`); por el canal `D;…` y `E;…` (solo se aceptan del ML). Una tirada abierta a la vez; se cierra sola a los 60 s o cuando tiraron todos los habilitados. `ns.councilRoll` (llamada desde `Rolls.onRoll`), `ns.councilRoundState`, botones «Habilitar tirada / Cerrar tirada» con menú de quiénes tiran y columna Dados. El sitio ignora las líneas nuevas (`COUNCIL_KINDS`). `FOREVER` oculta Desencantar y el destino por defecto pasa a `bank`.
- `Rolls.lua`: filas `k = "ml"` por reparto/ítem/tirada (`ns.rollsRound` la crea y abre la ventana a quien puede tirar); cada tirada lleva `nc` con el motivo si no cuenta y `winners` la ignora. Con botín maestro, una tirada suelta (sin ítem anunciado ni tirada habilitada) no cuenta. `choiceText` arregla la búsqueda de `T("choice")` (que devolvía un string).
- `UI.lua`: `U.check` (casilla), `U.imgButton` (ícono con tooltip), `U.TEX` (necesidad = `Ability_DualWield`, codicia, paso, dados) y `U.resizable(win, clave, minW, minH, onResize)` con agarre `UI-ChatIM-SizeGrabber` y tamaño en `RebirthTrackDB.winSizes`.
- `Guild.lua`: 4º campo del `gm` = principal puesto a mano («!» = no es alt), que gana a la web y a la nota pública; `setMain`/`mergeInto`/`splitPicked`; la ficha conserva el campo al guardar la nota. Fila de títulos, `showOffline`, desplazamiento con la rueda (`VISIBLE` según el alto). `inactiveDays()` por defecto 14.
- `Raid.lua`: Asistencia en tres niveles (instancia → evento → gente) con `attOpen`; la presencia solo en el evento de hoy.

## [0.19.5] - 2026-12-06

### Para todos

- **Tiradas**: ahora se ven en el orden en que se hicieron (antes, de mayor a menor), cada una con su hora, y la **última resaltada** (flecha y número en dorado). Cada ítem muestra cuándo se tiró, y al pasar el mouse se ven todas con fecha y hora completas.

- Los avisos de **nivel 60** y de **profesión a 300** quedan asegurados en WoW Forever.

### Técnico

- `Rolls.lua`: cada tirada guarda `at` (las de `/roll` al llegar; las de Necesidad/Codicia la primera vez que se ven en `sync`). `summary(e, full)` ya no ordena por número: recorre `e.ch` en orden, antepone `when(at)` («HH:MM», con «dd/mm» si no es de hoy; `full` = «dd/mm/aaaa HH:MM:SS» para el tooltip) y resalta la última. El ganador (arriba a la derecha) se sigue calculando igual.
- `Milestones.lua`: el nivel máximo es fijo por juego (Forever y Era: 60) en vez de `GetMaxPlayerLevel()`, que en Forever (motor de Retail) podía dar 90 y entonces nunca avisaba el 60 ni la profesión a 300. Retail no avisa profesiones (se sacó el tope 600 para 90). Prueba con `WOW_PROJECT_ID = 18`.

## [0.19.4] - 2026-12-06

### Para todos

- Arreglado de verdad: en **WoW Forever** (y Retail), apretar **Esc** daba el error «ha intentado llamar a la función protegida SpellStopCasting».

### Técnico

- La causa real: `Guild.lua` hacía `StaticPopupDialogs = StaticPopupDialogs or {}`; reasignar esa global (aunque sea con el mismo valor) la contamina, y `ToggleGameMenu` la lee al cerrar carteles → `SpellStopCasting` bloqueado. Fuera esa línea. `Loot.lua` reemplazaba `ChatEdit_InsertLink` para el Mayús+clic de reservas: ahora es `hooksecurefunc("HandleModifiedItemClick")`. Ningún archivo escribe globales del juego (revisado con `luac -l`: solo `RebirthTrack*`, `SLASH_*` y entradas de `StaticPopupDialogs`).

## [0.19.3] - 2026-12-06

### Para todos

- **Mis reservas** se entiende mejor: los lugares libres se ven como una ranura vacía con «Libre: Mayús+clic en un ítem para reservarlo» (antes, un signo de pregunta y una raya), y abajo dice que también se puede pegar el link o el número del ítem.

- Arreglado en **WoW Forever** (y Retail): con el addon, **Esc** daba un error («ha intentado llamar a la función protegida SpellStopCasting») y el **libro de profesiones** también, al mostrar los cooldowns. Las ventanas del addon se siguen cerrando con Esc.
- Arreglado: un error en la ventana **Guild** con algunos mensajes del sistema en Forever.

### Técnico

- `Loot.lua`: el espacio libre usa `UI-Backpack-EmptySlot` con borde apagado en vez del `INV_Misc_QuestionMark` que pone `U.icon:SetItem(nil)`; textos `free`/`howTo`, placeholder del campo más claro; ventana 228 de alto.
- Fuera `UISpecialFrames` (UI.lua, Events.lua, Professions.lua): en Forever/Retail 12.0 agregarle frames desde un addon contamina `ToggleGameMenu` (→ `SpellStopCasting` ADDON_ACTION_FORBIDDEN) y los paneles que abre (ProfessionsBook: `CooldownFrame_Set` con valores secretos). `U.escClose(f)`: la ventana toma Esc con `EnableKeyboard` + `SetPropagateKeyboardInput` (en combate no se toca y Esc sigue al juego).
- `Guild.lua` `onSystem`: `CHAT_MSG_SYSTEM` puede llegar como valor secreto (`issecretvalue`): se ignora (`U.secret`).

## [0.19.2] - 2026-12-06

### Para todos

- Arreglado: en **WoW Forever** (y Retail) el addon daba un error al entrar al juego («ha intentado llamar a la función protegida»). Los enfriamientos de la ventana Banda ahora se siguen por los hechizos que lanza la banda.

### Técnico

- `Raid.lua` registraba `COMBAT_LOG_EVENT_UNFILTERED` en todos los clientes; en Retail 12.0 y Forever (`RESTRICTED`, como en RebirthTrack.lua) eso da `ADDON_ACTION_FORBIDDEN`. Ahí usa `UNIT_SPELLCAST_SUCCEEDED` de `player`/`partyN`/`raidN` (en `pcall`, por los valores secretos de 12.0). Los mensajes al canal de banda (`B`/`C`/`R`/`P`) no se mandan durante un jefe en esos clientes y van con `pcall`. Prueba con `WOW_PROJECT_ID = 18`.

## [0.19.1] - 2026-12-06

### Para todos

- Arreglado: la flecha al lado del ganador en **Tiradas** (y en el registro y las reglas de la **Guild**) salía como un cuadradito. Ahora se ve bien.

### Técnico

- La fuente del juego (Friz Quadrata) no trae «→». `U.arrows()` la cambia por la textura de `U.ICON.arrow` al mostrar los textos de Rolls y Guild y los detalles del registro (el dato guardado y el del sitio siguen con «→»). La nota de jefe usa `U.ICON.play` en vez de «▶». Los mensajes que van al chat de banda (consejo) y el aviso de ascensos ya no usan la flecha: no se pueden mandar texturas por el chat.

## [0.19.0] - 2026-12-06

### Para todos

- **Nueva ventana: Banda (/rt banda)**, con cinco pestañas:
  - **Nota**: una nota por jefe (se escribe en la web o acá; el líder y los oficiales la editan). Tu parte va resaltada y, al empezar el jefe, aparece arriba de la pantalla un cartel con solo tus líneas. **Mostrar a la banda** se la abre a todos.
  - **Revisión**: comida, frasco, elixires, buffs, encantamientos, durabilidad y listos de cada uno. **Revisar ahora**, **Revisión de listos** y **Avisar a los que les falta** (le susurra a cada uno lo que le falta). Los que no tienen el addon se ven igual por sus buffs.
  - **Enfriamientos**: elegís qué hechizos importantes seguir (resurrección en combate, Estimular, Bendición de protección, Muro de escudo, Piedra de alma…) y unas **barras flotantes** muestran quién lo tiene listo y cuánto le falta al resto.
  - **Grupos**: los 8 grupos (clic en un nombre y después en otro para moverlo), **Invitar confirmados**, **Invitar titulares**, **Por rango**, **Ordenar según el evento** (tanques y sanadores repartidos, la banca al grupo 8) y **Guardar/Restaurar disposición** por jefe.
  - **Asistencia**: quién del evento está en la banda (la banca cuenta como presente).
- **Barra de marcas (/rt marcas)**: las 8 marcas, Limpiar, **Pull 10** (cuenta en pantalla y en aviso de banda) y Listos.
- **Reservas de botín (/rt reservas)**: reservás hasta 2 ítems por evento (Mayús+clic en el ítem, o en la web). En **Tiradas** cada ítem dice «reservado ×2» y quiénes, y el **tooltip de cualquier ítem** muestra quién lo reservó, quién ya lo tiene, quién lo pidió y no le tocó, y quién ya ganó algo esta semana (+1).
- **Historial del consejo (/rt historial)**: lo que recibió y pidió cada uno en las últimas 8 semanas (del sitio) más lo de esta noche. En el reparto, cada candidato muestra +1 si ya ganó algo esta semana y un clic abre su historial.
- **Nueva ventana: Guild (/rt guild)**: miembros con sus **alts juntos**, cuándo entró cada uno, última conexión y asistencia, y una **ficha** con quién lo invitó, historial de rangos, notas, profesiones y Discord. **Registro** de entradas, salidas, expulsiones, regresos, ascensos, notas y niveles. **Inactivos** (los alts de alguien activo no cuentan) y **Ascensos sugeridos** según las reglas que define el GM en la web (el botón asciende de a un paso).
- **Todo se ve igual para todos y en vivo**: cada cambio viaja al instante por la guild entre los que tienen el addon, y la app lo sube a la web al cerrar sesión o el juego. Lo que se edita en la web llega al juego por la app. Los nombres se muestran siempre completos.

- **Cooldowns de profesión bien anotados**: el **Salero** de Peletería (Sal de roca profunda refinada) ahora se registra, aunque no sea una receta. Los cooldowns de recetas (Paño lunar, transmutaciones…) se leen al entrar al juego sin abrir la ventana de la profesión, y cuando vuelven a estar listos se muestran «listos» en vez de desaparecer.

### Técnico

- `Shared.lua` (nuevo): un formato único para los datos compartidos, `sx1;kind;key;at;guid;nombre;data` (key/data con `%` para `; | " \ \n \r \t`), en `RebirthTrackDB.shared`. Gana la más nueva por kind+key; `data` vacío es borrado. Clases: `bn` nota, `rs` reserva, `gl` registro, `gm` ficha, `gd` disposición, `cs` hechizos seguidos, `pr` reglas, `rv` revisión. Permisos: `bn gm gd cs pr` solo oficiales (`ns.isOfficerName`, exportada de Requests.lua), `rv` solo el propio. Canal: `Z;línea`, en trozos `U;tag;i;n;parte` (> 240 bytes), saludo `N;hora` con respuesta de hasta 80. Lo de la web llega en `RebirthTrackShared` (Plans.lua). Detalle en `docs/shared-sync.md`.
- `Raid.lua` (nuevo): canal de la banda (`RAID`/`PARTY`) para lo del momento: `B;key` (mostrar nota, de líder/ayudante/oficial), `C;` (pedir revisión), `R;comida,frasco,elix,buffs,sinEncantar,durabilidad,listo`, `P;segundos`. Enfriamientos por `COMBAT_LOG_EVENT_UNFILTERED` (`SPELL_CAST_SUCCESS`, por id o por nombre: Classic no da ids). Grupos con `SetRaidSubgroup`/`SwapRaidSubgroup` de a un paso.
- `Guild.lua` (nuevo): registro por diferencias entre fotos de la lista (rango, nivel en múltiplos de 10 y al máximo, notas) y por los avisos del juego (`ERR_GUILD_PROMOTE_SSS`, `ERR_GUILD_DEMOTE_SSS`, `ERR_GUILD_REMOVE_SS`, `ERR_GUILD_INVITE_S`, con formatos posicionales). Key `tipo|nombre|AAAAMMDD` para que varios observadores no dupliquen. Lo del sitio por miembro en `RebirthTrackGuildWeb` (`gw1`).
- `Loot.lua` (nuevo): reservas `rs` (`evento|GUID` → `id,id`), tooltip por `TooltipDataProcessor` o `OnTooltipSetItem`, Mayús+clic con `ChatEdit_InsertLink`; historial de `RebirthTrackLootHistory` (`lh1`) más los ganadores de Tiradas.
- Ventana principal más alta con cuatro mosaicos nuevos (Banda, Guild, Historial, Reservas) y los comandos `banda`, `nota`, `revision`, `grupos`, `enfriamientos`, `asistencia`, `marcas`, `pull`, `guild`, `registro`, `inactivos`, `ascensos`, `historial`, `reservas`.
- Cooldowns de profesión (`cd1`): `saveCooldowns` fusiona con lo anotado en vez de reemplazar (la lectura solo es fuente de los ids que trae; lo que no trae y pasó, queda con la hora vencida = «lista»). `scanCooldowns` lee cada receta `s<id>` de `r1` con `GetSpellCooldown`/`C_Spell.GetSpellCooldown` (descarta ≤60 s, el GCD) y los ítems de `ITEM_CD` (Salero 15846 → Peletería por `GetSpellInfo(2108)`) con `GetItemCooldown`, si están en las bolsas. Corre al entrar y con `SPELL_UPDATE_COOLDOWN`/`BAG_UPDATE_COOLDOWN` (cada 20 s como mucho, fuera de combate). Antes Encantamiento y cerrar la ventana borraban lo anotado.

## [0.18.0] - 2026-12-06

### Para todos

- **Eventos (/rt eventos): la lista en columnas**: Tanques, Sanadores, DPS melee y DPS a distancia, cada una con su cupo y una barra que se llena. Cada nombre se puede tocar: tooltip con rama, lugar y asistencia, y un menú para **susurrar** o **invitar**.
- **El GM y los oficiales organizan desde el juego**: en el menú de cada nombre aparecen **Confirmar**, **A la banca**, **Restablecer**, **Subir**, **Bajar**, **Rechazar** y **Quitar**. El cambio se ve en el momento y llega al sitio y al anuncio de Discord (por la guild, hasta alguien con la app). También se puede seguir haciendo todo desde la web.
- **Invitar confirmados / Invitar titulares** (GM y oficiales): invita a la banda a los de la lista que no están en tu grupo y arma la banda sola si hace falta.
- **Nueva ventana: Tiradas (/rt tiradas)**: cada ítem que se tira esta noche (Necesidad/Codicia o /roll) con quién ganó y todas las tiradas. Tiene un botón **Tirar** (1-100) abajo y en cada ítem que se está tirando; en los de Necesidad/Codicia, los botones del juego mientras la tirada esté abierta. Se abre sola al empezar una tirada (se puede apagar).

### Técnico

- `ev1` lee el id de cada inscripción (campo 13, sitio 0.9.76). Las decisiones van como `ed1;evento;inscripción;acción;hora;GUID;nombre` (acciones `c b d r u w x`) por el canal (`O;`), se guardan en `eventsData.decisions` y se reenvían en la respuesta a `G`. El sitio valida que el GUID sea de alguien que organiza; el addon solo muestra el menú si `ns.iAmOfficer()` (exportada desde Requests.lua).
- `withDecisions(e)`: la lista del sitio con las decisiones más nuevas que `e.changed` encima (marcadas `pending`, con `*`); cuando el sitio las refleja dejan de aplicarse. `pruneDecisions()` saca las de eventos que ya no están o de hace más de 3 días.
- Invitaciones: cola con `C_PartyInfo.InviteUnit`/`InviteUnit`; sin grupo invita 4, en grupo lleno pasa a banda (`ConvertToRaid`) y sigue en `GROUP_ROSTER_UPDATE`. La cola vence a los 3 minutos.
- `Rolls.lua` (nuevo): Collect.lua avisa con `ns.rollsChanged("open"|"choice"|"close", r)` (y guarda el `rollID` de `START_LOOT_ROLL` para `RollOnLoot`). Los `/roll` se leen de `CHAT_MSG_SYSTEM` con `RANDOM_ROLL_RESULT` y van al último ítem anunciado (aviso de banda, líder o un mensaje que pide tirar) dentro de 90 s; cuenta la primera 1-100 de cada uno. Historial en `RebirthTrackDB.rollsLog` (80 entradas, se ve lo de las últimas 12 h).
- Mosaico «Tiradas» en la ventana principal y `/rt tiradas` (`rolls`, `roll`, `dados`).

## [0.17.0] - 2026-12-06

### Para todos

- **Eventos (/rt eventos): cómo vas**: además de la rama elegís **Voy**, **Tarde**, **Tentativo** o **Banca**. Si ya estás anotado, tocar uno lo cambia en el momento. Y está **No voy**, para avisar que no vas.
- **No te pide anotarte si ya lo estás**: si te anotaste por Discord o la web, o con otro personaje de tu cuenta, el addon te lo dice («Ya estás anotado con…») y no te marca el evento como pendiente.
- La lista muestra quién llega **tarde**, los **tentativos** aparte y quiénes **no van**. Todo queda en sincronía con Discord y la web.

### Técnico

- `es1` suma la intención (`y/l/t/b`) en el campo 11 y el estado `n` (no voy). `ev1` lee la intención por persona (campo 11) y los ausentes (campo 12) del sitio 0.9.75.
- `myStatus(e)` junta la línea propia, la lista del sitio y los otros personajes de la cuenta (`eventsData.mine`, que se guarda al entrar y al anotarse). Lo más nuevo manda: lo local contra `e.changed` del sitio. La usan el detalle, el botón de cada evento y el aviso del mosaico.
- Si una línea nueva cae en el mismo segundo que la anterior, la hora sube uno (`newer()`), también al anotarse; así cambiar la asistencia enseguida no se pierde.

## [0.16.6] - 2026-12-06

### Para todos

- **Eventos (/rt eventos)**: si te das de baja y te volvés a anotar, el addon te pregunta de nuevo cómo vas (rama y si es alternativo) en vez de reusar lo que habías marcado antes. Con la doble spec, cada evento puede ser distinto.

### Técnico

- `leave()` limpia `pickSpec`/`wantAlt` de la ventana si la baja es del evento abierto. El estado de la ventana (`win, sel, wantAlt, pickSpec`) se declara antes de `signUp`/`leave`, para que no queden como globales.
- `ns._events.pick()` expone ese estado a los tests; `tests/run.lua` verifica que la baja lo olvida.

## [0.16.5] - 2026-12-06

### Para todos

- **Eventos (/rt eventos), como el anuncio de Discord**: la lista de anotados ahora separa **Tanques**, **Sanadores**, **DPS melee** y **DPS a distancia**, con el ícono de la clase y el número de orden de llegada de cada uno. Arriba de cada evento se ve cuántos DPS van de melee y cuántos de rango.

### Técnico

- `Events.lua`: `groupOf` (DPS melee = armas, furia, reprensión, asesinato, combate, sutileza, mejora y feral; igual que `MELEE_SPECS` de `shared/eventSignup.ts` del sitio; las claves no se repiten entre clases, así que no hace falta la clase) y `classTex` (atlas `UI-Classes-Circles` con `CLASS_ICON_TCOORDS`). `counts` suma «melee N · rango N» de los titulares y confirmados. El formato `ev1` no cambia.
- Arreglo: el color de clase en la lista se redondea antes de `%02x` (en Lua 5.3 un número no entero cortaba con «no integer representation»).
- Tests: la lista del detalle con los cuatro grupos y el orden de llegada.

## [0.16.4] - 2026-12-04

### Para todos

- **Ventana de profesión ancha y prolija**: el fondo se estira con la ventana (no quedan franjas de otro tono a la derecha), la lista de recetas y la ficha de la receta se reparten el lugar extra, y con muchos componentes la 2ª columna se corre a la derecha: los nombres («Madeja de paño de seda», «Hebilla de hierro»…) ya no quedan cortados.
- El checkbox y la cantidad para pedir a la guild van al final de cada columna, alineados entre sí.

### Técnico

- `BankCraft.lua` · `widenModern` (solo Forever, `WOW_PROJECT_CAMELOT`), armado sobre `Blizzard_Professions/Camelot` (Forever): ventana 750, lista 304 (`OverrideArt`), formulario 360 (lo repone cada `Refresh`), fondo `Profession-Background-Template2` y marco `common-insideframe` de tamaño fijo, huecos de 160 (`OnReagentSlotCreated`) en una grilla vertical de 4 que separa columnas por el ancho del primer hueco + 5.
- Ventana y fondo +160 (`widenBy`, acotado a la pantalla); lista +40; formulario y su marco +120 (`widenSplit`). Con más de una columna, cada hueco +60 y se reubica en x = columna × (ancho + 5) (`columnX`), sin llamar a la grilla del juego.
- `ensureWider` recuerda el ancho del juego y lo que se sumó, y reaplica si el juego lo repone. Con 1 columna los huecos vuelven a su ancho; minimizada no se toca. Se reaplica al instante con `hooksecurefunc` en `CraftingPage.Refresh` y `SchematicForm.Init`, y además en el repaso de 0,25 s.
- `Requests.lua` · `pickerLayout`: con más de una columna, el picker va al final de la columna (alineado) y `slot.Name` toma el ancho restante (2 líneas).
- Arreglo: el borde derecho se perdía si el formulario no lo informaba (`ipairs` cortaba en el primer `nil`).
- Tests: reparto y pantalla 1920×1080, ventana/fondo/lista/formulario/marco, huecos y 2ª columna corrida, reaplicación tras el reset, 1 columna y minimizada; pickers alineados al final de cada columna.

## [0.16.3] - 2026-12-04

### Para todos

- **«(+Vendedor)» en las recetas**: si todo lo que te falta para una receta se compra en un vendedor (hilos, tintes, aguas, especias…) y lo demás lo tenés en el bolso o en el banco, la receta se marca «(+Vendedor)» con cuántas podés hacer. Si además usa lo del banco, dice «(+Banco +Vendedor)». Con el mouse encima: qué comprar, cuántos y cuánto cuesta en total (con los precios que la guild ya vio en los vendedores).
- **Etiquetas más prolijas**: «(+Banco)», «(+Parcial Banco)» y «(+Vendedor)» ahora van alineadas contra el borde derecho de la lista de recetas; si el nombre es largo, se acorta para que no se pisen.
- **Ventana de profesión más ancha** (la de Forever): un poco más ancha para que entren bien los componentes, el pedido a la guild y las etiquetas. Nunca se sale de la pantalla.
- **Pedidos en recetas con muchos componentes**: cuando los componentes van en 2 columnas, el checkbox y la cantidad para pedir a la guild quedan al lado de cada componente, dentro de su columna. Antes los de la izquierda caían encima de los de la derecha y los de la derecha quedaban afuera de la ventana. Con el mouse sobre el checkbox, si ese componente se vende, dónde y a cuánto.

### Técnico

- `BankCraft.lua` · `calc`: los componentes con `ns.vendorInfo` cuentan como disponibles. Si con eso se hacen más que con bolso + banco, devuelve `{ vendor = true, total (nil si todo es de vendedor), target, usesBank, cost, unknownCost, lines }` (`vendorResult`). El costo suma `price × cantidad` de lo visto en vendedores; lo de la lista fija (sin precio) se avisa aparte. `refresh`/`refreshModern` calculan aunque no haya banco anotado (`totals = {}`), para que el vendedor sirva con el bolso solo.
- `BankCraft.lua` · `place`: la etiqueta se ancla `RIGHT` de la fila (−4) en vez de detrás del texto; el nombre se achica a `ancho − 24 − [n] − etiqueta − 6 − 4` (mínimo 60).
- `BankCraft.lua` · `widenModern` (en el ticker de la ventana nueva, fuera de combate, solo con `CraftingPage` visible): `ProfessionsFrame` +160 (acotado por `widenBy` al ancho de `UIParent` − 8 desde su borde izquierdo), `RecipeList` +60 y `SchematicForm` el resto si tiene un solo punto de anclaje. Recuerda el ancho que puso (tabla débil) y vuelve a ensanchar si el juego lo resetea. Clásicas sin cambios. `Vendors.lua` expone `ns.vendorCoins`.
- `Requests.lua`: con más de una columna, `modernLayout` lee la geometría real (`GetLeft` del hueco y del nombre, ancho del texto, borde derecho del form/ventana) y `pickerLayout` (pura) detecta las columnas por el `left` de los huecos. Pega el picker al final del texto y achica `slot.Name` si no entra (ancho original guardado y devuelto al volver a 1 columna, cambiar de receta o apagar los pedidos). Con 1 columna, ventana clásica o sin geometría, el anclaje de siempre. El tooltip del checkbox suma `ns.vendorText`.
- Tests: «(+Vendedor)» con banco/bolso/todo de vendedor/falta algo que no se vende/ya alcanza, costo con y sin precio; etiqueta anclada a la derecha y nombre achicado; `widenBy` en 1920×1080 (UIParent 1365) y en pantalla chica; `widenModern` (no re-ensancha, re-aplica tras reset, formulario anclado se estira solo); posiciones de los 5 componentes de «Cinturón de seda azur» en 2 columnas.

## [0.16.2] - 2026-12-04

### Para todos

- **La alerta ya no sale repetida**: quien mandaba una prueba (`/rt alerta`) la veía una vez al mandarla y otra vez un ratito después. Ahora se ve una sola vez.
- **Nombre completo en la alerta**: se muestra siempre «Nombre Apellido» (por ejemplo «Baldor Dwimorberg»), no solo el nombre.

### Técnico

- `Milestones.lua`: `onMilestone` descarta los mensajes `M` cuyo nombre es el propio. El juego devuelve los mensajes de addon propios por GUILD y en Forever el remitente llega como «Nombre Apellido», que el filtro general de `RebirthTrack.lua` (contra `UnitName`, solo el nombre) no reconoce. Los logros reales ya lo frenaba el dedupe de 10 min; las pruebas no pasan por ese dedupe.
- Nombre: `myName()` usa `GetUnitName("player", true)` y, si viene sin apellido, lo saca de la lista de la guild por GUID (`GetGuildRosterInfo`, campo 17), que en Forever trae «Nombre Apellido». Se usa al mandar (mensaje `M` y aviso local), para los permisos de la prueba y para descartar el eco.
- Tests: eco de Baldor (nivel y profesión) sin aviso extra; con `GetUnitName` = «Baldor», el aviso y el mensaje salen como «Baldor Dwimorberg».

## [0.16.1] - 2026-12-04

### Para todos

- **Prueba del aviso de logros**: el GM y Baldor pueden mandar a toda la guild una alerta de prueba con `/rt alerta` (nivel 60) o `/rt alerta profesion` (300 en Herrería), para ver cómo se ve. Sale marcada como «[Prueba]».

### Técnico

- `Milestones.lua`: `/rt alerta [profesion]` (también `alert`, `prueba-alerta`) → `ns.milestoneTest`. Mensaje `M;t;l;nivel;Nombre Apellido` / `M;t;p;habilidad;Nombre Apellido;clave`.
- Permiso: rango 0 de la guild (`GetGuildInfo` para el propio, `GetGuildRosterInfo` para otros) o «Baldor Dwimorberg» (`TESTERS`). El que recibe lo vuelve a comprobar y exige que el nombre de pila del remitente coincida con el del mensaje (nadie más dispara avisos en pantallas ajenas). Las pruebas no pasan por el dedupe de 10 min.
- Tests: sin permiso (oficial), Baldor manda nivel y profesión, recibir con y sin `-reino`, suplantación, GM por rango 0.

## [0.16.0] - 2026-12-04

### Para todos

- **Festejos de la guild**: cuando alguien llega a nivel 60 o sube una profesión al máximo (300), todos los conectados con el addon ven un aviso grande en el centro de la pantalla, como los de los campos de batalla, con sonido y una línea en el chat. Por ejemplo: «Baldor Dwimorberg llegó a nivel 60» o «Baldor Dwimorberg llegó a 300 en Herrería».
- Se avisa una sola vez y solo al lograrlo: lo que ya tenías antes de actualizar el addon no se anuncia.

### Técnico

- `Milestones.lua` nuevo (en los 6 `.toc`). Mensaje `M` por el canal RTK1/GUILD: `M;l;nivel;Nombre Apellido` y `M;p;habilidad;Nombre Apellido;clave` (claves de `shared/professions.ts`). El nombre sale de `GetUnitName("player", true)` (en Forever, «Nombre Apellido»).
- Nivel: `PLAYER_LEVEL_UP` al llegar a `GetMaxPlayerLevel()` (60). Profesiones: `SKILL_LINES_CHANGED`, `CHAT_MSG_SKILL` y `TRADE_SKILL_SHOW` (con 1 s de espera); lee `GetSkillLineInfo` por nombre (Classic: deja afuera las armas, que también llegan a 300) o `GetProfessions`/`GetProfessionInfo` por línea de habilidad (Forever). Tope por nivel máximo: 60 → 300 (70 → 375…); en Retail no avisa profesiones.
- Sin repetir: `RebirthTrackDB.milestones[guid] = { seen, l, p = { clave = nivel } }`. La primera lectura solo anota; se avisa al cruzar el tope desde abajo. Del lado del que recibe, el mismo aviso dentro de 10 min se muestra una vez.
- Aviso: `RaidNotice_AddMessage(RaidBossEmoteFrame, …)` (como los de BG; si no está, `RaidWarningFrame` o `UIErrorsFrame`), `PlaySound(SOUNDKIT.RAID_WARNING)` y `ns.say`. Con íconos del juego (estrella de banda e ícono de la profesión): WoW no dibuja emojis. No tiene opción para apagarlo, a pedido.
- Tests: foto inicial sin aviso, 299 → 300 una vez, armas afuera, nivel 59/60, Forever por `GetProfessions` con «Nombre Apellido», recibir (dedupe, inválidos) y en inglés.

## [0.15.2] - 2026-12-02

### Para todos

- **Tiradas de botín en WoW Forever**: ahora se anota quién eligió Necesidad, Codicia o Paso, el número que sacó cada uno y quién ganó. Hasta ahora todas las tiradas quedaban «sin resolver» en el sitio.
- **El botín de instancias se anota de verde para arriba** (antes, solo de azul para arriba).

### Técnico

- `Collect.lua`: los textos `LOOT_ROLL_*` del motor nuevo empiezan con `|HlootHistory:%d|h[Botín]|h: `, que agrega un argumento al principio y corría los roles (`who` = id del historial, sin ítem → se descartaba todo). `fmtPattern` saca ese prefijo y resta su cantidad de argumentos a los posicionales; `onRollMsg` lo saca del mensaje.
- `lt1` con calidad ≥ 2 (era ≥ 3).
- `RebirthTrackDB.lootUnmatched`: últimos 20 mensajes del chat de botín con un ítem que no se entendieron (sin colores ni links), para diagnosticar desde el archivo subido.
- Tests: tiradas con el prefijo (posicional y no), todos pasan, muestras sin repetir; verdes en `lt1`.

## [0.15.1] - 2026-12-01

### Para todos

- **Eventos de la guild se ve prolijo**: el nombre del evento ya no trae los asteriscos ni los cuadraditos de los emojis de Discord, y cada fila muestra el nombre y la fecha en una línea, sin pisarse. Arriba queda un aviso corto para anotarte por Discord en #calendario-raids; el link entero aparece al tocar **Copiar link**. La barra vacía de abajo ya no se ve en la lista.

### Técnico

- `Events.lua`: `cleanText(s, max)` saca escapes `|`, caracteres fuera del plano básico (emojis), símbolos/dingbats U+2600–27BF y U+2B00–2B3F, selectores de variante, ZWJ, markdown (`* _ ~ \``) y emojis propios `<:x:id>`; colapsa espacios y corta por caracteres UTF-8 con «…». `eventName` lo usa (fila, detalle y mensajes) y `subtitle` no repite la instancia.
- Filas: `t1`/`t2` con alto fijo, `SetWordWrap(false)` y `SetMaxLines(1)`. Cabecera sin URL (máx. 2 líneas); la URL queda solo en el cuadro de copiar. El pie (`win.foot`) se muestra solo en el detalle.
- Tests: limpieza del nombre, subtítulo, cabecera sin link, pie oculto en la lista y link en el cuadro de copiar.

## [0.15.0] - 2026-12-01

### Para todos

- **Eventos de la guild**: en la ventana principal hay un mosaico nuevo, **Eventos** (también `/rt eventos`), con los eventos abiertos (por ejemplo, Onyxia), los cupos por rol y quién está anotado. Te anotás con el personaje que tenés conectado eligiendo **¿Cómo vas?** (por ejemplo «DPS Sombras» o «Sanador Sagrado»). Si es un personaje de reserva, marcás **Alternativo**. También te podés bajar.
- La inscripción viaja por la guild hasta alguien que tenga la app, así llega al sitio aunque vos no la tengas. Lo recomendado igual es anotarse por **Discord** en #calendario-raids, que te avisa cuando el organizador te confirma: la ventana trae el link para copiar.

### Técnico

- `Events.lua` nuevo. Formatos compartidos con `shared/eventSignup.ts` del sitio: `ev1` (evento, del sitio al juego: Plans.lua `RebirthTrackEvents` y de addon en addon) y `es1` (inscripción, del juego al sitio: `RebirthTrackDB.eventsData.signups`, lo sube la app). Las recibidas por el canal se guardan con `@remitente;` adelante.
- Canal RTK1: `A;ev1;…` (evento), `S;es1;…` (inscripción) y `G;desde` (al entrar; responde con hasta 10 eventos y 30 inscripciones abiertas). Gana siempre la línea más nueva; un evento borrado en el sitio (`x`) no vuelve con una línea vieja, y lo que Plans.lua ya no lista se saca.
- La tabla de ramas por clase (rol + rama de Forever) está duplicada a propósito de `SPECS` en el sitio; Chamán Mejora y Druida Combate feral también pueden ir de tanque.
- Ventana principal: una fila más de mosaicos (`UI_H` 492), con contador de eventos abiertos sin anotarse.

## [0.14.2] - 2026-11-30

### Para todos

- **Tiradas y botín de instancias en WoW Forever**: desde la 0.14.0 el addon no anotaba ninguna tirada ni el botín raro o mejor de las mazmorras y bandas en Forever, aunque fueras con todo actualizado. Ahora sí: quién eligió Necesidad, Codicia o Paso, qué sacó cada uno, quién ganó y quién se llevó cada ítem llegan al sitio.

### Técnico

- `Collect.lua`: `quality(link)` solo entendía el color hex (`|cffa335ee`). El cliente de Forever (motor nuevo, build 1.60.x, igual que retail desde la 11.1.5) colorea los links con `|cnIQ4:`, así que todo daba calidad 0 y se cortaba en el umbral de `lt1` (≥3) y de `rl1` (≥2). Ahora lee `|cnIQ<n>:` y `|cnITEM_QUALITY<n>_COLOR:`, después el hex, y si no, le pregunta al juego (`C_Item.GetItemQualityByID`, `GetItemInfo`).
- Evidencia: en el sitio no había ningún `lt1` ni `rl1` en `game_events`, y los últimos `RebirthTrack.lua` subidos (addon 0.14.1, sesiones con jefes en Forever) tenían `relay` vacío y cientos de `bf1`: la app y la web los habrían recibido, el addon no los anotaba.
- Pruebas en `tests/run.lua`: botín y tiradas con links `|cnIQ` y textos en español (verde que no entra como botín, ganador y números), y un link sin color reconocible que resuelve con `C_Item.GetItemQualityByID`.

## [0.14.1] - 2026-11-24

### Para todos

- **Tiradas de botín en mazmorras**: cuando sale un ítem y el grupo tira dados, el addon anota quién eligió Necesidad, Codicia, Desencantar o Paso, qué número sacó cada uno y quién lo ganó (también lo verde). Se ve en el sitio, en Botín → «Tiradas en mazmorras» (por corrida) y en la ficha de cada personaje.
- **Ya no hace falta tener la app**: las tiradas y el botín de las instancias viajan de addon en addon por la guild hasta llegar a alguien que sí tenga la app, y de ahí al sitio. Alcanza con cruzarse conectado con otro de la guild que tenga el addon (dentro de los 14 días).

### Técnico

- `Collect.lua`: `rl1` y `lt1` se comparten por el canal (`D;…`) al anotarse. Lo recibido va a `events` con `@remitente;` una sola vez (índice `RebirthTrackDB.relay[línea] = cuándo se conoció`), y en cada `E;desde` se reenvía lo conocido después de `desde` (hasta 20 por pedido, sin repetir lo que otro mandó durante la espera). Se descarta lo de más de 14 días, lo del futuro y lo que no sea de un jugador; tope de 400 en el índice. Lo anotado con la 0.14.0 entra al índice la primera vez.
- El sitio ya lee `@remitente;` en cualquier línea y junta la misma tirada aunque llegue por varios caminos (web 0.9.60).
- Pruebas del reenvío en `tests/run.lua` (sale por el canal, guardado único, descartes, respuesta al `E;`, olvido a los 14 días).

## [0.14.0] - 2026-11-24

### Para todos

- **Tiradas de botín en mazmorras**: cuando sale un ítem y el grupo tira dados, el addon anota quién eligió Necesidad, Codicia, Desencantar o Paso, qué número sacó cada uno y quién lo ganó (también lo verde). Al subirlo con la app se ve en el sitio, por corrida de mazmorra y en la ficha de cada personaje.

### Técnico

- `Collect.lua`: nuevo evento `rl1` (instancia;dificultad;nombre;ítem;calidad;nombre del ítem;resultado w/p/?;ganador;su elección;su número;jefe;`quién:elección:número,…`), que se anota al cerrarse cada tirada. Se arma leyendo `CHAT_MSG_LOOT` con los textos globales del cliente (`LOOT_ROLL_NEED`, `LOOT_ROLL_ROLLED_*`, `LOOT_ROLL_WON*`, `LOOT_ROLL_ALL_PASSED`, `…_SELF`, `…_NO_SPAM_*`, etc.) en el idioma y el orden de argumentos del cliente (`fmtPattern` respeta `%2$s`); los más específicos se prueban primero. `START_LOOT_ROLL` abre la tirada (`GetLootRollItemLink`) y `ENCOUNTER_END` con éxito deja el jefe, que se asocia si la tirada empezó hasta 5 min después.
- Dos ítems iguales a la vez: cada elección y cada número van a la primera tirada abierta de ese ítem en la que esa persona no figura todavía. Una tirada sin cierre (te fuiste del grupo) se anota a los 15 min con resultado `?`. Solo dentro de mazmorras y bandas, calidad ≥ 2.
- Cada miembro del grupo con el addon anota la misma tirada; el sitio las junta en una.
- Prueba en `tests/run.lua` con los textos en español (uno con argumentos reordenados), todos pasan, ítems repetidos y tirada sin cierre.

## [0.13.5] - 2026-11-23

### Para todos

- **Punto flotando en la pantalla**: cuando alguien de la guild se conectaba, su punto del mapa aparecía en el medio de la pantalla aunque el mapa estuviera cerrado. Ahora solo se ve dentro del mapa.

### Técnico

- `Positions.lua`: `dot()` crea el marco oculto (en WoW un `CreateFrame` nuevo arranca visible y, sin anclas de HereBeDragons con el mapa cerrado, quedaba en el centro de `UIParent`); `drawPins()` oculta todos los puntos antes de volver a ponerlos. HereBeDragons los muestra al anclarlos al mapa abierto (`worldmapProviderPin:OnAcquired`).
- Prueba: con el mapa cerrado ningún punto queda visible.

## [0.13.4] - 2026-11-23

### Para todos

- **Pedidos en Forever**: el addon no reconocía tus propios pedidos (en Forever el juego no da el reino). Por eso «Mis pedidos» quedaba en 0, cada clic en «Solicitar a la Guild» creaba un pedido nuevo en vez de tildarse y los botones Trasladar, Vence, Resuelto y Cancelar no hacían nada. Ahora un clic pide, el siguiente cancela, y los botones funcionan.
- **Pedidos repetidos**: al abrir /rt pedidos (o al tildar un componente) se deja uno solo por persona y receta; los repetidos se cierran como cancelados.
- **Admins del sitio = GM**: los admins de rebirthknights.fun tienen en el addon los mismos permisos que el GM (revisar pedidos y armar la lista de revisores), aunque en la guild sean oficiales. Hace falta la app actualizada (escribe esa marca en Plans.lua).
- Si un botón de la ventana de pedidos no puede guardar, lo dice en el chat.

### Técnico

- `Requests.lua`: `full()` ya no deja «Nombre-» con el reino vacío (devuelve el nombre solo y limpia guiones de más); `short()`/`key()` toman lo que va antes del primer guion. Antes `full("Nombre-")` daba «Nombre--» y cada `build` sumaba otro: `key(r.who) ~= key(me())` (Mis pedidos, `mineFor`, el checkbox) y `accept` rechazaba el cambio por «otro pedidor». Las líneas viejas con guiones de más se reconocen igual.
- `dedupe()`: abiertos del mismo pedidor y receta (los propios, o todos si revisás) → queda el último tocado y los demás se cierran con `c;…;x`. Corre en `setItem` y al abrir la ventana.
- `isGM` suma los admins de la web: 5º campo `1` en las líneas de `RebirthTrackCouncil.players[juego]` (lo agrega la web 0.9.59; Council.lua ignora el campo). `isReviewer` incluye a `isGM`.
- Botones de la ventana con `pcall`: si fallan o el cambio no se guarda (`nil`), avisan en el chat; `refreshWin` declarado antes para que el refresco no quede en una global nula.
- `newId()` suma un contador y evita ids ya usados: dos pedidos en el mismo segundo podían chocar (1 en 256) y el segundo no se guardaba (también hacía fallar las pruebas de vez en cuando).
- Pruebas: Forever sin reino (líneas viejas con guiones, dedupe, cancelar con el botón, checkbox sin duplicar) y admin de la web como GM.

## [0.13.3] - 2026-11-23

### Para todos

- **Oficiales en cualquier rango**: si el juego te da permisos de oficial (escuchás el chat de oficiales o ves las notas de oficial), el addon te reconoce como oficial para los pedidos aunque tu rango no sea el 0 ni el 1: ves «Pendientes» y «Revisores» y tenés «Resuelto», «Cancelar», «Trasladar» y «Vence» en cada pedido.
- **«Solicitar a la Guild» se tilda siempre**: el checkbox al lado de cada componente pide el material con un clic y lo cancela con otro, aunque tengas una interfaz que cambia cómo se ven los checkboxes. Si algo falla, ahora lo dice en el chat.
- **/rt pedidos diag**: muestra tu rango, si el addon te ve como oficial y la receta elegida, para mandarlo si algo no anda.

### Técnico

- `Requests.lua`: `isReviewer` suma, además de los rangos del consejo (`RebirthTrackCouncil.ranks`, por defecto 0 y 1), los permisos propios del juego (`IsGuildLeader`/`IsGuildOfficer`/`C_GuildInfo.IsGuildOfficer`/`CanViewOfficerNote`/`CanEditOfficerNote`, todo con `pcall`); con ellos, el rango propio y los de arriba pasan a ser de oficial (`officerRanks`). El rango propio sale de `GetGuildInfo("player")`, sin esperar a que cargue la lista de la guild.
- Para que los demás acepten los cambios de ese oficial: los rangos con «escuchar chat de oficiales» de `GuildControlGetRankFlags(i)` (3er valor), solo si el rango 0 lo tiene y el más bajo no (hay clientes que ignoran el índice y devolverían lo mismo para todos).
- El checkbox alterna según el pedido guardado (`mineFor`) y no según `GetChecked()`: con el widget al revés, el clic «destildaba» un pedido inexistente y no se guardaba nada. El `OnClick` va en `pcall` y avisa en el chat si no hay receta, si no se pudo guardar o si hubo un error.
- `/rt pedidos diag` (`ns.requestsDiag`). La pestaña Revisores lista los rangos de oficial efectivos.
- Pruebas: oficial por permisos y por configuración de rangos (con el caso que ignora el índice), checkbox con el widget al revés, aviso sin receta y diagnóstico. El stub de `GetGuildInfo` devuelve el rango del personaje que la prueba simula.

## [0.13.2] - 2026-11-22

### Para todos

- **Pedidos: «Resuelto» o «Cancelado»**: el GM, los oficiales y los revisores pueden cerrar cualquier pedido de la guild marcándolo como resuelto (ya se consiguió el material) o como cancelado. Quien lo pidió también puede cerrar el suyo de las dos formas; destildarlo en la receta lo cancela.
- **Pestaña «Cerrados»** en /rt pedidos: lo resuelto, cancelado o vencido de los últimos 30 días, con su estado. Los revisores ven todos y pueden **Reabrir** uno en la guild; cada miembro ve los suyos.
- El cierre llega a todos los que tengan el addon y a la web, y lo que se cierre en la web llega al juego.

### Técnico

- `Requests.lua`: la línea `rq1` suma al final un campo opcional «cómo se cerró» (`x` cancelado, `r` resuelto), solo con estado `c`. Los addons anteriores lo ignoran y lo siguen viendo cerrado. `build` le hace lugar acortando la receta.
- `setStatus(r, "c", "r"|"x")`; reabrir (`g`) le saca el vencimiento si ya venció. Los permisos no cambian: los revisores cierran cualquiera y quien pidió, solo el suyo.
- Ventana: un cuarto botón por fila, la pestaña `closed` y los botones visibles alineados a la derecha sin huecos (la ventana pasa a 780 de ancho).
- Necesita la web 0.9.58 para guardar y mostrar el «cómo» (con la web anterior, el cierre se ve como «Cerrado»).
- Tests: resuelto y cancelado por un oficial, por quien pidió y por un miembro ajeno (rechazado), reabrir, cierre desde el sitio y los botones de la ventana.

## [0.13.1] - 2026-11-20

### Para todos

- **Plan › Talentos marca lo que ya aprendiste**: el árbol vuelve a cruzar lo gastado en el juego con el plan, como hacía la lista (antes salía todo en 0).
- **El árbol sale entero**: las tres ramas de la clase, cada talento en su lugar y con su ícono, aunque el plan esté pegado de antes y solo traiga lo planeado. Para eso usa el árbol de la clase que deja la app (sitio 0.9.57). Si no lo tiene, avisa que hay que volver a copiar el plan desde el sitio.
- Los íconos salen del juego cuando el talento es tuyo, así no quedan signos de pregunta.

### Técnico

- `Plan.lua`: `local _, token = UnitClass and UnitClass("player")` se quedaba solo con el primer valor (`token` siempre `nil`), así que el árbol armado con el plan nunca leía lo gastado. Ahora `sameClass()`.
- `planTrees()` completa un plan sin el árbol entero (sin talentos de rango 0 ni íconos) con `RebirthTrackTalents.games[juego][CLASE]` (líneas `B`/`T` de Plans.lua). Lo planeado se cruza primero por nombre (español o inglés) y por posición solo lo que no aparece por nombre. Dibuja todas las ramas, también las vacías. Sin el árbol de la clase, devuelve `partial` y la pestaña muestra el aviso.
- `traitNodes()` guarda el hechizo real del nodo y su textura; el ícono y la tooltip del árbol usan el nodo del juego que le corresponde.
- Test: plan pegado viejo de otro personaje de la misma clase con C_Traits de Forever (con y sin el árbol de la clase, y de otra clase).

## [0.13.0] - 2026-11-20

### Para todos

- **El addon le enseña a la web cómo es el juego de verdad**: anota el árbol de talentos real de tu clase y cómo son las recetas que ves en la ventana de la profesión (qué fabrican, cuántos, componentes y de qué color están a tu nivel), y lo comparte con la guild. Con eso la web corrige sola los talentos y las recetas de WoW Forever, que hoy vienen de otras fuentes y no siempre coinciden con el juego.

- **Se compra en el vendedor**: cuando lo que te falta para una receta lo vende un NPC, el addon te lo dice (en «Con lo del banco» de la ventana de profesión, en los materiales del Plan y en el detalle de Profesiones), con el vendedor, la zona y el precio. Lo aprende de los vendedores que abre cualquiera de la guild; los componentes de vendedor conocidos (hilos, tintes, especias, viales, fundentes…) ya vienen anotados.
- **Plan › Talentos como árbol siempre**: aunque el personaje con el que entrás sea de otra clase o el juego no dé los talentos (Forever), el plan se dibuja como árbol (cada talento en su fila y columna, con ícono, rango y flechas de requisito) en vez de una lista. **Plan › Legado** muestra el ícono de cada ventaja y, si el juego no deja leer tu Legado, lo planeado en lugar de «?». Sin caracteres rotos en «Próximo a tocar».
- **«Vincular» desaparece cuando el personaje ya está vinculado**: en su lugar queda la etiqueta «✓ Vinculado» (hace falta la app, que lo trae del sitio).

### Técnico

- `Vendors.lua` (nuevo): en `MERCHANT_SHOW`/`MERCHANT_UPDATE` anota lo de stock infinito y por oro (`RebirthTrackDB.vendors[ítem] = "precio;vendedor;zona;hora"`, precio por unidad) y lo manda por el canal (`V;ítem;precio;vendedor;zona`, solo lo nuevo o con otro precio, hasta 40 por vez); lo que llega se guarda si no se conocía. Lista fija de componentes de vendedor. `ns.vendorText(ítem)` lo usan BankCraft, Plan y Profesiones (y `U.icon` muestra `extra` en el tooltip).
- `Plan.lua`: lee los campos nuevos del plan (sitio 0.9.56: `T` con ícono y requisito, `L` con ícono, y los de rango 0). `planTrees()` arma las ramas con el plan cuando no se puede con `GetTalentInfo` o la clase no coincide (lo gastado, por hechizo o nombre, solo si es la misma clase); tooltip por hechizo. Legado: ícono del plan si el nodo no se leyó, y el rango planeado en vez de «?». «→» cambiado por «de»/«-» (Friz Quadrata no lo tiene).
- Vinculado: `RebirthTrackLinked` de Plans.lua (sitio 0.9.54) por versión; coincide por guid o por nombre y reino (en Forever, apellido). Sin «Vincular», Plan y Banco ocupan la fila de Personaje.
- `Collect.lua`: tipos nuevos que se comparten por el canal, uno por clave:
  - `tt1:<rama>` = `rama;CLASE;nombre;fila:columna:rango máx:id de talento:fila:columna del requisito:nombre:ícono,…` (todos los talentos de la rama, de `GetTalentInfo`/`GetTalentPrereqs`/`GetTalentLink`, al entrar).
  - `rd1:<profesión>` = `profesión;nivel;máx;id:ítem:mín:máx:dificultad:ítemxcantidad.…:nombre,…` (ventana de profesión y de «craft»; dificultad `o|y|g|r`). Si solo cambian los colores, se vuelve a mandar como mucho cada 10 puntos o una vez por hora.
- Lo procesa el sitio 0.9.53.
- Pruebas: `rd1` (componentes, dificultad, que se comparta y que un punto más no se reenvíe), `tt1`, vendedores (lo que se anota, lo limitado, el canal y la lista fija) y vinculado.

## [0.12.1] - 2026-11-20

### Para todos

- **Plan › Resumen › Materiales**: botones para ver los de una sola profesión («Todas» o cada una del plan) y **«Solo lo que falta»**, que saca los materiales de los niveles que ya pasaste (del paso en el que estás cuenta la parte que te queda). Queda elegido para la próxima vez.

### Técnico

- `Plan.lua`: `remainingMats()` suma los componentes de los pasos que terminan arriba del nivel actual (el paso a medias, proporcional) con el catálogo de `Professions.lua` (`ns.catalogReagents`). Si alguna receta no está en el catálogo, va el total de la ruta y se avisa. El filtro queda en `RebirthTrackDB.ui.planMats`.
- `refresh` declarado antes de `drawSummary` (lo usan los botones nuevos).

## [0.12.0] - 2026-11-20

### Para todos

- **Profesiones de la guild en el juego** (mosaico «Profesiones» o `/rt profesiones`), como la página de la web:
  - **Por profesión**: quién la tiene, con su barra de habilidad, cuántas recetas sabe y sus cooldowns («Transmutar: lista»), ordenado por nivel, recetas o nombre.
  - **Recetas de la guild**: todas las recetas de la profesión (las que no sabe nadie, en gris), con buscador, orden, nivel, personajes y «Solo adquiridas». Al elegir una ves el nivel que pide, los colores, los componentes (y cuántos tenés), cómo se consigue y quién la sabe hacer. «Pedir materiales» le pide a la guild lo que te falta.
  - **Clic derecho en un nombre**: susurrar, invitar al grupo o copiar el nombre.
  - El catálogo completo llega con la app; sin la app se ven las recetas que sabe alguien de la guild.
- **Tu posición se comparte siempre** con la guild (para el mapa del juego y el del sitio): ya no se puede apagar.
- En la ventana principal «Estado» pasó a ser un botón de abajo y «Vincular» va con lo tuyo.

### Técnico

- `Professions.lua` (nuevo): arma las profesiones con lo que llegó por el canal (`p1`, `sk1`, `r1:*`, `cd1:*` de `RebirthTrackDB.data`, solo personajes de la guild y de la misma versión) y el catálogo `RebirthTrackCatalog` de Plans.lua (sitio 0.9.51, `shared/addonCatalog.ts`). Limpia las listas mezcladas como `cleanRecipeList` del sitio (catálogo, venenos y mayoría de la guild). Menú propio para el clic derecho y los desplegables.
- `Requests.lua`: `ns.requestReagents(receta, componentes)` pide lo que falta de cada componente.
- Posición: `sharePos()` siempre es verdadero; sin el chip «Posición» ni la opción; `/rt posicion` solo avisa.
- Pruebas: profesiones de la guild (miembros, limpieza, filtros, sin catálogo, ventana y menú) y la posición siempre compartida.

## [0.11.4] - 2026-11-19

### Para todos

- **Los pedidos de materiales ahora le llegan al GM y a los oficiales.** En WoW Forever un pedido tildado en la receta se quedaba solo en la PC de quien lo hizo: el GM y los oficiales no lo veían en «Pendientes». Además, al conectarte ahora siempre recibís los pedidos abiertos de los que están conectados.

### Técnico

- `Requests.lua`: `key()` identifica por nombre sin reino. En Forever el reino del remitente de `CHAT_MSG_ADDON` no coincide con el de `GetNormalizedRealmName`, así que `onQ` descartaba los `Q;` de otros (`key(by) ~= key(sender)`). Las posiciones (`Collect.lua`) no comparan y por eso viajaban.
- `reply()` / `R;`: cada uno reenvía siempre sus pedidos abiertos al que entra; con solo `r.at > desde`, si el que entraba tenía cualquier cambio más nuevo, nunca recibía los anteriores.
- Pruebas: pedido de Forever con remitente de otro reino y puesta al día con «desde» más nuevo.

## [0.11.3] - 2026-11-19

### Para todos

Todo lo nuevo desde la 0.9.6 (las 0.10 y 0.11 se probaron antes con el GM):

- **Interfaz nueva en todas las ventanas**: fondos casi opacos que se leen sobre cualquier escenario, tablas con columnas, íconos de los ítems con el color de su calidad y barras de avance. La ventana que tocás pasa adelante y Esc las cierra a todas.
- **Ventana principal en mosaicos**: tu personaje y si se está registrando arriba, Mazmorras y Posición como botoncitos, y cada ventana del addon es un mosaico con ícono. «Pedidos» muestra cuántos esperan revisión. Al pasar el mouse por «Registrar» explica qué se registra.
- **Pedidos de materiales a la guild**: en la ventana de profesión, al lado de cada componente, tildá «Solicitar a la Guild» y elegí la cantidad (propone lo que te falta, descontando bolsas y banco). El GM, los oficiales y los revisores los trasladan a toda la guild desde «Pedidos de la guild» (`/rt pedidos`) o desde la web.
- Lo que pide la guild aparece en el tooltip del ítem («Requerido por la guild» y quién); **Alt+clic** abre los nombres para copiar, y te avisa al ir a vender o destruir algo que alguien necesita.
- **Plan del personaje**: los talentos como el árbol del juego y el Legado con sus 3 ramas (Aventura, Ingenio y Oficios).
- **Banco personal** con buscador que resalta lo que coincide y filtros (Componentes, Equipo, Consumibles, Pedidos).
- **Opciones** agrupadas, con «Opacidad del fondo» y para apagar los pedidos o lo del banco en las recetas. En combate se abren solas al terminar la pelea.

### Técnico

- `ns.openOptions()`: con `InCombatLockdown()` no llama a `Settings.OpenToCategory` (es protegida: `ADDON_ACTION_BLOCKED` con `OpenSettingsPanel()`); espera `PLAYER_REGEN_ENABLED` y reintenta. Texto `optCombat` (es/en).
- La ventana principal entra en `UISpecialFrames` (sin `noEsc`); al ocultarse guarda `ui.shown = false`.

## [0.11.2] - 2026-11-19

### Para todos

- Con varias ventanas del addon abiertas ya no se mezclan: la que tocás (o abrís) pasa adelante entera y las demás quedan detrás.

### Técnico

- `UI.lua`: todas las ventanas en la capa `HIGH` con `SetToplevel(true)` y `Raise()` al abrirlas, al hacer clic y al arrastrarlas (antes tenían capas distintas, MEDIUM/HIGH/DIALOG, y el mismo nivel, así que los botones de una se veían sobre la otra). Se ignora `opts.strata`.

## [0.11.1] - 2026-11-19

### Para todos

- Los botones de Mazmorras y Posición muestran bien la tilde cuando están prendidos (antes salía un cuadradito), y lo mismo en Rangos y en el Plan.
- El botón «Registrar» / «Detener» explica al pasar el mouse qué hace: qué se registra, cuándo se prende solo y cuándo lo sube la app.

### Técnico

- `UI.lua`: `ns.ui.ICON` (check, up, down, star, play) como texturas `|T…|t`; la fuente del juego no tiene ✓ ▲ ▼ ★ ▶. Reemplazados en la ventana principal, Rangos, Plan e Invitador («Canal »»).
- Tooltips `tRecStart` / `tRecStop` según el estado del registro.

## [0.11.0] - 2026-11-19

### Para todos

- **Interfaz nueva en todas las ventanas**: fondos casi opacos (se leen bien sobre cualquier escenario), franja de título, pestañas con contador, tablas con columnas y filas alternadas, íconos de los ítems con el borde de su calidad y barras de avance.
- **Ventana principal en mosaicos**: arriba tu personaje y si se está registrando, los interruptores como botoncitos (Mazmorras, Posición) y cada ventana del addon es un mosaico con ícono. «Pedidos» muestra cuántos esperan revisión.
- **Pedidos de la guild** en tabla: quién, receta, materiales con su ícono y cantidad (pasá el mouse para ver el ítem), estado, vencimiento y acciones.
- **Plan del personaje**: los talentos como el árbol del juego y el Legado con sus 3 ramas (Aventura, Ingenio y Oficios).
- **Banco personal** con buscador a todo el ancho que resalta lo que coincide, y filtros.
- **Opciones**: nueva «Opacidad del fondo» (80–100 %).

### Técnico

- `UI.lua` (nuevo, primero en los 6 `.toc`): kit visual «Obsidiana» en `ns.ui` (window, button con ancho según el texto, tabs, tableHeader/row, icon con calidad, pill, bar, dot, input, footer). Solo texturas `WHITE8x8`, sin `BackdropTemplate`. Opacidad en `settings.uiAlpha` (0.8–1, por defecto 0.96) y `ns.ui.refreshAlpha()`.
- Ventana principal reescrita (ancho fijo 340, sin redimensionar); `ns.refreshMain()` y `ns.requestsBadge()` para el contador de pedidos.
- Todas las ventanas pasan al kit; mismos textos de botones, datos y permisos.

## [0.10.1] - 2026-11-19

### Para todos

- **«Solicitar a la Guild» va por componente**: ahora el checkbox y la cantidad están al lado de cada material de la receta, no de la receta entera. Tildá solo lo que te falta; la cantidad propone lo que necesitás para hacerla una vez (descontando bolsas y banco) y la podés cambiar (Enter para guardar). Los materiales de una misma receta van juntos en un pedido; si destildás todos, se cierra.

### Técnico

- `Requests.lua`: el checkbox único de la receta (`RebirthTrackRequestBox`, «× N») se reemplaza por uno por componente (`RebirthTrackRequestPick1..n`, checkbox + EditBox numérico). Clásica: dentro de `TradeSkillReagentN` / `CraftReagentN` (arriba a la derecha). Nueva (Forever): al lado de `Name` de cada hueco de `SchematicForm.reagentSlots`, emparejado por `GetReagentSlotSchematic().reagents[1].itemID`.
- `setItem(receta, ítem, n|nil)` reemplaza a `request`/`missing`: suma, cambia o saca un ítem del pedido abierto de esa receta (crea uno `p` si no hay; lo cierra si queda vacío). El formato `rq1` y la web no cambian.

## [0.10.0] - 2026-11-19

### Para todos

- **Pedidos de materiales a la guild**: en la ventana de profesión, al lado de los componentes de la receta, tildá «Solicitar a la Guild» y elegí cuántas veces la querés hacer. Se pide solo lo que te falta (descuenta tus bolsas y tu banco). Destildalo cuando ya no lo necesites.
- **Panel «Pedidos de la guild»** (botón nuevo en la ventana o `/rt pedidos`), con pestañas: tus pedidos, los pendientes, los que ya están en la guild y los revisores. El GM y los oficiales revisan los pedidos y los trasladan a toda la guild, los cierran o les ponen vencimiento (por defecto no vencen). El GM puede sumar a otros personajes como revisores.
- Lo trasladado se ve en el tooltip del ítem (bolsas, banco, subasta, enlaces del chat): «Requerido por la guild» y quién. Con **Alt+clic** sobre el ítem se abren los nombres listos para copiar. Al abrir el vendedor o la subasta te avisa si llevás algo que pide la guild, y el cartel de destruir un ítem dice quién lo necesita.
- Los pedidos viajan entre los que tienen el addon y, con la app, llegan a la web (Profesiones › Requeridos de la guild), donde los oficiales también pueden trasladarlos.
- **Opciones nuevas** (Esc › Opciones › AddOns › Rebirth Track): apagar los pedidos a la guild y apagar lo del banco en las recetas («(+Banco n)» / «(+Parcial Banco)»). Las dos vienen prendidas.

### Técnico

- `Requests.lua` (nuevo, último en los 6 `.toc`): pedidos `rq1;id;quien pidió;creado;cambiado;estado(p|g|c);autor;vence;receta;ítem:cantidad,…` en `RebirthTrackDB.requests.lines[id]` y revisores `rv1;cambiado;GM;Nombre-Reino,…` en `RebirthTrackDB.requests.reviewers` (los sube la app). Por `RTK1`: `Q;` cambio propio (el remitente tiene que ser el autor), `W;` reenvío al que entra (vale si el autor podía), `Y;` revisores (solo del rango 0), `R;desde` al entrar. Gana la línea con `cambiado` más nuevo.
- Permisos: revisan el rango 0, los rangos del consejo (`RebirthTrackCouncil.ranks`, si no 0 y 1) y los revisores del GM. Quien pidió crea, cambia cantidades sin tocar estado ni vencimiento, y cierra. El autor `@web` solo vale desde `RebirthTrackRequests` (Plans.lua, por versión como `RebirthTrackCouncil`) o reenviado por un revisor; al cargarlo, un revisor lo reenvía con `Q;`.
- Tooltip con `TooltipDataProcessor.AddTooltipPostCall` (o `OnTooltipSetItem`), Alt+clic por `hooksecurefunc("HandleModifiedItemClick")` (WoW no deja escribir en el portapapeles: ventanita con un EditBox seleccionado), aviso en `MERCHANT_SHOW`/`AUCTION_HOUSE_SHOW` y texto extra en `StaticPopup_Show("DELETE_*")` con `GetCursorInfo`. La venta no se puede frenar sin ensuciar la interfaz protegida, por eso es un aviso.
- Versión de prueba: el tag `vX.Y.Z-pre` la sube solo al CDN (`scripts/release.sh --beta` → `addon/beta.json`) y como GitHub prerelease, sin CurseForge ni Discord. El sitio le da `beta.json` a la app de los admins y del GM. El tag `vX.Y.Z` pasa a `latest.json` el mismo zip que se probó.
- `BankCraft.lua`: `ns.recipeReagents(kind, index)` (componentes de la receta elegida, con el banco) y la opción `settings.bankCraft`. Opción `settings.requests`. Se olvidan los cerrados o vencidos hace más de 30 días (tope 400).

## [0.9.6] - 2026-11-17

### Para todos

- **Plan en Forever: talentos y Legado**: la ventana Plan ya compara tus talentos y tu Legado con el plan en WoW Forever: cuántos puntos van bien, cuál es el próximo a tocar y cuáles están fuera del plan. En la pestaña Legado, cada ventaja muestra cuántos puntos tenés (con «?» las que no se pudieron leer).
- Para que cruce bien, copiá otra vez el plan desde la web (o dejá que la app lo baje): los planes nuevos traen lo que hace falta para reconocer cada talento.

### Técnico

- `Plan.lua`: `talentState()` lee los talentos con `GetTalentInfo` (Classic) o, si no existe (Forever, visto con `/rt diag`: build 1.60.1, sin `GetNumTalentTabs`), con `C_ClassTalents.GetActiveConfigID` + `C_Traits` (`GetConfigInfo` → `GetTreeNodes` → `GetNodeInfo.ranksPurchased` → entrada → definición → `spellID`). Cada nodo se cruza con el plan por los hechizos de cada rango (`T;…;hechizos;inglés`, nuevo en la web 0.9.48) o por nombre (español o inglés).
- Legado: nodos de las configuraciones de `C_Traits.GetConfigIDBySystemID(1..80)` distintas de la de talentos, cruzados por nombre (`L;…;inglés`).
- `/rt diag` suma los nodos y puntos de talentos y de cada sistema de `C_Traits`, con nombres de muestra.

## [0.9.5] - 2026-11-17

### Para todos

- **Plan en Forever: profesiones**: la ventana Plan mostraba todas las profesiones «sin aprender» en WoW Forever, así que no comparaba el avance. Ahora lee tu nivel de cada profesión y marca en qué paso de la ruta estás.
- **Nuevo /rt diag**: muestra en el chat qué le deja ver el juego al addon de talentos y Legado. Forever no le muestra los talentos a los addons como el Classic de siempre; con lo que diga este comando se arma la comparación de talentos y Legado del Plan.

### Técnico

- `Plan.lua` `skillOf`: si no hay `GetSkillLineInfo` (Forever, motor nuevo), usa `GetProfessions` + `GetProfessionInfo`, por línea de habilidad (171, 164, 333…) o por nombre. Es el mismo respaldo que ya tenía `collectSkills` en `Collect.lua`.
- `/rt diag` (`ns.planDiag`): proyecto, build, si existen `GetNumTalentTabs`, `GetTalentInfo`, `C_ClassTalents`, `C_Traits`, `C_SpecializationInfo`… con una llamada de muestra, y los globales con «Talent», «Legacy» o «Trait». En producción no hay ningún `t1` de Forever: `collectTalents` nunca pudo leer ahí.

## [0.9.4] - 2026-11-17

### Para todos

- **Recetas con lo del banco en Forever**: en la 0.9.3 no aparecía nada en WoW Forever, porque su ventana de profesión es la nueva y no la clásica. Ahora «(+Banco n) (total)» y «(+Parcial Banco)» también salen ahí.
- **Versión a la vista**: la ventana del addon muestra la versión al lado del nombre («Rebirth Track v0.9.4»), para saber cuál tenés cargada en el juego.

### Técnico

- `BankCraft.lua`: soporte de `ProfessionsFrame` (motor de Retail, el de Forever). Las filas del `CraftingPage.RecipeList.ScrollBox` se recorren con `ForEachFrame` cada 0,25 s mientras la ventana está abierta (las filas se reciclan al bajar o buscar); la receta sale de `GetElementData():GetData().recipeInfo` y los componentes básicos de `C_TradeSkillUI.GetRecipeSchematic` (todas las calidades de un hueco suman), con el bolso por `C_Item.GetItemCount`. En Retail sigue apagado.
- `RebirthTrack.lua`: el título de la ventana suma `v<Version del .toc>`.

## [0.9.3] - 2026-11-17

### Para todos

- **Recetas con lo del banco**: en la ventana de tu profesión, cada receta te avisa si con lo que tenés en el banco podés hacer más. Por ejemplo, «[1] (+Banco 3) (4)» quiere decir que con el bolso hacés 1 y, trayendo lo del banco, 4. Con el mouse encima de «+Banco» ves qué componentes están en el banco.
- Si en el banco tenés solo una parte de lo que falta, dice «(+Parcial Banco)» y, con el mouse encima, qué ítem está en el banco y cuál te falta.
- Usa lo que anotó la ventana «Banco personal» la última vez que abriste el banco con ese personaje (sin abrirlo nunca, no aparece). Funciona en Classic, TBC/Anniversary y Forever.

### Técnico

- `BankCraft.lua` (nuevo): engancha `TradeSkillFrame_Update` y `CraftFrame_Update` (con `hooksecurefunc`, al cargar `Blizzard_TradeSkillUI`/`Blizzard_CraftUI` por `ADDON_LOADED`) y en cada fila (`TradeSkillSkillN`/`CraftN`, índice por `GetID`) cruza `Get*ReagentInfo` + `Get*ReagentItemLink` con los totales de `RebirthTrackBank`.
- `calc`: bolso = mín(⌊tengo/pido⌋), total = mín(⌊(tengo+banco)/pido⌋); si total > bolso, «(+Banco extra) (total)»; si no, «(+Parcial Banco)» cuando un componente del banco sirve para la próxima y falta otro. La etiqueta es un botón con tooltip; el clic pasa a la fila, y si no entra se achica el nombre.
- `Bank.lua`: al volver a anotar el banco, refresca las ventanas abiertas (`ns.refreshBankCraft`). Sin cambios en lo que se guarda ni en lo que se manda.

## [0.9.2] - 2026-11-17

### Para todos

- **Plan de Sastrería**: si tu juego en español llama «Costura» a Sastrería, el Plan ya encuentra tu nivel y muestra el avance.

### Técnico

- `Plan.lua`: «Costura» se suma a los nombres de `tailoring` en `PROF_NAMES` (lo que usa `skillOf` para leer el nivel con `GetSkillLineInfo`).

## [0.9.1] - 2026-11-17

### Para todos

- **Plan del personaje › Talentos como en el juego**: las tres ramas una al lado de la otra, con el ícono de cada talento en su lugar y las flechas de los requisitos. En cada talento ves lo que tenés contra lo planeado: verde listo, naranja a medias, dorado falta, rojo fuera del plan. El próximo a tocar se marca en blanco y, al pasar el mouse, aparece la tooltip del juego con lo planeado.
- Si el plan es de otra clase que el personaje con el que estás, se sigue viendo como lista.
- La ventana del plan es un poco más ancha para que entren las tres ramas.

### Técnico

- `Plan.lua`: `talentTrees()` lee las ramas con `GetTalentTabInfo`, `GetTalentInfo` (ícono, fila, columna, rango, máximo) y `GetTalentPrereqs`. `drawTalents()` arma con pools de frames las ramas y las celdas de 28 px cada 34 px, y las flechas como texturas en L.
- El árbol se dibuja solo si la clase del plan es la del personaje (`canDraw`); en cualquier otro caso queda la lista de antes. La ventana pasa de 440×500 a 500×520.
- Pruebas: dibuja las tres ramas, los estados de cada talento, la flecha del requisito, y vuelve a la lista con otra clase o en otra pestaña.

## [0.9.0] - 2026-11-16

### Para todos

- **Nuevo botón «Invitador»** en la ventana del addon (o `/rt invitar`): trae armado el mensaje para sumar gente a la guild, con lo mismo que dice la web (Horda, PvP y PvE en WoW Forever), la web y la invitación permanente al Discord.
- Con un clic lo **gritás** o lo **mandás al canal de Mundo**. Si usás otro canal, «Canal ▸» lo cambia entre los que tenés abiertos.
- Podés **editar el texto** antes de mandarlo: cada renglón sale como un mensaje. «Texto original» vuelve al de la web.
- **Invitar a la guild**: escribís el nombre (o seleccionás al personaje) y le llega la invitación, si tu rango puede invitar.
- Para que no te silencien por spam, el mismo envío se puede repetir cada 30 segundos. Los links salen como texto: en el chat del juego no se pueden clickear.

### Técnico

- `Recruit.lua` nuevo (en los 6 `.toc`, después de `Positions.lua`): `ns.openRecruit` / `ns.refreshRecruit`, botón `bRecruit` y comando `recruit` (`invitar`, `invitador`, `reclutar`, `invite`).
- El texto se parte en mensajes por renglón y, si pasa 255 bytes, por palabras; saca los `|` (en el chat arrancan un código de escape). Tope de 4 mensajes por envío.
- Todos los `SendChatMessage` (`YELL` o `CHANNEL` con el número del canal) van dentro del mismo `OnClick`: el envío a canales necesita un clic del jugador, y con un `C_Timer` no saldrían.
- `GetChannelList()` se lee de a tres (id, nombre, desactivado) o de a dos en clientes viejos. Por defecto se usa el primer canal que arranque con `world`, `mundo` o `global`; si se elige otro, se guarda por nombre en `settings.recruitChannel`, porque el número cambia.
- El texto propio queda en `settings.recruitText`; sin texto propio, el cuadro sigue al idioma y al nombre de la guild.
- La invitación usa `C_GuildInfo.Invite` si existe, y si no `GuildInvite`, con `CanGuildInvite` antes. El Discord es `discord.gg/Qvy8qeJmmv`: la API de Discord lo da sin vencimiento.
- Pruebas: partido de mensajes, elección y rotación del canal, anti-spam, grito, texto propio y restaurar, idioma, invitar por nombre, por objetivo y sin permiso.

## [0.8.3] - 2026-11-15

### Para todos

- **Arreglado el error al abrir «Posiciones de la guild»** (y al dibujar los puntos en el mapa) que trajo la 0.8.2.

### Técnico

- `SetLooping("RESTART")` no es un valor válido (solo `NONE`, `REPEAT`, `BOUNCE`) y cortaba `dot()` en Positions.lua:149. Ahora `REPEAT`, y todo el destello va en `pcall` (es adorno: si falla, el punto igual se ve); `SetScaleFrom/To` donde exista. El stub de pruebas valida `SetLooping` y se comprueba que el destello se arme.

## [0.8.2] - 2026-11-15

### Para todos

- **Puntos de la guild más visibles en el mapa**: más grandes, del color de la clase de cada uno y con borde oscuro, para que resalten sobre cualquier zona.
- **El botón «Mapa» de la lista de posiciones abre el mapa donde está esa persona** (antes el mapa volvía a tu zona) y su punto destella unos segundos.

### Técnico

- Punto de 16 px: círculo blanco (`TempPortraitAlphaMask`) teñido con `RAID_CLASS_COLORS` sobre un círculo negro, brillo y resaltado; destello con `AnimationGroup` (Alpha + Scale) desde la lista.
- `openMap`: abre con `ShowUIPanel(WorldMapFrame)` (o `ToggleWorldMap`) y recién después `SetMapID`, otra vez a los 0,1 s y 0,4 s porque al abrirse el mapa vuelve a la zona propia; cierra la lista. Prueba nueva.

## [0.8.1] - 2026-11-15

### Para todos

- **Banco personal en WoW Forever, ahora sí**: se ve tu banco y tus bolsas del banco como son. Antes aparecía un «Banco» vacío y tus cosas en una «Pestaña 1». Abrí el banco una vez para que se vuelva a anotar.

### Técnico

- En Forever el -1 trae casilleros vacíos: lo del banco está en `Enum.BagIndex.CharacterBankTab_1` y cada bolsa del banco en las siguientes. `bankLayout()`: con la pestaña 1 con casilleros, en Forever (o si además el -1 tiene casilleros) es banco = pestaña 1 + bolsas = 2..6; en Retail 11.2+, pestañas; si no, el banco clásico (-1 + `BankBag_1`…). Datos `v = 2`; lo anotado con la versión anterior avisa que hay que abrir el banco. Prueba con el caso visto en el juego.

## [0.8.0] - 2026-11-15

### Para todos

- **La guild en el mapa del juego**: cada miembro que comparte su posición aparece como un punto del color de su clase en el mapa del mundo, con su nombre, nivel y zona al pasar el mouse. No reemplaza tu mapa: se ve en el de Blizzard y en los addons de mapa que muestran puntos de otros addons (OpenMap, Mapster…). Se apaga desde las opciones o el botón «Puntos en el mapa».
- **La posición se manda como OpenMap**: cada 10 segundos mientras te movés y cada minuto si estás quieto (antes, una vez por minuto). Nada desde mazmorras ni bandas.
- **Botón «Posiciones de la guild»** en la ventana del addon (o `/rt posiciones`): la lista de todo lo que llegó, con zona, coordenadas, hace cuánto y un botón para verlo en el mapa, para comprobar que se esté sincronizando.
- **Banco personal arreglado en WoW Forever**: ahora se ve como es, con los casilleros del banco y los huecos de bolsa (los que compraste, con su bolsa, y los que no). Antes mostraba «pestañas» que Forever no tiene.
- **El banco es una ventana propia del addon**, como el Plan del personaje y el Reparto de botín: se abre con el botón «Banco personal» de la ventana del addon (o `/rt banco`), se mueve arrastrando y se cierra con Esc.

### Técnico

- `Positions.lua` nuevo: puntos con HereBeDragons-Pins 2.0 (`AddWorldMapIconMap`, `HBD_PINS_WORLDMAP_SHOW_WORLD`), un punto se va a los 150 s sin noticias (hora de llegada en la sesión, o la anotada si es más de 5 min más vieja). Librerías en `Libs/` (LibStub y CallbackHandler-1.0 de dominio público/BSD, HereBeDragons 2.18 BSD) cargadas antes que el addon.
- `collectPosition` con la cadencia de OpenMap (`Friends.lua`): mira cada 2 s, manda si se movió más de 0,002 cada 10 s y quieto cada 60 s (`put(..., force)` para refrescar la hora). No manda con 0,0 (el juego no sabe).
- `ns.onPeerPosition` (desde `putPeer`) marca cuándo se oyó a cada uno. Ventana `RebirthTrackPositionsFrame`, opción `settings.mapPins`, `/rt posiciones`.
- `bankBags(main)`: Forever corre en un cliente que define `Enum.BagIndex.CharacterBankTab_1` pero su banco es el clásico; las pestañas de Retail 11.2+ se usan solo si el banco (-1) no tiene casilleros. Las bolsas del banco arrancan en `Enum.BagIndex.BankBag_1` (o `NUM_TOTAL_EQUIPPED_BAG_SLOTS`/`NUM_BAG_SLOTS` + 1) y no se cuentan el banco ni los componentes. Pruebas para Forever y para Retail.
- La vista pasa de subpágina de las opciones a ventana `RebirthTrackBankFrame` (en `UISpecialFrames`, posición en `RebirthTrackDB.ui.bank`); el panel de opciones suma un botón «Banco personal». Se quita `ns.addOptionsPage`.

## [0.7.1] - 2026-11-15

### Para todos

- **Botón «Banco personal»** en la ventana del addon (la que abre el botón del minimapa): abre la vista del banco sin escribir `/rt banco`.

### Técnico

- Botón `bBank` en `createUI` (entre Reparto de botín y Rangos) que llama a `/rt banco`; textos en español e inglés y línea en la ayuda. Prueba en `tests/run.lua`.

## [0.7.0] - 2026-11-15

### Para todos

- **Banco personal**: cada vez que abrís el banco, el addon anota lo que hay y lo podés ver después sin ir al banco, en Esc › Opciones › AddOns › Rebirth Track › Banco personal o con `/rt banco`. Se ve como el banco del juego (casilleros, fila de bolsas y cada bolsa abierta), con el tooltip de cada ítem y un buscador. Queda solo en tu PC: no se manda al sitio ni a la guild.
- **Quién tiene el addon y la app**: el addon avisa a la guild qué versión tiene y si usás la app, y en el sitio (Miembros › Guild del juego) se marca quién tiene cada cosa y si está al día.

### Técnico

- `Bank.lua` nuevo: al abrir el banco (`BANKFRAME_OPENED` y los cambios mientras está abierto) lee el banco y sus bolsas con `C_Container` (o la API vieja), y en Retail 11.2+ las pestañas del banco del personaje y los componentes. Con el banco cerrado no se pisa lo anotado.
- Se guarda en `RebirthTrackBank` con `## SavedVariablesPerCharacter`: el juego lo escribe en `WTF/Account/<cuenta>/<reino>/<personaje>/SavedVariables/`, que la app no sube (solo `WTF/Account/*/SavedVariables/RebirthTrack.lua`). Ni `RebirthTrackDB` ni el canal `RTK1` lo llevan (lo cubre `tests/run.lua`).
- El anuncio `k1` suma dos campos al final: versión del addon (`## Version` vía `C_AddOns.GetAddOnMetadata`) y de la app (`RebirthTrackApp.version`, que el sitio agrega a `Plans.lua` con el `X-App-Version` de la app; vacío si no está). Los addons viejos guardan y reenvían los campos de más sin tocarlos.
- Vista como subpágina del panel de opciones (`ns.addOptionsPage`, `Settings.RegisterCanvasLayoutSubcategory` o `InterfaceOptions_AddCategory` con `parent`): grilla de 6 o 7 columnas, bolsas de 4, borde por calidad, cantidad, tooltip (`SetHyperlink`), mayús + clic al chat y búsqueda por nombre.

## [0.6.0] - 2026-11-15

### Para todos

- **Mapa de miembros**: el addon comparte con la guild dónde está tu personaje (zona y punto del mapa) para el mapa de miembros del sitio. Viene prendido; se apaga desde las opciones del addon, el botón «Posición» de la ventana o `/rt posicion`. Dentro de mazmorras y bandas solo se avisa en cuál estás.
- **Opciones en el menú del juego**: Rebirth Track aparece en Esc › Opciones › AddOns como los demás addons, con la posición, las mazmorras, el botón del minimapa, el idioma y accesos a la ventana y a vincular el personaje. También se abre con `/rt opciones`.

### Técnico

- Nuevo estado compartido `pos1` (`mapa;x;y;continente;x;y;zona;instancia;nombre del continente`, uiMapID y posición 0–1 con 3 decimales) en `Collect.lua`: se lee cada 60 s, al cambiar de zona y al entrar al mundo con `C_Map.GetBestMapForUnit` / `GetPlayerMapPosition`, y el continente subiendo por `parentMapID` hasta `Enum.UIMapType.Continent`. Viaja por el canal `RTK1` como los demás estados (solo si cambió). En instancias va `0;…;nombre;instanceID`; apagado, `off` (una vez) para que el sitio lo oculte.
- `settings.sharePos` (nil = prendido) con `ns.sharePos`; botón en la ventana, `/rt posicion [on|off]`.
- Panel de opciones con `Settings.RegisterCanvasLayoutCategory` + `RegisterAddOnCategory` (o `InterfaceOptions_AddCategory` en clientes viejos); `/rt opciones` lo abre. Pruebas nuevas en `tests/run.lua`.

## [0.5.3] - 2026-11-07

### Para todos

- **Recetas de profesiones**: arreglado que al pasar de una profesión a otra (por ejemplo de Peletería a Primeros auxilios) se anotaran las recetas de una como de la otra.
- **Registro de oro del banco de la guild**: al abrir el banco, el addon anota los depósitos, retiros, reparaciones y compras de pestañas (quién, cuánto y cuándo). En la web aparecen en la pestaña Balance, con lo que aportó cada uno.

### Técnico

- `readTradeSkill` (Classic): al cambiar de ventana el juego da la profesión nueva antes de cambiar la lista y, como `saveProfession` suma, la mezcla quedaba para siempre. Ahora lee dos veces (`snapTradeSkill`, con 0,5 s de diferencia, y descarta si `GetTradeSkillLine` cambia mientras lee) y solo anota si coinciden. Lo ya mezclado lo limpia la web al leer. Prueba nueva en `tests/run.lua`.
- Nuevo hecho `gm1` (`tipo;jugador;cobre`, dueño `guild:<nombre>`) desde `GetGuildBankMoneyTransaction`. Al abrir el banco se pide el registro de oro (`QueryGuildBankLog(MAX_GUILDBANK_TABS + 1)`) y se lee en `GUILDBANKLOG_UPDATE`. El juego da «hace cuánto»: cada lectura se empareja con lo ya anotado (mismo tipo, jugador y monto, a menos de 6 h, en `RebirthTrackDB.guildMoney`) y solo lo que sobra es nuevo, así dos depósitos iguales cuentan dos veces. Prueba nueva en `tests/run.lua`.

## [0.5.2] - 2026-11-05

### Para todos

- Arreglado el aviso de error «RebirthTrack ha intentado llamar a una función protegida» que podía aparecer al actualizarse la lista de la guild. Ahora, si el juego no deja leer la información de la guild, el addon simplemente la saltea y conserva la última que tenía.

### Técnico

- `collectGuildInfo` llamaba a `GetGuildRosterMOTD` y `GetGuildInfoText` desde un `C_Timer` (código del addon). En algunos clientes una es protegida: el juego dispara `ADDON_ACTION_BLOCKED` (no es un error de Lua, `pcall` no lo ataja). Ahora cada lectura marca cuál está llamando; si llega `ADDON_ACTION_BLOCKED`/`FORBIDDEN` de RebirthTrack durante la llamada, esa función se deja de llamar en la sesión y `gx1` conserva el valor anterior. Tampoco se lee en combate. Prueba nueva en `tests/run.lua`.

## [0.5.1] - 2026-11-05

### Para todos

- **WoW Forever**: el addon ahora manda tu nombre y apellido («Baldor Dwimorberg»), igual que los de la lista de la guild. Así la web te reconoce como un solo personaje aunque lo hayas vinculado con Battle.net o lo haya subido el addon.

### Técnico

- En Forever los personajes son «Nombre Apellido», únicos en la región: `GetUnitName("player", true)` y `GetGuildRosterInfo` lo dan junto. Nuevo `ns.splitSurname` / `ns.selfRealm`: el apellido viaja en el campo del reino de `p1`, `k1` y `m1` (el sitio lo guarda en ese lugar). Fuera de Forever no cambia nada (`GetRealmName()` y «Nombre-Reino» como antes).

## [0.5.0] - 2026-11-01

### Para todos

- **Reparto de botín por consejo (/rt reparto)**: al lootear un jefe, el master looter toca «Repartir» y a toda la banda le aparece cada ítem con lo que tiene puesto en esa ranura. Cada uno responde **BiS**, **Mejora**, **Off-spec**, **Transmog** o **Pasar**, con una nota si quiere.
- **El consejo vota**: oficiales y Guild Master (los rangos que diga la web) ven las respuestas ordenadas con la misma prioridad que rebirthknights.fun. Para cada uno se ve el rango, el botín recibido contra las raids asistidas y lo que ya sacó hoy. El master looter adjudica: en WoW Forever y Classic el addon entrega el ítem solo; en Retail avisa a quién comerciárselo. Lo que nadie pide va a desencantar o al banco.
- **Cada clase pide su armadura**: si el ítem es de placa y tu clase no usa placa (o tela, cuero o malla según el caso), solo podés pasar, salvo que el master looter lo abra a todos.
- **Todo queda en la web**: lo que cayó, las respuestas, los votos y a quién fue cada ítem se suben con la app (de cualquiera que la tenga) al historial de botín del sitio.
- Si el juego no deja mandar mensajes de addon en la banda, el master looter anuncia los ítems en el chat y se responde por susurro: «1 bis», «2 mejora una nota».

### Técnico

- `Council.lua` (nuevo, en todos los `.toc`): prefijo `RTLC` por el canal `RAID`/`PARTY`, con cola de envío propia en pausa en combate (y durante encuentros en Retail y Forever). Si `SendAddonMessage` devuelve un código distinto de 0 (o `false`) dos veces seguidas, pasa al modo de chat y susurros.
- Líneas nuevas en `RebirthTrackDB.council` (tope 4000), con el GUID del master looter como dueño: `lc1` reparto, `ld1` ítem, `lr1` respuesta con lo equipado (`id@ilvl`) y el ilvl que gana, `lv1` voto, `la1` adjudicación (`ml`, `trade`, `de` o `bank`), `lo1` abierto a todos y `lx1` cerrado. El estado se arma con esas líneas, así que sobrevive a un `/reload`. Quien llega tarde lo pide con `Q`.
- Validaciones de cada addon: las respuestas solo las da el propio jugador, los votos solo el consejo (rangos de `RebirthTrackCouncil.ranks`, por defecto 0 y 1, más el ML) y las adjudicaciones solo el ML. Una pieza de armadura de otro tipo solo admite «Pasar» (tipo principal por clase, `classID` 4 de `GetItemInfo`), salvo `lo1`.
- La prioridad (`ns.councilPriorityLess`) es la de `shared/lootPriority.ts` del sitio. Usa `RebirthTrackCouncil.players`, que llega en `Plans.lua`.
- Entrega con `GiveMasterLoot`/`GetMasterLootCandidate`; si el cadáver no está abierto, queda pendiente para el próximo `LOOT_OPENED`. `/rt reparto agregar [ítem]` suma ítems desde las bolsas (Retail) y `/rt reparto cerrar` cierra el reparto. Pruebas del flujo completo en `tests/run.lua`.

## [0.4.3] - 2026-11-01

### Para todos

- **Sin avisos al entrar al juego en Retail y WoW Forever**: ya no aparece el cartel «RebirthTrack se ha bloqueado de una acción disponible solo para la interfaz de usuario de Blizzard». Tampoco aparece el aviso «Error loading RebirthTrack/Plans.lua» cuando la app todavía no bajó tus planes. El registro de combate de las bandas se sigue grabando igual.

### Técnico

- Junta en una sola publicación los arreglos de la 0.4.1 y la 0.4.2: no se pide `COMBAT_LOG_EVENT_UNFILTERED` donde está restringido, y `Plans.lua` viene vacío con el addon. No hay cambios de código respecto de la 0.4.2.

## [0.4.2] - 2026-11-01

### Para todos

- **Sin el aviso «Error loading RebirthTrack/Plans.lua»**: el addon ya trae ese archivo, así que el aviso no aparece aunque la app todavía no haya bajado tus planes (por ejemplo, justo después de actualizar el addon o con la app cerrada).

### Técnico

- `RebirthTrack/Plans.lua` se incluye vacío, solo con comentarios. Los `.toc` lo cargan, pero lo escribía solo Rebirth Track Uploader, y si faltaba el juego tiraba `LUA_WARNING … Error loading RebirthTrack/Plans.lua`. Pasaba por ejemplo después de que una actualización por CurseForge reemplazara la carpeta. La app lo sigue pisando con los planes, porque `WritePlans` compara contra lo que hay en disco.
- Se sacó `RebirthTrack/Plans.lua` de `.gitignore` y de la exclusión del zip en `scripts/release.sh`.

## [0.4.1] - 2026-11-01

### Para todos

- **Sin el cartel de «acción bloqueada»**: en Retail y en WoW Forever ya no aparece al entrar al juego el aviso «RebirthTrack se ha bloqueado de una acción disponible solo para la interfaz de usuario de Blizzard». El registro de combate de las bandas se sigue grabando igual.

### Técnico

- `RebirthTrack.lua`: en Retail (12.0) y WoW Forever (`WOW_PROJECT_CAMELOT`) ya no se registra `COMBAT_LOG_EVENT_UNFILTERED`. Registrarlo dispara `ADDON_ACTION_FORBIDDEN`, y el `pcall` alrededor de `RegisterEvent` no lo evita (BugGrabber: `RebirthTrack.lua:360`, «UNKNOWN()»). Ahí no se cuentan los eventos y el resumen muestra «—» (`events.counted = false`).
- Una sola constante `RESTRICTED` para esto y para la pausa de mensajes de addon en instancias, que antes calculaba lo mismo por su cuenta.

## [0.4.0] - 2026-10-29

### Para todos

- **Tu plan en el juego (/rt plan)**: la ventana «Plan del personaje» muestra el plan que armaste en rebirthknights.fun contra tu avance real. Tiene pestañas de **Resumen**, **Profesiones** (el paso de la ruta que te toca según tu habilidad y los materiales que ya tenés en bolsas y banco), **Talentos** (cuáles tenés, cuáles faltan y el próximo a tocar) y **Legado**.
- Llega solo si tenés la app (los personajes que vinculaste en la web, al entrar o con /reload). Sin la app: en la web tocá «⚔ Para el addon» y en el juego **/rt plan → Pegar plan → Leer**.

### Técnico

- `Plan.lua`: lee bloques RTP1 (`shared/planText.ts` del sitio) con CRC-32 propio (librería `bit` de WoW o aritmética), de `RebirthTrackDB.plans` (pegados) y de `RebirthTrackPlans` (`Plans.lua`, que escribe la app; va en el `.toc` y no viene en el zip). Elige el del personaje por nombre y reino.
- Avance con la API del juego: `GetSkillLineInfo`, `GetTalentInfo` (rama, fila y columna como en el sitio), `GetItemCount(item, true)` y `UnitLevel`. Se refresca con `SKILL_LINES_CHANGED`, `CHARACTER_POINTS_CHANGED`, `BAG_UPDATE_DELAYED` y `PLAYER_LEVEL_UP`.
- Comando `/rt plan` (`planes`, `plans`) y botón «Plan del personaje» en la ventana principal; pruebas en `tests/run.lua` con un texto generado por el sitio.

## [0.3.2] - 2026-10-24

### Para todos

- **Banco de la guild como en el juego**: el addon anota en qué casillero está cada ítem, así el sitio muestra cada pestaña igual que en el juego.
- **Tu balance, tus bolsas y tu banco ya no se anotan**: de oro e inventario, el addon solo anota los de la guild. Al entrar al juego borra lo que había anotado la versión anterior.

### Técnico

- `gb1` suma un cuarto campo con `casillero=ítem:cantidad,…` (1 a 98). El sitio (v0.6.0) entiende los dos formatos; sin ese campo acomoda los ítems en orden.
- Fuera `mo1` (balance) e `inv1` (bolsas, banco y banco de componentes) con sus eventos, y `AppSettings.lua` (ya no hace falta la casilla de la app). En `PLAYER_LOGIN` se borran de `RebirthTrackDB.data`.

## [0.3.1] - 2026-10-23

### Para todos

- **Tu balance, solo si querés**: el balance de tus personajes se anota únicamente si tenés la app Rebirth Track Uploader con la casilla **«Enviar mi balance»** activada. Sin la app, o si la desactivás, no se anota y se borra el que había. El balance del banco de la guild se anota igual.

### Técnico

- `AppSettings.lua` nuevo (en todos los `.toc`, antes de `Collect.lua`): `RebirthTrackApp = { balance = false }`; la app (v0.5.0) lo reescribe según su panel. `mo1` solo con `RebirthTrackApp.balance == true`; si no, en `PLAYER_LOGIN` se borra de `RebirthTrackDB.data`.

## [0.3.0] - 2026-10-23

### Para todos

- **Anota más del juego para el sitio**: tus profesiones (niveles, recetas y cooldowns), equipo, talentos, oro, bolsas y banco, reputaciones y misiones; de la subasta, solo lo que publicás y lo que comprás o vendés. En bandas y mazmorras, el botín y los buffs al empezar cada jefe, y el equipo del resto de la banda. De la guild, el banco (si lo abrís), las notas, el mensaje del día y el historial.
- **Con que algunos tengan la app alcanza**: profesiones, equipo y talentos se comparten entre los addons de la guild y los sube cualquiera que tenga la app. Lo privado (oro, bolsas, banco, subasta) no sale de tu PC más que por tu app.
- **`/rt datos`**: muestra en el chat qué hay anotado.
- Banco, correo, subasta y recetas solo se anotan cuando abrís esa ventana. Nunca lee tu chat.

### Técnico

- `Collect.lua` nuevo (en todos los `.toc`): líneas `tipo;dueño;hora;…` en `RebirthTrackDB.data[dueño][clave]` (último estado, la hora es la del último cambio) y `RebirthTrackDB.events` (hechos, hasta 1500). Detalle de cada tipo en el encabezado del archivo. Todo con detección de API y `pcall`: en la versión que no tiene una función, lo demás se sigue anotando.
- Canal de addons `RTK1`: `D;id;parte;partes;texto` (líneas de hasta ~16 KB en partes de 200) y `E;desde` al entrar (los demás responden con lo que cambió desde esa hora, sin repetir lo que ya mandó otro). Solo viajan `p1`, `sk1`, `r1`, `cd1`, `eq1` y `t1`; lo recibido se guarda con `@remitente;`. Cola a un mensaje por segundo.
- `m1` suma la nota pública y la de oficiales (si el rango la ve). El archivo principal comparte `db`, `send` y `regionCode` con `Collect.lua` por la tabla del addon. Los textos ya no llevan comillas.

## [0.2.2] - 2026-10-23

### Para todos

- **Arreglado en WoW Forever**: la app de CurseForge ya no lo marca como «posiblemente dañado (pertenece a Classic)» cuando lo instalás para Forever.

### Técnico

- WoW Forever carga `RebirthTrack_Camelot.toc` (sufijo del proyecto `WOW_PROJECT_CAMELOT`, el que reconoce el packager de BigWigs): nuevo `.toc` con `## Interface: 16001`. `RebirthTrack_Vanilla.toc` queda solo con 11508 (Classic Era): tener 16001 ahí hacía que CurseForge lo tomara como de Classic.

## [0.2.1] - 2026-10-23

### Para todos

- En CurseForge ahora figura como compatible con **WoW Forever**, así lo encontrás y lo instalás también desde ahí.

### Técnico

- `scripts/curseforge.sh` ya no saltea la interfaz 16001: CurseForge tiene el tipo «WoW Forever» (88568) con la versión 1.60.1, que es lo que da la conversión de 16001. Workflow manual de solo lectura `curseforge-versions` para consultar las versiones de juego de CurseForge.

## [0.2.0] - 2026-10-22

### Para todos

- **Tus bandas, registradas sin pensar**: al entrar a una banda o mazmorra prende solo el registro de combate del juego, y al salir te muestra un resumen (jefes, wipes, duración y jugadores). Con la app Rebirth Track Uploader, eso llega solo a rebirthknights.fun.
- **Vinculá tus personajes desde el juego**: botón «Vincular a Rebirth Track» en la ventana del personaje (o `/rt vincular`); queda a tu nombre en el sitio, verificado.
- **La guild completa en la web**: anota la lista de miembros y comparte por el canal de la guild quién usa el addon, así aparecen todos en el sitio aunque no tengan la app.
- **Replay con grupos**: guarda el grupo de banda de cada jugador para que el replay del sitio los agrupe bien.
- **Rangos para oficiales**: ventana con la lista de la guild y un botón por miembro para aplicar los ascensos o descensos que corresponden según Discord.
- **Cómodo**: ventana propia movible y redimensionable, botón en el minimapa, en español o inglés (`/rt idioma`).
- **Todas las versiones de WoW**, incluido **WoW Forever**.

### Técnico

- Lua sin dependencias, con `.toc` por versión (Mainline 120001, Mists 50501, TBC 20506/20505, Vanilla 11508 y Forever 16001). SavedVariables `RebirthTrackDB` con líneas versionadas que lee el sitio: `v1` (pedidos de vincular), `g1` (grupos de banda), `gi1`/`m1`/`k1` (guild, miembros y personajes anunciados por el canal de addons `RTK1`).
- `LoggingCombat` automático por tipo de instancia (en Forever los addons no pueden leer el registro de combate: esa parte se saltea sin errores).
- Ventana de Rangos: interpreta el código que copia el sitio y hace un `GuildPromote`/`GuildDemote` por clic, sin tocar al Guild Master.
- CI: con el tag `vX.Y.Z` corre las pruebas (`tests/run.lua`), valida este changelog, sube el zip a CurseForge con lo de «Para todos» como notas, arma el GitHub Release y lo anuncia en Discord (token OIDC de GitHub contra `/api/internal/releases`). El CDN de rebirthknights.fun, del que lo instala la app, se publica con `scripts/release.sh`.
