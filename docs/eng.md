# NVDA Speak Trigger — English developer guide

[Project overview](../README.md) | [Bahasa Indonesia](id.md)

First public release.

## 1\. Purpose and audience

This add-on is infrastructure, not a standalone feature. It does not provide automatic actions, sounds, keyboard shortcuts, game features, or new speech commands by itself. Use it when developing an AutoHotkey script that reacts to NVDA speech, or when a trusted third-party script explicitly requires this bridge. An arbitrary existing AHK script must be adapted by its developer before it can receive triggers.

NVDA forwards prepared speech text to a local receiver. The supplied AHK library matches phrases and calls your functions. All rules belong in your AHK project. Change phrases and actions in AHK, then reload your script.

## 2\. Requirements and files

* Windows, NVDA running, minimum NVDA 2024.2.
* AutoHotkey v2.0 for source scripts. AutoHotkey v1 is not supported.
* Ahk2Exe with a v2 base only if compiling a script.
* Python is not required.

The project files are:

```text
nvda\_speak\_trigger-1.0.0.nvda-addon
NVDA\_Speak.ahk
demo.ahk
README.md
docs/
    eng.md
    id.md
```

The `.nvda-addon` file is the installer. `NVDA\_Speak.ahk` is the reusable library. `demo.ahk` is an optional example for testing. The minimum NVDA version is 2024.2, and the declared compatibility target is 2026.2. This does not establish runtime testing across the entire range.

## 3\. Installation and first test

1. Download the `.nvda-addon` release package from the project publisher.
2. Start NVDA and open the package. Confirm installation and restart NVDA. If opening the file does nothing, use NVDA menu > Tools > Add-on Store > Install from external source (wording may vary).
3. Confirm the add-on is enabled. Stop any other active speech receiver.
4. Download the demo and library into the same folder, then run `demo.ahk` with AutoHotkey v2. Keep `NVDA\_Speak.ahk` in the same directory.
5. Open Notepad, type `welcome to the bedroom`, then read the current line using NVDA+Up Arrow (desktop layout) or NVDA+L (laptop layout). The expected action is a 1000 Hz beep for 150 ms.
6. Read `welcome to the kitchen` for a 1500 Hz beep. Read `game over` alone for a 400 Hz beep. Wait longer than the cooldown before repeating.
7. Exit the demo via its AutoHotkey tray menu before running your own script. A hidden receiver window is normal.

For third-party scripts: install the add-on once and run the compatible `.ahk` or `.exe` as instructed by its author. You do not need the demo running alongside it. A correctly compiled EXE embeds its included library. External assets may still be required.

## 4\. Create your own project

Place `NVDA\_Speak.ahk` and `main.ahk` in the same folder. Save this complete example as `main.ahk`:

```autohotkey
#Requires AutoHotkey v2.0
#SingleInstance Force
#Include NVDA\_Speak.ahk

NVDASpeak("welcome to the bedroom", Bedroom)
NVDASpeak("welcome to the kitchen", (\*) => SoundBeep(1500, 150))
NVDASpeak("game over", GameOver, "exact", 1000)

Bedroom() {
    SoundBeep 1000, 150
}

GameOver() {
    SoundBeep 400, 300
}
```

Run it with AHK v2. When you change a phrase or action, save and reload this script only. Do not run demo and main simultaneously. `NVDASpeak` registers a callback, rather than blocking until a phrase is heard or returning a Boolean match.

## 5\. Public API reference

### NVDASpeak

```autohotkey
id := NVDASpeak(phrase, callback, mode := "substring", cooldown := 800)
```

The above is a signature, not a line to paste verbatim. `phrase` is a nonempty string after normalization. `callback` is a callable accepting zero required arguments. `mode` must be `substring` or `exact`. `cooldown` is a nonnegative number in milliseconds. Invalid rules raise an Error. The result is a numeric registration ID unique within the running script. The first registration initializes the hidden receiver automatically and keeps the script persistent.

