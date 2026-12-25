[L4D2] Dances in Motion (dancing_in_motion)
================================================================

Plugin para Left 4 Dead 2: bailes y emotes con animaciones de Fortnite en movimiento.
Autor: [T-T]MoY
Version del plugin: 1.0
Creditos: Kodua, Franc1sco franug, TheBO$$, Aleexxx, Foxhound, nearly civilized.

AVISO IMPORTANTE: -insecure
---------------------------
Antes de iniciar el juego agrega -insecure en las opciones de lanzamiento de Steam:
Steam -> clic derecho en Left 4 Dead 2 -> Propiedades -> Opciones de lanzamiento -> escribe -insecure.

Con -insecure activo NO podras conectarte a servidores de Valve.
Si quieres desactivarlo, elimina -insecure de las opciones de lanzamiento.

Paquete incluido:
- plugin/addons/sourcemod/plugins/dancing_in_motion.smx: plugin compilado.
- plugin/addons/sourcemod/scripting/dancing_in_motion.sp: codigo fuente actual.
- plugin/addons/sourcemod/scripting/include/: dependencias para recompilar (autoexecconfig.inc y colors.inc).
- plugin/addons/sourcemod/translations/dancing_in_motion.phrases.txt: frases (solo en/es).
- plugin/cfg/sourcemod/dancing_in_motion.cfg: configuracion recomendada (clone_mode queda en 1).
- emotes_models/models/player/dancing/: modelos del plugin (.mdl, .vvd, .dx90.vtx).
  (Los modelos y el paquete de SourceMod tambien van incrustados dentro del instalador.)
- dependencia_sourcemod/: SourceMod 1.12.0.7207 + MetaMod:Source + Left4DHooks, listo para copiar en left4dead2/.
- GitHub Releases:
  - Instalador_DancesInMotion_Windows.exe   (Windows .exe)
  - Instalador_DancesInMotion_Linux         (Linux / Proton)
  - Desinstalador_DancesInMotion_Windows.exe (Windows .exe)
  - Desinstalador_DancesInMotion_Linux       (Linux / Proton)
  - Instalacion_Manual_DancesInMotion.zip (instalacion manual completa)
  https://github.com/T-T-MoY/L4D2_Dance_in_Motion_-Sourcemod-/releases

INSTALACION RECOMENDADA CON EL INSTALADOR UNIFICADO
---------------------------------------------------
Descarga desde GitHub Releases:
https://github.com/T-T-MoY/L4D2_Dance_in_Motion_-Sourcemod-/releases
- Windows: Instalador_DancesInMotion_Windows.exe
- Linux (nativo o con Proton): Instalador_DancesInMotion_Linux
No necesitas descargar archivos adicionales: el instalador ya incluye el plugin y los modelos
(y en Windows/Proton tambien SourceMod/MetaMod/Left4DHooks sin internet).

El instalador unificado es un asistente de 5 pantallas con botones Atras, Cancelar,
Siguiente y Finalizar:

PANTALLA 1: Ruta de Left 4 Dead 2
1) Detecta Steam y la ruta de Left 4 Dead 2 (o escribela / pulsa Examinar / Detectar).
2) La tarjeta muestra un tick verde si la ruta es valida o una X roja si no lo es.
3) Pulsa Siguiente.

PANTALLA 2: SourceMod + Admin (opcional si no lo tienes instalado)
1) Si ya tienes SourceMod + MetaMod + Left4DHooks, puedes omitir este paso con Siguiente.
2) Verifica ruta, juego, plataforma, MetaMod, SourceMod y version.
3) Escribe tu Steam ID (obligatorio): STEAM_0:X:Y, [U:1:N] o SteamID64.
   Si no lo sabes, pulsa "Obtener mi Steam ID (SteamDB)" para abrir SteamDB Calculator.
   Los permisos por defecto son 99:z (administrador total).
4) Pulsa "Instalar SourceMod y admin":
   - En Windows/Proton instala el paquete incluido (SourceMod, MetaMod si falta y
     Left4DHooks) SIN internet.
   - En Linux nativo descarga SourceMod/MetaMod desde los sitios oficiales (requiere internet).
   - Configura tu Steam ID en left4dead2/addons/sourcemod/configs/admins_simple.ini.
5) Reinicia el servidor o el mapa y pulsa Siguiente.

PANTALLA 3: Plugin [L4D2] Dances in Motion
1) Verifica con tick verde / X roja:
   - Ruta de left4dead2 y juego Left 4 Dead 2
   - Plataforma (Windows/Proton o Linux nativo)
   - MetaMod:Source
   - SourceMod y su version (minimo 1.12.0)
   - Dependencia Left4DHooks (left4dhooks.smx en addons/sourcemod/plugins)
   - Archivos del plugin incluidos
2) Cuando todas las verificaciones estan en verde se habilita "Instalar plugin".
3) Se copian el plugin, traducciones, scripting y cfg dentro de left4dead2
   (la configuracion existente no se sobrescribe salvo que lo marques).
