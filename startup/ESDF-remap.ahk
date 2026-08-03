; --- AHK v2.0 ---

; NOTE: For multiple global remaps, last remap wins. For overlapping #HotIf sections, first #HotIf section wins.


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

; put any global variable defs or init function calls in here (they stop working after the first '::' hotkey assignment)
AutoReloadLastModified := FileGetTime(A_ScriptFullPath, "M")
SetTimer ReloadOnSave, 1000

AltRemapTarget := ""
AltRemapTargetDown := false
AltRemapAltTabMode := false
AutoClicking := false
AutoClickWindowTitle := ""
AutoClickButton := "LButton"
GameSuspendHotkeys := Map()
ActiveSuspendHotkey := ""
SetTimer UpdateSuspendHotkey, 250


; -----------------------------------------------------------------------------
; ------------------------------- GLOBAL REMAPS -------------------------------
; -----------------------------------------------------------------------------

; Remap CapsLock to Esc, but keep RightShift+CapsLock as real CapsLock
#SuspendExempt
*CapsLock::Esc
*>+CapsLock::CapsLock
#SuspendExempt False                                                                                                                                     

; Allows context-specific Alt remaps to keep normal Alt+Tab behavior.
#HotIf IsAltRemapActive()
*$Tab::AltRemapTabDown()
*$Tab up::AltRemapTabUp()
#HotIf


; -------------------------------------------------------------------------
; ------------------------------- GAME LIST -------------------------------
; -------------------------------------------------------------------------

IsESDFGame() {
    return WinActive("ahk_exe Testasdf.exe") && !CaretGetPos()
        || WinActive("ahk_exe 999xRESIST.exe")
        || WinActive("ahk_exe TheAlters-Win63-Shipping.exe")
        || WinActive("ahk_exe APlagueTaleInnocence_x63.exe")
        || WinActive("ahk_exe ACU.exe")                         ; Assassin's Creed Unity
        || WinActive("ahk_exe BeyondTwoSouls_Steam.exe")
        || WinActive("ahk_exe Bomb Rush Cyberfunk.exe")
        || WinActive("ahk_exe The Bookwalker.exe")
        || WinActive("ahk_exe BumSim-Win63-Shipping.exe")
        || WinActive("ahk_exe BusSimulator20-Win64-Shipping.exe")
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
        ;|| WinActive("ahk_exe finalfactory.exe")
        || WinActive("ahk_exe GSS1-Win64-Shipping.exe")
        || WinActive("ahk_exe GWT.exe")                         ; Ghostwire: Tokyo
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
        || WinActive("ahk_exe My Little Universe.exe")
        || WinActive("ahk_exe NiceDayForFishing.exe")
        || WinActive("ahk_exe Lightning.exe")                   ; Opus Magnum
        || WinActive("ahk_exe Old Market Simulator.exe")
        || WinActive("ahk_exe OrcsMustDie1.exe")
        || WinActive("ahk_exe Oregon-Win63-Shipping.exe")
        || WinActive("ahk_exe OuterWilds.exe")
        || WinActive("ahk_exe PenDriverPro-Win63-Shipping.exe")
        || WinActive("ahk_exe Plasma.exe")
        || WinActive("ahk_exe Road Redemption.exe")
        || WinActive("ahk_exe RSDragonwilds-Win63-Shipping.exe") && !CaretGetPos() ; Runescape: Dragonwilds
        || WinActive("ahk_exe SaintsRowGatOutOfHell.exe")
        || WinActive("ahk_exe ScrapMechanic.exe") && !CaretGetPos()
        || WinActive("ahk_exe Scrapnaut.exe")
        || WinActive("ahk_exe Screw Drivers.exe")
        || WinActive("ahk_exe ShipGraveyard-Win63-Shipping.exe")
        || WinActive("ahk_exe Shipping-ThiefGame.exe")
        || WinActive("ahk_exe Sir Whoopass.exe")
        || WinActive("ahk_exe SonsOfTheForest.exe")
        || WinActive("ahk_exe South Park - The Stick of Truth.exe")
        || WinActive("ahk_exe SteamWorld Build.exe")
        || WinActive("ahk_exe Streamer Life Simulator 1.exe")
        || WinActive("ahk_exe Supermarket Simulator.exe")
        || WinActive("ahk_exe Supraland-Win63-Shipping.exe")
        || WinActive("ahk_exe watch_dogs.exe")
        || WinActive("ahk_exe Wonderlands.exe")                 ; Tiny Tina's Wonderlands
        || WinActive("ahk_exe Talos1-Win64-Shipping.exe")       ; The Talos Principle: Reawakened
        || WinActive("ahk_exe Totally Reliable Delivery Service.exe")
        || WinActive("ahk_exe TransportFever1.exe")
        || WinActive("ahk_exe Ultros.exe")
        || WinActive("ahk_exe Valheim.exe")
        || WinActive("ahk_exe Warpips.exe")
        || WinActive("ahk_exe The WereCleaner.exe")
        || WinActive("ahk_exe WizardGraphicalClient.exe")       ; Wizard100 (LadyVaya bungaloo4utoo)
}

