
; =========================================
; AERC - INPUT AND OUTPUT MODULE
; =========================================

.data

; Input messages
ioInputMsg BYTE "Enter Accident ID: ",0
ioLocationMsg BYTE "Enter Accident Location: ",0
ioSeverityMsg BYTE "Enter Severity (1=Low, 2=Medium, 3=Critical): ",0

; Output messages
ioOutputMsg BYTE "Accident ID: ",0
ioSuccessMsg BYTE "Input received successfully.",0

; Input storage variables
inputID DWORD 0
inputSeverity DWORD 0
inputLocation BYTE 40 DUP(0)

.code

; =========================================
; PROCEDURE 1: TAKE ACCIDENT ID
; =========================================

TakeAccidentID PROC USES edx

    mov edx, OFFSET ioInputMsg
    call WriteString

    call ReadInt
    mov inputID, eax

    ret

TakeAccidentID ENDP


; =========================================
; PROCEDURE 2: TAKE ACCIDENT LOCATION
; =========================================

TakeAccidentLocation PROC USES edx ecx

    mov edx, OFFSET ioLocationMsg
    call WriteString

    mov edx, OFFSET inputLocation
    mov ecx, 39
    call ReadString

    ret

TakeAccidentLocation ENDP


; =========================================
; PROCEDURE 3: TAKE ACCIDENT SEVERITY
; =========================================

TakeSeverity PROC USES edx

    mov edx, OFFSET ioSeverityMsg
    call WriteString

    call ReadInt
    mov inputSeverity, eax

    ret

TakeSeverity ENDP


; =========================================
; PROCEDURE 4: DISPLAY ACCIDENT ID
; =========================================

DisplayAccidentID PROC USES eax edx

    mov edx, OFFSET ioOutputMsg
    call WriteString

    mov eax, inputID
    call WriteDec

    call Crlf

    ret

DisplayAccidentID ENDP
