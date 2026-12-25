#include <sourcemod>
#include <sdktools>
#include <sdkhooks>
#include <colors>
#include <autoexecconfig>
#undef REQUIRE_PLUGIN
#include <adminmenu>
#include <left4dhooks>

#pragma semicolon 1
#pragma newdecls required

#define EF_BONEMERGE                (1 << 0)
#define EF_DIMLIGHT                 (1 << 2)
#define EF_NOSHADOW                 (1 << 4)
#define EF_BONEMERGE_FASTCULL       (1 << 7)
#define EF_NORECEIVESHADOW          (1 << 6)
#define EF_PARENT_ANIMATES          (1 << 9)
#define EF_NODRAW                   (1 << 5)
#define HIDEHUD_ALL                 (1 << 2)
#define HIDEHUD_CROSSHAIR           (1 << 8)
#define MAX_DANCE_WEAPONS           32
#define CVAR_FLAGS			FCVAR_PROTECTED

enum CameraMode
{
  CameraMode_Default = 0,
  CameraMode_Near = 1,
  CameraMode_Medium = 2,
  CameraMode_GameThirdPerson = 3,
  CameraMode_GameFirstPerson = 4,
  CameraMode_Front = 5
};

#define CAMCVAR_SHOULDER 0
#define CAMCVAR_DIST 1
#define CAMCVAR_OFFSET 2
#define CAMCVAR_HEIGHT 3
#define CAMCVAR_AIMDIST 4
#define CAMCVAR_IDEALDIST 5
#define CAMCVAR_COUNT 6

ConVar g_cvHidePlayers;

TopMenu hTopMenu;

ConVar g_cvFlagDancesMenu;
ConVar g_cvCooldown;
ConVar g_cvEmotesSounds;
ConVar g_cvHideWeapons;
ConVar g_cvFollowMode;
ConVar g_cvVelocityComp;
ConVar g_cvVelocityCompTime;
ConVar g_cvCameraNearDist;
ConVar g_cvCameraNearOffset;
ConVar g_cvCameraNearHeight;
ConVar g_cvCameraNearAimDist;
ConVar g_cvCameraMediumDist;
ConVar g_cvCameraMediumOffset;
ConVar g_cvCameraMediumHeight;
ConVar g_cvCameraMediumAimDist;
ConVar g_cvDebug;
ConVar g_cvDebugSkeleton;
ConVar g_cvCloneMode;
ConVar g_cvSkeletonRenderMode;
ConVar g_cvNoInterrupt;
ConVar g_cvGangnamRate;
ConVar g_cvBotsDance;
bool g_bClientSlow[MAXPLAYERS + 1];
bool g_bPsychicSoundAvailable;
bool g_bEmoteHasIntro[MAXPLAYERS + 1];
char g_sEmoteAnimation[MAXPLAYERS + 1][64];

static const char g_sExpDances[][3][64] =
{
  {"DanceMoves", "none", "ninja_dance_01"},
  {"Emote_Mask_Off_Intro", "Emote_Mask_Off_Loop", "hip_hop_good_vibes_mix_01_loop"},
  {"Emote_Zippy_Dance", "none", "emote_zippy_A"},
  {"ElectroShuffle", "none", "athena_emote_electroshuffle_music"},
  {"Emote_AerobicChamp", "none", "emote_aerobics_01"},
  {"Emote_Bendy", "none", "athena_music_emotes_bendy"},
  {"Emote_BandOfTheFort", "none", "athena_emote_bandofthefort_music"},
  {"Emote_Boogie_Down_Intro", "Emote_Boogie_Down", "emote_boogiedown"},
  {"Emote_Capoeira", "none", "emote_capoeira"},
  {"Emote_Charleston", "none", "athena_emote_flapper_music"},
  {"Emote_Chicken", "none", "athena_emote_chicken_foley_01"},
  {"Emote_Dance_NoBones", "none", "athena_emote_music_boneless"},
  {"Emote_Dance_Shoot", "none", "athena_emotes_music_shoot_v7"},
  {"Emote_Dance_SwipeIt", "none", "athena_emotes_music_swipeit"},
  {"Emote_Dance_Disco_T3", "none", "athena_emote_disco"},
  {"Emote_DG_Disco", "none", "athena_emote_disco"},
  {"Emote_Dance_Worm", "none", "athena_emote_worm_music"},
  {"Emote_Dance_Loser", "Emote_Dance_Loser_CT", "athena_music_emotes_takethel"},
  {"Emote_Dance_Breakdance", "none", "athena_emote_breakdance_music"},
  {"Emote_Dance_Pump", "none", "emote_groove_jam_a"},
  {"Emote_Dance_RideThePony", "none", "athena_emote_ridethepony_music_01"},
  {"Emote_Dab", "none", ""},
  {"Emote_EasternBloc_Start", "Emote_EasternBloc", "eastern_bloc_musc_setup_d"},
  {"Emote_FancyFeet", "Emote_FancyFeet_CT", "athena_emotes_lankylegs_loop_02"},
  {"Emote_FlossDance", "none", "athena_emote_floss_music"},
  {"Emote_FlippnSexy", "none", "emote_flippnSexy"},
  {"Emote_Fresh", "none", "athena_emote_fresh_music"},
  {"Emote_GrooveJam", "none", "emote_groove_jam_a"},
  {"Emote_guitar", "none", "br_emote_shred_guitar_mix_03_loop"},
  {"Emote_Hillbilly_Shuffle_Intro", "Emote_Hillbilly_Shuffle", "emote_hillbilly_shuffle"},
  {"Emote_Hiphop_01", "Emote_Hip_Hop", "s5_hiphop_breakin_132bmp_loop"},
  {"Emote_Hula_Start", "Emote_Hula", "emote_hula_01"},
  {"Emote_InfiniDab_Intro", "Emote_InfiniDab_Loop", "athena_emote_infinidab"},
  {"Emote_Intensity_Start", "Emote_Intensity_Loop", "emote_intensity"},
  {"Emote_IrishJig_Start", "Emote_IrishJig", "emote_irish_jig_foley_music_loop"},
  {"Emote_KoreanEagle", "none", "athena_music_emotes_koreaneagle"},
  {"Emote_Kpop_02", "none", "emote_kpop_01"},
  {"Emote_LivingLarge", "none", "emote_livinglarge_A"},
  {"Emote_Maracas", "none", "emote_samba_new_b"},
  {"Emote_PopLock", "none", "athena_emote_poplock"},
  {"Emote_PopRock", "none", "emote_poprock_01"},
  {"Emote_RobotDance", "none", "athena_emote_robot_music"},
  {"Emote_T-Rex", "none", "emote_dino_complete"},
  {"Emote_TechnoZombie", "none", "athena_emote_founders_music"},
  {"Emote_Twist", "none", "athena_emotes_music_twist"},
  {"Emote_WarehouseDance_Start", "Emote_WarehouseDance_Loop", "emote_warehouse"},
  {"Emote_Wiggle", "none", "wiggle_music_loop"},
  {"Emote_Youre_Awesome", "none", "youre_awesome_emote_music"},
  {"Emote_Smooth_Moves", "none", "smooth_moves"},
  {"Emote_Friday13", "none", "california_girls"},
  {"Emote_Thanos_Twerk", "none", "thanos_twerk"},
  {"Emote_Gangnam_Style", "none", "Psychic"},
  {"Emote_InDaGhetto", "none", "Emote_Vivid"},
  {"Emote_BlindingLights", "none", "Emote_Autumn_Tea"},
  {"Emote_Griddy", "none", "Emote_Griddles_Music"},
  {"Emote_ILikeToMoveIt", "none", "Emote_JumpingJoy"},
  {"Emote_Macarena", "none", "Emote_Macaroon_Music"},
  {"Emote_NeverGonna", "none", "Emote_NeverGonna"},
  {"Emote_NinjaStyle", "none", "Emote_Tour_Bus"},
  {"Emote_PumpkinDance", "none", "pumpkin_dance"},
  {"Emote_PumpUpTheJam", "none", "Deflated_Emote_Music"},
  {"Emote_Renegade", "none", "Emote_Just_Home_Music"},
  {"Emote_RushinAround", "none", "Emote_Comrade"},
  {"Emote_SaySo", "none", "Emote_HotPink"},
  {"Emote_Stuck", "none", "Emote_Downward"},
  {"Emote_ToosieSlide", "none", "Emote_Art_Giant"},
  {"Emote_AirShredder", "none", "Air_Guitar_Emote"},
  {"Emote_Crossbounce", "none", "Emote_Blaster"},
  {"Emote_DistractionDance", "none", "distraction"},
  {"Emote_Headbanger", "none", "Headbanger_Music"},
  {"Emote_HitchHiker", "none", "Hitchhiker_Music"},
  {"Emote_ItsGoTime", "none", "ItsGoTime_Music"},
  {"Emote_KneeSlapper", "none", "KneeSlapper_Music"},
  {"Emote_Showstopper", "none", "Showstopper_Music"},
  {"Emote_Sprinkler", "none", "Sprinkler_Music"},
  {"Emote_Gmod", "none", "gmod_select"},
  {"Emote_ChickenDance", "none", "pollo_dance"},
  {"Emote_Ghostbusters", "none", "toastbust"},
  {"Emote_Martian", "none", "leave_the_door"},
  {"Emote_RememberMe_Intro", "Emote_RememberMe_Loop", "unforgettable"},
  {"Emote_Rollie", "none", "rollie_rollie"},
  {"Emote_Scenario", "none", "scenariooo"},
  {"Emote_Tpose", "none", ""},
  {"Emote_SmoothDrive", "none", "dropit"}
};
char g_sDebugPath[PLATFORM_MAX_PATH];
bool g_bDebugLogReady;
float g_fLastDebugTime[MAXPLAYERS + 1];
bool g_bCloneInvalidLogged[MAXPLAYERS + 1];

// Seguimiento suave (anti fantasma / anti micro-teletransporte)
ConVar g_cvMoveMethod;
ConVar g_cvPitchCompScale;
ConVar g_cvTiltFix;
ConVar g_cvTiltAxis;
ConVar g_cvParentAttachment;
ConVar g_cvMaxViewPitch;
ConVar g_cvNetPropsEveryTick;
ConVar g_cvHostInterpAuto;
ConVar g_cvHostInterp;
ConVar g_cvHostInterpRatio;
ConVar g_cvHostUpdaterate;
ConVar g_cvHostSmooth;
int g_iInterpBumps[MAXPLAYERS+1];
int g_iSnapCalls[MAXPLAYERS+1];
int g_iSnapCallsLast[MAXPLAYERS+1];
bool g_bSkeletonParented[MAXPLAYERS+1];
int g_iClientTiltFix[MAXPLAYERS+1];
int g_iClientAttachmentIndex[MAXPLAYERS+1];
int g_iIntermediateEnt[MAXPLAYERS+1];
bool g_bPitchClampApplied[MAXPLAYERS+1];
bool g_bPitchUpKnown[MAXPLAYERS+1];
bool g_bPitchDownKnown[MAXPLAYERS+1];
int g_iPitchQueryPending[MAXPLAYERS+1];
int g_iPitchQueryGen[MAXPLAYERS+1];
char g_sPitchUpOrig[MAXPLAYERS+1][32];
char g_sPitchDownOrig[MAXPLAYERS+1][32];
int g_iSavedPlayerEffects[MAXPLAYERS+1];
char g_sClientInterp[MAXPLAYERS+1][16];
char g_sClientInterpRatio[MAXPLAYERS+1][16];
char g_sClientUpdaterate[MAXPLAYERS+1][16];
char g_sClientSmooth[MAXPLAYERS+1][16];
bool g_bClientInterpSaved[MAXPLAYERS+1];
bool g_bHostInterpApplied[MAXPLAYERS+1];

int g_iEmoteEnt[MAXPLAYERS+1];
int g_iEmoteClone[MAXPLAYERS+1];
int g_iEmoteSoundEnt[MAXPLAYERS+1];

int g_EmotesTarget[MAXPLAYERS+1];

char g_sEmoteSound[MAXPLAYERS+1][PLATFORM_MAX_PATH];

bool g_bClientDancing[MAXPLAYERS+1];


Handle CooldownTimers[MAXPLAYERS+1];
bool g_bEmoteCooldown[MAXPLAYERS+1];

// Fase 8 (drop): al bailar se sueltan todas las armas/objetos; solo se guarda
// y restaura el flag del viewmodel, que debe quedar oculto mientras dura el baile.
bool g_bDanceViewmodelHidden[MAXPLAYERS+1];
int g_iDanceSavedDrawViewmodel[MAXPLAYERS+1];
float g_fLastWeaponDropRetry[MAXPLAYERS+1];

CameraMode g_iCameraMode[MAXPLAYERS+1];
bool g_bCamActive[MAXPLAYERS+1];
float g_fSavedForceExternalView[MAXPLAYERS+1];
int g_iSavedHideHud[MAXPLAYERS+1];
int g_iSavedViewEntity[MAXPLAYERS+1];
bool g_bCamShoulderUsed[MAXPLAYERS+1];
bool g_bCamGameThirdPersonUsed[MAXPLAYERS+1];
bool g_bCamSnapshotRequested[MAXPLAYERS+1];
bool g_bCamSnapshotReady[MAXPLAYERS+1];
bool g_bCamRestoreWhenReady[MAXPLAYERS+1];
int g_iCamQueryPending[MAXPLAYERS+1];
int g_iCamQueryGen[MAXPLAYERS+1];
char g_sPrevCamCvar[MAXPLAYERS+1][CAMCVAR_COUNT][32];
bool g_bWarnedNoThirdPerson[MAXPLAYERS+1];

Handle g_EmoteForward;
Handle g_EmoteForward_Pre;
bool g_bHooked[MAXPLAYERS + 1];

int g_iSavedRenderColor[MAXPLAYERS+1][4];
RenderMode g_iSavedRenderMode[MAXPLAYERS+1];




void DebugLog(const char[] format, any ...)
{
  if (!g_bDebugLogReady || g_cvDebug == null || !g_cvDebug.BoolValue) return;
  char message[512]; VFormat(message, sizeof(message), format, 2);
  LogToFileEx(g_sDebugPath, "%s", message);
}

void MenuLog(const char[] format, any ...)
{
  if (!g_bDebugLogReady) return;
  char message[512]; VFormat(message, sizeof(message), format, 2);
  LogToFileEx(g_sDebugPath, "%s", message);
}

public Plugin myinfo =
{
  name = "[L4D2] Dances in Motion",
  author = "[T-T]MoY",
  description = "Bailes y emotes con animaciones de Fortnite en movimiento para Left 4 Dead 2. Créditos a Kodua, Franc1sco franug, TheBO$$, Aleexxx, Foxhound y nearly civilized por su código, modelos y animaciones.",
  version = "1.0",
  url = ""
};

