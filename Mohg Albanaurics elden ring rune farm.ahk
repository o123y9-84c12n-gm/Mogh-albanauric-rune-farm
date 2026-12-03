
#Requires AutoHotkey v2.0
#SingleInstance Force
#MaxThreadsPerHotkey 2

SendMode("Event")
SetKeyDelay(50, 50)
SetMouseDelay(50)

; =========================================
; MOHGWYN PALACE RUNE FARM
; =========================================

global running := false
global stopAfterCycle := false

; MOVEMENT TIMINGS (milliseconds)
global forward1 := 2670
global diagonal := 1000
global forward2 := 870

; ATTACK AND RETURN TIMINGS
global waveWait := 5200
global mapWait := 500
global selectWait := 500
global enterWait := 300
global travelWait := 4500

; CONTROLS
; F4 = START
; F3 = STOP AFTER CURRENT CYCLE
; F8 = EMERGENCY STOP
; F7 = EXIT SCRIPT

F4 Up::StartFarm()
F3 Up::StopFarm()
F8::EmergencyStop()
F7::ExitApp()


StartFarm() {
    global running, stopAfterCycle

    if running
        return

    running := true
    stopAfterCycle := false

    ToolTip("RUNE FARM STARTED")
    SetTimer(() => ToolTip(), -1500)
    SetTimer(FarmLoop, -1)
}


StopFarm() {
    global running, stopAfterCycle

    if running {
        stopAfterCycle := true
        ToolTip("STOPPING AFTER CURRENT CYCLE")
    }
}


EmergencyStop() {
    global running, stopAfterCycle

    running := false
    stopAfterCycle := false
    ReleaseInputs()

    ToolTip("EMERGENCY STOP")
    SetTimer(() => ToolTip(), -1500)
}


FarmLoop() {
    global running, stopAfterCycle
    global forward1, diagonal, forward2
    global waveWait, mapWait, selectWait
    global enterWait, travelWait

    try {
        while running {

            ; 1. FORWARD + SPRINT
            SendEvent("{Shift down}{w down}")

            if !WaitOrStop(forward1)
                break

            ; 2. FORWARD + LEFT + SPRINT
            SendEvent("{a down}")

            if !WaitOrStop(diagonal)
                break

            SendEvent("{a up}")

            ; 3. FORWARD + SPRINT (SHORTENED)
            if !WaitOrStop(forward2)
                break

            ; RELEASE MOVEMENT
            SendEvent("{w up}{Shift up}")

            if !WaitOrStop(250)
                break

            ; 4. WAVE OF GOLD - MOUSE BUTTON 4
            Click("X1")

            ; 5. WAIT FOR ATTACK
            if !WaitOrStop(waveWait)
                break

            ; 6. OPEN MAP
            SendEvent("{m}")

            if !WaitOrStop(mapWait)
                break

            ; 7. SELECT SITE OF GRACE
            SendEvent("{f}")

            if !WaitOrStop(selectWait)
                break

            ; 8. CONFIRM - ENTER TWICE
            SendEvent("{Enter}")

            if !WaitOrStop(enterWait)
                break

            SendEvent("{Enter}")

            ; 9. WAIT FOR FAST TRAVEL
            if !WaitOrStop(travelWait)
                break

            ; 10. CHECK STOP REQUEST
            if stopAfterCycle
                break
        }
    }
    finally {
        ReleaseInputs()

        running := false
        stopAfterCycle := false

        ToolTip("RUNE FARM STOPPED")
        SetTimer(() => ToolTip(), -1500)
    }
}


WaitOrStop(ms) {
    global running

    endTime := A_TickCount + ms

    while running && A_TickCount < endTime
        Sleep(10)

    return running
}


ReleaseInputs() {
    SendEvent("{w up}{a up}{Shift up}")
    SendEvent("{m up}{f up}{Enter up}{XButton1 up}")
}
