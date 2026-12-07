# Consejo de botín (botín maestro) — diseño e implementación

Desde addon 0.20.0 / sitio 0.11.0 (lo que faltaba del diseño, en addon 0.21.0 / sitio 0.12.0). Las pantallas del diseño están en [diseno/](diseno/README.md).

## Decisiones

- **Sin dados, votos ni tiempo límite.** Cada uno dice lo que quiere y el consejo decide, en general hablándolo por voz.
- **Respuestas:** **BiS**, con una nota opcional de hasta 300 caracteres que explica por qué; **Mejora menor**; **Paso**. Las respuestas viejas `offspec` y `transmog` se siguen leyendo.
- **Atado a una instancia (0.22.4):** el consejo solo se arranca adentro de una mazmorra o una banda. Quien ya tiene uno abierto lo puede terminar afuera (entregas pendientes).
- **Quién lleva el consejo:** con botín maestro, el botín maestro; sin botín maestro, el líder del grupo o de la banda. A esa persona le aparece el botón «Consejo de botín» en la ventana principal, que abre la herramienta.
- **Solo quien lleva el consejo pide intenciones.** Lo hace con Alt+clic sobre cualquier ítem (bolsas, cadáver o un link del chat), o desde la ventana del consejo: «Pedir intenciones» en cada fila o «Pedir todos». Al pedir se le abre la ventana a toda la banda: a los integrantes del consejo, la del consejo; al resto, la lista de lo que le piden («Mi botín», esta instancia). El recordatorio abre directo la ventana para responder ese ítem. La vista del consejo es solo para quienes deciden: en la ventana principal ellos tienen el botón «Consejo de botín» y el resto tiene «Mi botín». Al responder, quien no decide ve la ventana «Tu intención», solo con lo suyo.
- **Brillo en las bolsas:** lo que quien lleva el consejo lootea en una instancia (verde o mejor) brilla en sus bolsas durante las 2 h de intercambio o hasta que lo suma al consejo. Es una ayuda: con Alt+clic se puede sumar cualquier ítem.
- **Integrantes del consejo:** el botín maestro aparece primero en la lista, marcado y fijo. Los integrantes ven las intenciones de todos, con sus notas, y pueden elegir al ganador; el resto de la banda solo ve y responde lo suyo.
- **El consejo lo arma el botín maestro.** Tiene la opción «Recordar para las próximas instancias».
- **Entrega:**
  - Al elegir al ganador, si está en rango se abre el intercambio con el ítem ya puesto. Si no está en rango, queda anotado y la entrega queda pendiente.
  - El botín maestro puede quedarse el ítem: se registra al instante.
  - Lo que va al banco también se registra al instante.
  - Lo que va a desencantar va al encantador y queda pendiente hasta el intercambio.
- **Reglas de clase:** dos grupos, armaduras (Tela, Cuero, Malla, Placas) y armas (15 tipos). Cada casilla tiene uno de tres valores:
  - **2:** puede pedirla.
  - **1:** solo Mejora menor.
  - **0:** no puede.

  Las editan en el juego los oficiales y el GM, con el botón «Reglas». En la web las editan los administradores, en Administración › Reglas de botín. Se sincronizan en los dos sentidos y gana el cambio más nuevo.
- **Umbrales por rareza:** consejo desde X, desencantar desde Y, el resto a un destino, y además excepciones por rareza, el encantador y una lista de ítems que van siempre al consejo. Recetas, materiales y piezas de misión nunca se desencantan. Los umbrales solo se aplican con botín maestro; con botín de grupo manda la ventana de Tiradas.
- **La web** muestra en cada raid, en la pestaña Botín, el registro completo de la noche: quién estuvo en el consejo, a quién fue cada ítem, por qué y quién lo eligió, lo que pidió cada uno con sus notas y cambios de idea, si se entregó y una línea de tiempo.

## Quién puede pedir qué

El addon decide con la clase del jugador:

- **Bloquea** (solo deja Paso):
  - la armadura o el arma que la clase no usa, según la matriz de reglas;
  - los ítems cuyo «Clases:» del tooltip no incluye la clase del jugador.
- **Limita a Mejora menor o Paso:**
  - las casillas en 1, por ejemplo una armadura más liviana que la propia;
  - los ítems sin ninguna estadística principal que le sirva a la clase. Se calcula con `GetItemStats`, de forma básica.
- **«Liberar a todos»:** el botín maestro abre un ítem y desde ahí cualquiera puede pedirlo sin filtros.

## Protocolo

Todo viaja por el canal de addon `RTLC` de la banda. Las líneas se anotan en `RebirthTrackDB.council` y la app las sube; el sitio las guarda en `loot_sessions.lines` (migración 0059).

| Línea | Qué es | Campos |
|---|---|---|
| `lc1` | abre el consejo | reparto; botín maestro; instancia; dificultad; encuentro; jefe; nombre de la instancia |
| `lm1` | integrantes del consejo | reparto; nombres separados por coma |
| `ld1` | ítem | reparto; n; item; ilvl; ranura; quién lo saqueó; destino `c\|d\|b\|l` |
| `lp1` | se pidieron intenciones | reparto; n |
| `lr1` | respuesta (se repite: gana la más nueva) | reparto; n; jugador; tipo; diferencia de ilvl; equipado; nota |
| `lo1` | liberado a todos | reparto; n |
| `la1` | elegido (se repite) | reparto; n; para; tipo; cómo `trade\|self\|de\|bank\|ml`; eligió |
| `lg1` | entregado | reparto; n; para |
| `lz1` | respuestas cerradas (0.21) | reparto; n |
| `lk1` | quitado del consejo (0.22.2) | reparto; n |
| `lx1` | consejo cerrado | reparto |