public void OnPluginStart()
{	
  LoadTranslations("common.phrases");
  LoadTranslations("dancing_in_motion.phrases");
  
  RegConsoleCmd("sm_emotes", Command_Menu);
  RegConsoleCmd("sm_emote", Command_Menu);
  RegConsoleCmd("sm_dances", Command_Menu);	
  RegConsoleCmd("sm_dance", Command_Menu);
  RegAdminCmd("sm_setemotes", Command_Admin_Emotes, ADMFLAG_GENERIC, "[T-T] Uso: sm_setemotes <#userid|name> [ID del emote]");
  RegAdminCmd("sm_setemote", Command_Admin_Emotes, ADMFLAG_GENERIC, "[T-T] Uso: sm_setemotes <#userid|name> [ID del emote]");
  RegAdminCmd("sm_setdances", Command_Admin_Emotes, ADMFLAG_GENERIC, "[T-T] Uso: sm_setemotes <#userid|name> [ID del emote]");
  RegAdminCmd("sm_setdance", Command_Admin_Emotes, ADMFLAG_GENERIC, "[T-T] Uso: sm_setemotes <#userid|name> [ID del emote]");

  RegConsoleCmd("sm_doemote", Command_Do_Emotes, "[T-T] Uso: sm_doemote [ID del emote]");
  RegConsoleCmd("sm_dodance", Command_Do_Emotes, "[T-T] Uso: sm_dodance [ID del emote]");
  RegConsoleCmd("sm_stopdance", Command_StopDance, "[T-T] Detiene el baile actual.");

  HookEvent("player_death", 	Event_PlayerDeath, 	EventHookMode_Pre);
  HookEvent("player_team", 	Event_PlayerTeam, 	EventHookMode_Pre);
  HookEvent("round_start",  Event_Start);
  HookEvent("player_incapacitated", Event_StopEmote);
  HookEvent("tongue_grab", Event_SpecialCaught);
  HookEvent("jockey_ride", Event_SpecialCaught);
  HookEvent("lunge_pounce", Event_SpecialCaught);
  HookEvent("charger_carry_start", Event_SpecialCaught);
  Extras_OnPluginStart();
  
  /**
    Convars
  **/
  
  AutoExecConfig_SetFile("dancing_in_motion");

  g_cvEmotesSounds = AutoExecConfig_CreateConVar("sm_emotes_sounds", "1", "Activa o desactiva los sonidos de los emotes.", _, true, 0.0, true, 1.0);
  g_cvCooldown = AutoExecConfig_CreateConVar("sm_emotes_cooldown", "1.0", "Enfriamiento de los emotes en segundos. -1 o 0 = sin enfriamiento.");
  g_cvFlagDancesMenu = AutoExecConfig_CreateConVar("sm_dances_admin_flag_menu", "", "Flag de admin para bailes (vacío para todos los jugadores).");
  g_cvHideWeapons = AutoExecConfig_CreateConVar("sm_emotes_hide_weapons", "1", "Oculta las armas al bailar.", _, true, 0.0, true, 1.0);
  g_cvHidePlayers = AutoExecConfig_CreateConVar("sm_emotes_hide_enemies", "0", "Oculta a los jugadores enemigos al bailar.", _, true, 0.0, true, 1.0);
  g_cvHidePlayers.BoolValue = g_cvHidePlayers.BoolValue;
  g_cvFollowMode = AutoExecConfig_CreateConVar("sm_emotes_follow_mode", "0", "(heredado, sin uso) 0 = enlazar el prop de animación al jugador; 1 = seguir con TeleportEntity cada frame. Ver sm_emotes_move_method.", _, true, 0.0, true, 1.0);
  g_cvVelocityComp = AutoExecConfig_CreateConVar("sm_emotes_velocity_comp", "0", "Compensa el retraso de interpolación del esqueleto extrapolando según la velocidad del jugador. 0 = desactivado (comportamiento actual), 1 = activado. No cambia los FPS ni cl_interp.", _, true, 0.0, true, 1.0);
  g_cvVelocityCompTime = AutoExecConfig_CreateConVar("sm_emotes_velocity_comp_time", "0.1", "Tiempo de adelanto en segundos usado por la compensación por velocidad (normalmente el cl_interp del cliente, por ejemplo 0.1).", _, true, 0.0, true, 1.0);
  g_cvCameraNearDist = AutoExecConfig_CreateConVar("sm_emotes_camera_near_dist", "70", "Cámara cerca (RE4 al hombro): valor de c_thirdpersonshoulderdist.", _, true, 1.0, true, 500.0);
  g_cvCameraNearOffset = AutoExecConfig_CreateConVar("sm_emotes_camera_near_offset", "30", "Cámara cerca (RE4 al hombro): valor de c_thirdpersonshoulderoffset.", _, true, -200.0, true, 200.0);
  g_cvCameraNearHeight = AutoExecConfig_CreateConVar("sm_emotes_camera_near_height", "10", "Cámara cerca (RE4 al hombro): valor de c_thirdpersonshoulderheight.", _, true, -200.0, true, 200.0);
  g_cvCameraNearAimDist = AutoExecConfig_CreateConVar("sm_emotes_camera_near_aimdist", "120", "Cámara cerca (RE4 al hombro): valor de c_thirdpersonshoulderaimdist.", _, true, 0.0, true, 1000.0);
  g_cvCameraMediumDist = AutoExecConfig_CreateConVar("sm_emotes_camera_medium_dist", "110", "Cámara media (GTA V): valor de c_thirdpersonshoulderdist.", _, true, 1.0, true, 500.0);
  g_cvCameraMediumOffset = AutoExecConfig_CreateConVar("sm_emotes_camera_medium_offset", "15", "Cámara media (GTA V): valor de c_thirdpersonshoulderoffset.", _, true, -200.0, true, 200.0);
  g_cvCameraMediumHeight = AutoExecConfig_CreateConVar("sm_emotes_camera_medium_height", "8", "Cámara media (GTA V): valor de c_thirdpersonshoulderheight.", _, true, -200.0, true, 200.0);
  g_cvCameraMediumAimDist = AutoExecConfig_CreateConVar("sm_emotes_camera_medium_aimdist", "160", "Cámara media (GTA V): valor de c_thirdpersonshoulderaimdist.", _, true, 0.0, true, 1000.0);
  
  g_cvDebug = AutoExecConfig_CreateConVar("sm_emotes_debug", "0", "Activa el registro de depuración de los emotes.", _, true, 0.0, true, 1.0);
  g_cvDebugSkeleton = AutoExecConfig_CreateConVar("sm_emotes_debug_skeleton", "0", "Muestra el esqueleto animado en lugar de ocultarlo mientras baila.", _, true, 0.0, true, 1.0);
  g_cvCloneMode = AutoExecConfig_CreateConVar("sm_emotes_clone_mode", "1", "Modo de enlace del clon del superviviente: 0 = padre bonemerge; 1 = prop_dynamic_ornament SetAttached.", _, true, 0.0, true, 1.0);
  g_cvSkeletonRenderMode = AutoExecConfig_CreateConVar("sm_emotes_skeleton_render_mode", "0", "Modo del esqueleto oculto: 0 = rendermode 10; 1 = rendermode 1 con alpha 0.", _, true, 0.0, true, 1.0);
  g_cvNoInterrupt = AutoExecConfig_CreateConVar("sm_emotes_no_interrupt", "0", "Cuando está activado, saltar y usar no detienen el baile y los bailes pueden iniciarse en el aire.", _, true, 0.0, true, 1.0);
  // La secuencia MDL de Gangnam es de 36 fps x 219 frames (~6.06 s); la cantidad de tiempos no está codificada.
  // Empieza en velocidad 1.0 para que el dueño del servidor la calibre a los 132 BPM deseados.
  g_cvGangnamRate = AutoExecConfig_CreateConVar("sm_emotes_gangnam_rate", "0.84", "Velocidad de reproducción para la opción Gangnam Style a 132 BPM.");
  g_cvBotsDance = AutoExecConfig_CreateConVar("sm_emotes_bots_dance", "0", "Aplica Gangnam Style a todos los bots supervivientes.", _, true, 0.0, true, 1.0);
  g_cvMoveMethod = AutoExecConfig_CreateConVar("sm_emotes_move_method", "2", "Método de seguimiento del esqueleto: 0 = TeleportEntity cada frame (antiguo); 1 = TeleportEntity y restaurar el frame de interpolación; 2 = enlazar al jugador con corrección de inclinación (predeterminado); 3 = asignar la velocidad del esqueleto en lugar de TeleportEntity al moverse. Se aplica al iniciar un baile; si se cambia mientras baila, se detiene el baile activo.", _, true, 0.0, true, 3.0);
  g_cvPitchCompScale = AutoExecConfig_CreateConVar("sm_emotes_pitch_comp_scale", "-1.0", "Método 2: multiplicador del pitch de la vista aplicado por la compensación de inclinación. Prueba -1.0, 1.0, 0.0 en el protocolo de prueba.", _, true, -2.0, true, 2.0);
  g_cvTiltFix = AutoExecConfig_CreateConVar("sm_emotes_tilt_fix", "1", "Candidato de inclinación del método 2: 0 = compensación antigua con SetEntProp interpolado; 1 = compensación + ajuste (snap) de la transformación local cada tick vía TeleportEntity (recomendado); 2 = enlazar el esqueleto a un attachment del jugador (sm_emotes_parent_attachment) + snap; 3 = info_target intermedio enlazado al jugador + snap; 4 = no soportado por SourceMod (vuelve a 1); 5 = límite de pitch de cámara (sm_emotes_max_view_pitch) + snap. Cambiarlo mientras baila detiene el baile activo.", _, true, 0.0, true, 5.0);
  g_cvTiltAxis = AutoExecConfig_CreateConVar("sm_emotes_tilt_comp_axis", "0", "Eje de compensación del método 2: 0 = pitch local (recomendado); 1 = roll local; 2 = pitch y roll locales. Se aplica en vivo al pitch de la vista escalado.", _, true, 0.0, true, 2.0);
  g_cvParentAttachment = AutoExecConfig_CreateConVar("sm_emotes_parent_attachment", "forward", "Método 2 / tilt_fix 2: nombre del attachment del jugador usado como padre del esqueleto (por ejemplo forward, spine, survivor_light). Cambiarlo mientras baila detiene el baile activo.");
  g_cvMaxViewPitch = AutoExecConfig_CreateConVar("sm_emotes_max_view_pitch", "0", "Método 2 / tilt_fix 5 (último recurso): pitch máximo absoluto de la vista en grados mientras baila; 0 = desactivado. Cambia el límite de pitch de la cámara mediante cl_pitchup/cl_pitchdown y lo restaura al detener el baile. Cambiarlo mientras baila detiene el baile activo.", _, true, 0.0, true, 89.0);
  g_cvNetPropsEveryTick = AutoExecConfig_CreateConVar("sm_emotes_netprops_every_tick", "1", "Establece m_bSimulatedEveryTick y m_bAnimatedEveryTick en el esqueleto cuando sea compatible.", _, true, 0.0, true, 1.0);
  g_cvHostInterpAuto = AutoExecConfig_CreateConVar("sm_emotes_host_interp_auto", "0", "Candidato para el host (listen): envía temporalmente las cvars de interpolación al host mientras baila. 0 = desactivado; 1 = activado. Restaura los valores al detener.", _, true, 0.0, true, 1.0);
  g_cvHostInterp = AutoExecConfig_CreateConVar("sm_emotes_host_interp", "0.05", "cl_interp objetivo usado solo por sm_emotes_host_interp_auto.");
  g_cvHostInterpRatio = AutoExecConfig_CreateConVar("sm_emotes_host_interp_ratio", "2", "cl_interp_ratio objetivo usado solo por sm_emotes_host_interp_auto.", _, true, 0.0, true, 5.0);
  g_cvHostUpdaterate = AutoExecConfig_CreateConVar("sm_emotes_host_updaterate", "20", "cl_updaterate objetivo usado solo por sm_emotes_host_interp_auto.", _, true, 1.0, true, 100.0);
  g_cvHostSmooth = AutoExecConfig_CreateConVar("sm_emotes_host_smooth", "0", "cl_smooth objetivo usado solo por sm_emotes_host_interp_auto.", _, true, 0.0, true, 1.0);
  char debugDir[PLATFORM_MAX_PATH];
  BuildPath(Path_SM, debugDir, sizeof(debugDir), "logs");
  if (!DirExists(debugDir))
    CreateDirectory(debugDir);
  BuildPath(Path_SM, g_sDebugPath, sizeof(g_sDebugPath), "logs/dancing_in_motion_debug.log");
  File debugFile = OpenFile(g_sDebugPath, "a");
  if (debugFile != null)
  {
    delete debugFile;
    g_bDebugLogReady = true;
  }
  else
  {
    // Respaldo: escribir directamente en la raíz de SourceMod si no se pudo usar logs/.
    BuildPath(Path_SM, g_sDebugPath, sizeof(g_sDebugPath), "dancing_in_motion_debug.log");
    File fallbackLog = OpenFile(g_sDebugPath, "a");
    if (fallbackLog != null)
    {
      delete fallbackLog;
      g_bDebugLogReady = true;
    }
  }
  AutoExecConfig_ExecuteFile();
  HookConVarChange(g_cvGangnamRate, OnGangnamRateChanged);
  HookConVarChange(g_cvMoveMethod, OnMoveMethodChanged);
  HookConVarChange(g_cvTiltFix, OnTiltBehaviorChanged);
  HookConVarChange(g_cvParentAttachment, OnTiltBehaviorChanged);
  HookConVarChange(g_cvMaxViewPitch, OnTiltBehaviorChanged);
  HookConVarChange(g_cvPitchCompScale, OnTiltCompChanged);
  HookConVarChange(g_cvTiltAxis, OnTiltCompChanged);
  char loadedAttachment[64];
  g_cvParentAttachment.GetString(loadedAttachment, sizeof(loadedAttachment));
  DebugLog("Configuración cargada: move_method=%d tilt_fix=%d tilt_axis=%d pitch_comp_scale=%.2f parent_attachment=%s max_view_pitch=%.1f", g_cvMoveMethod.IntValue, g_cvTiltFix.IntValue, g_cvTiltAxis.IntValue, g_cvPitchCompScale.FloatValue, loadedAttachment, g_cvMaxViewPitch.FloatValue);
  
  AutoExecConfig_CleanFile();
  
  /**
    End Convars
  **/

  TopMenu topmenu;
  if (LibraryExists("adminmenu") && ((topmenu = GetAdminTopMenu()) != null))
  {
    OnAdminMenuReady(topmenu);
  }	
  
  g_EmoteForward = CreateGlobalForward("fnemotes_OnEmote", ET_Ignore, Param_Cell);
  g_EmoteForward_Pre = CreateGlobalForward("fnemotes_OnEmote_Pre", ET_Event, Param_Cell);
  MenuLog("Plugin cargado.");
}

public void OnGangnamRateChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
  float rate = StringToFloat(newValue);
  for (int client = 1; client <= MaxClients; client++)
  {
    if (!g_bClientDancing[client] || g_bClientSlow[client]) continue;
    int ent = EntRefToEntIndex(g_iEmoteEnt[client]);
    if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent)) SetEntPropFloat(ent, Prop_Send, "m_flPlaybackRate", rate);
  }
  DebugLog("Configuración cambiada: sm_emotes_gangnam_rate anterior=%s nuevo=%s", oldValue, newValue);
}

void StopActiveDancesForConfig(const char[] reason)
{
  for (int client = 1; client <= MaxClients; client++)
  {
    if (g_bClientDancing[client]) StopEmote(client, reason);
  }
}

public void OnMoveMethodChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
  DebugLog("Configuración cambiada: sm_emotes_move_method anterior=%s nuevo=%s", oldValue, newValue);
  StopActiveDancesForConfig("método de seguimiento cambiado");
}

public void OnTiltBehaviorChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
  char cvarName[64];
  convar.GetName(cvarName, sizeof(cvarName));
  DebugLog("Configuración cambiada: %s anterior=%s nuevo=%s", cvarName, oldValue, newValue);
  StopActiveDancesForConfig("comportamiento de inclinación cambiado");
}

public void OnTiltCompChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
  char cvarName[64];
  convar.GetName(cvarName, sizeof(cvarName));
  DebugLog("Configuración cambiada: %s anterior=%s nuevo=%s", cvarName, oldValue, newValue);
}

public void OnClientInterpQueried(QueryCookie cookie, int client, ConVarQueryResult result, const char[] cvarName, const char[] cvarValue, any data)
{
  if (!IsValidClient(client, false)) return;
  if (result != ConVarQuery_Okay)
  {
    DebugLog("Falló la consulta de cvar del cliente: cliente=%d cvar=%s resultado=%d", client, cvarName, view_as<int>(result));
    return;
  }
  switch (data)
  {
    case 1: strcopy(g_sClientInterp[client], sizeof(g_sClientInterp[]), cvarValue);
    case 2: strcopy(g_sClientInterpRatio[client], sizeof(g_sClientInterpRatio[]), cvarValue);
    case 3: strcopy(g_sClientUpdaterate[client], sizeof(g_sClientUpdaterate[]), cvarValue);
    case 4: strcopy(g_sClientSmooth[client], sizeof(g_sClientSmooth[]), cvarValue);
  }
  if (!g_bClientInterpSaved[client]
      && !StrEqual(g_sClientInterp[client], "unknown")
      && !StrEqual(g_sClientInterpRatio[client], "unknown")
      && !StrEqual(g_sClientUpdaterate[client], "unknown")
      && !StrEqual(g_sClientSmooth[client], "unknown"))
  {
    g_bClientInterpSaved[client] = true;
    DebugLog("Instantánea de cvars del cliente: cliente=%d cl_interp=%s cl_interp_ratio=%s cl_updaterate=%s cl_smooth=%s", client, g_sClientInterp[client], g_sClientInterpRatio[client], g_sClientUpdaterate[client], g_sClientSmooth[client]);
    if (g_cvHostInterpAuto.BoolValue)
      ApplyHostInterp(client);
  }
}

public void OnPluginEnd()
{
  DebugLog("Descargando el plugin.");
  for (int i = 1; i <= MaxClients; i++) {
    if (IsValidClient(i, false) && g_bClientDancing[i]) {
      StopEmote(i, "fin del plugin");
    }
  }
}

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
  RegPluginLibrary("fnemotes");
  CreateNative("fnemotes_IsClientEmoting", Native_IsClientEmoting);
  return APLRes_Success;
}

int Native_IsClientEmoting(Handle plugin, int numParams)
{
  return g_bClientDancing[GetNativeCell(1)];
}

public void OnMapStart()
{
  char mapName[PLATFORM_MAX_PATH]; GetCurrentMap(mapName, sizeof(mapName));
  DebugLog("Mapa iniciado: %s", mapName);
  AddFileToDownloadsTable("models/player/dancing/dancing_models.mdl");
  AddFileToDownloadsTable("models/player/dancing/dancing_models.vvd");
  AddFileToDownloadsTable("models/player/dancing/dancing_models.dx90.vtx");

  g_bPsychicSoundAvailable = FileExists("sound/dancing/psy_gangnam_style.mp3", true);
  if (g_bPsychicSoundAvailable)
    AddFileToDownloadsTable("sound/dancing/psy_gangnam_style.mp3");
  else
    DebugLog("Falta psy_gangnam_style.mp3; el baile Gangnam se reproducirá sin sonido.");

  // no tocar esto
  Extras_OnMapStart();
  PrecacheModel("models/player/dancing/dancing_models.mdl", true);

  if (g_bPsychicSoundAvailable)
    PrecacheSound("dancing/psy_gangnam_style.mp3");

  char soundFile[PLATFORM_MAX_PATH];
  char soundRel[PLATFORM_MAX_PATH];
  for (int i = 0; i < sizeof(g_sExpDances); i++)
  {
    if (g_sExpDances[i][2][0] == '\0' || StrEqual(g_sExpDances[i][2], "Psychic")) continue;
    FormatEx(soundFile, sizeof(soundFile), "sound/kodua/fortnite_emotes/%s.mp3", g_sExpDances[i][2]);
    if (FileExists(soundFile, true))
    {
      AddFileToDownloadsTable(soundFile);
      FormatEx(soundRel, sizeof(soundRel), "kodua/fortnite_emotes/%s.mp3", g_sExpDances[i][2]);
      PrecacheSound(soundRel);
    }
  }
}


public void OnMapEnd()
{
  char mapName[PLATFORM_MAX_PATH];
  GetCurrentMap(mapName, sizeof(mapName));
  for (int client = 1; client <= MaxClients; client++)
  {
    if (g_bClientDancing[client]) StopEmote(client, "fin del mapa");
  }
  DebugLog("Mapa terminado: %s", mapName);
}

public void OnClientPutInServer(int client)
{
  if (IsValidClient(client, false))
  {	
    ClearClientCameraTracking(client);
    ResetCam(client);
    TerminateEmote(client);
    g_bDanceViewmodelHidden[client] = false; g_iDanceSavedDrawViewmodel[client] = 0;
    g_fLastWeaponDropRetry[client] = 0.0;

    if (CooldownTimers[client] != null)
    {
      KillTimer(CooldownTimers[client]);
      CooldownTimers[client] = null;
    }
    RequestFrame(FrameApplyBotDance, GetClientUserId(client));
  }
}

public void FrameApplyBotDance(any userid)
{
  if (!g_cvBotsDance.BoolValue) return;
  int client = GetClientOfUserId(userid);
  if (client > 0 && IsValidClient(client, false) && IsFakeClient(client) && GetClientTeam(client) == 2 && IsPlayerAlive(client))
    StartBotDance(client);
}

public void OnClientDisconnect(int client)
{
  TerminateEmote(client);
  if (IsClientInGame(client))
  {
    ResetCam(client);

    if (CooldownTimers[client] != null)
    {
      KillTimer(CooldownTimers[client]);
      CooldownTimers[client] = null;
      g_bEmoteCooldown[client] = false;
    }
  }
  ClearClientCameraTracking(client);
  g_bHooked[client] = false;
}

void Event_PlayerDeath(Event event, const char[] name, bool dontBroadcast) 
{
  int client = GetClientOfUserId(event.GetInt("userid"));
  
  if (IsValidClient(client, false))
  {
    ResetCam(client);
    StopEmote(client, "muerte del jugador");
  }
}

void Event_StopEmote(Event event, const char[] name, bool dontBroadcast)
{
  int client = GetClientOfUserId(event.GetInt("userid"));
  if (client > 0 && client <= MaxClients) StopEmote(client, "jugador incapacitado");
}

void Event_SpecialCaught(Event event, const char[] name, bool dontBroadcast)
{
  int client = GetClientOfUserId(event.GetInt("victim"));
  if (client > 0 && client <= MaxClients) StopEmote(client, "atrapado por infectado especial");
}

void Event_PlayerTeam(Event event, const char[] name, bool dontBroadcast) 
{
  int client = GetClientOfUserId(event.GetInt("userid"));
  StopEmote(client, "cambio de equipo del jugador");
}

void Event_Start(Event event, const char[] name, bool dontBroadcast)
{
  for (int i = 1; i <= MaxClients; i++) {
    if (IsValidClient(i, false) && g_bClientDancing[i]) {
      ResetCam(i);
      StopEmote(i, "inicio de ronda");
      WeaponUnblock(i);
      g_bClientDancing[i] = false;
    }
  }
}

public Action Command_StopDance(int client, int args)
{
  if (client <= 0 || client > MaxClients || !IsClientInGame(client))
  {
    ReplyToCommand(client, "[SM] sm_stopdance solo se puede usar como jugador.");
    return Plugin_Handled;
  }
  if (!g_bClientDancing[client])
  {
    ReplyToCommand(client, "[SM] No estás bailando.");
    return Plugin_Handled;
  }
  StopEmote(client, "comando sm_stopdance");
  ReplyToCommand(client, "[SM] Baile detenido.");
  return Plugin_Handled;
}

public Action Command_Menu(int client, int args)
{
  if (!IsValidClient(client))
    return Plugin_Handled;
  
  Menu_Dance(client);

  return Plugin_Handled;
}

void ResolveEmoteAnimation(const char[] model, const char[] requestedAnim, char[] resolvedAnim, int maxlen)
{
  if (StrEqual(requestedAnim, "Emote_Heal_Self", false))
  {
    if (StrContains(model, "survivor_namvet", false) != -1)
      strcopy(resolvedAnim, maxlen, "Emote_Heal_Self_Bill");
    else if (StrContains(model, "survivor_gambler", false) != -1)
      strcopy(resolvedAnim, maxlen, "Emote_Heal_Self_Nick");
    else if (StrContains(model, "survivor_teenangst", false) != -1)
      strcopy(resolvedAnim, maxlen, "Emote_Heal_Self_Zoey");
    else
      strcopy(resolvedAnim, maxlen, "Emote_Gangnam_Style");
  }
  else
  {
    strcopy(resolvedAnim, maxlen, requestedAnim);
  }
}

