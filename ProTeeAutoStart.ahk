;@Ahk2Exe-SetMainIcon ProTeeAutoStart.ico
;@Ahk2Exe-SetName ProTee AutoStart
;@Ahk2Exe-SetDescription ProTee AutoStart - unattended golf sim startup
;@Ahk2Exe-SetCompanyName BA Custom Products
;@Ahk2Exe-SetCopyright (c) 2026 BA Custom Products
;@Ahk2Exe-SetOrigFilename ProTeeAutoStart.exe
;@Ahk2Exe-SetVersion 2.3.4.0
; ============================================================================
;  ProTee Auto-Start Sequencer  v2.3.2   (OCR / reads the screen)
;  BA Custom Products
; ----------------------------------------------------------------------------
;  Runs at sim-PC startup. Reads on-screen TEXT with the Windows built-in OCR
;  engine and clicks through the startup, recovering a failed launch-monitor
;  connection on the way. Every click is SCOPED to the correct window by title
;  (or by a menu's text fingerprint), so a stray matching word elsewhere on the
;  desktop can never be clicked.
;
;  SEQUENCE:
;    0. If a ProTee "Download Update" prompt is up -> click it, wait it out
;       (overall timer paused; after ~90 s with no GSPro window, assume a
;       Windows permission prompt and alert someone to click Yes once).
;    1. GSPro Configuration window  -> click Play!   (newer GSPro has none)
;    1b. WAIT FOR CONNECTED: nothing is clicked in GSPro until the ProTee United
;       VX connector says "Connected" (not "Waiting for LM to connect"). The
;       first GSPro click brings GSPro to the front and drops that window behind
;       it, where it stays open. Not Connected within 2 min -> close GSPro, the
;       connector and ProTee Labs (and any leftover program from their folders),
;       wait 10 s, start ProTee Labs again (it opens GSPro, just like at boot)
;       and run the clicks once more. Still not, and a Shelly plug is set ->
;       the same once more, with the VX power-cycled while everything is
;       closed. Still not -> alert + stop. ProTee Labs' warning "GSPro's ProTee
;       VX connector could not be found" brings the next restart forward to
;       20 s after it shows; once Connected, its OK is clicked.
;    2. GSPro main menu             -> click the PRACTICE tile
;    3. GSPro practice screen       -> click the PRACTICE RANGE tile
;                                      (the lower tile, NOT the big heading,
;                                       NOT ON COURSE PRACTICE)
;    4. ProTee window: if the "Connection Troubleshooting / failed to connect"
;       popup is up -> power-cycle the VX via Shelly (off 10s, on, wait 5s) ->
;       click TRY CONNECTION -> wait until the status reads FINDING BALL or
;       READY FOR SHOT -> click the popup CLOSE -> close the Settings panel via
;       its small top-right X. (The X is the ONLY thing that closes the panel;
;       the visible "CLOSE SETTINGS" button belongs to the see-through menu
;       behind it and is never touched. The X is found by searching the ProTee
;       window's top-right corner for a drawn X shape, clicked only when the
;       window under that spot is ProTee's, and the panel is read again to make
;       sure it closed - up to 3 clicks. A Settings panel still open once the
;       status is good is closed the same way before the sequence finishes.)
;    5. When the status is FINDING BALL / READY FOR SHOT and the range is up ->
;       click the profile tab (e.g. JOHN), then make the GSPro range the active
;       window with a click, park the cursor in the corner, and press A to reset
;       the aim -> exit.
;    RECOVERY, light to deep (NextRestart). One start uses each step once:
;      a) the plain restart of 1b (no power-cycle),
;      b) the full reset: everything closed, the VX power-cycled by the Shelly
;         plug, ProTee Labs started again,
;      c) alert + stop.
;      Besides 1b, the ladder is also climbed when no GSPro window shows up
;      within 3 minutes of the start or of a restart. It goes straight to (b)
;      when the connection fix of step 4 has used up its power-cycles (one more
;      attempt follows the reset), and when the overall timeout runs out before
;      GSPro reached the range. Once GSPro is on the range nothing is closed
;      any more. Unticking the Connected wait switches every restart off.
;    - The "ProTee United VX" window (General/Debug, "Not Ready") is NEVER
;      clicked. Its status label is read (asked of Windows first, read off the
;      screen if Windows doesn't expose it) and it is left open behind GSPro.
;      Only a restart closes it.
;    - ESC or Ctrl+Shift+D at any time during the sequence kills it instantly,
;      with or without the input lock. ESC is handled by a small watchdog copy
;      of this program, so it works even if AutoStart itself has frozen; the
;      watchdog also closes AutoStart on its own if it stops responding.
;    - Alert + stop only once the recovery above is used up.
;
;  Because it reads rendered text and gets back real coordinates, it is
;  independent of resolution, scale, and window position.
;
;  PERMISSION NOTE: on PCs where clicking Download Update raises the dimmed
;  Windows "allow changes?" prompt, NO automation can click it - that prompt
;  lives on a secure desktop. Someone clicks Yes once; AutoStart alerts after
;  ~90 s and keeps waiting. Do NOT run ProTee Labs or GSPro as administrator to
;  avoid it: Windows then blocks AutoStart's clicks into their windows and its
;  restart cannot close them. Keep all of them at the normal user level.
;
;  REQUIRES: AutoHotkey 1.1 (v1). The OCR engine is part of Windows 10/11 -
;  nothing to install (English language pack present by default). Run the .ahk
;  directly, or compile with Ahk2Exe (Compression = None to avoid Defender
;  false positives; any .ico must use BMP-format entries).
;
;  OCR core (HBitmapFromScreen / stream / WinRT plumbing) is malcev's proven
;  AHK v1 Windows.Media.Ocr code; word-position extraction added using the
;  interface offsets from the maintained Descolada OCR library.
;
;  SHELLY IS OPTIONAL: if no Shelly IP is set, a failed-connect popup is handled
;  by just clicking TRY CONNECTION (no power-cycle); if that doesn't connect, the
;  golf software is restarted once and it tries again, then the tool stops
;  quietly. With a Shelly IP set, it power-cycles and retries.
;
;  LAUNCH MODEL:
;    - First run on a PC (nothing configured yet) -> opens the Setup window.
;    - After you Save once, launching normally (e.g. from the Windows Startup
;      folder, just the bare .exe) shows a short countdown then auto-runs the
;      sequence. Press S during the countdown to open Setup, or Esc to cancel.
;    - /setup argument -> always opens Setup.
;    - /run argument -> runs immediately with no countdown (use this from a
;      game launcher or kiosk instead of the Startup folder).
;    Put the bare .exe (or a /run shortcut) in the Startup folder for unattended
;    boot, exactly like the timed tool.
;
;  Settings + log:
;    Documents\BA Custom Products\ProTee Auto-Start\settings.ini
;    Documents\BA Custom Products\ProTee Auto-Start\events.log   (2 MB, one older file kept)
;    Documents\BA Custom Products\ProTee Auto-Start\failures\    (pictures of a failed start:
;                                         newest 12, 30 days at most)
; ============================================================================

#NoEnv
#SingleInstance Off           ; replaced by EnforceSingleInstance(): the freeze watchdog is a second
                              ; copy of this same program and must not close the main copy
#Persistent
#MaxHotkeysPerInterval 5000   ; the input lock swallows every physical key/button press -
#HotkeyInterval 1000          ; a customer mashing keys must never trip AHK's warning dialog
SetBatchLines, -1
CoordMode, Mouse, Screen
CoordMode, Pixel, Screen
global gRealPixels := false       ; set by UseRealPixels(): every position is a real pixel position
UseRealPixels()

global SettingsDir := A_MyDocuments "\BA Custom Products\ProTee Auto-Start"
global IniFile     := SettingsDir "\settings.ini"
global LogFile     := SettingsDir "\events.log"
global AssetDir    := SettingsDir "\assets"
global LogoWhite   := AssetDir "\ba_logo_white.png"   ; light logo for the dark banner
global LogoBlack   := AssetDir "\ba_logo_black.png"   ; dark logo for the setup window
global QrImg       := AssetDir "\ba_qr.png"
global hBanner     := 0

; --- settings (defaults; overwritten by INI) ---
global ShellyIP          := ""
global ShellyGen         := ""
global ProfileName       := ""        ; profile tab text to click in ProTee (e.g. John)
global ProTeeTitle       := ""        ; optional: title of the ProTee tab window, to anchor it
global AlertURL          := ""
global OffSec            := 10
global OnSec             := 5
global ReconnectWaitSec  := 45
global OverallTimeoutSec := 600
global MaxTries          := 3
global ScanGapMs         := 900
global ClickDelayMs      := 1000      ; pause after moving the cursor, before clicking
global BannerMon         := "Auto"    ; banner monitor: Auto (follow GSPro), a number (1,2,...), or Off
global StopAtMenu        := 0         ; 1 = end the sequence at the GSPro main menu instead of the practice range
global LockInputWhileRunning := 0     ; 1 = physical mouse/keyboard locked while the sequence runs
global PassKeys := ""                 ; key combos that still reach other programs while the pause is on (a bay screen's staff key); blank = none
global gPassCombos := []              ; PassKeys, read (see ParsePassKeys)
global FreezeKillSec     := 30        ; watchdog closes AutoStart if it stops responding this long
global WaitConnected     := 1         ; 1 = no GSPro click until the ProTee United VX connector says Connected
global ConnectWaitSec    := 120       ; how long to wait for Connected before restarting everything
global ConnectRestarts   := 1         ; restarts allowed before giving up and alerting
global RestartSettleSec  := 10        ; restart: pause after everything is closed, before ProTee Labs starts again
global RestartPowerCycle := 1         ; 1 = if the plain restart(s) didn't help: one more, with a Shelly power-cycle of the launch monitor
global WarnRestartSec    := 20        ; ProTee's "connector could not be found" warning: restart this long after it shows
global GSProWaitSec      := 180       ; no GSPro window at all this long after the start (or after a restart) -> next restart
global TabWaitSec        := 45        ; everything is ready but the profile tab isn't found this long -> finish without it
global FailurePictures   := 1         ; 1 = save a picture of the golf software's screens when a start fails (0 = never)

; --- sequence state ---
global playClicked := false, practiceClicked := false, rangeClicked := false
global johnClicked := false, tries := 0, startTick := 0, pausedMs := 0
global menuReady := false, dbgUpdLogged := false
global connOk := false           ; the connector has said Connected this run
global connWaitStart := 0        ; when the wait for Connected began (0 = not waiting yet)
global connRestarts := 0         ; restarts done so far
global connLastText := "", connLogs := 0
global connRelaunchTick := 0     ; when a restart started ProTee Labs again (0 = no restart pending)
global cfgSeenTick := 0          ; when the GSPro Configuration dialog was first seen this run
global settingsCloses := 0       ; times this run the loop tried to close a Settings panel left open
global gVersion := "2.3.4"
global gReports := 0             ; failure reports written by this copy (capped, see FailureReport)
global gLastLogTick := 0         ; when the last log line was written (see WaitingNote)
global gAlreadyBox := false      ; ProTee's "already connected" box was just answered (see FinishConnect)
global gAlreadyMisses := 0       ; times that box's OK could not be clicked (log cap)
global gOcrMax := 0                    ; the largest picture side the Windows text reader takes (known after its first read)
global gBlockTick := 0, gBlockMs := 0, gBlockRelock := false   ; a full-screen window of another program over the golf software: since when / time waited (BayBlocked)
global gPeekOn := false, gPeekTick := 0, gPeekLogged := false, gPeeks := 0   ; ProTee Labs brought in front to be read (ProTeeHidden)
global gUnknownBoxes := {}       ; ProTee boxes AutoStart does not know, logged once each
global connWarnTick := 0         ; when ProTee's "connector could not be found" warning was first seen this run
global warnOkClicks := 0         ; times its OK was clicked once the connector was Connected
global gShellyAlerted := false   ; "Shelly plug unreachable" goes out once per start
global gsproWaitTick := 0        ; last moment a GSPro window was on screen (or the run / restart began)
global tabWaitTick := 0, tabSkipped := false   ; profile tab: when the wait for it began / finished without it
global gPicSets := 0             ; picture sets saved by this copy (capped, see FailureReport)
global gResetPowerTick := 0      ; when the full reset switched the launch monitor back on (0 = not, or already used)
global gsUpdTick := 0, gsUpdMs := 0   ; GSPro's own update download: when it was first seen / time waited on it so far
global dbgRangeLogged := false
global dbgMenuLogged := false
global dbgFallbackLogged := false
global dbgPlayLogged := false
global bannerShown := false
global gBannerMon := ""
global gBannerCloaked := false   ; true when Windows excludes the banner from screen captures
global gBannerVisible := false   ; true while the banner is on screen
global gInputLocked := false     ; true while the physical mouse/keyboard lock is on
global gBanner := ""             ; banner layout for the status line (see BannerLayout)
global gStatusMain := ""         ; the banner's status line ("Waiting for the launch monitor ...")
global gStatusDrawn := "", gDotN := 0

if (A_Args[1] = "/watchdog") {        ; started by StartWatchdog() - guard the main copy, nothing else
    RunWatchdog(A_Args[2], A_Args[3], A_Args[4])
    return
}
EnforceSingleInstance()

FileCreateDir, %SettingsDir%
RotateLog()
PruneFailurePictures(SettingsDir "\failures")
LoadSettings()
InstallAssets()

firstParam =
firstParam = %1%

IniRead, Configured, %IniFile%, State, Configured, 0

if (firstParam = "/setup") {
    Gosub, ShowGUI                 ; explicitly open Setup
} else if (firstParam = "/run") {
    RunSequence()                  ; explicit unattended run, no countdown
} else if (Configured != 1) {
    Gosub, ShowGUI                 ; first time on this PC -> configure
} else {
    Gosub, ShowLaunchCountdown     ; configured -> brief bail-to-Setup window, then run
}
return


; ===========================================================================
;  KILL KEYS (active while the sequence is running)
;    ESC          - handled by the watchdog copy (WdEsc), so it works even if
;                   this copy freezes. KillNow is the fallback if the watchdog
;                   could not start.
;    Ctrl+Shift+D - KillCombo, here and in the watchdog (WdCombo).
; ===========================================================================
KillCombo:
    Log("Ctrl+Shift+D pressed - AutoStart killed instantly.")
    ExitApp
return

KillNow:
    Log("ESC pressed - sequence aborted by user.")
    Quit()
return


; ===========================================================================
;  LAUNCH COUNTDOWN  (shown when already configured: auto-runs after a few
;  seconds, but lets you bail into Setup with S, or cancel with Esc)
; ===========================================================================
ShowLaunchCountdown:
    cdRemaining := 5
    Gui, CD:New, +AlwaysOnTop +ToolWindow, ProTee Auto-Start
    Gui, CD:Margin, 16, 14
    Gui, CD:Font, s11
    Gui, CD:Add, Text, w380 vCDText, % "Starting the ProTee startup sequence in " cdRemaining " seconds..."
    Gui, CD:Add, Text, w380, Press S for Setup, or Esc to cancel.
    Gui, CD:Add, Button, w110 gCDRun Default, Run now
    Gui, CD:Add, Button, x+8 w110 gCDSetup, Setup
    Gui, CD:Add, Button, x+8 w110 gCDCancel, Cancel
    Gui, CD:Show
    Hotkey, s, CDSetup, On
    Hotkey, Escape, CDCancel, On
    SetTimer, CDTick, 1000
return

CDTick:
    cdRemaining--
    if (cdRemaining <= 0) {
        Gosub, CDRun
        return
    }
    GuiControl, CD:, CDText, % "Starting the ProTee startup sequence in " cdRemaining " seconds..."
return

CDRun:
    SetTimer, CDTick, Off
    Hotkey, s, Off
    Hotkey, Escape, Off
    Gui, CD:Destroy
    RunSequence()
return

CDSetup:
    SetTimer, CDTick, Off
    Hotkey, s, Off
    Hotkey, Escape, Off
    Gui, CD:Destroy
    Gosub, ShowGUI
return

CDCancel:
    SetTimer, CDTick, Off
    Log("Launch cancelled by user at countdown.")
    ExitApp
return


; ===========================================================================
;  BA Custom Products: embedded assets + the bottom banner.
;  The banner shows for the whole startup sequence and is removed
;  automatically when the app exits (every end-of-sequence path calls ExitApp,
;  which destroys all GUIs). It is pinned to the bottom strip of the primary
;  monitor - clear of every button the tool reads or clicks - and is set
;  click-through so it can never interfere with the sequence.
; ===========================================================================
InstallAssets() {
    global AssetDir, LogoWhite, LogoBlack, QrImg
    FileCreateDir, %AssetDir%
    FileInstall, ba_logo_white.png, %LogoWhite%, 1
    FileInstall, ba_logo_black.png, %LogoBlack%, 1
    FileInstall, ba_qr.png, %QrImg%, 1
}

; Decide which monitor the banner belongs on, then show it once. Called every
; loop pass until the banner is up, so it can wait for GSPro to come on screen.
MaybeShowBanner() {
    global bannerShown, BannerMon, startTick
    if (bannerShown)
        return
    ; Off = no advert, but still a slim strip with the status line, so nobody
    ; thinks the bay is broken while it waits with the mouse and keyboard paused.
    statusOnly := (BannerMon = "off")
    mon := ""
    if (!statusOnly && RegExMatch(BannerMon, "^\s*\d+\s*$"))   ; forced monitor number
        mon := MonitorByIndex(BannerMon + 0)
    if (!IsObject(mon)) {                                 ; Auto: follow the GSPro window
        gw := WinRectByTitle("gspro")
        if (gw.found)
            mon := MonitorOf(gw.x + gw.w // 2, gw.y + gw.h // 2)
        else if ((A_TickCount - startTick) < 8000)
            return                                        ; give GSPro a few seconds to appear
        else {
            SysGet, p, MonitorPrimary                     ; last resort if GSPro never shows
            mon := MonitorByIndex(p)
        }
    }
    if (IsObject(mon))
        ShowBannerOn(mon, statusOnly)
    bannerShown := true
}

MonitorByIndex(n) {
    UseRealPixels()
    SysGet, cnt, MonitorCount
    if (n < 1 || n > cnt)
        return ""
    SysGet, m, Monitor, %n%
    return {left: mLeft, top: mTop, right: mRight, bottom: mBottom}
}

ShowBannerOn(mon, statusOnly := false) {
    global LogoWhite, QrImg, hBanner, gBannerMon, gBannerCloaked, gBannerVisible, gBanner
    global BnTag, BnWeb, BnCap, BnStatus, BnDots, BnSub   ; control variables must be global
    gBannerMon := mon                                   ; remember the GSPro monitor for FinishUp
    dpi := A_ScreenDPI / 96
    sw := mon.right - mon.left
    monH := mon.bottom - mon.top
    ; Cap the banner at 8% of the monitor height so low-res screens don't get a
    ; banner tall enough to sit on the menu tiles; f shrinks every element to fit.
    f := 1
    if (Round(132 * dpi) > Round(monH * 0.08))
        f := (monH * 0.08) / (132 * dpi)
    dpi := dpi * f
    bh := Round((statusOnly ? 84 : 132) * dpi)          ; status-only strip is slimmer
    by := mon.bottom - bh

    logoH := Round(82 * dpi)
    logoW := Round(logoH * 1.988)
    qrS   := Round(98 * dpi)
    padX  := Round(34 * dpi)
    gap   := Round(36 * dpi)
    fs1 := Max(8, Round(15 * f)), fs2 := Max(7, Round(12 * f))
    fs3 := Max(7, Round(11 * f)), fs4 := Max(8, Round(18 * f))
    logoY := (bh - logoH) // 2                          ; vertically centered
    qrY   := (bh - qrS) // 2
    qrX   := sw - qrS - padX
    txtX  := padX + logoW + gap
    blockH := Round(58 * dpi)
    ty1 := (bh - blockH) // 2
    ty2 := ty1 + Round(34 * dpi)
    capY := (bh - Round(28 * dpi)) // 2

    haveLogo := FileExist(LogoWhite)
    haveQR   := FileExist(QrImg)

    ; -DPIScale: this window does its own scaling, so AHK must not scale it again
    Gui, Banner:New, +HwndhBanner +AlwaysOnTop -Caption +ToolWindow +E0x20 -DPIScale
    Gui, Banner:Color, 0E2238
    Gui, Banner:Margin, 0, 0

    areaL := padX, areaR := sw - padX                   ; where the status line may go
    if (!statusOnly) {
        if (haveLogo) {
            Gui, Banner:Add, Picture, % "x" padX " y" logoY " w" logoW " h" logoH, %LogoWhite%
        } else {
            Gui, Banner:Font, % "s" fs4 " cFFFFFF Bold", Segoe UI
            Gui, Banner:Add, Text, % "x" padX " y" ((bh - Round(30 * dpi)) // 2) " BackgroundTrans", BA Custom Products
        }

        Gui, Banner:Font, % "s" fs1 " cFFFFFF Bold", Segoe UI
        Gui, Banner:Add, Text, % "x" txtX " y" ty1 " vBnTag BackgroundTrans", Booking systems   |   Sim control hardware   |   Automation
        Gui, Banner:Font, % "s" fs2 " cC9DAEE Norm", Segoe UI
        Gui, Banner:Add, Text, % "x" txtX " y" ty2 " vBnWeb BackgroundTrans", www.bacustomproducts.com
        GuiControlGet, tg, Banner:Pos, BnTag
        GuiControlGet, wb, Banner:Pos, BnWeb
        areaL := txtX + Max(tgW, wbW) + gap

        if (haveQR) {
            capW := Round(520 * dpi)
            capX := qrX - Round(22 * dpi) - capW
            Gui, Banner:Font, % "s" fs3 " cA6BAD2 Norm", Segoe UI
            Gui, Banner:Add, Text, % "x" capX " y" capY " w" capW " Right vBnCap BackgroundTrans", Scan for our golf sim products
            Gui, Banner:Add, Picture, % "x" qrX " y" qrY " w" qrS " h" qrS, %QrImg%
            ; Trim the caption's box to its words (same right edge, same look), so
            ; the status line can use the space to its left.
            GuiControlGet, hCap, Banner:Hwnd, BnCap
            capTW := TextWidth(hCap, "Scan for our golf sim products") + Round(4 * dpi)
            if (capTW > 10 && capTW < capW) {
                GuiControl, Banner:Move, BnCap, % "x" (qrX - Round(22 * dpi) - capTW) " w" capTW
                areaR := qrX - Round(22 * dpi) - capTW - gap
            } else {
                areaR := capX - gap
            }
        }
    }

    ; Status line + the line under it (filled in by BannerLayout). Solid
    ; background, not see-through, so a changing text never leaves traces.
    mainS := Max(8, Round((statusOnly ? 20 : 18) * f)), subS := Max(8, Round(12 * f))
    my := statusOnly ? Round(12 * dpi) : ty1 - Round(3 * dpi)
    sy := statusOnly ? Round(50 * dpi) : ty2
    Gui, Banner:Font, % "s" mainS " cFFD166 Bold", Segoe UI
    ; +0xC = one line, never wrapped (SS_LEFTNOWORDWRAP)
    Gui, Banner:Add, Text, % "x" areaL " y" my " w10 h" Round(36 * dpi) " +0xC vBnStatus"
    Gui, Banner:Add, Text, % "x" areaL " y" my " w" Round(40 * dpi) " h" Round(36 * dpi) " +0xC vBnDots"
    Gui, Banner:Font, % "s" subS " cC9DAEE Norm", Segoe UI
    Gui, Banner:Add, Text, % "x" areaL " y" sy " w10 h" Round(24 * dpi) " +0xC vBnSub"
    gBanner := {areaL: areaL, areaR: areaR, txtX: txtX, statusOnly: statusOnly}

    Gui, Banner:Show, % "NoActivate x" mon.left " y" by " w" sw " h" bh
    WinSet, ExStyle, +0x20, ahk_id %hBanner%
    ; Exclude the banner from screen captures (Win10 2004+): our own OCR then sees
    ; what's BEHIND the banner, so it can never block Play/PRACTICE on any screen.
    ; People still see the banner normally. On older Windows the call fails and
    ; OcrRegion falls back to briefly hiding the banner during each capture.
    gBannerCloaked := DllCall("SetWindowDisplayAffinity", "Ptr", hBanner, "UInt", 0x11) ? true : false
    gBannerVisible := true
    if (!gBannerCloaked)
        Log("Banner capture-exclusion unavailable on this Windows version - using hide-during-scan fallback.")
    BannerLayout()
    SetTimer, BannerDots, 600
}

; The banner's status line ("Waiting for the launch monitor to connect"). Safe to
; call any time - before the banner is up it is simply shown when it appears.
SetBannerStatus(text) {
    global gStatusMain
    gStatusMain := text
    BannerLayout()
}

; Put the status line and the line under it on the banner, centred in the free
; space. If they don't fit beside the advert text, they take its place.
BannerLayout() {
    global hBanner, gBanner, gStatusMain, gInputLocked, gStatusDrawn
    if (!hBanner || !IsObject(gBanner))
        return
    sub := gInputLocked ? "The mouse and keyboard are paused until the bay is ready."
                        : "This clears by itself when the bay is ready."
    if (gStatusMain = "")
        sub := ""
    key := gStatusMain "|" sub
    if (key = gStatusDrawn)
        return
    gStatusDrawn := key
    GuiControlGet, hS, Banner:Hwnd, BnStatus
    GuiControlGet, hD, Banner:Hwnd, BnDots
    GuiControlGet, hU, Banner:Hwnd, BnSub
    mw := TextWidth(hS, gStatusMain), dw := TextWidth(hD, "..."), uw := TextWidth(hU, sub)
    L := gBanner.areaL, R := gBanner.areaR
    if (!gBanner.statusOnly) {
        room := (mw + dw <= R - L && uw <= R - L)
        GuiControl, % "Banner:" (room ? "Show" : "Hide"), BnTag
        GuiControl, % "Banner:" (room ? "Show" : "Hide"), BnWeb
        if (!room)
            L := gBanner.txtX
    }
    W := Max(R - L, 10)
    mx := L + Max(0, (W - mw - dw) // 2)
    ux := L + Max(0, (W - uw) // 2)
    ; Move first (MoveDraw also clears where a control used to be), then the text.
    GuiControl, Banner:MoveDraw, BnStatus, % "x" mx " w" Min(mw + 4, W)
    GuiControl, Banner:MoveDraw, BnDots, % "x" (mx + Min(mw + 4, W)) " w" (dw + 4)
    GuiControl, Banner:MoveDraw, BnSub, % "x" ux " w" Min(uw + 4, W)
    GuiControl, Banner:, BnStatus, %gStatusMain%
    GuiControl, Banner:, BnSub, %sub%
}

; Does a window answer Windows within ms? Asking a busy program for its text can
; stall for seconds; checking first keeps the loop moving whatever it does.
WindowResponds(hwnd, ms := 500) {
    return DllCall("SendMessageTimeout", "Ptr", hwnd, "UInt", 0, "Ptr", 0, "Ptr", 0
                 , "UInt", 0x2, "UInt", ms, "Ptr*", res, "Ptr") ? true : false   ; WM_NULL, SMTO_ABORTIFHUNG
}

; Width in pixels of a text in a control's own font.
TextWidth(hCtl, txt) {
    if (!hCtl || txt = "")
        return 0
    hdc := DllCall("GetDC", "Ptr", hCtl, "Ptr")
    hf := DllCall("SendMessage", "Ptr", hCtl, "UInt", 0x31, "Ptr", 0, "Ptr", 0, "Ptr")   ; WM_GETFONT
    old := DllCall("SelectObject", "Ptr", hdc, "Ptr", hf, "Ptr")
    VarSetCapacity(sz, 8, 0)
    DllCall("GetTextExtentPoint32", "Ptr", hdc, "Str", txt, "Int", StrLen(txt), "Ptr", &sz)
    DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
    DllCall("ReleaseDC", "Ptr", hCtl, "Ptr", hdc)
    return NumGet(sz, 0, "Int")
}

; Moving dots after the status line, so it is plain to see the tool is working.
BannerDots:
    if (!hBanner || gStatusMain = "") {
        GuiControl, Banner:, BnDots
        return
    }
    gDotN := Mod(gDotN + 1, 4)
    GuiControl, Banner:, BnDots, % SubStr("...", 1, gDotN)
return


; ===========================================================================
;  THE SEQUENCE
; ===========================================================================
RunSequence() {
    global
    ResetSequenceState()
    tries := 0, bannerShown := false
    connRestarts := 0, connRelaunchTick := 0
    coverFixes := 0, waitNotes := 0
    Hotkey, ^+d, KillCombo, On UseErrorLevel   ; Ctrl+Shift+D = instant kill, lock or no lock
    gPassCombos := ParsePassKeys(PassKeys, badKeys)
    Log("=== Startup sequence started ===")
    Log(RunHeader())
    if (badKeys != "")
        Log("Keys to let through that could not be read, left out: " badKeys ". Write them like Ctrl+Alt+K.")
    SetBannerStatus("Getting the bay ready")
    if (!StartWatchdog())                      ; the watchdog owns ESC; if it could not start,
        Hotkey, Esc, KillNow, On               ; this copy handles ESC itself
    if (LockInputWhileRunning)
        LockInput(true)

    Loop {
        UseRealPixels()
        MaybeShowBanner()

        ; --- A full-screen window from another program covers the golf software
        ;     (a bay screen between bookings: "BAY RESERVED"). Nothing can be read
        ;     or clicked behind it and GSPro cannot be brought in front of it, so
        ;     every clock stops - no timeout, no restart, no power cycle - until it
        ;     is gone. Staff take it down with its own key, which the pause lets
        ;     through (PassKeys); a booking takes it down by itself. Nothing is
        ;     clicked while it waits, so the mouse and keyboard pause is lifted for
        ;     that time (staff may need them on that screen) and put back after.
        blk := BayBlocked()
        if (blk.blocked) {
            if (!gBlockTick) {
                gBlockTick := A_TickCount
                Log("Paused: a full-screen window from another program (" blk.who ") covers the golf software."
                  . " Nothing is clicked, restarted or timed until it is gone"
                  . (gInputLocked ? "; the mouse and keyboard work again meanwhile." : "."))
                gBlockRelock := gInputLocked
                if (gBlockRelock)
                    LockInput(false)
                SetBannerStatus("Paused - another program's screen is covering the golf software")
            }
            t0 := A_TickCount
            Sleep, 1500
            el := A_TickCount - t0
            HoldClocks(el), gBlockMs += el
            continue
        }
        if (gBlockTick) {
            Log("The window covering the golf software is gone after " (A_TickCount - gBlockTick) // 1000 " s - carrying on.")
            gBlockTick := 0
            if (gBlockRelock)
                LockInput(true)
            gBlockRelock := false
            SetBannerStatus("Getting the bay ready")
        }
        ; ProTee Labs was brought in front of GSPro to be read (one screen): GSPro
        ; goes back in front before anything in GSPro is looked at or clicked.
        if (gPeekOn && !rangeClicked && !menuReady)
            GSProBackInFront()

        if ((A_TickCount - startTick - pausedMs) > OverallTimeoutSec * 1000) {
            Log("Overall timeout reached.")
            ; GSPro never got to the range (or the menu): the last resort before
            ; giving up is the full reset - everything closed, the launch monitor
            ; power-cycled, ProTee Labs started again. Once GSPro IS there, the
            ; bay may be in use, so nothing is closed any more.
            if (!(rangeClicked || menuReady)
                && NextRestart("The start did not finish in " OverallTimeoutSec " s.", true))
                continue
            Alert("ProTee startup sequence timed out - needs a look")
            Quit()
        }
        ; After a restart, GSPro (or the connector) must be back within GSProWaitSec;
        ; don't keep the bay paused until the overall timeout.
        if (connRelaunchTick && (A_TickCount - connRelaunchTick) > GSProWaitSec * 1000) {
            if (NextRestart("GSPro did not come back within " GSProWaitSec " s of the restart."))
                continue
            Alert("GSPro did not come back after AutoStart restarted ProTee Labs - bay needs a look")
            Quit()
        }
        ; First launch: no GSPro window of any kind for GSProWaitSec (it normally
        ; shows within half a minute) -> the restart ladder. A GSPro window that
        ; is there but stuck is left to the overall timeout above.
        if (!connRelaunchTick && !playClicked && !cfgSeenTick && !connWaitStart && !connOk) {
            if (GSProWindowOpen() || WinRectByTitle("gspro configuration").found)
                gsproWaitTick := A_TickCount
            else if ((A_TickCount - gsproWaitTick) > GSProWaitSec * 1000
                  && NextRestart("GSPro has not opened " GSProWaitSec " s after the start."))
                continue
        }

        loopTick := A_TickCount
        full := ScanScreen()        ; one all-monitors read per loop

        ; --- 0a) GSPro is downloading its own update ("Downloading update - DO NOT
        ;     CLOSE", "Downloading: 45%"). That can take minutes and must never be
        ;     cut short: while it shows, no clock runs - not the overall timer, not
        ;     the wait for GSPro or for Connected - so no restart can happen. Capped
        ;     at 20 minutes in all, so a download that hangs is still dealt with.
        if (!rangeClicked && !menuReady && gsUpdMs < 20 * 60000 && GSProUpdating(full)) {
            if (!gsUpdTick) {
                gsUpdTick := A_TickCount
                Log("GSPro is downloading an update - waiting for it. Nothing is restarted while it runs.")
                SetBannerStatus("GSPro is installing an update - one moment")
            }
            Sleep, 2000
            el := A_TickCount - loopTick
            HoldClocks(el), gsUpdMs += el
            continue
        }
        if (gsUpdTick) {
            Log("GSPro's update download is no longer showing after " (A_TickCount - gsUpdTick) // 1000 " s - carrying on.")
            gsUpdTick := 0
            SetBannerStatus("Getting the bay ready")
        }

        ; --- 0) UPDATE PROMPT (earliest, highest priority) ---
        upd := FindLine(full, "download update")
        if (upd.found) {
            ClickLineObj(upd)
            Log("Clicked Download Update")
            WaitOutUpdate()
            if (connWaitStart)                 ; the update time doesn't count against the connector
                connWaitStart := A_TickCount
            if (connRelaunchTick)
                connRelaunchTick := A_TickCount
            if (connWarnTick)
                connWarnTick := A_TickCount
            gsproWaitTick := A_TickCount
            SetBannerStatus("Getting the bay ready")
            continue
        }
        ; Diagnostic: an update prompt is probably up but its button text didn't
        ; match. Log what OCR actually read, once, so the wording can be added.
        ; Informational only. Fires while the launcher is still up, so an update
        ; prompt with unfamiliar wording gets recorded instead of silently stalling.
        if (!dbgUpdLogged && InStr(full.lc, "update") && !InStr(full.lc, "practice")
            && !WinRectByTitle("gspro configuration").found) {
            dbgUpdLogged := true
            Log("Note (not an error): the word 'update' is on screen but no 'Download Update' button was found."
              . " This is normal while the launcher shows its update check. The line(s) with that word:`n" LinesWith(full, "update", 6))
        }

        ; --- 1) GSPro nav first (anchored to the GSPro window) ---
        ; Each step reads the GSPro window itself. If that read comes up empty but
        ; the whole-screen read (already taken above) clearly shows the same screen,
        ; fall back to it: a window-scoped read can miss when Windows reports a bad
        ; window rect (mixed display scaling) or the window is partly covered.
        if (!rangeClicked && !menuReady) {
            if (UncoverGSPro(full))
                continue
            if (!playClicked) {
                cfg := ScanWin("gspro configuration")
                if (!cfg.found) {
                    ; Newer GSPro opens straight to its main menu, with no
                    ; configuration window and so no Play! to click. Trust the
                    ; whole-screen read too, like the other steps do.
                    m := ScanWin("gspro", "configuration")
                    viaWin := m.found && IsGSProMenu(m)
                    if (viaWin || (GSProWindowOpen() && IsGSProMenu(full))) {
                        if (!viaWin)
                            LogFallback("The GSPro main menu", m)
                        playClicked := true
                        Log("GSPro opened straight to its main menu (no configuration window) - nothing to click for Play.")
                        continue
                    }
                }
                ; Play is a click on GSPro too: if the ProTee United VX window is
                ; already open, hold it until that says Connected (ConnectorReady).
                ; On older GSPro that window usually opens after Play - then Play goes.
                ; Give the dialog 3 s first, so a connector window opening at the
                ; same moment is seen before Play is clicked.
                if (cfg.found && !cfgSeenTick)
                    cfgSeenTick := A_TickCount
                playGo := cfg.found && (A_TickCount - cfgSeenTick >= 3000) && ConnectorReady(full, true)
                ; Ask Windows for the button position first - no reading involved,
                ; so display scaling and unreadable button text cannot break it.
                if (playGo) {
                    pc := FindPlayControl(cfg.win.hwnd)
                    if (pc.found) {
                        WinActivate, % "ahk_id " cfg.win.hwnd
                        Sleep, 200
                        ClickAt(pc.x, pc.y)
                        playClicked := true
                        Log("Clicked Play! (dialog control """ pc.text """ at " pc.x "," pc.y ")")
                        Sleep, 1800
                        continue
                    }
                }
                if (playGo && IsGSProConfig(cfg)) {
                    pl := FindPlay(cfg)
                    if (pl.found) {
                        ClickLineObj(pl), playClicked := true
                        Log("Clicked Play!")
                        Sleep, 1800
                        continue
                    }
                }
                if (playGo && IsGSProConfig(full)) {
                    pl := FindPlay(full)
                    if (pl.found) {
                        LogFallback("Play!", cfg)
                        ClickLineObj(pl), playClicked := true
                        Log("Clicked Play! (whole-screen read)")
                        Sleep, 1800
                        continue
                    }
                }
                ; Last resort: the dialog is confirmed on screen but neither Windows
                ; nor OCR gave us the button. Play sits ~70% across and ~93% down the
                ; dialog; Quit is well to its right, so this stays clear of it.
                if (playGo && IsGSProConfig(cfg) && (A_TickCount - startTick) > 25000) {
                    WinActivate, % "ahk_id " cfg.win.hwnd
                    Sleep, 200
                    px := cfg.win.x + Round(cfg.win.w * 0.70)
                    py := cfg.win.y + Round(cfg.win.h * 0.93)
                    ClickAt(px, py)
                    playClicked := true
                    Log("Clicked Play! (by position in the dialog, " px "," py ") - button was not readable and not exposed as a control")
                    Sleep, 1800
                    continue
                }
                ; One-shot diagnostic after 20s: say exactly why Play was not clicked
                ; (not while it is only holding for the connector).
                if (!dbgPlayLogged && (playGo || !cfg.found) && (A_TickCount - startTick) > 20000) {
                    dbgPlayLogged := true
                    d := "Play diagnostic: GSPro Configuration window " (cfg.found ? "FOUND" : "NOT FOUND")
                    if (cfg.found)
                        d .= " - Windows reports it at x" cfg.win.x " y" cfg.win.y " w" cfg.win.w " h" cfg.win.h
                    d .= "`n  window read looks like the config screen: " (IsGSProConfig(cfg) ? "yes" : "no")
                    d .= "`n  Play found in the window read: "           (FindPlay(cfg).found ? "yes" : "no")
                    d .= "`n  whole screen looks like the config screen: " (IsGSProConfig(full) ? "yes" : "no")
                    d .= "`n  Play found in the whole-screen read: "     (FindPlay(full).found ? "yes" : "no")
                    d .= "`n  dialog controls Windows reports:`n" DumpControls(cfg.found ? cfg.win.hwnd : 0)
                    d .= "  text read INSIDE the window rect:`n" SubStr(cfg.text, 1, 500)
                    Log(d)
                }
            } else if (!practiceClicked && !ConnectorReady(full)) {
                ; Holding: nothing is clicked in GSPro - PRACTICE, or the idle click in
                ; Stop-at-menu mode - until the ProTee United VX connector says
                ; Connected. That click drops the connector window behind GSPro.
            } else if (!practiceClicked) {
                menu := ScanWin("gspro", "configuration")
                if (menu.found && IsGSProMenu(menu)) {
                    if (StopAtMenu) {
                        menuReady := true
                        Log("GSPro main menu reached - stopping here (Stop at main menu is on).")
                        continue
                    }
                    pr := FindPracticeTile(menu)
                    if (pr.found) {
                        ClickLineObj(pr), practiceClicked := true
                        Log("Clicked PRACTICE at " (pr.x + pr.w // 2) "," (pr.y + pr.h // 2))
                        Sleep, 1500
                        continue
                    }
                    if (!dbgMenuLogged) {
                        dbgMenuLogged := true
                        Log("On the GSPro main menu but the PRACTICE tile was not located. GSPro text read as:`n" SubStr(menu.text, 1, 1400))
                    }
                }
                if (GSProWindowOpen() && IsGSProMenu(full)) {
                    if (StopAtMenu) {
                        menuReady := true
                        Log("GSPro main menu reached - stopping here (Stop at main menu is on).")
                        continue
                    }
                    pr := FindPracticeTile(full)
                    if (pr.found) {
                        LogFallback("PRACTICE", menu)
                        ClickLineObj(pr), practiceClicked := true
                        Log("Clicked PRACTICE (whole-screen read)")
                        Sleep, 1500
                        continue
                    }
                }
            } else {
                menu := ScanWin("gspro", "configuration")
                if (menu.found && IsPracticeRangeScreen(menu)) {
                    tile := FindPracticeRangeTile(menu)
                    if (tile.found) {
                        ClickLineObj(tile), rangeClicked := true
                        Log("Clicked PRACTICE RANGE tile (" tile.text ") at " (tile.x + tile.w // 2) "," (tile.y + tile.h // 2))
                        Sleep, 1500
                        continue
                    }
                    if (!dbgRangeLogged) {
                        dbgRangeLogged := true
                        Log("On practice-range screen but tile not located. GSPro text read as:`n" SubStr(menu.text, 1, 1400))
                    }
                }
                if (GSProWindowOpen() && IsPracticeRangeScreen(full)) {
                    tile := FindPracticeRangeTile(full)
                    if (tile.found) {
                        LogFallback("PRACTICE RANGE", menu)
                        ClickLineObj(tile), rangeClicked := true
                        Log("Clicked PRACTICE RANGE tile (whole-screen read)")
                        Sleep, 1500
                        continue
                    }
                }
            }
        }

        ; --- 2) ProTee popup (handled after GSPro nav, per real behavior) ---
        pt := ScanProTee()
        if (pt.HasKey("win") && PeekDue() && ProTeeHidden(pt.win))
            pt := PeekProTee(pt.win)
        if (IsTroubleshootPopup(pt)) {
            SetBannerStatus("Reconnecting the launch monitor - one moment")
            DoConnectionFix()
            SetBannerStatus("Getting the bay ready")
            ; The time a reconnect takes (power-cycle, TRY CONNECTION, waiting for
            ; FINDING BALL) counts against neither the Connected wait nor the
            ; 3 minutes GSPro gets to come back after a restart - like an update.
            if (connWaitStart)
                connWaitStart := A_TickCount
            if (connRelaunchTick)
                connRelaunchTick := A_TickCount
            if (connWarnTick)
                connWarnTick := A_TickCount
            gsproWaitTick := A_TickCount
            Sleep, 500
            continue
        }

        ; --- 2a) ProTee's "This device is already connected." box on its own
        ;     (the popup behind it not readable): OK, then the popup's CLOSE and
        ;     the Settings X like after any reconnect.
        if (alreadyClicks < 3 && pt.HasKey("win") && IsAlreadyConnected(pt)) {
            alreadyClicks++
            if (AcceptAlreadyConnected(pt))
                FinishConnect()
            continue
        }

        ; --- 2b) ProTee's Settings panel still open while the launch monitor is
        ;     ready (left behind by a reconnect, or opened by ProTee itself): close
        ;     it with its X before finishing. Only on the ProTee window itself, and
        ;     only when its own menu is clearly showing. Two tries per run, each
        ;     with up to 3 checked clicks; after that the sequence finishes anyway.
        if (settingsCloses < 2 && pt.HasKey("win") && StatusSeen(pt) && IsSettingsPanel(pt, true)) {
            settingsCloses++
            Log("ProTee's Settings panel is open while the launch monitor is ready - closing it (" settingsCloses " of 2).")
            CloseSettingsPage(pt)
            continue
        }

        ; --- 2c) ProTee's "connector could not be found" warning is still up
        ;     although the connector is Connected (it linked up after the warning
        ;     came): click its OK so the ProTee screen is left clean.
        if (warnOkClicks < 2 && pt.HasKey("win") && (connOk || !WaitConnected) && IsConnectorWarning(pt)) {
            okb := FindWarningOk(pt)
            if (okb.found && PointIsProTee(okb.x + okb.w // 2, okb.y + okb.h // 2)) {
                warnOkClicks++
                ClickLineObj(okb)
                Log("Clicked OK on ProTee's connector warning (ProTee United VX is Connected)"
                  . (okb.how = "position" ? " - the button's text was not read, so by its place under the warning, at " (okb.x + okb.w // 2) "," (okb.y + okb.h // 2) "." : "."))
                Sleep, 800
                continue
            }
        }

        NoteUnknownProTeeBox(pt)

        ; --- 3) done: status good AND range (or menu) up -> click profile tab -> exit ---
        if ((rangeClicked || menuReady) && StatusSeen(pt)) {
            if (ProfileName != "" && !johnClicked) {
                jl := FindTab(pt, ProfileName)
                if (!jl.found)
                    jl := FindTab(ProTeeTopBand(pt), ProfileName)
                if (jl.found) {
                    ClickLineObj(jl), johnClicked := true
                    Log("Clicked profile tab: " ProfileName)
                    Sleep, 800
                    continue
                }
                ; Everything else is ready. A tab that isn't there (renamed, or a
                ; typo in Setup) must not hold the bay until the overall timeout.
                if (!tabWaitTick)
                    tabWaitTick := A_TickCount
                else if (!tabSkipped && (A_TickCount - tabWaitTick) > TabWaitSec * 1000) {
                    tabSkipped := true
                    Log("The profile tab """ ProfileName """ was not found on the ProTee window in " TabWaitSec " s - finishing without it. Check the name in Setup.")
                }
            }
            if (johnClicked || tabSkipped || ProfileName = "") {
                FinishUp(menuReady)
                RememberProTeePath(SimApps())
                Log("=== Sequence complete ===")
                Quit()
            }
        }

        ; Nothing written for 30 s: say what the start is waiting on, so a start
        ; that sits still explains itself in the log (10 such lines a run at most).
        if (waitNotes < 10 && (A_TickCount - gLastLogTick) > 30000) {
            waitNotes++
            Log(WaitingNote(full, pt))
        }

        Sleep, %ScanGapMs%
    }
}

; Only the lines of a read that hold a word (never the whole screen: a desktop
; or a browser may be showing), at most `most` of them, 120 characters each.
LinesWith(scan, word, most := 6) {
    out := "", n := 0
    for i, ln in scan.lines {
        if (!InStr(LowerStr(ln.text), word))
            continue
        out .= "  " SubStr(ln.text, 1, 120) "`n"
        if (++n >= most)
            break
    }
    return out
}

; One line on what the start is waiting for and what it can see right now.
WaitingNote(full, pt) {
    global
    local what, c, g, cs, wr
    if (!rangeClicked && !menuReady) {
        if (!playClicked)
            what := "GSPro's Configuration window or its main menu to show"
        else if (!practiceClicked)
            what := (WaitConnected && !connOk) ? "the ProTee United VX window to say Connected" : "GSPro's main menu (PRACTICE)"
        else
            what := "GSPro's practice screen (the PRACTICE RANGE tile)"
    } else if (!StatusSeen(pt))
        what := "ProTee Labs to show FINDING BALL / READY FOR SHOT"
    else
        what := "the profile tab """ ProfileName """ on the ProTee window"
    c := GSProCover()
    g := !c.found ? (GSProWindowOpen() ? "open" : "not open") : c.covered ? c.why : "open and in front"
    cs := ConnectorStatus(full)
    wr := (ProTeeTitle != "") ? FindProTeeWindow() : {found: false}
    return "Still waiting for " what ". GSPro's window: " g ". ProTee United VX: " ConnectorDesc(cs)
         . ". ProTee window: " (wr.found ? wr.w "x" wr.h " at " wr.x "," wr.y : "not found") "."
}

; GSPRO IS OPEN BUT CAN'T BE SEEN.
; Seen on a bay: GSPro's window ended up behind another program's full-screen
; window (the bay's game menu) while AutoStart was reconnecting the launch
; monitor on the other screen. GSPro's menu was there, but nothing on screen
; showed it, so the start sat still. GSProCover says whether GSPro's main
; window is minimized, or other programs' windows hold more of it than it does
; itself (9 spots across the window are checked). ProTee Labs, the ProTee
; United VX window and AutoStart's own strip don't count: they belong there.
GSProCover() {
    r := {found: false, covered: false, why: "", hwnd: 0}
    UseRealPixels()
    g := 0
    WinGet, idList, List
    Loop, %idList% {
        id := idList%A_Index%
        WinGetTitle, t, ahk_id %id%
        if (t = "" || InStr(LowerStr(t), "configuration"))
            continue
        WinGet, exe, ProcessName, ahk_id %id%
        if (SimRole(t, exe) != "GSPro")
            continue
        g := id
        break
    }
    if (!g)
        return r
    r.found := true, r.hwnd := g
    WinGet, mm, MinMax, ahk_id %g%
    if (mm = -1) {
        r.covered := true, r.why := "minimized"
        return r
    }
    WinGetPos, gx, gy, gw, gh, ahk_id %g%
    WinGet, gPid, PID, ahk_id %g%
    me := DllCall("GetCurrentProcessId", "UInt")
    own := 0, foreign := 0, by := ""
    for i, fx in [0.2, 0.5, 0.8] {
        for j, fy in [0.2, 0.5, 0.8] {
            px := gx + Round(gw * fx), py := gy + Round(gh * fy)
            h := DllCall("WindowFromPoint", "Int64", (py << 32) | (px & 0xFFFFFFFF), "Ptr")
            if (!h)
                continue
            root := DllCall("GetAncestor", "Ptr", h, "UInt", 2, "Ptr")     ; GA_ROOT
            if (root)
                h := root
            WinGet, pid, PID, ahk_id %h%
            if (pid = gPid) {
                own++
                continue
            }
            if (pid = me)
                continue
            WinGetTitle, tt, ahk_id %h%
            WinGet, ee, ProcessName, ahk_id %h%
            if (SimRole(tt, ee) != "")
                continue
            foreign++
            if (by = "")
                by := ee
        }
    }
    if (foreign >= 3 && foreign > own)
        r.covered := true, r.why := "behind another program's window (" by ")"
    return r
}

; When GSPro has been out of sight for 5 s, bring it to the front - what the
; end of every start does anyway. Not while GSPro's Configuration window is
; up, and not while the ProTee United VX window is still on its way to
; Connected (bringing GSPro forward drops that window behind it). Three times
; a run at most, 15 s apart, so it can never turn into a tug-of-war with a
; window that insists on staying on top.
UncoverGSPro(full) {
    global WaitConnected, connOk, coverTick, coverFixes, coverLastTick
    if (coverFixes >= 3)
        return false
    c := GSProCover()
    if (!c.covered || WinRectByTitle("gspro configuration").found) {
        coverTick := 0
        return false
    }
    if (!coverTick)
        coverTick := A_TickCount
    if ((A_TickCount - coverTick) < 5000 || (coverLastTick && (A_TickCount - coverLastTick) < 15000))
        return false
    if (WaitConnected && !connOk) {
        cs := ConnectorStatus(full)
        if (cs.window && !cs.connected)
            return false
    }
    coverFixes++, coverLastTick := A_TickCount, coverTick := 0
    ; Two ways, both asked: make GSPro the active window (what the end of every
    ; start does), and put it at the top of the stack of windows.
    WinActivate, % "ahk_id " c.hwnd
    WinSet, Top,, % "ahk_id " c.hwnd
    Sleep, 800
    c2 := GSProCover()
    Log("GSPro's window was " c.why " - brought it to the front (" coverFixes " of 3)"
      . (c2.covered ? ", but it is still " c2.why "." : "."))
    return true
}

; Every clock of the run stands still for el ms: the overall timeout, the 3
; minutes GSPro gets to open, the wait for Connected, the warning's grace, the
; profile tab's 45 s and the grace after a full reset. Used while GSPro installs
; an update and while another program's screen covers the golf software.
HoldClocks(el) {
    global
    pausedMs += el
    gsproWaitTick := Min(gsproWaitTick + el, A_TickCount)
    if (connWaitStart)
        connWaitStart += el
    if (connRelaunchTick)
        connRelaunchTick += el
    if (connWarnTick)
        connWarnTick += el
    if (tabWaitTick)
        tabWaitTick += el
    if (gResetPowerTick)
        gResetPowerTick += el
    coverTick := 0
}

; A FULL-SCREEN WINDOW FROM ANOTHER PROGRAM COVERS THE GOLF SOFTWARE.
; A bay screen between bookings (a booking system's "bay reserved" screen) is
; a window set to stay on top of everything, the size of a whole screen.
; Looked at on the screens the golf software uses - GSPro's and ProTee Labs'
; windows, or the main screen before either is open - at 9 spots across each:
; a golf window is covered when most of its spots belong to stay-on-top windows
; of other programs that fill their screen, and one covered golf window is
; enough (a bay screen may sit on GSPro's screen only). AutoStart's own banner and the golf software
; (GSPro, ProTee Labs, the ProTee United VX window) never count, and a small
; stay-on-top window (a cheat sheet, a popup) is never most of the spots. A
; normal window over GSPro (a launcher's "Opening..." screen) is not this: it
; is brought behind GSPro instead (UncoverGSPro).
BayBlocked() {
    global ProTeeTitle
    r := {blocked: false, who: ""}
    UseRealPixels()
    me := DllCall("GetCurrentProcessId", "UInt")
    areas := []
    for i, wr in [WinRectByTitle("gspro", "configuration"), WinRectByTitle("gspro configuration")
                , (ProTeeTitle != "") ? FindProTeeWindow() : {found: false}] {
        if (!wr.found || wr.w < 200 || wr.h < 150)
            continue
        WinGet, mm, MinMax, % "ahk_id " wr.hwnd
        if (mm != -1)
            areas.Push(wr)
    }
    if (!areas.Length()) {
        SysGet, prim, MonitorPrimary
        SysGet, m, Monitor, %prim%
        areas.Push({x: mLeft, y: mTop, w: mRight - mLeft, h: mBottom - mTop})
    }
    ; Each golf window on its own: a bay screen may cover only the screen GSPro is on
    ; (or only ProTee Labs' screen), and either is enough to stop the start.
    seen := {}
    for i, a in areas {
        total := 0, hits := 0
        for j, fx in [0.2, 0.5, 0.8] {
            for k, fy in [0.2, 0.5, 0.8] {
                px := a.x + Round(a.w * fx), py := a.y + Round(a.h * fy)
                h := DllCall("WindowFromPoint", "Int64", (py << 32) | (px & 0xFFFFFFFF), "Ptr")
                if (!h)
                    continue
                root := DllCall("GetAncestor", "Ptr", h, "UInt", 2, "Ptr")      ; GA_ROOT
                if (root)
                    h := root
                if (!seen.HasKey(h)) {
                    WinGet, pid, PID, ahk_id %h%
                    WinGetTitle, tt, ahk_id %h%
                    WinGet, ee, ProcessName, ahk_id %h%
                    WinGet, ex, ExStyle, ahk_id %h%
                    WinGetPos, wx, wy, ww, wh, ahk_id %h%
                    mon := MonitorOf(wx + ww // 2, wy + wh // 2)
                    fills := (ww * wh) >= 0.9 * (mon.w * mon.h)
                    ; golf by its window AND its program (a bay screen titled "ProTee 1 reserved"
                    ; is not ProTee Labs); a see-through overlay (WS_EX_TRANSPARENT) covers nothing
                    golf := (SimRole(tt, ee) != "") && RegExMatch(LowerStr(ee), "protee|gsp")
                    seen[h] := {mine: (pid = me), golf: golf, blocks: ((ex & 0x8) && !(ex & 0x20) && fills), exe: ee}
                }
                v := seen[h]
                if (v.mine)
                    continue
                total++
                if (v.golf || !v.blocks)
                    continue
                hits++
                if (r.who = "")
                    r.who := v.exe
            }
        }
        if (total >= 3 && hits * 2 > total)
            r.blocked := true
    }
    return r
}

; ONE SCREEN: PROTEE LABS BEHIND GSPRO.
; On a PC with one screen (or two screens showing the same picture) GSPro
; covers ProTee Labs, so ProTee's status (FINDING BALL), its player tab and its
; connection popup can never be read, and the start can never finish. When most
; of the ProTee window is behind other windows (or it is minimized), AutoStart
; brings ProTee Labs to the front for a moment, reads it, and puts GSPro back.
; Before GSPro is on the range (or the menu) that look comes every 30 s, to
; catch ProTee's connection popup; once it is, ProTee Labs stays in front until
; its status is read, and the finish puts GSPro back in front. Where ProTee Labs
; has a screen of its own it is never hidden and none of this happens.
ProTeeHidden(wr) {
    if (!IsObject(wr) || !wr.found)
        return false
    WinGet, mm, MinMax, % "ahk_id " wr.hwnd
    if (mm = -1)
        return true
    me := DllCall("GetCurrentProcessId", "UInt")
    WinGet, ppid, PID, % "ahk_id " wr.hwnd
    other := 0
    for j, fx in [0.2, 0.5, 0.8] {
        for k, fy in [0.2, 0.5, 0.8] {
            px := wr.x + Round(wr.w * fx), py := wr.y + Round(wr.h * fy)
            h := DllCall("WindowFromPoint", "Int64", (py << 32) | (px & 0xFFFFFFFF), "Ptr")
            if (!h)
                continue
            root := DllCall("GetAncestor", "Ptr", h, "UInt", 2, "Ptr")
            if (root)
                h := root
            WinGet, pid, PID, ahk_id %h%
            if (pid = me || pid = ppid)
                continue
            WinGetTitle, tt, ahk_id %h%
            WinGet, ee, ProcessName, ahk_id %h%
            if (SimRole(tt, ee) = "ProTee United VX")       ; the small connector window belongs over it
                continue
            other++
        }
    }
    return other >= 5
}

PeekDue() {
    global rangeClicked, menuReady, gPeekOn, gPeekTick
    if (rangeClicked || menuReady)
        return true
    return !gPeekOn && (!gPeekTick || (A_TickCount - gPeekTick) >= 30000)
}

PeekProTee(wr) {
    global gPeekOn, gPeekTick, gPeekLogged, gPeeks
    if (!gPeekLogged) {
        gPeekLogged := true
        Log("ProTee Labs is behind other windows (one screen, two screens showing the same picture, or another program's window over it)"
          . " - bringing it to the front for a moment to read it; GSPro goes back in front after.")
    }
    WinGet, mm, MinMax, % "ahk_id " wr.hwnd
    if (mm = -1)
        WinRestore, % "ahk_id " wr.hwnd
    WinActivate, % "ahk_id " wr.hwnd
    WinSet, Top,, % "ahk_id " wr.hwnd
    gPeekOn := true, gPeekTick := A_TickCount, gPeeks++
    Sleep, 800
    return ScanProTee()
}

GSProBackInFront() {
    global gPeekOn
    if (!gPeekOn)
        return
    gPeekOn := false
    c := GSProCover()
    if (!c.found)
        return
    WinActivate, % "ahk_id " c.hwnd
    WinSet, Top,, % "ahk_id " c.hwnd
    Sleep, 400
}

; ProTee's status and its player tabs sit in small letters along the top of its
; window - about 10 to 14 pixels tall on a 1080p screen, where Windows' reader
; misses a letter now and then. When the window read does not show what is
; needed, that strip is read again on its own, enlarged so the letters are about
; 24 pixels or more (2x at 4K, 3x below), once per window read.
ProTeeTopBand(pt) {
    if (!pt.HasKey("win") || !IsObject(pt.win) || !pt.win.found)
        return {lines: [], text: "", lc: ""}
    global gOcrMax
    if (!pt.HasKey("band")) {
        wr := pt.win
        bh := Max(40, Round(wr.h * 0.10))
        sc := (wr.h >= 1800) ? 2 : 3
        while (sc > 1 && gOcrMax && wr.w * sc > gOcrMax)   ; a very wide window: no bigger than the reader takes
            sc--
        if (sc < 2) {
            pt.band := {lines: [], text: "", lc: "", win: wr}
            return pt.band
        }
        o := OcrRegion(wr.x, wr.y, wr.w, bh, sc)
        pt.band := {lines: o.lines, text: o.text, lc: LowerStr(o.text), win: wr}
    }
    return pt.band
}

; FINDING BALL / READY FOR SHOT in the window read, or else in its top strip read enlarged.
StatusSeen(pt) {
    if (StatusGood(pt))
        return true
    b := ProTeeTopBand(pt)
    return b.text != "" && StatusGood(b)
}

; WHAT THE READER SEES, FORGIVINGLY.
; Windows' reader now and then takes an l or a 1 for an I, or a 0 for an O, and
; breaks a line in two. Fold() makes those the same on both sides - the words
; looked for and the words read - and keeps words whole, so "connected" never
; matches inside "disconnected". Says(scan, "finding ball") is the check.
Fold(t) {
    t := LowerStr(t)
    t := RegExReplace(t, "[1|!l]", "i")
    t := StrReplace(t, "0", "o")
    t := RegExReplace(t, "[^a-z]+", " ")
    return " " Trim(t) " "
}

Says(scan, phrase) {
    if (!IsObject(scan))
        return false
    if (!scan.HasKey("fold"))
        scan.fold := Fold((scan.HasKey("text") && scan.text != "") ? scan.text : scan.lc)
    return InStr(scan.fold, Fold(phrase)) ? true : false
}

; A BOX IN PROTEE LABS AUTOSTART DOES NOT KNOW. ProTee keeps adding messages (its
; Dec 2026 beta: "better VX error handling"). Its words go into the log once,
; nothing is clicked on it, so the next version can learn it. 3 per start at most.
NoteUnknownProTeeBox(pt) {
    global gUnknownBoxes
    if (!pt.HasKey("win") || gUnknownBoxes.Count() >= 3)
        return
    if (!(Says(pt, "warning") || Says(pt, "error") || Says(pt, "failed") || Says(pt, "unable")))
        return
    if (IsTroubleshootPopup(pt) || IsConnectorWarning(pt) || IsAlreadyConnected(pt))
        return
    lines := "", n := 0
    for i, ln in pt.lines {
        if (!RegExMatch(LowerStr(ln.text), "warning|error|failed|unable|try again|retry|cancel|^\s*ok\s*$"))
            continue
        lines .= "  " SubStr(ln.text, 1, 120) "`n"
        if (++n >= 8)
            break
    }
    if (lines = "" || gUnknownBoxes.HasKey(lines))
        return
    gUnknownBoxes[lines] := 1
    Log("ProTee Labs shows a message AutoStart does not know (nothing is clicked on it). Its words:`n" lines)
}

; Everything a run (or a restart) starts from.
ResetSequenceState() {
    global
    startTick := A_TickCount, pausedMs := 0
    playClicked := false, practiceClicked := false, rangeClicked := false, menuReady := false
    johnClicked := false, dbgRangeLogged := false, dbgMenuLogged := false
    dbgUpdLogged := false, dbgFallbackLogged := false, dbgPlayLogged := false
    connOk := false, connWaitStart := 0, connLastText := "", connLogs := 0
    cfgSeenTick := 0, settingsCloses := 0, connWarnTick := 0, warnOkClicks := 0
    gsproWaitTick := A_TickCount, tabWaitTick := 0, tabSkipped := false
    gsUpdTick := 0, gsUpdMs := 0
    coverTick := 0, coverLastTick := 0, alreadyClicks := 0
    gBlockTick := 0, gBlockMs := 0, gBlockRelock := false, gPeekOn := false, gPeekTick := 0, gPeekLogged := false, gPeeks := 0
    gUnknownBoxes := {}
}

; Every end of a run goes through here. The mouse and keyboard are given back
; and the banner removed BEFORE the program closes, so a slow close can never
; keep the bay paused; the window title tells the watchdog the run is over.
Quit() {
    global gInputLocked
    if (gInputLocked)
        LockInput(false)
    Gui, Banner:Destroy
    DllCall("SetWindowText", "Ptr", A_ScriptHwnd, "Str", "BA AutoStart finished")
    ExitApp
}

; The restart ladder, shared by everything that can go wrong. Returns true when
; a restart was started (the run begins again from GSPro's start), false when
; none is left.
;   lastResort = false: the next step - the plain restart(s) first, the one
;                       with a power-cycle of the launch monitor last.
;   lastResort = true : straight to the last step (the full reset).
NextRestart(why, lastResort := false) {
    global connRestarts, ConnectRestarts
    allowed := ConnRestartsAllowed()
    if (connRestarts >= allowed)
        return false
    connRestarts := lastResort ? allowed : connRestarts + 1
    deep := connRestarts > ConnectRestarts          ; the plain restart(s) are used up
    Log(why " Restart " connRestarts " of " allowed (deep ? ", this time with a power-cycle of the launch monitor" : "")
      . ": closing GSPro, the connector and ProTee Labs, then starting ProTee Labs again.")
    RestartSimApps(deep)
    return true
}


; ===========================================================================
;  WAIT FOR CONNECTED - the ProTee United VX connector window shows "Waiting
;  for LM to connect" until ProTee Labs links up, then "Connected". Nothing is
;  clicked in GSPro before that: the first GSPro click brings GSPro to the front
;  and drops the connector window behind it, where it stays open. If it hasn't
;  said Connected within ConnectWaitSec, GSPro, the connector and ProTee Labs are
;  closed and started again (ConnectRestarts times). Still not Connected and a
;  Shelly plug is set -> one more restart, this time with a power-cycle of the
;  launch monitor while everything is closed (RestartPowerCycle). After that ->
;  alert + stop. ProTee Labs' own "connector could not be found" warning brings
;  the next restart forward to WarnRestartSec after it shows.
;  The red "Not Ready" button is ignored: it stays red until a ball is down.
; ===========================================================================
ConnectorReady(full, atPlay := false) {
    global WaitConnected, ConnectWaitSec, ConnectRestarts, WarnRestartSec
    global connOk, connWaitStart, connRestarts, connLastText, connLogs, connRelaunchTick, connWarnTick
    if (!WaitConnected || connOk)
        return true
    ws := (ConnectWaitSec + 0 >= 20) ? ConnectWaitSec + 0 : 120       ; a blank or odd entry in Setup -> 120
    allowed := ConnRestartsAllowed()
    cs := ConnectorStatus(full)
    if (cs.connected) {
        ; Look twice before trusting it: a fresh read a moment later must say
        ; Connected too, so a flicker or a one-off misread never starts GSPro early.
        Sleep, 700
        c2 := ConnectorStatus()
        if (!c2.connected && cs.via = "the whole-screen read")
            c2 := ConnectorStatus(ScanScreen())
        if (c2.connected) {
            connOk := true, connRelaunchTick := 0
            SetBannerStatus("Launch monitor connected - getting the bay ready")
            Log("ProTee United VX says Connected" (connWaitStart ? " after " (A_TickCount - connWaitStart) // 1000 " s" : "")
              . " (read from " cs.via ", confirmed from " c2.via ") - going on with GSPro.")
            return true
        }
        if (++connLogs <= 8)
            Log("ProTee United VX read Connected once (from " cs.via ") but not on the second look - still waiting.")
        cs := c2
    }
    if (atPlay && !cs.window)
        return true                        ; older GSPro: the connector opens after Play
    desc := ConnectorDesc(cs)
    if (!connWaitStart) {
        ; Start the clock once there is something to wait on: the connector window,
        ; or the GSPro main menu (GSPro still loading doesn't count).
        if (!cs.window && !(GSProWindowOpen() && IsGSProMenu(full)))
            return false
        connWaitStart := A_TickCount, connLastText := desc, connRelaunchTick := 0
        RememberProTeePath(SimApps())
        Log("Waiting for the ProTee United VX connector to say Connected before clicking anything in GSPro"
          . " (up to " ws " s). It says: " desc)
    } else if (desc != connLastText) {
        connLastText := desc
        if (++connLogs <= 8)
            Log("ProTee United VX now says: " desc)
    }
    SetBannerStatus("Waiting for the launch monitor to connect")
    ; ProTee Labs' own warning "GSPro's ProTee VX connector could not be found":
    ; ProTee Labs has given up looking for the connector, so the rest of the
    ; wait would be wasted. A short grace in case it links up anyway, then the
    ; restart (if one is left).
    if (!connWarnTick && IsConnectorWarning(full)) {
        connWarnTick := A_TickCount
        Log("ProTee Labs shows its warning that GSPro's ProTee VX connector could not be found."
          . (connRestarts < allowed ? " If ProTee United VX still does not say Connected in " WarnRestartSec " s, the golf software is restarted."
                                            : " No restart is left - waiting out the rest of the " ws " s."))
    }
    warnDue := connWarnTick && connRestarts < allowed && (A_TickCount - connWarnTick >= WarnRestartSec * 1000)
    if (!warnDue && A_TickCount - connWaitStart < ws * 1000)
        return false
    if (NextRestart((warnDue ? "ProTee's connector warning has been up " (A_TickCount - connWarnTick) // 1000 " s and ProTee United VX still does not say Connected"
                             : "ProTee United VX did not say Connected within " ws " s") " (it says: " desc ")."))
        return false
    Alert("ProTee United VX never said Connected"
        . (allowed > ConnectRestarts ? ", even after a restart and a restart with a power-cycle" : allowed > 0 ? ", even after a restart" : "")
        . " - bay needs a look")
    Quit()
}

; Restarts a start may use: the plain ones, plus one with a power-cycle of the
; launch monitor when a Shelly plug is set and that step is switched on. None
; at all when the Connected wait is unticked in Setup (that box is the switch
; for the restarts).
ConnRestartsAllowed() {
    global ConnectRestarts, RestartPowerCycle, ShellyIP, WaitConnected
    if (!WaitConnected || ConnectRestarts < 1)
        return 0
    return ConnectRestarts + ((RestartPowerCycle && ShellyIP != "") ? 1 : 0)
}

ConnectorDesc(cs) {
    if (!cs.window)
        return "(its window is not open)"
    if (cs.text = "")
        return "(nothing readable - the window may be covered)"
    return """" cs.text """"
}

; Read the connector's status, most direct way first:
;   1. its status label, asked of Windows - works even with GSPro on top of it;
;   2. a double-size read of its window off the screen;
;   3. the whole-screen read the loop already took (pass it as full) - covers a
;      window whose position Windows reports wrongly (mixed display scaling).
; The screen reads only count a "Connected" sitting on the connector's own
; button row, between Launch Advanced and Clear Settings.
ConnectorStatus(full := "") {
    r := {window: false, connected: false, text: "", via: "", hwnd: 0}
    cw := WinRectByTitle("protee united")
    if (!cw.found)
        return r
    r.window := true, r.hwnd := cw.hwnd
    lb := ConnectorLabel(cw.hwnd)
    if (lb.found) {
        r.connected := lb.connected, r.text := lb.text, r.via := "its status label"
        return r
    }
    ; The window read is the sharper one: when it finds the button row, its
    ; answer stands. The whole-screen read is only used when it doesn't.
    sr := ConnectorScreenRead(cw)
    if (sr.found) {
        r.connected := sr.connected, r.text := sr.text, r.via := "a screen read of its window"
        return r
    }
    if (IsObject(full)) {
        fr := ConnectorRowRead(full.lines)
        if (fr.found)
            r.connected := fr.connected, r.text := fr.text, r.via := "the whole-screen read"
    }
    return r
}

; The connector window off the screen, at double size (its status text is
; small and grey).
ConnectorScreenRead(cw) {
    sc := (cw.w * 2 <= 4000 && cw.h * 2 <= 4000) ? 2 : 1
    o := OcrRegion(cw.x, cw.y, cw.w, cw.h, sc)
    return ConnectorRowRead(o.lines)
}

; Find the connector's button row (Launch Advanced ... Clear Settings, Not Ready)
; in a screen read and read the status that sits on it, between those buttons.
; found = the row was seen. A "Connected" anywhere else on screen never counts.
ConnectorRowRead(lines) {
    res := {found: false, connected: false, text: ""}
    la := "", cs := "", all := []
    for i, ln in lines {
        ws := ln.words, n := ws.Length()
        for j, w in ws {
            t := NormWord(w.text), nx := (j < n) ? NormWord(ws[j + 1].text) : ""
            all.Push({w: w, t: t, prev: (j > 1) ? NormWord(ws[j - 1].text) : ""})
            if (t = NormWord("launch") && nx = NormWord("advanced") && !IsObject(la))
                la := WordBox(w, ws[j + 1])
            if (t = NormWord("clear") && nx = NormWord("settings") && !IsObject(cs))
                cs := WordBox(w, ws[j + 1])
        }
    }
    if (!IsObject(la) && !IsObject(cs))
        return res
    res.found := true
    ref := IsObject(la) ? la : cs
    cy := ref.y + ref.h // 2, band := Max(Round(ref.h * 1.2), 14)
    for i, a in all {
        w := a.w
        if (Abs(w.y + w.h // 2 - cy) > band)
            continue
        if (IsObject(la) && w.x < la.x + la.w)
            continue
        if (IsObject(cs) && w.x + w.w > cs.x)
            continue
        if (a.t = "waiting" && res.text = "")
            res.text := "Waiting for LM to connect"
        if (LooksConnected(a.t) && a.prev != "not") {
            res.connected := true, res.text := "Connected"
            return res
        }
    }
    return res
}

; "connected" as read off the screen, allowing one wrong, missing or extra
; letter (OCR slips) - but never "connect", "connecting" or "disconnected".
LooksConnected(t) {
    if (t = "connected")
        return true
    if (StrLen(t) < 8 || StrLen(t) > 10 || SubStr(t, 1, 4) != "conn")
        return false
    return (EditDistance(t, "connected") <= 1)
}

EditDistance(a, b) {
    la := StrLen(a), lb := StrLen(b), prev := []
    Loop, % lb + 1
        prev[A_Index] := A_Index - 1
    Loop, %la% {
        i := A_Index, cur := [i], ca := SubStr(a, i, 1)
        Loop, %lb% {
            j := A_Index
            cost := (ca == SubStr(b, j, 1)) ? 0 : 1
            cur[j + 1] := Min(prev[j + 1] + 1, cur[j] + 1, prev[j] + cost)
        }
        prev := cur
    }
    return prev[lb + 1]
}

; The connector window's status label, asked of Windows: "Connected" (also
; "Connected." or "Connected to ..."), or a not-yet text ("Waiting for LM to
; connect", "Connecting...", "Disconnected", "Not connected"). Short labels
; only, so a log box that mentions "connected" can never count. A label on the
; page that is showing wins over one on a hidden tab.
ConnectorLabel(hwnd) {
    hidden := {found: false}
    if (!WindowResponds(hwnd))             ; busy or hung: never wait on it - the screen read takes over
        return hidden
    WinGet, cl, ControlList, ahk_id %hwnd%
    Loop, Parse, cl, `n
    {
        ctl := A_LoopField
        if (ctl = "")
            continue
        ControlGetText, txt, %ctl%, ahk_id %hwnd%
        t := LowerStr(Trim(txt, " `t`r`n.!"))
        if (t = "" || StrLen(t) > 40)
            continue
        if (InStr(t, "waiting for") || InStr(t, "to connect") || InStr(t, "connecting")
              || InStr(t, "disconnected") || InStr(t, "not connected"))
            ok := false
        else if (RegExMatch(t, "^connected\b"))
            ok := true
        else
            continue
        ControlGet, ch, Hwnd,, %ctl%, ahk_id %hwnd%
        r := {found: true, connected: ok, text: Trim(txt), ctl: ctl}
        if (ch && DllCall("IsWindowVisible", "Ptr", ch))
            return r
        if (!hidden.found)
            hidden := r
    }
    return hidden
}

; Close GSPro, the ProTee United VX connector and ProTee Labs (and anything
; still running from their folders), give Windows RestartSettleSec to let go of
; them, then start ProTee Labs again - it opens GSPro, just like at boot - and
; run the clicks from the top. The launch monitor itself is left alone.
RestartSimApps(powerCycle := false) {
    global connRelaunchTick, RestartSettleSec, OnSec, gResetPowerTick
    SetBannerStatus("Restarting the golf software - one moment")
    apps := SimApps()
    RememberProTeePath(apps)
    protee := (apps.protee != "") ? apps.protee : SavedPath("ProTeeLabsPath")
    if (protee = "") {                     ; can't start it again -> leave everything as it is
        Alert("AutoStart can't find ProTee Labs to restart it - bay needs a look")
        Quit()
    }
    left := CloseSimApps(apps)
    if (left.protee) {
        Alert("AutoStart could not close ProTee Labs to restart it - bay needs a look")
        Quit()
    }
    CloseLeftovers(apps, protee)
    settle := RestartSettleSec
    if (powerCycle) {
        ; The plain restart didn't help: with everything closed, switch the launch
        ; monitor off and on as well, so ProTee Labs comes back to a fresh one.
        Log("Restart: power-cycling the launch monitor with the Shelly plug while everything is closed.")
        pc := PowerCycleShelly()
        if (pc = "unreachable") {
            Log("Restart: the Shelly plug can't be reached - going on with the restart without the power-cycle.")
            ShellyUnreachableAlert()
        } else if (pc = "ok") {
            gResetPowerTick := A_TickCount
            if (OnSec > settle)
                settle := OnSec            ; give the launch monitor its start-up time
        }
    }
    Log("Restart: everything is closed - waiting " settle " s before starting ProTee Labs again.")
    Sleep, % settle * 1000
    LaunchProgram(protee)
    Log("Restart: started ProTee Labs again (" protee ") - it opens GSPro.")
    ResetSequenceState()
    connRelaunchTick := A_TickCount        ; GSPro must be back within 3 min (see the loop)
}

; Ask each program to close (GSPro first, ProTee Labs last), give them 8 s, then
; end whatever is still running. Returns what could not be closed.
CloseSimApps(apps) {
    asked := ""
    for i, role in ["GSPro", "ProTee United VX", "ProTee Labs"] {
        for j, p in apps.list {
            if (!p.roles.HasKey(role) || p.asked)
                continue
            p.asked := true
            for k, id in p.wins
                WinClose, ahk_id %id%
            asked .= (asked = "" ? "" : ", ") role " (" p.exe ")"
        }
    }
    Log("Restart: closing " (asked = "" ? "nothing - none of them is running" : asked) ".")
    t0 := A_TickCount
    while (A_TickCount - t0 < 8000 && SimAppsAlive(apps))
        Sleep, 500
    for j, p in apps.list {
        Process, Exist, % p.pid
        if (ErrorLevel)
            Process, Close, % p.pid
    }
    t0 := A_TickCount
    while (A_TickCount - t0 < 5000 && SimAppsAlive(apps))
        Sleep, 500
    res := {protee: false, names: ""}
    for j, p in apps.list {
        Process, Exist, % p.pid
        if (!ErrorLevel)
            continue
        for role in p.roles {
            res.names .= (res.names = "" ? "" : ", ") role
            if (role = "ProTee Labs")
                res.protee := true
        }
    }
    if (res.names != "")
        Log("Restart: could not close " res.names " - it may be running as administrator.")
    return res
}

SimAppsAlive(apps) {
    for j, p in apps.list {
        Process, Exist, % p.pid
        if (ErrorLevel)
            return true
    }
    return false
}

; The programs a restart closes and reopens, found by their window titles:
; GSPro (main and Configuration windows), the ProTee United VX connector and
; ProTee Labs. Never a browser, Explorer or an AutoHotkey program (this one
; included), whatever its window says. Also works out where ProTee Labs lives,
; so it can be started again.
SimApps() {
    me := DllCall("GetCurrentProcessId")
    apps := {list: [], byPid: {}, protee: ""}
    dhw := A_DetectHiddenWindows
    Loop, 2 {
        visible := (A_Index = 1)                   ; pass 1: on-screen windows; pass 2: hidden ones too
        DetectHiddenWindows, % visible ? "Off" : "On"
        WinGet, ids, List
        Loop, %ids% {
            id := ids%A_Index%
            WinGetTitle, t, ahk_id %id%
            if (t = "")
                continue
            WinGet, pid, PID, ahk_id %id%
            if (!pid || pid = me)
                continue
            path := ProcessPathOf(pid)
            if (path = "")
                WinGet, path, ProcessPath, ahk_id %id%
            SplitPath, path, exe
            if (exe = "")
                WinGet, exe, ProcessName, ahk_id %id%
            role := SimRole(t, exe)
            if (role = "")
                continue
            if (!apps.byPid.HasKey(pid)) {
                apps.byPid[pid] := {pid: pid, exe: exe, path: path, roles: {}, wins: [], asked: false}
                apps.list.Push(apps.byPid[pid])
            }
            p := apps.byPid[pid]
            if (!p.roles.HasKey(role))
                p.roles[role] := visible
            if (visible)
                p.wins.Push(id)
        }
    }
    DetectHiddenWindows, %dhw%
    ; Where ProTee Labs lives: preferably the program showing its window, and never
    ; the connector's own program (unless they are one and the same program).
    for pass, want in [{vis: true, noConn: true}, {vis: false, noConn: true}, {vis: false, noConn: false}] {
        for j, p in apps.list {
            if (p.path = "")
                continue
            if (apps.protee = "" && p.roles.HasKey("ProTee Labs") && (!want.vis || p.roles["ProTee Labs"])
                && !(want.noConn && p.roles.HasKey("ProTee United VX")))
                apps.protee := p.path
        }
    }
    return apps
}

SimRole(title, exe) {
    t := LowerStr(Trim(title)), e := LowerStr(exe)
    if (NeverClose(exe))
        return ""
    if (InStr(t, "protee united"))
        return "ProTee United VX"
    if (SubStr(t, 1, 6) = "protee" && !InStr(t, "auto"))
        return "ProTee Labs"
    if (t = "gspro" || t = "gspro configuration" || (SubStr(t, 1, 5) = "gspro" && InStr(e, "gspro")))
        return "GSPro"
    return ""
}

; Programs a restart never closes, whatever their window says or wherever they
; live: browsers, Explorer, editors, any AutoHotkey program (AutoStart and its
; watchdog included) and BA Remapper.
NeverClose(exe) {
    return RegExMatch(LowerStr(exe), "^(chrome|msedge|firefox|opera|brave|iexplore|explorer|notepad.*|wordpad|code|autohotkey.*|proteeautostart.*|baremapper.*)\.exe$")
}

; After the windows are closed, end anything still running from the same
; folders as GSPro, the connector and ProTee Labs: helpers with no window (crash
; handlers, background parts) that would otherwise still hold the launch monitor
; or files when ProTee Labs starts again. Only those programs' own folders (and
; folders inside them), never a shared folder such as Program Files or the user's.
CloseLeftovers(apps, protee) {
    dirs := []
    for j, p in apps.list
        AddSimDir(dirs, p.path)
    AddSimDir(dirs, protee)
    if (!dirs.Length())
        return
    me := DllCall("GetCurrentProcessId")
    found := [], names := ""
    for i, pid in AllPids() {
        if (pid = me || pid <= 4)
            continue
        path := ProcessPathOf(pid)
        if (path = "")
            continue
        SplitPath, path, exe
        if (NeverClose(exe) || !InSimDir(dirs, path))
            continue
        found.Push(pid)
        names .= (names = "" ? "" : ", ") exe
    }
    if (!found.Length())
        return
    if (found.Length() > 8) {                  ; far more than golf software leaves behind: wrong folder
        Log("Restart: " found.Length() " other programs run from those folders (" names ") - left alone.")
        return
    }
    ended := []
    for i, pid in found {
        Process, Close, %pid%
        ended.Push(pid)
    }
    t0 := A_TickCount
    Loop {
        alive := 0
        for i, pid in ended {
            Process, Exist, %pid%
            if (ErrorLevel)
                alive++
        }
        if (!alive || A_TickCount - t0 > 5000)
            break
        Sleep, 300
    }
    Log("Restart: also ended " ended.Length() " leftover program(s) from those folders: " names (alive ? " (" alive " still running)" : "") ".")
}

; A program's folder, kept only when it is that program's own folder: never a
; drive root, anything inside Windows, nor Program Files, ProgramData or the
; user's own folders themselves (or anything above them).
AddSimDir(dirs, path) {
    if (path = "")
        return
    SplitPath, path,, dir
    d := LowerStr(RTrim(dir, "\"))
    if (StrLen(d) <= 3)
        return
    wd := LowerStr(RTrim(A_WinDir, "\"))
    if (d = wd || SubStr(d, 1, StrLen(wd) + 1) = wd "\")     ; nothing inside Windows itself
        return
    EnvGet, pf86, ProgramFiles(x86)
    EnvGet, pfw, ProgramW6432
    EnvGet, pd, ProgramData
    EnvGet, up, USERPROFILE
    EnvGet, la, LOCALAPPDATA
    EnvGet, ad, APPDATA
    EnvGet, pub, PUBLIC
    for i, r in [A_WinDir, A_ProgramFiles, pf86, pfw, pd, up, la, la "\Programs", ad, pub, A_Desktop, A_MyDocuments, up "\Downloads", A_Temp] {
        r := LowerStr(RTrim(r, "\"))
        if (r != "" && (r = d || SubStr(r, 1, StrLen(d) + 1) = d "\"))
            return
    }
    for i, have in dirs
        if (have = d)
            return
    dirs.Push(d)
}

InSimDir(dirs, path) {
    p := LowerStr(path)
    for i, d in dirs
        if (SubStr(p, 1, StrLen(d) + 1) = d "\")
            return true
    return false
}

; Every running process id (EnumProcesses; no WMI, no administrator rights).
AllPids() {
    pids := [], cap := 2048
    Loop, 4 {
        VarSetCapacity(buf, cap * 4, 0)
        if (!DllCall("psapi\EnumProcesses", "Ptr", &buf, "UInt", cap * 4, "UInt*", got))
            return pids
        if (got < cap * 4)
            break
        cap *= 2
    }
    Loop, % got // 4
        pids.Push(NumGet(buf, (A_Index - 1) * 4, "UInt"))
    return pids
}

; Full path of a running program, readable even when it runs as administrator.
ProcessPathOf(pid) {
    h := DllCall("OpenProcess", "UInt", 0x1000, "Int", 0, "UInt", pid, "Ptr")   ; PROCESS_QUERY_LIMITED_INFORMATION
    if (!h)
        return ""
    VarSetCapacity(buf, 1040, 0)
    n := 520
    ok := DllCall("QueryFullProcessImageName", "Ptr", h, "UInt", 0, "Str", buf, "UInt*", n)
    DllCall("CloseHandle", "Ptr", h)
    VarSetCapacity(buf, -1)
    return ok ? buf : ""
}

; ProTee Labs' location is kept in settings.ini, so a restart can start it even
; if it had already closed by then.
RememberProTeePath(apps) {
    global IniFile
    if (apps.protee = "")
        return
    IniRead, old, %IniFile%, Detected, ProTeeLabsPath, %A_Space%
    if (old != apps.protee)
        IniWrite, % apps.protee, %IniFile%, Detected, ProTeeLabsPath
}

SavedPath(key) {
    global IniFile
    IniRead, v, %IniFile%, Detected, %key%, %A_Space%
    return (v != "" && v != "ERROR" && FileExist(v)) ? v : ""
}

; Start a program without waiting on it. Goes through cmd's START, so a Windows
; permission prompt for that program can never hold AutoStart up.
LaunchProgram(path) {
    SplitPath, path,, dir
    Run, %ComSpec% /c start "" /D "%dir%" "%path%", %dir%, Hide UseErrorLevel
    return (ErrorLevel != "ERROR")
}


; ===========================================================================
;  FREEZE WATCHDOG - a second, tiny copy of this program, started with
;  /watchdog <pid> <hwnd> <seconds> when the sequence starts. It owns ESC (and
;  also listens for Ctrl+Shift+D), so the kill keys work even if the main copy
;  freezes - a frozen copy can't run its own hotkeys, but the input lock would
;  keep going. If the main copy stops answering Windows for <seconds>, the
;  watchdog closes it on its own. It exits as soon as the main copy is gone.
; ===========================================================================
StartWatchdog() {
    global FreezeKillSec
    args := "/watchdog " DllCall("GetCurrentProcessId") " " A_ScriptHwnd " " FreezeKillSec
    if (A_IsCompiled)
        Run, "%A_ScriptFullPath%" %args%,, UseErrorLevel, wdPid
    else
        Run, "%A_AhkPath%" "%A_ScriptFullPath%" %args%,, UseErrorLevel, wdPid
    if (ErrorLevel = "ERROR" || !wdPid) {
        Log("Watchdog could not start - ESC is handled by AutoStart itself.")
        return false
    }
    ; Wait (max 3 s) until the watchdog has its keys and has renamed its window.
    dhw := A_DetectHiddenWindows
    DetectHiddenWindows, On
    WinWait, BA AutoStart watchdog ahk_pid %wdPid%,, 3
    ready := !ErrorLevel
    DetectHiddenWindows, %dhw%
    Log("Watchdog " (ready ? "running" : "started (slow to report)") " - ESC always stops AutoStart; it closes AutoStart if it freezes for " FreezeKillSec " s.")
    return true
}

RunWatchdog(mainPid, mainHwnd, freezeSec) {
    global gWdPid
    gWdPid := mainPid + 0
    freezeSec := (freezeSec + 0 >= 10) ? freezeSec + 0 : 30
    Menu, Tray, NoIcon
    Hotkey, Escape, WdEsc, On
    Hotkey, ^+d, WdCombo, On UseErrorLevel
    ; New title marks this copy as ready, and keeps EnforceSingleInstance() from matching it.
    DllCall("SetWindowText", "Ptr", A_ScriptHwnd, "Str", "BA AutoStart watchdog")
    hungMs := 0, last := A_TickCount
    Loop {
        Process, Exist, %gWdPid%
        if (!ErrorLevel)
            ExitApp                                   ; main copy finished or closed - nothing to guard
        ; SMTO_ABORTIFHUNG: fails at once if Windows already sees the main copy as hung.
        ok := DllCall("SendMessageTimeout", "Ptr", mainHwnd + 0, "UInt", 0, "Ptr", 0, "Ptr", 0
                    , "UInt", 0x2, "UInt", 2000, "Ptr*", res, "Ptr")
        now := A_TickCount
        hungMs := ok ? 0 : hungMs + (now - last)
        last := now
        ; The run is over (Quit renamed the window: mouse, keyboard and banner are
        ; already given back) but the program is not closing: end it after 5 s.
        if (hungMs >= 5000) {
            VarSetCapacity(mt, 128, 0)
            DllCall("GetWindowText", "Ptr", mainHwnd + 0, "Str", mt, "Int", 60)
            if (mt = "BA AutoStart finished") {
                Log("Watchdog: AutoStart had finished but did not close by itself - closed it.")
                Process, Close, %gWdPid%
                ExitApp
            }
        }
        if (hungMs >= freezeSec * 1000) {
            Log("Watchdog: AutoStart stopped responding for " freezeSec " seconds - closed it so the bay is not left stuck.")
            Process, Close, %gWdPid%
            WatchdogReport("AutoStart stopped responding for " freezeSec " s and was closed by its watchdog")
            ExitApp
        }
        Sleep, 1000
    }
}

WdEsc:
    Log("ESC pressed - AutoStart stopped.")
    Process, Close, %gWdPid%           ; the stop comes first; the report after it
    WatchdogReport("Stopped with ESC")
    ExitApp
return

WdCombo:
    Log("Ctrl+Shift+D pressed - AutoStart killed instantly.")
    Process, Close, %gWdPid%
    ExitApp
return

; The watchdog's own report, written after the main copy is closed. Its keys are
; given back first, so ESC and Ctrl+Shift+D belong to the golf software again
; even while the pictures are being saved.
WatchdogReport(reason) {
    Hotkey, Escape, Off, UseErrorLevel
    Hotkey, ^+d, Off, UseErrorLevel
    LoadSettings()                         ; the watchdog starts without them; the report lists them
    FailureReport(reason, false)
}

; Replaces "#SingleInstance Force": a new launch closes any older main copy of
; this program. The watchdog renames its window, so it is never matched here.
EnforceSingleInstance() {
    dhw := A_DetectHiddenWindows, tmm := A_TitleMatchMode
    DetectHiddenWindows, On
    SetTitleMatchMode, 1
    me := DllCall("GetCurrentProcessId")
    WinGet, ids, List, %A_ScriptFullPath% ahk_class AutoHotkey
    Loop, %ids% {
        WinGet, pid, PID, % "ahk_id " ids%A_Index%
        if (pid && pid != me)
            Process, Close, %pid%
    }
    DetectHiddenWindows, %dhw%
    SetTitleMatchMode, %tmm%
}


; ===========================================================================
;  INPUT LOCK - physical mouse and keyboard do nothing while the sequence runs,
;  but this tool's own moves, clicks and keystrokes still go through.
;  Built on AutoHotkey's keyboard/mouse hooks, which need NO administrator
;  rights (Windows' own BlockInput does). The hooks ignore input generated by
;  AutoHotkey itself, so only physical input is swallowed. It is a guide, not
;  a cage: ESC is never swallowed and always stops the tool (see the watchdog),
;  Ctrl+Shift+D kills it, and Ctrl+Alt+Del is handled by Windows. Hooks die
;  with the process, so every way the tool exits releases the lock.
; ===========================================================================
LockInput(on) {
    global gInputLocked
    on := on ? true : false
    if (on = gInputLocked)
        return
    opt := (on ? "On" : "Off") " UseErrorLevel B0 I0"
    for i, b in ["LButton", "RButton", "MButton", "XButton1", "XButton2", "WheelUp", "WheelDown", "WheelLeft", "WheelRight"]
        Hotkey, % "*" b, LockSwallow, %opt%
    Loop, 511 {                             ; every keyboard key, by scan code (SC001-SC1FF)
        if (A_Index = 1)                    ; ...except ESC (SC001): ESC must always be able to stop it
            continue
        Hotkey, % "*SC" Format("{:03X}", A_Index), LockSwallow, %opt%
    }
    if (on) {
        BlockInput, MouseMove               ; last, after all Hotkey commands, so the mouse hook stays in
    } else {
        BlockInput, MouseMoveOff
    }
    gInputLocked := on
    BannerLayout()                          ; the line under the status says why input is paused
    Log(on ? "Input lock ON - physical mouse and keyboard paused while it works (ESC or Ctrl+Shift+D stops it"
           . (gPassCombos.Length() ? "; " PassKeysText() " still reach" (gPassCombos.Length() = 1 ? "es" : "") " other programs" : "") ")." : "Input lock OFF.")
}

LockSwallow:
    ; The lock swallows D like every other key, so check for the kill combo here too.
    ; GetKeyState "P" reads the physical state, which the hook tracks even for swallowed keys.
    if (A_ThisHotkey = "*SC020" && GetKeyState("Ctrl", "P") && GetKeyState("Shift", "P"))
        Gosub, KillCombo
    else
        PassIfCombo(A_ThisHotkey)
return

; KEYS THAT GET THROUGH THE PAUSE.
; A key the pause swallows never reaches Windows at all: not the program in
; front, not a hotkey another program registered, not the key state another
; program reads. So a bay screen's staff key (the key combination staff press
; to take a "bay reserved" screen down) did nothing while AutoStart ran, and
; Esc - the one key let through - stops AutoStart. Now, when the last
; key of a combo in PassKeys is pressed while its other keys are held, AutoStart
; sends the whole combo on itself, held down as long as the finger holds it
; (0.4 s at least, so a program that looks at the keyboard ten times a second
; sees it). The combo's keys on their own stay paused, and so does everything
; else. AutoStart's own hook ignores what AutoStart sends (SendLevel 0).
PassIfCombo(hk) {
    global gPassCombos
    static busy := false
    if (busy || !gPassCombos.Length())
        return
    best := ""
    for i, c in gPassCombos
        if (c.hk = hk && ModsHeld(c.mods) && (!IsObject(best) || c.mods.Length() > best.mods.Length()))
            best := c
    if (!IsObject(best))
        return
    busy := true
    downs := "", ups := ""
    for i, m in best.mods
        downs .= "{" m " down}", ups := "{" m " up}" ups
    SendInput, % "{Blind}" downs "{" best.key " down}"
    t0 := A_TickCount
    while (GetKeyState(best.key, "P") && (A_TickCount - t0) < 3000)
        Sleep, 30
    held := A_TickCount - t0
    if (held < 400)
        Sleep, % 400 - held
    SendInput, % "{Blind}{" best.key " up}" ups
    busy := false
    Log("Mouse and keyboard are paused, but " best.text " was let through to the other programs.")
}

ModsHeld(mods) {
    for i, m in mods {
        if (m = "LWin") {
            if (!GetKeyState("LWin", "P") && !GetKeyState("RWin", "P"))
                return false
        } else if (!GetKeyState(m, "P"))
            return false
    }
    return true
}

; "Ctrl+Alt+K, Ctrl+Alt+Home" -> the combos, each {text, mods, key, hk}.
; Modifiers: Ctrl, Shift, Alt, Win; the last key any AutoHotkey key name (F12,
; Home, a letter). What cannot be read is left out and named in badOut.
ParsePassKeys(str, ByRef badOut := "") {
    out := [], badOut := ""
    for i, raw in StrSplit(str, ",") {
        raw := Trim(raw)
        if (raw = "")
            continue
        parts := StrSplit(raw, "+"), mods := [], ok := true, key := ""
        for j, part in parts {
            part := Trim(part)
            if (j < parts.Length()) {
                m := LowerStr(part)
                m := (m = "ctrl" || m = "control") ? "Ctrl" : (m = "shift") ? "Shift" : (m = "alt") ? "Alt"
                   : (m = "win" || m = "windows") ? "LWin" : ""
                if (m = "")
                    ok := false
                else
                    mods.Push(m)
            } else
                key := part
        }
        sc := (key != "") ? GetKeySC(key) : 0
        if (!ok || !sc || sc = 1 || RegExMatch(key, "i)^[lr]?(ctrl|control|shift|alt|win|windows)$")) {
            badOut .= (badOut = "" ? "" : ", ") raw
            continue
        }
        kn := GetKeyName(key), kn := (StrLen(kn) = 1) ? Format("{:U}", kn) : kn
        txt := ""
        for j, m in mods
            txt .= (m = "LWin" ? "Win" : m) "+"
        out.Push({text: txt kn, mods: mods, key: GetKeyName(key), hk: "*SC" Format("{:03X}", sc)})
    }
    return out
}

PassKeysText() {
    global gPassCombos
    t := ""
    for i, c in gPassCombos
        t .= (t = "" ? "" : ", ") c.text
    return t
}


WaitOutUpdate() {
    global pausedMs, gInputLocked
    relock := gInputLocked
    if (relock)
        LockInput(false)
    SetBannerStatus("Installing a ProTee update - one moment")
    Log("Update running - waiting (overall timer paused).")
    t0 := A_TickCount
    alerted := false
    Loop {
        el := A_TickCount - t0
        if (el > 12 * 60000) {
            Log("Update wait exceeded 12 min - giving up.")
            Alert("ProTee update did not complete - needs a look")
            pausedMs += (A_TickCount - t0)
            Quit()
        }
        Sleep, 3000
        s := ScanScreen()
        if (!FindLine(s, "download update").found) {
            if (WinRectByTitle("gspro", "configuration").found || WinRectByTitle("gspro configuration").found
                || StatusGood(s) || FindLine(s, "summary").found || IsTroubleshootPopup(s)) {
                Log("Update complete - apps are back.")
                pausedMs += (A_TickCount - t0)
                if (relock)
                    LockInput(true)
                return
            }
        }
        if (!alerted && el > 90000 && !WinRectByTitle("gspro").found) {
            alerted := true
            Log("Update stalled ~90s - possible UAC prompt on the secure desktop.")
            Alert("Update may be waiting on a Windows permission box - click Yes on the sim PC", false)
        }
    }
}


; Shelly off, wait OffSec, on. Returns "ok", "unreachable" (OFF never got
; through, so nothing was switched) or "left off" (OFF worked, ON did not after
; 4 tries: the launch monitor has no power - alerted here).
PowerCycleShelly() {
    global OffSec
    if (!ShellySet("off"))
        return "unreachable"
    Sleep, % OffSec * 1000
    Loop, 4 {
        if (ShellySet("on"))
            return "ok"
        Sleep, 2000
    }
    Alert("Shelly plug switched the launch monitor OFF and does not answer to switch it back ON - check the plug", false)
    return "left off"
}

ShellyUnreachableAlert() {
    global gShellyAlerted
    if (gShellyAlerted)
        return
    gShellyAlerted := true
    Alert("Shelly plug unreachable - check IP / power", false)
}

DoConnectionFix() {
    global tries, MaxTries, OffSec, OnSec, ShellyIP, ReconnectWaitSec, gResetPowerTick

    ; --- ProTee's own "This device is already connected." box is up: click its
    ;     OK, then close the popup and the Settings panel. No power-cycle ---
    s0 := ScanProTee()
    if (IsAlreadyConnected(s0)) {
        if (!AcceptAlreadyConnected(s0))
            return false
        FinishConnect()
        return true
    }

    ; --- Already connected again (ProTee reconnected by itself, popup still up):
    ;     no power-cycle, just close the popup and the Settings panel ---
    if (StatusSeen(s0)) {
        Log("The connection popup is up but the status already reads FINDING BALL / READY FOR SHOT - closing it, no power-cycle.")
        FinishConnect()
        return true
    }

    ; --- No Shelly configured: try the connection, no power-cycle. Still not
    ;     connected -> the restart, if one is left; then stop quietly ---
    if (ShellyIP = "") {
        Log("No Shelly configured - clicking TRY CONNECTION (no power-cycle).")
        ClickTryConnection()
        if (WaitForConnect()) {
            FinishConnect()
            return true
        }
        if (NextRestart("Not connected after TRY CONNECTION, and no Shelly plug is set to power-cycle the launch monitor.", true))
            return false
        Log("Not connected and no Shelly to power-cycle - stopping quietly.")
        FailureReport("Not connected after TRY CONNECTION, no Shelly plug set - stopped without an alert")
        Quit()        ; silent: no alert
    }

    ; --- The full reset switched the launch monitor off and on less than 90 s
    ;     ago: it may simply still be starting. Another power-cycle now would
    ;     only start that over, so try the connection once without one first ---
    if (gResetPowerTick && (A_TickCount - gResetPowerTick) < 90000) {
        Log("The launch monitor was power-cycled " (A_TickCount - gResetPowerTick) // 1000 " s ago in the restart - clicking TRY CONNECTION without another power-cycle first.")
        gResetPowerTick := 0
        if (ClickTryConnection() && WaitForConnect(ReconnectWaitSec < 30 ? ReconnectWaitSec : 30)) {
            FinishConnect()
            return true
        }
    }
    gResetPowerTick := 0

    ; --- Shelly configured: power-cycle first, then TRY CONNECTION, up to MaxTries ---
    tries++
    Log("--- Connection fix attempt " tries " of " MaxTries " ---")
    if (PowerCycleShelly() = "unreachable") {
        ; The plug can't be reached: say so, but still try the connection the
        ; way a bay without a plug does, so a reachable VX can still come up.
        Log("Shelly OFF failed - cannot reach plug. Clicking TRY CONNECTION without a power-cycle.")
        ShellyUnreachableAlert()
        ClickTryConnection()
        if (WaitForConnect()) {
            FinishConnect()
            tries := 0
            return true
        }
        if (NextRestart("Not connected after TRY CONNECTION, and the Shelly plug can't be reached to power-cycle the launch monitor.", true))
            return false
        Log("Not connected, and the Shelly plug can't be reached to power-cycle it - stopping.")
        FailureReport("Not connected after TRY CONNECTION, Shelly plug unreachable - stopped")
        Quit()
    }
    Sleep, % OnSec * 1000

    ClickTryConnection()
    if (WaitForConnect()) {
        FinishConnect()
        tries := 0
        return true
    }
    ; The launch monitor may simply have needed longer to start than ProTee's
    ; own try lasted: click TRY CONNECTION once more, without another
    ; power-cycle, before the next (heavier) attempt.
    if (ClickTryConnection("again, without another power-cycle")
        && WaitForConnect(ReconnectWaitSec < 30 ? ReconnectWaitSec : 30)) {
        FinishConnect()
        tries := 0
        return true
    }

    Log("Still not connected after attempt " tries ".")
    if (tries >= MaxTries) {
        ; Last resort before giving up: the full reset. After it the launch
        ; monitor gets one more attempt.
        if (NextRestart("The launch monitor did not reconnect after " MaxTries " power-cycles.", true)) {
            tries := (MaxTries > 1) ? MaxTries - 1 : 0
            return false
        }
        Alert("VX failed to reconnect after " MaxTries " tries" (ConnRestartsAllowed() ? ", even after a full restart" : "") " - needs manual help")
        Quit()
    }
    return false
}

; Returns true when the button was found and clicked. With `note` set (the
; second click of an attempt) a missing button is not worth a log line.
ClickTryConnection(note := "") {
    s := ScanProTee()
    tc := FindLine(s, "try connection")
    if (!tc.found)
        tc := FindLine(s, "try conn")
    if (tc.found) {
        ClickLineObj(tc)
        Log("Clicked TRY CONNECTION" (note != "" ? " (" note ")" : ""))
        return true
    }
    if (note = "")
        Log("TRY CONNECTION not found; will keep watching.")
    return false
}

WaitForConnect(maxSec := 0) {
    global ReconnectWaitSec
    if (maxSec <= 0)
        maxSec := ReconnectWaitSec
    waited := 0
    Loop {
        Sleep, 1500
        waited += 1500
        s := ScanProTee()
        if (StatusSeen(s))
            return true
        ; ProTee answers a TRY CONNECTION it did not need with "This device is
        ; already connected." - that is ProTee saying it is connected.
        if (IsAlreadyConnected(s) && AcceptAlreadyConnected(s))
            return true
        if (waited >= maxSec * 1000)
            return false
    }
}

; ProTee's box "Warning - This device is already connected. - OK". It comes up
; when TRY CONNECTION is clicked while the launch monitor is connected. Seen on
; a bay where the status light could not be read: AutoStart clicked TRY
; CONNECTION a second time, this box came up and nothing dealt with it.
IsAlreadyConnected(scan) {
    return Says(scan, "already connected")
}

; That box's OK button. First choice: a line that is just "OK" under the
; message. If the two letters were not read, the spot is worked out from the
; message itself: the button sits centred under it, 3.3 text lines down (the
; same at every screen size).
FindAlreadyOk(scan) {
    ml := FindLine(scan, "already connected")
    if (!ml.found)
        return {found: false}
    best := {found: false}
    for i, ln in scan.lines {
        t := LowerStr(Trim(ln.text, " .`t"))
        if (t != "ok" && t != "0k")
            continue
        cx := ln.x + ln.w // 2
        if (ln.y <= ml.y || ln.y - ml.y > 8 * ml.h || cx < ml.x - ml.w // 4 || cx > ml.x + ml.w + ml.w // 4)
            continue
        if (!best.found || ln.y < best.y)
            best := {found: true, x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text, how: "read"}
    }
    if (best.found)
        return best
    cx := ml.x + ml.w // 2, cy := ml.y + ml.h // 2 + Round(3.3 * ml.h)
    return {found: true, x: cx - 10, y: cy - 8, w: 20, h: 16, text: "OK", how: "position"}
}

; Click that OK. True when it was clicked: the launch monitor is connected
; (ProTee's own word), whatever the status light reads.
AcceptAlreadyConnected(scan) {
    global gAlreadyBox, gAlreadyMisses
    okb := FindAlreadyOk(scan)
    if (!okb.found || !PointIsProTee(okb.x + okb.w // 2, okb.y + okb.h // 2)) {
        if (++gAlreadyMisses <= 3)
            Log("ProTee says ""This device is already connected"", but its OK button could not be clicked (another window is over it).")
        return false
    }
    ClickLineObj(okb)
    gAlreadyBox := true
    Log("ProTee says ""This device is already connected"" - clicked OK"
      . (okb.how = "position" ? " (the button's text was not read, so by its place under the message, at " (okb.x + okb.w // 2) "," (okb.y + okb.h // 2) ")." : "."))
    Sleep, 900
    return true
}

; Status is good: close the troubleshooting popup, then close the Settings panel.
FinishConnect() {
    global gAlreadyBox
    Log(gAlreadyBox ? "The launch monitor is connected (ProTee's own word) - closing the popup."
                    : "Status reached FINDING BALL / READY FOR SHOT.")
    gAlreadyBox := false
    Loop, 2 {
        s := ScanProTee()
        if (IsAlreadyConnected(s))             ; the box is still up (a click that did not take): OK once more
            AcceptAlreadyConnected(s), gAlreadyBox := false, s := ScanProTee()
        cl := FindCloseButton(s)
        if (!cl.found)
            break
        ClickLineObj(cl)
        Log("Clicked popup CLOSE" (A_Index > 1 ? " again (the popup was still showing)" : ""))
        Sleep, 900
        s := ScanProTee()
        if (!IsTroubleshootPopup(s))
            break
    }
    CloseSettingsPage(ScanProTee())
}


; Close the ProTee Settings panel. The ONLY control that closes it is the small
; X at the panel's top-right. (The visible "CLOSE SETTINGS" button belongs to the
; see-through menu BEHIND the panel, so it is never touched.) Layered checks:
;   1) confirm the Settings panel is actually open (text fingerprint)
;   2) find the X: search the ProTee window's top-right corner, below the tab
;      bar, for a drawn X shape (any resolution, any ProTee layout); the old
;      fixed spot is only a fallback
;   3) the window under that spot must be ProTee's own window
;   4) after the click, read the window again: still open -> click again (3x)
CloseSettingsPage(scan) {
    if (!IsSettingsPanel(scan)) {
        Log("Settings panel not detected; nothing to close." ReadSpan(scan))
        return true
    }
    Loop, 3 {
        xp := LocateSettingsX(scan)
        if (!xp.ok) {
            Log("Could not find the Settings X (" xp.why "); leaving the panel open for now.")
            FailureReport("ProTee's Settings panel is open but its X was not found")
            return false
        }
        if (!PointIsProTee(xp.x, xp.y)) {
            Log("The Settings X spot " xp.x "," xp.y " is not on the ProTee window - not clicking.")
            FailureReport("The Settings X spot is covered by another window")
            return false
        }
        ClickAt(xp.x, xp.y)
        Log("Clicked Settings X at " xp.x "," xp.y " (" xp.src ", click " A_Index " of 3).")
        Sleep, 1200
        scan := ScanProTee()
        if (!IsSettingsPanel(scan)) {
            Log("Settings panel closed.")
            return true
        }
    }
    Log("Settings panel still open after 3 clicks on its X.")
    FailureReport("ProTee's Settings panel is still open after 3 clicks on its X")
    return false
}

; Where the Settings X is. Searches the ProTee window (or, without one, the
; screen the "Settings" title is on) for the X; the 2.3.0 fixed spot + glyph
; check stays as the last resort.
LocateSettingsX(scan) {
    global ProTeeTitle
    wr := (ProTeeTitle != "") ? FindProTeeWindow() : {found: false}
    st := FindLineExact(scan, "settings")
    if (wr.found)
        area := {x: wr.x, y: wr.y, w: wr.w, h: wr.h}
    else if (st.found) {
        mon := MonitorOf(st.x + st.w // 2, st.y + st.h // 2)
        area := {x: mon.left, y: mon.top, w: mon.w, h: mon.h}
    } else
        return {ok: false, why: "no ProTee window and no Settings title on screen"}
    g := FindXGlyph(area)
    if (g.found)
        return {ok: true, x: g.x, y: g.y, src: "X found in the top-right corner, " g.w "x" g.h " px"}
    xPos := ComputeXPos(wr, st)
    if (xPos.ok && SeesGlyph(xPos.x, xPos.y))
        return {ok: true, x: xPos.x, y: xPos.y, src: xPos.src}
    return {ok: false, why: "no X drawn in the top-right corner of " area.w "x" area.h " at " area.x "," area.y}
}

; Search the top-right corner of a ProTee area for the Settings X: the right 5%
; (at least 60 px), from just under the tab bar to 15% down. Bright marks are
; grouped; a group counts as the X only when it is a roughly square mark of
; X size whose two diagonals and centre are lit and whose side midpoints are
; dark - so letters (N, A, Y...), the pencil, dropdown arrows and round icons
; never count. The rightmost X wins. Returns its centre in screen pixels.
FindXGlyph(area) {
    rw := Max(Round(area.w * 0.05), 60)
    x0 := area.x + area.w - rw, y0 := area.y + Round(area.h * 0.035)
    W := rw, H := Round(area.h * 0.15) - Round(area.h * 0.035)
    if (W < 8 || H < 8 || !CapturePixels(x0, y0, W, H, px))
        return {found: false}
    n := W * H
    VarSetCapacity(L, n, 0), VarSetCapacity(B, n, 0), VarSetCapacity(seen, n, 0)
    VarSetCapacity(hist, 256 * 4, 0)
    Loop, %n% {
        c := NumGet(px, (A_Index - 1) * 4, "UInt")
        v := (((c >> 16) & 0xFF) * 299 + ((c >> 8) & 0xFF) * 587 + (c & 0xFF) * 114) // 1000
        NumPut(v, L, A_Index - 1, "UChar")
        NumPut(NumGet(hist, v * 4, "UInt") + 1, hist, v * 4, "UInt")
    }
    ; background = median brightness of the corner; the X is far brighter
    acc := 0, bg := 0
    Loop, 256 {
        acc += NumGet(hist, (A_Index - 1) * 4, "UInt")
        if (acc * 2 >= n) {
            bg := A_Index - 1
            break
        }
    }
    thr := Max(170, bg + 90)
    Loop, %n%
        if (NumGet(L, A_Index - 1, "UChar") >= thr)
            NumPut(1, B, A_Index - 1, "UChar")
    gmin := Max(6, Round(area.w * 0.003)), gmax := Round(area.w * 0.025)
    best := {found: false}
    idx := -1
    Loop, %n% {
        idx++
        if (!NumGet(B, idx, "UChar") || NumGet(seen, idx, "UChar"))
            continue
        ; one group of touching bright pixels (8-neighbour flood fill)
        NumPut(1, seen, idx, "UChar")
        stack := [idx], cnt := 0
        bx0 := W, by0 := H, bx1 := -1, by1 := -1
        while (stack.Length()) {
            k := stack.Pop(), cnt++
            kx := Mod(k, W), ky := k // W
            bx0 := Min(bx0, kx), bx1 := Max(bx1, kx), by0 := Min(by0, ky), by1 := Max(by1, ky)
            Loop, 3 {
                ny := ky + A_Index - 2
                if (ny < 0 || ny >= H)
                    continue
                Loop, 3 {
                    nx := kx + A_Index - 2
                    if (nx < 0 || nx >= W)
                        continue
                    j := ny * W + nx
                    if (NumGet(B, j, "UChar") && !NumGet(seen, j, "UChar")) {
                        NumPut(1, seen, j, "UChar")
                        stack.Push(j)
                    }
                }
            }
        }
        bw := bx1 - bx0 + 1, bh := by1 - by0 + 1
        if (cnt < 12 || bw < gmin || bh < gmin || bw > gmax || bh > gmax || by0 = 0)
            continue
        if (bw > 1.6 * bh || bh > 1.6 * bw)
            continue
        r := Max(1, Round(bw * 0.12))
        ; The four side midpoints are looked at more tightly than the diagonals:
        ; on a small X (12 to 14 px, a 1366x768 screen) a wider look reaches
        ; the ends of its arms and the X was thrown out.
        rm := Max(1, Round(bw * 0.08))
        d1 := 0, d2 := 0
        Loop, 9 {
            t := 0.1 + 0.8 * (A_Index - 1) / 8
            if (XLit(B, W, H, Round(bx0 + t * (bw - 1)), Round(by0 + t * (bh - 1)), r))
                d1++
            if (XLit(B, W, H, Round(bx1 - t * (bw - 1)), Round(by0 + t * (bh - 1)), r))
                d2++
        }
        mx := (bx0 + bx1) // 2, my := (by0 + by1) // 2
        if (d1 < 7 || d2 < 7 || !XLit(B, W, H, mx, my, r))
            continue
        if (XLit(B, W, H, bx0, my, rm) || XLit(B, W, H, bx1, my, rm) || XLit(B, W, H, mx, by0, rm) || XLit(B, W, H, mx, by1, rm))
            continue
        cx := x0 + mx, cy := y0 + my
        if (!best.found || cx > best.x || (cx = best.x && cy < best.y))
            best := {found: true, x: cx, y: cy, w: bw, h: bh}
    }
    return best
}

; Is any bright pixel within r of (cx, cy) in the W x H mask?
XLit(ByRef B, W, H, cx, cy, r) {
    yy := cy - r
    while (yy <= cy + r) {
        if (yy >= 0 && yy < H) {
            xx := cx - r
            while (xx <= cx + r) {
                if (xx >= 0 && xx < W && NumGet(B, yy * W + xx, "UChar"))
                    return true
                xx++
            }
        }
        yy++
    }
    return false
}

; Copy a screen rectangle into buf as 32-bit pixels (0xRRGGBB per UInt, rows
; top to bottom). One capture, read from memory - fast at any resolution.
CapturePixels(x, y, w, h, ByRef buf) {
    UseRealPixels()
    hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
    mdc := DllCall("CreateCompatibleDC", "Ptr", hdc, "Ptr")
    hbm := DllCall("CreateCompatibleBitmap", "Ptr", hdc, "Int", w, "Int", h, "Ptr")
    obm := DllCall("SelectObject", "Ptr", mdc, "Ptr", hbm, "Ptr")
    DllCall("BitBlt", "Ptr", mdc, "Int", 0, "Int", 0, "Int", w, "Int", h
                    , "Ptr", hdc, "Int", x, "Int", y, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", mdc, "Ptr", obm)
    VarSetCapacity(bi, 40, 0)
    NumPut(40, bi, 0, "UInt"), NumPut(w, bi, 4, "Int"), NumPut(-h, bi, 8, "Int")
    NumPut(1, bi, 12, "UShort"), NumPut(32, bi, 14, "UShort")
    VarSetCapacity(buf, w * h * 4, 0)
    got := DllCall("GetDIBits", "Ptr", mdc, "Ptr", hbm, "UInt", 0, "UInt", h, "Ptr", &buf, "Ptr", &bi, "UInt", 0)
    DllCall("DeleteObject", "Ptr", hbm)
    DllCall("DeleteDC", "Ptr", mdc)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)
    return (got = h)
}

; Is the window under this point ProTee's own window (same program as the
; ProTee window, or a window titled like it)? Guards every Settings-X click.
PointIsProTee(x, y) {
    global ProTeeTitle
    UseRealPixels()
    h := DllCall("WindowFromPoint", "Int64", (y << 32) | (x & 0xFFFFFFFF), "Ptr")
    if (!h)
        return false
    root := DllCall("GetAncestor", "Ptr", h, "UInt", 2, "Ptr")     ; GA_ROOT
    if (root)
        h := root
    WinGetTitle, t, ahk_id %h%
    tl := LowerStr(t)
    if (InStr(tl, "united") || InStr(tl, "vx") || InStr(tl, "auto"))
        return false
    wr := (ProTeeTitle != "") ? FindProTeeWindow() : {found: false}
    if (wr.found) {
        WinGet, p1, PID, ahk_id %h%
        WinGet, p2, PID, % "ahk_id " wr.hwnd
        return (p1 && p1 = p2)
    }
    return (SubStr(tl, 1, 6) = "protee")
}

; Work out where the close X is. Primary anchor = ProTee window top-right corner,
; ~1% in from the right edge. Vertical = the "Settings" title row if we can read
; it (most precise), else a small fraction down from the window top.
ComputeXPos(wr, st) {
    res := {ok: false, x: 0, y: 0, src: ""}
    if (wr.found) {
        res.x := wr.x + wr.w - Round(0.01 * wr.w)
        if (st.found && st.y >= wr.y - 10 && st.y <= wr.y + 0.15 * wr.h) {
            res.y := st.y + st.h // 2
            res.src := "window top-right + Settings row"
        } else {
            res.y := wr.y + Round(0.028 * wr.h)
            res.src := "window top-right"
        }
        res.ok := true
        return res
    }
    if (st.found) {
        mon := MonitorOf(st.x + st.w // 2, st.y + st.h // 2)
        res.x := mon.right - Round(0.01 * mon.w)
        res.y := st.y + st.h // 2
        res.src := "Settings row + monitor edge"
        res.ok := true
        return res
    }
    return res
}

; Is there an icon glyph (light strokes on the dark title bar) at this point?
; Compares a small box around the point against the bar background sampled just
; to its left, so it is independent of the theme's exact colors.
SeesGlyph(cx, cy) {
    bg := (Lum(PixelColor(cx - 60, cy)) + Lum(PixelColor(cx - 45, cy + 6))) // 2
    bright := 0
    yy := cy - 9
    while (yy <= cy + 9) {
        xx := cx - 9
        while (xx <= cx + 9) {
            if (Lum(PixelColor(xx, yy)) > bg + 45)
                bright++
            xx += 3
        }
        yy += 3
    }
    return (bright >= 3)
}

PixelColor(x, y) {
    PixelGetColor, c, %x%, %y%, RGB
    return c
}

Lum(c) {
    R := (c >> 16) & 0xFF, G := (c >> 8) & 0xFF, B := c & 0xFF
    return (R * 299 + G * 587 + B * 114) // 1000
}

; Final step: make the GSPro range the active window, park the cursor in the
; corner out of the way, and press A to reset the aim (the focusing click throws
; the aim off, A snaps it back to default).
; The screen area GSPro's menu fills: GSPro's own rectangle when it looks right,
; otherwise (no usable size, or a scaled rectangle on mixed-scaling displays) the
; whole monitor GSPro is on. A windowed GSPro inside its monitor keeps its rectangle.
MenuClickArea(gw, mon) {
    mw := mon.right - mon.left, mh := mon.bottom - mon.top
    full := {x: mon.left, y: mon.top, w: mw, h: mh}
    if (!gw.found || gw.w <= 0 || gw.h <= 0)
        return full
    if (gw.w * gw.h >= 0.9 * mw * mh)
        return gw
    inside := gw.x >= mon.left && gw.x + gw.w <= mon.right && gw.y >= mon.top && gw.y + gw.h <= mon.bottom
    ; A rectangle pinned to the monitor's top-left corner and short of its size is
    ; the scaled one; anything else inside the monitor is a real window.
    scaled := (gw.x = mon.left && gw.y = mon.top && Abs(gw.w / mw - gw.h / mh) < 0.02)
    return (inside && !scaled) ? gw : full
}

; Where to click on the GSPro main menu without pressing anything: in the scenery
; below the header and above the tiles, to the right of the ProTee United VX window
; when it sits over GSPro, never on text and never on that window.
MenuIdleClickPoint(gw, scan) {
    top := gw.y + Round(gw.h * 0.18), bot := gw.y + Round(gw.h * 0.55)
    left := gw.x + Round(gw.w * 0.05), right := gw.x + Round(gw.w * 0.88)   ; clear of the side tabs
    cw := WinRectByTitle("protee united")
    over := cw.found && cw.x < right && cw.x + cw.w > left && cw.y < bot && cw.y + cw.h > top
    cands := []
    if (over) {
        cy := Min(Max(cw.y + cw.h // 2, top), bot)
        if (cw.x + cw.w < right - 40)
            cands.Push({x: (cw.x + cw.w + right) // 2, y: cy, why: "right of the ProTee United VX window"})
        if (cw.x > left + 40)
            cands.Push({x: (left + cw.x) // 2, y: cy, why: "left of the ProTee United VX window"})
    }
    cands.Push({x: gw.x + Round(gw.w * 0.70), y: gw.y + Round(gw.h * 0.40), why: "open scenery"})
    cands.Push({x: gw.x + Round(gw.w * 0.30), y: gw.y + Round(gw.h * 0.40), why: "open scenery"})
    for i, p in cands {
        if (over && p.x >= cw.x && p.x <= cw.x + cw.w && p.y >= cw.y && p.y <= cw.y + cw.h)
            continue
        onText := false
        for k, ln in scan.lines
            if (p.x >= ln.x - 25 && p.x <= ln.x + ln.w + 25 && p.y >= ln.y - 25 && p.y <= ln.y + ln.h + 25)
                onText := true
        if (!onText)
            return p
    }
    return cands[1]
}

FinishUp(menuMode := false) {
    global gBannerMon, gPeekOn
    if (gPeekOn) {
        GSProBackInFront()
        Log("GSPro is back in front of ProTee Labs.")
    }
    gw := WinRectByTitle("gspro", "configuration")
    if (!gw.found && !GSProWindowOpen()) {
        Log("GSPro window not found for final focus / aim-reset; skipping.")
        return
    }
    if (gw.found)
        WinActivate, % "ahk_id " gw.hwnd
    else
        WinActivate, GSPro                     ; title starts with GSPro (default match mode)
    ; Park on the monitor the banner confirmed as GSPro's; fall back to the window's own monitor.
    mon := IsObject(gBannerMon) ? gBannerMon : (gw.found ? MonitorOf(gw.x + gw.w // 2, gw.y + gw.h // 2) : MonitorOf(0, 0))
    if (menuMode) {
        ; Stop-at-menu: click an empty spot on GSPro so GSPro comes to the front and
        ; the ProTee United VX window drops behind it - what clicking PRACTICE does.
        ; No aim-reset here - not on the range.
        area := MenuClickArea(gw, mon)
        p := MenuIdleClickPoint(area, OcrRegion(area.x, area.y, area.w, area.h))
        ClickAt(p.x, p.y)
        Sleep, 300
        MouseMove, % mon.right - 2, % mon.bottom - 2, 0
        Log("Final: stopped at the GSPro main menu, clicked GSPro at " p.x "," p.y " (" p.why ") to put the ProTee window behind it, parked cursor.")
        return
    }
    cx := mon.left + (mon.right - mon.left) // 2
    cy := mon.top + (mon.bottom - mon.top) // 2
    ClickAt(cx, cy)
    Sleep, 300
    MouseMove, % mon.right - 2, % mon.bottom - 2, 0
    Sleep, 150
    Send, a
    Log("Final: focused GSPro, parked cursor in the GSPro-screen corner, pressed A to reset aim.")
}


; ===========================================================================
;  MENU FINGERPRINTS  (confirm we're on the right screen before clicking)
; ===========================================================================
IsGSProConfig(scan) {
    t := scan.lc
    return (InStr(t, "play") && (InStr(t, "quit") || InStr(t, "resolution") || InStr(t, "graphics")))
}
IsGSProMenu(scan) {
    t := scan.lc
    return (InStr(t, "practice") && (InStr(t, "local match") || InStr(t, "challenges") || InStr(t, "online match")))
}
IsPracticeRangeScreen(scan) {
    t := scan.lc
    ; Tolerant: OCR may split "PRACTICE RANGE" / "ON COURSE PRACTICE" across lines,
    ; so accept any signal unique to this screen.
    return ( InStr(t, "on course")
          || InStr(t, "endless bucket")
          || InStr(t, "head to the range")
          || InStr(t, "additional ranges")
          || (InStr(t, "practice") && InStr(t, "range")) )
}
; GSPro's launcher while it downloads a GSPro update. Its plain "Looking for
; updates" / "Checking for updates" check is NOT this: that shows at every start.
GSProUpdating(scan) {
    t := scan.lc
    return (InStr(t, "do not close") || InStr(t, "downloading update") || InStr(t, "starting download")
         || InStr(t, "grabbing version") || RegExMatch(t, "downloading:? *\d+ *%")) ? true : false
}
; Any one of its three lines is enough, or its two buttons together (TRY
; CONNECTION is on no other ProTee screen): on one screen the ProTee United VX
; window, always on top, can sit over the popup's words.
IsTroubleshootPopup(scan) {
    return (Says(scan, "failed to connect") || Says(scan, "connection troubleshooting") || Says(scan, "finding a solution")
         || (Says(scan, "try connection") && Says(scan, "close")))
}
StatusGood(scan) {
    return (Says(scan, "finding ball") || Says(scan, "ready for shot"))
}
; ProTee Labs' warning box: "GSPro's ProTee VX connector could not be found. If
; the ProTee VX option is not available in the GSPro connector window, ...".
IsConnectorWarning(scan) {
    return (Says(scan, "connector could not be found")
         || (Says(scan, "could not be found") && Says(scan, "gspro connector"))) ? true : false
}

; The OK button of that warning. First choice: a line that is just "OK", below
; the warning's first line, not far under it and not off to one side of it.
; If the text reader did not give the two letters on the button, work the spot
; out from the warning's own text: the button sits centred under it, 8.7 text
; lines below the first line (the same at every screen size).
FindWarningOk(scan) {
    wl := FindLine(scan, "could not be found")
    if (!wl.found)
        return {found: false}
    best := {found: false}
    for i, ln in scan.lines {
        t := LowerStr(Trim(ln.text, " .`t"))
        if (t != "ok" && t != "0k")
            continue
        cx := ln.x + ln.w // 2
        if (ln.y <= wl.y || ln.y - wl.y > 22 * wl.h || cx < wl.x - wl.w // 4 || cx > wl.x + wl.w + wl.w // 4)
            continue
        if (!best.found || ln.y < best.y)
            best := {found: true, x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text, how: "read"}
    }
    if (best.found)
        return best
    pitch := Round(wl.h * 1.4)
    for i, ln in scan.lines {                ; the warning's second line gives the real line spacing
        if (ln.y > wl.y && ln.y - wl.y < 3 * wl.h && InStr(LowerStr(ln.text), "not available")) {
            pitch := ln.y - wl.y
            break
        }
    }
    cx := wl.x + wl.w // 2, cy := wl.y + wl.h // 2 + Round(8.7 * pitch)
    return {found: true, x: cx - 10, y: cy - 8, w: 20, h: 16, text: "OK", how: "position"}
}

; How much of the ProTee window the last read covered: " (read 41 lines, from 2%
; to 98% of the window's width)". Text that only starts a third of the way in
; means part of the window was not read.
ReadSpan(scan) {
    if (!scan.HasKey("win") || scan.win.w <= 0)
        return ""
    n := 0, lo := "", hi := ""
    for i, ln in scan.lines {
        n++
        a := ln.x - scan.win.x, b := a + ln.w
        if (lo = "" || a < lo)
            lo := a
        if (hi = "" || b > hi)
            hi := b
    }
    if (!n)
        return " (nothing was read in the ProTee window)"
    return " (read " n " lines in the ProTee window, from " Round(lo * 100 / scan.win.w) "% to " Round(hi * 100 / scan.win.w) "% of its width)"
}

; ProTee's Settings panel: its title plus words from its menu. strict = at
; least two of them (used when nothing else says a Settings panel is expected).
IsSettingsPanel(scan, strict := false) {
    if (!Says(scan, "settings"))
        return false
    hits := 0
    for i, w in ["calibrate system", "troubleshoot", "game options", "exit application", "club bag", "shot recording", "physics", "customize"]
        if (Says(scan, w))
            hits++
    return hits >= (strict ? 2 : 1)
}


; ===========================================================================
;  WINDOW-SCOPED + FULL-SCREEN OCR
; ===========================================================================
WinRectByTitle(include, exclude := "") {
    UseRealPixels()
    incL := LowerStr(include)
    excL := LowerStr(exclude)
    WinGet, idList, List
    Loop, %idList% {
        id := idList%A_Index%
        WinGetTitle, t, ahk_id %id%
        if (t = "")
            continue
        tl := LowerStr(t)
        if (!InStr(tl, incL))
            continue
        if (exclude != "" && InStr(tl, excL))
            continue
        WinGetPos, wx, wy, ww, wh, ahk_id %id%
        if (ww <= 0 || wh <= 0)
            continue
        return {found: true, x: wx, y: wy, w: ww, h: wh, hwnd: id, title: t}
    }
    return {found: false}
}

ScanWin(include, exclude := "") {
    r := {found: false, lines: [], text: "", lc: ""}
    wr := WinRectByTitle(include, exclude)
    if (!wr.found)
        return r
    o := OcrRegion(wr.x, wr.y, wr.w, wr.h)
    r.found := true
    r.lines := o.lines
    r.text  := o.text
    r.lc    := LowerStr(o.text)
    r.win   := wr
    return r
}

; REAL PIXEL POSITIONS ON EVERY SCREEN.
; On a PC whose screens use different Windows scale settings (150% on the
; projector, 125% on a touch screen, say) Windows hands a program like this one
; made-up, "scaled" positions for windows and screens that are not on the main
; screen - while screen captures and mouse clicks use real pixels. The two then
; no longer line up: only part of a window on such a screen gets read (seen on a
; bay: the left third of the ProTee window was never read, so its Settings panel
; was never noticed and never closed). Asking Windows for per-monitor awareness
; switches that scaling off, so a window's position, a capture and a click all
; mean the same pixels. Windows 10 1607 and later; on an older Windows the call
; does nothing and everything works as before.
; Windows can drop the setting for a moment while one of this program's own
; windows is moved or a message box is up, so it is asked for again wherever
; positions are read, not just once at the start.
UseRealPixels() {
    global gRealPixels
    DllCall("SetThreadDpiAwarenessContext", "Ptr", -3, "Ptr")
    ctx := DllCall("GetThreadDpiAwarenessContext", "Ptr")
    gRealPixels := (ctx && DllCall("GetAwarenessFromDpiAwarenessContext", "Ptr", ctx, "Int") = 2)
    return gRealPixels
}

; One screen's own Windows scale setting, in percent ("" when Windows can't say).
ScreenScalePct(l, t, r, b) {
    VarSetCapacity(rc, 16, 0)
    NumPut(l, rc, 0, "Int"), NumPut(t, rc, 4, "Int"), NumPut(r, rc, 8, "Int"), NumPut(b, rc, 12, "Int")
    hMon := DllCall("MonitorFromRect", "Ptr", &rc, "UInt", 2, "Ptr")
    dx := 0, dy := 0
    if (!hMon || DllCall("shcore\GetDpiForMonitor", "Ptr", hMon, "Int", 0, "UInt*", dx, "UInt*", dy) != 0 || !dx)
        return ""
    return Round(dx / 96 * 100)
}

; "[1] 3456x2160 at 0,0 (main) 150%  [2] 1920x1080 at 3456,0 125%" plus how positions are measured.
ScreensLine() {
    global gRealPixels
    UseRealPixels()
    SysGet, cnt, MonitorCount
    SysGet, prim, MonitorPrimary
    s := "", first := "", mixed := false
    Loop, %cnt% {
        SysGet, m, Monitor, %A_Index%
        pct := ScreenScalePct(mLeft, mTop, mRight, mBottom)
        if (A_Index = 1)
            first := pct
        else if (pct != first)
            mixed := true
        s .= " [" A_Index "] " (mRight - mLeft) "x" (mBottom - mTop) " at " mLeft "," mTop (A_Index = prim ? " (main)" : "") (pct != "" ? " " pct "%" : "")
    }
    s .= gRealPixels ? "; positions are real pixels on every screen"
                     : "; positions are as Windows reports them (this Windows can't give real pixels per screen"
                       . (mixed ? " - the screens use different scale settings, so reading the other screens may be off)" : ")")
    return s
}

ScanScreen() {
    UseRealPixels()
    result := {lines: [], text: "", lc: ""}
    SysGet, monCount, MonitorCount
    Loop, %monCount% {
        SysGet, m, Monitor, %A_Index%
        w := mRight - mLeft, h := mBottom - mTop
        if (w <= 0 || h <= 0)
            continue
        o := OcrRegion(mLeft, mTop, w, h)
        for i, ln in o.lines
            result.lines.Push(ln)
        result.text .= o.text
    }
    result.lc := LowerStr(result.text)
    return result
}

ScanProTee() {
    global ProTeeTitle
    if (ProTeeTitle != "") {
        wr := FindProTeeWindow()
        if (wr.found) {
            o := OcrRegion(wr.x, wr.y, wr.w, wr.h)
            return {found: true, lines: o.lines, text: o.text, lc: LowerStr(o.text), win: wr}
        }
    }
    return ScanScreen()
}

; The tab/status window is titled exactly "ProTee" - but "ProTee United VX" also
; contains that text, and there can be more than one "ProTee" window. Exclude the
; VX window, then pick the largest remaining match (the full-screen tab/status
; window, not a small child), which is the one with SUMMARY/JOHN/RANGE.
FindProTeeWindow() {
    global ProTeeTitle
    UseRealPixels()
    incL := LowerStr(ProTeeTitle)
    best := {found: false}
    bestArea := -1
    WinGet, idList, List
    Loop, %idList% {
        id := idList%A_Index%
        WinGetTitle, t, ahk_id %id%
        if (t = "")
            continue
        tl := LowerStr(t)
        if (!InStr(tl, incL))
            continue
        if (InStr(tl, "united") || InStr(tl, "vx"))   ; skip the ProTee United VX window
            continue
        WinGetPos, wx, wy, ww, wh, ahk_id %id%
        if (ww <= 0 || wh <= 0)
            continue
        area := ww * wh
        if (area > bestArea) {
            bestArea := area
            best := {found: true, x: wx, y: wy, w: ww, h: wh, hwnd: id, title: t}
        }
    }
    return best
}

; OCR a screen rectangle; returned coordinates are absolute screen coords.
; scale > 1 reads an enlarged copy (for small text); coordinates still come back
; in real screen pixels.
OcrRegion(x, y, w, h, scale := 1) {
    global hBanner, gBannerCloaked, gBannerVisible
    UseRealPixels()
    o := {lines: [], text: ""}
    if (w <= 0 || h <= 0)
        return o
    ; Fallback for Windows versions without capture-exclusion: lift the banner out
    ; of the shot so OCR always reads what is behind it, then put it straight back.
    hid := false
    if (hBanner && gBannerVisible && !gBannerCloaked) {
        Gui, Banner:Hide
        hid := true
        Sleep, 60
    }
    hbm := (scale > 1) ? HBitmapFromScreenScaled(x, y, w, h, scale) : HBitmapFromScreen(x, y, w, h)
    if (hid)
        Gui, Banner:Show, NoActivate
    stream := HBitmapToRandomAccessStream(hbm)
    DllCall("DeleteObject", "Ptr", hbm)
    res := ocr_words(stream)
    for i, ln in res.lines {
        if (scale > 1)
            ln.x := Round(ln.x / scale), ln.y := Round(ln.y / scale), ln.w := Round(ln.w / scale), ln.h := Round(ln.h / scale)
        ln.x += x
        ln.y += y
        for j, w in ln.words {
            if (scale > 1)
                w.x := Round(w.x / scale), w.y := Round(w.y / scale), w.w := Round(w.w / scale), w.h := Round(w.h / scale)
            w.x += x
            w.y += y
        }
        o.lines.Push(ln)
    }
    o.text := res.text
    return o
}


; ===========================================================================
;  FIND / CLICK HELPERS
; ===========================================================================
FindLine(scan, needle) {
    nl := LowerStr(needle)
    for i, ln in scan.lines {
        if (InStr(LowerStr(ln.text), nl))
            return {found: true, x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text}
    }
    return {found: false}
}

FindLineExact(scan, needle) {
    nl := Fold(needle)
    for i, ln in scan.lines {
        if (Fold(ln.text) = nl)
            return {found: true, x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text}
    }
    return {found: false}
}

; A word folded for matching: lower case, letters only, common OCR slips mended
; (1 | ! l read for i, 0 read for o). Only compared against words with no real l.
NormWord(t) {
    t := LowerStr(t)
    t := RegExReplace(t, "[1|!l]", "i")
    t := StrReplace(t, "0", "o")
    return RegExReplace(t, "[^a-z]")
}

; Click target covering words a..b of one line.
WordBox(a, b) {
    x2 := Max(a.x + a.w, b.x + b.w), y1 := Min(a.y, b.y), y2 := Max(a.y + a.h, b.y + b.h)
    return {found: true, x: a.x, y: y1, w: x2 - a.x, h: y2 - y1, text: (a = b) ? a.text : a.text " " b.text}
}

FindPlay(scan) {
    for i, ln in scan.lines {
        lt := LowerStr(Trim(ln.text))
        if (InStr(lt, "play!") || lt = "play" || (InStr(lt, "play") && !InStr(lt, "player") && !InStr(lt, "display") && StrLen(lt) <= 6))
            return {found: true, x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text}
    }
    return {found: false}
}

FindPracticeTile(scan) {
    ; Old GSPro menu: the PRACTICE label comes back as a line of its own.
    r := FindLineExact(scan, "practice")
    if (r.found)
        return r
    ; New GSPro menu (Nov 2026): PLAY PRACTICE CHALLENGES TOURNAMENTS ONLINE MATCH sit
    ; in one straight row and OCR can return the row as one line - whose middle is
    ; CHALLENGES. Click the PRACTICE word itself: the lowest one on screen is the tile
    ; label (not a sentence in the banner above the tiles).
    best := ""
    for i, ln in scan.lines {
        ws := ln.words
        for j, w in ws {
            if (NormWord(w.text) != "practice")
                continue
            nxt := (j < ws.Length()) ? NormWord(ws[j + 1].text) : ""
            prv := (j > 1) ? NormWord(ws[j - 1].text) : ""
            if (nxt = "range" || prv = "course")        ; "practice range" / "on course practice"
                continue
            if (!IsObject(best) || w.y > best.y)
                best := w
        }
    }
    return IsObject(best) ? WordBox(best, best) : {found: false}
}

; The PRACTICE RANGE tile (left), not the heading and not ON COURSE PRACTICE.
; The distinctive word is "range" - the other tile is "on course practice" with no
; "range". The heading and subtitle sit ABOVE the tile, so the lowest on-screen
; "range" that isn't part of "on course" is the tile (works whether OCR keeps
; "PRACTICE RANGE" as one line or splits it into PRACTICE / RANGE).
FindPracticeRangeTile(scan) {
    ; New GSPro (Nov 2026): the tiles read GSPRO PRACTICE RANGE | ON COURSE PRACTICE |
    ; ADDITIONAL RANGES, side by side. Click the "GSPRO PRACTICE" words themselves.
    for i, ln in scan.lines {
        ws := ln.words, n := ws.Length()
        for j, w in ws {
            t := NormWord(w.text)
            if (t = "gspropractice")
                return WordBox(w, w)
            if (t = "gspro" && j < n && NormWord(ws[j + 1].text) = "practice")
                return WordBox(w, ws[j + 1])
            if (t = "gs" && j + 1 < n && NormWord(ws[j + 1].text) = "pro" && NormWord(ws[j + 2].text) = "practice")
                return WordBox(w, ws[j + 2])
        }
    }
    ; Old GSPro: the lowest line mentioning "range", skipping On Course Practice
    ; (and Additional Ranges, which only the new screen has).
    best := "", besty := -1
    for i, ln in scan.lines {
        lt := LowerStr(ln.text)
        if (!InStr(lt, "range"))
            continue
        if (InStr(lt, "on course") || InStr(lt, "additional"))
            continue
        if (ln.y > besty) {
            besty := ln.y
            best := ln
        }
    }
    if (best = "")
        return {found: false}
    return {found: true, x: best.x, y: best.y, w: best.w, h: best.h, text: best.text}
}

; The popup CLOSE button is exactly "CLOSE" (distinct from "CLOSE SETTINGS").
FindCloseButton(scan) {
    return FindLineExact(scan, "close")
}

FindTab(scan, name) {
    r := FindLineExact(scan, name)
    if (r.found)
        return r
    return FindLine(scan, name)
}

ClickLineObj(ln) {
    ClickAt(ln.x + ln.w // 2, ln.y + ln.h // 2)
}

; Move to the point, pause so the UI registers the cursor, THEN click. The pause
; is what stops fast misfires (cursor teleporting in and clicking before the
; control is ready). ClickDelayMs is adjustable in Setup.
ClickAt(x, y) {
    global ClickDelayMs
    UseRealPixels()
    MouseMove, %x%, %y%, 10
    Sleep, %ClickDelayMs%
    Click
    Sleep, 250
}

; Ask Windows where the Play button is, instead of reading it off the screen.
; The GSPro Configuration dialog is a normal Windows dialog, so its buttons are
; real controls with names and exact screen positions. This is immune to display
; scaling, resolution, blur, and anything covering the window.
FindPlayControl(hwnd) {
    UseRealPixels()
    if (!hwnd)
        return {found: false}
    WinGet, cl, ControlList, ahk_id %hwnd%
    if (cl = "")
        return {found: false}
    Loop, Parse, cl, `n
    {
        ctl := A_LoopField
        if (ctl = "")
            continue
        ControlGetText, txt, %ctl%, ahk_id %hwnd%
        t := LowerStr(Trim(txt))
        if (t = "")
            continue
        if (InStr(t, "play") && !InStr(t, "display") && !InStr(t, "player") && StrLen(t) <= 8) {
            ControlGet, chwnd, Hwnd,, %ctl%, ahk_id %hwnd%
            if (!chwnd)
                continue
            VarSetCapacity(rc, 16, 0)
            if (!DllCall("GetWindowRect", "Ptr", chwnd, "Ptr", &rc))
                continue
            l := NumGet(rc, 0, "Int"), tp := NumGet(rc, 4, "Int")
            r := NumGet(rc, 8, "Int"), b := NumGet(rc, 12, "Int")
            if (r <= l || b <= tp)
                continue
            return {found: true, x: (l + r) // 2, y: (tp + b) // 2, ctl: ctl, text: txt}
        }
    }
    return {found: false}
}

; List a dialog's controls and their captions, for the log.
RowReadDesc(x) {
    if (!x.found)
        return "button row not seen"
    return x.connected ? "Connected" : (x.text != "" ? x.text : "button row seen, no status read")
}

; The connector window's labels that have words (the many 0.0 number boxes are
; skipped), for Test Screen Read.
ConnectorLabelList(hwnd) {
    out := "", n := 0
    if (!WindowResponds(hwnd))
        return "    (the window is not responding right now)`n"
    WinGet, cl, ControlList, ahk_id %hwnd%
    Loop, Parse, cl, `n
    {
        if (A_LoopField = "")
            continue
        ControlGetText, t, %A_LoopField%, ahk_id %hwnd%
        t := Trim(t)
        if (t = "" || RegExMatch(t, "^[\d.,\s+-]+$"))
            continue
        if (++n > 30)
            break
        ControlGet, ch, Hwnd,, %A_LoopField%, ahk_id %hwnd%
        out .= "    [" SubStr(t, 1, 40) "]" ((ch && !DllCall("IsWindowVisible", "Ptr", ch)) ? "  (hidden - on another tab)" : "") "`n"
    }
    return (out = "" ? "    (none - Windows does not expose them; the screen read is used)`n" : out)
}

DumpControls(hwnd) {
    out := ""
    if (!hwnd)
        return "    (no window)`n"
    WinGet, cl, ControlList, ahk_id %hwnd%
    Loop, Parse, cl, `n
    {
        if (A_LoopField = "")
            continue
        ControlGetText, t, %A_LoopField%, ahk_id %hwnd%
        out .= "    " A_LoopField " = [" t "]`n"
    }
    return (out = "" ? "    (none - not a standard Windows dialog)`n" : out)
}

LogFallback(step, scan) {
    global dbgFallbackLogged
    if (dbgFallbackLogged)
        return
    dbgFallbackLogged := true
    r := scan.win
    where := IsObject(r) ? " Windows reported that window at x" r.x " y" r.y " w" r.w " h" r.h "." : " Windows gave no usable size for the GSPro window."
    Log("NOTE: " step " was not readable inside the GSPro window itself, but the whole-screen read found it." where
      . " If that rectangle looks wrong for where the window actually is, the two displays are very likely on different scaling.")
}

; The GSPro main window is open (any size - some setups report no usable rectangle).
GSProWindowOpen() {
    dhw := A_DetectHiddenWindows
    DetectHiddenWindows, Off
    WinGet, idList, List
    found := false
    Loop, %idList% {
        WinGetTitle, t, % "ahk_id " idList%A_Index%
        tl := LowerStr(t)
        if (InStr(tl, "gspro") && !InStr(tl, "configuration")) {
            found := true
            break
        }
    }
    DetectHiddenWindows, %dhw%
    return found
}

MonitorOf(x, y) {
    UseRealPixels()
    SysGet, cnt, MonitorCount
    Loop, %cnt% {
        SysGet, m, Monitor, %A_Index%
        if (x >= mLeft && x < mRight && y >= mTop && y < mBottom)
            return {left: mLeft, top: mTop, right: mRight, bottom: mBottom, w: mRight - mLeft, h: mBottom - mTop}
    }
    SysGet, pw, 0
    SysGet, ph, 1
    return {left: 0, top: 0, right: pw, bottom: ph, w: pw, h: ph}
}

LowerStr(s) {
    StringLower, o, s
    return o
}


; ===========================================================================
;  SHELLY  (Gen1 relay API + Gen2/Plus/Gen3 RPC, auto-detected)
; ===========================================================================
ShellySet(state) {
    global ShellyIP, ShellyGen
    if (ShellyIP = "")
        return false
    if (ShellyGen = "")
        DetectShellyGen()
    res := HttpGet(ShellyUrl(ShellyGen, state))
    if (!res.ok) {
        alt := (ShellyGen = 2) ? 1 : 2
        res := HttpGet(ShellyUrl(alt, state))
        if (res.ok)
            ShellyGen := alt
    }
    Log("Shelly " state " -> " (res.ok ? "OK (" res.status ")" : "FAILED (" res.err ")"))
    return res.ok
}

ShellyUrl(gen, state) {
    global ShellyIP
    if (gen = 2)
        return "http://" ShellyIP "/rpc/Switch.Set?id=0&on=" (state = "on" ? "true" : "false")
    return "http://" ShellyIP "/relay/0?turn=" state
}

DetectShellyGen() {
    global ShellyIP, ShellyGen
    res := HttpGet("http://" ShellyIP "/shelly")
    if (res.ok && InStr(res.text, """gen"":"))
        ShellyGen := 2
    else if (res.ok)
        ShellyGen := 1
    else
        ShellyGen := ""
    return ShellyGen
}

HttpGet(url) {
    obj := {ok: false, status: 0, text: "", err: ""}
    try {
        whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        whr.SetTimeouts(4000, 4000, 4000, 4000)
        whr.Open("GET", url, false)
        whr.Send()
        obj.status := whr.Status
        obj.text   := whr.ResponseText
        obj.ok     := (whr.Status >= 200 && whr.Status < 300)
        if (!obj.ok)
            obj.err := "HTTP " whr.Status
    } catch e {
        ; one line for the log: Windows' error number, no empty COM detail rows
        obj.err := Trim(RegExReplace(e.message, "s)[\r\n].*"), " -`t") " (no answer from that address)"
    }
    return obj
}


; ===========================================================================
;  FAILURE REPORT - whenever a run stops without finishing (every alert, the
;  quiet stops, a Settings panel that would not close, ESC, a freeze), one block
;  goes into events.log with everything needed to see what happened: version,
;  Windows, every screen, the settings, how far the run got, the windows that
;  were open, the golf software found, and every line of text read off the
;  screens it looks at, with its position.
;  Kept small and private on purpose:
;   - only the main screen and the screens holding the golf software are read
;     and pictured (ReportScreens); a TV or a second desktop is left out;
;   - a window's title is only written for the golf software;
;   - a picture is saved only when the run stops (not for an alert the run
;     survives), made smaller first, at most 2 sets per start; the folder keeps
;     the newest 12 pictures and none older than 30 days (PruneFailurePictures);
;     FailurePictures=0 in settings.ini switches pictures off altogether;
;   - the log itself turns over at 2 MB (RotateLog).
;  Nothing leaves the PC.
;  withText = false: no screen reading (used where the reader itself may be
;  the problem, and by the watchdog copy, which must stay light).
;  pictures = false: the run goes on after this report, so no picture.
; ===========================================================================
FailureReport(reason, withText := true, pictures := true) {
    global
    local r, cnt, prim, m, mLeft, mTop, mRight, mBottom, i, n, id, t, pid, path, exe, x, y, w, h, mm, shown
    local apps, p, role, roles, pt, cs, stamp, dir, pics, f, ok, o, ln, lines, wr, el, scr, k, golf, nogolf, held
    if (++gReports > 6)                    ; a loop of failures must not flood the log or the disk
        return
    UseRealPixels()
    FormatTime, stamp, , yyyyMMdd-HHmmss
    dir := SettingsDir "\failures"
    r := "===== FAILURE REPORT: " reason " =====`n"
    r .= "AutoStart " gVersion " (" (A_IsCompiled ? "program" : "script") ", AutoHotkey " A_AhkVersion (A_IsUnicode ? " Unicode " : " ANSI ") (A_PtrSize * 8) "-bit)"
       . " on Windows " A_OSVersion (A_Is64bitOS ? " 64-bit" : " 32-bit") ", user " (A_IsAdmin ? "IS administrator" : "not administrator") "`n"
    if (gWdPid = "") {
        el := startTick ? (A_TickCount - startTick) // 1000 : 0
        held := (gBlockMs >= 1000 ? gBlockMs // 1000 " s behind another program's full-screen window" : "")
        held .= (pausedMs - gBlockMs >= 1000 ? (held = "" ? "" : ", ") (pausedMs - gBlockMs) // 1000 " s for an update" : "")
        r .= "Run so far (" el " s" (held != "" ? ", paused " held : "")
           . (gPeeks ? ", ProTee Labs brought in front " gPeeks " time(s)" : "") "): Play " YN(playClicked)
           . ", PRACTICE " YN(practiceClicked) ", range " YN(rangeClicked) ", main menu reached (stop-at-menu) " YN(menuReady)
           . ", ProTee United VX Connected " YN(connOk) ", restarts used " connRestarts " of " ConnRestartsAllowed() ", power-cycle tries " tries
           . ", Settings-panel closes " settingsCloses ", profile tab " YN(johnClicked) "`n"
    } else
        r .= "Written by the watchdog copy (the main copy was closed first; the run's own lines are above).`n"
    r .= "Settings: " SettingsLine() "`n"
    ; --- screens ---
    SysGet, cnt, MonitorCount
    SysGet, prim, MonitorPrimary
    r .= "Screens (" cnt "):" ScreensLine() "`n"
    ; --- windows on screen, top first ---
    r .= "Windows open (top first):`n"
    shown := 0
    WinGet, n, List
    Loop, %n% {
        id := n%A_Index%
        WinGetTitle, t, ahk_id %id%
        if (t = "")
            continue
        WinGet, pid, PID, ahk_id %id%
        path := ProcessPathOf(pid)
        SplitPath, path, exe
        WinGetPos, x, y, w, h, ahk_id %id%
        WinGet, mm, MinMax, ahk_id %id%
        ; A window's title is only written for the golf software; any other
        ; program is listed by its program name, size and place alone.
        golf := (SimRole(t, exe) != "" || InStr(t, "ProTee Auto-Start"))
        r .= "  " (golf ? """" SubStr(t, 1, 70) """ " : "") "[" exe "] " w "x" h " at " x "," y (mm = -1 ? " (minimized)" : "") "`n"
        if (++shown >= 25)
            break
    }
    ; --- the golf software ---
    apps := SimApps()
    r .= "Golf software found:"
    if (!apps.list.Length())
        r .= " none"
    for i, p in apps.list {
        roles := ""
        for role in p.roles
            roles .= (roles = "" ? "" : "+") role
        r .= "`n  " roles ": " (p.path != "" ? p.path : p.exe)
    }
    r .= "`n"
    wr := (ProTeeTitle != "") ? FindProTeeWindow() : {found: false}
    r .= "ProTee window (title contains """ ProTeeTitle """): " (wr.found ? """" wr.title """ " wr.w "x" wr.h " at " wr.x "," wr.y : "NOT found") "`n"
    ; --- which screens are looked at: the main one and every one that holds a
    ;     window of the golf software. Any other screen is left out of the
    ;     pictures and of the text below. ---
    scr := ReportScreens(apps, wr)
    r .= "Screens in this report:"
    for k in scr
        r .= " " k
    r .= " (the main screen and the ones with the golf software)`n"
    ; --- pictures: one per such screen, made smaller, and only when the run
    ;     stops here; never more than 2 sets per start ---
    ; No golf software open at all: whatever is on screen then (a desktop, a
    ; browser) is not AutoStart's business - no picture and no screen text.
    nogolf := !apps.list.Length() && !wr.found
    if (!FailurePictures)
        r .= "Pictures: switched off (settings.ini, [Recovery] FailurePictures=0)`n"
    else if (nogolf)
        r .= "Pictures and screen text: none (no golf software is open, so nothing on screen is kept)`n"
    else if (!pictures)
        r .= "Pictures: none (the run goes on after this)`n"
    else if (gPicSets >= 2)
        r .= "Pictures: none (2 sets were already saved this start)`n"
    else {
        gPicSets++
        pics := ""
        FileCreateDir, %dir%
        for k in scr {
            SysGet, m, Monitor, %k%
            f := dir "\fail-" stamp "-screen" k ".jpg"
            ok := SaveScreenPicture(mLeft, mTop, mRight - mLeft, mBottom - mTop, f)
            pics .= (pics = "" ? "" : ", ") (ok ? "fail-" stamp "-screen" k ".jpg" : "screen " k " could not be saved")
        }
        r .= "Pictures (folder " dir "): " pics "`n"
    }
    PruneFailurePictures(dir)
    ; --- what the reader sees, screen by screen ---
    if (withText && !nogolf) {
        cs := ConnectorStatus()
        r .= "ProTee United VX window: " ConnectorDesc(cs) (cs.window ? " (read from " (cs.via != "" ? cs.via : "nothing readable") ")" : "") "`n"
        pt := ScanProTee()
        r .= "ProTee read: connection popup " YN(IsTroubleshootPopup(pt)) ", status FINDING BALL / READY FOR SHOT " YN(StatusGood(pt))
           . ", Settings panel " YN(IsSettingsPanel(pt)) ", connector-not-found warning " YN(IsConnectorWarning(pt))
           . ", already-connected box " YN(IsAlreadyConnected(pt)) "`n"
        for k in scr {
            SysGet, m, Monitor, %k%
            o := OcrRegion(mLeft, mTop, mRight - mLeft, mBottom - mTop)
            lines := 0
            for i, ln in o.lines
                lines++
            r .= "Text read on screen " k " (" lines " lines; left,top widthxheight | text):`n"
            for i, ln in o.lines {
                if (i > 120) {
                    r .= "  ... " (lines - 120) " more lines`n"
                    break
                }
                r .= "  " ln.x "," ln.y " " ln.w "x" ln.h " | " SubStr(ln.text, 1, 120) "`n"
            }
        }
    }
    r .= "===== END OF REPORT ====="
    Log(r)
}

YN(v) {
    return v ? "yes" : "no"
}

; Every setting in one line. The alert link and the Shelly address are only
; reported as set or blank: the log is something people share.
SettingsLine() {
    global
    return "wait for Connected " (WaitConnected ? "on" : "off") " (" ConnectWaitSec " s, restarts " ConnectRestarts ", then one with a power-cycle " (RestartPowerCycle ? "on" : "off") ", settle " RestartSettleSec " s" ", warning grace " WarnRestartSec " s, GSPro given " GSProWaitSec " s to open), failure pictures " (FailurePictures ? "on" : "off")
         . ", stop at main menu " (StopAtMenu ? "on" : "off") ", pause mouse/keyboard " (LockInputWhileRunning ? "on" : "off")
         . " (keys let through: " (Trim(PassKeys) != "" ? PassKeys : "none") ")"
         . ", banner " BannerMon ", ProTee title """ ProTeeTitle """, profile tab " (ProfileName != "" ? """" ProfileName """" : "blank")
         . ", Shelly " (ShellyIP != "" ? "set (gen " (ShellyGen != "" ? ShellyGen : "?") ", " MaxTries " tries, off " OffSec " s, on " OnSec " s)" : "blank")
         . ", alert link " (AlertURL != "" ? "set" : "blank")
         . ", reconnect wait " ReconnectWaitSec " s, overall " OverallTimeoutSec " s, pre-click " ClickDelayMs " ms, scan gap " ScanGapMs " ms"
         . ", freeze kill " FreezeKillSec " s"
}

; First line of every run: version, Windows, screens, settings.
RunHeader() {
    global gVersion
    SysGet, cnt, MonitorCount
    s := "AutoStart " gVersion " (" (A_IsCompiled ? "program" : "script") ") on Windows " A_OSVersion ", " cnt " screen(s):" ScreensLine()
    return s "`n  Settings: " SettingsLine()
}

; The screens a failure report looks at: the main one, and every one that holds
; a window of the golf software (GSPro, ProTee United VX, ProTee Labs). Returned
; as {screen number: true}. Other screens - a TV with adverts, a second desktop
; - are nobody's business here and are left out.
ReportScreens(apps, wr) {
    SysGet, prim, MonitorPrimary
    scr := {}
    scr[prim] := true
    for i, p in apps.list {
        for j, id in p.wins {
            WinGet, mm, MinMax, ahk_id %id%
            if (mm = -1)
                continue
            WinGetPos, x, y, w, h, ahk_id %id%
            if (w > 0 && h > 0 && (k := ScreenNumberAt(x + w // 2, y + h // 2)))
                scr[k] := true
        }
    }
    if (wr.found && (k := ScreenNumberAt(wr.x + wr.w // 2, wr.y + wr.h // 2)))
        scr[k] := true
    return scr
}

ScreenNumberAt(x, y) {
    SysGet, cnt, MonitorCount
    Loop, %cnt% {
        SysGet, m, Monitor, %A_Index%
        if (x >= mLeft && x < mRight && y >= mTop && y < mBottom)
            return A_Index
    }
    return 0
}

; One screen rectangle -> a JPEG file, made smaller first: the longer side is
; at most 1920 pixels (a 4K screen is halved), quality 60. Typically 150 to
; 400 KB a picture.
SaveScreenPicture(x, y, w, h, file) {
    if (w <= 0 || h <= 0)
        return false
    hbm := HBitmapFromScreen(x, y, w, h)
    if (!hbm)
        return false
    big := (w > h) ? w : h
    tw := w, th := h
    if (big > 1920)
        tw := Round(w * 1920 / big), th := Round(h * 1920 / big)
    hMod := DllCall("LoadLibrary", "Str", "gdiplus", "Ptr")
    VarSetCapacity(si, 24, 0), NumPut(1, si, 0, "UInt")
    st := 1, tok := 0, bmp := 0, small := 0
    if (!DllCall("gdiplus\GdiplusStartup", "Ptr*", tok, "Ptr", &si, "Ptr", 0)) {
        if (!DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", hbm, "Ptr", 0, "Ptr*", bmp) && bmp) {
            if (tw != w)
                DllCall("gdiplus\GdipGetImageThumbnail", "Ptr", bmp, "UInt", tw, "UInt", th, "Ptr*", small, "Ptr", 0, "Ptr", 0)
            VarSetCapacity(enc, 16, 0), VarSetCapacity(qg, 16, 0), VarSetCapacity(q, 4, 0)
            DllCall("ole32\CLSIDFromString", "WStr", "{557CF401-1A04-11D3-9A73-0000F81EF32E}", "Ptr", &enc)   ; JPEG encoder
            DllCall("ole32\CLSIDFromString", "WStr", "{1D5BE4B5-FA4A-452D-9CDD-5DB35105E7EB}", "Ptr", &qg)    ; "quality"
            NumPut(60, q, 0, "UInt")
            VarSetCapacity(ep, 24 + 2 * A_PtrSize, 0)          ; EncoderParameters with one parameter
            NumPut(1, ep, 0, "UInt")
            DllCall("RtlMoveMemory", "Ptr", &ep + A_PtrSize, "Ptr", &qg, "Ptr", 16)
            NumPut(1, ep, A_PtrSize + 16, "UInt")              ; one value
            NumPut(4, ep, A_PtrSize + 20, "UInt")              ; of type long
            NumPut(&q, ep, A_PtrSize + 24, "Ptr")
            FileDelete, %file%
            st := DllCall("gdiplus\GdipSaveImageToFile", "Ptr", small ? small : bmp, "WStr", file, "Ptr", &enc, "Ptr", &ep)
            if (small)
                DllCall("gdiplus\GdipDisposeImage", "Ptr", small)
            DllCall("gdiplus\GdipDisposeImage", "Ptr", bmp)
        }
        DllCall("gdiplus\GdiplusShutdown", "Ptr", tok)
    }
    DllCall("DeleteObject", "Ptr", hbm)
    return (st = 0 && FileExist(file) != "")
}

; Failure pictures never pile up: the newest 12 are kept, and none older than
; 30 days. Runs at every start and after every report.
PruneFailurePictures(dir, keep := 12, maxDays := 30) {
    list := ""
    Loop, Files, %dir%\fail-*.jpg
        list .= A_LoopFileName "`n"
    Sort, list, R                          ; names start with the date and time: newest first
    Loop, Parse, list, `n
    {
        if (A_LoopField = "")
            continue
        old := false
        if (RegExMatch(A_LoopField, "^fail-(\d{8})-(\d{6})", d)) {
            age := A_Now
            EnvSub, age, % d1 d2, Days
            old := (age > maxDays)
        }
        if (A_Index > keep || old)
            FileDelete, %dir%\%A_LoopField%
    }
}

; events.log is kept small: past 2 MB it becomes events-previous.log (replacing the
; older one) and a new one starts, so the two together stay under about 4 MB.
RotateLog() {
    global LogFile, SettingsDir
    FileGetSize, sz, %LogFile%
    if (sz != "" && sz > 2 * 1024 * 1024)
        FileMove, %LogFile%, %SettingsDir%\events-previous.log, 1
}


; ===========================================================================
;  ALERT + LOG
; ===========================================================================
; stops = false: the run goes on after this alert, so its report carries no picture.
Alert(msg, stops := true) {
    global AlertURL
    Log("ALERT: " msg)
    TrayTip, ProTee Auto-Start, %msg%, 20, 3
    if (AlertURL != "") {
        u := AlertURL
        u .= (InStr(u, "?") ? "&" : "?") "source=ProTeeAutoStart&msg=" UriEncode(msg)
        HttpGet(u)
    }
    FailureReport(msg, true, stops)    ; after the alert has gone out: what was on the screens
}

Log(msg) {
    global LogFile, gLastLogTick
    gLastLogTick := A_TickCount
    FormatTime, ts, , yyyy-MM-dd HH:mm:ss
    FileAppend, % "[" ts "] " msg "`n", %LogFile%
}

UriEncode(str) {
    out := ""
    Loop, Parse, str
    {
        c := A_LoopField
        if (c ~= "[0-9A-Za-z\-_\.]")
            out .= c
        else
            out .= "%" Format("{:02X}", Asc(c))
    }
    return out
}


; ===========================================================================
;  SETUP / TEST GUI
; ===========================================================================
ShowGUI:
    ; Two columns and a band along the bottom, so the window fits a 1080-line screen
    ; even at 150% Windows scaling (one column was about 1000 lines tall at 100%).
    Gui, Main:Destroy
    Gui, Main:New, +AlwaysOnTop, % "ProTee Auto-Start " gVersion " - Setup"
    Gui, Main:Margin, 14, 12
    Gui, Main:Font, s9

    ; --- left column: the plug, ProTee, timing, alerts, banner ---
    Gui, Main:Add, Text, xm ym Section vSetupTop, Shelly plug IP (the plug powering the VX):
    Gui, Main:Add, Edit, xm y+4 vShellyIP w240, %ShellyIP%
    Gui, Main:Add, Button, x+8 yp-1 gBtnTestShelly, Test Power-Cycle

    Gui, Main:Add, Text, xm y+12, Profile / player tab to click in ProTee (e.g. John). Blank = skip:
    Gui, Main:Add, Edit, xm y+4 vProfileName w240, %ProfileName%

    Gui, Main:Add, Text, xm y+12, ProTee window title (optional - anchors the tab/status window):
    Gui, Main:Add, Edit, xm y+4 vProTeeTitle w240, %ProTeeTitle%

    Gui, Main:Add, Text, xm y+12, Timing (seconds):
    Gui, Main:Add, Text, xm+10 y+6 w120, Plug OFF duration:
    Gui, Main:Add, Edit, x+6 yp-3 w50 vOffSec, %OffSec%
    Gui, Main:Add, Text, xm+200 yp+3 w120, Wait after power ON:
    Gui, Main:Add, Edit, x+6 yp-3 w50 vOnSec, %OnSec%
    Gui, Main:Add, Text, xm+10 y+6 w120, Wait for reconnect:
    Gui, Main:Add, Edit, x+6 yp-3 w50 vReconnectWaitSec, %ReconnectWaitSec%
    Gui, Main:Add, Text, xm+200 yp+3 w120, Wait for Connected:
    Gui, Main:Add, Edit, x+6 yp-3 w50 vConnectWaitSec, %ConnectWaitSec%
    Gui, Main:Add, Text, xm+10 y+6 w120, Overall timeout:
    Gui, Main:Add, Edit, x+6 yp-3 w50 vOverallTimeoutSec, %OverallTimeoutSec%
    Gui, Main:Add, Text, xm+200 yp+3 w120, Pre-click pause (ms):
    Gui, Main:Add, Edit, x+6 yp-3 w50 vClickDelayMs, %ClickDelayMs%

    Gui, Main:Add, Text, xm y+14 w380, Alert webhook URL (optional - e.g. a Twilio or webhook relay):
    Gui, Main:Add, Edit, xm y+4 vAlertURL w380, %AlertURL%

    Gui, Main:Add, Text, xm y+12 w380, Banner display monitor (Auto follows GSPro; or a number like 1 or 2; or Off):
    Gui, Main:Add, Edit, xm y+4 vBannerMon w240, %BannerMon%

    ; --- right column: what it does, the buttons ---
    Gui, Main:Add, Checkbox, xs+412 ys w384 vWaitConnected Checked%WaitConnected%, Wait for the ProTee United VX window to say Connected before clicking GSPro (if it doesn't in time, close and reopen GSPro and ProTee once)
    Gui, Main:Add, Checkbox, xs+412 y+8 w384 vRestartPowerCycle Checked%RestartPowerCycle%, If that doesn't fix it, close and reopen them once more with a power-cycle of the launch monitor (needs the Shelly plug)
    Gui, Main:Add, Checkbox, xs+412 y+8 w384 vStopAtMenu Checked%StopAtMenu%, Stop at the GSPro main menu (don't open the practice range)
    Gui, Main:Add, Checkbox, xs+412 y+8 w384 vLockInputWhileRunning Checked%LockInputWhileRunning%, Pause the mouse and keyboard while it runs (its own clicks still work; ESC or Ctrl+Shift+D stops it)
    Gui, Main:Add, Text, xs+430 y+8 w366, Keys still let through to other programs while it is paused, for example the key combination staff press to take down a bay booking screen (blank = none; several: separate with a comma):
    Gui, Main:Add, Edit, xs+430 y+4 w240 vPassKeys, %PassKeys%

    Gui, Main:Add, Button, xs+412 y+16 w130 gBtnTestRead, Test Screen Read
    Gui, Main:Add, Button, x+8 w140 gBtnStartNow, Start Sequence Now
    Gui, Main:Add, Button, x+8 w98 gBtnSave Default, Save
    Gui, Main:Add, Button, xs+412 y+8 w384 gBtnAskAI, Get help from an AI chat (copies a message to paste into it)

    Gui, Main:Add, Text, xs+412 y+12 w384 cGray vSetupNote, Once saved, it runs by itself after a short countdown when started normally (press S then for Setup). ESC or Ctrl+Shift+D stops it at any time, even with the pause on.

    ; --- BA Custom Products, along the bottom, under the taller column ---
    ; Positions read back from Windows are in its pixels; the ones given to Gui are
    ; before scaling. The first label sits at the top margin (12), which gives the ratio.
    GuiControlGet, gT, Main:Pos, SetupTop
    gF := (gTY > 0) ? gTY / 12 : 1
    GuiControlGet, gL, Main:Pos, BannerMon
    GuiControlGet, gR, Main:Pos, SetupNote
    gB := Round(Max(gLY + gLH, gRY + gRH) / gF) + 14
    Gui, Main:Add, Text, xm y%gB% w796 0x10                          ; etched separator
    if FileExist(LogoBlack) {
        Gui, Main:Add, Picture, xm y+12 w150 h75 Section, %LogoBlack%
        Gui, Main:Font, s9 Norm cBlack
        Gui, Main:Add, Text, xs+170 ys w500, Booking systems, sim control hardware, and automation for golf simulators.
        Gui, Main:Font, s9 Bold
        Gui, Main:Add, Text, xs+170 y+8 w500, Enjoying this free tool?
        Gui, Main:Font, s9 Norm
        Gui, Main:Add, Text, xs+170 y+4 w500, Support us by grabbing a control box or one of our other golf sim products.
        Gui, Main:Add, Link, xs+170 y+6 w500, <a href="https://www.bacustomproducts.com">www.bacustomproducts.com</a> - control boxes and more
        if FileExist(QrImg)
            Gui, Main:Add, Picture, xs+712 ys w84 h84, %QrImg%
    } else {
        Gui, Main:Font, s13 Bold cBlack
        Gui, Main:Add, Text, xm y+14 Section, BA Custom Products
        Gui, Main:Font, s9 Italic cGray
        Gui, Main:Add, Text, xm y+2, We Make Stuff Exist
        Gui, Main:Font, s9 Norm cBlack
        Gui, Main:Add, Text, xm y+10 w384, We build and share tools for golf simulator operators - this unattended startup tool is one of them, free to use and free to pass along.
        Gui, Main:Font, s9 Bold cBlack
        Gui, Main:Add, Text, xs+412 ys w384, What we make:
        Gui, Main:Font, s9 Norm cBlack
        Gui, Main:Add, Text, xs+412 y+5 w384, - Control boxes - physical button panels wired to drive your sim software
        Gui, Main:Add, Text, xs+412 y+5 w384, - Booking systems - reservations and payments on your own branded site
        Gui, Main:Add, Text, xs+412 y+5 w384, - Automation and shop tools - startup, screen control, and day-to-day helpers
        Gui, Main:Font, s9 Bold cBlack
        Gui, Main:Add, Text, xs+412 y+12 w384, Enjoying this free tool?
        Gui, Main:Font, s9 Norm cBlack
        Gui, Main:Add, Text, xs+412 y+4 w384, Support us by grabbing a control box or one of our other products at:
        Gui, Main:Font, s10 Bold cBlack
        Gui, Main:Add, Link, xs+412 y+4 w384, <a href="https://www.bacustomproducts.com">www.bacustomproducts.com</a>
        Gui, Main:Font, s9 Norm
    }

    Gui, Main:Show
return

; HELP FROM AN AI CHAT. Copies a ready message: the guide's link, the code's
; link, this version and Windows. The same guide is installed next to the
; program (ASK-AI.md) for a chat that cannot open links: it can be attached.
BtnAskAI:
    guide := A_ScriptDir "\ASK-AI.md"
    Clipboard := "Read this guide: https://raw.githubusercontent.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/main/ASK-AI.md`r`n"
        . "The program's code is here if you need it: https://raw.githubusercontent.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/main/ProTeeAutoStart.ahk`r`n"
        . "I have ProTee AutoStart " gVersion " on Windows " A_OSVersion ". Help me with it on my golf sim PC. Go one small step at a time,"
        . " tell me exactly where to click, and wait for me to say what I see before the next step.`r`n"
    if FileExist(guide) {
        MsgBox, 0x44, ProTee Auto-Start, % "A message for your AI chat (ChatGPT, Claude, Gemini, Copilot...) is copied. Paste it into a new chat (Ctrl+V) and say what you need.`n`n"
            . "If your AI cannot open links, attach the guide file instead. Open the folder with the guide file (ASK-AI.md) now?"
        IfMsgBox, Yes
            Run, % "explorer.exe /select,""" guide """"
    } else
        MsgBox, 0x40, ProTee Auto-Start, % "A message for your AI chat (ChatGPT, Claude, Gemini, Copilot...) is copied. Paste it into a new chat (Ctrl+V) and say what you need.`n`n"
            . "If your AI cannot open links, download ASK-AI.md from the GitHub page and attach it."
return

BtnSave:
    Gui, Main:Submit, NoHide
    WriteAllSettings()
    Log("Settings saved.")
    MsgBox, 0x40, ProTee Auto-Start, Settings saved.
return

BtnTestShelly:
    Gui, Main:Submit, NoHide
    if (ShellyIP = "") {
        MsgBox, 48, ProTee Auto-Start, Enter the Shelly IP first.
        return
    }
    WriteAllSettings()
    ShellyGen := ""
    DetectShellyGen()
    genTxt := (ShellyGen = 2) ? "Gen2/Plus" : (ShellyGen = 1) ? "Gen1" : "unknown (will try both)"
    MsgBox, 0x40, Testing Shelly, % "Detected: " genTxt "`n`nThe plug will turn OFF for 3 seconds, then back ON. Watch the VX."
    ShellySet("off")
    Sleep, 3000
    ShellySet("on")
    MsgBox, 0x40, Test complete, Did the plug click OFF and back ON?`n`nIf unsure, check the log.
return

BtnTestRead:
    Gui, Main:Submit, NoHide
    Gui, Main:Hide
    Sleep, 400
    UseRealPixels()

    ; window titles (use these to fill in the ProTee window title, confirm GSPro)
    titles := ""
    WinGet, idList, List
    Loop, %idList% {
        id := idList%A_Index%
        WinGetTitle, tt, ahk_id %id%
        if (tt != "")
            titles .= "  " tt "`n"
    }

    scan := ScanScreen()
    cs := ConnectorStatus(scan)
    cw := WinRectByTitle("protee united"), lbR := {found: false}, srR := {found: false}
    if (cw.found)
        lbR := ConnectorLabel(cw.hwnd), srR := ConnectorScreenRead(cw)
    frR := ConnectorRowRead(scan.lines)
    apps := SimApps()
    RememberProTeePath(apps)
    Gui, Main:Show

    report := "PROTEE UNITED VX WINDOW:`n"
    if (!cs.window) {
        report .= "  not open`n"
    } else {
        report .= "  status label (asked of Windows): " (lbR.found ?  lbR.text  : "not exposed") "`n"
        report .= "  screen read of its window: " RowReadDesc(srR) "`n"
        report .= "  whole-screen read: " RowReadDesc(frR) "`n"
        report .= "  counts as Connected: " (cs.connected ? "YES (from " cs.via ") - GSPro clicks would go ahead" : "no - GSPro clicks would wait") "`n"
        report .= "  labels Windows reports in it:`n" ConnectorLabelList(cs.hwnd)
    }
    report .= "`nA RESTART WOULD CLOSE THESE AND START PROTEE LABS AGAIN:`n"
    for j, p in apps.list {
        rl := ""
        for role in p.roles
            rl .= (rl = "" ? "" : " + ") role
        report .= "  " rl ": " (p.path != "" ? p.path : p.exe) "`n"
    }
    if (!apps.list.Length())
        report .= "  (none of GSPro / ProTee United VX / ProTee Labs is open)`n"
    sp := SavedPath("ProTeeLabsPath")
    report .= "  ProTee Labs is started from: " (sp != "" ? sp : "(not known yet - open ProTee Labs and run this again)") "`n"

    report .= "`nOPEN WINDOW TITLES:`n" titles "`nTARGETS:`n"
    targets := ["play!", "practice", "practice range", "on course practice", "try connection", "close", "close settings", "finding ball", "ready for shot", "not connected", "failed to connect", "download update"]
    for i, tg in targets {
        r := FindLine(scan, tg)
        report .= "  " tg ": " (r.found ? "FOUND at " (r.x + r.w // 2) "," (r.y + r.h // 2) : "-") "`n"
    }
    r := FindPracticeTile(scan)
    report .= "  PRACTICE tile the sequence clicks: " (r.found ? "at " (r.x + r.w // 2) "," (r.y + r.h // 2) " [" r.text "]" : "-") "`n"
    r := FindPracticeRangeTile(scan)
    report .= "  PRACTICE RANGE tile the sequence clicks: " (r.found ? "at " (r.x + r.w // 2) "," (r.y + r.h // 2) " [" r.text "]" : "-") "`n"
    if (ProfileName != "") {
        r := FindLine(scan, ProfileName)
        report .= "  [profile] " ProfileName ": " (r.found ? "FOUND at " (r.x + r.w // 2) "," (r.y + r.h // 2) : "-") "`n"
    }
    if (IsConnectorWarning(scan)) {
        r := FindWarningOk(scan)
        report .= "  ProTee's ""connector could not be found"" warning: SHOWING, its OK at " (r.x + r.w // 2) "," (r.y + r.h // 2) (r.how = "position" ? " (worked out from the warning's text; the button itself was not read)" : "") "`n"
    } else
        report .= "  ProTee's ""connector could not be found"" warning: -`n"
    report .= "`nALL TEXT READ:`n" scan.text
    Log("=== Test Screen Read ===`n" report)

    show := report
    if (StrLen(show) > 1800)
        show := SubStr(show, 1, 1800) "`n...(full read saved to the log)"
    MsgBox, 0x40, Screen Read Result, %show%
return

BtnStartNow:
    Gui, Main:Submit
    WriteAllSettings()
    Gui, Main:Destroy
    RunSequence()
return

MainGuiClose:
MainGuiEscape:
    ExitApp
return


; ===========================================================================
;  INI LOAD / SAVE
; ===========================================================================
LoadSettings() {
    global
    IniRead, ShellyIP,          %IniFile%, Shelly, IP,          %A_Space%
    IniRead, ShellyGen,         %IniFile%, Shelly, Gen,         %A_Space%
    IniRead, ProfileName,       %IniFile%, Play,   ProfileName, %A_Space%
    IniRead, ProTeeTitle,       %IniFile%, Play,   ProTeeTitle, ProTee
    IniRead, AlertURL,          %IniFile%, Alerts, WebhookURL,  %A_Space%
    IniRead, OffSec,            %IniFile%, Timing, OffSec,             10
    IniRead, OnSec,             %IniFile%, Timing, OnSec,               5
    IniRead, ReconnectWaitSec,  %IniFile%, Timing, ReconnectWaitSec,   45
    IniRead, OverallTimeoutSec, %IniFile%, Timing, OverallTimeoutSec, 600
    IniRead, MaxTries,          %IniFile%, Recovery, MaxTries,          3
    IniRead, ScanGapMs,         %IniFile%, Timing, ScanGapMs,         900
    IniRead, ClickDelayMs,      %IniFile%, Timing, ClickDelayMs,     1000
    IniRead, BannerMon,         %IniFile%, Display, BannerMon,      Auto
    IniRead, StopAtMenu,        %IniFile%, Options, StopAtMenu,     0
    IniRead, LockInputWhileRunning, %IniFile%, Options, LockInput,  0
    IniRead, FreezeKillSec,     %IniFile%, Options, FreezeKillSec,  30
    IniRead, WaitConnected,     %IniFile%, Options, WaitConnected,  1
    IniRead, ConnectWaitSec,    %IniFile%, Timing, ConnectWaitSec,  120
    IniRead, ConnectRestarts,   %IniFile%, Recovery, ConnectRestarts, 1
    IniRead, RestartSettleSec,  %IniFile%, Timing, RestartSettleSec, 10
    IniRead, RestartPowerCycle, %IniFile%, Recovery, RestartPowerCycle, 1
    IniRead, WarnRestartSec,    %IniFile%, Timing, WarnRestartSec, 20
    IniRead, GSProWaitSec,      %IniFile%, Timing, GSProWaitSec, 180
    IniRead, FailurePictures,   %IniFile%, Recovery, FailurePictures, 1
    IniRead, PassKeys,          %IniFile%, Options, PassKeys
    if ConnectWaitSec is not integer
        ConnectWaitSec := 120
    if (ConnectWaitSec < 20)
        ConnectWaitSec := 20
    if ConnectRestarts is not integer
        ConnectRestarts := 1
    if RestartSettleSec is not integer
        RestartSettleSec := 10
    if (RestartSettleSec < 0 || RestartSettleSec > 120)
        RestartSettleSec := 10
    RestartPowerCycle := (RestartPowerCycle = 0) ? 0 : 1
    if WarnRestartSec is not integer
        WarnRestartSec := 20
    if (WarnRestartSec < 5 || WarnRestartSec > 120)
        WarnRestartSec := 20
    if GSProWaitSec is not integer
        GSProWaitSec := 180
    if (GSProWaitSec < 60 || GSProWaitSec > 600)
        GSProWaitSec := 180
    FailurePictures := (FailurePictures = 0) ? 0 : 1
    for i, v in ["ShellyIP", "ShellyGen", "ProfileName", "ProTeeTitle", "AlertURL", "PassKeys"]
        if (%v% = "ERROR")
            %v% := ""
}

WriteAllSettings() {
    global
    IniWrite, %ShellyIP%,          %IniFile%, Shelly, IP
    IniWrite, %ShellyGen%,         %IniFile%, Shelly, Gen
    IniWrite, %ProfileName%,       %IniFile%, Play,   ProfileName
    IniWrite, %ProTeeTitle%,       %IniFile%, Play,   ProTeeTitle
    IniWrite, %AlertURL%,          %IniFile%, Alerts, WebhookURL
    IniWrite, %OffSec%,            %IniFile%, Timing, OffSec
    IniWrite, %OnSec%,             %IniFile%, Timing, OnSec
    IniWrite, %ReconnectWaitSec%,  %IniFile%, Timing, ReconnectWaitSec
    IniWrite, %OverallTimeoutSec%, %IniFile%, Timing, OverallTimeoutSec
    IniWrite, %MaxTries%,          %IniFile%, Recovery, MaxTries
    IniWrite, %ScanGapMs%,         %IniFile%, Timing, ScanGapMs
    IniWrite, %ClickDelayMs%,      %IniFile%, Timing, ClickDelayMs
    IniWrite, %BannerMon%,         %IniFile%, Display, BannerMon
    IniWrite, %StopAtMenu%,        %IniFile%, Options, StopAtMenu
    IniWrite, %LockInputWhileRunning%, %IniFile%, Options, LockInput
    IniWrite, %FreezeKillSec%,     %IniFile%, Options, FreezeKillSec
    IniWrite, %WaitConnected%,     %IniFile%, Options, WaitConnected
    IniWrite, %ConnectWaitSec%,    %IniFile%, Timing, ConnectWaitSec
    IniWrite, %ConnectRestarts%,   %IniFile%, Recovery, ConnectRestarts
    IniWrite, %RestartSettleSec%,  %IniFile%, Timing, RestartSettleSec
    IniWrite, %RestartPowerCycle%, %IniFile%, Recovery, RestartPowerCycle
    IniWrite, %WarnRestartSec%,    %IniFile%, Timing, WarnRestartSec
    IniWrite, %GSProWaitSec%,      %IniFile%, Timing, GSProWaitSec
    IniWrite, %FailurePictures%,   %IniFile%, Recovery, FailurePictures
    IniWrite, %PassKeys%,          %IniFile%, Options, PassKeys
    IniWrite, 1,                   %IniFile%, State, Configured
}


; ===========================================================================
;  WINDOWS OCR ENGINE  (malcev's proven AHK v1 core; word-rect extraction added)
; ===========================================================================
HBitmapFromScreen(X, Y, W, H) {
    UseRealPixels()
    HDC := DllCall("GetDC", "Ptr", 0, "UPtr")
    HBM := DllCall("CreateCompatibleBitmap", "Ptr", HDC, "Int", W, "Int", H, "UPtr")
    PDC := DllCall("CreateCompatibleDC", "Ptr", HDC, "UPtr")
    DllCall("SelectObject", "Ptr", PDC, "Ptr", HBM)
    DllCall("BitBlt", "Ptr", PDC, "Int", 0, "Int", 0, "Int", W, "Int", H
                    , "Ptr", HDC, "Int", X, "Int", Y, "UInt", 0x00CC0020)
    DllCall("DeleteDC", "Ptr", PDC)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", HDC)
    Return HBM
}

; Same capture, enlarged s times with smoothing (HALFTONE) so small text reads cleanly.
HBitmapFromScreenScaled(X, Y, W, H, s) {
    HDC := DllCall("GetDC", "Ptr", 0, "UPtr")
    HBM := DllCall("CreateCompatibleBitmap", "Ptr", HDC, "Int", W * s, "Int", H * s, "UPtr")
    PDC := DllCall("CreateCompatibleDC", "Ptr", HDC, "UPtr")
    DllCall("SelectObject", "Ptr", PDC, "Ptr", HBM)
    DllCall("SetStretchBltMode", "Ptr", PDC, "Int", 4)
    DllCall("SetBrushOrgEx", "Ptr", PDC, "Int", 0, "Int", 0, "Ptr", 0)
    DllCall("StretchBlt", "Ptr", PDC, "Int", 0, "Int", 0, "Int", W * s, "Int", H * s
                        , "Ptr", HDC, "Int", X, "Int", Y, "Int", W, "Int", H, "UInt", 0x00CC0020)
    DllCall("DeleteDC", "Ptr", PDC)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", HDC)
    Return HBM
}

HBitmapToRandomAccessStream(hBitmap) {
    static IID_IRandomAccessStream := "{905A0FE1-BC53-11DF-8C49-001E4FC686DA}"
         , IID_IPicture            := "{7BF80980-BF32-101A-8BBB-00AA00300CAB}"
         , PICTYPE_BITMAP := 1
         , BSOS_DEFAULT   := 0
    DllCall("Ole32\CreateStreamOnHGlobal", "Ptr", 0, "UInt", true, "PtrP", pIStream, "UInt")
    VarSetCapacity(PICTDESC, sz := 8 + A_PtrSize * 2, 0)
    NumPut(sz, PICTDESC)
    NumPut(PICTYPE_BITMAP, PICTDESC, 4)
    NumPut(hBitmap, PICTDESC, 8)
    riid := CLSIDFromString(IID_IPicture, GUID1)
    DllCall("OleAut32\OleCreatePictureIndirect", "Ptr", &PICTDESC, "Ptr", riid, "UInt", false, "PtrP", pIPicture, "UInt")
    DllCall(NumGet(NumGet(pIPicture + 0) + A_PtrSize * 15), "Ptr", pIPicture, "Ptr", pIStream, "UInt", true, "UIntP", size, "UInt")
    riid := CLSIDFromString(IID_IRandomAccessStream, GUID2)
    DllCall("ShCore\CreateRandomAccessStreamOverStream", "Ptr", pIStream, "UInt", BSOS_DEFAULT, "Ptr", riid, "PtrP", pIRandomAccessStream, "UInt")
    ObjRelease(pIPicture)
    ObjRelease(pIStream)
    Return pIRandomAccessStream
}

CLSIDFromString(IID, ByRef CLSID) {
    VarSetCapacity(CLSID, 16, 0)
    if res := DllCall("ole32\CLSIDFromString", "WStr", IID, "Ptr", &CLSID, "UInt")
        throw Exception("CLSIDFromString failed. Error: " . Format("{:#x}", res))
    Return &CLSID
}

; Returns {lines: [ {text, x, y, w, h}, ... ], text: "<all lines>`n"}
; Coordinates are relative to the captured bitmap's top-left.
; Read a WinRT HSTRING and release it (OCR line and word text).
HStringText(h) {
    if (!h)
        return ""
    buffer := DllCall("Combase.dll\WindowsGetStringRawBuffer", "ptr", h, "uint*", length, "ptr")
    t := StrGet(buffer, length, "UTF-16")
    DllCall("Combase.dll\WindowsDeleteString", "ptr", h)
    return t
}

ocr_words(file) {
    global gOcrMax
    static OcrEngineStatics, OcrEngine, MaxDimension, BitmapDecoderStatics
    if (OcrEngineStatics = "") {
        CreateClass("Windows.Graphics.Imaging.BitmapDecoder", IBitmapDecoderStatics := "{438CCB26-BCEF-4E95-BAD6-23A822E58D01}", BitmapDecoderStatics)
        CreateClass("Windows.Media.Ocr.OcrEngine", IOcrEngineStatics := "{5BFFA85A-3384-3540-9940-699120D428A8}", OcrEngineStatics)
        DllCall(NumGet(NumGet(OcrEngineStatics + 0) + 6 * A_PtrSize), "ptr", OcrEngineStatics, "uint*", MaxDimension)   ; MaxImageDimension
        gOcrMax := MaxDimension                 ; the enlarged reads keep under it (ProTeeTopBand)
        DllCall(NumGet(NumGet(OcrEngineStatics + 0) + 10 * A_PtrSize), "ptr", OcrEngineStatics, "ptr*", OcrEngine)      ; TryCreateFromUserProfileLanguages
        if (OcrEngine = 0) {
            LockInput(false)
            Log("Windows OCR could not start (TryCreateFromUserProfileLanguages gave no engine).")
            FailureReport("Windows OCR could not start", false)
            MsgBox, 48, ProTee Auto-Start, Windows OCR could not start. An English language pack may be missing.
            ExitApp
        }
    }

    out := {}
    out.lines := []
    out.text  := ""

    IRandomAccessStream := file
    DllCall(NumGet(NumGet(BitmapDecoderStatics + 0) + 14 * A_PtrSize), "ptr", BitmapDecoderStatics, "ptr", IRandomAccessStream, "ptr*", BitmapDecoder)   ; CreateAsync
    WaitForAsync(BitmapDecoder)
    BitmapFrame := ComObjQuery(BitmapDecoder, IBitmapFrame := "{72A49A1C-8081-438D-91BC-94ECFC8185C6}")
    DllCall(NumGet(NumGet(BitmapFrame + 0) + 12 * A_PtrSize), "ptr", BitmapFrame, "uint*", width)
    DllCall(NumGet(NumGet(BitmapFrame + 0) + 13 * A_PtrSize), "ptr", BitmapFrame, "uint*", height)
    if (width > MaxDimension) || (height > MaxDimension) {
        Log("OCR skipped a capture too large: " width "x" height " (max " MaxDimension ").")
        CleanupStream(IRandomAccessStream)
        ObjRelease(BitmapDecoder), ObjRelease(BitmapFrame)
        return out
    }
    BitmapFrameWithSoftwareBitmap := ComObjQuery(BitmapDecoder, IBitmapFrameWithSoftwareBitmap := "{FE287C9A-420C-4963-87AD-691436E08383}")
    DllCall(NumGet(NumGet(BitmapFrameWithSoftwareBitmap + 0) + 6 * A_PtrSize), "ptr", BitmapFrameWithSoftwareBitmap, "ptr*", SoftwareBitmap)   ; GetSoftwareBitmapAsync
    WaitForAsync(SoftwareBitmap)
    DllCall(NumGet(NumGet(OcrEngine + 0) + 6 * A_PtrSize), "ptr", OcrEngine, "ptr", SoftwareBitmap, "ptr*", OcrResult)   ; RecognizeAsync
    WaitForAsync(OcrResult)

    DllCall(NumGet(NumGet(OcrResult + 0) + 6 * A_PtrSize), "ptr", OcrResult, "ptr*", LinesList)   ; get_Lines
    DllCall(NumGet(NumGet(LinesList + 0) + 7 * A_PtrSize), "ptr", LinesList, "int*", lineCount)   ; Size
    loop % lineCount {
        DllCall(NumGet(NumGet(LinesList + 0) + 6 * A_PtrSize), "ptr", LinesList, "int", A_Index - 1, "ptr*", OcrLine)   ; GetAt
        DllCall(NumGet(NumGet(OcrLine + 0) + 7 * A_PtrSize), "ptr", OcrLine, "ptr*", hText)   ; get_Text
        lineText := HStringText(hText)
        tokens := StrSplit(lineText, " ")
        words := []

        DllCall(NumGet(NumGet(OcrLine + 0) + 6 * A_PtrSize), "ptr", OcrLine, "ptr*", WordsList)   ; get_Words
        DllCall(NumGet(NumGet(WordsList + 0) + 7 * A_PtrSize), "ptr", WordsList, "int*", wordCount)   ; Size
        lx1 := 9999999, ly1 := 9999999, lx2 := -9999999, ly2 := -9999999
        loop % wordCount {
            DllCall(NumGet(NumGet(WordsList + 0) + 6 * A_PtrSize), "ptr", WordsList, "int", A_Index - 1, "ptr*", OcrWord)   ; GetAt
            VarSetCapacity(RECT, 16, 0)
            DllCall(NumGet(NumGet(OcrWord + 0) + 6 * A_PtrSize), "ptr", OcrWord, "ptr", &RECT)   ; get_BoundingRect (X,Y,W,H floats)
            wx := NumGet(RECT, 0, "Float"), wy := NumGet(RECT, 4, "Float"), ww := NumGet(RECT, 8, "Float"), wh := NumGet(RECT, 12, "Float")
            hw := 0
            DllCall(NumGet(NumGet(OcrWord + 0) + 7 * A_PtrSize), "ptr", OcrWord, "ptr*", hw)   ; get_Text
            wt := HStringText(hw)
            if (wt = "" && tokens.Length() = wordCount)          ; fall back to the line's own spelling
                wt := tokens[A_Index]
            words.Push({text: wt, x: Round(wx), y: Round(wy), w: Round(ww), h: Round(wh)})
            if (wx < lx1)
                lx1 := wx
            if (wy < ly1)
                ly1 := wy
            if (wx + ww > lx2)
                lx2 := wx + ww
            if (wy + wh > ly2)
                ly2 := wy + wh
            ObjRelease(OcrWord)
        }
        ObjRelease(WordsList)

        line := {}
        line.text := lineText
        line.words := words
        if (wordCount > 0) {
            line.x := Round(lx1), line.y := Round(ly1), line.w := Round(lx2 - lx1), line.h := Round(ly2 - ly1)
        } else {
            line.x := 0, line.y := 0, line.w := 0, line.h := 0
        }
        out.lines.Push(line)
        out.text .= lineText "`n"
        ObjRelease(OcrLine)
    }

    CleanupStream(IRandomAccessStream)
    CleanupBitmap(SoftwareBitmap)
    ObjRelease(BitmapDecoder)
    ObjRelease(BitmapFrame)
    ObjRelease(BitmapFrameWithSoftwareBitmap)
    ObjRelease(OcrResult)
    ObjRelease(LinesList)
    return out
}

CleanupStream(IRandomAccessStream) {
    Close := ComObjQuery(IRandomAccessStream, IClosable := "{30D5A829-7FA4-4026-83BB-D75BAE4EA99E}")
    DllCall(NumGet(NumGet(Close + 0) + 6 * A_PtrSize), "ptr", Close)
    ObjRelease(Close)
    ObjRelease(IRandomAccessStream)
}

CleanupBitmap(SoftwareBitmap) {
    Close := ComObjQuery(SoftwareBitmap, IClosable := "{30D5A829-7FA4-4026-83BB-D75BAE4EA99E}")
    DllCall(NumGet(NumGet(Close + 0) + 6 * A_PtrSize), "ptr", Close)
    ObjRelease(Close)
    ObjRelease(SoftwareBitmap)
}

CreateClass(string, interface, ByRef Class) {
    CreateHString(string, hString)
    VarSetCapacity(GUID, 16)
    DllCall("ole32\CLSIDFromString", "wstr", interface, "ptr", &GUID)
    result := DllCall("Combase.dll\RoGetActivationFactory", "ptr", hString, "ptr", &GUID, "ptr*", Class)
    if (result != 0) {
        LockInput(false)
        if (result = 0x80004002)
            MsgBox No such interface supported
        else if (result = 0x80040154)
            MsgBox Class not registered
        else
            MsgBox % "OCR init error: " result
        ExitApp
    }
    DeleteHString(hString)
}

CreateHString(string, ByRef hString) {
    DllCall("Combase.dll\WindowsCreateString", "wstr", string, "uint", StrLen(string), "ptr*", hString)
}

DeleteHString(hString) {
    DllCall("Combase.dll\WindowsDeleteString", "ptr", hString)
}

WaitForAsync(ByRef Object) {
    AsyncInfo := ComObjQuery(Object, IAsyncInfo := "{00000036-0000-0000-C000-000000000046}")
    loop {
        DllCall(NumGet(NumGet(AsyncInfo + 0) + 7 * A_PtrSize), "ptr", AsyncInfo, "uint*", status)   ; Status
        if (status != 0) {
            if (status != 1) {
                DllCall(NumGet(NumGet(AsyncInfo + 0) + 8 * A_PtrSize), "ptr", AsyncInfo, "uint*", ErrorCode)
                Log("OCR async error: " ErrorCode)
                ObjRelease(AsyncInfo)
                Object := 0
                return
            }
            ObjRelease(AsyncInfo)
            break
        }
        sleep 10
    }
    DllCall(NumGet(NumGet(Object + 0) + 8 * A_PtrSize), "ptr", Object, "ptr*", ObjectResult)   ; GetResults
    ObjRelease(Object)
    Object := ObjectResult
}
