# Consejo de botín (botín maestro) — diseño e implementación

Desde addon 0.20.0 / sitio 0.11.0. Las pantallas del diseño están en [diseno/](diseno/README.md).

## Decisiones

- **Sin dados, votos ni tiempo límite.** Cada uno dice lo que quiere y el consejo decide, en general hablándolo por voz.
- **Respuestas:** **BiS**, con una nota opcional de hasta 300 caracteres que explica por qué; **Mejora menor**; **Paso**. Las respuestas viejas `offspec` y `transmog` se siguen leyendo.
- **Solo el botín maestro pide intenciones.** Lo hace con Shift+clic sobre el ítem, en las bolsas o en el cadáver, o desde la ventana del consejo: «Pedir intenciones» en cada fila o «Pedir todos».
- **El consejo lo arma el botín maestro.** Tiene la opción «Recordar para las próximas noches».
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
| `lx1` | consejo cerrado | reparto |

Los mensajes del canal son `S`, `I`, `P`, `R`, `C`, `O`, `A`, `G`, `M` y `X`. Si una nota no entra en un mensaje de 255 bytes, va en trozos: `C;reparto;n;jugador;i;total;trozo`. La nota nunca contiene `;` porque `tok()` la limpia.

Si el juego bloquea los mensajes de addon, los ítems se anuncian en el chat de banda y los jugadores responden por susurro: `bis`, `menor` o `paso`, más el enlace del ítem.

**Requisito:** toda la banda necesita la 0.20 o más nueva. Si el botín maestro tiene un addon viejo, nunca pide intenciones y nadie recibe la ventana.

### Reglas (dato compartido sx1 `lr`, clave `rules`)

```
v1⇥CLASE=19dígitos,…⇥consejo⇥desencantar⇥resto⇥q:destino,…⇥encantador⇥id,id,…
```

- **Dónde está el formato:** es el mismo en `Council.lua` (`encodeRules`/`decodeRules`) y en `raidtrack/shared/lootRules.ts`. Si cambia, hay que cambiarlo en los dos a la vez.
- **Cómo se sincroniza:** ver [shared-sync.md](shared-sync.md).

## Probarlo sin raid

- `/rt loot demo`: abre un consejo de prueba, solo en tu pantalla, con un ítem en cada estado: sin pedir, pedido con respuestas, entrega pendiente, entregado, liberado a todos, quedado por el botín maestro, al banco y a desencantar. Ahí sos el botín maestro.
- `/rt loot demo consejo`: lo mismo, pero lo ves como miembro del consejo.
- `/rt loot demo jugador`: lo ves como alguien a quien le piden intenciones.
- `/rt loot demo off`: cierra el demo.

El demo no manda nada por el canal, no guarda nada y no abre intercambios.

Fuera del juego: `lua tests/run.lua` prueba la lógica con las funciones del juego simuladas (`tests/wowstub.lua`).

## Lo que está en el diseño y todavía NO está implementado

En el lienzo de diseño hay más de lo que salió en la 0.20:

- **Para el jugador:**
  - El aviso previo «qué te sirve», antes de que pidan intenciones (`LootLevantarJug`).
  - La ventana «Mis pedidos» mientras el consejo decide y el mosaico «Consejo en curso» en la ventana principal (`LootDeliberarJug`).
  - El aviso «¡Es tuyo!» con «Marcar en el mapa» (`LootAdjudicarJug`).
  - La ventana «Mi botín», con lo que me falta, recibidos en 30 días y pedidos sin suerte, y la línea «tuyo desde…» en el tooltip (`LootCerrarJug`).
- **Para el botín maestro:**
  - Mientras se esperan respuestas: el conteo «faltan N» y los botones «Recordar a los que faltan» y «Cerrar respuestas ya» (`LootPedir`).
  - En la ventana para levantar el botín: casillas para elegir qué ítems pedir y los ajustes de la sesión (ocultar a quien no puede usarlo, avisar en el chat, abrir el intercambio solo al dar) (`LootLevantar`). Hoy los ítems se piden de a uno o todos juntos.
  - El aviso 10 minutos antes de que vencen las 2 h para poder intercambiar el ítem (`LootAdjudicar`, `RaidBotinWeb`).
  - En el cierre: el resumen con «Copiar resumen» y «Terminar la noche» (`LootCerrar`).
- **Reglas:**
  - La regla «Único» que el jugador ya tiene puesto (`LootReglas`).
  - En la web, el registro «Últimos cambios» y el indicador «Al día con N addons» (`LootReglasWeb`).
- **Historial:** el historial **del consejo** queda para una ventana aparte. La ventana que existe se llama ahora «Historial de botín» y muestra todo el botín (`Historial`).

`Consejo` y `Tiradas` son diseños de la versión anterior, con tiradas que habilitaba el botín maestro. Con el modelo nuevo no se usan; quedan como referencia.