Action CreateEmote(int client, const char[] anim1, const char[] anim2, const char[] soundName)
{
  if (!IsValidClient(client, false)) { DebugLog("Emote rechazado: cliente inválido %d", client); return Plugin_Handled; }
  
  if(g_EmoteForward_Pre != null)
  {
    Action res = Plugin_Continue;
    Call_StartForward(g_EmoteForward_Pre);
    Call_PushCell(client);
    Call_Finish(res);

    if (res != Plugin_Continue)
    {
      DebugLog("Emote rechazado para el cliente %d: el pre-forward lo bloqueó (Acción %d)", client, res);
      return Plugin_Handled;
    }
  }
  
  if (!IsPlayerAlive(client) || bIsPlayerIncapped(client))
  {
    DebugLog("Emote rechazado para el cliente %d: el cliente está muerto o incapacitado", client);
    ReplyToCommand(client, "%t", "MUST_BE_ALIVE");
    return Plugin_Handled;
  }

  if (!g_cvNoInterrupt.BoolValue && !(GetEntityFlags(client) & FL_ONGROUND))
  {
    DebugLog("Emote rechazado para el cliente %d: el cliente no está en el suelo y la no interrupción está desactivada", client);
    ReplyToCommand(client, "%t", "STAY_ON_GROUND");
    return Plugin_Handled;
  }
  
  if (CooldownTimers[client])
  {
    DebugLog("Emote rechazado para el cliente %d: enfriamiento activo", client);
    ReplyToCommand(client, "%t", "COOLDOWN_EMOTES");
    return Plugin_Handled;
  }

  if (StrEqual(anim1, ""))
  {
    DebugLog("Emote rechazado para el cliente %d: el nombre de la animación está vacío", client);
    ReplyToCommand(client, "%t", "AMIN_1_INVALID");
    return Plugin_Handled;
  }

  if (g_iEmoteEnt[client])
    StopEmote(client, "reemplazado por otro emote");

  if (GetEntityMoveType(client) == MOVETYPE_NONE)
  {
    DebugLog("Emote rechazado para el cliente %d: el MoveType del jugador es MOVETYPE_NONE", client);
    ReplyToCommand(client, "%t", "CANNOT_USE_NOW");
    return Plugin_Handled;
  }

  char model[PLATFORM_MAX_PATH];
  GetClientModel(client, model, sizeof(model));
  char requestedAnim[64];
  char resolvedAnim[64];
  strcopy(requestedAnim, sizeof(requestedAnim), anim1);
  ResolveEmoteAnimation(model, requestedAnim, resolvedAnim, sizeof(resolvedAnim));
  DebugLog("Secuencia de emote seleccionada: cliente=%d modelo=%s solicitada=%s elegida=%s", client, model, requestedAnim, resolvedAnim);

  int EmoteEnt = CreateEntityByName("prop_dynamic");
  if (IsValidEntity(EmoteEnt))
  {
    LogHudState(client, "antes");
    WeaponBlock(client);
    float vec[3], ang[3];
    GetClientAbsOrigin(client, vec); GetClientAbsAngles(client, ang);
    ang[0] = 0.0;
    ang[2] = 0.0;
    DispatchKeyValue(EmoteEnt, "model", "models/player/dancing/dancing_models.mdl");
    DispatchKeyValue(EmoteEnt, "solid", "0");
    DispatchKeyValue(EmoteEnt, "rendermode", g_cvSkeletonRenderMode.IntValue == 0 ? "10" : "1");
    DispatchSpawn(EmoteEnt); ActivateEntity(EmoteEnt); TeleportEntity(EmoteEnt, vec, ang, NULL_VECTOR);
    if (g_cvNetPropsEveryTick.BoolValue)
    {
      if (HasEntProp(EmoteEnt, Prop_Send, "m_bSimulatedEveryTick"))
        SetEntProp(EmoteEnt, Prop_Send, "m_bSimulatedEveryTick", 1);
      if (HasEntProp(EmoteEnt, Prop_Send, "m_bAnimatedEveryTick"))
        SetEntProp(EmoteEnt, Prop_Send, "m_bAnimatedEveryTick", 1);
    }
    SetEntityRenderColor(EmoteEnt, 255, 255, 255, g_cvDebugSkeleton.BoolValue ? 255 : 0);
    if (g_cvDebugSkeleton.BoolValue) SetEntityRenderMode(EmoteEnt, RENDER_NORMAL);
    g_iEmoteEnt[client] = EntIndexToEntRef(EmoteEnt);

    // Método de seguimiento (sm_emotes_move_method):
    //  0/1 = esqueleto sin padre, movido por OnGameFrame (solo origen + yaw).
    //  2   = esqueleto enlazado al jugador: el cliente lo coloca desde el jugador
    //        predicho cada frame (sin retraso de posición); OnGameFrame cancela el pitch
    //        que hereda del padre, con estrategias de inclinación seleccionables (sm_emotes_tilt_fix).
    g_bSkeletonParented[client] = false;
    g_iInterpBumps[client] = 0;
    g_iSnapCalls[client] = 0;
    g_iIntermediateEnt[client] = INVALID_ENT_REFERENCE;
    g_iClientAttachmentIndex[client] = -1;
    int resolvedTiltFix = ResolveTiltFix(g_cvTiltFix.IntValue);
    g_iClientTiltFix[client] = resolvedTiltFix;
    char configuredAttachment[64];
    g_cvParentAttachment.GetString(configuredAttachment, sizeof(configuredAttachment));
    g_bClientInterpSaved[client] = false;
    strcopy(g_sClientInterp[client], sizeof(g_sClientInterp[]), "unknown");
    strcopy(g_sClientInterpRatio[client], sizeof(g_sClientInterpRatio[]), "unknown");
    strcopy(g_sClientUpdaterate[client], sizeof(g_sClientUpdaterate[]), "unknown");
    strcopy(g_sClientSmooth[client], sizeof(g_sClientSmooth[]), "unknown");
    QueryClientConVar(client, "cl_interp", OnClientInterpQueried, 1);
    QueryClientConVar(client, "cl_interp_ratio", OnClientInterpQueried, 2);
    QueryClientConVar(client, "cl_updaterate", OnClientInterpQueried, 3);
    QueryClientConVar(client, "cl_smooth", OnClientInterpQueried, 4);
    int requestedMethod = g_cvMoveMethod.IntValue;
    if (requestedMethod == 2)
    {
      int appliedFix = resolvedTiltFix;
      float zero[3] = {0.0, 0.0, 0.0};
      if (appliedFix == 3)
      {
        // Candidato 3: info_target intermedio enlazado al jugador; el esqueleto
        // es hijo del intermedio, que lleva la rotación de compensación.
        int inter = CreateEntityByName("info_target");
        if (IsValidEntity(inter))
        {
          DispatchSpawn(inter); ActivateEntity(inter);
          TeleportEntity(inter, vec, ang, NULL_VECTOR);
          SetVariantString("!activator"); AcceptEntityInput(inter, "SetParent", client);
          TeleportEntity(inter, zero, zero, NULL_VECTOR);
          g_iIntermediateEnt[client] = EntIndexToEntRef(inter);
          SetVariantString("!activator"); AcceptEntityInput(EmoteEnt, "SetParent", inter);
          TeleportEntity(EmoteEnt, zero, zero, NULL_VECTOR);
          g_bSkeletonParented[client] = true;
        }
        else
        {
          DebugLog("Falló la creación del padre intermedio: cliente=%d; se usa el padre directo del jugador con tilt_fix 1", client);
          g_iClientTiltFix[client] = 1;
          appliedFix = 1;
        }
      }
      if (!g_bSkeletonParented[client])
      {
        SetVariantString("!activator");
        AcceptEntityInput(EmoteEnt, "SetParent", client);
        TeleportEntity(EmoteEnt, zero, zero, NULL_VECTOR);
        g_bSkeletonParented[client] = true;
        if (appliedFix == 2)
        {
          // Candidato 2: enlazar a un attachment del modelo del jugador en lugar de la raíz.
          SetVariantString(configuredAttachment);
          AcceptEntityInput(EmoteEnt, "SetParentAttachment", client);
          g_iClientAttachmentIndex[client] = GetParentAttachmentIndex(EmoteEnt);
        }
      }
      if (appliedFix == 5 && g_cvMaxViewPitch.FloatValue > 0.0) ApplyPitchClamp(client);
      DebugLog("Estrategia de seguimiento aplicada: cliente=%d move_method=%d tilt_fix_solicitado=%d tilt_fix_aplicado=%d tilt_axis=%d pitch_scale=%.2f parent_attachment=%s indice_attachment=%d intermedio=%d", client, requestedMethod, g_cvTiltFix.IntValue, appliedFix, g_cvTiltAxis.IntValue, g_cvPitchCompScale.FloatValue, configuredAttachment, g_iClientAttachmentIndex[client], g_iIntermediateEnt[client]);
    }

    char cloneClass[32];
    strcopy(cloneClass, sizeof(cloneClass), g_cvCloneMode.IntValue == 1 ? "prop_dynamic_ornament" : "prop_dynamic_override");
    int clone = CreateEntityByName(cloneClass);
    if (IsValidEntity(clone))
    {
      DispatchKeyValue(clone, "model", model); DispatchKeyValue(clone, "solid", "0");
      DispatchSpawn(clone); ActivateEntity(clone); TeleportEntity(clone, vec, ang, NULL_VECTOR);
      SetEntProp(clone, Prop_Send, "m_nSkin", GetEntProp(client, Prop_Send, "m_nSkin"));
      if (g_cvCloneMode.IntValue == 1)
      {
        SetVariantString("!activator");
        AcceptEntityInput(clone, "SetAttached", EmoteEnt);
      }
      else
      {
        SetEntProp(clone, Prop_Send, "m_fEffects", EF_BONEMERGE | EF_NOSHADOW | EF_NORECEIVESHADOW | EF_PARENT_ANIMATES);
        SetVariantString("!activator"); AcceptEntityInput(clone, "SetParent", EmoteEnt);
      }
      g_iEmoteClone[client] = EntIndexToEntRef(clone);
      g_bCloneInvalidLogged[client] = false;
    }
    else DebugLog("Falló la creación de la entidad: %s para el cliente %d", cloneClass, client);
    DebugLog("Baile iniciado: cliente=%d follow_mode=%d move_method=%d tilt_fix_solicitado=%d tilt_fix_resuelto=%d tilt_axis=%d pitch_scale=%.2f parent_attachment=%s clone_mode=%d skeleton_render_mode=%d debug_skeleton=%d modelo=%s skeleton_ent=%d clone_ent=%d", client, g_cvFollowMode.IntValue, requestedMethod, g_cvTiltFix.IntValue, g_iClientTiltFix[client], g_cvTiltAxis.IntValue, g_cvPitchCompScale.FloatValue, configuredAttachment, g_cvCloneMode.IntValue, g_cvSkeletonRenderMode.IntValue, g_cvDebugSkeleton.BoolValue, model, EmoteEnt, IsValidEntity(clone) ? clone : -1);
    DebugLog("Netprops del esqueleto: cliente=%d m_ubInterpolationFrame=%d m_bSimulatedEveryTick=%d m_bAnimatedEveryTick=%d m_iParentAttachment=%d",
      client,
      HasEntProp(EmoteEnt, Prop_Send, "m_ubInterpolationFrame") ? 1 : 0,
      HasEntProp(EmoteEnt, Prop_Send, "m_bSimulatedEveryTick") ? 1 : 0,
      HasEntProp(EmoteEnt, Prop_Send, "m_bAnimatedEveryTick") ? 1 : 0,
      GetParentAttachmentIndex(EmoteEnt));
    GetEntityRenderColor(client, g_iSavedRenderColor[client][0], g_iSavedRenderColor[client][1], g_iSavedRenderColor[client][2], g_iSavedRenderColor[client][3]);
    g_iSavedRenderMode[client] = GetEntityRenderMode(client);
    SetEntityRenderMode(client, RENDER_TRANSCOLOR); SetEntityRenderColor(client, 255, 255, 255, 0);
    // El jugador real oculto no debe proyectar sombra (un segundo cuerpo "fantasma" en el suelo),
    // y la linterna debe permanecer apagada por defecto al iniciar o cambiar de baile.
    g_iSavedPlayerEffects[client] = GetEntProp(client, Prop_Send, "m_fEffects") & ~EF_DIMLIGHT;
    SetEntProp(client, Prop_Send, "m_fEffects", g_iSavedPlayerEffects[client] | EF_NOSHADOW);

    if (g_cvEmotesSounds.BoolValue && !StrEqual(soundName, ""))
    {
      char soundFile[PLATFORM_MAX_PATH];
      if (StrEqual(soundName, "Psychic"))
      {
        strcopy(soundFile, sizeof(soundFile), "sound/dancing/psy_gangnam_style.mp3");
        if (g_bPsychicSoundAvailable)
        {
          strcopy(g_sEmoteSound[client], PLATFORM_MAX_PATH, "dancing/psy_gangnam_style.mp3");
          PrecacheSound(g_sEmoteSound[client]);
          EmitSoundToAll(g_sEmoteSound[client], client, SNDCHAN_AUTO, SNDLEVEL_RAIDSIREN);
        }
        else g_sEmoteSound[client] = "";
      }
      else
      {
        FormatEx(soundFile, sizeof(soundFile), "sound/kodua/fortnite_emotes/%s.mp3", soundName);
        if (FileExists(soundFile, true))
        {
          FormatEx(g_sEmoteSound[client], PLATFORM_MAX_PATH, "kodua/fortnite_emotes/%s.mp3", soundName);
          PrecacheSound(g_sEmoteSound[client]);
          EmitSoundToAll(g_sEmoteSound[client], client, SNDCHAN_AUTO, SNDLEVEL_RAIDSIREN);
        }
        else g_sEmoteSound[client] = "";
      }
    }
    else g_sEmoteSound[client] = "";
    if (StrEqual(anim2, "none", false))
    {
      strcopy(g_sEmoteAnimation[client], sizeof(g_sEmoteAnimation[]), resolvedAnim);
      g_bEmoteHasIntro[client] = false;
      SetVariantString(resolvedAnim); AcceptEntityInput(EmoteEnt, "SetDefaultAnimation");
    }
    else
    {
      strcopy(g_sEmoteAnimation[client], sizeof(g_sEmoteAnimation[]), anim2);
      g_bEmoteHasIntro[client] = true;
      SetVariantString(anim2); AcceptEntityInput(EmoteEnt, "SetDefaultAnimation");
    }
    HookSingleEntityOutput(EmoteEnt, "OnAnimationDone", EndAnimation, false);
    SetVariantString(resolvedAnim); AcceptEntityInput(EmoteEnt, "SetAnimation"); SetCam(client);
    SetEntPropFloat(EmoteEnt, Prop_Send, "m_flPlaybackRate", GetClientDanceSpeed(client));
    g_bClientDancing[client] = true;
    LogHudState(client, "durante-inicio");
    if (g_cvCooldown.FloatValue > 0.0) CooldownTimers[client] = CreateTimer(g_cvCooldown.FloatValue, ResetCooldown, client);
    if (g_EmoteForward != null) { Call_StartForward(g_EmoteForward); Call_PushCell(client); Call_Finish(); }
  }
  else DebugLog("Falló la creación de la entidad: prop_dynamic para el cliente %d", client);

  return Plugin_Handled;
}

public Action OnPlayerRunCmd(int client, int &iButtons, int &iImpulse, float fVelocity[3], float fAngles[3], int &iWeapon)
{
  if (client <= 0 || client > MaxClients || !g_bClientDancing[client]) return Plugin_Continue;
  bool changed = false;
  if (!IsFakeClient(client) && Extras_RunCmd(client, iButtons)) changed = true;
  if (iImpulse == 100)
  {
    iImpulse = 0;
    changed = true;
  }
  if (IsFakeClient(client) && g_cvBotsDance.BoolValue)
  {
    int oldButtons = iButtons;
    iButtons &= ~(IN_ATTACK | IN_ATTACK2 | IN_RELOAD | IN_JUMP | IN_DUCK | IN_USE);
    return (iButtons != oldButtons || changed) ? Plugin_Changed : Plugin_Continue;
  }
  if (!g_cvNoInterrupt.BoolValue && (iButtons & IN_JUMP)) StopEmote(client, "salto");
  else if (iButtons & IN_DUCK) StopEmote(client, "agacharse");
  else if (iButtons & IN_ATTACK) StopEmote(client, "ataque");
  else if (iButtons & IN_ATTACK2) StopEmote(client, "ataque secundario");
  else if (!g_cvNoInterrupt.BoolValue && (iButtons & IN_USE)) StopEmote(client, "usar");
  else if (iButtons & IN_RELOAD) StopEmote(client, "recargar");
  return changed ? Plugin_Changed : Plugin_Continue;
}

public void OnGameFrame()
{
  if (g_cvFollowMode == null) return;
  for (int client = 1; client <= MaxClients; client++)
  {
    if (!g_bClientDancing[client] || !IsClientInGame(client)) continue;
    Extras_Think(client);
    int playerFx = GetEntProp(client, Prop_Send, "m_fEffects");
    if (playerFx & EF_DIMLIGHT)
      SetEntProp(client, Prop_Send, "m_fEffects", playerFx & ~EF_DIMLIGHT);
    int ent = EntRefToEntIndex(g_iEmoteEnt[client]);
    if (ent == INVALID_ENT_REFERENCE || !IsValidEntity(ent)) { DebugLog("El esqueleto dejó de ser válido mientras bailaba: cliente=%d entref=%d", client, g_iEmoteEnt[client]); StopEmote(client, "la entidad del esqueleto dejó de ser válida"); continue; }
    int clone = EntRefToEntIndex(g_iEmoteClone[client]);
    bool cloneValid = clone != INVALID_ENT_REFERENCE && IsValidEntity(clone);
    if (!cloneValid && !g_bCloneInvalidLogged[client])
    {
      DebugLog("El clon dejó de ser válido mientras bailaba: cliente=%d entref=%d", client, g_iEmoteClone[client]);
      g_bCloneInvalidLogged[client] = true;
    }
    float pos[3], ang[3], viewAng[3], velocity[3], targetPos[3];
    GetClientAbsOrigin(client, pos);
    GetClientAbsAngles(client, ang);
    GetClientEyeAngles(client, viewAng);
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
    targetPos[0] = pos[0]; targetPos[1] = pos[1]; targetPos[2] = pos[2];
    float compLead = 0.0;
    float compOffset[3];
    compOffset[0] = 0.0; compOffset[1] = 0.0; compOffset[2] = 0.0;
    if (g_cvVelocityComp.BoolValue && g_cvVelocityCompTime.FloatValue > 0.0)
    {
      // El jugador local es predicho por el cliente mientras que el prop del esqueleto es una
      // entidad remota interpolada por cl_interp. Extrapolar el esqueleto según la
      // velocidad del jugador por el retraso de interpolación mantiene el clon visible
      // alineado con el jugador predicho sin cambiar los FPS ni cl_interp.
      compLead = g_cvVelocityCompTime.FloatValue;
      compOffset[0] = velocity[0] * compLead;
      compOffset[1] = velocity[1] * compLead;
      compOffset[2] = velocity[2] * compLead;
      float shiftLen = SquareRoot(compOffset[0] * compOffset[0] + compOffset[1] * compOffset[1] + compOffset[2] * compOffset[2]);
      if (shiftLen > 48.0)
      {
        float scale = 48.0 / shiftLen;
        compOffset[0] *= scale; compOffset[1] *= scale; compOffset[2] *= scale;
      }
      targetPos[0] += compOffset[0]; targetPos[1] += compOffset[1]; targetPos[2] += compOffset[2];
    }
    ang[0] = 0.0;
    ang[2] = 0.0;
    int followMethod = g_bSkeletonParented[client] ? 2 : g_cvMoveMethod.IntValue;
    float compAng[3];
    compAng[0] = 0.0; compAng[1] = 0.0; compAng[2] = 0.0;
    float zeroPos[3] = {0.0, 0.0, 0.0};
    int activeTiltFix = ResolveActiveTiltFix(client);
    if (followMethod == 2)
    {
      // El cliente coloca un esqueleto enlazado desde el jugador predicho cada
      // frame, así que no hay retraso de posición. Se cancela el pitch que hereda del padre.
      ComputeCompAngles(viewAng, compAng);
      if (activeTiltFix == 3)
      {
        int inter = EntRefToEntIndex(g_iIntermediateEnt[client]);
        if (inter == INVALID_ENT_REFERENCE || !IsValidEntity(inter))
        {
          DebugLog("El padre intermedio dejó de ser válido mientras bailaba: cliente=%d entref=%d", client, g_iIntermediateEnt[client]);
          StopEmote(client, "el padre intermedio dejó de ser válido");
          continue;
        }
        // Candidato 3: el intermedio ajustado (snap) lleva la rotación de compensación;
        // el esqueleto mantiene los ángulos locales en cero.
        TeleportEntity(inter, zeroPos, compAng, NULL_VECTOR);
        g_iSnapCalls[client]++;
        g_iSnapCallsLast[client]++;
      }
      else if (activeTiltFix == 0)
      {
        // Candidato 0: comportamiento antiguo, solo asigna los ángulos locales por red.
        SetEntPropVector(ent, Prop_Send, "m_angRotation", compAng);
      }
      else
      {
        // Candidatos 1, 2, 5: asignan los ángulos locales de compensación y avanzan el
        // frame de interpolación mediante TeleportEntity con un origen local no nulo
        // (cero, para que el esqueleto enlazado permanezca en el origen/attachment del padre).
        TeleportEntity(ent, zeroPos, compAng, NULL_VECTOR);
        g_iSnapCalls[client]++;
        g_iSnapCallsLast[client]++;
      }
    }
    else if (followMethod == 3)
    {
      // Candidato: mover por velocidad del motor en lugar de llamar a TeleportEntity cada tick.
      // Se instrumenta y compara; no asume que este tipo de entidad pueda moverse así.
      if (HasEntProp(ent, Prop_Data, "m_vecVelocity"))
        SetEntPropVector(ent, Prop_Data, "m_vecVelocity", velocity);
      else if (HasEntProp(ent, Prop_Send, "m_vecVelocity"))
        SetEntPropVector(ent, Prop_Send, "m_vecVelocity", velocity);
    }
    else if (HasEntProp(ent, Prop_Send, "m_ubInterpolationFrame"))
    {
      int frameBefore = GetEntProp(ent, Prop_Send, "m_ubInterpolationFrame");
      TeleportEntity(ent, targetPos, ang, NULL_VECTOR);
      int frameAfter = GetEntProp(ent, Prop_Send, "m_ubInterpolationFrame");
      if (frameAfter != frameBefore)
      {
        g_iInterpBumps[client]++;
        // Método 1: deshacer la marca de "teletransportado" para que el cliente siga interpolando.
        if (followMethod == 1) SetEntProp(ent, Prop_Send, "m_ubInterpolationFrame", frameBefore);
      }
    }
    else TeleportEntity(ent, targetPos, ang, NULL_VECTOR);
    if (!g_bEmoteHasIntro[client] && g_sEmoteAnimation[client][0] != '\0')
    {
      float cycle = HasEntProp(ent, Prop_Send, "m_flCycle") ? GetEntPropFloat(ent, Prop_Send, "m_flCycle") : 0.0;
      float targetSpeed = GetClientDanceSpeed(client);
      if (cycle >= 0.998)
      {
        SetVariantString(g_sEmoteAnimation[client]);
        AcceptEntityInput(ent, "SetAnimation");
        if (HasEntProp(ent, Prop_Send, "m_flCycle")) SetEntPropFloat(ent, Prop_Send, "m_flCycle", 0.0);
        if (HasEntProp(ent, Prop_Data, "m_bSequenceFinished")) SetEntProp(ent, Prop_Data, "m_bSequenceFinished", 0);
        SetEntPropFloat(ent, Prop_Send, "m_flPlaybackRate", targetSpeed);
        DebugLog("Bucle de animación reiniciado (tick): cliente=%d skeleton_ent=%d velocidad=%.2f ciclo=%.4f secuencia=%s", client, ent, targetSpeed, cycle, g_sEmoteAnimation[client]);
      }
      else if (HasEntProp(ent, Prop_Send, "m_flPlaybackRate") && FloatAbs(GetEntPropFloat(ent, Prop_Send, "m_flPlaybackRate") - targetSpeed) > 0.001)
      {
        SetEntPropFloat(ent, Prop_Send, "m_flPlaybackRate", targetSpeed);
      }
    }
    float skeletonPos[3], skeletonLocal[3], skeletonAbs[3], delta[3], playerDelta[3];
    GetEntPropVector(ent, Prop_Data, "m_vecAbsOrigin", skeletonPos);
    GetEntPropVector(ent, Prop_Send, "m_angRotation", skeletonLocal);
    GetEntPropVector(ent, Prop_Data, "m_angAbsRotation", skeletonAbs);
    MakeVectorFromPoints(targetPos, skeletonPos, delta); float targetError = GetVectorLength(delta);
    MakeVectorFromPoints(pos, skeletonPos, playerDelta); float playerDeltaLen = GetVectorLength(playerDelta);
    float now = GetEngineTime();
    if (now - g_fLastDebugTime[client] >= 1.0)
    {
      g_fLastDebugTime[client] = now;
      int interNow = EntRefToEntIndex(g_iIntermediateEnt[client]);
      float interLocal[3] = {0.0, 0.0, 0.0};
      bool interValid = interNow != INVALID_ENT_REFERENCE && IsValidEntity(interNow);
      if (interValid) GetEntPropVector(interNow, Prop_Send, "m_angRotation", interLocal);
      int attachProp = GetParentAttachmentIndex(ent);
      DebugLog("Muestra del baile: cliente=%d follow_mode=%d pos_jugador=(%.1f %.1f %.1f) abs_jugador=(%.2f %.2f %.2f) vista_jugador=(%.2f %.2f %.2f) pos_esqueleto=(%.1f %.1f %.1f) local_esqueleto=(%.2f %.2f %.2f) abs_esqueleto=(%.2f %.2f %.2f) error_objetivo=%.2f delta_jugador=%.2f movetype=%d clon_valido=%d", client, g_cvFollowMode.IntValue, pos[0], pos[1], pos[2], ang[0], ang[1], ang[2], viewAng[0], viewAng[1], viewAng[2], skeletonPos[0], skeletonPos[1], skeletonPos[2], skeletonLocal[0], skeletonLocal[1], skeletonLocal[2], skeletonAbs[0], skeletonAbs[1], skeletonAbs[2], targetError, playerDeltaLen, GetEntityMoveType(client), cloneValid);
      DebugLog("Muestra de velocidad del baile: cliente=%d velocidad=(%.1f %.1f %.1f) rapidez=%.1f comp_activada=%d comp_adelanto=%.3f comp_desfase=(%.2f %.2f %.2f) delta_jugador=%.2f", client, velocity[0], velocity[1], velocity[2], GetVectorLength(velocity), g_cvVelocityComp.BoolValue ? 1 : 0, compLead, compOffset[0], compOffset[1], compOffset[2], playerDeltaLen);
      DebugLog("Muestra de movimiento del baile: cliente=%d metodo=%d interp_bumps_ultimo_segundo=%d llamadas_snap_ultimo_segundo=%d llamadas_snap_total=%d tilt_fix=%d tilt_axis=%d pitch_scale=%.2f indice_attachment_padre=%d pitch_clamp=%d", client, followMethod, g_iInterpBumps[client], g_iSnapCallsLast[client], g_iSnapCalls[client], activeTiltFix, g_cvTiltAxis.IntValue, g_cvPitchCompScale.FloatValue, attachProp, g_bPitchClampApplied[client] ? 1 : 0);
      DebugLog("Netprops del baile: cliente=%d m_ubInterpolationFrame=%d m_bSimulatedEveryTick=%d m_bAnimatedEveryTick=%d m_iParentAttachment=%d",
        client,
        HasEntProp(ent, Prop_Send, "m_ubInterpolationFrame") ? GetEntProp(ent, Prop_Send, "m_ubInterpolationFrame") : -1,
        HasEntProp(ent, Prop_Send, "m_bSimulatedEveryTick") ? GetEntProp(ent, Prop_Send, "m_bSimulatedEveryTick") : -1,
        HasEntProp(ent, Prop_Send, "m_bAnimatedEveryTick") ? GetEntProp(ent, Prop_Send, "m_bAnimatedEveryTick") : -1,
        attachProp);
      DebugLog("Cvars del cliente durante el baile: cliente=%d cl_interp=%s cl_interp_ratio=%s cl_updaterate=%s cl_smooth=%s host_auto=%d host_aplicado=%d",
        client, g_sClientInterp[client], g_sClientInterpRatio[client], g_sClientUpdaterate[client], g_sClientSmooth[client],
        g_cvHostInterpAuto.BoolValue ? 1 : 0, g_bHostInterpApplied[client] ? 1 : 0);
      if (g_cvDebug.BoolValue || g_cvDebugSkeleton.BoolValue)
      {
        DebugLog("Muestra de inclinación: cliente=%d metodo=%d tilt_fix=%d eje=%d escala=%.2f pitch_vista=%.2f yaw_vista=%.2f roll_vista=%.2f abs_jugador=(%.2f %.2f %.2f) local_esqueleto=(%.2f %.2f %.2f) abs_esqueleto=(%.2f %.2f %.2f) angulos_comp=(%.2f %.2f %.2f) prop_attachment_padre=%d intermedio_valido=%d local_inter=(%.2f %.2f %.2f) llamadas_snap_ultimo_segundo=%d llamadas_snap_total=%d pitch_clamp=%d max_view_pitch=%.1f",
          client, followMethod, activeTiltFix, g_cvTiltAxis.IntValue, g_cvPitchCompScale.FloatValue, viewAng[0], viewAng[1], viewAng[2], ang[0], ang[1], ang[2],
          skeletonLocal[0], skeletonLocal[1], skeletonLocal[2], skeletonAbs[0], skeletonAbs[1], skeletonAbs[2],
          compAng[0], compAng[1], compAng[2], attachProp, interValid ? 1 : 0, interLocal[0], interLocal[1], interLocal[2],
          g_iSnapCallsLast[client], g_iSnapCalls[client], g_bPitchClampApplied[client] ? 1 : 0, g_cvMaxViewPitch.FloatValue);
      }
      g_iInterpBumps[client] = 0;
      g_iSnapCallsLast[client] = 0;
      LogHudState(client, "durante");
    }
  }
}