4) Pulsa Siguiente para instalar los modelos.

PANTALLA 4: Modelos del plugin
1) SIN ESTOS MODELOS LOS BAILES NO SE VERAN.
2) Los 3 modelos estan incrustados dentro del instalador, no requieren internet ni buscar carpetas.
3) Pulsa "Instalar modelos" para copiar models/player/dancing/ dentro de left4dead2.
4) Pulsa Siguiente.

PANTALLA 5: Como disfrutar del mod
- Muestra los comandos (!dance, !dances, !emote, !emotes, !stopdance), el aviso de -insecure
  y el enlace a nuestro Discord para compartir reportes y opiniones del mod:
  https://discord.gg/HdxhQmRBcK
- Pulsa Finalizar, agrega -insecure en las opciones de lanzamiento de Steam (si aun no lo hiciste)
  y reinicia el mapa o el servidor.

Las copias de seguridad de archivos reemplazados quedan en left4dead2/instalador_backups/.

DESINSTALADOR UNICO (BORRAR TODO EL MOD)
----------------------------------------
Descarga desde GitHub Releases:
- Windows: Desinstalador_DancesInMotion_Windows.exe
- Linux: Desinstalador_DancesInMotion_Linux

El desinstalador:
1) Detecta o permite seleccionar la carpeta left4dead2.
2) Muestra el estado actual: plugin, SourceMod, MetaMod, Left4DHooks y backups.
3) Permite marcar que quitar:
   - Plugin [L4D2] Dances in Motion: smx, frases, sp, cfg, modelos y sonido.
   - SourceMod + MetaMod + Left4DHooks: addons/sourcemod, addons/metamod,
     addons/metamod.vdf, addons/metamod_x64.vdf y cfg/sourcemod.
     ATENCION: esto borra TODOS los plugins, configs y admins de SourceMod
     (incluido admins_simple.ini) y afecta a cualquier otro plugin de SourceMod.
   - Copias de seguridad: instalador_backups.
4) Pide confirmacion antes de borrar ("Si, desinstalar").
5) Si solo quieres quitar el plugin conservando SourceMod, desmarca la opcion de SourceMod.
6) Muestra un registro de lo eliminado.

Si ya no necesitas el mod, quita -insecure de las opciones de lanzamiento de Steam
para poder conectarte de nuevo a servidores de Valve.

DESINSTALACION MANUAL (ALTERNATIVA)
-----------------------------------
Borra dentro de left4dead2/ para quitar solo el plugin:
- addons/sourcemod/plugins/dancing_in_motion.smx
- addons/sourcemod/translations/dancing_in_motion.phrases.txt
- addons/sourcemod/scripting/dancing_in_motion.sp
- cfg/sourcemod/dancing_in_motion.cfg
- models/player/dancing/ (dancing_models.mdl, .vvd y .dx90.vtx)
- sound/dancing/psy_gangnam_style.mp3 (si tu paquete incluye el sonido)
- instalador_backups/ (opcional, copias de seguridad)

Si ademas quieres quitar todo SourceMod/MetaMod/Left4DHooks (afecta a otros plugins):
- addons/sourcemod/
- addons/metamod/
- addons/metamod.vdf
- addons/metamod_x64.vdf
- cfg/sourcemod/

INSTALACION MANUAL (ALTERNATIVA)
--------------------------------
Opcion mas facil: descarga Instalacion_Manual_DancesInMotion.zip desde GitHub Releases y
extrae todo su contenido dentro de la carpeta left4dead2 de la PC. Ya incluye SourceMod +
MetaMod + Left4DHooks, el plugin, el cfg y los modelos.

Desde el repositorio:
1. Copia plugin/addons y plugin/cfg dentro de la carpeta left4dead2 de la PC.
2. Copia el contenido de emotes_models (models/player/dancing/...) dentro de left4dead2.
3. Si te falta SourceMod/MetaMod/Left4DHooks, copia el contenido de dependencia_sourcemod/
   dentro de left4dead2 (o solo left4dhooks.smx con su gamedata/data si ya tienes SourceMod).
4. Agrega tu Steam ID en left4dead2/addons/sourcemod/configs/admins_simple.ini si administras.
5. Reinicia el mapa o el servidor.

USO
---
- !dance / !dances / !emote / !emotes: abre el menu principal.
- En Bailes, selecciona +mas bailes (experimental) y luego el baile.
- !stopdance: detiene el baile.

Notas:
- En Linux con Proton, el instalador detecta binarios de Windows (engine.dll) y usa el
  paquete de Windows incluido en el instalador.
- El instalador unificado reemplaza a los instaladores separados anteriores y usa un asistente de 5 pantallas; los modelos y el paquete de SourceMod van incrustados dentro del ejecutable.
- El plugin compilado incluido corresponde al codigo fuente de este paquete.
