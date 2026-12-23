
; =========================================
; AERC - ARRAYS
; =========================================

; Accident Management Arrays (Member 1)

accidentIDs DWORD MAX_ACCIDENTS DUP(0)

accidentLocs BYTE MAX_ACCIDENTS * STR_SIZE DUP(0)

; 1 = Low, 2 = Medium, 3 = Critical
accidentSev DWORD MAX_ACCIDENTS DUP(0)

; 0 = Pending, 1 = Assigned, 2 = Completed
accidentStatus DWORD MAX_ACCIDENTS DUP(0)


; Priority Management Arrays (Member 2)

priorityArray BYTE MAX_ACCIDENTS DUP(0)

; Stores accident indexes in priority order
priorityOrder DWORD MAX_ACCIDENTS DUP(0)


; Ambulance Management Arrays (Member 3)

ambulanceIDs DWORD 1, 2, 3

; 0 = Available, 1 = Busy
ambulanceStatus DWORD MAX_AMBULANCES DUP(0)

; Stores the accident ID assigned to each ambulance
ambulanceAccident DWORD MAX_AMBULANCES DUP(0)