void EndAnimation(const char[] output, int caller, int activator, float delay) 
{
  if (caller > 0)
  {
    activator = GetEmoteActivator(EntIndexToEntRef(caller));
    if (activator > 0 && g_bClientDancing[activator] && IsValidEntity(caller))
    {
      g_bEmoteHasIntro[activator] = false;
      float cycle = HasEntProp(caller, Prop_Send, "m_flCycle") ? GetEntPropFloat(caller, Prop_Send, "m_flCycle") : 1.0;
      if (cycle >= 0.95)
      {
        SetVariantString(g_sEmoteAnimation[activator]);
        AcceptEntityInput(caller, "SetAnimation");
        if (HasEntProp(caller, Prop_Send, "m_flCycle")) SetEntPropFloat(caller, Prop_Send, "m_flCycle", 0.0);
        if (HasEntProp(caller, Prop_Data, "m_bSequenceFinished")) SetEntProp(caller, Prop_Data, "m_bSequenceFinished", 0);
      }
      SetEntPropFloat(caller, Prop_Send, "m_flPlaybackRate", GetClientDanceSpeed(activator));
      DebugLog("Bucle de animación reiniciado: cliente=%d skeleton_ent=%d velocidad=%.2f ciclo=%.4f secuencia=%s", activator, caller, GetClientDanceSpeed(activator), cycle, g_sEmoteAnimation[activator]);
    }
  }
}

int GetEmoteActivator(int iEntRefDancer)
{
  if (iEntRefDancer == INVALID_ENT_REFERENCE)
    return 0;
  
  for (int i = 1; i <= MaxClients; i++) 
  {
    if (g_iEmoteEnt[i] == iEntRefDancer) 
    {
      return i;
    }
  }
  return 0;
}

float GetClientDanceSpeed(int client)
{
  return g_bClientSlow[client] ? 0.5 : g_cvGangnamRate.FloatValue;
}

void ApplyClientDanceSpeed(int client)
{
  if (!g_bClientDancing[client]) return;
  int ent = EntRefToEntIndex(g_iEmoteEnt[client]);
  if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent))
    SetEntPropFloat(ent, Prop_Send, "m_flPlaybackRate", GetClientDanceSpeed(client));
}

int GetParentAttachmentIndex(int ent)
{
  if (HasEntProp(ent, Prop_Send, "m_iParentAttachment")) return GetEntProp(ent, Prop_Send, "m_iParentAttachment");
  if (HasEntProp(ent, Prop_Data, "m_iParentAttachment")) return GetEntProp(ent, Prop_Data, "m_iParentAttachment");
  return -2;
}

int ResolveTiltFix(int requested)
{
  if (requested == 4 || requested < 0 || requested > 5)
  {
    DebugLog("El tilt fix %d no se puede controlar desde SourceMod; se usa 1 (compensación + snap)", requested);
    return 1;
  }
  return requested;
}

int ResolveActiveTiltFix(int client)
{
  int fix = g_iClientTiltFix[client];
  if (fix < 0 || fix > 5) return 1;
  return fix;
}

void ComputeCompAngles(const float viewAng[3], float compAng[3])
{
  compAng[0] = 0.0; compAng[1] = 0.0; compAng[2] = 0.0;
  float value = viewAng[0] * g_cvPitchCompScale.FloatValue;
  int axis = g_cvTiltAxis.IntValue;
  if (axis == 1) compAng[2] = value;
  else if (axis == 2) { compAng[0] = value; compAng[2] = value; }
  else compAng[0] = value;
}

public void OnClientPitchConVarQueried(QueryCookie cookie, int client, ConVarQueryResult result, const char[] cvarName, const char[] cvarValue, any data)
{
  if (client <= 0 || client > MaxClients) return;
  int packed = view_as<int>(data);
  int kind = packed & 0xF;
  int gen = (packed >> 4) & 0xFFFFFF;
  if (gen != g_iPitchQueryGen[client]) return;
  if (kind == 1)
  {
    if (result == ConVarQuery_Okay) { g_bPitchUpKnown[client] = true; strcopy(g_sPitchUpOrig[client], sizeof(g_sPitchUpOrig[]), cvarValue); }
    else g_bPitchUpKnown[client] = false;
    DebugLog("Cvar original del límite de pitch: cliente=%d cvar=%s resultado=%d valor=%s", client, cvarName, view_as<int>(result), cvarValue);
  }
  else if (kind == 2)
  {
    if (result == ConVarQuery_Okay) { g_bPitchDownKnown[client] = true; strcopy(g_sPitchDownOrig[client], sizeof(g_sPitchDownOrig[]), cvarValue); }
    else g_bPitchDownKnown[client] = false;
    DebugLog("Cvar original del límite de pitch: cliente=%d cvar=%s resultado=%d valor=%s", client, cvarName, view_as<int>(result), cvarValue);
  }
  if (g_iPitchQueryPending[client] > 0) g_iPitchQueryPending[client]--;
}

void ApplyPitchClamp(int client)
{
  float maxPitch = g_cvMaxViewPitch.FloatValue;
  if (maxPitch <= 0.0) return;
  if (maxPitch > 89.0) maxPitch = 89.0;
  if (IsFakeClient(client))
  {
    DebugLog("Límite de pitch omitido: el cliente %d es un bot", client);
    return;
  }
  g_iPitchQueryGen[client]++;
  if (g_iPitchQueryGen[client] <= 0 || g_iPitchQueryGen[client] > 0xFFFFFF) g_iPitchQueryGen[client] = 1;
  int gen = g_iPitchQueryGen[client];
  g_iPitchQueryPending[client] = 0;
  g_bPitchUpKnown[client] = false;
  g_bPitchDownKnown[client] = false;
  g_sPitchUpOrig[client][0] = '\0';
  g_sPitchDownOrig[client][0] = '\0';
  QueryCookie upCookie = QueryClientConVar(client, "cl_pitchup", OnClientPitchConVarQueried, (gen << 4) | 1);
  if (upCookie == QUERYCOOKIE_FAILED) DebugLog("Falló la consulta del límite de pitch: cliente=%d cvar=cl_pitchup", client);
  else g_iPitchQueryPending[client]++;
  QueryCookie downCookie = QueryClientConVar(client, "cl_pitchdown", OnClientPitchConVarQueried, (gen << 4) | 2);
  if (downCookie == QUERYCOOKIE_FAILED) DebugLog("Falló la consulta del límite de pitch: cliente=%d cvar=cl_pitchdown", client);
  else g_iPitchQueryPending[client]++;
  g_bPitchClampApplied[client] = true;
  ClientCommand(client, "cl_pitchup %.2f", maxPitch);
  ClientCommand(client, "cl_pitchdown %.2f", maxPitch);
  DebugLog("Límite de pitch aplicado: cliente=%d cl_pitchup=%.2f cl_pitchdown=%.2f consultas_pendientes=%d", client, maxPitch, maxPitch, g_iPitchQueryPending[client]);
}

void RestorePitchClamp(int client)
{
  if (!g_bPitchClampApplied[client]) return;
  bool canSend = IsClientInGame(client) && !IsFakeClient(client);
  char upSrc[32];
  char downSrc[32];
  if (g_bPitchUpKnown[client]) strcopy(upSrc, sizeof(upSrc), g_sPitchUpOrig[client]);
  else strcopy(upSrc, sizeof(upSrc), "89");
  if (g_bPitchDownKnown[client]) strcopy(downSrc, sizeof(downSrc), g_sPitchDownOrig[client]);
  else strcopy(downSrc, sizeof(downSrc), "89");
  bool upFallback = !g_bPitchUpKnown[client];
  bool downFallback = !g_bPitchDownKnown[client];
  if (canSend)
  {
    ClientCommand(client, "cl_pitchup %s", upSrc);
    ClientCommand(client, "cl_pitchdown %s", downSrc);
  }
  DebugLog("Límite de pitch restaurado: cliente=%d enviado=%d cl_pitchup=%s respaldo_up=%d cl_pitchdown=%s respaldo_down=%d", client, canSend ? 1 : 0, upSrc, upFallback ? 1 : 0, downSrc, downFallback ? 1 : 0);
  g_bPitchClampApplied[client] = false;
  g_bPitchUpKnown[client] = false;
  g_bPitchDownKnown[client] = false;
  g_iPitchQueryPending[client] = 0;
  g_iPitchQueryGen[client]++;
}

void ApplyHostInterp(int client)
{
  if (!IsValidClient(client, false) || g_bHostInterpApplied[client]) return;
  g_bHostInterpApplied[client] = true;
  ClientCommand(client, "cl_interp %.3f", g_cvHostInterp.FloatValue);
  ClientCommand(client, "cl_interp_ratio %d", g_cvHostInterpRatio.IntValue);
  ClientCommand(client, "cl_updaterate %d", g_cvHostUpdaterate.IntValue);
  ClientCommand(client, "cl_smooth %d", g_cvHostSmooth.BoolValue ? 1 : 0);
  DebugLog("Candidato de interp del host aplicado: cliente=%d cl_interp=%.3f cl_interp_ratio=%d cl_updaterate=%d cl_smooth=%d", client, g_cvHostInterp.FloatValue, g_cvHostInterpRatio.IntValue, g_cvHostUpdaterate.IntValue, g_cvHostSmooth.BoolValue ? 1 : 0);
}

void RestoreHostInterp(int client)
{
  if (!IsValidClient(client, false) || !g_bHostInterpApplied[client]) return;
  char interp[16], ratio[16], updaterate[16], smooth[16];
  int fallbacks = 0;
  if (!StrEqual(g_sClientInterp[client], "unknown") && g_sClientInterp[client][0] != '\0')
    strcopy(interp, sizeof(interp), g_sClientInterp[client]);
  else { strcopy(interp, sizeof(interp), "0.1"); fallbacks |= 1; }
  if (!StrEqual(g_sClientInterpRatio[client], "unknown") && g_sClientInterpRatio[client][0] != '\0')
    strcopy(ratio, sizeof(ratio), g_sClientInterpRatio[client]);
  else { strcopy(ratio, sizeof(ratio), "2"); fallbacks |= 2; }
  if (!StrEqual(g_sClientUpdaterate[client], "unknown") && g_sClientUpdaterate[client][0] != '\0')
    strcopy(updaterate, sizeof(updaterate), g_sClientUpdaterate[client]);
  else { strcopy(updaterate, sizeof(updaterate), "100"); fallbacks |= 4; }
  if (!StrEqual(g_sClientSmooth[client], "unknown") && g_sClientSmooth[client][0] != '\0')
    strcopy(smooth, sizeof(smooth), g_sClientSmooth[client]);
  else { strcopy(smooth, sizeof(smooth), "1"); fallbacks |= 8; }
  ClientCommand(client, "cl_interp %s", interp);
  ClientCommand(client, "cl_interp_ratio %s", ratio);
  ClientCommand(client, "cl_updaterate %s", updaterate);
  ClientCommand(client, "cl_smooth %s", smooth);
  DebugLog("Candidato de interp del host restaurado: cliente=%d cl_interp=%s cl_interp_ratio=%s cl_updaterate=%s cl_smooth=%s respaldos=%d", client, interp, ratio, updaterate, smooth, fallbacks);
  g_bHostInterpApplied[client] = false;
}

void StopEmote(int client, const char[] reason = "sin especificar")
{
  if (client <= 0 || client > MaxClients || !g_iEmoteEnt[client]) return;
  RestoreHostInterp(client);
  RestorePitchClamp(client);
  int stopMoveMethod = g_cvMoveMethod.IntValue;
  int stopTiltFix = g_iClientTiltFix[client];
  int stopAttachment = g_iClientAttachmentIndex[client];
  int stopSnaps = g_iSnapCalls[client];
  int stopIntermediate = g_iIntermediateEnt[client];
  int ent = EntRefToEntIndex(g_iEmoteEnt[client]);
  if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent)) AcceptEntityInput(ent, "Kill");
  else DebugLog("Entidad inválida al detener: esqueleto cliente=%d entref=%d motivo=%s", client, g_iEmoteEnt[client], reason);
  ent = EntRefToEntIndex(g_iEmoteClone[client]);
  if (ent != INVALID_ENT_REFERENCE && IsValidEntity(ent)) AcceptEntityInput(ent, "Kill");
  else DebugLog("Entidad inválida al detener: clon cliente=%d entref=%d motivo=%s", client, g_iEmoteClone[client], reason);
  int inter = EntRefToEntIndex(g_iIntermediateEnt[client]);
  if (inter != INVALID_ENT_REFERENCE && IsValidEntity(inter)) AcceptEntityInput(inter, "Kill");
  DebugLog("Baile detenido: cliente=%d motivo=%s move_method=%d tilt_fix=%d indice_attachment=%d llamadas_snap=%d intermedio=%d", client, reason, stopMoveMethod, stopTiltFix, stopAttachment, stopSnaps, stopIntermediate);
  g_iEmoteEnt[client] = 0; g_iEmoteClone[client] = 0; g_bClientDancing[client] = false; g_bCloneInvalidLogged[client] = false;
  g_bEmoteHasIntro[client] = false; g_sEmoteAnimation[client][0] = '\0';
  g_bSkeletonParented[client] = false;
  g_iIntermediateEnt[client] = INVALID_ENT_REFERENCE;
  g_iClientAttachmentIndex[client] = -1;
  g_iClientTiltFix[client] = 0;
  g_iSnapCalls[client] = 0;
  g_iSnapCallsLast[client] = 0;
  g_iInterpBumps[client] = 0;
  ResetCam(client);
  if (IsClientInGame(client))
  {
    SetEntityRenderMode(client, g_iSavedRenderMode[client]);
    SetEntityRenderColor(client, g_iSavedRenderColor[client][0], g_iSavedRenderColor[client][1], g_iSavedRenderColor[client][2], g_iSavedRenderColor[client][3]);
    SetEntProp(client, Prop_Send, "m_fEffects", g_iSavedPlayerEffects[client]);
  }
  // Fase 8 (drop): restaurar el flag del viewmodel aunque el cliente ya haya salido.
  // Las armas/objetos soltados permanecen en el suelo (no se vuelven a equipar).
  WeaponUnblock(client);
  Extras_OnStop(client, reason);
  if (IsClientInGame(client))
  {
    LogHudState(client, "despues");
  }
  if (g_iEmoteSoundEnt[client]) { StopSound(client, SNDCHAN_AUTO, g_sEmoteSound[client]); g_iEmoteSoundEnt[client] = 0; }
}

void TerminateEmote(int client) { StopEmote(client, "desconexión o reinicio del cliente"); }

