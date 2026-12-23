
INCLUDE Irvine32.inc

.data
    titleText BYTE "EMERGENCY RESPONSE SYSTEM", 0
    menuText BYTE "1. Register Accident", 0

.code
main PROC

    call Clrscr

    ; Set cyan text
    mov eax, cyan + (black * 16)
    call SetTextColor

    ; Display heading
    mov dh, 2
    mov dl, 10
    call Gotoxy

    mov edx, OFFSET titleText
    call WriteString

    ; Set white text
    mov eax, white + (black * 16)
    call SetTextColor

    mov dh, 4
    mov dl, 10
    call Gotoxy

    mov edx, OFFSET menuText
    call WriteString

    call ReadChar

    exit

main ENDP
END main
