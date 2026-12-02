# NVDA Speak Trigger

**Turn NVDA speech into AutoHotkey triggers. Install once, script your own actions.**

First public release · Package version 2.0.0 · NVDA 2024.2 or later (minimum API version) · AutoHotkey v2 · Windows

[English developer guide](docs/eng.md) | [Panduan pengembang Bahasa Indonesia](docs/id.md)

## What is this?

NVDA Speak Trigger is a local speech bridge for NVDA and AutoHotkey. It forwards prepared NVDA speech text to an AutoHotkey library, allowing developers to register phrases and execute their own callbacks.

**Important: this add-on is not a standalone end-user feature.** Installing it alone does not add sounds, hotkeys, speech commands, game assistance, or automatic actions. It is useful only if you write scripts that react to NVDA speech, or use a compatible AutoHotkey script (including a compiled EXE) supplied by another developer. Ordinary AHK scripts do not gain speech triggers automatically.

## Downloads

* [NVDA add-on](nvda_speak_trigger-2.0.0.nvda-addon) — install once in NVDA.
* [AutoHotkey library](NVDA_Speak.ahk) — include in your scripts.
* [Demo script](demo.ahk) — test the bridge with sample phrases.
* [English documentation](docs/eng.md) | [Dokumentasi Bahasa Indonesia](docs/id.md).

## Quick start

1. Download and install [nvda\_speak\_trigger-2.0.0.nvda-addon](nvda_speak_trigger-2.0.0.nvda-addon), then restart NVDA.
2. Install AutoHotkey v2 if you are running an uncompiled script.
3. Download [NVDA\_Speak.ahk](NVDA_Speak.ahk) and [demo.ahk](demo.ahk) into the same folder. Run the demo to test the bridge. For your own project, place the library beside `main.ahk` and exit the demo first.
4. Save and run the following script, then have NVDA read `welcome to the bedroom` in Notepad.

```autohotkey
#Requires AutoHotkey v2.0
#SingleInstance Force
#Include NVDA\_Speak.ahk

NVDASpeak("welcome to the bedroom", Bedroom)
NVDASpeak("game over", (\*) => SoundBeep(400, 300))

Bedroom() {
    SoundBeep 1000, 150
}
```

Add or change phrases in AHK, then reload the script. No NVDA restart is needed for rule changes.

## API at a glance

```autohotkey
id := NVDASpeak("bedroom", Bedroom, "substring", 800)
NVDA.OffSpeak(id)
```

Callbacks take no required arguments. Matching is case-insensitive, with normalized whitespace. `substring` is the default mode, `exact` is available, and cooldown is per registration in milliseconds. Use `0` to disable cooldown. Only one receiver can run at a time.

## For users of third-party scripts

Install the add-on and run the compatible script or EXE following its author's instructions. A compiled receiver does not require a separate AHK installation if correctly compiled. Use trusted scripts only.

## Privacy and limitations

Prepared speech text (not audio) is sent to a local receiver when available. It may include personal information. There is no receiver authentication, intentional speech-history storage, or network transmission in the supplied bridge. Secure mode disables the bridge. Delivery is best-effort, and separate speech calls are not combined. This is not confirmation that audio has actually been spoken.

## Release status

This is the first public release (package version `1.0.0`). NVDA 2024.2 is the minimum API target, and the manifest declares 2026.2 as its compatibility target. Windows runtime validation of this particular build and compiled receivers has not been independently completed. AutoHotkey v1 is not supported by this library.

Read the full developer guides for installation, API examples, compilation, debugging, protocol details, and limitations.

