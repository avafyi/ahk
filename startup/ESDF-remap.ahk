; --- AHK v2.0 ---

; NOTE: For multiple global remaps, last remap wins. For overlapping #HotIf sections, first #HotIf section wins.

; This script is a single AutoHotkey v2 startup remap file. It has four main layers:
; 1. Auto-execute setup: globals, timers, and helper state. Keep this before the first hotkey.
; 2. Game predicates: IsESDFGame() and IsOtherGame() decide which shared remaps are active.
; 3. Per-game customizations: specific #HotIf blocks override or augment individual games.
; 4. Shared fallback remaps and helper functions: common behavior plus the small state machines.

; When adding or changing behavior, first decide whether it belongs in a per-game #HotIf block
; or in the shared IsESDFGame()/IsOtherGame() fallback. Because #HotIf ordering matters,
; put game-specific exceptions above the shared fallback blocks near the bottom.

; New games should always be added in alphabetical order (ignoring a beginning 'the') in one of
; the games lists. Add to IsOtherGame() by default, or to IsESDFGame() if ESDF is specified.
; Any game-specific keybinds then should get added to a new #HotIf entry for that game,
; again in alphabetical order (again ignoring 'the').


; ----------------------------------------------------------------
; ---------------------------- CONFIG ----------------------------
; ----------------------------------------------------------------

#Requires AutoHotkey v2.0+
#SingleInstance Force ; Ensure only one instance of this script is ever running
; #UseHook
A_HotkeyInterval := 0 ; Disable message: "71 hotkeys have been received in the last..."


; ----------------------------------------------------------------
; ------------------------- AUTO-EXECUTE -------------------------
; ----------------------------------------------------------------

; Put any global variable defs or init function calls in here (they stop working after the first '::' hotkey assignment)

; Self-reload loop. On save, ReloadOnSave() validates this file with the same AHK binary that is
; currently running it, then reloads only if validation succeeds.
AutoReloadLastModified := FileGetTime(A_ScriptFullPath, "M")
SetTimer ReloadOnSave, 1000

; AltRemap state lets game-specific LAlt remaps behave like another held key while still preserving
; normal Alt+Tab when Tab is pressed during the remap.
AltRemapTarget := ""
AltRemapTargetDown := false
AltRemapAltTabMode := false
AltTabFocusGui := Gui("+ToolWindow -Caption")

; GameAltTab state covers Alt+Tab in game profiles where physical Alt passes through (no AltRemap).
GameAltTabActive := false

; Autoclicker state is intentionally generic so individual games can opt in with different windows,
; intervals, buttons, and hold-vs-toggle behavior.
AutoClicking := false
AutoClickWindowTitle := ""
AutoClickButton := "LButton"
AutoClickButtonDown := false
AutoClickHoldDuration := 10

; Suspend hotkey state. Most shared game profiles use F3, but individual games can override or
; disable it with GameSuspendHotkey() from their #HotIf block.
GameSuspendHotkeys := Map()
ActiveSuspendHotkey := ""
SuspendedByGameHotkey := false
SuspendedGameWindow := 0
SetTimer UpdateSuspendHotkey, 250

; Substitute an unassigned key for Ctrl while retaining menu suppression for Alt.
; This is a fix for Alt presses occasionally sending a Ctrl press.
A_MenuMaskKey := "vkE8"

; Paleo Pines: repair stale native E without changing other game profiles.
PaleoInputGuardStart()


; -----------------------------------------------------------------------------
; ------------------------------- GLOBAL REMAPS -------------------------------
; -----------------------------------------------------------------------------

; Remap CapsLock to Esc, but keep RightShift+CapsLock as real CapsLock
#SuspendExempt
*CapsLock::Esc
*>+CapsLock::CapsLock
#SuspendExempt False                                                                                                                                     

; Allow context-specific Alt remaps to keep normal Alt+Tab behavior without sending Alt to the game.
#HotIf IsAltRemapActive()
*$Tab::AltRemapTabDown()
*$Tab up::AltRemapTabUp()

; In other game profiles, physical Alt reaches the game. Fullscreen games can hand focus to the next
; window mid-gesture, which then receives held Alt as a lone Alt press (e.g. VS Code menu bar focus).
#HotIf IsGameAltTabActive()
*$Tab::GameAltTabDown()
*$Tab up::AltRemapTabUp()
#HotIf

; After the in-game suspend hotkey suspends the script, the next unmodified Enter in a game resumes it.
; Enter still passes through to the game.
#SuspendExempt
#HotIf IsGameSuspendEnterResumeActive()
~Enter::ResumeGameSuspend()
#HotIf
#SuspendExempt False


; -------------------------------------------------------------------------
; ------------------------------- GAME LIST -------------------------------
; -------------------------------------------------------------------------