Use a function reference (`Bedroom`), not a function invocation (`Bedroom()`). The callback receives neither the speech text nor the ID. Use a closure or bound function if you need custom arguments.

### NVDA.OnSpeak

`NVDA.OnSpeak(phrase, callback, mode, cooldown)` is equivalent to `NVDASpeak` with the same defaults.

### NVDA.Init

`NVDA.Init()` explicitly initializes the receiver. Optional, since registration already calls it. A second receiver with the same window title raises an Error.

### NVDA.OffSpeak

`NVDA.OffSpeak(id)` removes a registration and returns true if found, false otherwise. It does not close the receiver or cancel a callback already running or selected in a current processing snapshot. Exit or reload the script to reset all registrations and pending data. There is no public pause, regex, raw-speech callback, or blocking wait API in this release.

## 6\. Matching and cooldown

Both modes lower-case and trim text, collapsing whitespace. Punctuation remains significant. `substring` matches anywhere, so `bed` also matches `bedroom` and `embedded`. It does not interpret meaning or word boundaries. `exact` compares the entire normalized speech sequence, not necessarily the visible sentence alone.

For target `welcome to the bedroom`, substring matches `Welcome to the bedroom!`, while exact does not match the exclamation mark. Both match uppercase text without the extra punctuation. NVDA may add role or status text, making exact matching less suitable.

The default 800 ms cooldown is per registration ID, based on receiver arrival time. A new match within that interval is ignored. Zero disables this suppression. Two registrations for the same phrase can both run. Multiple occurrences in one sequence yield at most one callback per rule. Separate speech sequences are not joined.

```autohotkey
NVDASpeak("bedroom", Bedroom, "substring", 2000)
NVDASpeak("game over", GameOver, "exact", 0)
```

## 7\. More coding recipes

These snippets assume the header and include from section 4. Add only the snippets you need and avoid conflicting names.

### Share one callback across phrases

```autohotkey
NVDASpeak("mission failed", Alert)
NVDASpeak("game over", Alert)
Alert() {
    SoundBeep 400, 250
}
```

### Pass custom arguments using Bind

```autohotkey
NVDASpeak("bedroom", PlayTone.Bind(1000))
NVDASpeak("kitchen", PlayTone.Bind(1500))
PlayTone(freq) {
    SoundBeep freq, 150
}
```

### Play a local WAV file

```autohotkey
NVDASpeak("bedroom", PlayBedroom)
PlayBedroom() {
    path := A\_ScriptDir "\\bedroom.wav"
    if FileExist(path)
        SoundPlay path
}
```

Keep the WAV beside the script or compiled EXE. It is not automatically embedded by #Include.

### Register and remove dynamically

```autohotkey
bedroomId := NVDASpeak("bedroom", (\*) => SoundBeep(1000, 150))
F6:: {
    global bedroomId
    NVDA.OffSpeak(bedroomId)
}
```

Pressing F6 removes the rule. Register again to enable it, retaining the new ID. Avoid repeated registrations unless multiple callbacks are intended.

### Add to an existing project

Add `#Include NVDA\_Speak.ahk` to your script, place registrations in startup code that actually executes, and retain your existing functions. Avoid naming your own class `NVDA` or function `NVDASpeak`. Avoid duplicate receivers. If your project already handles WM\_COPYDATA, coordinate handlers and verify window/message filtering. Keep actions short; long or blocking actions delay processing. A callback that produces the same NVDA speech can cause feedback loops, so use specific phrases and guard your own actions.

## 8\. Compile and distribute

Test the source script first. Open Ahk2Exe, select `main.ahk`, choose a v2 base and an output EXE, and compile. The included AHK library is incorporated during compilation. Stop the source script and run the EXE to repeat the same tests. Distribute the EXE, the `.nvda-addon` and necessary external assets. Users do not need Python or to edit the add-on. Compilation has not been independently runtime-tested for this build.

## 9\. Troubleshooting

