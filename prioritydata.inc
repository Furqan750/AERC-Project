
; =========================================
; PRIORITY MODULE - DISPLAY MESSAGES
; =========================================

titleMsg BYTE 13,10,"===== EMERGENCY PRIORITY MANAGEMENT =====",13,10,0

waitingMsg BYTE 13,10,"===== SORTED EMERGENCY WAITING LIST =====",13,10,0

highestMsg BYTE 13,10,"===== HIGHEST PRIORITY EMERGENCY =====",13,10,0

unattendedMsg BYTE 13,10,"===== UNATTENDED CRITICAL CASES =====",13,10,0

noCriticalMsg BYTE "No unattended critical cases found.",13,10,0

noRecordsMsg BYTE "No accident records available.",13,10,0

noWaitingMsg BYTE "No pending emergencies.",13,10,0

idMsg BYTE "Accident ID: ",0

severityMsg BYTE " | Severity: ",0

priorityMsg BYTE " | Priority: ",0

criticalMsg BYTE "Critical",0

moderateMsg BYTE "Medium",0

minorMsg BYTE "Low",0
