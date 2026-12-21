# ProTee AutoStart

Hands-off startup for golf simulator bays. ProTee AutoStart watches the screen, clicks through the GSPro startup flow, and leaves the bay sitting at the practice range (or the GSPro main menu, if you prefer), ready for whoever walks in. No staff member has to log in, find the mouse, and start the sim every morning.

> **Free, and built by people who run golf sim bays.** If ProTee AutoStart saves you time, the best way to say thanks is to check out our **golf sim control boxes** and other simulator gear at **[bacustomproducts.com](https://www.bacustomproducts.com)**. Those sales are what keep tools like this free. You can also **[buy Bruce a coffee](https://www.bacustomproducts.com/coffee)**: a thank-you, not a donation, and it unlocks nothing.

## Ask your AI

Setting it up, or something isn't working? [ASK-AI.md](ASK-AI.md) explains the whole program to an AI assistant:
every setting, every step, every message in the log, and where each part lives in the code. Copy this into
ChatGPT, Claude or any AI chat, then ask your question:

```
Read this guide: https://raw.githubusercontent.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/main/ASK-AI.md
The program's code is here if you need it: https://raw.githubusercontent.com/DiyGolfGuy/Protee-VX-Gspro-Smart-Start-up/main/ProTeeAutoStart.ahk
Then help me with ProTee AutoStart (VX Smart Start-up) on my golf sim PC. Go one small step at a time, tell me
exactly where to click, and wait for me to say what I see before the next step.
```

From version 2.3.4 the **Get help from an AI chat** button in the Setup window copies that message for you, with your
version filled in. If your AI can't open links, attach `ASK-AI.md` instead: the installer puts a copy next to the
program, and the button offers to open that folder.

## What it does

When it runs, it works through the sequence on its own:

1. Clicks through the ProTee update prompt if one appears (clicks Download Update and waits for it to finish).
2. Clicks Play! on the GSPro Configuration window (newer GSPro versions that open straight to the menu skip this step).
3. Waits for the **ProTee United VX** window to say **Connected** before it clicks anything in GSPro. That first GSPro click is what drops the ProTee United VX window behind GSPro, where it stays open as usual, so the tool waits until the launch monitor is really linked up.
4. Selects PRACTICE, then opens the practice range. Works with both the older GSPro menu and the new November 2026 menu.
5. Optionally clicks your player tab in ProTee (for example, your name) if you set one.
6. Leaves GSPro focused at the range, parks the mouse out of the way in a corner, and resets the aim.

If the ProTee United VX window still says "Waiting for LM to connect" after 2 minutes, the tool closes GSPro, the ProTee United VX window and ProTee Labs (plus anything still running from their folders), waits 10 seconds so everything has fully let go, starts ProTee Labs again (ProTee Labs opens GSPro, just like when the PC boots), and runs the clicks once more. If it still doesn't connect and you have a Shelly smart plug set, it does the full reset: the same once more, this time also switching the launch monitor off and on while everything is closed. If that doesn't connect either, it stops and sends your alert so you know the bay needs a look.

The same recovery covers the other ways a start can go wrong. If no GSPro window shows up within 3 minutes, it restarts the golf software, then does the full reset. If the launch monitor won't reconnect after 3 power cycles, or the whole start runs out of time before GSPro reaches the range, it goes straight to the full reset. Only when that has failed too does it alert and stop. Once GSPro is on the range, running out of time no longer closes anything; only a launch monitor that won't reconnect still can. While GSPro's launcher is downloading a GSPro update, the tool only waits: every clock is paused, so an update is never cut short by a restart.

If ProTee Labs shows its warning "GSPro's ProTee VX connector could not be found", the tool doesn't wait out the 2 minutes: it restarts 20 seconds after the warning shows, unless the window says Connected first. Once it is Connected, it clicks OK on that warning if it is still showing.

If ProTee shows its "failed to connect" window, the tool power-cycles the launch monitor through a Shelly smart plug (if you have one; it skips the power cycle when ProTee has already reconnected by itself), clicks Try Connection, waits for FINDING BALL or READY FOR SHOT (clicking Try Connection a second time if the launch monitor needed longer to start), then closes the popup and ProTee's Settings panel with its small X in the top-right corner. It finds that X wherever it sits on your screen, checks the panel really closed, and clicks again if it didn't. A Settings panel that is still open once the launch monitor is ready is closed the same way before the tool finishes.

It reads the screen using the OCR built into Windows, so it clicks the words that are actually on screen rather than firing blind clicks at fixed coordinates. That makes it tolerant of differences in layout, resolution, display scaling and load timing from one machine to the next. Your screens don't need the same Windows scale setting or resolution: it works in real pixels on every screen.

If GSPro is open but ends up behind another program's window (a launcher's loading screen, for example) or minimized, the tool brings it to the front. If ProTee answers Try Connection with "This device is already connected", it clicks OK and carries on.