* Installer does not open: use Add-on Store external installation, check the extension is `.nvda-addon` rather than `.nvda-addon.zip`, and verify the NVDA version.
* No beep: confirm NVDA restarted, the add-on is enabled, AHK v2 is running, and no other receiver is active. Test the demo with Notepad first.
* Another receiver is running: exit the previous script/EXE from the system tray before launching another.
* Wrong AHK version or include error: use v2 and keep the library beside the script, or fix the include path.
* Exact match fails: try substring; NVDA may append role names, punctuation or other text.
* Duplicate or missing triggers: inspect repeated rules and cooldown. Long callbacks, multiple speech calls, queue limits and delivery timeouts can cause missed events.
* EXE fails: verify compiler base, external assets, single receiver, and compatible Windows session and integrity levels. Do not elevate unnecessarily.
* NVDA logs: open NVDA menu > Tools > View log. Look for `NVDA Speak Trigger 1.0.0: speech bridge registered`, `speech callback failed`, or `delivery failed`. Registration only confirms the hook, not successful IPC. Missing receiver, timeout or full queue may silently drop messages. AHK callback errors are sent to OutputDebug, not a visible dialog. Review logs for sensitive data before sharing.

## 10\. Architecture and protocol (advanced)

The NVDA component registers `speech.extensions.pre\_speech`. It joins string elements in a single `speechSequence` with spaces, ignores non-string speech commands, trims text, replaces embedded NUL with spaces and encodes UTF-16LE with a terminating NUL. Empty or oversized payloads are discarded. A nonblocking Python queue feeds a daemon worker; no synchronous Windows send occurs inside the speech callback.

The worker locates the window by title `NVDA Speak Trigger Receiver 7E21C9 v2` using FindWindowW. It uses SendMessageTimeoutW with WM\_COPYDATA (`0x004A`), flags `0x0023`, nominal timeout 100 ms, and wParam 0. COPYDATASTRUCT contains dwData `0x4E535432`, cbData (bytes including terminator), and lpData pointing to the encoded payload. Maximum payload is 65536 bytes including terminator. The receiver validates window, magic, length, pointer and terminating NUL, copies text before returning, then schedules rule processing. It returns 1 for accepted packets and 0 for rejected packets. The sender does not act on the acknowledgement or retry. The marker is not authentication. Do not use PostMessage with WM\_COPYDATA pointers.

Python and AHK queues each hold up to 64 items. The library drains queued text via a timer, using a busy flag and a cloned rules array. Callbacks run sequentially within the drain; exceptions of type Error are caught and reported to OutputDebug. There is no delivery guarantee, public event history, or multi-receiver broadcast.

## 11\. Privacy, safety and limitations

The bridge forwards prepared text, not synthesized audio. Speech cancellation can occur after the hook. Braille-only output is not captured by this hook. Different calls are not combined. When a receiver is present, it can receive all forwarded speech text, not only the phrases it registered. This may include private messages, document contents and other sensitive information. There is no network transmission or intentional speech history in the supplied code, but a third-party receiver can process, store or transmit what it receives. Use trusted scripts only, stop receivers when not needed, and avoid sensitive actions based solely on untrusted speech. Secure mode disables the bridge. Windows session, desktop and UIPI restrictions apply.

## 12\. Release status and references

This is the first public release (package version 1.0.0). Windows runtime and compiled EXE compatibility for this build have not been independently verified. Test with the demo before integrating it into your project.

Technical reference links (for further reading):

* NVDA developer guide: https://api.nvaccess.org/releases/2024.2/documentation/developerGuide.html
* NVDA project: https://github.com/nvaccess/nvda
* AutoHotkey v2 OnMessage: https://www.autohotkey.com/docs/v2/lib/OnMessage.htm
* AutoHotkey v2 #Include: https://www.autohotkey.com/docs/v2/lib/\_Include.htm
* Microsoft WM\_COPYDATA: https://learn.microsoft.com/en-us/windows/win32/dataxchg/wm-copydata
* Microsoft SendMessageTimeoutW: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-sendmessagetimeoutw