void LogHudState(int client, const char[] phase)
{
  if (client <= 0 || client > MaxClients || !IsClientInGame(client)) return;
  int hideHud = GetEntProp(client, Prop_Send, "m_iHideHUD");
  int activeWeapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
  char activeClass[64] = "none";
  int weaponRenderMode = -1, weaponEffects = -1, wr = 0, wg = 0, wb = 0, wa = 0;
  if (activeWeapon > 0 && IsValidEntity(activeWeapon))
  {
    GetEdictClassname(activeWeapon, activeClass, sizeof(activeClass));
    weaponRenderMode = view_as<int>(GetEntityRenderMode(activeWeapon));
    GetEntityRenderColor(activeWeapon, wr, wg, wb, wa);
    weaponEffects = GetEntProp(activeWeapon, Prop_Send, "m_fEffects");
  }
  int carriedCount = 0;
  int arraySize = GetEntPropArraySize(client, Prop_Send, "m_hMyWeapons");
  for (int slot = 0; slot < arraySize; slot++)
  {
    int carried = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", slot);
    if (carried > 0 && IsValidEntity(carried)) carriedCount++;
  }
  int playerRenderMode = view_as<int>(GetEntityRenderMode(client));
  int pr = 0, pg = 0, pb = 0, pa = 0;
  GetEntityRenderColor(client, pr, pg, pb, pa);
  int addonBits = HasEntProp(client, Prop_Send, "m_iAddonBits") ? GetEntProp(client, Prop_Send, "m_iAddonBits") : -1;
  int drawViewmodel = HasEntProp(client, Prop_Send, "m_bDrawViewmodel") ? GetEntProp(client, Prop_Send, "m_bDrawViewmodel") : -1;
  float timeExternal = GetEntPropFloat(client, Prop_Send, "m_TimeForceExternalView");
  int observerMode = GetEntProp(client, Prop_Send, "m_iObserverMode");
  DebugLog("Estado del HUD: fase=%s cliente=%d hideHUD=%d arma_activa=%d(%s) modo_render_arma=%d color_arma=(%d,%d,%d,%d) efectos_arma=%d myWeapons=%d modo_render_jugador=%d color_jugador=(%d,%d,%d,%d) addonBits=%d drawViewmodel=%d tiempoExterno=%.2f modoObservador=%d", phase, client, hideHud, activeWeapon, activeClass, weaponRenderMode, wr, wg, wb, wa, weaponEffects, carriedCount, playerRenderMode, pr, pg, pb, pa, addonBits, drawViewmodel, timeExternal, observerMode);
}

void WeaponBlock(int client)
{
  SDKHook(client, SDKHook_WeaponCanUse, WeaponCanUseSwitch);
  SDKHook(client, SDKHook_WeaponSwitch, WeaponCanUseSwitch);

  if(g_cvHideWeapons.BoolValue)
  {
    SDKHook(client, SDKHook_PostThinkPost, OnPostThinkPost);
    Extras_SaveWeapons(client);
    ApplyDanceWeaponDrop(client);
  }
}

void ApplyDanceWeaponDrop(int client)
{
  if (client <= 0 || client > MaxClients || !IsClientInGame(client)) return;

  if (HasEntProp(client, Prop_Send, "m_bDrawViewmodel"))
  {
    if (!g_bDanceViewmodelHidden[client])
    {
      g_iDanceSavedDrawViewmodel[client] = GetEntProp(client, Prop_Send, "m_bDrawViewmodel");
      g_bDanceViewmodelHidden[client] = true;
    }
    if (GetEntProp(client, Prop_Send, "m_bDrawViewmodel") != 0)
      SetEntProp(client, Prop_Send, "m_bDrawViewmodel", 0);
    DebugLog("ViewModel oculto: cliente=%d guardado=%d actual=%d", client, g_iDanceSavedDrawViewmodel[client], GetEntProp(client, Prop_Send, "m_bDrawViewmodel"));
  }

  DropAllCarriedItems(client);
}

bool IsWeaponCarriedBy(int client, int weapon)
{
  int activeWeapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
  if (activeWeapon == weapon) return true;
  int arraySize = GetEntPropArraySize(client, Prop_Send, "m_hMyWeapons");
  for (int slot = 0; slot < arraySize; slot++)
  {
    if (GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", slot) == weapon)
      return true;
  }
  return false;
}

int CountCarriedItems(int client)
{
  if (client <= 0 || client > MaxClients || !IsClientInGame(client)) return 0;

  int count = 0;
  int arraySize = GetEntPropArraySize(client, Prop_Send, "m_hMyWeapons");
  for (int slot = 0; slot < arraySize; slot++)
  {
    int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", slot);
    if (weapon > 0 && IsValidEntity(weapon))
      count++;
  }
  int activeWeapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
  if (activeWeapon > 0 && IsValidEntity(activeWeapon))
  {
    bool inList = false;
    for (int slot = 0; slot < arraySize; slot++)
    {
      if (GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", slot) == activeWeapon)
      {
        inList = true;
        break;
      }
    }
    if (!inList) count++;
  }
  return count;
}

void DropAllCarriedItems(int client)
{
  if (client <= 0 || client > MaxClients || !IsClientInGame(client)) return;

  g_fLastWeaponDropRetry[client] = GetGameTime();

  int weapons[MAX_DANCE_WEAPONS];
  int count = 0;
  int arraySize = GetEntPropArraySize(client, Prop_Send, "m_hMyWeapons");
  for (int slot = 0; slot < arraySize && count < MAX_DANCE_WEAPONS; slot++)
  {
    int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", slot);
    if (weapon > 0 && IsValidEntity(weapon))
      weapons[count++] = EntIndexToEntRef(weapon);
  }
  int activeWeapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
  if (activeWeapon > 0 && IsValidEntity(activeWeapon) && count < MAX_DANCE_WEAPONS)
  {
    bool already = false;
    for (int i = 0; i < count; i++)
    {
      if (EntRefToEntIndex(weapons[i]) == activeWeapon)
      {
        already = true;
        break;
      }
    }
    if (!already)
      weapons[count++] = EntIndexToEntRef(activeWeapon);
  }

  int attempted = 0;
  for (int i = 0; i < count; i++)
  {
    int weapon = EntRefToEntIndex(weapons[i]);
    if (weapon == INVALID_ENT_REFERENCE || !IsValidEntity(weapon)) continue;
    if (!IsWeaponCarriedBy(client, weapon))
    {
      char skippedClass[64];
      GetEdictClassname(weapon, skippedClass, sizeof(skippedClass));
      DebugLog("Soltado de arma omitido (ya no la lleva): cliente=%d arma=%d clase=%s", client, weapon, skippedClass);
      continue;
    }
    char classname[64];
    GetEdictClassname(weapon, classname, sizeof(classname));
    DebugLog("Soltado de arma solicitado: cliente=%d arma=%d clase=%s", client, weapon, classname);
    SDKHooks_DropWeapon(client, weapon);
    attempted++;
  }

  int remaining = CountCarriedItems(client);
  DebugLog("Resumen de soltado de armas: cliente=%d cvar_ocultar=%d ranuras_armas=%d instantanea=%d intentadas=%d restantes=%d", client, g_cvHideWeapons.IntValue, arraySize, count, attempted, remaining);
}

void EnforceDanceWeaponDrop(int client)
{
  if (client <= 0 || client > MaxClients || !IsClientInGame(client)) return;

  if (g_bDanceViewmodelHidden[client] && HasEntProp(client, Prop_Send, "m_bDrawViewmodel"))
  {
    if (GetEntProp(client, Prop_Send, "m_bDrawViewmodel") != 0)
      SetEntProp(client, Prop_Send, "m_bDrawViewmodel", 0);
  }

  int remaining = CountCarriedItems(client);
  if (remaining <= 0) return;
  if (GetGameTime() < g_fLastWeaponDropRetry[client] + 0.5) return;
  DebugLog("Reintento de soltado de armas: cliente=%d restantes=%d", client, remaining);
  DropAllCarriedItems(client);
}

void RestoreDanceViewmodel(int client)
{
  if (client <= 0 || client > MaxClients) return;
  if (!g_bDanceViewmodelHidden[client]) return;

  bool inGame = IsClientInGame(client);
  int restoredDraw = g_iDanceSavedDrawViewmodel[client];
  if (inGame && HasEntProp(client, Prop_Send, "m_bDrawViewmodel"))
    SetEntProp(client, Prop_Send, "m_bDrawViewmodel", restoredDraw);
  g_bDanceViewmodelHidden[client] = false;
  g_iDanceSavedDrawViewmodel[client] = 0;
  DebugLog("ViewModel restaurado: cliente=%d enJuego=%d guardado=%d", client, inGame ? 1 : 0, restoredDraw);
}

void WeaponUnblock(int client)
{
  SDKUnhook(client, SDKHook_WeaponCanUse, WeaponCanUseSwitch);
  SDKUnhook(client, SDKHook_WeaponSwitch, WeaponCanUseSwitch);

  // Aunque no estén activados, no habrá errores
  SDKUnhook(client, SDKHook_PostThinkPost, OnPostThinkPost);
  RestoreDanceViewmodel(client);
  g_fLastWeaponDropRetry[client] = 0.0;

  if(GetEmotePeople() == 0)
  {
    for(int i = 1; i <= MaxClients; i++)
      if (IsClientInGame(i) && g_bHooked[i])
      {
        SDKUnhook(i, SDKHook_SetTransmit, SetTransmit);
        g_bHooked[i] = false;
      }
  }
}

Action WeaponCanUseSwitch(int client, int weapon)
{
  return Plugin_Stop;
}

void OnPostThinkPost(int client)
{
  EnforceDanceWeaponDrop(client);
}

public Action SetTransmit(int entity, int client) 
{ 
  if(g_bClientDancing[client] && IsPlayerAlive(client) && GetClientTeam(client) != GetClientTeam(entity)) return Plugin_Handled;
  
  return Plugin_Continue; 
} 

bool IsThirdPersonPluginLoaded()
{
  if (LibraryExists("l4d2_thirdperson")) return true;
  // El l4d2_thirdperson.smx instalado no registra una librería, pero
  // siempre crea esta cvar en OnPluginStart.
  return FindConVar("l4d2_third_version") != null;
}

void WarnMissingThirdPerson(int client)
{
  DebugLog("Advertencia de cámara: l4d2_thirdperson no está cargado; cliente=%d", client);
  if (client > 0 && client <= MaxClients && IsClientInGame(client) && !IsFakeClient(client) && !g_bWarnedNoThirdPerson[client])
  {
    g_bWarnedNoThirdPerson[client] = true;
    CPrintToChat(client, "[Dances in Motion] l4d2_thirdperson no está cargado: Cerca/Media no están disponibles, se usa Default.");
  }
}

void GetCamCvarName(int field, char[] name, int maxlen)
{
  if (field == CAMCVAR_SHOULDER) strcopy(name, maxlen, "c_thirdpersonshoulder");
  else if (field == CAMCVAR_DIST) strcopy(name, maxlen, "c_thirdpersonshoulderdist");
  else if (field == CAMCVAR_OFFSET) strcopy(name, maxlen, "c_thirdpersonshoulderoffset");
  else if (field == CAMCVAR_HEIGHT) strcopy(name, maxlen, "c_thirdpersonshoulderheight");
  else if (field == CAMCVAR_AIMDIST) strcopy(name, maxlen, "c_thirdpersonshoulderaimdist");
  else strcopy(name, maxlen, "cam_idealdist");
}

void GetCamCvarFallback(int field, char[] value, int maxlen)
{
  if (field == CAMCVAR_SHOULDER) strcopy(value, maxlen, "0");
  else if (field == CAMCVAR_DIST) strcopy(value, maxlen, "40.0");
  else if (field == CAMCVAR_OFFSET) strcopy(value, maxlen, "20.0");
  else if (field == CAMCVAR_HEIGHT) strcopy(value, maxlen, "5.0");
  else if (field == CAMCVAR_AIMDIST) strcopy(value, maxlen, "120.0");
  else strcopy(value, maxlen, "150");
}

void GetPrevCamValue(int client, int field, char[] value, int maxlen)
{
  if (g_sPrevCamCvar[client][field][0] != '\0') strcopy(value, maxlen, g_sPrevCamCvar[client][field]);
  else GetCamCvarFallback(field, value, maxlen);
}

void StartCamSnapshot(int client)
{
  g_iCamQueryGen[client]++;
  if (g_iCamQueryGen[client] <= 0 || g_iCamQueryGen[client] > 0xFFFFFF) g_iCamQueryGen[client] = 1;
  g_bCamSnapshotRequested[client] = true;
  g_bCamSnapshotReady[client] = false;
  g_bCamRestoreWhenReady[client] = false;
  g_iCamQueryPending[client] = 0;
  for (int field = 0; field < view_as<int>(CAMCVAR_COUNT); field++)
  {
    g_sPrevCamCvar[client][field][0] = '\0';
    char cvarName[32];
    GetCamCvarName(field, cvarName, sizeof(cvarName));
    any data = (g_iCamQueryGen[client] << 8) | field;
    QueryCookie cookie = QueryClientConVar(client, cvarName, OnClientCamConVarQueried, data);
    if (cookie == QUERYCOOKIE_FAILED)
      DebugLog("No se pudo iniciar la consulta de cámara: cliente=%d cvar=%s", client, cvarName);
    else
      g_iCamQueryPending[client]++;
  }
  if (g_iCamQueryPending[client] == 0) g_bCamSnapshotReady[client] = true;
  DebugLog("Instantánea de cámara solicitada: cliente=%d gen=%d pendientes=%d", client, g_iCamQueryGen[client], g_iCamQueryPending[client]);
}

public void OnClientCamConVarQueried(QueryCookie cookie, int client, ConVarQueryResult result, const char[] cvarName, const char[] cvarValue, any value)
{
  if (client <= 0 || client > MaxClients) return;
  int packed = view_as<int>(value);
  int field = packed & 0xFF;
  int gen = (packed >> 8) & 0xFFFFFF;
  if (gen != g_iCamQueryGen[client]) return;
  if (field < 0 || field >= view_as<int>(CAMCVAR_COUNT)) return;
  if (result == ConVarQuery_Okay) strcopy(g_sPrevCamCvar[client][field], 32, cvarValue);
  else g_sPrevCamCvar[client][field][0] = '\0';
  if (g_iCamQueryPending[client] > 0) g_iCamQueryPending[client]--;
  DebugLog("Respuesta de instantánea de cámara: cliente=%d cvar=%s resultado=%d valor=%s pendientes=%d", client, cvarName, view_as<int>(result), cvarValue, g_iCamQueryPending[client]);
  if (g_iCamQueryPending[client] == 0)
  {
    g_bCamSnapshotReady[client] = true;
    DebugLog("Instantánea de cámara completa: cliente=%d gen=%d hombro=%s dist=%s offset=%s altura=%s aimdist=%s idealdist=%s", client, gen, g_sPrevCamCvar[client][CAMCVAR_SHOULDER], g_sPrevCamCvar[client][CAMCVAR_DIST], g_sPrevCamCvar[client][CAMCVAR_OFFSET], g_sPrevCamCvar[client][CAMCVAR_HEIGHT], g_sPrevCamCvar[client][CAMCVAR_AIMDIST], g_sPrevCamCvar[client][CAMCVAR_IDEALDIST]);
    if (g_bCamRestoreWhenReady[client])
    {
      g_bCamRestoreWhenReady[client] = false;
      if (IsClientInGame(client) && !IsFakeClient(client)) ApplyRestoreClientCamera(client);
      ClearCamSnapshot(client);
    }
  }
}

void ClearCamSnapshot(int client)
{
  g_iCamQueryGen[client]++;
  if (g_iCamQueryGen[client] <= 0 || g_iCamQueryGen[client] > 0xFFFFFF) g_iCamQueryGen[client] = 1;
  g_bCamSnapshotRequested[client] = false;
  g_bCamSnapshotReady[client] = false;
  g_bCamRestoreWhenReady[client] = false;
  g_iCamQueryPending[client] = 0;
  for (int field = 0; field < view_as<int>(CAMCVAR_COUNT); field++) g_sPrevCamCvar[client][field][0] = '\0';
}

void ApplyRestoreClientCamera(int client)
{
  if (!IsClientInGame(client) || IsFakeClient(client)) return;
  char shoulder[32], dist[32], offset[32], height[32], aimdist[32], idealdist[32];
  GetPrevCamValue(client, CAMCVAR_SHOULDER, shoulder, sizeof(shoulder));
  GetPrevCamValue(client, CAMCVAR_DIST, dist, sizeof(dist));
  GetPrevCamValue(client, CAMCVAR_OFFSET, offset, sizeof(offset));
  GetPrevCamValue(client, CAMCVAR_HEIGHT, height, sizeof(height));
  GetPrevCamValue(client, CAMCVAR_AIMDIST, aimdist, sizeof(aimdist));
  GetPrevCamValue(client, CAMCVAR_IDEALDIST, idealdist, sizeof(idealdist));
  bool wasShoulder = StrEqual(shoulder, "1", false) || StrEqual(shoulder, "true", false) || StrEqual(shoulder, "yes", false);
  ClientCommand(client, "c_thirdpersonshoulderdist %s", dist);
  ClientCommand(client, "c_thirdpersonshoulderoffset %s", offset);
  ClientCommand(client, "c_thirdpersonshoulderheight %s", height);
  ClientCommand(client, "c_thirdpersonshoulderaimdist %s", aimdist);
  ClientCommand(client, "firstperson");
  if (wasShoulder) ClientCommand(client, "thirdpersonshoulder");
  ClientCommand(client, "cam_idealdist %s", idealdist);
  DebugLog("Cámara al hombro restaurada: cliente=%d era_hombro=%d hombro=%s dist=%s offset=%s altura=%s aimdist=%s idealdist=%s", client, wasShoulder ? 1 : 0, shoulder, dist, offset, height, aimdist, idealdist);
}

void RestoreClientCamera(int client)
{
  if (client <= 0 || client > MaxClients || IsFakeClient(client)) return;
  if (!g_bCamShoulderUsed[client] && !g_bCamRestoreWhenReady[client]) return;
  if (!IsClientInGame(client))
  {
    ClearCamSnapshot(client);
    g_bCamShoulderUsed[client] = false;
    return;
  }
  if (g_iCamQueryPending[client] > 0)
  {
    // Salir del modo al hombro de inmediato; terminar de restaurar las cvars exactas
    // anteriores del cliente cuando finalicen las consultas de la instantánea.
    ClientCommand(client, "firstperson");
    g_bCamRestoreWhenReady[client] = true;
    g_bCamShoulderUsed[client] = false;
    DebugLog("Restauración de cámara pendiente: cliente=%d consultas_pendientes=%d", client, g_iCamQueryPending[client]);
    return;
  }
  ApplyRestoreClientCamera(client);
  ClearCamSnapshot(client);
  g_bCamShoulderUsed[client] = false;
}

void GetCameraModeValues(CameraMode mode, float &dist, float &offset, float &height, float &aimdist)
{
  if (mode == CameraMode_Medium)
  {
    dist = g_cvCameraMediumDist.FloatValue;
    offset = g_cvCameraMediumOffset.FloatValue;
    height = g_cvCameraMediumHeight.FloatValue;
    aimdist = g_cvCameraMediumAimDist.FloatValue;
  }
  else
  {
    dist = g_cvCameraNearDist.FloatValue;
    offset = g_cvCameraNearOffset.FloatValue;
    height = g_cvCameraNearHeight.FloatValue;
    aimdist = g_cvCameraNearAimDist.FloatValue;
  }
}

void ApplyShoulderCamera(int client, CameraMode mode)
{
  if (IsFakeClient(client) || !IsClientInGame(client)) return;
  if (!IsThirdPersonPluginLoaded())
  {
    WarnMissingThirdPerson(client);
    return;
  }
  if (!g_bCamSnapshotRequested[client] && !g_bCamSnapshotReady[client]) StartCamSnapshot(client);
  else if (g_bCamRestoreWhenReady[client]) g_bCamRestoreWhenReady[client] = false;
  float dist, offset, height, aimdist;
  GetCameraModeValues(mode, dist, offset, height, aimdist);
  // Activación determinista del modo al hombro: firstperson limpia cualquier estado
  // anterior, luego se ajustan las cvars y thirdpersonshoulder lo activa.
  ClientCommand(client, "firstperson");
  ClientCommand(client, "c_thirdpersonshoulderdist %.2f", dist);
  ClientCommand(client, "c_thirdpersonshoulderoffset %.2f", offset);
  ClientCommand(client, "c_thirdpersonshoulderheight %.2f", height);
  ClientCommand(client, "c_thirdpersonshoulderaimdist %.2f", aimdist);
  ClientCommand(client, "thirdpersonshoulder");
  g_bCamShoulderUsed[client] = true;
  g_bCamRestoreWhenReady[client] = false;
  DebugLog("Cámara al hombro aplicada: cliente=%d modo=%d dist=%.2f offset=%.2f altura=%.2f aimdist=%.2f", client, view_as<int>(mode), dist, offset, height, aimdist);
}

void ApplyClientCameraForMode(int client)
{
  if (IsFakeClient(client) || !IsClientInGame(client)) return;
  CameraMode mode = g_iCameraMode[client];
  if (mode == CameraMode_Near || mode == CameraMode_Medium)
  {
    if (IsThirdPersonPluginLoaded()) ApplyShoulderCamera(client, mode);
    else
    {
      WarnMissingThirdPerson(client);
      if (g_bCamShoulderUsed[client] || g_bCamRestoreWhenReady[client]) RestoreClientCamera(client);
    }
  }
  else if (mode == CameraMode_GameThirdPerson)
  {
    if (g_bCamShoulderUsed[client] || g_bCamRestoreWhenReady[client]) RestoreClientCamera(client);
    ClientCommand(client, "thirdpersonshoulder");
    g_bCamGameThirdPersonUsed[client] = true;
  }
  else
  {
    if (g_bCamShoulderUsed[client] || g_bCamRestoreWhenReady[client]) RestoreClientCamera(client);
    if (g_bCamGameThirdPersonUsed[client])
    {
      ClientCommand(client, "firstperson");
      g_bCamGameThirdPersonUsed[client] = false;
    }
  }
}

void SetCameraMode(int client, CameraMode mode)
{
  if (client <= 0 || client > MaxClients || !IsClientInGame(client) || IsFakeClient(client)) return;
  if ((mode == CameraMode_Near || mode == CameraMode_Medium) && !IsThirdPersonPluginLoaded())
  {
    WarnMissingThirdPerson(client);
    mode = CameraMode_Default;
  }
  g_iCameraMode[client] = mode;
  DebugLog("Modo de cámara seleccionado: cliente=%d modo=%d bailando=%d", client, view_as<int>(mode), g_bClientDancing[client]);
  if (g_bClientDancing[client]) SetCam(client);
}

void SetCam(int client)
{
  if (client <= 0 || client > MaxClients || !IsClientInGame(client)) return;
  if (!g_bCamActive[client])
  {
    g_fSavedForceExternalView[client] = GetEntPropFloat(client, Prop_Send, "m_TimeForceExternalView");
    g_iSavedHideHud[client] = GetEntProp(client, Prop_Send, "m_iHideHUD");
    g_iSavedViewEntity[client] = GetEntPropEnt(client, Prop_Send, "m_hViewEntity");
    g_bCamActive[client] = true;
    DebugLog("Estado de cámara guardado: cliente=%d tiempoExterno=%.2f hideHUD=%d entidadVista=%d", client, g_fSavedForceExternalView[client], g_iSavedHideHud[client], g_iSavedViewEntity[client]);
  }
  if (g_iCameraMode[client] == CameraMode_GameThirdPerson || g_iCameraMode[client] == CameraMode_GameFirstPerson)
  {
    SetEntPropFloat(client, Prop_Send, "m_TimeForceExternalView", g_fSavedForceExternalView[client]);
    SetEntProp(client, Prop_Send, "m_iHideHUD", g_iSavedHideHud[client]);
  }
  else
  {
    SetEntPropFloat(client, Prop_Send, "m_TimeForceExternalView", 99999.3);
    SetEntProp(client, Prop_Send, "m_iHideHUD", g_iSavedHideHud[client] | HIDEHUD_CROSSHAIR);
  }
  ApplyClientCameraForMode(client);
  Extras_UpdateCam(client);
}

void ResetCam(int client)
{
  if (client <= 0 || client > MaxClients) return;
  if (!g_bCamActive[client]) return;
  Extras_DestroyCam(client);
  if (IsClientInGame(client))
  {
    if (g_iSavedViewEntity[client] > 0) SetClientViewEntity(client, g_iSavedViewEntity[client]);
    else SetClientViewEntity(client, client);
    SetEntPropFloat(client, Prop_Send, "m_TimeForceExternalView", g_fSavedForceExternalView[client]);
    SetEntProp(client, Prop_Send, "m_iHideHUD", g_iSavedHideHud[client]);
    if (g_bCamShoulderUsed[client] || g_bCamRestoreWhenReady[client]) RestoreClientCamera(client);
    if (g_bCamGameThirdPersonUsed[client])
    {
      ClientCommand(client, "firstperson");
      g_bCamGameThirdPersonUsed[client] = false;
    }
  }
  else
  {
    if (g_bCamSnapshotRequested[client] || g_bCamRestoreWhenReady[client] || g_iCamQueryPending[client] > 0) ClearCamSnapshot(client);
    g_bCamShoulderUsed[client] = false;
    g_bCamGameThirdPersonUsed[client] = false;
  }
  g_bCamActive[client] = false;
  g_fSavedForceExternalView[client] = 0.0;
  g_iSavedHideHud[client] = 0;
  g_iSavedViewEntity[client] = 0;
  DebugLog("Cámara restablecida: cliente=%d", client);
}

void ClearClientCameraTracking(int client)
{
  if (client <= 0 || client > MaxClients) return;
  ClearCamSnapshot(client);
  g_bCamActive[client] = false;
  g_bCamShoulderUsed[client] = false;
  g_bCamGameThirdPersonUsed[client] = false;
  g_fSavedForceExternalView[client] = 0.0;
  g_iSavedHideHud[client] = 0;
  g_iSavedViewEntity[client] = 0;
  g_iCameraMode[client] = CameraMode_Default;
  g_bWarnedNoThirdPerson[client] = false;
}

Action ResetCooldown(Handle timer, any client)
{
  CooldownTimers[client] = null;
  return Plugin_Stop;
}

Action Menu_Dance(int client)
{
  Menu menu = new Menu(MenuHandlerRoot);
  menu.SetTitle("Bailes y configuración");
  menu.AddItem("dances", "Bailes");
  menu.AddItem("config", "Configuración");
  if (g_bClientDancing[client]) menu.AddItem("stop", "Detener baile");
  menu.ExitButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerRoot(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    if (StrEqual(info, "dances")) DancesMenu(client);
    else if (StrEqual(info, "config")) ConfigMenu(client);
    else if (StrEqual(info, "stop"))
    {
      StopEmote(client, "detenido desde el menú");
      Menu_Dance(client);
    }
  }
  return 0;
}

Action DancesMenu(int client)
{
  char flags[32];
  g_cvFlagDancesMenu.GetString(flags, sizeof(flags));
  if (!CheckAdminFlags(client, ReadFlagString(flags)))
  {
    CPrintToChat(client, "%t", "NO_DANCES_ACCESS_FLAG");
    return Plugin_Handled;
  }

  Menu menu = new Menu(MenuHandlerDances);
  menu.SetTitle("Bailes");
  menu.AddItem("gangnam", "Gangnam Style");
  menu.AddItem("heal", "Gangnam Style (by xdR)");
  menu.AddItem("more_dances", "Más bailes (experimental)");
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerDances(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_Dance(client);
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    if (StrEqual(info, "more_dances"))
    {
      MoreDancesMenu(client);
      return 0;
    }
    if (StrEqual(info, "gangnam")) CreateEmote(client, "Emote_Gangnam_Style", "none", "Psychic");
    else if (StrEqual(info, "heal")) CreateEmote(client, "Emote_Heal_Self", "none", "Psychic");
    DancesMenu(client);
  }
  return 0;
}

Action MoreDancesMenu(int client, int startItem = 0)
{
  char flags[32];
  g_cvFlagDancesMenu.GetString(flags, sizeof(flags));
  if (!CheckAdminFlags(client, ReadFlagString(flags)))
  {
    CPrintToChat(client, "%t", "NO_DANCES_ACCESS_FLAG");
    return Plugin_Handled;
  }

  Menu menu = new Menu(MenuHandlerMoreDances);
  menu.SetTitle("+más bailes (experimental)");
  char idxStr[8];
  for (int i = 0; i < sizeof(g_sExpDances); i++)
  {
    IntToString(i, idxStr, sizeof(idxStr));
    menu.AddItem(idxStr, g_sExpDances[i][0]);
  }
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  if (startItem > 0) menu.DisplayAt(client, startItem, MENU_TIME_FOREVER);
  else menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerMoreDances(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) DancesMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[16];
    if (menu.GetItem(item, info, sizeof(info)))
    {
      int idx = StringToInt(info);
      if (idx >= 0 && idx < sizeof(g_sExpDances))
      {
        DebugLog("Selección del menú de más bailes: cliente=%d elemento=%d secuencia=%s intro_loop=%s", client, idx, g_sExpDances[idx][0], g_sExpDances[idx][1]);
        CreateEmote(client, g_sExpDances[idx][0], g_sExpDances[idx][1], g_sExpDances[idx][2]);
      }
    }
    MoreDancesMenu(client, GetMenuSelectionPosition());
  }
  return 0;
}

void StartBotDance(int client)
{
  if (!IsValidClient(client, false) || !IsFakeClient(client) || GetClientTeam(client) != 2 || !IsPlayerAlive(client) || bIsPlayerIncapped(client)) return;
  if (!g_bClientDancing[client]) CreateEmote(client, "Emote_Heal_Self", "none", "Psychic");
}

void StartAllSurvivorBots()
{
  for (int client = 1; client <= MaxClients; client++)
  {
    if (IsValidClient(client, false) && IsFakeClient(client)) StartBotDance(client);
  }
}

void StopAllSurvivorBots(const char[] reason)
{
  for (int client = 1; client <= MaxClients; client++)
  {
    if (IsValidClient(client, false) && IsFakeClient(client) && g_bClientDancing[client]) StopEmote(client, reason);
  }
}

Action ConfigMenu(int client)
{
  Menu menu = new Menu(MenuHandlerConfig);
  menu.SetTitle("Configuración");
  char label[160];
  FormatEx(label, sizeof(label), "Cámara: %s", GetCameraModeName(g_iCameraMode[client]));
  menu.AddItem("camera", label);
  FormatEx(label, sizeof(label), "Velocidad: %s", g_bClientSlow[client] ? "Lento" : "132 BPM");
  menu.AddItem("speed", label);
  FormatEx(label, sizeof(label), "No interrupción: %s", g_cvNoInterrupt.BoolValue ? "Activado" : "Desactivado");
  menu.AddItem("no_interrupt", label);
  FormatEx(label, sizeof(label), "Modo de seguimiento: %s", GetFollowModeName(g_cvMoveMethod.IntValue, true));
  menu.AddItem("follow", label);
  FormatEx(label, sizeof(label), "Aplicar baile a bots: %s", g_cvBotsDance.BoolValue ? "Activado" : "Desactivado");
  menu.AddItem("bots_dance", label);
  FormatEx(label, sizeof(label), "Ocultar armas al bailar (sm_emotes_hide_weapons): %s", g_cvHideWeapons.BoolValue ? "Activado" : "Desactivado");
  menu.AddItem("hide_weapons", label);
  Extras_AddConfigItems(menu, client);
  menu.AddItem("debug", "Depuración");
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerConfig(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_Dance(client);
  else if (action == MenuAction_Select)
  {
    char info[32]; menu.GetItem(item, info, sizeof(info));
    if (Extras_HandleConfig(client, info)) { ConfigMenu(client); return 0; }
    if (StrEqual(info, "camera"))
    {
      CameraMenu(client);
      return 0;
    }
    else if (StrEqual(info, "speed"))
    {
      SpeedMenu(client);
      return 0;
    }
    else if (StrEqual(info, "follow"))
    {
      FollowModeMenu(client);
      return 0;
    }
    else if (StrEqual(info, "debug"))
    {
      DebugMenu(client);
      return 0;
    }
    else if (StrEqual(info, "no_interrupt"))
    {
      bool oldVal = g_cvNoInterrupt.BoolValue;
      g_cvNoInterrupt.BoolValue = !oldVal;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_no_interrupt anterior=%d nuevo=%d", client, oldVal ? 1 : 0, g_cvNoInterrupt.BoolValue ? 1 : 0);
    }
    else if (StrEqual(info, "bots_dance"))
    {
      bool oldVal = g_cvBotsDance.BoolValue;
      g_cvBotsDance.BoolValue = !oldVal;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_bots_dance anterior=%d nuevo=%d", client, oldVal ? 1 : 0, g_cvBotsDance.BoolValue ? 1 : 0);
      if (g_cvBotsDance.BoolValue) StartAllSurvivorBots();
      else StopAllSurvivorBots("baile de bots desactivado desde el menú");
    }
    else if (StrEqual(info, "hide_weapons"))
    {
      bool oldVal = g_cvHideWeapons.BoolValue;
      if (g_bClientDancing[client]) StopEmote(client, "cambio desde el menú: sm_emotes_hide_weapons");
      g_cvHideWeapons.BoolValue = !oldVal;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_hide_weapons anterior=%d nuevo=%d", client, oldVal ? 1 : 0, g_cvHideWeapons.BoolValue ? 1 : 0);
    }
    ConfigMenu(client);
  }
  return 0;
}

Action SpeedMenu(int client)
{
  Menu menu = new Menu(MenuHandlerSpeed);
  menu.SetTitle("Velocidad");
  char label[96];
  FormatEx(label, sizeof(label), "132 BPM%s", g_bClientSlow[client] ? "" : " [elegido]");
  menu.AddItem("speed_normal", label);
  FormatEx(label, sizeof(label), "Lento%s", g_bClientSlow[client] ? " [elegido]" : "");
  menu.AddItem("speed_slow", label);
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerSpeed(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) ConfigMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    bool oldSlow = g_bClientSlow[client];
    bool newSlow = StrEqual(info, "speed_slow");
    if (newSlow != oldSlow)
    {
      g_bClientSlow[client] = newSlow;
      ApplyClientDanceSpeed(client);
      MenuLog("Menú cambiado: cliente=%d opción=velocidad lento_anterior=%d lento_nuevo=%d velocidad=%.2f", client, oldSlow ? 1 : 0, newSlow ? 1 : 0, GetClientDanceSpeed(client));
    }
    SpeedMenu(client);
  }
  return 0;
}

char[] GetFollowModeName(int method, bool detailed)
{
  static char name[96];
  if (method == 2) strcopy(name, sizeof(name), detailed ? "Enlazado al jugador (estable)" : "Enlazado al jugador");
  else if (method == 0 || method == 1) strcopy(name, sizeof(name), "Teletransportado (experimental)");
  else if (method == 3) strcopy(name, sizeof(name), "Velocidad (experimental)");
  else strcopy(name, sizeof(name), "Desconocido");
  return name;
}

Action FollowModeMenu(int client)
{
  Menu menu = new Menu(MenuHandlerFollowMode);
  int method = g_cvMoveMethod.IntValue;
  char title[256];
  FormatEx(title, sizeof(title), "Modo de seguimiento (actual: %d - %s)\nCambiar el modo detiene el baile activo.", method, GetFollowModeName(method, true));
  menu.SetTitle(title);
  menu.AddItem("follow_parented", g_cvMoveMethod.IntValue == 2 ? "Enlazado al jugador (estable) [elegido]" : "Enlazado al jugador (estable)");
  menu.AddItem("follow_teleport", (g_cvMoveMethod.IntValue == 0 || g_cvMoveMethod.IntValue == 1) ? "Teletransportado (experimental) [elegido]" : "Teletransportado (experimental)");
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerFollowMode(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) ConfigMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[32];
    menu.GetItem(item, info, sizeof(info));
    int oldMethod = g_cvMoveMethod.IntValue;
    int newMethod = oldMethod;
    if (StrEqual(info, "follow_parented")) newMethod = 2;
    else if (StrEqual(info, "follow_teleport")) newMethod = 0;
    if (newMethod != oldMethod)
    {
      g_cvMoveMethod.IntValue = newMethod;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_move_method anterior=%d nuevo=%d", client, oldMethod, newMethod);
    }
    FollowModeMenu(client);
  }
  return 0;
}

