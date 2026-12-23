
; =========================================
; AERC - VARIABLES AND CONSTANTS
; =========================================

; Constants
MAX_ACCIDENTS EQU 50
MAX_AMBULANCES EQU 3
STR_SIZE EQU 40
REPORT_SIZE EQU 8192

; Accident variables
accidentCount DWORD 0
nextID DWORD 1001

; Ambulance variables
totalAssigned DWORD 0
totalCompleted DWORD 0

; Priority variables
bestPriority DWORD 0
bestIndex DWORD 0

; General variables
choice DWORD 0
foundFlag DWORD 0
