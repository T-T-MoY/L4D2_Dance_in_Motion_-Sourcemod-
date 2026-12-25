# [L4D2] Dances in Motion — `dancing_in_motion`

Plugin para **Left 4 Dead 2** que agrega bailes y emotes con animaciones de Fortnite en movimiento (`!dance`, `!emotes`, etc.).
Incluye un **instalador gráfico unificado** con un asistente de **5 pasos** (ruta, SourceMod + Admin, plugin, modelos y cómo disfrutar del mod) y un **desinstalador único** para **Windows** y **Linux** (juego nativo o con **Proton**).

- **Plugin:** `dancing_in_motion.smx` (versión 1.0)
- **Autor:** `[T-T]MoY`
- **Créditos:** Kodua, Franc1sco franug, TheBO$$, Aleexxx, Foxhound y nearly civilized (código, modelos y animaciones usados).
- **Dependencia incluida:** SourceMod 1.12.0 + MetaMod:Source + Left4DHooks (`dependencia_sourcemod/`).

---

## Aviso importante: parámetro `-insecure`

Antes de iniciar el juego agrega **`-insecure`** en los parámetros de lanzamiento de Steam:

1. Abre Steam y haz clic derecho en **Left 4 Dead 2**.
2. Entra a **Propiedades → Opciones de lanzamiento**.
3. Escribe `-insecure` y guarda.

> Con `-insecure` activo **no podrás conectarte a servidores de Valve**.
> Si quieres desactivarlo, simplemente elimina `-insecure` de las opciones de lanzamiento.

El instalador unificado muestra este aviso en el paso final **Cómo disfrutar del mod**.

---

## Contenido del repositorio

```text
.
├── plugin/
│   ├── addons/
│   │   └── sourcemod/
│   │       ├── plugins/dancing_in_motion.smx
│   │       ├── scripting/dancing_in_motion.sp
│   │       ├── scripting/include/ (autoexecconfig.inc, colors.inc)
│   │       └── translations/dancing_in_motion.phrases.txt
│   └── cfg/
│       └── sourcemod/dancing_in_motion.cfg
├── emotes_models/
│   └── models/player/dancing/ (dancing_models.mdl/.vvd/.dx90.vtx)
├── dependencia_sourcemod/
│   ├── addons/sourcemod/ (SourceMod 1.12.0.7207 + Left4DHooks)
│   ├── addons/metamod/ (MetaMod:Source)
│   ├── addons/metamod.vdf y metamod_x64.vdf
│   └── cfg/sourcemod/
├── README.md
├── README_INSTALACION.txt
└── .gitignore
```

> El código y los ejecutables del instalador no se suben al repositorio (la carpeta `instalador/` está excluida en `.gitignore`). Los ejecutables compilados y el paquete de instalación manual se publican en **GitHub Releases**:
> **https://github.com/T-T-MoY/L4D2_Dance_in_Motion_-Sourcemod-/releases**

---

## Requisitos

1. **Left 4 Dead 2** instalado desde Steam (Windows, Linux nativo o Linux con Proton).
2. **MetaMod:Source**, **SourceMod 1.12.0 o superior** y **Left4DHooks** (`left4dhooks.smx` en `addons/sourcemod/plugins/`). El instalador unificado los instala en el paso **SourceMod + Admin** (opcional si ya los tienes instalados).
3. Para el **instalador unificado**:
   - **Windows / Proton:** usa el paquete incluido en el ejecutable (`dependencia_sourcemod/`), **no requiere internet**.
   - **Linux nativo:** descarga SourceMod y MetaMod desde sus sitios oficiales (requiere internet).
4. Para el **desinstalador**: no requiere internet.

---

## Instalación recomendada (instalador unificado)

Descarga desde **GitHub Releases** (`https://github.com/T-T-MoY/L4D2_Dance_in_Motion_-Sourcemod-/releases`):

