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

;********************************************
; Code section, aligned on 8-byte boundery
;********************************************

	AREA |.text|, CODE, READONLY, ALIGN = 3

;--------------------------------------------
; main subroutine
;--------------------------------------------
	EXPORT main [CODE]


KONSTANTE OBERGRENZE = 1000

Feld sieb[0..1000]          // ein Byte pro Zahl: 1 = möglich, 0 = keine Primzahl
Feld primzahlen[0..998]    // Platz für höchstens 999 Werte von 2 bis 1000
anzahlPrimzahlen = 0

// Teilfunktion 1: Sieb
sieb[0] = 0
sieb[1] = 0

// Alles im Array ab Index 2 auf 1 setzen
for (zahl = 2; zahl <= OBERGRENZE; zahl++) {
    sieb[zahl] = 1
}

zahl = 2

While (zahl * zahl <= OBERGRENZE) {
    if (sieb[zahl] == 1) {
        vielfaches = zahl * zahl
        While (vielfaches <= OBERGRENZE) {
            sieb[vielfaches] = 0
            vielfaches = vielfaches + zahl
		}
	}
    zahl = zahl + 1
}

// Teilfunktion 2: Abspeichern
for (zahl = 2; zahl <= OBERGRENZE; zahl++) {
    if (sieb[zahl] == 1) {
        primzahlen[anzahlPrimzahlen] = zahl
        anzahlPrimzahlen = anzahlPrimzahlen + 1
	}
}

// Ergebnis: primzahlen[0..anzahlPrimzahlen-1]