char[] GetCameraModeName(CameraMode mode)
{
  static char name[32];
  if (mode == CameraMode_Near) strcopy(name, sizeof(name), "Cerca (RE4)");
  else if (mode == CameraMode_Medium) strcopy(name, sizeof(name), "Media (GTA V)");
  else if (mode == CameraMode_GameThirdPerson) strcopy(name, sizeof(name), "Juego (3ra persona)");
  else if (mode == CameraMode_GameFirstPerson) strcopy(name, sizeof(name), "Juego (1ra persona)");
  else if (mode == CameraMode_Front) strcopy(name, sizeof(name), "Frontal (mirando atras)");
  else strcopy(name, sizeof(name), "Default");
  return name;
}

char[] GetTiltFixName(int fix)
{
  static char name[96];
  if (fix == 0) strcopy(name, sizeof(name), "Compensación antigua (interpolada)");
  else if (fix == 1) strcopy(name, sizeof(name), "Compensación + salto de frame (recomendado)");
  else if (fix == 2) strcopy(name, sizeof(name), "Attachment del jugador + salto");
  else if (fix == 3) strcopy(name, sizeof(name), "Entidad intermedia + salto");
  else if (fix == 4) strcopy(name, sizeof(name), "No soportado por SourceMod (usa 1)");
  else if (fix == 5) strcopy(name, sizeof(name), "Límite de cámara + salto");
  else strcopy(name, sizeof(name), "Desconocido");
  return name;
}

char[] GetTiltAxisName(int axis)
{
  static char name[32];
  if (axis == 1) strcopy(name, sizeof(name), "Roll");
  else if (axis == 2) strcopy(name, sizeof(name), "Pitch + roll");
  else if (axis == 0) strcopy(name, sizeof(name), "Pitch");
  else strcopy(name, sizeof(name), "Desconocido");
  return name;
}

void FormatPitchScale(char[] buffer, int maxlen)
{
  float value = g_cvPitchCompScale.FloatValue;
  if (value > -1.001 && value < -0.999) strcopy(buffer, maxlen, "-1");
  else if (value > -0.001 && value < 0.001) strcopy(buffer, maxlen, "0");
  else if (value > 0.999 && value < 1.001) strcopy(buffer, maxlen, "1");
  else FormatEx(buffer, maxlen, "%.2f", value);
}

int GetPitchScaleChoice()
{
  float value = g_cvPitchCompScale.FloatValue;
  if (value > -1.001 && value < -0.999) return -1;
  if (value > -0.001 && value < 0.001) return 0;
  if (value > 0.999 && value < 1.001) return 1;
  return 2;
}

Action TiltFixMenu(int client)
{
  Menu menu = new Menu(MenuHandlerTiltFix);
  int current = g_cvTiltFix.IntValue;
  char title[256];
  FormatEx(title, sizeof(title), "Candidato de inclinación (actual: %d - %s)\nCambiar el candidato detiene el baile activo.", current, GetTiltFixName(current));
  menu.SetTitle(title);
  char label[160], info[16];
  for (int fix = 0; fix <= 5; fix++)
  {
    FormatEx(info, sizeof(info), "tilt_%d", fix);
    FormatEx(label, sizeof(label), "%d - %s%s", fix, GetTiltFixName(fix), fix == current ? " [elegido]" : "");
    menu.AddItem(info, label);
  }
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerTiltFix(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) DebugMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    int oldFix = g_cvTiltFix.IntValue;
    int newFix = oldFix;
    if (StrEqual(info, "tilt_0")) newFix = 0;
    else if (StrEqual(info, "tilt_1")) newFix = 1;
    else if (StrEqual(info, "tilt_2")) newFix = 2;
    else if (StrEqual(info, "tilt_3")) newFix = 3;
    else if (StrEqual(info, "tilt_4")) newFix = 4;
    else if (StrEqual(info, "tilt_5")) newFix = 5;
    if (newFix != oldFix)
    {
      g_cvTiltFix.IntValue = newFix;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_tilt_fix anterior=%d nuevo=%d", client, oldFix, newFix);
    }
    TiltFixMenu(client);
  }
  return 0;
}

Action ScaleMenu(int client)
{
  Menu menu = new Menu(MenuHandlerScale);
  char current[32];
  FormatPitchScale(current, sizeof(current));
  char title[128];
  FormatEx(title, sizeof(title), "Escala de compensación (sm_emotes_pitch_comp_scale)\nActual: %s", current);
  menu.SetTitle(title);
  int choice = GetPitchScaleChoice();
  char label[96];
  FormatEx(label, sizeof(label), "-1 (invertida)%s", choice == -1 ? " [elegido]" : "");
  menu.AddItem("scale_-1", label);
  FormatEx(label, sizeof(label), "0 (sin compensación)%s", choice == 0 ? " [elegido]" : "");
  menu.AddItem("scale_0", label);
  FormatEx(label, sizeof(label), "1 (directa)%s", choice == 1 ? " [elegido]" : "");
  menu.AddItem("scale_1", label);
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerScale(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) DebugMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    float oldValue = g_cvPitchCompScale.FloatValue;
    if (StrEqual(info, "scale_-1")) g_cvPitchCompScale.FloatValue = -1.0;
    else if (StrEqual(info, "scale_0")) g_cvPitchCompScale.FloatValue = 0.0;
    else if (StrEqual(info, "scale_1")) g_cvPitchCompScale.FloatValue = 1.0;
    float newValue = g_cvPitchCompScale.FloatValue;
    if (newValue != oldValue)
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_pitch_comp_scale anterior=%.2f nuevo=%.2f", client, oldValue, newValue);
    ScaleMenu(client);
  }
  return 0;
}

Action AxisMenu(int client)
{
  Menu menu = new Menu(MenuHandlerAxis);
  int current = g_cvTiltAxis.IntValue;
  char title[160];
  FormatEx(title, sizeof(title), "Eje de compensación (sm_emotes_tilt_comp_axis)\nActual: %d - %s", current, GetTiltAxisName(current));
  menu.SetTitle(title);
  char label[96];
  FormatEx(label, sizeof(label), "Pitch (cabeceo)%s", current == 0 ? " [elegido]" : "");
  menu.AddItem("axis_0", label);
  FormatEx(label, sizeof(label), "Roll (balanceo)%s", current == 1 ? " [elegido]" : "");
  menu.AddItem("axis_1", label);
  FormatEx(label, sizeof(label), "Pitch + roll%s", current == 2 ? " [elegido]" : "");
  menu.AddItem("axis_2", label);
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerAxis(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) DebugMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    int oldAxis = g_cvTiltAxis.IntValue;
    int newAxis = oldAxis;
    if (StrEqual(info, "axis_0")) newAxis = 0;
    else if (StrEqual(info, "axis_1")) newAxis = 1;
    else if (StrEqual(info, "axis_2")) newAxis = 2;
    if (newAxis != oldAxis)
    {
      g_cvTiltAxis.IntValue = newAxis;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_tilt_comp_axis anterior=%d nuevo=%d", client, oldAxis, newAxis);
    }
    AxisMenu(client);
  }
  return 0;
}

