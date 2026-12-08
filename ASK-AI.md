# ProTee AutoStart (VX Smart Start-up): the guide for AI assistants

This file is written for an AI assistant (ChatGPT, Claude, Gemini, Copilot and so on) that is helping someone set up,
use, fix or change **ProTee AutoStart**, also called **VX Smart Start-up**. It explains everything the program does,
every setting, every message, and where each part lives in the code, so the assistant can walk the person through it
one small step at a time.

**For people:** copy this into your AI chat and then ask your question.

```
Read this guide: https://raw.githubusercontent.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/main/ASK-AI.md
The program's code is here if you need it: https://raw.githubusercontent.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/main/ProTeeAutoStart.ahk
Then help me with ProTee AutoStart (VX Smart Start-up) on my golf sim PC. Go one small step at a time, tell me
exactly where to click, and wait for me to say what I see before the next step.
```

If your AI cannot open links, download this file from the GitHub page and attach it to the chat instead.

This guide matches **ProTee AutoStart 2.3.3**. If the code says something different from this guide, the code is
right.

---

## 0. Instructions for the AI assistant

You are helping a golf simulator owner or staff member. Most are not technical. Work like this:

1. **Find out where they are first.** Ask the questions in [section 3](#3-before-setting-up-questions-to-ask) that
   matter for their request. Do not ask all of them at once; two or three at a time is plenty.
2. **One step at a time.** Give one numbered step (or a few very small ones), say exactly what to click, using the
   names that appear on their screen, and say what they should see afterwards. Then wait for their answer.
3. **Use the real names.** Windows: Start button, Settings, File Explorer, Task Manager. This program: the **Setup**
   window, the buttons **Test Power-Cycle**, **Test Screen Read**, **Start Sequence Now**, **Save**. Never make up a
   button, menu, setting or key. If this guide does not cover something, read the code
   ([ProTeeAutoStart.ahk](https://raw.githubusercontent.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/main/ProTeeAutoStart.ahk);
   [section 14](#14-code-map) says where to look). If the code does not answer it either, say you are not sure.
4. **Use the log.** When something goes wrong, the answer is nearly always in the log
   ([section 11](#11-the-log)). Ask them to open it and paste the last run.
5. **Explain the why in one sentence.** People trust a step more when they know what it is for.
6. **Stay safe.** Do not tell anyone to switch off antivirus or other Windows protection across the whole PC. Do
   not suggest running ProTee Labs, GSPro or AutoStart as administrator (see
   [section 12](#12-fixing-problems), "Administrator"). An alert webhook address works like a password; tell them
   not to post it publicly.
7. **Code changes.** If they want to change how it works, explain the part of the code first
   ([section 14](#14-code-map) and [section 15](#15-changing-the-code-safely)), change as little as possible, and
   have them test with **Test Screen Read** and a real start before they rely on it.

---

## 1. What it is

ProTee AutoStart is a free Windows program by BA Custom Products for golf simulator bays that use a **ProTee VX**
launch monitor with **ProTee Labs** and **GSPro**. When the bay PC starts, it:

- reads the screen with the text reader (OCR) built into Windows 10 and 11,
- clicks through GSPro's start screens to the practice range (or stops at the GSPro main menu, if chosen),
- waits for the **ProTee United VX** window to say **Connected** before it clicks anything in GSPro,
- recovers by itself when a start goes wrong: it closes and reopens the golf software if the launch monitor does
  not connect within 2 minutes or GSPro does not open within 3, and as a last resort does it once more with a power
  cycle of the launch monitor (when a **Shelly** plug is set),
- can fix a failed launch monitor connection by turning its power off and on with a **Shelly** smart plug,
- shows a small banner along the bottom of the GSPro screen saying what it is doing,
- then closes itself, leaving GSPro in front, ready for the first player.

Facts worth knowing:

- **It does not start ProTee Labs or GSPro at the beginning.** It expects ProTee Labs to be starting already (for
  example from the Windows Startup folder) and ProTee Labs to open GSPro, as it does on a normal ProTee VX bay. The
  only time AutoStart starts ProTee Labs itself is during a restart (step 8). That includes the case where nothing
  started ProTee Labs at all: after 3 minutes without GSPro, the restart starts ProTee Labs from where it was
  installed the last time AutoStart saw it.
- **It is built for ProTee VX + ProTee Labs + GSPro.** Its last step waits for ProTee's status to read
  **FINDING BALL** or **READY FOR SHOT**. With other launch monitors it would never see those words and would stop
  at its overall timeout.
- It needs **no administrator rights** and installs for the current Windows user only.
- It only talks to the network if you give it a Shelly plug address or an alert webhook address, and then only to
  those addresses. Nothing else is sent anywhere.
- It never clicks the ProTee United VX window. It only reads it.
- It is free (MIT license). Program name: **ProTee AutoStart**. GitHub repository:
  [DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up](https://github.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up).

---

## 2. What happens when it runs, in order

This is the whole run, step by step. It repeats a read-the-screen loop roughly once a second (`ScanGapMs`, 900 ms)
until it is finished or gives up.

**Start**

1. Started normally (Startup folder, Start menu, double-click), it first shows a small window: "Starting the ProTee
   startup sequence in 5 seconds...", with **Run now**, **Setup** and **Cancel**. Press **S** for Setup, **Esc** to
   cancel. Started with `/run`, it skips this and starts at once. The very first time (nothing saved yet) the
   **Setup** window opens instead.
2. The run begins. It starts a small second copy of itself, the **watchdog**, which makes **Esc** stop AutoStart
   at any time, even if AutoStart freezes ([section 9](#9-stopping-it-and-the-safety-features)).
3. If **Pause the mouse and keyboard while it runs** is ticked, the physical mouse and keyboard are paused now.
4. The **banner** appears along the bottom of the screen GSPro is on (it waits up to 8 seconds for GSPro to appear,
   then uses the main screen). Its status line reads "Getting the bay ready".
4b. **Real pixels on every screen.** At the start, and again before every read and every click, AutoStart asks
   Windows for real pixel positions on every screen (per-monitor DPI awareness; Windows 10 version 1607 and
   later). So the screens may use **different Windows scale settings and different resolutions** (a projector at
   150% and a touch screen at 125%, for example): a window's position, the picture taken of it and the click all
   mean the same pixels. The run's header in the log lists every screen with its own scale and ends with
   "positions are real pixels on every screen" ([section 11](#11-the-log)).

**Every pass of the loop, in this order**

5. **ProTee update.** If the words **Download Update** are anywhere on screen, it clicks them and waits for the
   update to finish (banner: "Installing a ProTee update - one moment"). During the update the mouse and keyboard
   are given back, and the overall timer is paused. The update counts as finished when "Download Update" has gone
   and a GSPro window, ProTee's status (FINDING BALL / READY FOR SHOT), the word "summary" or the connection popup
   is showing. After about 90 seconds with no GSPro window it sends the alert "Update may be waiting on a Windows
   permission box - click Yes on the sim PC" (Windows permission boxes cannot be clicked by any program). After 12
   minutes it gives up with an alert.
5b. **GSPro update.** While GSPro's own launcher shows that it is downloading an update (the words "Downloading
   update - DO NOT CLOSE", "Downloading: 45%", "starting download" or "Grabbing version"), AutoStart only waits.
   The overall timer and every other wait are paused and nothing is restarted, so a download is never cut short
   (banner: "GSPro is installing an update - one moment"). This pause is capped at 20 minutes per start. The
   launcher's ordinary "Looking for updates" check, which shows at every start, does not count as an update.
6. **GSPro Configuration window (older GSPro).** If a window titled "GSPro Configuration" is open, it gives it 3
   seconds, makes sure the launch monitor is ready (step 7), then clicks **Play!**. It finds Play by asking Windows
   for the button first, then by reading the words, and as a last resort (after 25 seconds) by its position in the
   window (70% across, 93% down). **Newer GSPro** opens straight to its main menu with no Configuration window; then
   there is nothing to click here and it moves on.
7. **Wait for Connected.** Nothing is clicked in GSPro (not Play while the ProTee United VX window is already open,
   not PRACTICE, not the final click in "stop at main menu" mode) until the **ProTee United VX** window says
   **Connected**. Banner: "Waiting for the launch monitor to connect". How it reads that window:
   - First it asks Windows for the window's status label. This works even when GSPro is on top of it.
   - If Windows does not give it, it reads the window off the screen at double size, and only counts a
     "Connected" that sits on that window's button row, between **Launch Advanced** and **Clear Settings**. It
     allows one wrong letter from the text reader but never accepts "connect", "connecting", "disconnected" or
     "not connected".
   - Every "Connected" is checked a second time 0.7 seconds later before it is believed.
   - The red **Not Ready** button is ignored; it stays red until a ball is down.
   - The 2-minute clock (`ConnectWaitSec`, 120 s) starts once the ProTee United VX window is open, or the GSPro main
     menu is showing.
   - On older GSPro, if the ProTee United VX window is not open yet when Play is due, Play is clicked anyway
     (that window usually opens after Play), and the wait happens before PRACTICE instead.
8. **Restart when a start goes wrong.** AutoStart can close the golf software and start it again. The steps go
   from light to deep, and one start uses each step once at most:
   - **A plain restart** (`ConnectRestarts`, 1). Only the programs are closed and reopened; the launch monitor's
     power is not touched. This fixes most cases.
   - **The full reset** (`RestartPowerCycle`, on). Everything is closed, the Shelly plug switches the launch
     monitor off (`OffSec`, 10 s) and on again, and ProTee Labs is started after the launch monitor has had its
     start-up time. This step only exists when a **Shelly plug IP** is set and the Setup box "If that doesn't fix
     it, close and reopen them once more with a power-cycle of the launch monitor" is ticked. If the plug cannot
     be reached, it sends the alert "Shelly plug unreachable - check IP / power" (once) and still does the restart
     without the power cycle.
   - **Then** it stops with an alert.

   What sets a restart off:

   | What went wrong | What AutoStart does |
   |---|---|
   | The ProTee United VX window does not say Connected within 2 minutes (step 7) | The next step: the plain restart first, the full reset second |
   | ProTee shows its "connector could not be found" warning (below) | The same, 20 seconds after the warning shows instead of after 2 minutes |
   | No GSPro window of any kind 3 minutes (`GSProWaitSec`, 180 s) after the start, or after a restart | The next step |
   | The connection fix did not reconnect the launch monitor after 3 power cycles (step 11) | Straight to the full reset; after it the launch monitor gets one more attempt |
   | The overall timeout ran out before GSPro reached the practice range (or the main menu in stop-at-menu mode) | Straight to the full reset |

   The restarts belong to the Setup box **Wait for the ProTee United VX window to say Connected**: with that box
   unticked there are no restarts of any kind. And once GSPro is on the range, running out of time no longer
   closes anything, because the bay may already be in use; from then on only a launch monitor that will not
   reconnect (the connection popup, step 11) can still set off the full reset.

   **ProTee's own warning brings the restart forward.** ProTee Labs can show a box titled **Warning**: "GSPro's
   ProTee VX connector could not be found. If the ProTee VX option is not available in the GSPro connector window,
   please make sure you: ..." with an **OK** button. That means ProTee Labs has stopped looking for the ProTee
   United VX window, so waiting out the 2 minutes would be wasted. When AutoStart reads that warning while it is
   waiting for Connected, it gives it 20 more seconds (`WarnRestartSec`) and then does the next restart, if one is
   left. If the window says Connected in those 20 seconds, there is no restart. Once it says Connected and the
   warning is still showing, AutoStart clicks the warning's **OK** (step 12b).

   Banner during a restart: "Restarting the golf software - one moment". A restart:
   - finds GSPro, the ProTee United VX window and ProTee Labs by their window titles (never a browser, File
     Explorer, Notepad, VS Code, BA Remapper or any AutoHotkey program, and never itself),
   - asks each to close (GSPro first, ProTee Labs last), waits up to 8 seconds, ends whatever is still running,
     waits up to 5 more seconds,
   - ends any other program still running from those programs' own folders (helpers with no window, crash
     handlers). Never anything inside Windows, never a shared folder such as Program Files or the user's own
     folders, never BA Remapper, and if more than 8 programs would match it leaves them all alone,
   - (the full reset only) power-cycles the launch monitor with the Shelly plug, as described above,
   - waits 10 seconds (`RestartSettleSec`) so everything has fully let go, then starts ProTee Labs again (ProTee
     Labs opens GSPro, like at boot),
   - starts the whole run over from step 5, with fresh timers. The connection fix's count of power cycles
     (step 11) is not started over: 3 per run in all. The power cycle inside the full reset is not one of
     those 3. (When the connection fix itself set off the full reset, one attempt is left after it.) If ProTee's
     connection popup shows within 90 seconds of the full reset's power cycle, AutoStart first clicks **TRY
     CONNECTION** without another power cycle: the launch monitor may simply still be starting.
   If neither the ProTee United VX window nor the GSPro main menu is back within 3 minutes (`GSProWaitSec`) of a
   restart, it takes the next step; when none is left it stops with the alert "GSPro did not come back after
   AutoStart restarted ProTee Labs". If it still does not say Connected after the last restart, it stops with the
   alert "ProTee United VX never said Connected, even after a
   restart and a restart with a power-cycle - bay needs a look" (or "..., even after a restart - bay needs a
   look" when there is no Shelly plug or that step is unticked).
8b. **GSPro open but out of sight.** If GSPro's main window is minimized, or other programs' windows hold more
   of it than GSPro does itself (a bay menu program's loading screen lying over it, for example), for 5 seconds,
   AutoStart brings GSPro to the front. It checks nine spots across GSPro's window; ProTee Labs, the ProTee United
   VX window and AutoStart's own banner do not count, they belong there. It does not do this while the GSPro
   Configuration window is up, and not while the ProTee United VX window is open and has not said Connected yet
   (bringing GSPro forward drops that window behind it). At most 3 times per start, 15 seconds apart. A window
   that is set to stay on top of everything cannot be moved behind GSPro this way; the log then says GSPro is
   still behind it.
9. **PRACTICE.** On the GSPro main menu (it recognises the menu by the words "practice" plus "local match",
   "challenges" or "online match") it clicks the **PRACTICE** tile. Works with the older menu and the new
   November 2026 menu. With **Stop at the GSPro main menu** ticked, it stops here instead (see step 13).
10. **PRACTICE RANGE.** On the practice screen it clicks the **GSPRO PRACTICE RANGE** tile (the lower tile, not the
    big heading, not ON COURSE PRACTICE, not ADDITIONAL RANGES).
11. **Connection popup (any time).** If ProTee shows its connection popup (the words **failed to connect** or
    **connection troubleshooting**), it runs the connection fix ([section 6](#6-the-shelly-plug-optional)). If
    ProTee's status already reads FINDING BALL or READY FOR SHOT (it reconnected by itself), it skips straight to
    closing the popup and the Settings panel, with no power cycle. Otherwise: power off and on with the Shelly plug
    if one is set, click **TRY CONNECTION**, wait for the status to read **FINDING
    BALL** or **READY FOR SHOT** (if it has not in 45 seconds, it clicks **TRY CONNECTION** once more without
    another power cycle and waits up to 30 seconds more, in case the launch monitor needed longer to start), click
    the popup's **CLOSE** (again if the popup is still there), then close
    ProTee's Settings panel with its small **X** at the top right. Banner: "Reconnecting the launch monitor - one
    moment".
    **"This device is already connected."** ProTee answers a TRY CONNECTION it did not need with a box titled
    **Warning**: "This device is already connected." and an **OK** button. That is ProTee itself saying the launch
    monitor is connected. AutoStart clicks that **OK** (by its two letters, or by its place under the message if
    they were not read, and only when the window under that spot is ProTee's own), counts the launch monitor as
    connected, and goes on with **CLOSE** and the **X**. If the box is already showing when the popup is found,
    it does the same with no power cycle.
    How it closes the Settings panel:
    - it searches the ProTee window's top-right corner (the right 5%, from just under the tab bar to 15% down) for
      a drawn X shape, so it finds the X at any resolution (1080p, 4K...) and in older and newer ProTee Labs
      layouts; letters, the pencil icon, arrows and round icons never count as the X,
    - it only clicks when the window under that spot is ProTee's own window,
    - after the click it reads the ProTee window again; if the Settings panel is still open it clicks again, up to
      3 times.
12. **Settings panel left open.** If ProTee's status already reads FINDING BALL or READY FOR SHOT but its Settings
    panel is still open (with no popup), AutoStart closes it the same way before finishing (twice per run at
    most; after that it finishes anyway). This needs the ProTee window to be found by its title.
12b. **ProTee's connector warning left showing.** If the ProTee United VX window says Connected (or the Connected
    wait is unticked) and ProTee's "connector could not be found" warning is still on the ProTee window, AutoStart
    clicks its **OK** (twice per run at most), and only when the window under that spot is ProTee's own. It never
    clicks OK while it is still waiting for Connected.
13. **Finish.** When the range is open (or the main menu is reached in stop-at-menu mode) **and** ProTee's status
    reads **FINDING BALL** or **READY FOR SHOT**:
    - If a **Profile / player tab** is set (for example "John"), it clicks that tab in ProTee once. If the tab
      is not found within 45 seconds, it finishes without it and says so in the log (check the name in Setup).
    - Range: it brings GSPro to the front, clicks the middle of GSPro's screen, moves the mouse to the bottom-right
      corner of that screen, and presses **A** (resets the aim in GSPro).
    - Stop at main menu: it clicks an empty spot of scenery on GSPro (to the right of the ProTee United VX window,
      never on text), so GSPro comes to the front and the ProTee United VX window drops behind it, then parks the
      mouse. No A press.
    - It logs "=== Sequence complete ===", gives the mouse and keyboard back, removes the banner, and closes.

**It gives up (with an alert) when:**

- the launch monitor never says Connected, even after the restarts,
- GSPro does not open, or does not come back after a restart, within 3 minutes and no restart is left (time spent
  on a ProTee update or on a reconnect is not counted),
- the launch monitor still does not reconnect after 3 power cycles (`MaxTries`), the full reset and one more
  attempt; or the Shelly plug cannot be reached and TRY CONNECTION without a power cycle did not reconnect, before
  or after a restart,
- the whole run takes longer than **Overall timeout** (600 s, not counting time spent on a ProTee update or on
  a GSPro update download; a restart starts this clock again). If GSPro has not reached the range by then, the full reset is tried first,
- ProTee Labs cannot be found or cannot be closed for a restart,
- a ProTee update does not finish within 12 minutes.

**It stops quietly (no alert) when:** no Shelly plug is set and TRY CONNECTION did not reconnect, before or after
the restart.

---

## 3. Before setting up: questions to ask

Ask what matters for the request:

1. Windows 10 or Windows 11?
2. Do they use **ProTee VX**, **ProTee Labs** and **GSPro**? (Required; see section 1.)
3. Does ProTee Labs start by itself when the PC starts, and does it open GSPro? (AutoStart needs both. If not, see
   [section 4.6](#46-make-it-start-by-itself-with-windows).)
4. Does GSPro show a **GSPro Configuration** window with a **Play!** button first, or go straight to the main menu?
   (Both work; it just helps to know.)
5. When GSPro starts, does a small window called **ProTee United VX** appear, saying "Waiting for LM to connect"
   and then "Connected"? (If not, they should untick **Wait for the ProTee United VX window to say Connected**.)
6. Should the bay end on the **practice range** or on the **GSPro main menu**?
7. How many screens, and which one shows GSPro? Which one shows the ProTee Labs window? (The ProTee Labs status,
   FINDING BALL / READY FOR SHOT, has to be visible on a screen at the end; see section 12, "It never finishes".)
8. How should AutoStart start: with Windows (most bays), or from a game launcher such as **BA Bay Launcher**?
9. Is the ProTee VX powered through a **Shelly** smart plug? Do they want one? (Optional.)
10. Do they want a phone alert when a bay fails to start? (Optional; needs a webhook service.)
11. Should customers be kept from clicking while it works? (The **Pause the mouse and keyboard** option.)

---

## 4. Setting it up, step by step

### 4.1 Download

1. Open https://github.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/releases/latest
2. Under **Assets**, download **ProTeeAutoStart-Setup-x.x.x.zip** (most people). The other file,
   **ProTeeAutoStart-x.x.x.zip**, is the bare program without an installer.
3. Optional, to check the download is genuine: the release notes list a SHA-256 for the setup and the program. In
   File Explorer, extract the zip, then open PowerShell in that folder (in the folder, type `powershell` in the
   address bar and press Enter) and run:
   ```
   Get-FileHash .\ProTeeAutoStart-Setup-2.3.3.exe
   ```
   The long number must match the one in the release notes (capital or small letters do not matter).

### 4.2 Install

1. Extract the zip (right-click > **Extract All...**) and double-click **ProTeeAutoStart-Setup-x.x.x.exe**.
2. If a blue **Windows protected your PC** box appears: click **More info**, then **Run anyway**. This shows
   because the program is not code-signed; it is normal for small free tools. If Windows blocks it with no **Run
   anyway** (for example Smart App Control), see section 12, "Windows blocks it".
3. Follow the pages. On **Choose Components**:
   - Keep **Start automatically when you log in** ticked if AutoStart should run every time the PC starts (most
     bays).
   - Untick it if a game launcher (such as Bay Launcher) will start AutoStart instead.
4. Finish. No administrator password is needed.

What the setup does:

- installs to `%LOCALAPPDATA%\Programs\BA Custom Products\ProTee AutoStart` (for this Windows user only),
- adds Start menu entries in a **BA Custom Products** folder: **ProTee AutoStart**, **ProTee AutoStart Setup**,
  **Uninstall ProTee AutoStart**, and a link to bacustomproducts.com,
- with the startup option ticked, puts a **ProTee AutoStart** shortcut in this user's Startup folder
  (`shell:startup`); it starts the program with its 5-second countdown,
- adds **ProTee AutoStart** to Settings > Apps so it can be uninstalled there.

**Updating:** run the newer setup the same way. It closes a running copy, replaces the program and keeps all
settings.

### 4.3 The first run: the Setup window

1. Open Start > **BA Custom Products** > **ProTee AutoStart Setup**. (The very first time the program runs, Setup
   opens on its own.)
2. The window is titled **ProTee Auto-Start - Setup**. Go through the fields with the person, top to bottom. Every
   field is explained in [section 5](#5-every-setting). For most bays:
   - **Shelly plug IP**: blank unless they have a Shelly plug ([section 6](#6-the-shelly-plug-optional)).
   - **Profile / player tab**: blank, or the exact name on the ProTee player tab to select.
   - **ProTee window title**: leave as `ProTee`.
   - **Timing**: leave the defaults.
   - **Alert webhook URL**: blank unless they set up alerts ([section 7](#7-alerts-on-your-phone-optional)).
   - **Banner display monitor**: `Auto`.
   - **Wait for the ProTee United VX window to say Connected...**: ticked.
   - **If that doesn't fix it, close and reopen them once more with a power-cycle of the launch monitor**: ticked
     (it only does anything when a Shelly plug IP is set).
   - **Stop at the GSPro main menu**: their choice.
   - **Pause the mouse and keyboard while it runs**: their choice (recommended for bays customers walk into).
3. Click **Save**. A box says "Settings saved." From now on, starting the program shows the countdown and runs.

Closing the Setup window (the X, or Esc) closes the program without running anything.

### 4.4 Test it

Do these with ProTee Labs and GSPro open the way they are at a normal start.

1. **Test Screen Read.** The Setup window hides, the screens are read once, and a report appears (the full report
   also goes into the log). Check:
   - **PROTEE UNITED VX WINDOW**: "counts as Connected: YES" when that window says Connected.
   - **A RESTART WOULD CLOSE THESE AND START PROTEE LABS AGAIN**: should list GSPro, ProTee United VX and ProTee
     Labs (when they are open), and "ProTee Labs is started from:" should show a path. If it says "not known yet",
     open ProTee Labs and press Test Screen Read again.
   - **TARGETS**: which words it can see right now, for example "practice: FOUND at 960,700". Only the screen
     that is showing can be found (on the main menu, PRACTICE is found; the range tile is not, yet). The last
     line of TARGETS says whether ProTee's "connector could not be found" warning is showing and where its OK is.
   - **ALL TEXT READ**: everything the text reader saw. Useful when a word is not found.
2. **Test Power-Cycle** (only with a Shelly plug): the plug turns off for 3 seconds and back on. Watch the VX.
3. **Start Sequence Now** runs the real sequence immediately (it saves the settings first). It has to start from
   the beginning of GSPro: the Configuration window or the main menu. It cannot pick up from the range. The best
   real test is to restart the PC and watch.

### 4.5 Watch a full start

Restart the PC. Expected: the countdown, then the banner along the bottom of the GSPro screen, "Waiting for the
launch monitor to connect" until the ProTee United VX window says Connected, then the clicks to the range, then the
banner disappears and GSPro is in front. Then open the log ([section 11](#11-the-log)) and read the run with them.

### 4.6 Make it start by itself with Windows

Two things must start when the PC starts: **ProTee Labs** (which opens GSPro) and **ProTee AutoStart**.

- AutoStart: the setup's **Start automatically when you log in** option does it. To check: press **Windows key +
  R**, type `shell:startup`, press Enter. A File Explorer window opens on the Startup folder; a **ProTee AutoStart**
  shortcut should be in it.
- ProTee Labs: if it does not already start by itself, put a shortcut to it in the same Startup folder. One way:
  open Start, find **ProTee Labs**, right-click > **Open file location**, then copy its shortcut (Ctrl+C) and paste
  it (Ctrl+V) into the Startup folder window.
- Windows must sign in by itself for an unattended bay. That is a Windows account setting, separate from
  AutoStart.

Both can start at the same moment; AutoStart simply waits for ProTee Labs and GSPro to appear.

To stop AutoStart running at startup: delete its shortcut from the Startup folder, or switch it off under Task
Manager > **Startup apps**.

### 4.7 Started by a game launcher or kiosk (`/run`)

The program takes these start options (in a shortcut's **Target**, after the closing quote, or in a launcher's
arguments box):

| Option | What it does |
|---|---|
| (none) | If settings were saved: 5-second countdown, then the run. Otherwise: opens Setup. |
| `/run` | Runs at once, no countdown. Use this from a launcher. |
| `/setup` | Always opens the Setup window. |
| `/watchdog` | Internal: used by AutoStart to start its own watchdog. Never use it yourself. |

For any launcher:

- Point it at **ProTeeAutoStart.exe** itself (not a shortcut), with `/run`. Default location:
  `%LOCALAPPDATA%\Programs\BA Custom Products\ProTee AutoStart\ProTeeAutoStart.exe`.
- Switch off AutoStart's own start with Windows (section 4.6), so it does not run twice.
- The launcher (or Windows) must also start **ProTee Labs**, because AutoStart does not start it at the beginning.
- AutoStart can close and reopen GSPro and ProTee Labs during a restart (up to twice per start). If the launcher
  ends the game when GSPro closes, a restart will end it. Either the launcher must allow it, or untick **Wait for
  the ProTee United VX window to say Connected** (which also turns off every restart).
- AutoStart closes itself when it is done or gives up. A good start takes about a minute. Each part of a run has
  the overall timeout (10 minutes) as its limit and a restart starts that clock again, so the very worst case,
  with both restarts used, is about 25 minutes; a ProTee update (up to 12 minutes) or a GSPro update download adds
  its own time. A launcher that waits for GSPro's window
  needs about 11 minutes (Bay Launcher's ready-made setup uses 660 seconds); one that waits for AutoStart to close
  should allow 30 minutes.

### 4.8 With BA Bay Launcher

BA Bay Launcher is BA Custom Products' free program that shows big game cards on a bay PC. Its own guide for AIs is
at https://raw.githubusercontent.com/DiyGolfGuy/BayLauncher/main/ASK-AI.md (chapter "Recipe: GSPro with ProTee
AutoStart"). The short version:

1. Install AutoStart with **Start automatically when you log in** unticked (or switch it off in Task Manager >
   Startup apps), so only the card starts it.
2. In Bay Launcher: Settings > Cards, edit or add the GSPro card. On **Programs to open**, use the ready-made setup
   **GSPro with ProTee AutoStart** and browse to **ProTeeAutoStart.exe** (not a shortcut). Its start-up options must
   be `/run` (not `/setup`).
3. Under **A program that finishes the start by itself**, choose **Yes: ProTeeAutoStart** (the ready-made setup does
   this). Without it, AutoStart's restart closes GSPro and Bay Launcher ends the game. Bay Launcher has this choice
   from version 1.0.10; a card made before that does not have it set: open the card and choose it, or untick
   AutoStart's **Wait for the ProTee United VX window to say Connected** on that bay.
4. On **Programs to close**, keep GSPro, GSPconnect (the process behind the ProTee United VX window), ProTee Labs
   and ProTeeAutoStart.
5. Test: with ProTee Labs and GSPro closed, click the card. GSPro should open within a minute or two. If AutoStart's
   banner stays on "Getting the bay ready" and GSPro never opens, nothing is starting ProTee Labs. Bay Launcher
   replaces the Windows desktop, so the Windows Startup folder normally does not run on that account. Add ProTee
   Labs to the card's programs to open (**+ Add another program...**) and move it above ProTee AutoStart with the
   **▲** arrow.

### 4.9 Without the installer

- **Bare program:** extract **ProTeeAutoStart-x.x.x.zip** to a folder that stays (not Downloads), run
  **ProTeeAutoStart.exe** once (Setup opens), Save, then put a shortcut to it in `shell:startup` or point a
  launcher at it with `/run`.
- **As a script** (for PCs that block unsigned programs): install **AutoHotkey v1.1** from
  https://www.autohotkey.com/ (the v1.1 branch, not v2). Download `ProTeeAutoStart.ahk` from the repository and
  double-click it. It behaves exactly like the program. The three `.png` files are optional (without them the
  banner and Setup window show text instead of the logo and QR code). For start with Windows, put a shortcut to the
  `.ahk` file in `shell:startup`. For a launcher, run `AutoHotkey.exe "C:\path\ProTeeAutoStart.ahk" /run`; the
  launcher then sees an AutoHotkey program (for example `AutoHotkey.exe`), not ProTeeAutoStart.
- **Compile it yourself:** install AutoHotkey v1.1 (it includes the Ahk2Exe compiler). Put `ProTeeAutoStart.ahk`,
  `ProTeeAutoStart.ico` and the three `.png` files in one folder. Open Ahk2Exe, choose the script, choose the
  **ANSI 32-bit** base file, compression **None**, and compile. Icon, version details and pictures are taken from
  the script itself.

---

## 5. Every setting

Settings are saved in **`Documents\BA Custom Products\ProTee Auto-Start\settings.ini`** (if Documents is kept in
OneDrive, it is in OneDrive's Documents folder). Most can be changed in the Setup window; a few only in the file.

### In the Setup window

| Setup window field | In settings.ini | Default | What it does |
|---|---|---|---|
| Shelly plug IP | `[Shelly] IP` | blank | The address of the Shelly plug powering the VX, for example `192.168.1.50`. Blank = no power cycling ([section 6](#6-the-shelly-plug-optional)). |
| Profile / player tab to click in ProTee | `[Play] ProfileName` | blank | Text of a ProTee player tab to click at the end, for example `John`. Must match the tab's words. Blank = skip. |
| ProTee window title | `[Play] ProTeeTitle` | `ProTee` | Which window to read for ProTee's popup, status and tabs: the largest window whose title contains this (the ProTee United VX window is always skipped). Blank = read all screens instead. Leave `ProTee` unless told otherwise. |
| Plug OFF duration | `[Timing] OffSec` | 10 | Seconds the Shelly keeps the VX switched off during a power cycle. |
| Wait after power ON | `[Timing] OnSec` | 5 | Seconds to wait after power returns, before clicking TRY CONNECTION. |
| Wait for reconnect | `[Timing] ReconnectWaitSec` | 45 | After TRY CONNECTION: seconds to wait for FINDING BALL / READY FOR SHOT before counting the try as failed. |
| Wait for Connected | `[Timing] ConnectWaitSec` | 120 | Seconds to wait for the ProTee United VX window to say Connected before the restart. Use 20 or more; a smaller or blank value is replaced (by 20 or 120). |
| Overall timeout | `[Timing] OverallTimeoutSec` | 600 | Seconds a run may take (time on a ProTee update or a GSPro update download is not counted; a restart starts the clock again). When it runs out: the full reset if GSPro has not reached the range and a restart is left, otherwise the alert. |
| Pre-click pause (ms) | `[Timing] ClickDelayMs` | 1000 | Milliseconds between moving the mouse to a spot and clicking it. Raise it (for example 1500) on slow PCs if clicks are missed. |
| Alert webhook URL | `[Alerts] WebhookURL` | blank | Web address called when the run fails ([section 7](#7-alerts-on-your-phone-optional)). |
| Banner display monitor | `[Display] BannerMon` | `Auto` | `Auto` = the screen GSPro is on. A number (`1`, `2`...) = that screen. `Off` = no advert, only a slim status strip (on GSPro's screen). |
| Wait for the ProTee United VX window to say Connected... | `[Options] WaitConnected` | 1 (ticked) | Hold GSPro clicks until Connected; restart if not in time. This box is also the switch for every restart in step 8 of section 2. Untick only if there is no ProTee United VX window. Unticked = no wait and no restarts of any kind. |
| If that doesn't fix it, close and reopen them once more with a power-cycle of the launch monitor (needs the Shelly plug) | `[Recovery] RestartPowerCycle` | 1 (ticked) | The full reset, the last step before giving up: everything is closed and the Shelly plug switches the launch monitor off and on before ProTee Labs is started again (section 2, step 8). Does nothing without a Shelly plug IP, or when `ConnectRestarts` is 0. Unticked = only the plain restart. |
| Stop at the GSPro main menu | `[Options] StopAtMenu` | 0 (unticked) | Ticked = finish on the GSPro main menu instead of the practice range. |
| Pause the mouse and keyboard while it runs | `[Options] LockInput` | 0 (unticked) | Ticked = physical mouse and keyboard do nothing while it works ([section 9](#9-stopping-it-and-the-safety-features)). |

About the monitor number: Windows' own screen numbers (Settings > System > Display > **Identify**) may not match
the numbers AutoStart uses. `Auto` is right for nearly everyone. If a number is used, it must be **GSPro's** screen:
at the end AutoStart clicks the middle of the banner's screen to bring GSPro to the front.

### Only in settings.ini

| In settings.ini | Default | What it does |
|---|---|---|
| `[Options] FreezeKillSec` | 30 | If AutoStart stops responding to Windows this many seconds, the watchdog closes it. Values under 10 use 30. |
| `[Recovery] MaxTries` | 3 | Power cycles the connection fix tries (Shelly) before the full reset, or the alert when no restart is left. |
| `[Recovery] ConnectRestarts` | 1 | Plain restarts (no power cycle) allowed per start. `0` = no restart at all, alert straight away. |
| `[Timing] GSProWaitSec` | 180 | Seconds without any GSPro window, after the start or after a restart, before the next restart. 60 to 600; anything else uses 180. GSPro normally shows within half a minute. |
| `[Recovery] FailurePictures` | 1 | `1` = when a start fails, save a picture of the golf software's screens (section 11). `0` = never save pictures; the report in the log is still written. |
| `[Timing] WarnRestartSec` | 20 | Seconds between ProTee's "connector could not be found" warning showing and the restart, if it still does not say Connected. 5 to 120; anything else uses 20. |
| `[Timing] RestartSettleSec` | 10 | In the restart: seconds to wait after everything is closed, before ProTee Labs is started again. 0 to 120; anything else uses 10. |
| `[Timing] ScanGapMs` | 900 | Milliseconds between screen reads in the main loop. |
| `[Shelly] Gen` | blank | Shelly generation, found by itself: `1` (Gen1) or `2` (Plus/Pro/Gen2 and newer). |
| `[State] Configured` | (set on Save) | `1` once settings have been saved. Delete the line (or set `0`) to make Setup open on the next start. |
| `[Detected] ProTeeLabsPath` | (found by itself) | Where ProTee Labs is installed, remembered so the restart can start it even if it was already closed. Written when the connector wait starts, at the end of every good run, and by Test Screen Read. |

To edit the file: close AutoStart first (and the Setup window, because **Save** writes every value back). Open
the folder in File Explorer, double-click `settings.ini` (opens in Notepad), change the number after the `=`, save.

A complete file looks like this (values are the defaults):

```ini
[Shelly]
IP=
Gen=
[Play]
ProfileName=
ProTeeTitle=ProTee
[Alerts]
WebhookURL=
[Timing]
OffSec=10
OnSec=5
ReconnectWaitSec=45
OverallTimeoutSec=600
ScanGapMs=900
ClickDelayMs=1000
ConnectWaitSec=120
RestartSettleSec=10
WarnRestartSec=20
GSProWaitSec=180
[Recovery]
MaxTries=3
ConnectRestarts=1
RestartPowerCycle=1
FailurePictures=1
[Display]
BannerMon=Auto
[Options]
StopAtMenu=0
LockInput=0
FreezeKillSec=30
WaitConnected=1
[State]
Configured=1
[Detected]
ProTeeLabsPath=(filled in by AutoStart)
```

**Moving to another PC:** install AutoStart there, copy `settings.ini` into the same folder
(`Documents\BA Custom Products\ProTee Auto-Start`), then open Setup, check the fields and **Save**. Change the
Shelly IP if that bay has its own plug. The ProTee Labs location is found again by itself.

---

## 6. The Shelly plug (optional)

**What it is for:** sometimes ProTee shows a connection popup ("failed to connect" / "Connection
Troubleshooting") because the VX needs its power turned off and on. A Shelly smart plug (a Wi-Fi plug that can be
switched from the local network) between the wall and the VX's power lets AutoStart do that by itself.

**The plug is used in two places:** in the connection fix below (ProTee's popup), and in the full reset
([section 2](#2-what-happens-when-it-runs-in-order), step 8), where the launch monitor is switched off and on
while the golf software is closed. A plain restart never uses the plug.

**What AutoStart does when the popup appears:**

- **Status already FINDING BALL or READY FOR SHOT** (ProTee reconnected by itself): no power cycle, it just closes
  the popup and the Settings panel.

- **With a Shelly IP set:** plug off for `OffSec` (10 s), on, wait `OnSec` (5 s), click **TRY CONNECTION**, wait
  up to `ReconnectWaitSec` (45 s) for **FINDING BALL** or **READY FOR SHOT**; if it has not connected, click
  **TRY CONNECTION** once more without another power cycle and wait up to 30 s more. Connected: click the popup's
  **CLOSE**, close ProTee's Settings panel with its X, carry on. If the plug takes the "off" but not the "on",
  the "on" is tried 4 times before an alert goes out. Not connected: try again, up to `MaxTries` (3).
  After 3 failed attempts comes the full reset (everything closed, power cycle, ProTee Labs started again) and
  one more attempt; only then it stops with the alert "VX failed to reconnect after 3 tries, even after a full
  restart - needs manual help". If the plug cannot be reached at all: it sends the alert "Shelly plug unreachable -
  check IP / power" (once), then still clicks **TRY CONNECTION** without a power cycle. If that connects, it
  carries on; if not, it restarts the golf software once (when a restart is left) and tries again, then stops.
- **Without a Shelly IP:** one click of **TRY CONNECTION**, wait up to 45 s. If it connects, carry on; if not,
  it restarts the golf software once (when a restart is left) and tries again, then stops quietly (no alert).

**Setting it up, step by step:**

1. Plug the VX's power into the Shelly plug, and the Shelly into the wall.
2. Connect the Shelly to the same network as the sim PC using the Shelly app (follow Shelly's own instructions).
3. Find the plug's IP address (in the Shelly app's device settings, or in the router's list of devices).
4. Make the address permanent: in the router, give the plug a fixed address (often called "DHCP reservation" or
   "static lease"). Otherwise the address can change and AutoStart loses the plug.
5. Check it from the sim PC: open a browser and go to `http://<the IP>/shelly`. A page of text (starting with
   `{`) means the PC can reach the plug.
6. If the plug has a password (login) switched on in the Shelly app, switch it off: AutoStart sends no password and
   gets refused.
7. In AutoStart's Setup, type the IP in **Shelly plug IP**, click **Test Power-Cycle**. A box says which kind was
   detected (Gen1 or Gen2/Plus); then the plug turns off for 3 seconds and on again. Click **Save**.

**How it talks to the plug** (local network only, no Shelly cloud): it reads `http://<IP>/shelly` to tell the
generation, then:

- Gen2, Plus, Pro and newer: `http://<IP>/rpc/Switch.Set?id=0&on=false` and `...&on=true`
- Gen1: `http://<IP>/relay/0?turn=off` and `...turn=on`

If one way fails it tries the other. It always switches output 0 (the first switch on the device).

---

## 7. Alerts on your phone (optional)

When a run fails, AutoStart:

- shows a Windows notification on the sim PC ("ProTee Auto-Start" and the message; it can vanish as AutoStart
  closes straight after, so rely on the webhook and the log),
- writes `ALERT: <message>` in the log,
- and, if an **Alert webhook URL** is set, opens that web address with two values added:
  `source=ProTeeAutoStart` and `msg=<the message>`. It is a plain web request (HTTP GET), like opening a link in a
  browser. Example: with the address `https://example.com/hook?key=abc`, it calls
  `https://example.com/hook?key=abc&source=ProTeeAutoStart&msg=ProTee%20startup%20sequence%20timed%20out%20-%20needs%20a%20look`.

So the address has to belong to a service that accepts a plain web request (GET) and can pass the message on (as a
text, an email or a push notification). Many automation and webhook services can. AutoStart cannot send a text by
itself, and a phone provider's API that needs a password or a POST request (Twilio's, for example) cannot be called
directly; it needs such a service in between. When helping someone choose, check the service's own instructions
that it accepts GET requests with values in the address.

**Test it:** paste the address into a browser with `&source=ProTeeAutoStart&msg=test` added (or `?source=...` if the
address has no `?` yet). If the test message arrives, AutoStart's alerts will too.

**The alert messages:**

| Message | Meaning |
|---|---|
| ProTee startup sequence timed out - needs a look | The run passed the Overall timeout (600 s). If GSPro had not reached the range, the full reset was tried first and the run timed out again. |
| ProTee United VX never said Connected, even after a restart and a restart with a power-cycle - bay needs a look | The launch monitor did not connect: not at first, not after the plain restart, not after the restart with a Shelly power cycle. |
| ProTee United VX never said Connected, even after a restart - bay needs a look | The same without the power-cycle restart (no Shelly plug, or that box unticked). (Without "even after a restart" when `ConnectRestarts` is 0.) |
| Shelly plug switched the launch monitor OFF and does not answer to switch it back ON - check the plug | The plug took the "off" but then stopped answering (4 tries). The launch monitor has no power until the plug is switched on by hand or in the Shelly app. AutoStart carries on with what it was doing. |
| GSPro did not come back after AutoStart restarted ProTee Labs - bay needs a look | After the last restart, no GSPro within 3 minutes. |
| AutoStart can't find ProTee Labs to restart it - bay needs a look | It needed to restart but ProTee Labs is not running and AutoStart never learned where it is installed (it learns that on the first good start, and from Test Screen Read). |
| AutoStart could not close ProTee Labs to restart it - bay needs a look | ProTee Labs would not close (usually because it runs as administrator). |
| Shelly plug unreachable - check IP / power | The plug did not answer (sent once per run). In the connection fix AutoStart still tried TRY CONNECTION once without a power cycle; in the full reset it still restarted without the power cycle. The log says how it went. |
| VX failed to reconnect after 3 tries, even after a full restart - needs manual help | Power cycles, then the full reset and one more attempt, did not bring the connection back. (Without "even after a full restart" when the restarts are switched off.) |
| Update may be waiting on a Windows permission box - click Yes on the sim PC | A ProTee update has run 90 s with no GSPro window; probably a Windows permission box. The run keeps waiting. |
| ProTee update did not complete - needs a look | The update took more than 12 minutes. |

---

## 8. The banner

While AutoStart works, a dark blue banner sits along the bottom of the GSPro screen with the BA Custom Products logo,
a QR code and a **status line** in yellow, with moving dots so people can see it is working:

| Status line | When |
|---|---|
| Getting the bay ready | Start, and between steps. |
| Waiting for the launch monitor to connect | The ProTee United VX window does not say Connected yet. |
| Launch monitor connected - getting the bay ready | It just said Connected. |
| Restarting the golf software - one moment | The restart (section 2, step 8). |
| Reconnecting the launch monitor - one moment | The connection fix (Shelly / TRY CONNECTION). |
| Installing a ProTee update - one moment | A ProTee update is running. |

Under it, a smaller line says "The mouse and keyboard are paused until the bay is ready." when the pause is on,
otherwise "This clears by itself when the bay is ready." If the status does not fit beside the advert, it takes the
advert's place.

Details: the banner is at most 8% of the screen's height, sits below every button AutoStart clicks, lets clicks pass
through it, and is hidden from AutoStart's own screen reading (Windows 10 version 2004 or newer; on older Windows it
is lifted out of the way for each read). It closes with the program. **Banner display monitor** = `Off` shows only a
slimmer strip with the status line, no logo, QR code or advert.

---

## 9. Stopping it, and the safety features

- **Esc** stops AutoStart at any time during the run, even with the mouse and keyboard paused, and even if
  AutoStart has frozen. While a run is going, Esc belongs to AutoStart: pressing Esc in GSPro at that time stops
  AutoStart (and GSPro does not get that Esc).
- **Ctrl+Shift+D** closes it instantly too.
- **Ctrl+Alt+Del** always works (Windows handles it). Task Manager can end **ProTeeAutoStart** like any program.
- **Watchdog:** a second, tiny copy of AutoStart runs alongside it during the run. It owns Esc, and if AutoStart
  stops responding to Windows for 30 seconds (`FreezeKillSec`), it closes AutoStart so the bay is never left stuck.
  It closes itself when AutoStart is gone. (In Task Manager there are briefly two ProTeeAutoStart entries; that is
  this.) If a finished run does not close by itself, the watchdog closes it after 5 seconds.
- **Only one copy:** starting AutoStart again closes an older running copy.
- **Mouse and keyboard pause** (option): mouse movement, the mouse buttons, the wheel and every key except Esc do
  nothing (Ctrl+Shift+D still works); AutoStart's own moves, clicks and its A press still go through. It needs no administrator rights.
  It is lifted during a ProTee update (so someone can click a Windows permission box), and it is given back before
  AutoStart closes at the end of every run, so a slow close can never keep the bay paused.
- **What it closes:** nothing, except in its restart: GSPro, the ProTee United VX window's program and ProTee Labs,
  plus helpers still running from those programs' own folders. Never anything inside Windows, a browser, File
  Explorer, Notepad, VS Code, BA Remapper or any AutoHotkey program. Other bay tools (control box software,
  remappers, booking screens) are left alone.
- **What it clicks:** only words it has recognised on the right screen (each step checks it is on the expected
  GSPro or ProTee screen first), Windows' own Play button, and a few computed spots (ProTee's Settings X once it
  has found an X shape there and checked the window under it is ProTee's, the middle of GSPro's screen at the
  end, an empty spot of scenery in stop-at-menu mode). Never the ProTee United VX window.

---

## 10. Starting, stopping and removing

- **Run it now:** Start > BA Custom Products > **ProTee AutoStart** (countdown, then run).
- **Settings:** Start > BA Custom Products > **ProTee AutoStart Setup**, or press **S** during the countdown.
- **Cancel a start:** Esc or **Cancel** during the countdown; Esc during the run.
- **Uninstall:** Settings > Apps > Installed apps (Apps & features on Windows 10) > **ProTee AutoStart** >
  Uninstall, or Start > BA Custom Products > **Uninstall ProTee AutoStart**. Settings and the log are kept; to remove them too, delete the folder
  `Documents\BA Custom Products\ProTee Auto-Start`.

---

## 11. The log

**Where:** `Documents\BA Custom Products\ProTee Auto-Start\events.log`. To open it: File Explorer > Documents > BA
Custom Products > ProTee Auto-Start > double-click **events.log**. Every line starts with the date and time. New
runs are added at the bottom; the file is never emptied by AutoStart (delete it any time; a new one is started).

**How to read a run:** find the last `=== Startup sequence started ===` and read down. The next line is the run's
header: the AutoStart version, the Windows version, every screen with its size, position and Windows scale
setting, whether positions are real pixels, and all the settings. For example:
`AutoStart 2.3.3 (program) on Windows 10.0.26100, 2 screen(s): [1] 3840x2160 at 0,0 (main) 150% [2] 1920x1080 at
3840,0 125%; positions are real pixels on every screen`. A screen's size here is its real resolution. (2.3.2 and
older showed a made-up size, such as 2304x1296 for a 1920x1080 screen, when the screens used different scale
settings.)
A good run ends with `=== Sequence complete ===`.

**When a run fails, the log holds a failure report.** Every time a run stops without finishing (any alert, a
quiet stop, a Settings panel that would not close, ESC, a freeze), AutoStart writes one block that starts with
`===== FAILURE REPORT: <reason> =====` and ends with `===== END OF REPORT =====`. It lists:

- the version, Windows, and whether AutoStart runs as administrator,
- how far the run got (Play, PRACTICE, range, Connected, restarts used, power-cycle tries),
- the settings (the alert link and the Shelly address only as "set" or "blank"),
- every screen with its size, position and scale setting,
- the windows that were open, top first, with their program name, size and position (a window's title is only
  written for the golf software),
- the golf software it found and where it is installed,
- what it read: the ProTee United VX status, whether ProTee showed the connection popup, the ready status, the
  Settings panel or the connector warning, and **every line of text on the screens it looked at, with its
  position** (left,top widthxheight | text),
- the names of the pictures it saved.

**Which screens:** only the main screen and the screens that hold a window of the golf software (GSPro, ProTee
United VX, ProTee Labs). A TV showing something else, or a second desktop, is left out of the text and of the
pictures. The report says which screens it used. **When no golf software is open at all** (AutoStart was started
at the desktop and stopped, for example), nothing on screen is kept: no picture and no screen text, only the list
of open programs by program name.

**Pictures:** when a run **stops**, it saves one picture of each of those screens as
`Documents\BA Custom Products\ProTee Auto-Start\failures\fail-<date>-<time>-screen<N>.jpg`. An alert that does not
stop the run (the Shelly plug not answering, for example) gets the report text but no picture.

**How much it keeps, and for how long:**

| What | Limit |
|---|---|
| Pictures | Made smaller before saving (the longer side is at most 1920 pixels, so a 4K screen is halved), typically 150 to 400 KB each. At most 2 sets per start. |
| Picture folder | The newest 12 pictures are kept, and none older than 30 days. Cleaned at every start and after every report. A few MB at most. |
| `events.log` | When it passes 2 MB it is renamed `events-previous.log` (replacing the older one) and a new one starts: about 4 MB in all. A normal start adds about 1 KB; a failure report 5 to 30 KB. |
| Reports | At most 6 per start, at most 120 lines of text per screen. |

**Switching the pictures off:** close AutoStart, open `settings.ini` (section 5) and set `FailurePictures=0`
under `[Recovery]`. The report in the log is still written.

**Deleting it:** delete `events.log`, `events-previous.log` and the `failures` folder any time; AutoStart makes
new ones when it needs them.

**Nothing is sent anywhere.** The log and the pictures stay on the sim PC, in the user's own Documents folder.
They leave it only when the owner sends them to someone.

**What to send when asking for help:** `events.log` and the `fail-...jpg` pictures with the same date and time
as the report. That is everything needed to see what happened. Remind the person that the log and the pictures
show whatever was on those screens (player names, anything open on the main screen); check them before posting
anywhere public.

**What the lines mean:**

| Log line (start) | Meaning |
|---|---|
| `=== Startup sequence started ===` | A run began. |
| `Watchdog running - ESC always stops AutoStart...` | Watchdog is up. ("Watchdog could not start" = Esc handled by AutoStart itself; still works unless it freezes.) |
| `Input lock ON` / `Input lock OFF.` | Mouse and keyboard pause on/off. |
| `Clicked Download Update` / `Update running` / `Update complete` | ProTee update handling. |
| `Note (not an error): the word 'update' is on screen...` | Information only, once per run: the line or lines that hold that word (6 at most), never the rest of the screen. |
| `Still waiting for ... GSPro's window: ... ProTee United VX: ... ProTee window: ...` | Nothing was written for 30 seconds: what the start is waiting for and what it can see right now (GSPro open and in front, behind another program, minimized or not open; what the ProTee United VX window says; where the ProTee window is). 10 such lines per start at most. |
| `GSPro's window was behind another program's window (name.exe) - brought it to the front (1 of 3).` | Section 2, step 8b. Also `was minimized`. With `, but it is still behind ...` at the end: that window stays on top of everything, so GSPro could not be put in front of it. |
| `ProTee says "This device is already connected" - clicked OK.` then `The launch monitor is connected (ProTee's own word) - closing the popup.` | ProTee's box after a TRY CONNECTION it did not need (section 2, step 11). With "the button's text was not read, so by its place under the message": the spot was worked out from the message. |
| `Settings panel not detected; nothing to close. (read N lines in the ProTee window, from 2% to 98% of its width)` | After a reconnect the Settings panel was not showing. The numbers say how much of the ProTee window was read; text that starts far from 0% or ends far from 100% means part of the window was not read. |
| `Clicked Play! (dialog control ...)` | Play clicked by asking Windows (best way). Other forms: `(whole-screen read)`, `(by position in the dialog ...)`. |
| `GSPro opened straight to its main menu (no configuration window)` | Newer GSPro; nothing to click for Play. |
| `Play diagnostic: ...` | 20 s in and Play not clicked yet: says what it found and did not find. |
| `Waiting for the ProTee United VX connector to say Connected ... It says: ...` | The Connected wait began, with what the window said. |
| `ProTee United VX now says: ...` | The window's text changed (logged up to 8 times). |
| `ProTee United VX says Connected after N s (read from ..., confirmed from ...)` | Connected, checked twice; GSPro clicks go ahead. "its status label" = asked of Windows; "a screen read of its window" / "the whole-screen read" = read off the screen. |
| `ProTee United VX read Connected once ... but not on the second look` | A single misread or flicker; still waiting. |
| `ProTee Labs shows its warning that GSPro's ProTee VX connector could not be found. ...` | AutoStart read ProTee's warning box during the Connected wait. A restart follows in 20 s unless it says Connected first. |
| `ProTee's connector warning has been up N s and ProTee United VX still does not say Connected ... Restart 1 of 2` | The restart brought forward by that warning. |
| `Restart 2 of 2, this time with a power-cycle of the launch monitor` | The full reset. Followed by `Restart: power-cycling the launch monitor with the Shelly plug while everything is closed.`, `Shelly off -> OK`, `Shelly on -> OK`. If the plug does not answer: `Restart: the Shelly plug can't be reached - going on with the restart without the power-cycle.` |
| `Clicked OK on ProTee's connector warning (ProTee United VX is Connected).` | Step 12b of section 2. With "the button's text was not read, so by its place under the warning": the text reader missed the two letters on the button, so the spot was worked out from the warning's text. |
| `GSPro has not opened 180 s after the start. Restart 1 of 2` | No GSPro window of any kind showed up; the restart ladder starts (section 2, step 8). After a restart: `GSPro did not come back within 180 s of the restart.` |
| `The launch monitor did not reconnect after 3 power-cycles. Restart 2 of 2, this time with a power-cycle ...` | The connection fix was used up; the full reset follows, then one more attempt. |
| `The start did not finish in 600 s. Restart 2 of 2 ...` | The overall timeout ran out before GSPro reached the range; the full reset follows. |
| `Clicked TRY CONNECTION (again, without another power-cycle)` | The second click of an attempt, 45 s after the first. |
| `The launch monitor was power-cycled N s ago in the restart - clicking TRY CONNECTION without another power-cycle first.` | The popup showed right after a full reset; the launch monitor is given the chance to finish starting before any new power cycle. |
| `GSPro is downloading an update - waiting for it. Nothing is restarted while it runs.` / `GSPro's update download is no longer showing after N s - carrying on.` | GSPro's launcher was downloading an update; all clocks were paused for that time (section 2, step 5b). |
| `The profile tab "John" was not found on the ProTee window in 45 s - finishing without it.` | Everything else was ready; the run finished without the tab click. Check the name in Setup. |
| `Watchdog: AutoStart had finished but did not close by itself - closed it.` | The run was complete (mouse, keyboard and banner already given back); only the program's own close was slow. Harmless. |
| `ProTee United VX did not say Connected within 120 s ... Restart 1 of 2` | The restart starts ("of 1" without a Shelly plug). Followed by `Restart: closing ...`, maybe `Restart: also ended N leftover program(s) from those folders: ...`, then `Restart: everything is closed - waiting 10 s before starting ProTee Labs again.` and `Restart: started ProTee Labs again (...)`. |
| `Restart: N other programs run from those folders (...) - left alone.` | More than 8 programs matched, so none were ended (the folder is shared with other software). |
| `Restart: could not close ... - it may be running as administrator.` | See section 12, "Administrator". |
| `Clicked PRACTICE at x,y` / `Clicked PRACTICE RANGE tile (...) at x,y` | Menu clicks. |
| `On the GSPro main menu but the PRACTICE tile was not located. GSPro text read as: ...` | It saw the menu but not the tile word; the text it read follows. |
| `On practice-range screen but tile not located. GSPro text read as: ...` | Same for the range tile. |
| `NOTE: ... was not readable inside the GSPro window itself, but the whole-screen read found it.` | Windows reported the GSPro window in the wrong place; usually screens with different scaling. Clicks still work. |
| `GSPro main menu reached - stopping here (Stop at main menu is on).` | Stop-at-menu mode. |
| `--- Connection fix attempt N of 3 ---`, `Shelly off -> OK (200)`, `Clicked TRY CONNECTION`, `Status reached FINDING BALL / READY FOR SHOT.`, `Clicked popup CLOSE` | The connection fix. |
| `Clicked Settings X at x,y (X found in the top-right corner, 17x17 px, click 1 of 3).` then `Settings panel closed.` | ProTee's Settings panel was closed with its X, and a second read confirmed it. The size shows how big the X is on that screen. |
| `Settings panel still open after 3 clicks on its X.` | Three checked clicks did not close it; see section 12, "ProTee's Settings panel stays open". |
| `Could not find the Settings X (...)` | No X shape in the top-right corner of the ProTee window; the reason follows. |
| `The Settings X spot x,y is not on the ProTee window - not clicking.` | Another window covers that corner; nothing was clicked. |
| `ProTee's Settings panel is open while the launch monitor is ready - closing it (1 of 2).` | Step 12 of section 2: a Settings panel left open is being closed before finishing. |
| `Shelly off -> FAILED (...)` | The plug did not answer; the reason follows (a Windows error number, or `HTTP 401` when the plug wants a password). Followed by `Shelly OFF failed - cannot reach plug. Clicking TRY CONNECTION without a power-cycle.` |
| `Not connected, and the Shelly plug can't be reached to power-cycle it - stopping.` | The plug could not be reached and TRY CONNECTION alone did not reconnect, before or after the restart. |
| `No Shelly configured - clicking TRY CONNECTION (no power-cycle).` / `Not connected and no Shelly to power-cycle - stopping quietly.` | The fix without a plug. |
| `The connection popup is up but the status already reads FINDING BALL / READY FOR SHOT - closing it, no power-cycle.` | ProTee had reconnected by itself; only the popup and the Settings panel are closed. |
| `Clicked profile tab: John` | Player tab clicked. |
| `Final: focused GSPro, parked cursor ..., pressed A to reset aim.` | Range finish. (`Final: stopped at the GSPro main menu ...` in stop-at-menu mode.) |
| `=== Sequence complete ===` | Done; AutoStart closed. |
| `ALERT: ...` | A failure; see the table in section 7. |
| `Overall timeout reached.` | The 600 s ran out. Followed by the full reset (if GSPro had not reached the range and a restart is left) or the alert. |
| `ESC pressed - ...` / `Ctrl+Shift+D pressed - ...` | Stopped by a person. |
| `Watchdog: AutoStart stopped responding for 30 seconds - closed it ...` | AutoStart froze; the watchdog closed it. |
| `Launch cancelled by user at countdown.` | Cancelled at the countdown. |
| `=== Test Screen Read ===` | A Test Screen Read report (the full version of what the Setup box showed). |
| `Banner capture-exclusion unavailable ...` | Older Windows; the banner is lifted out of the way for each read instead. Harmless. |
| `OCR skipped a capture too large ...` / `OCR async error ...` | The Windows text reader could not read one picture (very large screens). |

---

## 12. Fixing problems

Always ask for the log first (section 11). Then:

**Nothing happens when the PC starts (no countdown).**
Check the Startup folder (`shell:startup`) has the ProTee AutoStart shortcut and it is enabled in Task Manager >
Startup apps. Check the PC actually signs in to that Windows user by itself. On a Bay Launcher bay, the card starts
AutoStart, not Windows (section 4.8). If the Setup window opens instead of the countdown, settings were never
saved: fill it in and click **Save**.

**The banner sits on "Getting the bay ready" and GSPro never opens.**
After 3 minutes without any GSPro window AutoStart restarts the golf software by itself (section 2, step 8), and
if that does not bring GSPro either, once more with a power cycle; then it alerts. If this happens at every start:
AutoStart does not start ProTee Labs or GSPro at the beginning. Make ProTee Labs start with Windows (section 4.6)
or from the launcher's card (section 4.8), and check ProTee Labs opens GSPro by itself. If it happens now and
then, send the log: the failure report shows what was on the screen.

**It waits on "Waiting for the launch monitor to connect".**
Look at the ProTee United VX window: does it really say Connected? If yes but AutoStart keeps waiting, run **Test
Screen Read** while it says Connected and read the PROTEE UNITED VX WINDOW part: "counts as Connected" should be YES.
If the bay has no ProTee United VX window at all, untick **Wait for the ProTee United VX window to say Connected**.
If the launch monitor really is slow to connect, raise **Wait for Connected** (for example 180).

**It restarted the golf software.**
That is the Connected wait working: the window did not say Connected within the time, or ProTee showed its
"connector could not be found" warning, or GSPro did not open, or the launch monitor would not reconnect. The log
line just before `Restart: closing ...` says which. The first restart only closes and reopens the programs; the
full reset (with a Shelly plug) also power-cycles the launch monitor. If it happens often, the
connection itself needs looking at: internet on the sim PC and the GSPro license (that is what ProTee's warning
points to), the launch monitor's power, cable or network, and ProTee Labs.

**ProTee shows "GSPro's ProTee VX connector could not be found".**
ProTee Labs did not find GSPro's ProTee United VX window in time. AutoStart handles it by itself: 20 seconds after
it reads that warning it restarts the golf software (if it still does not say Connected), and it clicks the
warning's OK once the window does say Connected. If the warning comes back after the restarts, check what the
warning itself says: the sim PC's internet connection, and that the GSPro license is set for the ProTee VX
connector.

**Play is not clicked (older GSPro).**
Read the `Play diagnostic` lines in the log: whether the Configuration window was found, and what controls Windows
reports. Note that Play also waits for Connected if the ProTee United VX window is already open. After 25 s it
clicks Play by position as a last resort.

**PRACTICE or PRACTICE RANGE is not clicked.**
The log line "...not located. GSPro text read as:" shows what the text reader saw. Run **Test Screen Read** while
that GSPro screen shows: TARGETS and "PRACTICE tile the sequence clicks" / "PRACTICE RANGE tile the sequence
clicks" show what it would click. If GSPro changed its menu words, the code needs a small update (section 15).

**Clicks land in the wrong place, or it misses buttons.**
Raise **Pre-click pause (ms)** (for example 1500). GSPro at the screen's full size also helps. Check the version
first: the run's header in the log should start `AutoStart 2.3.3` or later.

**The screens use different scale settings or resolutions.**
From 2.3.3 that needs nothing: every screen may have its own scale (Settings > System > Display > Scale) and its
own resolution. Check the run's header in the log: each screen should show its real resolution and its scale, and
the line should end "positions are real pixels on every screen". On 2.3.2 and older, screens with different
scale settings made AutoStart read only part of a window on the other screen: the Settings X was not clicked
after a reconnect (log: `Settings panel not detected; nothing to close.`), or the FINDING BALL status was never
seen and TRY CONNECTION was clicked again. Update to 2.3.3; nothing has to be changed in Windows.

**GSPro is open but stays behind another window (a launcher's "Opening..." screen, for example).**
From 2.3.3 AutoStart brings GSPro to the front by itself after 5 seconds (section 2, step 8b); the log line is
`GSPro's window was behind another program's window (...) - brought it to the front`. If the line ends "but it is
still behind", that other window is set to stay on top of everything: close it or switch that setting off in
that program.

**ProTee shows "This device is already connected."**
From 2.3.3 AutoStart clicks its OK and carries on (section 2, step 11). It means TRY CONNECTION was clicked while
the launch monitor was connected already; if it shows at every start, send the log.

**It never finishes (the range is open, but it waits and then times out).**
The last step needs ProTee's status, **FINDING BALL** or **READY FOR SHOT**, to be visible on a screen. If the
ProTee Labs window is hidden behind GSPro or minimised, AutoStart cannot see it. Keep the ProTee Labs window
visible on a screen (for example a second screen), or check the **ProTee window title** setting is `ProTee`. If a
**Profile / player tab** is set, its words must match the tab exactly as shown; Test Screen Read shows whether
`[profile] John: FOUND`.

**ProTee's Settings panel stays open after a reconnect.**
Read the log lines from `Clicked popup CLOSE` on. `Settings panel closed.` means it was closed (if it shows again,
ProTee opened it again). `Could not find the Settings X` means no X shape was seen in the top-right corner of the
ProTee window: check the **ProTee window title** setting is `ProTee`, that ProTee Labs is full screen (its own
Settings > General > FULL-SCREEN), and that nothing covers its top-right corner. `not on the ProTee window` means
another window covers that corner. `still open after 3 clicks` means the clicks did not close it: raise **Pre-click
pause (ms)** (for example 1500). A screenshot of the ProTee screen with the panel open, plus the log lines, is what
a developer needs if none of that helps.

**The player tab is not clicked.**
The name must match the tab's text (capital letters do not matter). Test Screen Read lists it under TARGETS.

**"Shelly plug unreachable".**
Check the IP (it may have changed; give it a fixed address in the router), that the plug is on, that
`http://<IP>/shelly` opens in a browser on the sim PC, and that the plug has no login password. Then **Test
Power-Cycle**.

**It stops quietly after the connection popup.**
No Shelly IP is set, and TRY CONNECTION did not reconnect, also not after one restart of the golf software. That
is by design. A Shelly plug (section 6) lets it
power cycle the VX and retry.

**A ProTee update stalls / "Update may be waiting on a Windows permission box".**
Windows permission boxes (the dimmed screen asking "Do you want to allow this app to make changes?") cannot be
clicked by any program. Someone has to click **Yes** on the sim PC. AutoStart keeps waiting up to 12 minutes and
carries on after.

**Administrator.**
If ProTee Labs or GSPro runs as administrator ("Run this program as an administrator" ticked in the program's
Properties > Compatibility, or started by a task with highest privileges), Windows does not let a normal program
click into their windows or close them. AutoStart's clicks into them can silently do nothing, and its restart
fails with "could not close ProTee Labs". Untick that option so all of them run as the normal user.

**"Windows OCR could not start. An English language pack may be missing."**
The Windows text reader needs a language that supports it in the user's language list. Settings > Time &
language > Language & region > **Add a language** > **English (United States)**, then sign out and in.

**Windows blocks the program** (SmartScreen with no "Run anyway", Smart App Control, or antivirus).
The program is not code-signed. Options: on the blue SmartScreen box, **More info** > **Run anyway**; if the file was
quarantined, right-click it > Properties > tick **Unblock** > OK; or run the script version with AutoHotkey (section
4.9), which the person can read line by line. Do not switch off the PC's protection to get around it.

**The banner is on the wrong screen or in the way.**
Set **Banner display monitor** to `Auto`. If GSPro is not on screen within 8 seconds of the start, the banner goes
on the main screen. `Off` leaves only a slim status strip.

**Esc does something unexpected in GSPro while it runs.**
During the run, Esc stops AutoStart (section 9). Do not press Esc until the banner has gone.

**Two ProTeeAutoStart entries in Task Manager.**
The watchdog (section 9). Both close by themselves.

---

## 13. Common questions

- **Does it need internet?** No. It needs the local network only for a Shelly plug, and internet only for an
  alert webhook.
- **Does it change GSPro or ProTee settings?** No. It only clicks through start screens and the connection popup.
- **Does it touch the launch monitor?** Only its power, through the Shelly plug: when ProTee shows its connection
  popup, and in the full reset (a plain restart does not touch it).
- **What does it save on my PC, and does it send anything?** A text log, and when a start fails a few small
  pictures of the golf software's screens, both in `Documents\BA Custom Products\ProTee Auto-Start`. The log is
  kept to about 4 MB, the pictures to the newest 12 and 30 days, and the pictures can be switched off (section
  11). Nothing is sent anywhere.
- **Will it close my other programs?** No (section 9, "What it closes").
- **Can it start ProTee Labs for me at boot?** Not as its normal job; use the Startup folder or a launcher. It
  only starts ProTee Labs in a restart (also when GSPro has not shown up for 3 minutes).
- **Does it work with other launch monitors (not ProTee VX)?** Not as it is (section 1). For other launch monitors,
  BA Bay Launcher (free) has its own start-up checks: https://github.com/DiyGolfGuy/BayLauncher
- **Does it work with GSPro's new (November 2026) menu?** Yes, and with the older menu, and with GSPro versions that
  have no Configuration window.
- **Do my screens need the same scale setting or resolution?** No. Each screen can have its own Windows scale
  setting and resolution (section 2, step 4b).
- **Can it run on a PC with one screen?** Yes, as long as the ProTee Labs status (FINDING BALL / READY FOR SHOT) is
  visible somewhere on the screen at the end (section 12, "It never finishes").
- **How do I say thanks?** Only if the person asks: it is free; BA Custom Products sells golf sim control boxes and
  more at https://www.bacustomproducts.com, and there is a "Buy Bruce a coffee" page at
  https://www.bacustomproducts.com/coffee (a thank-you to BA Custom Products LLC; not a donation, and it unlocks
  nothing).
- **Where do I report a problem?** The **Issues** tab on the GitHub page, with the log lines of the run.

---

## 14. Code map

Everything is in one file, `ProTeeAutoStart.ahk` (AutoHotkey v1.1, about 3,900 lines). Raw link:
https://raw.githubusercontent.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/main/ProTeeAutoStart.ahk. If the whole
file is too long to read at once, search it for the name of the function below. Sections are marked in the file
with `; ====` banner comments.

**How AutoHotkey v1 reads here:** `Name(params) { ... }` is a function. `Name:` up to `return` is a label (used for
buttons and hotkeys, run with `Gosub`). `global` makes a variable shared. `:=` assigns, `.=` appends, `InStr(a, b)`
means "a contains b". `ExitApp` ends the program (and with it the banner, the hotkeys and the input pause); a run ends through `Quit()`, which gives the mouse and keyboard back first.

| Part | Functions and labels | What it does |
|---|---|---|
| Header | (comments at the top) | The sequence in short, launch model, file locations. `;@Ahk2Exe-` lines set the compiled program's icon and version. |
| Settings defaults | `global ShellyIP := ""` ... `ConnectRestarts := 1` | The default for every setting (overwritten by `LoadSettings`). |
| Start-up | the lines after the globals | `/watchdog` -> `RunWatchdog`; `EnforceSingleInstance`; `LoadSettings`; `InstallAssets`; then `/setup`, `/run`, first run, or the countdown. |
| Kill keys | `KillCombo`, `KillNow` | Ctrl+Shift+D, and Esc when the watchdog could not start. |
| Countdown | `ShowLaunchCountdown`, `CDTick`, `CDRun`, `CDSetup`, `CDCancel` | The 5-second window. |
| Banner | `InstallAssets`, `MaybeShowBanner`, `MonitorByIndex`, `ShowBannerOn`, `SetBannerStatus`, `BannerLayout`, `TextWidth`, `BannerDots` | Picks the screen, draws the banner, the status line and dots. |
| Main loop | `RunSequence`, `ResetSequenceState`, `NextRestart`, `Quit` | The whole run (section 2), one pass per screen read. `NextRestart` is the restart ladder every failure shares (the next step, or straight to the full reset). `Quit` ends every run: mouse and keyboard back, banner gone, then close. |
| Connected wait | `ConnectorReady`, `ConnectorDesc`, `ConnectorStatus`, `ConnectorLabel`, `ConnectorScreenRead`, `ConnectorRowRead`, `LooksConnected`, `EditDistance`, `WindowResponds` | Reads the ProTee United VX window three ways, checks twice, starts the restarts (`ConnRestartsAllowed` = plain restarts plus the one with a power cycle), and brings a restart forward when `IsConnectorWarning` sees ProTee's warning. |
| Restart | `RestartSimApps`, `CloseSimApps`, `CloseLeftovers`, `AddSimDir`, `InSimDir`, `AllPids`, `SimAppsAlive`, `SimApps`, `SimRole`, `NeverClose`, `ProcessPathOf`, `RememberProTeePath`, `SavedPath`, `LaunchProgram` | Finds GSPro / ProTee United VX / ProTee Labs by window title, closes them and their leftovers, power-cycles the launch monitor when asked to (`RestartSimApps(true)`, the second restart), waits `RestartSettleSec`, starts ProTee Labs. `SimRole` holds the title rules, `NeverClose` the never-close list, `AddSimDir` the folder safety rules. |
| Watchdog | `StartWatchdog`, `RunWatchdog`, `WdEsc`, `WdCombo`, `EnforceSingleInstance` | The second copy that owns Esc and closes a frozen AutoStart (after 5 s when the run had already finished). |
| Mouse/keyboard pause | `LockInput`, `LockSwallow` | Swallows physical keys (all but Esc) and buttons; `BlockInput MouseMove`. |
| ProTee update | `WaitOutUpdate` | Waits out an update, 90 s permission-box alert, 12 min limit. |
| GSPro update | `GSProUpdating` (used in `RunSequence`) | Recognises GSPro's launcher downloading an update; the loop pauses every clock while it shows. |
| Connection fix | `DoConnectionFix`, `ClickTryConnection`, `WaitForConnect`, `FinishConnect` | Shelly power cycle, TRY CONNECTION (twice per attempt), the popup's CLOSE; the full reset when the attempts are used up. |
| Connector warning | `IsConnectorWarning`, `FindWarningOk` | Recognises ProTee's "connector could not be found" box and finds its OK button. |
| Already connected | `IsAlreadyConnected`, `FindAlreadyOk`, `AcceptAlreadyConnected` | Recognises ProTee's "This device is already connected." box, clicks its OK and counts the launch monitor as connected (used in `DoConnectionFix`, `WaitForConnect`, `FinishConnect` and step 2a of `RunSequence`). |
| Real pixels | `UseRealPixels`, `ScreenScalePct`, `ScreensLine` | `UseRealPixels` asks Windows for per-monitor DPI awareness (`SetThreadDpiAwarenessContext`, -3) so positions are real pixels on every screen; it is called at the start and again in every function that reads or uses a position, because Windows can drop the setting for a moment. The other two write each screen's scale into the log. |
| GSPro out of sight | `GSProCover`, `UncoverGSPro` | Says whether GSPro's main window is minimized or behind other programs' windows (9 spots), and brings it to the front (section 2, step 8b). |
| Waiting note | `WaitingNote`, `LinesWith`, `ReadSpan` | The "Still waiting for ..." line after 30 quiet seconds; only the lines holding a word, for the update note; how much of the ProTee window a read covered. |
| Settings X | `CloseSettingsPage`, `LocateSettingsX`, `FindXGlyph`, `XLit`, `CapturePixels`, `PointIsProTee`, `ComputeXPos`, `SeesGlyph`, `PixelColor`, `Lum` | Closes ProTee's Settings panel: `FindXGlyph` searches the top-right corner for an X shape, `PointIsProTee` checks the window under it, `CloseSettingsPage` clicks and reads again (3 tries). `ComputeXPos` + `SeesGlyph` are the old fixed spot, used only if the search finds nothing. |
| Finish | `FinishUp`, `MenuClickArea`, `MenuIdleClickPoint` | The final click, mouse park and A press; the empty-spot click in stop-at-menu mode. |
| Screen fingerprints | `IsGSProConfig`, `IsGSProMenu`, `IsPracticeRangeScreen`, `IsTroubleshootPopup`, `StatusGood`, `IsSettingsPanel` | Which words prove which screen is showing (table below). |
| Reading the screen | `WinRectByTitle`, `ScanWin`, `ScanScreen`, `ScanProTee`, `FindProTeeWindow`, `GSProWindowOpen`, `MonitorOf`, `OcrRegion` | Window positions by title; text reading of a window, a rectangle or all screens. |
| Finding and clicking | `FindLine`, `FindLineExact`, `NormWord`, `WordBox`, `FindPlay`, `FindPlayControl`, `FindPracticeTile`, `FindPracticeRangeTile`, `FindCloseButton`, `FindTab`, `ClickLineObj`, `ClickAt` | Locating each button's words; `ClickAt` moves, waits `ClickDelayMs`, clicks. |
| Diagnostics | `DumpControls`, `ConnectorLabelList`, `RowReadDesc`, `LogFallback` | Text for the log and Test Screen Read. |
| Shelly | `PowerCycleShelly`, `ShellyUnreachableAlert`, `ShellySet`, `ShellyUrl`, `DetectShellyGen`, `HttpGet` | Plug on/off over the local network. |
| Alert and log | `Alert`, `Log`, `UriEncode`, `RotateLog` | Notification, webhook call, log line, the 2 MB log turnover. |
| Failure report | `FailureReport`, `WatchdogReport`, `RunHeader`, `SettingsLine`, `ReportScreens`, `ScreenNumberAt`, `SaveScreenPicture`, `PruneFailurePictures`, `YN` | The report block in the log and the screen pictures (section 11). `Alert` calls it; so do the quiet stops, the Settings-X failures and the watchdog. |
| Setup window | `ShowGUI`, `BtnSave`, `BtnTestShelly`, `BtnTestRead`, `BtnStartNow`, `MainGuiClose` | The Setup window and its buttons. |
| Settings file | `LoadSettings`, `WriteAllSettings` | Reads and writes `settings.ini` (section 5). |
| Windows text reader | `HBitmapFromScreen`, `HBitmapFromScreenScaled`, `HBitmapToRandomAccessStream`, `ocr_words`, `HStringText`, `CreateClass`, `WaitForAsync`, cleanup helpers | Screen capture and Windows.Media.Ocr, returning each line and word with its screen position. |

**The words it looks for** (all compared in small letters):

| Screen or button | Recognised by | Function |
|---|---|---|
| ProTee update | a line containing `download update` | `RunSequence` |
| GSPro downloading its own update | `do not close`, `downloading update`, `starting download`, `grabbing version`, or `downloading` followed by a number and `%` (not `looking for updates` / `checking for updates`) | `GSProUpdating` |
| GSPro Configuration window | window title contains `gspro configuration`; text has `play` and one of `quit`, `resolution`, `graphics` | `IsGSProConfig` |
| Play! button | a Windows button whose text contains `play` (8 letters or fewer, not "display" or "player"); else a line `play!` or `play`; else 70% across / 93% down after 25 s | `FindPlayControl`, `FindPlay` |
| GSPro main menu | window titled `GSPro` (not Configuration); text has `practice` and one of `local match`, `challenges`, `online match` | `IsGSProMenu` |
| PRACTICE tile | a line that is exactly `practice`; else the lowest word `practice` not followed by `range` and not after `course` | `FindPracticeTile` |
| Practice screen | `on course`, `endless bucket`, `head to the range`, `additional ranges`, or `practice` + `range` | `IsPracticeRangeScreen` |
| PRACTICE RANGE tile | the words `gspro practice`; else the lowest line with `range` that is not `on course` or `additional` | `FindPracticeRangeTile` |
| ProTee United VX window | window title contains `protee united` | `ConnectorStatus` |
| Connected | status label starting `connected` (not `waiting for`, `to connect`, `connecting`, `disconnected`, `not connected`); or on screen, `connected` between `launch advanced` and `clear settings`, one letter of slack, not after `not` | `ConnectorLabel`, `ConnectorRowRead`, `LooksConnected` |
| Connection popup | `failed to connect` or `connection troubleshooting` | `IsTroubleshootPopup` |
| TRY CONNECTION | a line containing `try connection` (or `try conn`) | `ClickTryConnection` |
| ProTee's connector warning | `connector could not be found`; or `could not be found` together with `gspro connector` | `IsConnectorWarning` |
| "Already connected" box | `already connected` | `IsAlreadyConnected` |
| That box's OK | a line that is exactly `ok` under the message; if it was not read, the spot centred under the message, 3.3 text lines down | `FindAlreadyOk` |
| The warning's OK | a line that is exactly `ok`, below the warning's first line and under it; if the button's text was not read, the spot centred under the warning, 8.7 text lines below its first line | `FindWarningOk` |
| Popup CLOSE | a line that is exactly `close` | `FindCloseButton` |
| ProTee Settings panel | `settings` and one of `calibrate system`, `troubleshoot`, `game options`, `exit application`, `club bag`, `shot recording`, `physics`, `customize` (two of them for step 12 of section 2) | `IsSettingsPanel` |
| Settings X | not words: a bright, roughly square mark in the ProTee window's top-right corner whose two diagonals and centre are lit and whose side midpoints are dark | `FindXGlyph` |
| Ready (finish) | `finding ball` or `ready for shot` | `StatusGood` |
| Player tab | a line that is exactly the name; else a line containing it | `FindTab` |
| Windows it may close (restart only) | title contains `protee united`; title starts with `protee` (without `auto`); title `gspro` or `gspro configuration`, or starting `gspro` from a program named like gspro. Never chrome, msedge, firefox, opera, brave, iexplore, explorer, notepad, wordpad, code, autohotkey, proteeautostart or baremapper | `SimRole`, `NeverClose` |

---

## 15. Changing the code safely

When ProTee or GSPro changes a screen's words, AutoStart may stop recognising it. The fix is usually one line.

1. Run **Test Screen Read** while that screen shows. Under **ALL TEXT READ** is exactly what the text reader sees.
   Copy the new words.
2. Find the matching function in the table above. Example: a new ProTee connection popup that says "Unable to
   reach launch monitor". In `IsTroubleshootPopup`:
   ```autohotkey
   IsTroubleshootPopup(scan) {
       t := scan.lc
       return (InStr(t, "failed to connect") || InStr(t, "connection troubleshooting"))
   }
   ```
   add the new words, in small letters (the text is compared in small letters):
   ```autohotkey
       return (InStr(t, "failed to connect") || InStr(t, "connection troubleshooting")
            || InStr(t, "unable to reach launch monitor"))
   ```
   Keep the old words, so older versions still work. Pick words that only appear on that screen.
3. Test with the script: install AutoHotkey v1.1, close the installed AutoStart, double-click the changed
   `ProTeeAutoStart.ahk`, use **Test Screen Read** and **Start Sequence Now**, and check the log.
4. Use it: either keep running the `.ahk` (shortcut in `shell:startup`, or a launcher pointing at AutoHotkey with
   the script and `/run`), or compile it (section 4.9) and replace `ProTeeAutoStart.exe` in the install folder
   (close AutoStart first).

Rules that keep it safe:

- Change one thing at a time, and test before the next.
- Never make it click the ProTee United VX window; reading it is enough.
- Keep every way out working: `ExitApp` on each failure path, Esc (watchdog), Ctrl+Shift+D.
- A click should always be checked first: the right window (by title) or the right screen (by its words).
- Anything that waits must have a time limit.
- Compile with the **ANSI 32-bit** base and compression **None** (compressed programs are flagged by antivirus more
  often).
- Sharing a changed version? The MIT license allows it; keep the license file with it.

---

## 16. Files in this repository

| File | What it is |
|---|---|
| `ProTeeAutoStart.ahk` | The whole program (AutoHotkey v1.1 script). |
| `ProTeeAutoStart.ico` | The program icon (used when compiling). |
| `ba_logo_white.png`, `ba_logo_black.png`, `ba_qr.png` | Banner and Setup window pictures, built into the compiled program (optional for the script). |
| `README.md` | The front page for people. |
| `ASK-AI.md` | This guide. |
| `LICENSE` | MIT license. |
| `.github/FUNDING.yml` | The links behind GitHub's Sponsor button. |

The installer and the compiled program are on the **Releases** page, not in the code.
