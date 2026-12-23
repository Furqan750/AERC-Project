
INCLUDE Irvine32.inc

; =============================================
; ACCIDENT EMERGENCY RESPONSE COORDINATOR
; MAIN APPLICATION
; =============================================

.data

; Shared project data
INCLUDE ..\variable.asm
INCLUDE ..\array.asm
INCLUDE ..\prioritydata.inc

; Main menu messages
mainTitle BYTE 13,10,"==============================================",13,10
          BYTE " ACCIDENT EMERGENCY RESPONSE COORDINATOR",13,10
          BYTE "==============================================",13,10,0

mainMenu BYTE 13,10,"1. Register New Accident",13,10
         BYTE "2. Display All Accidents",13,10
         BYTE "3. Manage Emergency Priorities",13,10
         BYTE "4. Assign Ambulance",13,10
         BYTE "5. Complete Emergency",13,10
         BYTE "6. View Ambulance Status",13,10
         BYTE "7. View Statistics",13,10
         BYTE "8. Generate Daily Report",13,10
         BYTE "0. Exit",13,10
         BYTE "Enter your choice: ",0

mainInvalid BYTE 13,10,"Invalid choice! Try again.",13,10,0
mainFull BYTE 13,10,"Accident storage is full!",13,10,0
mainRegistered BYTE 13,10,"Accident registered successfully!",13,10,0
mainIDMsg BYTE "Your Accident ID is: ",0
mainNoRecords BYTE 13,10,"No accident records available.",13,10,0
mainLocation BYTE " | Location: ",0
mainSeverity BYTE " | Severity: ",0
mainStatus BYTE " | Status: ",0
mainNoAmbulance BYTE 13,10,"No ambulance is available.",13,10,0
mainNoPending BYTE 13,10,"No pending emergency found.",13,10,0
mainAssigned BYTE 13,10,"Ambulance assigned successfully!",13,10,0
mainAssignedID BYTE "Assigned Accident ID: ",0
mainCompletePrompt BYTE 13,10,"Enter Accident ID to complete: ",0
mainCompleteSuccess BYTE 13,10,"Emergency completed successfully!",13,10,0
mainNotFound BYTE 13,10,"Assigned accident not found.",13,10,0
mainAmbulanceTitle BYTE 13,10,"===== AMBULANCE STATUS =====",13,10,0
mainAvailable BYTE "Available",0
mainBusy BYTE "Busy",0
mainAmbulanceMsg BYTE "Ambulance ",0
mainAccidentMsg BYTE " | Accident ID: ",0
mainPress BYTE 13,10,"Press any key to continue...",0
mainExit BYTE 13,10,"Thank you for using AERC!",13,10,0

mainChoice DWORD 0
mainTargetID DWORD 0

.code

; =============================================
; EXISTING PROJECT MODULES
; =============================================

INCLUDE ..\inputoutput.asm
INCLUDE ..\condition.asm
INCLUDE ..\procedure.asm
INCLUDE ..\loops.asm
INCLUDE ..\priorityprocedure.inc
INCLUDE ..\arithmetic.asm
INCLUDE ..\filehandling.asm


; =============================================
; REGISTER NEW ACCIDENT
; =============================================

RegisterAccident PROC USES eax ebx ecx edx esi edi

    cmp accidentCount, MAX_ACCIDENTS
    jae RegistrationFull

    ; Generate accident ID
    mov eax, nextID
    mov inputID, eax

    mov edx, OFFSET mainIDMsg
    call WriteString
    call WriteDec
    call Crlf

    ; Clear previous location
    mov edi, OFFSET inputLocation
    mov ecx, STR_SIZE
    xor eax, eax

ClearLocation:
    mov BYTE PTR [edi], al
    inc edi
    loop ClearLocation

    ; Get location
    call TakeAccidentLocation

    ; Get valid severity
