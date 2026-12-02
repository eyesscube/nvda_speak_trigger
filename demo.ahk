#Requires AutoHotkey v2.0
#SingleInstance Force
#Include NVDA_Speak.ahk

NVDASpeak("welcome to the bedroom", Bedroom)
NVDASpeak("welcome to the kitchen", (*) => SoundBeep(1500, 150))
NVDASpeak("game over", (*) => SoundBeep(400, 300), "exact", 1000)

Bedroom() {
    SoundBeep 1000, 150
}
