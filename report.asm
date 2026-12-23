
INCLUDE Irvine32.inc

.data

MAX_ACCIDENTS EQU 5

; Accident severity:
; 1 = Low
; 2 = Medium
; 3 = Critical

accidentSev DWORD 3, 2, 1, 3, 2

; Accident status:
; 0 = Pending
; 1 = Assigned
; 2 = Completed

accidentStatus DWORD 0, 1, 2, 0, 1

; Report counters
pendingCount DWORD 0
assignedCount DWORD 0
completedCount DWORD 0

lowCount DWORD 0
mediumCount DWORD 0
criticalCount DWORD 0

; Display messages
heading BYTE "ACCIDENT EMERGENCY RESPONSE REPORT",0
lineMsg BYTE "-----------------------------------",0

pendingMsg BYTE "Pending Accidents: ",0
assignedMsg BYTE "Assigned Accidents: ",0
completedMsg BYTE "Completed Accidents: ",0

lowMsg BYTE "Low Severity: ",0
mediumMsg BYTE "Medium Severity: ",0
criticalMsg BYTE "Critical Severity: ",0

.code

main PROC

    ; Initialize array index
    mov esi, 0

    ; Set number of accidents
    mov ecx, MAX_ACCIDENTS

ReportLoop:

    ; Check accident status
    mov eax, accidentStatus[esi*4]

    cmp eax, 0
    je Pending

    cmp eax, 1
    je Assigned

    cmp eax, 2
    je Completed

    jmp CheckSeverity

Pending:
    inc pendingCount
    jmp CheckSeverity

Assigned:
    inc assignedCount
    jmp CheckSeverity

Completed:
    inc completedCount

CheckSeverity:

    ; Check accident severity
    mov eax, accidentSev[esi*4]

    cmp eax, 1
    je LowSeverity

    cmp eax, 2
    je MediumSeverity

    cmp eax, 3
    je CriticalSeverity

    jmp NextRecord

LowSeverity:
    inc lowCount
    jmp NextRecord

MediumSeverity:
    inc mediumCount
    jmp NextRecord

CriticalSeverity:
    inc criticalCount

NextRecord:

    inc esi
    loop ReportLoop

    ; Display report heading
    mov edx, OFFSET heading
    call WriteString
    call Crlf

    mov edx, OFFSET lineMsg
    call WriteString
    call Crlf

    ; Display pending count
    mov edx, OFFSET pendingMsg
    call WriteString

    mov eax, pendingCount
    call WriteDec
    call Crlf

    ; Display assigned count
    mov edx, OFFSET assignedMsg
    call WriteString

    mov eax, assignedCount
    call WriteDec
    call Crlf

    ; Display completed count
    mov edx, OFFSET completedMsg
    call WriteString

    mov eax, completedCount
    call WriteDec
    call Crlf

    ; Display severity summary
    mov edx, OFFSET lineMsg
    call WriteString
    call Crlf

    mov edx, OFFSET lowMsg
    call WriteString

    mov eax, lowCount
    call WriteDec
    call Crlf

    mov edx, OFFSET mediumMsg
    call WriteString

    mov eax, mediumCount
    call WriteDec
    call Crlf

    mov edx, OFFSET criticalMsg
    call WriteString

    mov eax, criticalCount
    call WriteDec
    call Crlf

    exit

main ENDP

END main