Los mensajes del canal son `S`, `I`, `P`, `R`, `C`, `O`, `A`, `G`, `M` y `X`, desde la 0.21 también `Z`, `W` y `V`, desde la 0.22.1 el sobre `Y` para quien está fuera del grupo y desde la 0.22.2 `K` (quitado). Si una nota no entra en un mensaje de 255 bytes, va en trozos: `C;reparto;n;jugador;i;total;trozo`. La nota nunca contiene `;` porque `tok()` la limpia.

**Fuera del grupo (0.22.1):** el botín maestro anota quién estaba en el grupo al sumar y al pedir cada ítem. Si alguien de esa lista sale del grupo, le sigue mandando lo de ese ítem (pedido, recordatorio, a quién fue, entregado, cierre) en un sobre `Y;destinatario;mensaje`. Va por el canal de la hermandad si es de la hermandad y, si no, por susurro. La primera vez también le manda el consejo (`S`) y el ítem (`I`). La respuesta vuelve igual, en un sobre, y el botín maestro la reenvía al grupo; solo la acepta de quien estuvo en ese ítem. Si gana, para el intercambio hay que tenerlo en el objetivo, dentro de las 2 h.

Si el juego bloquea los mensajes de addon, los ítems se anuncian en el chat de banda y los jugadores responden por susurro: `bis`, `menor` o `paso`, más el enlace del ítem.

**Requisito:** toda la banda necesita la 0.20 o más nueva. Si el botín maestro tiene un addon viejo, nunca pide intenciones y nadie recibe la ventana.

### Reglas (dato compartido sx1 `lr`, clave `rules`)

```
v1⇥CLASE=19dígitos,…⇥consejo⇥desencantar⇥resto⇥q:destino,…⇥encantador⇥id,id,…
```

- **Dónde está el formato:** es el mismo en `Council.lua` (`encodeRules`/`decodeRules`) y en `raidtrack/shared/lootRules.ts`. Si cambia, hay que cambiarlo en los dos a la vez.
- **Cómo se sincroniza:** ver [shared-sync.md](shared-sync.md).

## Probarlo sin raid

- `/rt loot demo`: abre un consejo de prueba vacío en el que sos el botín maestro. Lo llenás con Alt+clic sobre ítems de verdad (de tus bolsas o links).
- **Con el grupo:** estando en grupo, pedir intenciones o «Recordar a los que faltan» le abre la ventana a la gente del grupo con los ítems pedidos (mensaje `T`). Responden como en una raid y sus respuestas, con las notas, te llegan; de su lado no se guarda nada y se cierra cuando salís del demo o a los 15 minutos.
- `/rt loot demo off`: cierra el demo.

El demo no guarda nada ni abre intercambios, y solo manda por el canal la prueba con el grupo.

Fuera del juego: `lua tests/run.lua` prueba la lógica con las funciones del juego simuladas (`tests/wowstub.lua`).

## Pantallas del diseño y en qué versión salieron

Desde la 0.21 está todo lo del lienzo, salvo lo que se aclara abajo.

- **Para el jugador:**
  - El aviso previo «qué te sirve» (`LootLevantarJug`) y «Mis pedidos» (`LootDeliberarJug`) están en la pestaña «Esta instancia» de **Mi botín** (`/rt loot mio`). Se abre sola la primera vez que el looter suma ítems.
  - El mosaico «Consejo en curso» es el contador del mosaico «Reparto» de la ventana principal.
  - **¡Es tuyo!** (`LootAdjudicarJug`) muestra quién te lo pasa y si está en rango.
  - **Mi botín**, pestaña «Historial» (`LootCerrarJug`): recibidos en 30 días contra el promedio de la banda, asistencia y pedidos sin suerte. Además, la línea «Tuyo desde…» en el tooltip.
- **Para el botín maestro:**
  - Conteo de respuestas, «Recordar a los que faltan» y «Cerrar respuestas» (`LootPedir`).
  - Casillas para pedir solo algunos ítems (`LootLevantar`).
  - Ajustes de la sesión en la ventana del consejo, debajo de la lista de integrantes (`LootLevantar`).
  - Aviso 10 minutos antes de que venzan las 2 h para intercambiar (`LootAdjudicar`, `RaidBotinWeb`).
  - Resumen del consejo con «Copiar resumen», entregas pendientes y «Terminar el consejo» (`LootCerrar`). El resumen también se abre con `/rt loot pendientes`.
- **Reglas:** la regla «Único» (`LootReglas`). En la web, «Últimos cambios», el indicador «Al día con N addons» y buscadores para el encantador y los ítems «siempre al consejo» (`LootReglasWeb`, sitio 0.12).

**Lo que quedó afuera, a propósito:**

- **«Marcar en el mapa»** en ¡Es tuyo!: un addon no puede poner marcas en el mapa de otro jugador. En su lugar, el aviso dice si el looter está en rango para el intercambio.
- **«Lo que me falta»** en Mi botín: hace falta una lista de BiS por personaje, y la web todavía no la tiene.
- **Historial del consejo:** queda para una ventana aparte. La ventana que existe se llama «Historial de botín» y muestra todo el botín (`Historial`).

Protocolo 0.21: línea `lz1` (respuestas cerradas) y mensajes `Z` (cerradas), `W` (recordatorio) y `V` (vence el intercambio).

`Consejo` y `Tiradas` son diseños de la versión anterior, con tiradas que habilitaba el botín maestro. Con el modelo nuevo no se usan; quedan como referencia.