- **Windows:** `Instalador_DancesInMotion_Windows.exe`
- **Linux:** `Instalador_DancesInMotion_Linux`

> Ambos instaladores ya incluyen el plugin y los modelos; no necesitas descargar archivos adicionales. En Windows/Proton también va incluido SourceMod/MetaMod/Left4DHooks (sin internet); en Linux nativo se descargan automáticamente si faltan.

El programa es un asistente de **5 pantallas** con **Atrás**, **Cancelar**, **Siguiente** y **Finalizar**:

### Paso 1 — Ruta de Left 4 Dead 2

1. Detecta automáticamente Steam y las rutas de Left 4 Dead 2 (incluye librerías de Steam adicionales, Flatpak y Snap en Linux). También puedes escribir la ruta o pulsar **Examinar...** o **Detectar automáticamente**.
2. La tarjeta de la ruta muestra un **✔ verde** si es válida o una **✘ roja** si falta el juego o la ruta no existe.
3. Pulsa **Siguiente** cuando la ruta sea válida.

### Paso 2 — SourceMod + Admin (opcional si no lo tienes instalado)

1. Si ya tienes SourceMod + MetaMod + Left4DHooks instalados, puedes omitir este paso con **Siguiente**.
2. Verifica con **✔ verde** / **✘ rojo**:
   - Ruta de `left4dead2`.
   - Juego Left 4 Dead 2.
   - Plataforma detectada: **Windows / Proton** o **Linux nativo**.
   - MetaMod:Source y SourceMod (si faltan, se instalan automáticamente).
   - Versión de SourceMod.
   - **Steam ID obligatorio** y permisos de administrador.
   - Archivo `admins_simple.ini`.
3. Pide tu **Steam ID**. Formatos aceptados:
   - `STEAM_0:0:12345678`
   - `STEAM_1:0:12345678`
   - `[U:1:24691356]`
   - SteamID64 de 17 dígitos (ej. `76561197984957085`)
4. Si no sabes cuál es tu Steam ID, pulsa **Obtener mi Steam ID (SteamDB)**: se abrirá el navegador en **SteamDB Calculator** (`https://steamdb.info/calculator/`) para buscarla con tu perfil de Steam.
5. Pulsa **Instalar SourceMod y admin**. El programa:
   - **Windows / Proton:** extrae el paquete incluido (`dependencia_sourcemod/`) con **SourceMod 1.12.0.7207**, **MetaMod:Source** (si falta) y **Left4DHooks** (`left4dhooks.smx` con su gamedata/data). Funciona sin conexión.
   - **Linux nativo:** descarga e instala SourceMod y MetaMod desde sus sitios oficiales.
   - Agrega o actualiza tu Steam ID en `left4dead2/addons/sourcemod/configs/admins_simple.ini` con los permisos indicados (por defecto `99:z`, administrador total). Si el archivo ya existía, se conserva y se hace una copia de seguridad.

Ejemplo de línea generada en `admins_simple.ini`:

```ini
"STEAM_0:0:12345678" "99:z"
```

### Paso 3 — Plugin [L4D2] Dances in Motion

1. Verifica con **✔ verde** / **✘ rojo**:
   - Ruta de Left 4 Dead 2.
   - Juego Left 4 Dead 2.
   - Plataforma del juego (Windows/Proton o Linux nativo).
   - MetaMod:Source.
   - SourceMod instalado.
   - Versión de SourceMod (mínimo 1.12.0).
   - Dependencia Left4DHooks.
   - Archivos del plugin incluidos.
2. Cuando **todas** las verificaciones están en verde, habilita el botón **Instalar plugin**.
3. Al instalar, copia dentro de `left4dead2/`:
   - `addons/sourcemod/plugins/dancing_in_motion.smx`
   - `addons/sourcemod/translations/dancing_in_motion.phrases.txt`
   - `addons/sourcemod/scripting/dancing_in_motion.sp` y sus includes
   - `cfg/sourcemod/dancing_in_motion.cfg` (si ya existe, **no se sobrescribe** salvo que marques la opción)
