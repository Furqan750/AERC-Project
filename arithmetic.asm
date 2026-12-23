
; =========================================
; AERC - ARITHMETIC OPERATIONS
; =========================================

.data

statAvailableMsg BYTE "Available Ambulances: ",0
statBusyMsg BYTE "Busy Ambulances: ",0
statCompletedMsg BYTE "Completed Emergencies: ",0
statPendingMsg BYTE "Pending Emergencies: ",0
statAssignedMsg BYTE "Assigned Emergencies: ",0

availableCount DWORD 0
busyCount DWORD 0
completedCount DWORD 0
pendingCount DWORD 0
assignedCount DWORD 0

.code

; =========================================
; PROCEDURE 1: COUNT AMBULANCES
; =========================================

CountAmbulances PROC USES eax ecx esi

    mov availableCount, 0
    mov busyCount, 0

    mov esi, 0
    mov ecx, MAX_AMBULANCES

AmbulanceCountLoop:

    cmp ambulanceStatus[esi*4], 0
    je CountAvailable

    inc busyCount
    jmp NextAmbulance

CountAvailable:
    inc availableCount

NextAmbulance:
    inc esi
    loop AmbulanceCountLoop

    ret

CountAmbulances ENDP


; =========================================
; PROCEDURE 2: COUNT ACCIDENT STATUS
; =========================================

CountAccidentStatus PROC USES eax ecx esi

    mov completedCount, 0
    mov pendingCount, 0
    mov assignedCount, 0

    mov esi, 0
    mov ecx, accidentCount

    cmp ecx, 0
    je CountFinished

AccidentCountLoop:

    cmp accidentStatus[esi*4], 2
    je CountCompleted

    cmp accidentStatus[esi*4], 1
    je CountAssigned

    cmp accidentStatus[esi*4], 0
    je CountPending

    jmp NextAccident

CountCompleted:
    inc completedCount
    jmp NextAccident

CountAssigned:
    inc assignedCount
    jmp NextAccident

CountPending:
    inc pendingCount

NextAccident:
    inc esi
    loop AccidentCountLoop

CountFinished:
    ret

CountAccidentStatus ENDP


; =========================================
; PROCEDURE 3: DISPLAY STATISTICS
; =========================================

DisplayStatistics PROC USES eax edx

    call CountAmbulances
    call CountAccidentStatus

    mov edx, OFFSET statAvailableMsg
    call WriteString
    mov eax, availableCount
    call WriteDec
    call Crlf

    mov edx, OFFSET statBusyMsg
    call WriteString
    mov eax, busyCount
    call WriteDec
    call Crlf

    mov edx, OFFSET statPendingMsg
    call WriteString
    mov eax, pendingCount
    call WriteDec
    call Crlf

    mov edx, OFFSET statAssignedMsg
    call WriteString
    mov eax, assignedCount
    call WriteDec
    call Crlf

    mov edx, OFFSET statCompletedMsg
    call WriteString
    mov eax, completedCount
    call WriteDec
    call Crlf

    ret

DisplayStatistics ENDP