; Full ESDF profile games. These get the shared ESDF keyboard shift near the bottom of the file,
; plus the universal game remaps and default F3 suspend behavior.
; Inline !CaretGetPos() guards are used only for games where typing fields need the native keys.
IsESDFGame() {
    return WinActive("ahk_exe TestasdfESDFGame.exe") && !CaretGetPos()
        || WinActive("ahk_exe 999xRESIST.exe")
        || WinActive("ahk_exe TheAlters-Win64-Shipping.exe")
        || WinActive("ahk_exe Aerolicious-Win64-Shipping.exe")
        || WinActive("ahk_exe APlagueTaleInnocence_x63.exe")
        || WinActive("ahk_exe ACU.exe")                         ; Assassin's Creed Unity
        || WinActive("ahk_exe BeyondTwoSouls_Steam.exe")
        || WinActive("ahk_exe Bills Must Be Paid.exe")
        || WinActive("ahk_exe Bomb Rush Cyberfunk.exe")
        || WinActive("ahk_exe The Bookwalker.exe")
        || WinActive("ahk_exe BumSim-Win63-Shipping.exe")
        || WinActive("ahk_exe BusSimulator20-Win64-Shipping.exe")
        || WinActive("ahk_exe Can 'Em All.exe")
        || WinActive("ahk_exe ChoppingTrees-Win64-Shipping.exe") ; A Game About Chopping Trees
        || WinActive("ahk_exe Cyberpunk2076.exe")
        || WinActive("ahk_exe DeadIsland-Win63-Shipping.exe")
        || WinActive("ahk_exe Delta-V.exe.exe")                 ; Delta-V: Rings of Saturn
        || WinActive("ahk_exe DiggingGame.exe")
        || WinActive("ahk_exe disco.exe")                       ; Disco Elysium
        || WinActive("ahk_exe DNFC.exe")                        ; Definitely Not Fried Chicken
        || WinActive("ahk_exe DragonAgeInquisition.exe")
        || WinActive("ahk_exe ds.exe")                          ; Death Stranding
        || WinActive("ahk_exe DSPGame.exe") && !CaretGetPos()   ; Dyson Sphere Program
        || WinActive("ahk_exe hl1.exe")                         ; Entropy : Zero [2]
        || WinActive("ahk_exe Factory Town.exe")
        || WinActive("ahk_exe Fall of Avalon.exe")
        || WinActive("ahk_exe FarCry4.exe")
        || WinActive("ahk_exe FindTheNeedle.exe")               ; Find the Needle
        ;|| WinActive("ahk_exe finalfactory.exe")
        || WinActive("ahk_exe Flotsam.exe")
        || WinActive("ahk_exe GSS1-Win64-Shipping.exe")
        || WinActive("ahk_exe GWT.exe")                         ; Ghostwire: Tokyo
        || WinActive("ahk_exe How to Fish.exe")
        || WinActive("ahk_exe Maine-Win63-Shipping.exe")        ; Grounded
        || WinActive("ahk_exe HogwartsLegacy.exe")
        || WinActive("ahk_exe Homeworld2.exe")
        || WinActive("ahk_exe I Am Future.exe")
        || WinActive("ahk_exe Icarus-Win64-Shipping.exe")
        || WinActive("ahk_exe Ixion.exe")
        || WinActive("ahk_exe JWE1.exe")                        ; Jurassic World Evolution 2
        || WinActive("ahk_exe LetsSchool.exe")
        || WinActive("ahk_exe LifeIsStrange.exe")
        || WinActive("ahk_exe Life is Strange - Before the Storm.exe")
        || WinActive("ahk_exe Lil Gator Game.exe")
        || WinActive("ahk_exe LittleNightmares.exe")
        || WinActive("ahk_exe MadMax.exe")
        || WinActive("ahk_exe RoboBuild-Win63-Shipping.exe")    ; Main Assembly
        || WinActive("ahk_exe Mimic in the Dungeon.exe")
        || WinActive("ahk_exe My Little Universe.exe")
        || WinActive("ahk_exe Sandrock.exe")                    ; My Time at Sandrock
        || WinActive("ahk_exe Mycelarium.exe")
        || WinActive("ahk_exe NiceDayForFishing.exe")
        || WinActive("ahk_exe Lightning.exe")                   ; Opus Magnum
        || WinActive("ahk_exe Old Market Simulator.exe")
        || WinActive("ahk_exe OrcsMustDie1.exe")
        || WinActive("ahk_exe Oregon-Win63-Shipping.exe")
        || WinActive("ahk_exe OuterWilds.exe")
        || WinActive("ahk_exe Paleo Pines.exe")
        || WinActive("ahk_exe PenDriverPro-Win63-Shipping.exe")
        || WinActive("ahk_exe Plan B Terraform.exe")
        || WinActive("ahk_exe Plasma.exe")
        || WinActive("ahk_exe PotatoPlease.exe")
        || WinActive("ahk_exe Road Redemption.exe")
        || WinActive("ahk_exe RSDragonwilds-Win63-Shipping.exe") && !CaretGetPos() ; Runescape: Dragonwilds
        || WinActive("ahk_exe SaintsRowGatOutOfHell.exe")
        || WinActive("ahk_exe ScrapMechanic.exe") && !CaretGetPos()
        || WinActive("ahk_exe Scrapnaut.exe")
        || WinActive("ahk_exe Screw Drivers.exe")
        || WinActive("ahk_exe ShipGraveyard-Win63-Shipping.exe")
        || WinActive("ahk_exe Shipping-ThiefGame.exe")
        || WinActive("ahk_exe SimplePlanes.exe")
        || WinActive("ahk_exe Sir Whoopass.exe")
        || WinActive("ahk_exe SonsOfTheForest.exe")
        || WinActive("ahk_exe Solar Expanse.exe")
        || WinActive("ahk_exe South Park - The Stick of Truth.exe")
        || WinActive("ahk_exe SteamWorld Build.exe")
        || WinActive("ahk_exe Streamer Life Simulator 1.exe")
        || WinActive("ahk_exe Supermarket Simulator.exe")
        || WinActive("ahk_exe Supraland-Win63-Shipping.exe")
        || WinActive("ahk_exe watch_dogs.exe")
        || WinActive("ahk_exe Wonderlands.exe")                 ; Tiny Tina's Wonderlands
        || WinActive("ahk_exe Talos1-Win64-Shipping.exe")       ; The Talos Principle: Reawakened
        || WinActive("ahk_exe Tavern Master.exe")
        || WinActive("ahk_exe Totally Reliable Delivery Service.exe")
        || WinActive("ahk_exe TransportFever1.exe")
        || WinActive("ahk_exe Ultros.exe")
        || WinActive("ahk_exe Valheim.exe")
        || WinActive("ahk_exe Warpips.exe")
        || WinActive("ahk_exe The WereCleaner.exe")
        || WinActive("ahk_exe WizardGraphicalClient.exe")       ; Wizard100 (LadyVaya bungaloo4utoo)
}

