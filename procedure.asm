
; =========================================
; AERC - PROCEDURES
; =========================================

.data

procedureProjectTitle BYTE "ACCIDENT EMERGENCY RESPONSE COORDINATOR",0
pauseMsg BYTE "Press any key to continue...",0
countMsg BYTE "Total Registered Accidents: ",0

.code

; =========================================
; PROCEDURE 1: Display Project Title
; =========================================

DisplayProjectTitle PROC

    mov edx, OFFSET procedureProjectTitle
    call WriteString
    call Crlf

    ret

DisplayProjectTitle ENDP


; =========================================
; PROCEDURE 2: Pause Program
; =========================================

PauseProgram PROC

    call Crlf

    mov edx, OFFSET pauseMsg
    call WriteString

    call ReadChar
    call Crlf

    ret

PauseProgram ENDP


; =========================================
; PROCEDURE 3: Display Accident Count
; =========================================

DisplayAccidentCount PROC

    mov edx, OFFSET countMsg
    call WriteString

    mov eax, accidentCount
    call WriteDec

    call Crlf

    ret

DisplayAccidentCount ENDP
