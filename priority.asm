
; =========================================
; EMERGENCY MANAGEMENT SYSTEM
; MODULE 2 - PRIORITY MANAGEMENT
; =========================================

INCLUDE Irvine32.inc

.data

INCLUDE priorityData.inc

.code

INCLUDE priorityProcedures.inc


main PROC

    ; Display project title

    mov edx, OFFSET titleMsg
    call WriteString

    ; Step 1: Assign priorities

    call AssignPriorities

    ; Step 2: Sort accidents

    call SortByPriority

    ; Step 3: Display waiting list

    call DisplayWaitingList

    ; Step 4: Display highest priority

    call DisplayHighestPriority

    ; Step 5: Display unattended cases

    call DisplayUnattendedCritical

    call Crlf

    call WaitMsg

    exit

main ENDP

END main