Action CloneModeMenu(int client)
{
  Menu menu = new Menu(MenuHandlerCloneMode);
  int current = g_cvCloneMode.IntValue;
  menu.SetTitle("Modo del clon (sm_emotes_clone_mode)\nCambiar el modo detiene el baile activo.");
  char label[96];
  FormatEx(label, sizeof(label), "0 - Bonemerge (prop_dynamic_override)%s", current == 0 ? " [elegido]" : "");
  menu.AddItem("clone_0", label);
  FormatEx(label, sizeof(label), "1 - Ornamento (SetAttached)%s", current == 1 ? " [elegido]" : "");
  menu.AddItem("clone_1", label);
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerCloneMode(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) DebugMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    int oldMode = g_cvCloneMode.IntValue;
    int newMode = oldMode;
    if (StrEqual(info, "clone_0")) newMode = 0;
    else if (StrEqual(info, "clone_1")) newMode = 1;
    if (newMode != oldMode)
    {
      if (g_bClientDancing[client]) StopEmote(client, "cambio desde el menú: sm_emotes_clone_mode");
      g_cvCloneMode.IntValue = newMode;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_clone_mode anterior=%d nuevo=%d", client, oldMode, newMode);
    }
    CloneModeMenu(client);
  }
  return 0;
}

Action SkeletonRenderModeMenu(int client)
{
  Menu menu = new Menu(MenuHandlerSkeletonRenderMode);
  int current = g_cvSkeletonRenderMode.IntValue;
  menu.SetTitle("Modo de render del esqueleto (sm_emotes_skeleton_render_mode)\nCambiar el modo detiene el baile activo.");
  char label[128];
  FormatEx(label, sizeof(label), "0 - rendermode 10 (oculto)%s", current == 0 ? " [elegido]" : "");
  menu.AddItem("render_0", label);
  FormatEx(label, sizeof(label), "1 - rendermode 1 con alpha 0%s", current == 1 ? " [elegido]" : "");
  menu.AddItem("render_1", label);
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerSkeletonRenderMode(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) DebugMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    int oldMode = g_cvSkeletonRenderMode.IntValue;
    int newMode = oldMode;
    if (StrEqual(info, "render_0")) newMode = 0;
    else if (StrEqual(info, "render_1")) newMode = 1;
    if (newMode != oldMode)
    {
      if (g_bClientDancing[client]) StopEmote(client, "cambio desde el menú: sm_emotes_skeleton_render_mode");
      g_cvSkeletonRenderMode.IntValue = newMode;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_skeleton_render_mode anterior=%d nuevo=%d", client, oldMode, newMode);
    }
    SkeletonRenderModeMenu(client);
  }
  return 0;
}

Action DebugMenu(int client)
{
  Menu menu = new Menu(MenuHandlerDebug);
  menu.SetTitle("Depuración");
  menu.Pagination = 6;
  char label[160], scaleText[32];
  FormatEx(label, sizeof(label), "Registro en archivo (sm_emotes_debug): %s", g_cvDebug.BoolValue ? "Activado" : "Desactivado");
  menu.AddItem("debug", label);
  FormatEx(label, sizeof(label), "Esqueleto visible (sm_emotes_debug_skeleton): %s", g_cvDebugSkeleton.BoolValue ? "Activado" : "Desactivado");
  menu.AddItem("debug_skeleton", label);
  FormatEx(label, sizeof(label), "Candidato de inclinación (sm_emotes_tilt_fix): %d - %s", g_cvTiltFix.IntValue, GetTiltFixName(g_cvTiltFix.IntValue));
  menu.AddItem("tilt_fix", label);
  FormatPitchScale(scaleText, sizeof(scaleText));
  FormatEx(label, sizeof(label), "Escala de compensación (sm_emotes_pitch_comp_scale): %s", scaleText);
  menu.AddItem("pitch_scale", label);
  FormatEx(label, sizeof(label), "Eje de compensación (sm_emotes_tilt_comp_axis): %s", GetTiltAxisName(g_cvTiltAxis.IntValue));
  menu.AddItem("tilt_axis", label);
  FormatEx(label, sizeof(label), "Compensación por velocidad (sm_emotes_velocity_comp): %s", g_cvVelocityComp.BoolValue ? "Activado" : "Desactivado");
  menu.AddItem("velocity_comp", label);
  FormatEx(label, sizeof(label), "netprops cada tick (sm_emotes_netprops_every_tick): %s", g_cvNetPropsEveryTick.BoolValue ? "Activado" : "Desactivado");
  menu.AddItem("netprops_tick", label);
  FormatEx(label, sizeof(label), "Modo del clon (sm_emotes_clone_mode): %s", g_cvCloneMode.IntValue == 1 ? "1 - Ornamento (SetAttached)" : "0 - Bonemerge");
  menu.AddItem("clone_mode", label);
  FormatEx(label, sizeof(label), "Modo de render del esqueleto (sm_emotes_skeleton_render_mode): %s", g_cvSkeletonRenderMode.IntValue == 1 ? "1 - alpha 0" : "0 - rendermode 10");
  menu.AddItem("render_mode", label);
  FormatEx(label, sizeof(label), "Host interp automático (sm_emotes_host_interp_auto): %s", g_cvHostInterpAuto.BoolValue ? "Activado" : "Desactivado");
  menu.AddItem("host_interp", label);
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerDebug(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) ConfigMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[32]; menu.GetItem(item, info, sizeof(info));
    if (StrEqual(info, "tilt_fix")) { TiltFixMenu(client); return 0; }
    else if (StrEqual(info, "pitch_scale")) { ScaleMenu(client); return 0; }
    else if (StrEqual(info, "tilt_axis")) { AxisMenu(client); return 0; }
    else if (StrEqual(info, "clone_mode")) { CloneModeMenu(client); return 0; }
    else if (StrEqual(info, "render_mode")) { SkeletonRenderModeMenu(client); return 0; }
    else if (StrEqual(info, "debug"))
    {
      bool oldVal = g_cvDebug.BoolValue;
      g_cvDebug.BoolValue = !oldVal;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_debug anterior=%d nuevo=%d", client, oldVal ? 1 : 0, g_cvDebug.BoolValue ? 1 : 0);
    }
    else if (StrEqual(info, "debug_skeleton"))
    {
      bool oldVal = g_cvDebugSkeleton.BoolValue;
      if (g_bClientDancing[client]) StopEmote(client, "cambio desde el menú: sm_emotes_debug_skeleton");
      g_cvDebugSkeleton.BoolValue = !oldVal;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_debug_skeleton anterior=%d nuevo=%d", client, oldVal ? 1 : 0, g_cvDebugSkeleton.BoolValue ? 1 : 0);
    }
    else if (StrEqual(info, "velocity_comp"))
    {
      bool oldVal = g_cvVelocityComp.BoolValue;
      g_cvVelocityComp.BoolValue = !oldVal;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_velocity_comp anterior=%d nuevo=%d", client, oldVal ? 1 : 0, g_cvVelocityComp.BoolValue ? 1 : 0);
    }
    else if (StrEqual(info, "netprops_tick"))
    {
      bool oldVal = g_cvNetPropsEveryTick.BoolValue;
      if (g_bClientDancing[client]) StopEmote(client, "cambio desde el menú: sm_emotes_netprops_every_tick");
      g_cvNetPropsEveryTick.BoolValue = !oldVal;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_netprops_every_tick anterior=%d nuevo=%d", client, oldVal ? 1 : 0, g_cvNetPropsEveryTick.BoolValue ? 1 : 0);
    }
    else if (StrEqual(info, "host_interp"))
    {
      bool oldVal = g_cvHostInterpAuto.BoolValue;
      if (g_bClientDancing[client]) StopEmote(client, "cambio desde el menú: sm_emotes_host_interp_auto");
      g_cvHostInterpAuto.BoolValue = !oldVal;
      MenuLog("Menú cambiado: cliente=%d cvar=sm_emotes_host_interp_auto anterior=%d nuevo=%d", client, oldVal ? 1 : 0, g_cvHostInterpAuto.BoolValue ? 1 : 0);
    }
    DebugMenu(client);
  }
  return 0;
}

Action CameraMenu(int client)
{
  Menu menu = new Menu(MenuHandlerCamera);
  menu.SetTitle("Cámara (solo durante el baile)");
  char label[96];
  FormatEx(label, sizeof(label), "Default (SourceMod)%s", g_iCameraMode[client] == CameraMode_Default ? " [elegido]" : "");
  menu.AddItem("default", label);
  FormatEx(label, sizeof(label), "Cerca (RE4)%s", g_iCameraMode[client] == CameraMode_Near ? " [elegido]" : "");
  menu.AddItem("near", label);
  FormatEx(label, sizeof(label), "Media (GTA V)%s", g_iCameraMode[client] == CameraMode_Medium ? " [elegido]" : "");
  menu.AddItem("medium", label);
  FormatEx(label, sizeof(label), "Juego (3ra persona)%s", g_iCameraMode[client] == CameraMode_GameThirdPerson ? " [elegido]" : "");
  menu.AddItem("game_tp", label);
  FormatEx(label, sizeof(label), "Juego (1ra persona)%s", g_iCameraMode[client] == CameraMode_GameFirstPerson ? " [elegido]" : "");
  menu.AddItem("game_fp", label);
  FormatEx(label, sizeof(label), "Frontal (mirando atrás)%s", g_iCameraMode[client] == CameraMode_Front ? " [elegido]" : "");
  menu.AddItem("front", label);
  menu.ExitButton = true;
  menu.ExitBackButton = true;
  menu.Display(client, MENU_TIME_FOREVER);
  return Plugin_Handled;
}

int MenuHandlerCamera(Menu menu, MenuAction action, int client, int item)
{
  if (action == MenuAction_End) delete menu;
  else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) ConfigMenu(client);
  else if (action == MenuAction_Select)
  {
    char info[16]; menu.GetItem(item, info, sizeof(info));
    int oldMode = view_as<int>(g_iCameraMode[client]);
    CameraMode mode = CameraMode_Default;
    if (StrEqual(info, "near")) mode = CameraMode_Near;
    else if (StrEqual(info, "medium")) mode = CameraMode_Medium;
    else if (StrEqual(info, "game_tp")) mode = CameraMode_GameThirdPerson;
    else if (StrEqual(info, "game_fp")) mode = CameraMode_GameFirstPerson;
    else if (StrEqual(info, "front")) mode = CameraMode_Front;
    SetCameraMode(client, mode);
    int newMode = view_as<int>(g_iCameraMode[client]);
    if (newMode != oldMode)
      MenuLog("Menú cambiado: cliente=%d opción=cámara anterior=%d nuevo=%d", client, oldMode, newMode);
    CameraMenu(client);
  }
  return 0;
}

////////////////////////////////////////////////////////////////////////////////////////////
//Comando de admin sm_setemote y sm_doemote/sm_dodance
////////////////////////////////////////////////////////////////////////////////////////////

Action Command_Admin_Emotes(int client, int args)
{
  if (args < 1)
  {
    ReplyToCommand(client, "[SM] Uso: sm_setemotes <#userid|name> [ID del emote]");
    return Plugin_Handled;
  }
  
  char arg[65];
  GetCmdArg(1, arg, sizeof(arg));
  
  int amount=1;
  if (args > 1)
  {
    char arg2[8];
    GetCmdArg(2, arg2, sizeof(arg2));
    StringToIntEx(arg2, amount);
    if ((amount < 1 || amount > sizeof(g_sExpDances)) && amount != 88)
    {
      ReplyToCommand(client, "%t", "INVALID_EMOTE_ID");
      return Plugin_Handled;
    }
  }
  
  char target_name[MAX_TARGET_LENGTH];
  int target_list[MAXPLAYERS], target_count;
  bool tn_is_ml;
  
  if ((target_count = ProcessTargetString(
      arg,
      client,
      target_list,
      MAXPLAYERS,
      COMMAND_FILTER_ALIVE,
      target_name,
      sizeof(target_name),
      tn_is_ml)) <= 0)
  {
    ReplyToTargetError(client, target_count);
    return Plugin_Handled;
  }
  
  
  for (int i = 0; i < target_count; i++)
  {
    PerformEmote(client, target_list[i], amount);
  }	
  
  return Plugin_Handled;
}

public Action Command_Do_Emotes(int client, int args) //sm_doemote/sm_dodance
{
  if (client == 0) client = 1;
  if (!IsValidClient(client)) return Plugin_Handled;
  if (args < 1)
  {
    ReplyToCommand(client, "[T-T] Uso: sm_dodance [ID del emote]");
    ReplyToCommand(client, "[T-T] Uso: sm_doemote [ID del emote]");
    return Plugin_Handled;
  }
  
  int amount=1;
  if (args > 0)
  {
    char arg1[4];
    GetCmdArg(1, arg1, sizeof(arg1));
    StringToIntEx(arg1, amount);
    if ((amount < 1 || amount > sizeof(g_sExpDances)) && amount != 88)
    {
      ReplyToCommand(client, "%t", "INVALID_EMOTE_ID");
      return Plugin_Handled;
    }
  }
  
  PerformEmote(client, client, amount);
  
  return Plugin_Handled;
}

void PerformEmote(int client, int target, int amount)
{
  if (amount == 88)
  {
    CreateEmote(target, "Emote_Gangnam_Style", "none", "Psychic");
    return;
  }

  if (amount < 1 || amount > sizeof(g_sExpDances))
  {
    CPrintToChat(client, "%t", "INVALID_EMOTE_ID");
    return;
  }

  int index = amount - 1;
  CreateEmote(target, g_sExpDances[index][0], g_sExpDances[index][1], g_sExpDances[index][2]);
}

public void OnAdminMenuReady(Handle aTopMenu)
{
  TopMenu topmenu = TopMenu.FromHandle(aTopMenu);

  /* Evita que se llame dos veces */
  if (topmenu == hTopMenu)
  {
    return;
  }
  
  /* Guarda el Handle */
  hTopMenu = topmenu;
  
  /* Busca la categoría "Player Commands" */
  TopMenuObject player_commands = hTopMenu.FindCategory(ADMINMENU_PLAYERCOMMANDS);

  if (player_commands != INVALID_TOPMENUOBJECT)
  {
    hTopMenu.AddItem("sm_setemotes", AdminMenu_Emotes, player_commands, "sm_setemotes", ADMFLAG_SLAY);
  }
}

void AdminMenu_Emotes(TopMenu topmenu, 
            TopMenuAction action,
            TopMenuObject object_id,
            int param,
            char[] buffer,
            int maxlength)
{
  if (action == TopMenuAction_DisplayOption)
  {
    Format(buffer, maxlength, "%T", "EMOTE_PLAYER", param);
  }
  else if (action == TopMenuAction_SelectOption)
  {
    DisplayEmotePlayersMenu(param);
  }
}

void DisplayEmotePlayersMenu(int client)
{
  Menu menu = new Menu(MenuHandler_EmotePlayers);
  
  char title[65];
  Format(title, sizeof(title), "%T:", "EMOTE_PLAYER", client);
  menu.SetTitle(title);
  menu.ExitBackButton = true;
  
  AddTargetsToMenu(menu, client, true, true);
  
  menu.Display(client, MENU_TIME_FOREVER);
}

int MenuHandler_EmotePlayers(Menu menu, MenuAction action, int param1, int param2)
{
  if (action == MenuAction_End)
  {
    delete menu;
  }
  else if (action == MenuAction_Cancel)
  {
    if (param2 == MenuCancel_ExitBack && hTopMenu)
    {
      hTopMenu.Display(param1, TopMenuPosition_LastCategory);
    }
  }
  else if (action == MenuAction_Select)
  {
    char info[32];
    int userid, target;
    
    menu.GetItem(param2, info, sizeof(info));
    userid = StringToInt(info);

    if ((target = GetClientOfUserId(userid)) == 0)
    {
      CPrintToChat(param1, "[SM] %t", "Player no longer available");
    }
    else if (!CanUserTarget(param1, target))
    {
      CPrintToChat(param1, "[SM] %t", "Unable to target");
    }
    else
    {
      g_EmotesTarget[param1] = userid;
      DisplayEmotesAmountMenu(param1);
      return 0;	// Retorna porque pasamos a un menú nuevo y no queremos que se vuelva a dibujar.
    }
    
    /* Vuelve a dibujar el menú si el jugador sigue disponible */
    if (IsClientInGame(param1) && !IsClientInKickQueue(param1))
    {
      DisplayEmotePlayersMenu(param1);
    }
  }
  
  return 0;
}

void DisplayEmotesAmountMenu(int client)
{
  Menu menu = new Menu(MenuHandler_EmotesAmount);
  
  char title[65];
  Format(title, sizeof(title), "%T: %N", "SELECT_EMOTE", client, GetClientOfUserId(g_EmotesTarget[client]));
  menu.SetTitle(title);
  menu.ExitBackButton = true;

  char info[8];
  char label[96];
  for (int i = 0; i < sizeof(g_sExpDances); i++)
  {
    IntToString(i + 1, info, sizeof(info));
    FormatEx(label, sizeof(label), "%d. %s", i + 1, g_sExpDances[i][0]);
    menu.AddItem(info, label);
  }
  menu.AddItem("88", "88. Gangnam Style");
  
  menu.Display(client, MENU_TIME_FOREVER);
}

int MenuHandler_EmotesAmount(Menu menu, MenuAction action, int param1, int param2)
{
  if (action == MenuAction_End)
  {
    delete menu;
  }
  else if (action == MenuAction_Cancel)
  {
    if (param2 == MenuCancel_ExitBack && hTopMenu)
    {
      hTopMenu.Display(param1, TopMenuPosition_LastCategory);
    }
  }
  else if (action == MenuAction_Select)
  {
    char info[32];
    int amount;
    int target;
    
    menu.GetItem(param2, info, sizeof(info));
    amount = StringToInt(info);

    if ((target = GetClientOfUserId(g_EmotesTarget[param1])) == 0)
    {
      CPrintToChat(param1, "[SM] %t", "Player no longer available");
    }
    else if (!CanUserTarget(param1, target))
    {
      CPrintToChat(param1, "[SM] %t", "Unable to target");
    }
    else
    {
      char name[MAX_NAME_LENGTH];
      GetClientName(target, name, sizeof(name));
      
      PerformEmote(param1, target, amount);
    }
    
    /* Vuelve a dibujar el menú si el jugador sigue disponible */
    if (IsClientInGame(param1) && !IsClientInKickQueue(param1))
    {
      DisplayEmotePlayersMenu(param1);
    }
  }
  return 0;
}

stock bool IsValidClient(int client, bool nobots = true)
{
  if (client <= 0 || client > MaxClients || !IsClientConnected(client) || (nobots && IsFakeClient(client)))
  {
    return false;
  }
  return IsClientInGame(client);
}

bool CheckAdminFlags(int client, int iFlag)
{
  int iUserFlags = GetUserFlagBits(client);
  return (iUserFlags & ADMFLAG_ROOT || (iUserFlags & iFlag) == iFlag);
}

int GetEmotePeople()
{
  int count;
  for(int i = 1; i <= MaxClients; i++) {
    if (IsClientInGame(i) && g_bClientDancing[i]) {
      count++;
    }
  }
  return count;
}

/**
* Metodo para verificar si el jugador esta vivo
* @param int client
* @return bool
*/
stock bool bIsPlayerIncapped(int client) {
  return view_as<bool>(GetEntProp(client, Prop_Send, "m_isIncapacitated", 1));
}

// Extras para fnemotes: guardar armas, objeto flotante y camara frontal.
// Se incluye AL FINAL del plugin principal (usa sus variables globales).

#define EXT_MAX_SAVED 8
#define EXT_THROWABLES 3   // indices 0..2 se lanzan; 3 = gascan, 4 = cola
#define EXT_ITEMS 5

static const char g_sExtClass[EXT_ITEMS][] = { "weapon_pipe_bomb", "weapon_molotov", "weapon_vomitjar", "weapon_gascan", "weapon_cola_bottles" };
static const char g_sExtName[EXT_ITEMS][] = { "Pipe bomb", "Molotov", "Bilis", "Lata de gasolina", "Coca-Cola" };
static const char g_sExtModel[EXT_ITEMS][] =
{
  "models/w_models/weapons/w_eq_pipebomb.mdl",
  "models/w_models/weapons/w_eq_molotov.mdl",
  "models/w_models/weapons/w_eq_bile_flask.mdl",
  "models/props_junk/gascan001a.mdl",
  "models/w_models/weapons/w_cola.mdl"
};

enum struct ExtWeapon
{
  char classname[64];
  char melee[64];
  int clip;
  int reserve;
  int upgradeBits;
  int upgradeAmmo;
  int skin;
  bool dual;
  bool active;
}