GetSeverity:
    call TakeSeverity
    call ValidateSeverity

    cmp foundFlag, 1
    jne GetSeverity

    ; Store accident information
    mov ebx, accidentCount

    mov eax, nextID
    mov accidentIDs[ebx*4], eax

    mov eax, inputSeverity
    mov accidentSev[ebx*4], eax

    mov accidentStatus[ebx*4], 0

    ; Store location in location array
    mov eax, ebx
    imul eax, STR_SIZE

    mov edi, OFFSET accidentLocs
    add edi, eax

    mov esi, OFFSET inputLocation
    mov ecx, STR_SIZE
    cld
    rep movsb

    ; Update counters
    inc accidentCount
    inc nextID

    mov edx, OFFSET mainRegistered
    call WriteString

    ret

RegistrationFull:
    mov edx, OFFSET mainFull
    call WriteString
    ret

RegisterAccident ENDP


; =============================================
; DISPLAY ALL ACCIDENTS
; =============================================

DisplayAllAccidents PROC USES eax ebx ecx edx esi

    cmp accidentCount, 0
    je NoAccidentRecords

    mov esi, 0
    mov ecx, accidentCount

DisplayRecordsLoop:

    call Crlf

    ; Display ID
    mov edx, OFFSET mainIDMsg
    call WriteString

    mov eax, accidentIDs[esi*4]
    call WriteDec

    ; Display location
    mov edx, OFFSET mainLocation
    call WriteString

    mov eax, esi
    imul eax, STR_SIZE
    mov edx, OFFSET accidentLocs
    add edx, eax
    call WriteString

    ; Display severity
    mov edx, OFFSET mainSeverity
    call WriteString

    mov eax, accidentSev[esi*4]
    call WriteDec

    ; Display status
    mov edx, OFFSET mainStatus
    call WriteString

    mov eax, accidentStatus[esi*4]
    call DisplayAccidentStatus

    inc esi
    loop DisplayRecordsLoop

    ret

NoAccidentRecords:
    mov edx, OFFSET mainNoRecords
    call WriteString
    ret

DisplayAllAccidents ENDP


; =============================================
; ASSIGN AMBULANCE TO HIGHEST PRIORITY CASE
; =============================================

AssignAmbulance PROC USES eax ebx ecx edx esi edi

    cmp accidentCount, 0
    je NoPendingAccident

    ; Find available ambulance
    mov edi, 0

FindAvailableAmbulance:

    cmp edi, MAX_AMBULANCES
    jae NoAvailableAmbulance

    cmp ambulanceStatus[edi*4], 0
    je AvailableAmbulanceFound

    inc edi
    jmp FindAvailableAmbulance

AvailableAmbulanceFound:

    ; Calculate priorities
    call AssignPriorities
    call SortByPriority

    ; Find highest priority pending accident
    mov esi, 0

FindPendingAccident:

    cmp esi, accidentCount
    jae NoPendingAccident

    mov ebx, priorityOrder[esi*4]

    cmp accidentStatus[ebx*4], 0
    je PendingAccidentFound

    inc esi
    jmp FindPendingAccident

PendingAccidentFound:

    ; Mark accident as assigned
    mov accidentStatus[ebx*4], 1

    ; Mark ambulance as busy
    mov ambulanceStatus[edi*4], 1

    ; Store assigned accident ID
    mov eax, accidentIDs[ebx*4]
    mov ambulanceAccident[edi*4], eax

    inc totalAssigned

    ; Display confirmation
    mov edx, OFFSET mainAssigned
    call WriteString

    mov edx, OFFSET mainAssignedID
    call WriteString

    mov eax, accidentIDs[ebx*4]
    call WriteDec
    call Crlf

    ret

NoAvailableAmbulance:
    mov edx, OFFSET mainNoAmbulance
    call WriteString
    ret

NoPendingAccident:
    mov edx, OFFSET mainNoPending
    call WriteString
    ret

AssignAmbulance ENDP


; =============================================
; COMPLETE EMERGENCY
; =============================================

CompleteEmergency PROC USES eax ebx ecx edx esi edi

    mov edx, OFFSET mainCompletePrompt
    call WriteString

    call ReadInt
    mov mainTargetID, eax

    mov esi, 0

FindAssignedAccident:

    cmp esi, accidentCount
    jae AccidentNotFound

    mov eax, accidentIDs[esi*4]
    cmp eax, mainTargetID
    jne NextAssignedAccident

    cmp accidentStatus[esi*4], 1
    je AssignedAccidentFound

NextAssignedAccident:
    inc esi
    jmp FindAssignedAccident