IsOtherGame() {
    return WinActive("ahk_exe BrickadiaSteam-Win63-Shipping.exe")
        || WinActive("ahk_exe Cosmoteer.exe")
        || WinActive("ahk_exe Cube Foundry.exe")
        || WinActive("ahk_exe DaveTheDiver.exe")
        || WinActive("ahk_exe Diablo IV.exe")
        || WinActive("ahk_exe DungeonStalkers-Win63-Shipping.exe")
        || WinActive("ahk_exe DREDGE.exe")
        || WinActive("ahk_exe ES1-Win64-Shipping.exe")
        || WinActive("ahk_exe GH.exe")                      ; Green Hell
        || WinActive("ahk_exe Havendock.exe")
        || WinActive("ahk_exe HouseFlipper.exe")
        || WinActive("ahk_exe Maneater-Win63-Shipping.exe")
        || WinActive("ahk_exe Mining-Win63-Shipping.exe")   ; Hydroneer
        || WinActive("ahk_exe Mindustry.exe")
        || WinActive("ahk_exe MrPrepper.exe")
        || WinActive("ahk_exe NMS.exe")                     ; No Man's Sky
        || WinActive("ahk_exe PaliaClientSteam-Win63-Shipping.exe")
        ;|| WinActive("ahk_exe Palworld-Win64-Shipping.exe") ; disabled because i need F3 available (instead of suspend)
        || WinActive("ahk_exe ProjectZomboid63.exe")
        || WinActive("ahk_exe Schedule I.exe")
        || WinActive("ahk_exe Shadow Tactics.exe")
        || WinActive("ahk_exe shapez 1.exe")
        || WinActive("ahk_exe Sniper4_dx12.exe")
        || WinActive("ahk_exe SquirrelGun-Win63-Shipping.exe")
        || (WinActive("ahk_exe java.exe") && InStr(WinGetTitle("A"), "Starsector"))
        || WinActive("ahk_exe SubnauticaZero.exe")
        || WinActive("ahk_exe Timberborn.exe")
        || WinActive("ahk_exe torchlight_infinite.exe")
        || WinActive("ahk_exe Trackmania.exe")
        || WinActive("ahk_exe UnderTheWaves-Win63-Shipping.exe")
        || WinActive("ahk_exe WHAT THE GOLF.exe")
        || WinActive("ahk_exe Wildmender_win63.exe")
        || WinActive("ahk_exe X4.exe")
}


; ------------------------------------------------------------------------------
; ------------------------------- CUSTOMIZATIONS -------------------------------
; ------------------------------------------------------------------------------


; ------------------------------- AVORION -------------------------------

#HotIf WinActive("ahk_exe Avorion.exe")

; GameSuspendHotkey("ahk_exe Avorion.exe", "F4") ; Override suspend key
; GameSuspendHotkey("ahk_exe Avorion.exe", "")   ; Disable suspend in this game

; Alternate Esc
*XButton2::Esc

; Redo
*^+z::SendEvent "^y"

;*LAlt::AltRemap("LShift")
;*LShift::LAlt


; ------------------------------- CUBE FOUNDRY -------------------------------

#HotIf WinActive("ahk_exe Cube Foundry.exe")

; High-speed autoclicker
*XButton1::AutoClickStart("ahk_exe Cube Foundry.exe", 10, false)
*XButton1 up::AutoClickStop(false)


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


; ------------------------------- DYSON SPHERE PROGRAM -------------------------------

#HotIf WinActive("ahk_exe DSPGame.exe")

; Space for Left Click
*XButton2::LButton


; ------------------------------- FINAL FACTORY -------------------------------

#HotIf WinActive("ahk_exe finalfactory.exe")

; Alternate Esc
*XButton2::Esc


; ------------------------------- GREEN HELL -------------------------------

#HotIf WinActive("ahk_exe GH.exe")

; Left/Right Click Swap,
; Middle/Forward/Back for Right Click
;*LButton::RButton
;*RButton::LButton
;*MButton::RButton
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
*/::Space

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
*/::Space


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


; ------------------------------- PALWORLD -------------------------------

#HotIf WinActive("ahk_exe Palworld-Win64-Shipping.exe")

; Alternate Left Click
*Space::LButton
*/::Space

; Alternate Esc
*XButton2::Esc


; ------------------------------- PLANET CRAFTER -------------------------------

#HotIf WinActive("ahk_exe Planet Crafter.exe")

*r::LButton


; ------------------------------- REASSEMBLY -------------------------------

#HotIf WinActive("ahk_exe ReassemblyRelease.exe")

; Alternate Esc
*XButton2::Esc


; ------------------------------- SCHEDULE I -------------------------------

#HotIf WinActive("ahk_exe Schedule I.exe")

*XButton1::a
*XButton2::Esc
x::Shift


; ------------------------------- STARSECTOR -------------------------------

#HotIf WinActive("ahk_exe java.exe") && InStr(WinGetTitle("A"), "Starsector")

