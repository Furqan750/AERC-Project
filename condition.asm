
; =========================================
; AERC - CONDITIONAL STATEMENTS
; =========================================

.data

validSeverityMsg BYTE "Valid severity entered.",0
invalidSeverityMsg BYTE "Invalid severity! Enter 1, 2, or 3.",0

condCriticalMsg BYTE "CRITICAL EMERGENCY",0
condMediumMsg BYTE "MEDIUM EMERGENCY",0
condLowMsg BYTE "LOW SEVERITY EMERGENCY",0

condPendingMsg BYTE "Accident is Pending.",0
condAssignedMsg BYTE "Accident is Assigned.",0
condCompletedMsg BYTE "Accident is Completed.",0

.code

; =========================================
; PROCEDURE 1: Validate Severity
; =========================================


ValidateSeverity PROC USES edx

    ; Default: invalid
    mov foundFlag, 0

    cmp inputSeverity, 1
    jl InvalidSeverity

    cmp inputSeverity, 3
    jg InvalidSeverity

    ; Valid severity
    mov foundFlag, 1

    mov edx, OFFSET validSeverityMsg
    call WriteString
    call Crlf
    ret

InvalidSeverity:

    mov edx, OFFSET invalidSeverityMsg
    call WriteString
    call Crlf

    ret

ValidateSeverity ENDP

; =========================================
; PROCEDURE 2: Display Severity
; =========================================

DisplaySeverity PROC USES eax edx

    cmp inputSeverity, 3
    je ShowCritical

    cmp inputSeverity, 2
    je ShowMedium

    cmp inputSeverity, 1
    je ShowLow

    ret

ShowCritical:
    mov edx, OFFSET condCriticalMsg
    jmp PrintSeverity

ShowMedium:
    mov edx, OFFSET condMediumMsg
    jmp PrintSeverity

ShowLow:
    mov edx, OFFSET condLowMsg

PrintSeverity:
    call WriteString
    call Crlf

    ret

DisplaySeverity ENDP


; =========================================
; PROCEDURE 3: Display Accident Status
; =========================================

DisplayAccidentStatus PROC USES eax edx

    cmp eax, 0
    je ShowPending

    cmp eax, 1
    je ShowAssigned

    cmp eax, 2
    je ShowCompleted

    ret

ShowPending:
    mov edx, OFFSET condPendingMsg
    jmp PrintStatus

ShowAssigned:
    mov edx, OFFSET condAssignedMsg
    jmp PrintStatus

ShowCompleted:
    mov edx, OFFSET condCompletedMsg

PrintStatus:
    call WriteString
    call Crlf

    ret

DisplayAccidentStatus ENDP