AssignedAccidentFound:

    ; Mark accident completed
    mov accidentStatus[esi*4], 2

    ; Find ambulance assigned to this accident
    mov edi, 0

FindBusyAmbulance:

    cmp edi, MAX_AMBULANCES
    jae EmergencyFinished

    mov eax, ambulanceAccident[edi*4]
    cmp eax, mainTargetID
    je FreeAmbulance

    inc edi
    jmp FindBusyAmbulance

FreeAmbulance:

    ; Make ambulance available
    mov ambulanceStatus[edi*4], 0
    mov ambulanceAccident[edi*4], 0

EmergencyFinished:

    inc totalCompleted

    mov edx, OFFSET mainCompleteSuccess
    call WriteString

    ret

AccidentNotFound:
    mov edx, OFFSET mainNotFound
    call WriteString
    ret

CompleteEmergency ENDP


; =============================================
; DISPLAY AMBULANCE STATUS
; =============================================

DisplayAmbulanceStatus PROC USES eax ecx edx esi

    mov edx, OFFSET mainAmbulanceTitle
    call WriteString

    mov esi, 0
    mov ecx, MAX_AMBULANCES

AmbulanceDisplayLoop:

    mov edx, OFFSET mainAmbulanceMsg
    call WriteString

    mov eax, ambulanceIDs[esi*4]
    call WriteDec

    cmp ambulanceStatus[esi*4], 0
    jne ShowBusyAmbulance

    mov edx, OFFSET mainAvailable
    call WriteString
    call Crlf

    jmp NextAmbulanceDisplay

ShowBusyAmbulance:

    mov edx, OFFSET mainBusy
    call WriteString

    mov edx, OFFSET mainAccidentMsg
    call WriteString

    mov eax, ambulanceAccident[esi*4]
    call WriteDec
    call Crlf

NextAmbulanceDisplay:
    inc esi
    loop AmbulanceDisplayLoop

    ret

DisplayAmbulanceStatus ENDP


; =============================================
; PRIORITY MANAGEMENT MENU
; =============================================

ShowPriorityManagement PROC

    call AssignPriorities
    call SortByPriority

    call DisplayWaitingList
    call DisplayHighestPriority
    call DisplayUnattendedCritical

    ret

ShowPriorityManagement ENDP


; =============================================
; MAIN MENU
; =============================================

main PROC

MainMenuLoop:

    call Clrscr

    mov edx, OFFSET mainTitle
    call WriteString

    mov edx, OFFSET mainMenu
    call WriteString

    call ReadInt
    mov mainChoice, eax

    cmp mainChoice, 1
    je OptionRegister

    cmp mainChoice, 2
    je OptionDisplay

    cmp mainChoice, 3
    je OptionPriority

    cmp mainChoice, 4
    je OptionAssign

    cmp mainChoice, 5
    je OptionComplete

    cmp mainChoice, 6
    je OptionAmbulance

    cmp mainChoice, 7
    je OptionStatistics

    cmp mainChoice, 8
    je OptionReport

    cmp mainChoice, 0
    je OptionExit

    mov edx, OFFSET mainInvalid
    call WriteString
    call PauseProgram
    jmp MainMenuLoop


OptionRegister:
    call RegisterAccident
    call PauseProgram
    jmp MainMenuLoop


OptionDisplay:
    call DisplayAllAccidents
    call PauseProgram
    jmp MainMenuLoop


OptionPriority:
    call ShowPriorityManagement
    call PauseProgram
    jmp MainMenuLoop


OptionAssign:
    call AssignAmbulance
    call PauseProgram
    jmp MainMenuLoop


OptionComplete:
    call CompleteEmergency
    call PauseProgram
    jmp MainMenuLoop


OptionAmbulance:
    call DisplayAmbulanceStatus
    call PauseProgram
    jmp MainMenuLoop


OptionStatistics:
    call DisplayStatistics
    call PauseProgram
    jmp MainMenuLoop


OptionReport:
    call SaveDailyReport
    call PauseProgram
    jmp MainMenuLoop


OptionExit:
    call Clrscr

    mov edx, OFFSET mainExit
    call WriteString

    exit

main ENDP

END main
