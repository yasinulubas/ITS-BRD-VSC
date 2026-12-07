                   AREA MyData, DATA, align = 4
Base
Sieb               FILL 1001, 1              ; 1001 bytes für Sieb-Funktion
OBERGRENZE         EQU  1000         
Primzahlen         FILL 1001, 0
 
;* Beginn des Programms *
;************************************************
    AREA |.text|, CODE, READONLY, ALIGN = 3
; ----- S t a r t des Hauptprogramms -----
                EXPORT main
                EXTERN initITSboard
main            PROC
                bl    initITSboard                  ; Hardware startklar machen
 
; ==============================================================================
; TEILFUNKTION: SIEB INITIALISIEREN
; ==============================================================================
 
    ; 1. Spezialfälle: 0 und 1 sind keine Primzahlen (Wert = 0)
 
            LDR     R0, =Sieb               ; R0 = Basisadresse des Byte-Feldes Sieb
            LDR     R6, =Primzahlen
            MOV     R3, #0                  ; R3 = 0 (false)
            STRB    R3, [R0]                ; Sieb[0] = 0
            STRB    R3, [R0, #1]            ; Sieb[1] = 0
 
; ==============================================================================
; TEILFUNKTION: HAUPTSIEB (Vielfache streichen ab p^2)
; ==============================================================================
; for (zahl = 2; zahl * zahl <= 1000; zahl++)
 
for_sieb_01
            MOV     R1, #2                  ; R1 = zahl = 2
until_sieb_01
            MUL     R3, R1, R1              ; R3 = zahl * zahl
            CMP     R3, #OBERGRENZE          ; Vergleiche zahl * zahl (R3) mit obergrenze (R2)
            BHI     enddo_sieb_01           ; Wenn (zahl * zahl) > 1000 -> Äußere Schleife beenden
 
do_sieb_01
 
; ---------- if (Sieb[zahl] == 1) ----------
 
if_prim_01
            LDRB    R5, [R0, R1]            ; R5 = Sieb[zahl] aus RAM laden
            CMP     R5, #1                  ; Ist Sieb[zahl] == 1?
            BNE     endif_prim_01           ; Wenn != 1 (bereits gestrichen) -> überspringen
 
then_prim_01
            MOV     R4, R3                  ; R4 = vielfaches, welches bereits in R3 berechnet wurde
            MOV     R5, #0                  ; R5 = 0 (Wert für gestrichen)
 
; ---------- while (vielfaches <= obergrenze) ----------
 
while_vielfache_01
            CMP     R4, #OBERGRENZE         ; Vergleiche vielfaches (R4) mit obergrenze (R2)
            BHI     endwhile_vielfache_01   ; Wenn vielfaches > 1000 -> inneres while beenden
 
do_vielfache_01
            STRB    R5, [R0, R4]            ; Sieb[vielfaches] = 0 (Byte schreiben)
            ADD     R4, R4, R1              ; vielfaches = vielfaches + zahl
            B       while_vielfache_01      ; Zurück zum Schleifenanfang
 
endwhile_vielfache_01
 
endif_prim_01
 
step_sieb_01
            ADD     R1, R1, #1              ; zahl++
            B       until_sieb_01           ; Zurück zum Schleifenanfang
 
; ==============================================================================
; Ende vom Sieben
; ==============================================================================
 
enddo_sieb_01


for_speichern_02
            MOV     R1, #2 

until_speichern_02          
            CMP     R1, #OBERGRENZE          
            BHI     enddo_speichern_02           

do_speichern_02

if_prim_02
            LDRB    R5, [R0, R1]            
            CMP     R5, #1                  
            BNE     endif_prim_02

then_prim_02
            STRH  R1, [R6]
            ADD      R6, R6, #2

endif_prim_02
step_speichern_02
            ADD     R1, R1, #1             
            B       until_speichern_02

enddo_speichern_02

; ==============================================================================
; Programmende
; ==============================================================================

FOREVER
            B       FOREVER                 ; Endlosschleife
            ENDP
            END