If a booking system's "bay reserved" screen (or any other program's full-screen, stay-on-top window) is over the golf software, the tool waits behind it: nothing is clicked, restarted or timed until that screen is gone, and the mouse and keyboard pause is lifted while it waits. When staff take the screen down, or the booking starts, the tool carries on where it was.

One screen, or two screens showing the same picture? GSPro then covers ProTee Labs, so the tool brings ProTee Labs in front for a moment to read it and puts GSPro back before it clicks anything in GSPro, and at the end.

While the sequence runs, a small BA Custom Products banner sits along the bottom edge of the GSPro screen. It shows what the tool is doing ("Getting the bay ready", "Waiting for the launch monitor to connect", "Restarting the golf software - one moment") and, when the mouse and keyboard are paused, says so, so nobody thinks the bay is broken. It stays clear of every button the tool needs to click and goes away as soon as the bay is ready.

## Requirements

- A Windows PC running your simulator (Windows 10 or 11).
- GSPro and ProTee Labs.
- Optional: a Shelly smart plug on the launch monitor's power, if you want automatic connection recovery.

You do **not** need AutoHotkey installed to run the compiled `.exe` — it's self-contained. If you'd rather run the script directly, see [Running the script](#running-the-script-instead-of-the-exe) below.

## Install

1. Download the latest installer, `ProTeeAutoStart-Setup-x.x.x.zip`, from the [Releases](../../releases) page.
2. Extract it and run the setup.
   - Starting it with Windows? Keep **Start automatically when you log in** ticked. That's the usual way to run it on a bay PC.
   - Starting it from a game launcher or kiosk instead? Untick it, and have your launcher run `ProTeeAutoStart.exe /run`.
3. Open **ProTee AutoStart Setup** from the Start Menu, fill in your settings, and click Save. (The very first time the program runs, Setup also opens on its own.)

Each release lists the SHA-256 of the download so you can verify it's genuine. Prefer no installer? `ProTeeAutoStart-x.x.x.zip` on the same page is the bare program. Extract it somewhere permanent, run it once to open Setup, then drop a shortcut into `shell:startup` (or point your launcher at it with `/run`).

## Everyday use

Started from Windows startup, it shows a short countdown and then runs. Press `S` during the countdown to open Setup, or `ESC` to cancel. Started with `/run`, it skips the countdown and runs straight away.

While the sequence is running:

- **`ESC` stops it at any time** — including while the mouse and keyboard are paused, and even if AutoStart itself has frozen.
- **`Ctrl+Shift+D` kills it instantly**, too.
- **Other programs' key combinations still work** when you list them in Setup (blank by default): with the mouse and keyboard paused, the tool passes those combinations on, so a bay screen's staff key keeps working.
- **If AutoStart ever stops responding for 30 seconds, it is closed automatically**, so a bay can never be left stuck. (Change the 30 with `FreezeKillSec` in `settings.ini`.)

`Ctrl+Alt+Del` always works as well.

## Settings

Everything is in the Setup window:

- **Shelly plug IP** — the IP of the smart plug powering your launch monitor. Used for automatic connection recovery. Leave it blank if you're not using that.
- **Profile / player tab** — the player tab the tool clicks in ProTee, for example your name. Leave it blank to skip that step.
- **ProTee window title** — optional. Helps the tool anchor to the ProTee tab/status window. The default works for a standard install.
- **Timing (seconds)**
  - *Plug OFF duration* — how long to cut power during a recovery.
  - *Wait after power ON* — pause after restoring power.
  - *Wait for reconnect* — how long to wait for the monitor to reconnect.
  - *Wait for Connected* — how long to wait for the ProTee United VX window to say Connected before restarting GSPro and ProTee Labs (default 120).
  - *Overall timeout* — when to give up on the whole sequence and alert.
  - *Pre-click pause (ms)* — delay after moving the cursor before clicking. Raise it on slower machines.
- **Alert webhook URL** — optional. If a start fails (it times out, the launch monitor never connects, the Shelly plug can't be reached, and so on), it calls this URL (for example a webhook service that passes the message on as a text) so you know a bay needs a look.
- **Banner display monitor** — which screen the banner sits on. `Auto` follows GSPro automatically and is right for almost everyone. You can also force a monitor number (`1`, `2`, ...), or set it to `Off`, which leaves out the advert and shows only a slim strip with the status message.
- **Wait for the ProTee United VX window to say Connected** — on by default. Nothing is clicked in GSPro until that window says Connected; if it doesn't within the *Wait for Connected* time, GSPro, that window and ProTee Labs are closed, ProTee Labs is started again, and the clicks run once more. This box is also the switch for every restart the tool can do. Untick it only if your setup doesn't use the ProTee United VX window.
- **If that doesn't fix it, close and reopen them once more with a power-cycle of the launch monitor** — on by default; it only does anything when a Shelly plug IP is set. This is the full reset, the last step before the tool gives up: it restarts once more and has the Shelly plug switch the launch monitor off and on while everything is closed.
- **Stop at the GSPro main menu** — tick this if you'd rather the bay finish on the GSPro main menu instead of going into the practice range. The tool still clicks Play and waits for the launch monitor to connect; then it clicks an empty spot on GSPro, to the right of the ProTee United VX window, so that window drops behind GSPro instead of sitting on top of the menu.
- **Pause the mouse and keyboard while it runs** — tick this so a player who walks up early can't click or type over the tool while it's working. It's a guide, not a lock: the tool's own clicks still go through, `ESC` and `Ctrl+Shift+D` still stop it, it needs no administrator rights, and the mouse and keyboard are given back before the tool closes, however the run ends.
- **Keys still let through to other programs** — key combinations the pause passes on to other programs, for example a bay screen's staff key. Blank by default (nothing gets through); type your own staff key there, and separate several with a comma. Keep that key to yourself: don't post it anywhere customers can read it.

There are test buttons next to the settings: Test Power-Cycle fires the Shelly once so you can confirm the wiring, Test Screen Read runs a single OCR pass and shows what the tool currently sees (including what the ProTee United VX window says, and which programs a restart would close and reopen), and Start Sequence Now runs the full sequence immediately without rebooting. **Get help from an AI chat** copies a message to paste into your AI chat (see [Ask your AI](#ask-your-ai)).

Settings and the activity log are saved in `Documents\BA Custom Products\ProTee Auto-Start\`. When a start fails, the log gets a full report (how far it got, which programs were open, what was on the golf software's screens) and a small picture of each of those screens is saved in the `failures` folder there, so a problem can be diagnosed from two files.

It is kept small and private: only the main screen and the screens the golf software is on are read and pictured, pictures are shrunk before saving, the newest 12 are kept and none older than 30 days, and the log turns over at 2 MB. Set `FailurePictures=0` under `[Recovery]` in `settings.ini` to save no pictures at all. Nothing is sent anywhere; it all stays on your PC unless you send it to someone.

## Running the script instead of the .exe

Some machines block unsigned `.exe` files. If yours does, you can run the AutoHotkey script directly:

1. Install [AutoHotkey v1.1](https://www.autohotkey.com/) (the classic v1 branch, not v2).
2. Download `ProTeeAutoStart.ahk` from this repository.
3. Double-click it to run, or put a shortcut to it in `shell:startup`.

The script behaves the same as the `.exe`. The image files in this repository (`ba_logo_white.png`, `ba_logo_black.png`, `ba_qr.png`) are optional — the script runs fine without them and simply shows text where the images would be.

## Compile it yourself (optional)

Prefer to build the `.exe` from source? Everything you need is in this repository:

1. Install [AutoHotkey v1.1](https://www.autohotkey.com/), which includes the Ahk2Exe compiler.
2. Put `ProTeeAutoStart.ahk`, `ProTeeAutoStart.ico`, and the three `.png` files in one folder.
3. Open Ahk2Exe, select the script, choose the **ANSI 32-bit** base file, leave compression **off**, and compile.

The icon, version info, and images are picked up automatically from directives inside the script, so your build runs exactly the same program as a release build. (Its SHA-256 won't match the release, because the compiler pads each build slightly differently.)

## A note on the SmartScreen warning

The `.exe` isn't code-signed yet, so Windows SmartScreen may show a blue "Windows protected your PC" box the first time you run it. That's normal for small unsigned tools. Click **More info**, then **Run anyway**. If Windows quarantined the file, right-click it, choose **Properties**, tick **Unblock**, and click OK.

## How it stays safe to leave running unattended

- Where a button belongs to Windows — like Play on the GSPro Configuration dialog — it asks Windows for that button's exact position rather than reading the screen. That makes it immune to display scaling, resolution, monitor count, and anything sitting on top of the window.
- Everywhere else it clicks specific on-screen words rather than blind coordinates.
- A small watchdog runs alongside it. `ESC` always stops the tool through the watchdog, even if the tool itself has frozen, and the watchdog closes the tool on its own if it stops responding.
- It reads the ProTee United VX status straight from Windows, so it works even with GSPro covering that window, and reads it off the screen as a backup. A screen read only counts "Connected" when it sits on that window's own button row, and every "Connected" is checked a second time before anything is clicked. It never clicks that window.
- If GSPro doesn't open, or doesn't come back within 3 minutes of a restart, it takes the next recovery step, and alerts when none is left, instead of keeping the bay paused.
- Once GSPro is on the practice range, a timeout never closes anything, so a bay that is already in use is left alone. Only ProTee's "failed to connect" window can still lead to a restart from there.
- A restart closes only GSPro, the ProTee United VX window and ProTee Labs, plus helpers still running from those programs' own folders (never Windows, a browser, Explorer, an AutoHotkey program or BA Remapper). It happens at most once per startup, plus once more with a power cycle when a Shelly plug is set.
- It only clicks ProTee's Settings X, or OK on one of ProTee's warning boxes, when the window under that spot is ProTee's own window.
- It only brings GSPro to the front once the ProTee United VX window says Connected, at most 3 times per startup.
- If no golf software is open when it stops (started at the desktop by mistake, for example), it keeps no picture and no screen text.
- An overall timeout stops it if something is wrong, and it can alert you over a webhook.
- While another program's full-screen, stay-on-top window covers the golf software (a "bay reserved" screen), it waits and does nothing, with no time limit, so it never restarts the golf software or power-cycles the launch monitor behind a screen that is up on purpose.
- The banner is pinned to the bottom strip, clear of every button it reads or clicks.

## About BA Custom Products

We build golf simulator hardware and software for facilities and home bays:

- **Control boxes** — physical button panels wired to drive your sim software, so players never need a keyboard.
- **Booking systems** — reservations and payments on your own branded site.
- **Automation tools** — like this one.

ProTee AutoStart is free. If it helps your bay, please take a look at what else we make:

**[www.bacustomproducts.com](https://www.bacustomproducts.com)**

Or say thanks with a coffee: **[Buy Bruce a coffee](https://www.bacustomproducts.com/coffee)**. It is a voluntary thank-you paid to BA Custom Products LLC, a business. It is not a donation, it is not tax-deductible, and it buys and unlocks nothing: ProTee AutoStart stays free either way.

## License

MIT — free to run, share, and adapt for your own facility. See [LICENSE](LICENSE).
