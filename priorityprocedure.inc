
; =========================================
; PRIORITY MANAGEMENT PROCEDURES
; =========================================

AssignPriorities PROC USES eax ebx esi

    mov esi, 0

AssignLoop:

    cmp esi, accidentCount
    jae AssignDone

    mov eax, accidentSev[esi*4]

    cmp eax, 3
    je SetCritical

    cmp eax, 2
    je SetMedium

    cmp eax, 1
    je SetLow

    mov priorityArray[esi], 3
    jmp StoreIndex

SetCritical:
    mov priorityArray[esi], 1
    jmp StoreIndex

SetMedium:
    mov priorityArray[esi], 2
    jmp StoreIndex

SetLow:
    mov priorityArray[esi], 3

StoreIndex:
    mov priorityOrder[esi*4], esi

    inc esi
    jmp AssignLoop

AssignDone:
    ret

AssignPriorities ENDP


; =========================================
; SORT BY PRIORITY
; =========================================

SortByPriority PROC USES eax ebx ecx edx esi edi

    cmp accidentCount, 1
    jbe SortDone

    mov esi, 0

OuterLoop:

    mov eax, accidentCount
    dec eax

    cmp esi, eax
    jae SortDone

    mov ecx, eax
    sub ecx, esi

    mov edi, 0

InnerLoop:

    cmp edi, ecx
    jae NextOuter

    mov ebx, priorityOrder[edi*4]
    mov edx, priorityOrder[edi*4+4]

    mov al, priorityArray[ebx]
    mov ah, priorityArray[edx]

    cmp al, ah
    jbe NoSwap

    mov priorityOrder[edi*4], edx
    mov priorityOrder[edi*4+4], ebx

NoSwap:
    inc edi
    jmp InnerLoop

NextOuter:
    inc esi
    jmp OuterLoop

SortDone:
    ret

SortByPriority ENDP


; =========================================
; DISPLAY WAITING LIST
; =========================================

DisplayWaitingList PROC USES eax ebx edx esi

    mov edx, OFFSET waitingMsg
    call WriteString

    mov esi, 0
    mov foundFlag, 0

DisplayLoop:

    cmp esi, accidentCount
    jae DisplayDone

    mov ebx, priorityOrder[esi*4]

    cmp accidentStatus[ebx*4], 0
    jne NextDisplay

    mov foundFlag, 1

    mov edx, OFFSET idMsg
    call WriteString

    mov eax, accidentIDs[ebx*4]
    call WriteDec

    mov edx, OFFSET severityMsg
    call WriteString

    mov eax, accidentSev[ebx*4]

    cmp eax, 3
    je ShowCritical

    cmp eax, 2
    je ShowMedium

    mov edx, OFFSET minorMsg
    jmp PrintSeverity

ShowCritical:
    mov edx, OFFSET criticalMsg
    jmp PrintSeverity

ShowMedium:
    mov edx, OFFSET moderateMsg

PrintSeverity:
    call WriteString

    mov edx, OFFSET priorityMsg
    call WriteString

    movzx eax, priorityArray[ebx]
    call WriteDec
    call Crlf

NextDisplay:
    inc esi
    jmp DisplayLoop

DisplayDone:

    cmp foundFlag, 1
    je WaitingExit

    mov edx, OFFSET noWaitingMsg
    call WriteString

WaitingExit:
    ret

DisplayWaitingList ENDP


; =========================================
; DISPLAY HIGHEST PRIORITY PENDING CASE
; =========================================

DisplayHighestPriority PROC USES eax ebx edx esi

    mov edx, OFFSET highestMsg
    call WriteString

    mov esi, 0

HighestLoop:

    cmp esi, accidentCount
    jae NoHighest

    mov ebx, priorityOrder[esi*4]

    cmp accidentStatus[ebx*4], 0
    je HighestFound

    inc esi
    jmp HighestLoop

HighestFound:

    mov edx, OFFSET idMsg
    call WriteString

    mov eax, accidentIDs[ebx*4]
    call WriteDec
    call Crlf

    ret

NoHighest:
    mov edx, OFFSET noWaitingMsg
    call WriteString

    ret

DisplayHighestPriority ENDP


; =========================================
; DISPLAY UNATTENDED CRITICAL CASES
; =========================================

DisplayUnattendedCritical PROC USES eax ebx edx esi

    mov edx, OFFSET unattendedMsg
    call WriteString

    mov esi, 0
    mov foundFlag, 0

UnattendedLoop:

    cmp esi, accidentCount
    jae UnattendedDone

    cmp accidentSev[esi*4], 3
    jne NextUnattended

    cmp accidentStatus[esi*4], 0
    jne NextUnattended

    mov foundFlag, 1

    mov edx, OFFSET idMsg
    call WriteString

    mov eax, accidentIDs[esi*4]
    call WriteDec
    call Crlf

NextUnattended:
    inc esi
    jmp UnattendedLoop

UnattendedDone:

    cmp foundFlag, 1
    je UnattendedExit

    mov edx, OFFSET noCriticalMsg
    call WriteString

UnattendedExit:
    ret

DisplayUnattendedCritical ENDP