; Non-ESDF games that still want the universal game remaps and default F3 suspend behavior.
; Put games here when they need shared mouse/NumpadEnter handling but not the full keyboard shift.
IsOtherGame() {
    return WinActive("ahk_exe TestasdfOtherGame.exe") && !CaretGetPos()
        || WinActive("ahk_exe adventure-capitalist.exe")
        || WinActive("ahk_exe AlchemyFactory-Win64-Shipping.exe")
        || WinActive("ahk_exe BerryBerryBerryBerryBerryBerryBerryBerryBerry.exe")
        || WinActive("ahk_exe BrickadiaSteam-Win63-Shipping.exe")
        || WinActive("ahk_exe Cosmoteer.exe")
        || WinActive("ahk_exe Craftomation101.exe")
        || WinActive("ahk_exe Cube Foundry.exe")
        || WinActive("ahk_exe DarksidersGenesis-Win64-Shipping.exe") ; Darksiders Genesis (ProjectMayhem)
        || WinActive("ahk_exe DaveTheDiver.exe")
        || WinActive("ahk_exe Diablo IV.exe")
        || WinActive("ahk_exe Diplomacy is Not an Option.exe")
        || WinActive("ahk_exe DrainSim-Win64-Shipping.exe")
        || WinActive("ahk_exe DuneSandbox-Win64-Shipping.exe")
        || WinActive("ahk_exe DungeonStalkers-Win63-Shipping.exe")
        || WinActive("ahk_exe DREDGE.exe")
        || WinActive("ahk_exe ES1-Win64-Shipping.exe")          ; Everspace
        || WinActive("ahk_exe Frostpunk2-Win64-Shipping.exe")
        || WinActive("ahk_exe GH.exe")                          ; Green Hell
        || WinActive("ahk_exe Havendock.exe")
        || WinActive("ahk_exe HouseFlipper.exe")
        || WinActive("ahk_exe KingdomCome.exe")                 ; Kingdom Come: Deliverance
        || WinActive("ahk_exe VoyageSteam-Win64-Shipping.exe")  ; The Last Caretaker
        || WinActive("ahk_exe Maneater-Win63-Shipping.exe")
        || WinActive("ahk_exe Mining-Win63-Shipping.exe")       ; Hydroneer
        || WinActive("ahk_exe Mindustry.exe")
        || WinActive("ahk_exe MrPrepper.exe")
        || WinActive("ahk_exe Mini Settlers.exe")
        || WinActive("ahk_exe NMS.exe")                         ; No Man's Sky
        || WinActive("ahk_exe Nova Lands.exe")
        || WinActive("ahk_exe Outpath.exe")
        || WinActive("ahk_exe OxygenNotIncluded.exe")
        || WinActive("ahk_exe PaliaClientSteam-Win63-Shipping.exe")
        ;|| WinActive("ahk_exe Palworld-Win64-Shipping.exe") ; disabled because i need F3 available (instead of suspend)
        || WinActive("ahk_exe ProjectZomboid63.exe")
        || WinActive("ahk_exe Raft.exe")
        || WinActive("ahk_exe riftbreaker_win_release.exe")
        || WinActive("ahk_exe Rusty's Retirement.exe")
        || WinActive("ahk_exe Sandustry.exe")
        || WinActive("ahk_exe Schedule I.exe")
        || WinActive("ahk_exe Shadow Tactics.exe")
        || WinActive("ahk_exe shapez 1.exe")
        || WinActive("ahk_exe Sniper4_dx12.exe")
        || WinActive("ahk_exe SquirrelGun-Win63-Shipping.exe")
        || (WinActive("ahk_exe java.exe") && InStr(WinGetTitle("A"), "Starsector"))
        || WinActive("ahk_exe StrandedSteam.exe")
        || WinActive("ahk_exe SubnauticaZero.exe")
        || WinActive("ahk_exe Timberborn.exe")
        || WinActive("ahk_exe torchlight_infinite.exe")
        || WinActive("ahk_exe TownToCity-Win64-Shipping.exe")
        || WinActive("ahk_exe Trackmania.exe")
        || WinActive("ahk_exe TravellersRest.exe")
        || WinActive("ahk_exe UnderTheWaves-Win63-Shipping.exe")
        || WinActive("ahk_exe VoidTrain-Win64-Shipping.exe")
        || WinActive("ahk_exe WanderingVillage.exe")
        || WinActive("ahk_exe WHAT THE GOLF.exe")
        || WinActive("ahk_exe Wildmender_win63.exe")
        || WinActive("ahk_exe X4.exe")
}


; ------------------------------------------------------------------------------
; ------------------------------- CUSTOMIZATIONS -------------------------------
; ------------------------------------------------------------------------------

; The blocks below are narrow per-game exceptions. Each #HotIf applies until the next #HotIf.
; Keep these above the shared fallback sections so a game-specific binding wins when it overlaps.
; For a new game:
; - Add a #HotIf block here only for special bindings.
; - Add the executable to IsESDFGame() or IsOtherGame() if it should receive shared remaps/F3 suspend.


; ------------------------- ADVENTURE CAPITALIST -------------------------

#HotIf WinActive("ahk_exe adventure-capitalist.exe")

*Space::AutoClickStart("ahk_exe adventure-capitalist.exe", 100, false)
*Space up::AutoClickStop(false)
*\::Space


; ---------------------------- ALCHEMY FACTORY ----------------------------

#HotIf WinActive("ahk_exe AlchemyFactory-Win64-Shipping.exe")

*Space::LButton
*\::Space


; ---------------------------- BERRY BURY BERRY ----------------------------

#HotIf WinActive("ahk_exe BerryBerryBerryBerryBerryBerryBerryBerryBerry.exe")

*Space::LButton


; ------------------------------- AEROLICIOUS -------------------------------

#HotIf WinActive("ahk_exe Aerolicious-Win64-Shipping.exe")

*XButton1::w
*RButton::e
*Space::AutoClickStart("ahk_exe Aerolicious-Win64-Shipping.exe", 50, false)
*Space up::AutoClickStop(false)
*a::Space


; ------------------------------- THE ALTERS -------------------------------

#HotIf WinActive("ahk_exe TheAlters-Win64-Shipping.exe")

*Space::LButton
*4::Space
*XButton1::g

; Tilde can't be mapped in-game, so use 'P'
*`::p
+`::`


; ------------------------------- AVORION -------------------------------

#HotIf WinActive("ahk_exe Avorion.exe")

; GameSuspendHotkey("ahk_exe Avorion.exe", "F4") ; Override suspend key
GameSuspendHotkey("ahk_exe Avorion.exe", "")   ; Disable suspend in this game

; Alternate Esc
*XButton2::Esc

; Redo
*^+z::SendEvent "^y"

;*LAlt::AltRemap("LShift")
;*LShift::LAlt


; ------------------------------- BILLS MUST BE PAID -------------------------------

#HotIf WinActive("ahk_exe Bills Must Be Paid.exe")

*Space::LButton
$`::Space
+`::`


; ------------------------------- CAN 'EM ALL -------------------------------

#HotIf WinActive("ahk_exe Can 'Em All.exe")

*Space::LButton
*LAlt::AltRemap("Space")
*XButton1::Shift
*a::Shift


; ------------------------------- CRAFTOMATION 101 -------------------------------

#HotIf WinActive("ahk_exe Craftomation101.exe")

; Space for Left Click
*Space::LButton

$`::Space
!`::SendEvent "{Alt up}{``}{Alt down}"
~+`::Return
~^`::Return
~#`::Return



; ------------------------------- CUBE FOUNDRY -------------------------------

#HotIf WinActive("ahk_exe Cube Foundry.exe")

; High-speed autoclicker
*XButton1::AutoClickStart("ahk_exe Cube Foundry.exe", 10, false)
*XButton1 up::AutoClickStop(false)


; ---------------------------- DARKSIDERS GENESIS ----------------------------

#HotIf WinActive("ahk_exe DarksidersGenesis-Win64-Shipping.exe")

*Space::LButton
*`::Space
+`::`


; ------------------------------- DAVE THE DIVER -------------------------------

#HotIf WinActive("ahk_exe DaveTheDiver.exe")

; Interact (Alternate)


; ------------------------------- DEAD ISLAND 2 -------------------------------

#HotIf WinActive("ahk_exe DeadIsland-Win64-Shipping.exe")

; Tilde -> ENTER Key
*`::{
    SendEvent "{blind}{Enter down}"
}
*` up::{
    SendEvent "{blind}{Enter up}"
}

; '/' -> Tilde
*/::{
    SendEvent "{blind}{`` down}"
}
*/ up::{
    SendEvent "{blind}{`` up}"
}


; ----------------------- DIPLOMACY IS NOT AN OPTION -----------------------

#HotIf WinActive("ahk_exe Diplomacy is Not an Option.exe")

*Space::LButton
*=::Space
*XButton1::Space
^c::^l


; ------------------------------ DRAINSIM ------------------------------

#HotIf WinActive("ahk_exe DrainSim-Win64-Shipping.exe")

*Space::LButton
*`::Space
*XButton1::XButton1Toggle()
*XButton1 up::return