4. Guarda copias de seguridad de los archivos reemplazados en `left4dead2/instalador_backups/` (opción activada por defecto).

### Paso 4 — Modelos del plugin

1. **Sin estos modelos los bailes no se verán.** Los archivos están incrustados dentro del instalador (`3/3`), así que no hace falta buscar carpetas ni tener internet.
2. Pulsa **Instalar modelos** para copiarlos a `left4dead2/`:
   - `models/player/dancing/dancing_models.mdl`
   - `models/player/dancing/dancing_models.vvd`
   - `models/player/dancing/dancing_models.dx90.vtx`
3. También guarda copia de seguridad de los modelos reemplazados en `instalador_backups/`.

### Paso 5 — Cómo disfrutar del mod

- Muestra los comandos principales (`!dance`, `!dances`, `!emote`, `!emotes`, `!stopdance`), el aviso de `-insecure` y el enlace a nuestro Discord:
  **https://discord.gg/HdxhQmRBcK** — *Únete a nuestro Discord para compartir reportes y opiniones del mod*.
- Pulsa **Finalizar** y reinicia el mapa o el servidor para cargar el plugin.

---

## Ubicaciones típicas de Left 4 Dead 2

- **Windows:** `C:\Program Files (x86)\Steam\steamapps\common\Left 4 Dead 2\left4dead2`
- **Linux:** `~/.steam/steam/steamapps/common/Left 4 Dead 2/left4dead2`
- **Linux (ruta alternativa):** `~/.local/share/Steam/steamapps/common/Left 4 Dead 2/left4dead2`
- **Linux + Proton:** los archivos del juego siguen estando en `steamapps/common/Left 4 Dead 2/left4dead2`; el instalador detecta que son binarios de Windows (`engine.dll`) y usa el paquete de Windows para SourceMod/MetaMod.

---

## Instalación manual (alternativa)

La forma más fácil es descargar **`Instalacion_Manual_DancesInMotion.zip`** desde **GitHub Releases** y extraer su contenido dentro de `left4dead2/`. El paquete incluye SourceMod + MetaMod + Left4DHooks, el plugin, el cfg y los modelos.

También puedes hacerlo desde el repositorio:

1. Copia el contenido de `dependencia_sourcemod/` (carpetas `addons/` y `cfg/`) dentro de `left4dead2/` si todavía no tienes SourceMod, MetaMod y Left4DHooks. Si ya los tienes, basta con copiar `left4dhooks.smx` a `addons/sourcemod/plugins/` junto con su gamedata y data de `dependencia_sourcemod/`.
2. Copia `plugin/addons/` y `plugin/cfg/` dentro de `left4dead2/`.
3. Copia el contenido de `emotes_models/` (`models/player/dancing/...`) dentro de `left4dead2/`.
4. Agrega tu Steam ID en `left4dead2/addons/sourcemod/configs/admins_simple.ini` (si vas a administrar el servidor).
5. Reinicia el mapa o el servidor.

---

## Uso del plugin

| Comando | Descripción |
|---|---|
| `!dance`, `!dances`, `!emote`, `!emotes` | Abre el menú principal de bailes/emotes |
| `!stopdance` | Detiene el baile actual |
| `sm_setemotes <usuario> <id>` | (Admin) Fuerza un emote a un jugador |
| `sm_doemote <id>` | Ejecuta un emote |

En **Bailes**, selecciona **+más bailes (experimental)** y luego el baile deseado.

Configuración principal: `cfg/sourcemod/dancing_in_motion.cfg`
(`sm_emotes_clone_mode` queda en `1` por defecto, entre otras opciones de cámara, sonido, cooldown, etc.).

---

## Desinstalación (borrar todo el mod)

### Con el desinstalador único (recomendado)

Descarga desde **GitHub Releases**:

