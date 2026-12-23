
; =========================================
; AERC - LOOPS
; =========================================

.data

loopMsg BYTE "Displaying Accident IDs:",0
idLabel BYTE "Accident ID: ",0

.code

; -----------------------------------------
; PROCEDURE: Display All Accident IDs
; Uses LOOP instruction
; -----------------------------------------

DisplayAccidentIDs PROC USES eax ecx esi edx

    mov edx, OFFSET loopMsg
    call WriteString
    call Crlf

    mov ecx, accidentCount
    mov esi, 0

    cmp ecx, 0
    je LoopFinished

DisplayLoop:

    mov edx, OFFSET idLabel
    call WriteString

    mov eax, accidentIDs[esi*4]
    call WriteDec
    call Crlf

    inc esi

    loop DisplayLoop

LoopFinished:

    ret

DisplayAccidentIDs ENDP


; -----------------------------------------
; PROCEDURE: Search Accident ID
; Uses a loop to find a record
; -----------------------------------------

SearchAccident PROC USES eax ecx esi
    mov foundFlag, 0
    mov esi, 0
    mov ecx, accidentCount

SearchLoop:

    cmp ecx, 0
    je SearchFinished

    mov eax, accidentIDs[esi*4]

    cmp eax, inputID
    je AccidentFound

    inc esi
    loop SearchLoop

    jmp SearchFinished

AccidentFound:

    mov foundFlag, 1
    ret

SearchFinished:

    mov foundFlag, 0

    ret

SearchAccident ENDP