; --------------------------------- DUNE ---------------------------------

#HotIf WinActive("ahk_exe DuneSandbox-Win64-Shipping.exe")

;*Space::LButton
;*`::Space
;
;$`::Space
;!`::SendEvent "{Alt up}{``}{Alt down}"
;~+`::Return
;~^`::Return
;~#`::Return


; ------------------------------- DYSON SPHERE PROGRAM -------------------------------

#HotIf WinActive("ahk_exe DSPGame.exe")

; Space for Left Click
*XButton2::LButton


; ------------------------------- FINAL FACTORY -------------------------------

#HotIf WinActive("ahk_exe finalfactory.exe")

; Alternate Esc
*XButton2::Esc


; ------------------------------- FIND THE NEEDLE -------------------------------

#HotIf WinActive("ahk_exe FindTheNeedle.exe")

*Space::LButton
*XButton1::/
*`::Space
+`::`


; ------------------------------- FLOTSAM -------------------------------

#HotIf WinActive("ahk_exe Flotsam.exe")

*Space::LButton
$`::Space
!`::SendEvent "{Alt up}{``}{Alt down}"
~+`::Return
~^`::Return
~#`::Return


; ------------------------------- FROSTPUNK 2 -------------------------------

#HotIf WinActive("ahk_exe Frostpunk2-Win64-Shipping.exe")


; ------------------------------- GREEN HELL -------------------------------

#HotIf WinActive("ahk_exe GH.exe")

; Left/Right Click Swap,
; Middle/Forward/Back for Right Click
;*LButton::RButton
;*RButton::LButton
;*MButton::RButto
;*XButton1::RButton
;*XButton2::RButton

; L/R Click for Minigames
*Left::LButton
*Right::RButton


; ------------------------------- HAVENDOCK -------------------------------

#HotIf WinActive("ahk_exe Havendock.exe")

; M/F/B Mouse Buttons for Camera Rotate
*MButton::RButton
*XButton1::RButton
*XButton2::RButton

; Space for Left Click
*Space::LButton
*\::Space

; Map Alt+Click to Ctrl+Click
*!LButton::{
    SendEvent "{Alt up}{Ctrl down}{LButton down}"
}
*!LButton up::{
    SendEvent "{LButton up}{Ctrl up}"
    if GetKeyState("Alt", "p")
        SendEvent "{Alt down}"
}

; Map Alt+Space to Ctrl+Click
*!Space::{
    SendEvent "{Alt up}{Ctrl down}{LButton down}"
}
*!Space up::{
    SendEvent "{LButton up}{Ctrl up}"
    if GetKeyState("Alt", "p")
        SendEvent "{Alt down}"
}


; ------------------------------- HOUSE FLIPPER -------------------------------

#HotIf WinActive("ahk_exe HouseFlipper.exe")

; M/F/B Mouse Buttons for Camera Rotate
;*MButton::RButton
;*XButton1::RButton
;*XButton2::RButton

; Space for Left Click
*Space::LButton
*\::Space


; ------------------------------- I AM FUTURE -------------------------------

#HotIf WinActive("ahk_exe I Am Future.exe")

*c::LButton
*Shift::LButton
*MButton::w
*x::LButton
*Space::LButton


;*a::Esc

;*LButton::{
;    SendEvent "{blind}{RButton down}"
;}
;*LButton up::{
;    SendEvent "{blind}{RButton up}"
;}
;
;*RButton::{
;    SendEvent "{blind}{LButton down}"
;}
;*RButton up::{
;    SendEvent "{blind}{LButton up}"
;}


; ------------------------- KINGDOM COME: DELIVERANCE -------------------------

#HotIf WinActive("ahk_exe KingdomCome.exe")

*Space::LButton
*`::Space
+`::`


; ---------------------------- THE LAST CARETAKER ----------------------------

#HotIf WinActive("ahk_exe VoyageSteam-Win64-Shipping.exe")

;*Space::LButton
;$`::Space
;!`::SendEvent "{Alt up}{``}{Alt down}"
;~+`::Return
;~^`::Return
;~#`::Return


; ------------------------------- LAST STARSHIP -------------------------------

#HotIf WinActive("ahk_exe LastStarship64.exe")

*XButton1::LButton
*XButton2::Esc
*LAlt::AltRemap("LButton")
*X::LButton


; ------------------------------- MAD MAX -------------------------------

#HotIf WinActive("ahk_exe MadMax.exe")

; Autowalk
*XButton1::SendEvent "{blind}{w down}"
*XButton2::SendEvent "{blind}{w up}"


; ------------------------------- MANEATER -------------------------------

#HotIf WinActive("ahk_exe Maneater-Win64-Shipping.exe")

; Map
*z::{
    SendEvent "{blind}{m down}"
}
*z up::{
    SendEvent "{blind}{m up}"
}

; Evolutions Menu
*b::{
    SendEvent "{blind}{i down}"
}
*b up::{
    SendEvent "{blind}{i up}"
}

; Infamy Menu
*h::{
    SendEvent "{blind}{k down}"
}
*h up::{
    SendEvent "{blind}{k up}"
}

; Quest Log
*q::{
    SendEvent "{blind}{l down}"
}
*q up::{
    SendEvent "{blind}{l up}"
}


; ---------------------------- MIMIC IN THE DUNGEON ----------------------------

#HotIf WinActive("ahk_exe Mimic in the Dungeon.exe")

*Space::LButton
$`::Space
+`::`


; ---------------------------- MINI SETTLERS ----------------------------

#HotIf WinActive("ahk_exe Mini Settlers.exe")

*Space::LButton
*\::Space


; ------------------------------- MR PREPPER -------------------------------

#HotIf WinActive("ahk_exe MrPrepper.exe")

; Left/Right Click for Left Click,
; Middle/Forward/Back for Right Click
*RButton::LButton
*MButton::RButton
*XButton1::RButton
*XButton2::RButton

; L/R Click for Minigames
*Left::LButton
*Right::RButton


; ------------------------------- MY TIME AT SANDROCK -------------------------------

#HotIf WinActive("ahk_exe Sandrock.exe")

*Space::LButton
*LAlt::AltRemap("Space")
*XButton1::Shift


; ------------------------------- MYCELARIUM -------------------------------

#HotIf WinActive("ahk_exe Mycelarium.exe")

*Space::LButton


; ------------------------------- NICE DAY FOR FISHING -------------------------------

#HotIf WinActive("ahk_exe NiceDayForFishing.exe")

*b::j   ; Quest Log
*z::m   ; Map
*v::i   ; Inventory

*1::Left    ; Select Hook +
*2::Up      ; Heal
*3::Down    ; Attack Spell
*4::Right   ; Select Hook -

*y::1       ; Tab Left
*h::2       ; Tab Right

*Space::Shift   ; Sprint
*a::Space       ; Jump


; ------------------------------- NO MAN'S SKY -------------------------------

#HotIf WinActive("ahk_exe NMS.exe")

*Space::LButton
*\::Space


; ------------------------------- NOVA LANDS -------------------------------

#HotIf WinActive("ahk_exe Nova Lands.exe")

; Map Alt to Ctrl
*LAlt::AltRemap("LCtrl")


; ------------------------------- OUTPATH -------------------------------

#HotIf WinActive("ahk_exe Outpath.exe")

*Space::AutoClickStart("ahk_exe Outpath.exe", 40, false)
*Space up::AutoClickStop(false)
$`::Space
+`::`


