# Datos compartidos (sx1) — addon ↔ red de la guild ↔ app ↔ web

Desde addon 0.19.0 / sitio 0.10.0. Un solo formato para todo lo que varios tienen que ver igual:
notas por jefe, reservas de botín, registro de la guild, fichas de miembros, disposiciones de grupos,
hechizos que se siguen, reglas de ascenso e inactividad, y la última revisión antes del pull.

## Flujo

1. **En el juego, en vivo:** cada cambio se manda al instante por el canal de addons de la guild
   (prefijo `RTK1`). Todos los que tienen el addon lo ven igual (no hace falta la app).
2. **Juego → web:** cada addon guarda las líneas en `RebirthTrackDB.shared` (SavedVariables). La app
   sube el archivo cuando el juego lo escribe (al cerrar sesión, `/reload` o cerrar el juego) y el
   sitio se queda con la más nueva de cada clave.
3. **Web → juego:** lo que se edita en la web va en `Plans.lua` (`RebirthTrackShared`), que la app
   escribe en la carpeta del addon; al cargarlo, el addon toma lo más nuevo y lo reenvía a la guild.

Regla única de conflicto: **gana la línea con la hora (`at`) más alta** para la misma `kind`+`key`.
Un `data` vacío es un borrado (lápida) y también viaja.

## Línea

```
sx1;kind;key;at;guid;name;data
```

- `key` y `data` van con «%» para los caracteres reservados: `%`→`%25`, `;`→`%3B`, `|`→`%7C`,
  `"`→`%22`, `\`→`%5C`, salto de línea→`%0A`, retorno→`%0D`, tab→`%09`. Nada más se codifica.
- `at`: segundos Unix (entero). `guid`: GUID del personaje que lo escribió (vacío si viene de la web).
- `name`: quien lo escribió, nombre completo («Nombre Apellido» en Forever, `Nombre-Reino` en el
  resto). Desde la web: el personaje principal de la cuenta del sitio, o su nombre de usuario.
- Subcampos de `data` (cuando hay más de uno) separados por TAB (`\t`, que viaja como `%09`).

## Clases (`kind`)

| kind | key | data | quién puede escribir |
|---|---|---|---|
| `bn` nota por jefe | `instancia\|jefe` (jefe vacío = nota general de la instancia) | texto de la nota, con saltos de línea | oficiales |
| `rs` reserva | `idEvento\|GUID del personaje` | ids de ítem separados por coma (máx. 2), en orden de prioridad | el dueño del personaje, u oficiales |
| `gl` registro de la guild | `tipo\|nombre\|AAAAMMDD` | `tipo⇥nombre⇥detalle⇥porQuién` | cualquiera de la guild (es una observación) |
| `gm` ficha de miembro | nombre completo | `entró (Unix)⇥invitado por⇥nota del GM` | oficiales |
| `gd` disposición de grupos | `instancia\|jefe` | 8 grupos separados por TAB; cada uno nombres separados por coma | oficiales |
| `cs` hechizos que se siguen | `list` | ids de hechizo separados por coma | oficiales |
| `pr` regla de ascenso | rango de origen (índice) | `rango destino⇥días mínimos⇥% de asistencia mínimo` | GM / admins |
| `pr` inactividad | `inactive` | días | GM / admins |
| `rv` revisión | `AAAAMMDD\|nombre` | `comida⇥frasco⇥elixires⇥buffs⇥encantamientos⇥durabilidad⇥listo` (1/0, n/m, %) | el propio jugador |
| `lr` reglas de botín | `rules` | `v1⇥clases⇥consejo desde⇥desencantar desde⇥lo demás⇥por rareza⇥encantador⇥siempre al consejo` (ver `RebirthTrack/Council.lua` y `shared/lootRules.ts` del sitio) | oficiales y GM (en la web: admins) |

Tipos de `gl`: `j` entró · `l` se fue · `k` expulsado · `p` ascendido · `d` descendido · `r` volvió ·
`n` nota cambiada · `v` subió de nivel. `detalle`: rango nuevo («Recluta → Caballero»), nivel, etc.

Oficial, en el sitio: usuario con rol organizador (`canOrganize`) o personaje con rango de guild de
consejo. En el addon: el remitente con rango de oficial según la lista de la guild (como Requests.lua).

## Por el canal (RTK1)

- `Z;<línea sx1 sin el "sx1;">` si entra en 240 bytes.
- Si no: `U;<tag>;<i>;<n>;<trozo>` (tag = 6 caracteres al azar, i de 1 a n). Se arma al tener todos.
- `N;<hora más nueva que tengo>` al entrar: los demás, tras una espera al azar, mandan las más nuevas
  (hasta 80), salvo las que ya mandó otro mientras tanto.

## Plans.lua (web → addon)

```lua
RebirthTrackShared = {
  at = 1765000000,
  lines = {
    forever = { "sx1;bn;...", ... },
  },
}
-- Lo que solo sabe el sitio, por miembro: principal (si es alt), asistencia (8 semanas) y Discord.
RebirthTrackGuildWeb = {
  members = { forever = { "gw1;Nombre Apellido;Principal Apellido;asistió;bandas;@discord;profesiones" } },
}
-- Historial del consejo (8 semanas): una línea por ítem entregado o pedido.
RebirthTrackLootHistory = {
  forever = { "lh1;Nombre Apellido;itemId;respuesta;votos;cómo;hora;ganó(1/0)" },
}
```
