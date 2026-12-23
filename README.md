# Addon Rebirth Track — F0 (medición)

Addon de la guild **Rebirth Knights** para [Rebirth Track](https://rebirthknights.fun). Por ahora el
addon **no sube nada** (no puede: los addons de WoW no tienen acceso a internet):

- prende el registro de combate avanzado al entrar a una banda o mazmorra;
- anota la sesión;
- sirve para medir qué datos deja el juego y cuántos.

## 1. Instalar

1. Copiá la carpeta `RebirthTrack/` (o descomprimí `RebirthTrack-f0.zip`) en la carpeta de AddOns
   de cada versión que juegues.
   - Windows: `C:\Program Files (x86)\World of Warcraft\<versión>\Interface\AddOns\`
   - Mac: `/Applications/World of Warcraft/<versión>/Interface/AddOns/`

   La carpeta de cada versión es:

   | Versión | Carpeta |
   |---|---|
   | Retail | `_retail_` |
   | Era y WoW Forever | `_classic_era_` |
   | Anniversary | `_anniversary_` |
   | MoP Classic | `_classic_` |

2. En la pantalla de personajes → **AddOns**, que figure *Rebirth Track*.
   - Si aparece "desactualizado", tildá **Cargar AddOns desactualizados**.
   - El número de interfaz real se ve en el juego con:
     ```
     /dump (select(4, GetBuildInfo()))
     ```
     Pasámelo y lo ajusto en el `.toc`.

## 2. Usar

- Al entrar a una banda dice en el chat *"registrando Karazhan… registro de combate avanzado
  ACTIVO"*. Al salir, cierra la sesión y apaga el registro (si lo había prendido él).
- Comandos:

  | Comando | Qué hace |
  |---|---|
  | `/rt` | Abre la ventana del addon (si ya está abierta, muestra el estado). |
  | `/rt mostrar` · `show` / `/rt ocultar` · `hide` | Abre o cierra la ventana (se puede mover y recuerda dónde quedó). |
  | `/rt ayuda` · `help` | Abre la ventana con la explicación de cómo usarlo. |
  | `/rt vincular` · `link` | Vincula el personaje a tu usuario de Discord en el sitio (la app lo sube al recargar o salir). |
  | `/rt estado` · `status` | Estado: registro prendido, modo avanzado, eventos, personajes, encuentros. |
  | `/rt registrar` · `start` / `/rt detener` · `stop` | Sesión manual en cualquier lado (para probar en el mundo). |
  | `/rt mazmorras` · `dungeons` | Prende o apaga el registro en mazmorras (desde 0.0.3 vienen prendidas). |
  | `/rt borrar` · `reset` | Borra las sesiones guardadas. |
  | `/rt minimapa` · `minimap` | Muestra u oculta el botón del minimapa (clic: ventana · clic derecho: vincular · arrastrar: mover). |
  | `/rt datos` · `data` | Cuenta qué datos del juego hay anotados (personajes, profesiones, eventos) para que la app los suba. Ver el encabezado de `RebirthTrack/Collect.lua`. |
  | `/rt loot` · `reparto` | Consejo de botín (botín maestro): el looter levanta todo (cada rareza a su destino), pide intenciones (Alt+clic sobre el ítem o desde la ventana; lo lleva el botín maestro o, sin botín maestro, el líder), cada uno responde BiS (con nota de hasta 300 letras), Mejora menor o Paso según las reglas de la guild, el consejo elige y el looter entrega por intercambio. `agregar [ítem]` y `pedir [ítem]` lo suman desde las bolsas; `reglas` abre las reglas (oficiales y GM); `cerrar` lo cierra. Ver el encabezado de `RebirthTrack/Council.lua`. |
  | `/rt jugadores` · `players` | Mérito, rendimiento (con la app), asistencia y botín de cada uno en las últimas 8 semanas. |
  | `/rt encuentros` · `encounters` | Las bandas registradas: peleas, duración y quiénes estuvieron. |
  | `/rt entregas` · `deliveries` | Lo decidido por el consejo que falta entregar (botín maestro). |
  | `/rt jefes` · `bosses` | Guía de jefes animada, por fases y por rol. |
  | `/rt ajustes` · `settings` | Opciones del addon. |
  | `/rt pedidos` · `requests` | Pedidos de materiales a la guild: «Solicitar a la Guild» (checkbox y cantidad) al lado de cada componente de la receta, panel con pestañas (Mis pedidos · Pendientes · En la guild · Revisores) donde el GM, los oficiales y los revisores trasladan, cierran o ponen vencimiento; «Requerido por» en el tooltip (Alt+clic copia los nombres) y aviso al vender o destruir. Ver el encabezado de `RebirthTrack/Requests.lua`. |

- El juego escribe lo anotado en
  `WTF/Account/<CUENTA>/SavedVariables/RebirthTrack.lua` **recién al hacer `/reload`, al salir o al
  desconectarse**.

## 3. Medir (una noche de raid)

Antes de entrar, en la PC donde jugás:

1. **Ritmo de volcado del log.** Dejá corriendo el vigilador en PowerShell durante la raid. Anota
   cada vez que el juego escribe el archivo y cuántos bytes:
   ```
   powershell -ExecutionPolicy Bypass -File tools\vigilar-log.ps1 -Logs "C:\Program Files (x86)\World of Warcraft\_anniversary_\Logs"
   ```
   Genera `vigilar-log.csv`.
2. **Jugar la raid** normal. Al terminar, `/rt` (anotá lo que dice) y `/reload`.
3. **Analizar el log**, con [Node.js](https://nodejs.org) instalado (en esa PC, o copiando el
   archivo a otra):
   ```
   node tools\medir-log.mjs "C:\...\Logs\WoWCombatLog-102426_210000.txt"
   ```
   Muestra:
   - tamaño y MB por hora;
   - cuánto pesaría un lote de 3 min comprimido;
   - si el modo avanzado quedó activo;
   - encuentros (kill/wipe y duración);
   - eventos más frecuentes;
   - **cada cuánto hay posición de cada jugador** (mediana, p90, p99).

## 4. Qué mandarme

- [ ] La salida de `medir-log.mjs` (o con `--json`).
- [ ] `vigilar-log.csv`.
- [ ] `RebirthTrack.lua` de SavedVariables.
- [ ] Versión jugada y el número de `/dump (select(4, GetBuildInfo()))`.
- [ ] Si se puede, el mismo ejercicio en otra versión (Forever sale el 2026-11-04).

Con eso cerramos la F0 y respondemos:
- ¿El log llega a disco seguido, o en ráfagas grandes? Define si el lote de 3 min es "casi en
  vivo".
- ¿Cuánto pesa una noche y un lote? Define el almacenamiento.
- ¿Cada cuánto hay posición de cada jugador? Define si el mapa de movimiento vale la pena.
- ¿Las tres versiones Classic escriben el mismo formato? Define si el parser es uno solo.

La subida de los registros la hace la app
[Rebirth Track Uploader](https://github.com/mgaliano-lab/rebirth-track-uploader), que además
instala y actualiza este addon sola.

## Publicar una versión

1. Subí `## Version:` en **todos** los `RebirthTrack/*.toc` y agregá arriba de todo en
   `CHANGELOG.md` la sección `## [X.Y.Z] - AAAA-MM-DD` con `### Para todos` (lo que se anuncia en
   Discord y va a CurseForge, sin tecnicismos) y `### Técnico`. Sin eso CI no publica
   (`scripts/changelog-check.sh`).
2. CurseForge: pusheá el tag `vX.Y.Z`. El workflow `release` corre las pruebas, arma el zip y lo sube a
   [CurseForge](https://legacy.curseforge.com/wow/addons/rebirth-track) (proyecto 1757092) y a un
   GitHub Release con las notas del changelog, y lo anuncia en el canal de novedades de Discord
   (`scripts/announce-release.sh`, con el token OIDC de GitHub). Necesita el secret `CF_API_TOKEN`
   (token de https://legacy.curseforge.com/account/api-tokens).
3. CDN del sitio: lo hace el mismo workflow con `scripts/release.sh` (secrets `CDN_AWS_ACCESS_KEY_ID` /
   `CDN_AWS_SECRET_ACCESS_KEY`, usuario IAM `rebirthknights-addon-ci` de `aws/rebirthknights/ci.tf`).
   A mano también se puede correr (con `AWS_PROFILE=mgaliano`). Arma dos zip:
   - el de instalar, con `RebirthTrack/` en la raíz;
   - el de herramientas.

   Los sube a `ast.rebirthknights.fun/addon/` y actualiza `latest.json`, que es lo que ofrece la
   pantalla de Raids. Una versión ya publicada no se pisa.

**Versión de prueba (antes del release):** pusheá el tag `vX.Y.Z-pre` (misma versión que los `.toc`).
El workflow corre las pruebas, sube el zip y `addon/beta.json` al CDN y crea un GitHub Release marcado
«prerelease». No sube a CurseForge ni anuncia en Discord. La app de la PC de los que prueban (admins
del sitio y quien tenga un personaje Guild Master; lo decide `/api/uploader/config` del sitio) baja esa
versión; el resto sigue con `latest.json`. Para pasarla a todos, pusheá `vX.Y.Z`: CurseForge, GitHub
Release y Discord como siempre, y `latest.json` pasa a apuntar al mismo zip que se probó.

## Pruebas

`lua tests/run.lua` corre el addon con una simulación mínima de la API de WoW (ventana, botones, comandos y que `/rt` quede registrado).

`node tools/emulador/servidor.mjs` levanta el addon en `http://127.0.0.1:8123` sin abrir el juego (hace falta LuaJIT): se ve la interfaz, se puede tocar y acepta comandos `/rt`. Arranca con una banda inventada; para usar una real, dejala en `tools/emulador/.cache/mundo.lua`, que no se sube. Es una aproximación: lo que cambie en pantalla se confirma en el juego.

## Documentación

- [docs/consejo-botin.md](docs/consejo-botin.md): consejo de botín (botín maestro). Decisiones, reglas, protocolo, modo demo y lo que falta del diseño.
- [docs/diseno/](docs/diseno/README.md): pantallas del diseño de Banda, Botín y Guild, en imagen y en HTML.
- [docs/shared-sync.md](docs/shared-sync.md): datos compartidos (sx1) entre el addon, la red de la guild, la app y la web.
- [docs/CHANGELOG-anterior.md](docs/CHANGELOG-anterior.md): versiones anteriores a la 0.2.0.

## Créditos

El código es MIT. Los íconos de `RebirthTrack/media/*.tga` son de Lorc, Delapouite, Sbed, Skoll y Zeromancer
([game-icons.net](https://game-icons.net)), con licencia [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/),
pasados a blanco. Los de `RebirthTrack/media/boss/` son propios.