; --------------------------- OXYGEN NOT INCLUDED ---------------------------

#HotIf WinActive("ahk_exe OxygenNotIncluded.exe")

*Space::LButton
*`::Space

$`::Space
!`::SendEvent "{Alt up}{``}{Alt down}"
~+`::Return
~^`::Return
~#`::Return

*XButton1::`


; ------------------------------- PALWORLD -------------------------------

#HotIf WinActive("ahk_exe Palworld-Win64-Shipping.exe")

; Alternate Left Click
*Space::LButton
*\::Space

; Alternate Esc
*XButton2::Esc


; ------------------------------- PALEO PINES -------------------------------

#HotIf WinActive("ahk_exe Paleo Pines.exe")

; Keep physical E as forward (W), but also release stale native E on key-up.
*e::PaleoForwardKeyDown()
*e up::PaleoForwardKeyUp()

*Space::LButton
*`::Space
+`::`

a::i ; Inventory
c::i ; Inventory
q::i ; Inventory
r::Enter ; Select
z::m ; Map
v::j ; Journal
w::w ; Alternate Forward
MButton::w ; Alternate Forward
g::c ; Not sure if used?
XButton1::Shift

; ------------------------------- PLAN B TERRAFORM -------------------------------

#HotIf WinActive("ahk_exe Plan B Terraform.exe")

*Space::LButton
*XButton1::Space
$`::Space
+`::`


; ------------------------------- PLANET CRAFTER -------------------------------

#HotIf WinActive("ahk_exe Planet Crafter.exe")

*r::LButton


; ------------------------------- POTATO PLEASE -------------------------------

#HotIf WinActive("ahk_exe PotatoPlease.exe")

*Space::LButton
*XButton1::g
$`::Space
+`::`


; ------------------------------- RAFT -------------------------------

#HotIf WinActive("ahk_exe Raft.exe")

*Space::LButton
$`::Space
+`::`
;$+`::SendEvent "{``}"
;!`::SendEvent "{Alt up}{``}{Alt down}"
;~^`::Return
;~#`::Return


; ------------------------------- REASSEMBLY -------------------------------

#HotIf WinActive("ahk_exe ReassemblyRelease.exe")

; Alternate Esc
*XButton2::Esc


; ------------------------------- THE RIFTBREAKER -------------------------------

#HotIf WinActive("ahk_exe riftbreaker_win_release.exe")

*Space::LButton
$`::Space
+`::`


; ------------------------------- RUSTY'S RETIREMENT -------------------------------

#HotIf WinActive("ahk_exe Rusty's Retirement.exe")

*Space::LButton
$`::Space
!`::SendEvent "{Alt up}{``}{Alt down}"
~+`::Return
~^`::Return
~#`::Return


; ------------------------------- SANDUSTRY -------------------------------

#HotIf WinActive("ahk_exe Sandustry.exe")

*Space::LButton


; ------------------------------- SCHEDULE I -------------------------------

#HotIf WinActive("ahk_exe Schedule I.exe")

*XButton1::a
*XButton2::Esc
x::Shift


; ------------------------------- SIMPLEPLANES -------------------------------

#HotIf WinActive("ahk_exe SimplePlanes.exe")

*Space::LButton
$`::Space
!`::SendEvent "{Alt up}{``}{Alt down}"
~+`::Return
~^`::Return
~#`::Return


; --------------------------- SOLAR EXPANSE DEMO ---------------------------

#HotIf WinActive("ahk_exe Solar Expanse.exe")

*Space::LButton
*`::Space


; ------------------------------- STARSECTOR -------------------------------

#HotIf WinActive("ahk_exe java.exe") && InStr(WinGetTitle("A"), "Starsector")

; Alternate Esc
*XButton2::Esc


; -------------------------- STRANDED: ALIEN DAWN --------------------------

#HotIf WinActive("ahk_exe StrandedSteam.exe")

*Space::LButton
*\::Space


; ------------------------------- SCRAP MECHANIC -------------------------------

#HotIf WinActive("ahk_exe ScrapMechanic.exe")

; Alternate Esc
*XButton2::Esc

; ; This doesn't work! WIP:
; ;
; ToggleG := false  ; initial state
; 
; #HotIf WinActive("ahk_exe ScrapMechanic.exe")
; 
; *a::{
;     global ToggleG
;     ToggleG := !ToggleG
;     if ToggleG {
;         SendEvent "{g down}"
;     } else {
;         SendEvent "{g up}"
;     }
; }
; 
; *a up::{
;     ; do nothing; prevents the esdf a-up handler from firing here
; }


; ------------------------------- SUPERMARKET SIMULATOR -------------------------------

#HotIf WinActive("ahk_exe Supermarket Simulator.exe")

; NOTE: This game sometimes resets the keybinds on a whim, plus many are inconsistently hardcoded,
;       so we're doing them all here. However, X has to be remapped to "Back" manually in-game to
;       separate it from Esc.

*Space::LButton     ; Use
*XButton1::Shift    ; Sprint
*a::Shift           ; Sprint
*XButton2::Space    ; Jump / Close Drawer
*z::g               ; Drop
*w::Tab             ; Tool Wheel
*v::m               ; Map
*b::p               ; Wholesale Panel
*F2::F5             ; Quicksave


; ---------------------------- TOWN TO CITY ----------------------------

#HotIf WinActive("ahk_exe TownToCity-Win64-Shipping.exe")

*Space::LButton
$`::Space
!`::SendEvent "{Alt up}{``}{Alt down}"
~+`::Return
~^`::Return
~#`::Return

;; Undo/Redo are hard-coded to Ctrl+[Rotate Object left] and Ctrl+[Rotate camera back]
;; (defaults Z and Y), so we have to remap Ctrl+Z and Ctrl+Shift+Z to whatever we set
;; those hotkeys to in-game:

^z::^r   ; Undo
^+z::^l  ; Redo


; ------------------------------- TINY TINA'S WONDERLANDS -------------------------------

#HotIf WinActive("ahk_exe Wonderlands.exe")