ExtWeapon g_ExtBox[MAXPLAYERS+1][EXT_MAX_SAVED];
int g_iExtBoxCount[MAXPLAYERS+1];
bool g_bExtSave[MAXPLAYERS+1];
bool g_bExtFloat[MAXPLAYERS+1];
int g_iExtPos[MAXPLAYERS+1];          // 0 arriba, 1 derecha, 2 izquierda
int g_iExtItem[MAXPLAYERS+1];         // 0 = nada; indice + 1
int g_iExtSkin[MAXPLAYERS+1];
int g_iExtProp[MAXPLAYERS+1];
int g_iExtPrevButtons[MAXPLAYERS+1];
int g_iExtSwallow[MAXPLAYERS+1];
int g_iExtPourTarget[MAXPLAYERS+1];
float g_fExtPourStart[MAXPLAYERS+1];
int g_iExtCam[MAXPLAYERS+1];
ConVar g_cvExtFrontDist;
ConVar g_cvExtPourTime;

void Extras_OnPluginStart()
{
  g_cvExtFrontDist = CreateConVar("sm_emotes_camera_front_dist", "110", "Distancia de la cámara frontal.", _, true, 40.0, true, 400.0);
  g_cvExtPourTime = CreateConVar("sm_emotes_pour_time", "2.0", "Segundos manteniendo E para echar la lata.", _, true, 0.1, true, 10.0);
  for (int i = 1; i <= MaxClients; i++) OnClientConnected(i);
}

public void OnClientConnected(int client)
{
  g_bExtSave[client] = true;
  g_bExtFloat[client] = false;
  g_iExtPos[client] = 0;
  g_iExtItem[client] = 0;
  g_iExtBoxCount[client] = 0;
  g_iExtProp[client] = 0;
  g_iExtCam[client] = 0;
  g_iExtSwallow[client] = 0;
  g_fExtPourStart[client] = 0.0;
}

void Extras_OnMapStart()
{
  for (int i = 0; i < EXT_ITEMS; i++) PrecacheModel(g_sExtModel[i], true);
}

// ------------------------------------------------------------------ Caja de armas

void Extras_SaveWeapons(int client)
{
  g_iExtBoxCount[client] = 0;
  if (!g_bExtSave[client]) return;

  int active = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
  int size = GetEntPropArraySize(client, Prop_Send, "m_hMyWeapons");
  for (int slot = 0; slot < size && g_iExtBoxCount[client] < EXT_MAX_SAVED; slot++)
  {
    int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", slot);
    if (weapon <= 0 || !IsValidEntity(weapon)) continue;

    ExtWeapon w;
    GetEntityClassname(weapon, w.classname, sizeof(w.classname));
    w.active = (weapon == active);
    w.clip = HasEntProp(weapon, Prop_Send, "m_iClip1") ? GetEntProp(weapon, Prop_Send, "m_iClip1") : -1;
    int ammoType = HasEntProp(weapon, Prop_Send, "m_iPrimaryAmmoType") ? GetEntProp(weapon, Prop_Send, "m_iPrimaryAmmoType") : -1;
    w.reserve = ammoType >= 0 ? GetEntProp(client, Prop_Send, "m_iAmmo", _, ammoType) : -1;
    w.upgradeBits = HasEntProp(weapon, Prop_Send, "m_upgradeBitVec") ? GetEntProp(weapon, Prop_Send, "m_upgradeBitVec") : 0;
    w.upgradeAmmo = HasEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded") ? GetEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded") : 0;
    w.skin = HasEntProp(weapon, Prop_Send, "m_nSkin") ? GetEntProp(weapon, Prop_Send, "m_nSkin") : 0;
    w.dual = HasEntProp(weapon, Prop_Send, "m_isDualWielding") && GetEntProp(weapon, Prop_Send, "m_isDualWielding") != 0;
    w.melee[0] = '\0';
    if (StrEqual(w.classname, "weapon_melee"))
      GetEntPropString(weapon, Prop_Data, "m_strMapSetScriptName", w.melee, sizeof(w.melee));

    g_ExtBox[client][g_iExtBoxCount[client]++] = w;
    RemovePlayerItem(client, weapon);
    AcceptEntityInput(weapon, "Kill");
  }
}

int Ext_CreateWeapon(const char[] classname, const char[] melee, const float pos[3])
{
  int ent = CreateEntityByName(classname);
  if (ent == -1) return -1;
  if (melee[0] != '\0') DispatchKeyValue(ent, "melee_script_name", melee);
  DispatchSpawn(ent);
  TeleportEntity(ent, pos, NULL_VECTOR, NULL_VECTOR);
  return ent;
}

// toPlayer = false: las armas quedan en el suelo (muerte, desconexion, cambio de equipo)
void Ext_RestoreBox(int client, bool toPlayer)
{
  float pos[3];
  GetClientAbsOrigin(client, pos);
  pos[2] += 20.0;
  char activeClass[64];

  for (int i = 0; i < g_iExtBoxCount[client]; i++)
  {
    ExtWeapon w;
    w = g_ExtBox[client][i];
    int ent = Ext_CreateWeapon(w.classname, w.melee, pos);
    if (ent == -1) continue;
    if (w.clip >= 0 && HasEntProp(ent, Prop_Send, "m_iClip1")) SetEntProp(ent, Prop_Send, "m_iClip1", w.clip);
    if (HasEntProp(ent, Prop_Send, "m_upgradeBitVec")) SetEntProp(ent, Prop_Send, "m_upgradeBitVec", w.upgradeBits);
    if (HasEntProp(ent, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded")) SetEntProp(ent, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded", w.upgradeAmmo);
    if (HasEntProp(ent, Prop_Send, "m_nSkin")) SetEntProp(ent, Prop_Send, "m_nSkin", w.skin);
    if (!toPlayer) continue;

    EquipPlayerWeapon(client, ent);
    if (w.dual)
    {
      GivePlayerItem(client, "weapon_pistol");
      int pistol = GetPlayerWeaponSlot(client, 1);
      if (pistol != -1 && w.clip >= 0) SetEntProp(pistol, Prop_Send, "m_iClip1", w.clip);
    }
    if (w.reserve >= 0 && HasEntProp(ent, Prop_Send, "m_iPrimaryAmmoType"))
    {
      int ammoType = GetEntProp(ent, Prop_Send, "m_iPrimaryAmmoType");
      if (ammoType >= 0) SetEntProp(client, Prop_Send, "m_iAmmo", w.reserve, _, ammoType);
    }
    if (w.active) strcopy(activeClass, sizeof(activeClass), w.classname);
  }
  g_iExtBoxCount[client] = 0;
  if (toPlayer && activeClass[0] != '\0') FakeClientCommand(client, "use %s", activeClass);
}

// ------------------------------------------------------------------ Objeto flotante

void Ext_KillRef(int &ref)
{
  if (ref != 0)
  {
    int ent = EntRefToEntIndex(ref);
    if (ent != INVALID_ENT_REFERENCE) AcceptEntityInput(ent, "Kill");
  }
  ref = 0;
}

void Ext_ClearItem(int client)
{
  Ext_CancelPour(client);
  Ext_KillRef(g_iExtProp[client]);
  g_iExtItem[client] = 0;
}

void Ext_DropItem(int client)
{
  if (!g_iExtItem[client]) return;
  float pos[3];
  GetClientAbsOrigin(client, pos);
  pos[2] += 30.0;
  int ent = Ext_CreateWeapon(g_sExtClass[g_iExtItem[client] - 1], "", pos);
  if (ent != -1 && HasEntProp(ent, Prop_Send, "m_nSkin")) SetEntProp(ent, Prop_Send, "m_nSkin", g_iExtSkin[client]);
  Ext_ClearItem(client);
}

void Ext_GiveItem(int client)
{
  if (!g_iExtItem[client]) return;
  int idx = g_iExtItem[client] - 1;
  // Si ya tiene otra granada (la de la caja), esa cae al suelo
  if (idx < EXT_THROWABLES)
  {
    int old = GetPlayerWeaponSlot(client, 2);
    if (old != -1) SDKHooks_DropWeapon(client, old);
  }
  int ent = GivePlayerItem(client, g_sExtClass[idx]);
  if (ent != -1 && HasEntProp(ent, Prop_Send, "m_nSkin")) SetEntProp(ent, Prop_Send, "m_nSkin", g_iExtSkin[client]);
  Ext_ClearItem(client);
}

void Extras_OnStop(int client, const char[] reason)
{
  Ext_CancelPour(client);
  g_iExtSwallow[client] = 0;
  if (!IsClientInGame(client) || StrEqual(reason, "inicio de ronda"))
  {
    g_iExtBoxCount[client] = 0;
    Ext_ClearItem(client);
    return;
  }
  bool toPlayer = GetClientTeam(client) == 2 && IsPlayerAlive(client)
    && !StrEqual(reason, "muerte del jugador")
    && !StrEqual(reason, "cambio de equipo del jugador")
    && !StrEqual(reason, "desconexión o reinicio del cliente");

  Ext_RestoreBox(client, toPlayer);
  if (StrEqual(reason, "reemplazado por otro emote")) return; // el objeto sigue flotando
  if (toPlayer) Ext_GiveItem(client);
  else Ext_DropItem(client);
}

int Ext_ItemFromModel(const char[] model)
{
  for (int i = 0; i < EXT_ITEMS; i++)
    if (StrEqual(model, g_sExtModel[i], false)) return i;
  return -1;
}

void Ext_TryPickup(int client)
{
  float me[3], pos[3];
  GetClientAbsOrigin(client, me);
  int best = -1, bestIdx = -1;
  float bestDist = 110.0;
  char cls[64], model[PLATFORM_MAX_PATH];

  int max = GetMaxEntities();
  for (int ent = MaxClients + 1; ent < max; ent++)
  {
    if (!IsValidEntity(ent)) continue;
    GetEntityClassname(ent, cls, sizeof(cls));
    if (strncmp(cls, "weapon_", 7) != 0 || StrEqual(cls, "weapon_scavenge_item_spawn")) continue;
    if (!HasEntProp(ent, Prop_Data, "m_ModelName")) continue;
    if (HasEntProp(ent, Prop_Data, "m_hOwnerEntity") && GetEntPropEnt(ent, Prop_Data, "m_hOwnerEntity") > 0) continue;
    GetEntPropString(ent, Prop_Data, "m_ModelName", model, sizeof(model));
    int idx = Ext_ItemFromModel(model);
    if (idx == -1) continue;
    GetEntPropVector(ent, Prop_Data, "m_vecAbsOrigin", pos);
    float dist = GetVectorDistance(me, pos);
    if (dist < bestDist) { best = ent; bestIdx = idx; bestDist = dist; }
  }
  if (best == -1) return;

  g_iExtSkin[client] = HasEntProp(best, Prop_Send, "m_nSkin") ? GetEntProp(best, Prop_Send, "m_nSkin") : 0;
  GetEntityClassname(best, cls, sizeof(cls));
  if (StrContains(cls, "_spawn") != -1 && HasEntProp(best, Prop_Data, "m_itemCount"))
  {
    bool infinite = (GetEntProp(best, Prop_Data, "m_spawnflags") & 8) != 0;
    int count = GetEntProp(best, Prop_Data, "m_itemCount");
    if (!infinite)
    {
      if (count > 1) SetEntProp(best, Prop_Data, "m_itemCount", count - 1);
      else AcceptEntityInput(best, "Kill");
    }
  }
  else AcceptEntityInput(best, "Kill");

  int prop = CreateEntityByName("prop_dynamic_override");
  if (prop != -1)
  {
    DispatchKeyValue(prop, "model", g_sExtModel[bestIdx]);
    DispatchKeyValue(prop, "solid", "0");
    DispatchSpawn(prop);
    SetEntProp(prop, Prop_Send, "m_nSkin", g_iExtSkin[client]);
    g_iExtProp[client] = EntIndexToEntRef(prop);
  }
  g_iExtItem[client] = bestIdx + 1;
  PrintHintText(client, "%s: %s", g_sExtName[bestIdx], bestIdx < EXT_THROWABLES ? "clic izquierdo para lanzar" : "mantén E en el objetivo / clic para soltar");
}

void Ext_Throw(int client)
{
  int idx = g_iExtItem[client] - 1;
  if (!LibraryExists("left4dhooks"))
  {
    PrintHintText(client, "Falta Left4DHooks: se detiene el baile para lanzar.");
    StopEmote(client, "lanzamiento de extras"); // devuelve el objeto a la mano
    return;
  }
  float pos[3], ang[3], fwd[3], vel[3], rot[3];
  GetClientEyePosition(client, pos);
  GetClientEyeAngles(client, ang);
  GetAngleVectors(ang, fwd, NULL_VECTOR, NULL_VECTOR);
  for (int i = 0; i < 3; i++) { pos[i] += fwd[i] * 20.0; vel[i] = fwd[i] * 700.0; }
  vel[2] += 120.0;
  rot[0] = 600.0;

  if (idx == 0) L4D_PipeBombPrj(client, pos, ang, true, vel, rot);
  else if (idx == 1) L4D_MolotovPrj(client, pos, ang, vel, rot);
  else L4D2_VomitJarPrj(client, pos, ang, vel, rot);
  Ext_ClearItem(client);
}

int Ext_FindPourTarget(int client)
{
  float me[3], pos[3];
  GetClientAbsOrigin(client, me);
  int ent = -1;
  while ((ent = FindEntityByClassname(ent, "point_prop_use_target")) != -1)
  {
    if (HasEntProp(ent, Prop_Data, "m_bDisabled") && GetEntProp(ent, Prop_Data, "m_bDisabled")) continue;
    GetEntPropVector(ent, Prop_Data, "m_vecAbsOrigin", pos);
    if (GetVectorDistance(me, pos) <= 110.0) return ent;
  }
  return -1;
}

void Ext_Progress(int client, float start, float duration)
{
  if (!HasEntProp(client, Prop_Send, "m_flProgressBarStartTime")) return;
  SetEntPropFloat(client, Prop_Send, "m_flProgressBarStartTime", start);
  SetEntPropFloat(client, Prop_Send, "m_flProgressBarDuration", duration);
}

void Ext_CancelPour(int client)
{
  if (g_fExtPourStart[client] <= 0.0) return;
  g_fExtPourStart[client] = 0.0;
  int target = EntRefToEntIndex(g_iExtPourTarget[client]);
  if (target != INVALID_ENT_REFERENCE) FireEntityOutput(target, "OnUseCancelled", client);
  if (IsClientInGame(client)) Ext_Progress(client, 0.0, 0.0);
}

void Ext_Pour(int client, bool holding)
{
  int target = Ext_FindPourTarget(client);
  if (!holding || target == -1) { Ext_CancelPour(client); return; }

  float duration = g_cvExtPourTime.FloatValue;
  if (g_fExtPourStart[client] <= 0.0)
  {
    g_fExtPourStart[client] = GetGameTime();
    g_iExtPourTarget[client] = EntIndexToEntRef(target);
    FireEntityOutput(target, "OnUseStarted", client);
    Ext_Progress(client, GetGameTime(), duration);
  }
  else if (GetGameTime() - g_fExtPourStart[client] >= duration)
  {
    g_fExtPourStart[client] = 0.0;
    Ext_Progress(client, 0.0, 0.0);
    FireEntityOutput(target, "OnUseFinished", client); // el mapa cuenta la lata
    Ext_ClearItem(client);
  }
}

// Devuelve true si modifico los botones.
bool Extras_RunCmd(int client, int &buttons)
{
  int raw = buttons;
  int pressed = raw & ~g_iExtPrevButtons[client];
  g_iExtPrevButtons[client] = raw;
  g_iExtSwallow[client] &= raw;      // se libera al soltar el boton
  if (!g_bExtFloat[client]) return false;

  // Con la opcion activa, E nunca corta el baile
  buttons &= ~(IN_USE | g_iExtSwallow[client]);

  int idx = g_iExtItem[client] - 1;
  if (idx < 0)
  {
    if (pressed & IN_USE) Ext_TryPickup(client);
  }
  else
  {
    if (idx >= EXT_THROWABLES) Ext_Pour(client, (raw & IN_USE) != 0);
    if ((pressed & IN_ATTACK) && g_iExtItem[client])
    {
      g_iExtSwallow[client] |= IN_ATTACK;
      buttons &= ~IN_ATTACK;
      if (idx < EXT_THROWABLES) Ext_Throw(client);
      else Ext_DropItem(client);
    }
  }
  return buttons != raw;
}

// ------------------------------------------------------------------ Camara frontal

bool Ext_TraceWorld(int entity, int mask, any data)
{
  return entity > MaxClients && entity != data;
}

void Ext_MoveCam(int client, int cam)
{
  float eye[3], ang[3], fwd[3], pos[3], camAng[3];
  GetClientEyePosition(client, eye);
  GetClientEyeAngles(client, ang);
  ang[0] = 0.0;
  GetAngleVectors(ang, fwd, NULL_VECTOR, NULL_VECTOR);
  float dist = g_cvExtFrontDist.FloatValue;
  for (int i = 0; i < 3; i++) pos[i] = eye[i] + fwd[i] * dist;

  Handle trace = TR_TraceRayFilterEx(eye, pos, MASK_SOLID, RayType_EndPoint, Ext_TraceWorld, cam);
  if (TR_DidHit(trace))
  {
    TR_GetEndPosition(pos, trace);
    for (int i = 0; i < 3; i++) pos[i] -= fwd[i] * 8.0;
  }
  delete trace;

  camAng[0] = 8.0;
  camAng[1] = ang[1] + 180.0;
  pos[2] += 5.0;
  TeleportEntity(cam, pos, camAng, NULL_VECTOR);
}

void Extras_UpdateCam(int client)
{
  if (IsFakeClient(client)) return;
  if (g_iCameraMode[client] != CameraMode_Front) { Extras_DestroyCam(client); return; }

  int cam = g_iExtCam[client] ? EntRefToEntIndex(g_iExtCam[client]) : INVALID_ENT_REFERENCE;
  if (cam == INVALID_ENT_REFERENCE)
  {
    cam = CreateEntityByName("prop_dynamic_override");
    if (cam == -1) return;
    DispatchKeyValue(cam, "model", g_sExtModel[0]);
    DispatchKeyValue(cam, "solid", "0");
    DispatchSpawn(cam);
    SetEntityRenderMode(cam, RENDER_TRANSCOLOR);
    SetEntityRenderColor(cam, 0, 0, 0, 0);
    g_iExtCam[client] = EntIndexToEntRef(cam);
  }
  Ext_MoveCam(client, cam);
  SetClientViewEntity(client, cam);
}

void Extras_DestroyCam(int client)
{
  if (!g_iExtCam[client]) return;
  if (IsClientInGame(client)) SetClientViewEntity(client, client);
  Ext_KillRef(g_iExtCam[client]);
}

// Se llama cada frame mientras el jugador baila
void Extras_Think(int client)
{
  if (g_iExtCam[client])
  {
    int cam = EntRefToEntIndex(g_iExtCam[client]);
    if (cam != INVALID_ENT_REFERENCE) Ext_MoveCam(client, cam);
  }
  if (!g_iExtItem[client]) return;
  int prop = EntRefToEntIndex(g_iExtProp[client]);
  if (prop == INVALID_ENT_REFERENCE) return;

  float pos[3], ang[3], right[3];
  GetClientAbsOrigin(client, pos);
  GetClientEyeAngles(client, ang);
  ang[0] = 0.0;
  GetAngleVectors(ang, NULL_VECTOR, right, NULL_VECTOR);
  float side = g_iExtPos[client] == 1 ? 28.0 : (g_iExtPos[client] == 2 ? -28.0 : 0.0);
  pos[0] += right[0] * side;
  pos[1] += right[1] * side;
  pos[2] += (g_iExtPos[client] == 0 ? 88.0 : 72.0) + Sine(GetGameTime() * 3.0) * 3.0;
  ang[1] = float(RoundToFloor(GetGameTime() * 90.0) % 360);
  TeleportEntity(prop, pos, ang, NULL_VECTOR);
}

// ------------------------------------------------------------------ Menu

void Extras_AddConfigItems(Menu menu, int client)
{
  static const char positions[][] = { "Arriba", "Arriba derecha", "Arriba izquierda" };
  char label[96];
  FormatEx(label, sizeof(label), "Objeto flotante: %s", g_bExtFloat[client] ? "Activado" : "Desactivado");
  menu.AddItem("ext_float", label);
  FormatEx(label, sizeof(label), "Posición del objeto: %s", positions[g_iExtPos[client]]);
  menu.AddItem("ext_pos", label);
  FormatEx(label, sizeof(label), "Guardar armas: %s", g_bExtSave[client] ? "Activado" : "Desactivado");
  menu.AddItem("ext_save", label);
}

bool Extras_HandleConfig(int client, const char[] info)
{
  if (StrEqual(info, "ext_float"))
  {
    g_bExtFloat[client] = !g_bExtFloat[client];
    if (!g_bExtFloat[client]) Ext_DropItem(client);
  }
  else if (StrEqual(info, "ext_pos")) g_iExtPos[client] = (g_iExtPos[client] + 1) % 3;
  else if (StrEqual(info, "ext_save"))
  {
    // Se aplica en el siguiente baile: lo ya guardado se devuelve igual
    g_bExtSave[client] = !g_bExtSave[client];
  }
  else return false;
  return true;
}