- **Windows:** `Desinstalador_DancesInMotion_Windows.exe`
- **Linux:** `Desinstalador_DancesInMotion_Linux`

El programa:

1. Detecta o permite seleccionar la carpeta `left4dead2`.
2. Muestra el estado actual: plugin, SourceMod, MetaMod, Left4DHooks y copias de seguridad.
3. Permite elegir qué quitar:
   - **Plugin [L4D2] Dances in Motion:** `dancing_in_motion.smx`, `dancing_in_motion.phrases.txt`, `dancing_in_motion.sp`, `cfg/sourcemod/dancing_in_motion.cfg`, `models/player/dancing/` y `sound/dancing/psy_gangnam_style.mp3`.
   - **SourceMod + MetaMod + Left4DHooks:** `addons/sourcemod/`, `addons/metamod/`, `addons/metamod.vdf`, `addons/metamod_x64.vdf` y `cfg/sourcemod/`.
   - **Copias de seguridad:** `instalador_backups/`.
4. Pide confirmación antes de borrar. Si eliges quitar SourceMod, advierte que se eliminarán **todos** los plugins, configuraciones y administradores de SourceMod (incluido `admins_simple.ini`) y que afecta a cualquier otro plugin de SourceMod.
5. Si solo quieres quitar el plugin conservando SourceMod para otros plugins, desmarca la opción de SourceMod.
6. Muestra un registro de lo eliminado.

Después de desinstalar, si ya no lo necesitas, quita `-insecure` de las opciones de lanzamiento de Steam si quieres volver a conectarte a servidores de Valve.

### Desinstalación manual (alternativa)

Borra estas rutas dentro de `left4dead2/` para quitar solo el plugin:

- `addons/sourcemod/plugins/dancing_in_motion.smx`
- `addons/sourcemod/translations/dancing_in_motion.phrases.txt`
- `addons/sourcemod/scripting/dancing_in_motion.sp`
- `cfg/sourcemod/dancing_in_motion.cfg`
- `models/player/dancing/` (contiene `dancing_models.mdl`, `.vvd` y `.dx90.vtx`)
- `sound/dancing/psy_gangnam_style.mp3` (si tu paquete incluye el sonido)
- Opcionalmente, `instalador_backups/` para quitar las copias de seguridad creadas por los instaladores.

Si además quieres quitar todo SourceMod/MetaMod/Left4DHooks (esto afecta a cualquier otro plugin de SourceMod que tengas instalado):

- `addons/sourcemod/`
- `addons/metamod/`
- `addons/metamod.vdf`
- `addons/metamod_x64.vdf`
- `cfg/sourcemod/`

---

## Notas

- El plugin compilado incluido corresponde al código fuente `plugin/addons/sourcemod/scripting/dancing_in_motion.sp`.
- El instalador unificado reemplaza a los instaladores separados anteriores: es un asistente de 5 pasos (ruta, SourceMod + Admin, plugin, modelos y cómo disfrutar del mod) con los modelos y el paquete de SourceMod incluidos dentro del ejecutable.
- La dependencia `dependencia_sourcemod/` se armó tomando como referencia los archivos por defecto de `sourcemod-1.12.0-git7265-windows`, copiando los existentes de la copia del juego (SourceMod 1.12.0.7207 + MetaMod:Source) y agregando `left4dhooks.smx` con su gamedata/data.
- El desinstalador único pide confirmación antes de borrar y permite quitar solo el plugin o también SourceMod + MetaMod + Left4DHooks y las copias de seguridad.
- Si quieres recompilar el plugin necesitas SourceMod 1.12+ y el include de Left4DHooks (`left4dhooks.inc`).
- Los ejecutables fueron compilados para **x86_64**. Los `.exe` son autocontenidos (no requieren DLLs adicionales).
- En Linux, el selector de carpetas usa GTK3; si tu escritorio no lo tiene, igual puedes escribir la ruta manualmente.
