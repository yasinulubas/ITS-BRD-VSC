;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Silke Behn	
;* Version            : V1.0
;* Date               : 01.06.2021
;* Description        : This is a simple main.
;					  :
;					  : Replace this main with yours.
;
;*******************************************************************************
    EXTERN initITSboard
    EXTERN lcdPrintS            ;Display ausgabe
    EXTERN GUI_init
;	EXTERN TP_Init

;********************************************
; Data section, aligned on 4-byte boundery
;********************************************
	
	AREA MyData, DATA, align = 2
	
	    GLOBAL text
DEFAULT_BRIGHTNESS DCW  800
	
text	DCB	"Hallo liebes TI-Labor (asm-project)",0

Sieb    DCB 0, 0
        FILL 999, 1, 1

;********************************************
; Code section, aligned on 8-byte boundery
;********************************************

	AREA |.text|, CODE, READONLY, ALIGN = 3

;--------------------------------------------
; main subroutine
;--------------------------------------------
	EXPORT main [CODE]

    LDR     R0, =Sieb           ;Sieb in R0 laden
    MOV     R1, #2              ;Startwert 2 in R1 laden

for_outer_01
until_outer_01
    CMP     R1, #31             ;Intern R1-31, hat Zahl in R1 abbruchgrenze erreicht?
    bhi     enddo_outer_01      ;Branch if higher. Wenn R1 > 31 --> springe sofort zum Ende

do_outer_01
; ---------- if (Sieb[zahl] == 1) ----------
if_01
    ldrb    R3, [R0, R1]        ;Liest Byte an Adresse R0 + R1 also Sieb[zahl], speichert Wert in R3
    CMP     R3, #1              ;Vergleicht den eben geladenen Wert
    bne     endif_01            ;Negierte Auswertung

then_01
    mul     R4, R1, R1          ;multipliziert R1 * R1 bzw. zahl * zahl, speichert Ergebnis in R4, innere Laufvariable "vielfache"

; ---------- while (vielfaches <= obergrenze) ----------
while_inner_01
    cmp     R4, #1000         ;vielfaches <= this.obergrenze
    bhi     endwhile_inner_01   ;Wenn vielfaches > 1000

do_inner_01
mov     R5, #0                  ;Wert 0 (keine Primzahl)    
strb    R5, [R0, R4]            ;sieb[vielfaches] = 0, speichert Byte aus R5 in R0 mit Offset R4 (Stelle vom Vielfachen)
add     R4, R4, R1              ;vielfaches += zahl
b       while_inner_01          ;Rücksprung zur inneren Schleife

endwhile_inner_01
endif_01

step_outer_01
add     R1, R1, #1              ;zahl++
b       until_outer_01          ;Rücksprung zum Kopf von äußeren Schleife

enddo_outer_01