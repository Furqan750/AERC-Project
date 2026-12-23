
; =========================================
; AERC - FILE HANDLING
; =========================================

.data

reportFileName BYTE "AERC_Daily_Report.txt",0

reportTitle BYTE "===== AERC DAILY REPORT =====",13,10
             BYTE "Accident Emergency Response Coordinator",13,10,13,10

reportLine1 BYTE "Daily emergency report generated successfully.",13,10
reportLine2 BYTE "Report saved in AERC_Daily_Report.txt",13,10

fileHandle DWORD 0

fileError BYTE "Error creating report file!",0
fileSuccess BYTE "Daily report saved successfully!",0

.code

; -----------------------------------------
; PROCEDURE: Save Daily Report
; -----------------------------------------

SaveDailyReport PROC USES edx ecx

    ; Create output file
    mov edx, OFFSET reportFileName
    call CreateOutputFile

    ; Check whether file creation failed
    cmp eax, -1
    je FileCreationError

    ; Save file handle
    mov fileHandle, eax

    ; Write report title
    mov eax, fileHandle
    mov edx, OFFSET reportTitle
    mov ecx, LENGTHOF reportTitle
    call WriteToFile

    ; Write report message
    mov eax, fileHandle
    mov edx, OFFSET reportLine1
    mov ecx, LENGTHOF reportLine1
    call WriteToFile

    ; Write final message
    mov eax, fileHandle
    mov edx, OFFSET reportLine2
    mov ecx, LENGTHOF reportLine2
    call WriteToFile

    ; Close file
    mov eax, fileHandle
    call CloseFile

    mov edx, OFFSET fileSuccess
    call WriteString
    call Crlf

    ret

FileCreationError:

    mov edx, OFFSET fileError
    call WriteString
    call Crlf

    ret

SaveDailyReport ENDP