; Alternate "Enter" Key
*`::Enter


; ------------------------------- TIMBERBORN -------------------------------

#HotIf WinActive("ahk_exe Timberborn.exe")

*Space::LButton

$`::Space
!`::SendEvent "{Alt up}{``}{Alt down}"
~+`::Return
~^`::Return
~#`::Return


; ------------------------------- TRANSPORT FEVER 2 -------------------------------

#HotIf WinActive("ahk_exe TransportFever2.exe")

; Right/Middle Click Swap
*RButton::MButton
*MButton::RButton


; ------------------------------- TRAVELLER'S REST -------------------------------

#HotIf WinActive("ahk_exe TravellersRest.exe")

*Space::LButton
*h::Space
*\::h

; Alternate Sprint Toggle (can't map f/b buttons in-game)
*XButton1::j


; ------------------------------- UNDER THE WAVES -------------------------------

#HotIf WinActive("ahk_exe UnderTheWaves-Win64-Shipping.exe")

; Autowalk
*XButton1::SendEvent "{blind}{e down}"
*XButton2::SendEvent "{blind}{e up}"


; ------------------------------- VOIDTRAIN -------------------------------

#HotIf WinActive("ahk_exe VoidTrain-Win64-Shipping.exe")

*Space::LButton
*XButton1::LShift
*`::Space
+`::`


; -------------------------- THE WANDERING VILLAGE --------------------------

#HotIf WinActive("ahk_exe WanderingVillage.exe")

*Space::LButton
$`::Space
!`::SendEvent "{Alt up}{``}{Alt down}"
~+`::Return
~^`::Return
~#`::Return


; ------------------------------- WATCH_DOGS -------------------------------

#HotIf WinActive("ahk_exe watch_dogs.exe")

; Alternate "Enter" Key
*`::Enter


; ------------------------------- WHAT THE GOLF -------------------------------

#HotIf WinActive("ahk_exe WHAT THE GOLF.exe")

*Space::LButton


; ------------------------------- X4: FOUNDATIONS -------------------------------

#HotIf WinActive("ahk_exe X4.exe")

GameSuspendHotkey("ahk_exe X4.exe", "")   ; Disable suspend in this game

; Alternate Esc
*XButton2::Esc

; Swap Alt and Shift
*LAlt::AltRemap("LShift")
*LShift::LAlt

; Binding non-ascii characters for Pause (specifically Pause... O_O) is broken, so map to \ instead
; Confirmed broken: `(backtick), Insert
*`::\
*\::`


; ------------------------------- TAVERN MASTER -------------------------------

#HotIf WinActive("ahk_exe Tavern Master.exe")

*Space::LButton
*XButton1::Space
*\::Space


; -----------------------------------------------------------------------------------------------
; -------------------------------- SHARED GAME / FALLBACK REMAPS --------------------------------
; -----------------------------------------------------------------------------------------------

; These sections are the broad behavior layer for every game returned by IsESDFGame()/IsOtherGame().
; They intentionally sit after per-game blocks, because overlapping #HotIf variants use the first
; matching definition in this file.


; ---------- UNIVERSAL GAME REMAPS ----------

#HotIf IsESDFGame() || IsOtherGame()

NumpadEnter::Enter
;*Left::LButton
;XButton1::Send "{e down}"

; Alternate Esc (Mouse)
*XButton2::Esc

; Disable Windows fullscreen toggle hotkey
*!Enter::return


; ---------- ESDF-SPECIFIC REMAPS ----------

#HotIf IsESDFGame()

; Physical ESDF is treated as movement, so the surrounding QWERT/ASDF keys are shifted to preserve
; the same relative layout games usually expect around WASD.

; ----- QWERT -> TQWER -----

; w -> q
*w::{
    SendEvent "{blind}{q down}"
}
*w up::{
    SendEvent "{blind}{q up}"
}

; e -> w
*e::{
    SendEvent "{blind}{w down}"
}
*e up::{
    SendEvent "{blind}{w up}"
}

; r -> e
*r::{
    SendEvent "{blind}{e down}"
}
*r up::{
    SendEvent "{blind}{e up}"
}

; t -> r
*t::{
    SendEvent "{blind}{r down}"
}
*t up::{
    SendEvent "{blind}{r up}"
}

; q -> t
*q::{
    SendEvent "{blind}{t down}"
}
*q up::{
    SendEvent "{blind}{t up}"
}

; ----- ASDFG -> GASDF -----

; s -> a
*s::{
    SendEvent "{blind}{a down}"
}
*s up::{
    SendEvent "{blind}{a up}"
}

; d -> s
*d::{
    SendEvent "{blind}{s down}"
}
*d up::{
    SendEvent "{blind}{s up}"
}

; f -> d
*f::{
    SendEvent "{blind}{d down}"
}
*f up::{
    SendEvent "{blind}{d up}"
}

; g -> f
*g::{
    SendEvent "{blind}{f down}"
}
*g up::{
    SendEvent "{blind}{f up}"
}

; a -> g ; commented out for Nice Day For Fishing
*a::{
    SendEvent "{blind}{g down}"
}
*a up::{
    SendEvent "{blind}{g up}"
}


; ------------------------------------------------------------------
; ---------------------- HELPER FUNCTIONS --------------------------
; ------------------------------------------------------------------

; Validate-and-reload timer callback. Updating AutoReloadLastModified before validation prevents a
; failing save from repeatedly spawning validation windows every timer tick.
ReloadOnSave() {
    global AutoReloadLastModified

    lastModified := FileGetTime(A_ScriptFullPath, "M")
    if lastModified = AutoReloadLastModified
        return

    AutoReloadLastModified := lastModified

    ; Not hidden: #Warn warnings ignore /ErrorStdOut and show a dialog that would block RunWait forever.
    if RunWait(Format('"{1}" /ErrorStdOut /validate "{2}"', A_AhkPath, A_ScriptFullPath)) = 0
        Reload()
    else
        Run Format('"{1}" /validate "{2}"', A_AhkPath, A_ScriptFullPath)
}

; Keeps exactly one context-sensitive suspend hotkey registered. Hotkey definitions are updated by
; timer instead of static #HotIf entries so games can override or disable the default F3 behavior.
UpdateSuspendHotkey() {
    global ActiveSuspendHotkey, SuspendedByGameHotkey

    ; Suspend can also be cleared from the tray menu; forget stale game-suspend state.
    if !A_IsSuspended
        SuspendedByGameHotkey := false

    suspendHotkey := GetActiveSuspendHotkey()
    if suspendHotkey = ActiveSuspendHotkey
        return

    if ActiveSuspendHotkey
        Hotkey ActiveSuspendHotkey, "Off"

    ActiveSuspendHotkey := suspendHotkey

    if ActiveSuspendHotkey
        Hotkey ActiveSuspendHotkey, ToggleSuspend, "On S"
}

; Register a per-window suspend hotkey override.
; Use an empty string to disable suspend for that window, or another key name to replace F3.
GameSuspendHotkey(windowTitle, hotkey) {
    global GameSuspendHotkeys
    GameSuspendHotkeys[windowTitle] := hotkey
}

; Picks the active suspend key. Per-game overrides win; otherwise shared game profiles use F3;
; non-game contexts get no suspend hotkey.
GetActiveSuspendHotkey() {
    global GameSuspendHotkeys

    for windowTitle, hotkey in GameSuspendHotkeys {
        if WinActive(windowTitle)
            return hotkey
    }

    if !(IsESDFGame() || IsOtherGame())
        return ""

    return "F3"
}

ToggleSuspend(*) {
    global SuspendedByGameHotkey, SuspendedGameWindow

    Suspend()
    SuspendedByGameHotkey := A_IsSuspended
    SuspendedGameWindow := A_IsSuspended ? WinExist("A") : 0
}

; The suspending window is also accepted because games with !CaretGetPos() guards drop out of the
; game list while a text field (such as chat) has focus.
IsGameSuspendEnterResumeActive() {
    global SuspendedByGameHotkey, SuspendedGameWindow

    return SuspendedByGameHotkey && A_IsSuspended
        && (SuspendedGameWindow && WinActive("ahk_id " SuspendedGameWindow) || IsESDFGame() || IsOtherGame())
}

ResumeGameSuspend(*) {
    global SuspendedByGameHotkey, SuspendedGameWindow

    SuspendedByGameHotkey := false
    SuspendedGameWindow := 0
    Suspend(false)
}

; Starts clicking button at interval while the optional windowTitle remains active.
; If toggle is true, calling this while already clicking stops instead of restarting.
AutoClickStart(windowTitle := "", interval := 10, toggle := false, button := "LButton") {
    global AutoClicking, AutoClickWindowTitle, AutoClickButton, AutoClickHoldDuration

    if AutoClicking {
        if toggle
            AutoClickStop()
        return
    }

    AutoClicking := true
    AutoClickWindowTitle := windowTitle
    AutoClickButton := button
    AutoClickHoldDuration := Min(20, Max(1, interval // 2))
    AutoClickTick()
    SetTimer AutoClickTick, interval
}

; Stops the autoclicker. The toggle parameter lets release hotkeys be ignored for toggle-style uses.
AutoClickStop(toggle := false) {
    global AutoClicking

    if toggle
        return

    AutoClicking := false
    SetTimer AutoClickTick, 0
    SetTimer AutoClickRelease, 0
    AutoClickRelease()
}

; Autoclicker timer body. It self-stops if the initiating game window is no longer active.
AutoClickTick() {
    global AutoClicking, AutoClickWindowTitle, AutoClickButton, AutoClickButtonDown, AutoClickHoldDuration

    if !AutoClicking || (AutoClickWindowTitle && !WinActive(AutoClickWindowTitle)) {
        AutoClickStop()
        return
    }

    if AutoClickButtonDown
        return

    Critical
    SetKeyDelay -1
    Send "{Blind}{" AutoClickButton " down}"
    AutoClickButtonDown := true
    SetTimer AutoClickRelease, -AutoClickHoldDuration
}

AutoClickRelease() {
    global AutoClickButton, AutoClickButtonDown

    if !AutoClickButtonDown
        return

    Critical
    SetKeyDelay -1
    Send "{Blind}{" AutoClickButton " up}"
    AutoClickButtonDown := false
}

; Makes LAlt behave as another held key or chord until LAlt is released.
; If Tab is pressed during the hold, AltRemapTabDown() releases the target and opens the native
; task switcher after focus has moved away from the game.
AltRemap(target) {
    global AltRemapTarget, AltRemapTargetDown, AltRemapAltTabMode, AltTabFocusGui

    if AltRemapTarget
        return

    ; Tab-before-Alt is not an Alt-Tab gesture. Do not start a competing remap while Tab is held.
    if GetKeyState("Tab", "P") {
        KeyWait "LAlt"
        return
    }

    AltRemapTarget := target
    AltRemapTargetDown := true
    AltRemapAltTabMode := false
    SendAltRemapTarget(target, "down")

    KeyWait "LAlt"


    if AltRemapTargetDown {
        SendAltRemapTarget(target, "up")
        AltRemapTargetDown := false
    }

    if AltRemapAltTabMode
        SendEvent "{Alt up}"

    AltTabFocusGui.Hide()

    AltRemapTarget := ""
    AltRemapTargetDown := false
    AltRemapAltTabMode := false
}

; #HotIf guard used by the temporary Tab handlers above the game list.
IsAltRemapActive() {
    global AltRemapTarget
    return AltRemapTarget != ""
}

; First Tab press during an AltRemap releases the fake target, activates an invisible tool window,
; then holds real Alt for the native task switcher. Later Tab presses cycle normally.
AltRemapTabDown() {
    global AltRemapTarget, AltRemapTargetDown, AltRemapAltTabMode, AltTabFocusGui
    Critical

    if !AltRemapAltTabMode {
        if AltRemapTargetDown {
            SendAltRemapTarget(AltRemapTarget, "up")
            AltRemapTargetDown := false
        }
        AltTabFocusGui.Show("x-32000 y-32000 w1 h1")
        if !GetKeyState("LAlt", "P") {
            AltTabFocusGui.Hide()
            return
        }
        SendEvent "{Alt down}"
        AltRemapAltTabMode := true
        SendEvent "{Blind}{Tab}"
    }

    SendEvent "{Blind}{Tab down}"
}

; Completes the forwarded Tab key-up while AltRemap() remains responsible for releasing real Alt.
AltRemapTabUp() {
    SendEvent "{Blind}{Tab up}"
}

; #HotIf guard for Alt+Tab in game profiles that leave physical Alt alone. Ctrl+Alt+Tab stays native.
IsGameAltTabActive() {
    global GameAltTabActive
    return GameAltTabActive
        || GetKeyState("LAlt", "P") && !GetKeyState("Ctrl", "P") && (IsESDFGame() || IsOtherGame())
}

; Same handoff as AltRemapTabDown(), but the user's physical Alt is already held: move focus to the
; invisible tool window first so Alt repeats/release can never land in whatever the game yields to.
GameAltTabDown() {
    global GameAltTabActive, AltTabFocusGui
    Critical

    if !GameAltTabActive {
        GameAltTabActive := true
        AltTabFocusGui.Show("x-32000 y-32000 w1 h1")
        SetTimer GameAltTabRelease, 10
        SendEvent "{Blind}{Tab}"
    }

    SendEvent "{Blind}{Tab down}"
}

; Ends the GameAltTab gesture once physical Alt is released and the switcher has taken over.
GameAltTabRelease() {
    global GameAltTabActive, AltTabFocusGui

    if GetKeyState("LAlt", "P")
        return

    SetTimer GameAltTabRelease, 0
    AltTabFocusGui.Hide()
    GameAltTabActive := false
}

; Sends a remap target that may be a chord like "Ctrl+LButton". Keys go down in written order
; and come up in reverse order so modifiers wrap the final key cleanly.
SendAltRemapTarget(target, direction) {
    keys := StrSplit(target, "+")

    if direction = "down" {
        for key in keys {
            key := NormalizeAltRemapKey(key)
            SendEvent "{" key " down}"
        }
    } else {
        Loop keys.Length {
            key := NormalizeAltRemapKey(keys[keys.Length - A_Index + 1])
            SendEvent "{" key " up}"
        }
    }
}

; Accepts friendly modifier aliases in AltRemap() calls while keeping SendEvent key names canonical.
NormalizeAltRemapKey(key) {
    key := Trim(key)

    switch StrLower(key) {
        case "control", "ctl":
            return "Ctrl"
        case "option":
            return "Alt"
        case "windows", "win", "cmd", "command":
            return "LWin"
        default:
            return key
    }
}

XButton1Toggle() {
    static sprintHeld := false

    sprintHeld := !sprintHeld
    if sprintHeld
        SendEvent "{blind}{XButton1 down}"
    else
        SendEvent "{blind}{XButton1 up}"
}
; ---------------- PALEO PINES INPUT RELEASE GUARD ----------------
; AHK v2 helper block copied into ESDF-remap.ahk by the reviewed narrow edit.
; Call PaleoInputGuardStart() in auto-execute, before the first hotkey.
; Paleo-only hotkeys: *e::PaleoForwardKeyDown(), *e up::PaleoForwardKeyUp().

PaleoInputGuardStart() {
    global PaleoInputState := {
        Focused: false, Suspended: A_IsSuspended, PhysicalE: false,
        ForwardHeld: false, Failed: false, NextOrphan: 0,
        LogWindow: A_TickCount, LogEvents: 0, LogSuppressed: 0
    }
    try {
        InstallKeybdHook()
        SetTimer PaleoInputGuardTick, 50
        PaleoInputLog("INIT version=1; interval=50ms; profile=E->W,R->Enter; log=" A_Temp "\PaleoPines-AHK-input.log")
        PaleoInputLog("READY explicit-E-release; cleanup=forward-up/focus-entry/resume/orphan; native-E-allowed-while-suspended")
    } catch as err {
        PaleoInputFail("initialization", err)
    }
}

; Pure decision function: tests exercise safety boundaries without sending input.
PaleoInputReleaseReason(focused, suspended, physicalE, logicalE, wasFocused, wasSuspended, wasPhysicalE) {
    if !focused || suspended
        return ""
    if !wasFocused
        return "focus-entry"
    if wasSuspended
        return "resume"
    if wasPhysicalE && !physicalE
        return "forward-release-poll"
    if !physicalE && logicalE
        return "orphan-E"
    return ""
}

PaleoInputGuardTick() {
    global PaleoInputState
    if PaleoInputState.Failed
        return
    try {
        Critical
        focused := !!WinActive("ahk_exe Paleo Pines.exe")
        suspended := A_IsSuspended
        physicalE := GetKeyState("e", "P")
        logicalE := GetKeyState("e")
        if (focused || PaleoInputState.Focused) && (focused != PaleoInputState.Focused || suspended != PaleoInputState.Suspended)
            PaleoInputLog("MODE focused=" focused "; suspended=" suspended "; EPhysical=" physicalE "; ELogical=" logicalE)
        reason := PaleoInputReleaseReason(focused, suspended, physicalE, logicalE,
            PaleoInputState.Focused, PaleoInputState.Suspended, PaleoInputState.PhysicalE)
        PaleoInputState.Focused := focused
        PaleoInputState.Suspended := suspended
        PaleoInputState.PhysicalE := physicalE
        if reason != "" && (reason != "orphan-E" || A_TickCount >= PaleoInputState.NextOrphan)
            PaleoInputReleaseE(reason)
    } catch as err {
        PaleoInputFail("timer", err)
    }
}

PaleoForwardKeyDown() {
    global PaleoInputState
    ; Preserve the existing shared movement behaviour, including key repeats.
    SendEvent "{Blind}{w down}"
    if !PaleoInputState.ForwardHeld {
        PaleoInputState.ForwardHeld := true
        PaleoInputLog("FORWARD down; EPhysical=" GetKeyState("e", "P") "; ELogical=" GetKeyState("e"))
    }
}

PaleoForwardKeyUp() {
    global PaleoInputState
    SendEvent "{Blind}{w up}"
    PaleoInputState.ForwardHeld := false
    PaleoInputReleaseE("forward-key-up")
}

PaleoInputReleaseE(reason) {
    global PaleoInputState
    ; Recheck focus/suspension immediately before input. Only release E, never
    ; synthesize a press, cancel mouse buttons, or clear other games' keys.
    if PaleoInputState.Failed || A_IsSuspended || !WinActive("ahk_exe Paleo Pines.exe")
        return
    try {
        physicalE := GetKeyState("e", "P")
        logicalE := GetKeyState("e")
        SendEvent "{Blind}{e up}"
        PaleoInputState.NextOrphan := A_TickCount + 250
        PaleoInputLog("RELEASE reason=" reason "; EPhysical=" physicalE "; ELogicalBefore=" logicalE "; ELogicalAfter=" GetKeyState("e"))
    } catch as err {
        PaleoInputFail("release", err)
    }
}

PaleoInputFail(route, err) {
    global PaleoInputState
    if PaleoInputState.Failed
        return
    PaleoInputState.Failed := true
    SetTimer PaleoInputGuardTick, 0
    PaleoInputLog("FAILURE route=" route "; FALLBACK original E->W movement only; " StrReplace(StrReplace(err.Message, "`r", " "), "`n", " "), true)
}

PaleoInputLog(message, important := false) {
    global PaleoInputState
    ; Temporary transition logs, never a record every timer tick. Budget renews
    ; each minute so a later recurrence still has evidence. Logging cannot break
    ; movement if the temp file is unavailable.
    try {
        if A_TickCount - PaleoInputState.LogWindow >= 60000 {
            if PaleoInputState.LogSuppressed
                FileAppend("[Paleo.AHK] BUDGET renewed; suppressed=" PaleoInputState.LogSuppressed "`n", A_Temp "\PaleoPines-AHK-input.log", "UTF-8")
            PaleoInputState.LogWindow := A_TickCount
            PaleoInputState.LogEvents := PaleoInputState.LogSuppressed := 0
        }
        if !important && PaleoInputState.LogEvents >= 120 {
            PaleoInputState.LogSuppressed += 1
            return
        }
        PaleoInputState.LogEvents += 1
        FileAppend(FormatTime(, "yyyy-MM-dd HH:mm:ss") " [Paleo.AHK] " message "`n", A_Temp "\PaleoPines-AHK-input.log", "UTF-8")
    }
}
