.MODEL SMALL
.STACK 100H

.DATA

height      DW 0
weight      DW 0
protein     DW 0

msg_title    DB 13,10,'* Protein Needs Calculator *',13,10,'$'
msg_h_prompt DB 13,10,'Enter your height in cm: $'
msg_w_prompt DB 13,10,'Enter your weight in kg: $'

msg_invalid_h DB 13,10,'ERROR: Minimum height is 100 cm',13,10,'$'
msg_invalid_w DB 13,10,'ERROR: Minimum weight is 30 kg',13,10,'$'

msg_result1  DB 13,10,'Height: $'
msg_result2  DB 13,10,'Weight: $'
msg_result3  DB 13,10,'Protein needed: $'
msg_grams    DB ' grams/day',13,10,'$'

; ---------- advice messages ----------

msg_low  DB 13,10,'Low weight detected.',13,10
         DB 'Advice:',13,10
         DB '- Increase calories gradually.',13,10
         DB '- Eat protein in every meal.',13,10
         DB '- Add eggs, yogurt, nuts, beans.',13,10
         DB '- Add 300-500 calories per day.',13,10,'$'

msg_mid  DB 13,10,'Healthy / Moderate weight.',13,10
         DB 'Advice:',13,10
         DB '- Spread protein across your meals.',13,10
         DB '- 3 meals plus 2 snacks.',13,10
         DB '- Eat protein after workouts.',13,10,'$'

msg_high DB 13,10,'High body weight detected.',13,10
         DB 'Advice:',13,10
         DB '- Reduce saturated fats.',13,10
         DB '- Choose lean meats.',13,10
         DB '- Walk 30 minutes daily.',13,10
         DB '- Reduce 300-400 calories per day.',13,10,'$'

msg_end DB 13,10,'Press any key to exit...$'

.CODE

MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; clear screen
    MOV AX, 0003h
    INT 10h

    ; show title
    LEA DX, msg_title
    MOV AH, 09h
    INT 21h

; ===========================
;        READ HEIGHT
; ===========================

ASK_H:
    LEA DX, msg_h_prompt
    MOV AH, 09h
    INT 21h

    CALL READ_NUMBER      ; AX = height
    CMP AX, 100
    JB BAD_H              ; if height < 100 show error
    MOV height, AX
    JMP OK_H

BAD_H:
    LEA DX, msg_invalid_h
    MOV AH, 09h
    INT 21h
    JMP ASK_H

OK_H:

; ===========================
;        READ WEIGHT
; ===========================

ASK_W:
    LEA DX, msg_w_prompt
    MOV AH, 09h
    INT 21h

    CALL READ_NUMBER      ; AX = weight
    CMP AX, 30
    JB BAD_W              ; if weight < 30 show error
    MOV weight, AX
    JMP OK_W

BAD_W:
    LEA DX, msg_invalid_w
    MOV AH, 09h
    INT 21h
    JMP ASK_W

OK_W:

; ===========================
;     CALCULATE PROTEIN
;   protein = weight * 1.6
;   => weight * 16 / 10
; ===========================

    MOV AX, weight
    MOV BX, 16
    MUL BX            ; DX:AX = weight * 16
    MOV BX, 10
    DIV BX            ; AX = (weight * 16) / 10
    MOV protein, AX


; ===========================
;     PRINT RESULTS
; ===========================

    ; print height
    LEA DX, msg_result1
    MOV AH, 09h
    INT 21h

    MOV AX, height
    CALL PRINT_NUMBER

    ; print weight
    LEA DX, msg_result2
    MOV AH, 09h
    INT 21h

    MOV AX, weight
    CALL PRINT_NUMBER

    ; print protein
    LEA DX, msg_result3
    MOV AH, 09h
    INT 21h

    MOV AX, protein
    CALL PRINT_NUMBER

    LEA DX, msg_grams
    MOV AH, 09h
    INT 21h


; ===========================
;     SHOW ADVICE BY WEIGHT
; ===========================

    MOV AX, weight

    CMP AX, 60
    JB SHOW_LOW      ; < 60  -> low advice

    CMP AX, 90
    JB SHOW_MID      ; 60..89 -> mid advice

    JMP SHOW_HIGH    ; >= 90  -> high advice

SHOW_LOW:
    LEA DX, msg_low
    MOV AH, 09h
    INT 21h
    JMP END_ADVICE

SHOW_MID:
    LEA DX, msg_mid
    MOV AH, 09h
    INT 21h
    JMP END_ADVICE

SHOW_HIGH:
    LEA DX, msg_high
    MOV AH, 09h
    INT 21h

END_ADVICE:

; ===========================
;        EXIT MESSAGE
; ===========================

    LEA DX, msg_end
    MOV AH, 09h
    INT 21h

    MOV AH, 00h
    INT 16h

    MOV AX, 4C00h
    INT 21h
MAIN ENDP



; ==========================================================
;   READ_NUMBER : reads multi-digit decimal number
; ==========================================================
READ_NUMBER PROC
    XOR BX, BX          ; BX = 0

READ_LOOP:
    MOV AH, 01h
    INT 21h             ; AL = key (with echo)

    CMP AL, 13          ; Enter?
    JE FINISH_READ

    CMP AL, '0'
    JB READ_LOOP
    CMP AL, '9'
    JA READ_LOOP

    SUB AL, '0'
    MOV AH, 0           ; AX = digit

    ; BX = BX * 10 + digit
    PUSH AX
    MOV AX, BX
    MOV CX, 10
    MUL CX
    POP DX
    ADD AX, DX
    MOV BX, AX
    JMP READ_LOOP

FINISH_READ:
    MOV AX, BX
    RET
READ_NUMBER ENDP


; ==========================================================
;   PRINT_NUMBER : prints AX in decimal
; ==========================================================
PRINT_NUMBER PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CMP AX, 0
    JNE PN_DO

    MOV DL, '0'
    MOV AH, 02h
    INT 21h
    JMP PN_DONE

PN_DO:
    MOV CX, 0

PN_LOOP:
    MOV BX, 10
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE PN_LOOP

PN_PRINT:
    POP DX
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    LOOP PN_PRINT

PN_DONE:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUMBER ENDP


END MAIN