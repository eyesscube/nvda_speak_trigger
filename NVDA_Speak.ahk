#Requires AutoHotkey v2.0

NVDASpeak(phrase, callback, mode := "substring", cooldown := 800) {
    return NVDA.OnSpeak(phrase, callback, mode, cooldown)
}

class NVDA {
    static rules := []
    static pending := []
    static receiver := 0
    static busy := false
    static handler := 0
    static timer := 0
    static nextId := 0

    static Init() {
        if this.receiver
            return
        title := "NVDA Speak Trigger Receiver 7E21C9 v2"
        if DllCall("User32\FindWindowW", "Ptr", 0, "WStr", title, "Ptr")
            throw Error("Another NVDA speech receiver is running.")
        this.receiver := Gui(, title)
        this.handler := ObjBindMethod(this, "Receive")
        this.timer := ObjBindMethod(this, "Drain")
        OnMessage(0x004A, this.handler)
        this.receiver.Show("Hide")
        Persistent()
    }

    static Normalize(text) {
        return StrLower(Trim(RegExReplace(text, "\s+", " ")))
    }

    static OnSpeak(phrase, callback, mode := "substring", cooldown := 800) {
        phrase := this.Normalize(phrase)
        if phrase = "" || !HasMethod(callback, "Call")
            throw Error("A nonempty phrase and callable callback are required.")
        if mode != "substring" && mode != "exact"
            throw Error("Mode must be substring or exact.")
        if !IsNumber(cooldown) || cooldown < 0
            throw Error("Cooldown must be a nonnegative number (milliseconds).")
        this.Init()
        this.nextId += 1
        this.rules.Push({id: this.nextId, phrase: phrase, callback: callback,
            mode: mode, cooldown: cooldown, last: -1})
        return this.nextId
    }

    static OffSpeak(id) {
        for index, rule in this.rules {
            if rule.id = id {
                this.rules.RemoveAt(index)
                return true
            }
        }
        return false
    }

    static Receive(wParam, lParam, msg, hwnd) {
        if !this.receiver || hwnd != this.receiver.Hwnd || !lParam
            return
        if NumGet(lParam, 0, "UPtr") != 0x4E535432
            return 0
        size := NumGet(lParam, A_PtrSize, "UInt")
        ptr := NumGet(lParam, 2*A_PtrSize, "Ptr")
        if !ptr || size < 2 || size > 65536 || Mod(size, 2)
            return 0
        if NumGet(ptr, size-2, "UShort") != 0
            return 0
        if this.pending.Length >= 64
            return 0
        text := StrGet(ptr, size//2, "UTF-16")
        this.pending.Push({text: text, tick: DllCall("Kernel32\GetTickCount64", "UInt64")})
        SetTimer(this.timer, -1)
        return 1
    }

    static Drain() {
        if this.busy
            return
        this.busy := true
        try {
            while this.pending.Length {
                item := this.pending.RemoveAt(1)
                text := this.Normalize(item.text)
                for rule in this.rules.Clone() {
                    match := rule.mode = "exact" ? text == rule.phrase : InStr(text, rule.phrase, true)
                    if !match || (rule.last >= 0 && item.tick - rule.last < rule.cooldown)
                        continue
                    rule.last := item.tick
                    try {
                        rule.callback.Call()
                    } catch Error as err {
                        OutputDebug("NVDA Speak Trigger callback error: " err.Message)
                    }
                }
            }
        } finally {
            this.busy := false
            if this.pending.Length
                SetTimer(this.timer, -1)
        }
    }
}