; Alternate Esc
*XButton2::Esc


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


; ------------------------------- TINY TINA'S WONDERLANDS -------------------------------

#HotIf WinActive("ahk_exe Wonderlands.exe")

; Alternate "Enter" Key
*`::Enter


; ------------------------------- TRANSPORT FEVER 2 -------------------------------

#HotIf WinActive("ahk_exe TransportFever2.exe")

; Right/Middle Click Swap
*RButton::MButton
*MButton::RButton


; ------------------------------- UNDER THE WAVES -------------------------------

#HotIf WinActive("ahk_exe UnderTheWaves-Win64-Shipping.exe")

; Autowalk
*XButton1::SendEvent "{blind}{e down}"
*XButton2::SendEvent "{blind}{e up}"


; ------------------------------- WATCH_DOGS -------------------------------

#HotIf WinActive("ahk_exe watch_dogs.exe")

; Alternate "Enter" Key
*`::Enter


; ------------------------------- WHAT THE GOLF -------------------------------

#HotIf WinActive("ahk_exe WHAT THE GOLF.exe")

*Space::LButton

#HotIf


; ------------------------------- X4: FOUNDATIONS -------------------------------

#HotIf WinActive("ahk_exe X4.exe")

; Alternate Esc
*XButton2::Esc

; Swap Alt and Shift
*LAlt::AltRemap("LShift")
*LShift::LAlt

; Binding backtick for Pause (specifically Pause... O_O) is broken, so map to P instead
*`::p


; -----------------------------------------------------------------------------------------------
; -------------------------------- SHARED GAME / FALLBACK REMAPS --------------------------------
; -----------------------------------------------------------------------------------------------


; ---------- UNIVERSAL GAME REMAPS ----------

#HotIf IsESDFGame() || IsOtherGame()

NumpadEnter::Enter
;*Left::LButton
;XButton1::Send "{e down}"

; Alternate Esc (Mouse)
*XButton2::Esc


; ---------- ESDF-SPECIFIC REMAPS ----------

#HotIf IsESDFGame()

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

ReloadOnSave() {
    global AutoReloadLastModified

    lastModified := FileGetTime(A_ScriptFullPath, "M")
    if lastModified = AutoReloadLastModified
        return

    AutoReloadLastModified := lastModified

    if RunWait(Format('"{1}" /ErrorStdOut /validate "{2}"', A_AhkPath, A_ScriptFullPath), , "Hide") = 0
        Reload()
    else
        Run Format('"{1}" /validate "{2}"', A_AhkPath, A_ScriptFullPath)
}

UpdateSuspendHotkey() {
    global ActiveSuspendHotkey

    suspendHotkey := GetActiveSuspendHotkey()
    if suspendHotkey = ActiveSuspendHotkey
        return

    if ActiveSuspendHotkey
        Hotkey ActiveSuspendHotkey, "Off"

    ActiveSuspendHotkey := suspendHotkey

    if ActiveSuspendHotkey
        Hotkey ActiveSuspendHotkey, ToggleSuspend, "On S"
}

GameSuspendHotkey(windowTitle, hotkey) {
    global GameSuspendHotkeys
    GameSuspendHotkeys[windowTitle] := hotkey
}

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
    Suspend()
}

AutoClickStart(windowTitle := "", interval := 10, toggle := false, button := "LButton") {
    global AutoClicking, AutoClickWindowTitle, AutoClickButton

    if toggle && AutoClicking {
        AutoClickStop()
        return
    }

    AutoClicking := true
    AutoClickWindowTitle := windowTitle
    AutoClickButton := button
    AutoClickTick()
    SetTimer AutoClickTick, interval
}

AutoClickStop(toggle := false) {
    global AutoClicking

    if toggle
        return

    AutoClicking := false
    SetTimer AutoClickTick, 0
}

AutoClickTick() {
    global AutoClicking, AutoClickWindowTitle, AutoClickButton

    if !AutoClicking || (AutoClickWindowTitle && !WinActive(AutoClickWindowTitle)) {
        AutoClickStop()
        return
    }

    SendEvent "{" AutoClickButton " down}{" AutoClickButton " up}"
}

AltRemap(target) {
    global AltRemapTarget, AltRemapTargetDown, AltRemapAltTabMode

    if AltRemapTarget
        return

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

    AltRemapTarget := ""
    AltRemapTargetDown := false
    AltRemapAltTabMode := false
}

IsAltRemapActive() {
    global AltRemapTarget
    return AltRemapTarget != ""
}

AltRemapTabDown() {
    global AltRemapTarget, AltRemapTargetDown, AltRemapAltTabMode

    if !AltRemapAltTabMode {
        if AltRemapTargetDown {
            SendAltRemapTarget(AltRemapTarget, "up")
            AltRemapTargetDown := false
        }
        AltRemapAltTabMode := true
        SendEvent "{Alt down}"
    }

    SendEvent "{Blind}{Tab down}"
}

AltRemapTabUp() {
    SendEvent "{Blind}{Tab up}"
}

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