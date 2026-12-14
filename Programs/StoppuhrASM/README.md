# Praktikum 7 – Stoppuhr

Implementierung einer Stoppuhr mit einer Auflösung von **1/100 Sekunde** (`10 ms`). Verschiedene Zustände: `INIT`, `RUNNING`, `HOLD`, Tastersteuer durch: `S5`, `S6`, `S7` und LED-Statusanzeige `D8`, `D9`.

---

## Aufgabenanalyse & Funktionsübersicht

* **Zeitauflösung:** `1/100 s` (`10 ms` Tick-Intervall).
* **Hintergrundbetrieb bei `HOLD`:** Im Zustand `HOLD` wird die angehaltene Zeit auf der Anzeige festgehalten, während die interne Zeitmessung bzw. der Zähler im Hintergrund weiterläuft. Beim Zurückkehren in `RUNNING` wird wieder die aktuelle Zeit angezeigt.
* **Reset-Verhalten (`S5`):** Ein Druck auf `S5` setzt die Uhr in den Zustand `INIT` zurück (und startet die Zeitmessung bzw. Anzeige neu bei `0`).

---

## Zustandsautomat (State Machine)

| Aktueller Zustand | Taster-Eingabe | Nächster Zustand | Aktion / Verhalten |
| :--- | :---: | :---: | :--- |
| **`INIT`** | `S7` | **`RUNNING`** | Startet / aktiviert die Zeitmessung und Anzeige |
| **`RUNNING`** | `S6` | **`HOLD`** | Friert die angezeigte Zeit ein; Zeit läuft im Hintergrund weiter |
| **`RUNNING`** | `S5` | **`INIT`** | Setzt die Uhr zurück (`INIT`) |
| **`HOLD`** | `S7` | **`RUNNING`** | Zeigt wieder die aktuelle (im Hintergrund weitergelaufene) Zeit an |
| **`HOLD`** | `S5` | **`INIT`** | Restart / Reset zurück in den Zustand `INIT` |

---

## Bedienelemente & Status-LEDs

### Taster
* **`S5`:** Reset / Restart in den Zustand `INIT` (aus `RUNNING` oder `HOLD`).
* **`S6`:** Wechsel von `RUNNING` in den Zustand `HOLD` (Anzeige anhalten).
* **`S7`:** Start aus `INIT` in `RUNNING` bzw. Fortsetzen der Anzeige aus `HOLD` in `RUNNING`.

### LEDs
* **`D8`:** Leuchtet, wenn eine Zeitmessung aktiv ist (`RUNNING` und `HOLD`).
* **`D9`:** Leuchtet im Zustand `HOLD` (Anzeige angehalten).

---

## Technische Umsetzung

### 1. Zeitmessung & Genauigkeit
* Der Hardware-Zähler unter **`TIMER`** zählt mit `100.000` Schritten pro Sekunde (`10 µs` pro Tick).
* Interne Zitvariablen werden mit `10 µs` Auflösung geführt
* Mit einer Funktion wie `UpdateClk` lässt sich die seit dem letzten Schleifendurchlauf vergangene Differenz bestimmen und zur gemessenen Zeit addieren.
* Bei der Umrechnung in Minuten (`mm`), Sekunden (`ss`) und Hundertstel (`nn`). Zum Beispiel: 1 Hunderstelsekunde (10 ms) = 1.000 Schritte des 10 µs Zählers (1.000 x 10 µs = 10.000 µs = 10 ms)

12.345.000 Schritte (10 µs) = 123,45 Sekunden = 2 Minuten, 3 Sekunden und 45 Hundertstel

### 2. Hauptschleife (`SuperLoop`)
Nach der Hardware-Initialisierung (`initITSboard`) läuft das Programm in einer Endlosschleife (`SuperLoop`):
1. Vergangene Zeit seit dem letzten Durchlauf erfassen und ggf. zur laufenden Zeit addieren.
2. Tasterzustand einlesen (`S5`, `S6`, `S7`) und Tastendrücke erkennen.
3. Zustand der Teilfunktionen aktualisieren (`INIT`, `RUNNING`, `HOLD`).
4. Im Zustand `INIT` die gemessene Zeit auf `0` setzen.
5. LEDs `D8` und `D9` passend zum aktuellen Zustand setzen/löschen.
6. Außerhalb von `HOLD` (oder bei Zustandswechsel) die Zeit auf dem TFT aktualisieren.

### 3. Display-Ansteuerung
* Zeichenketten mit `lcdPrintS` (`R0` = Adresse des Strings) und einzelne Zeichen/Ziffern mit `lcdPrintC` (`R0` = ASCII-Wert) ausgeben.

### 4. Unterprogramme & Schnittstellen
* Jedes Unterprogramm übernimmt genau eine klar beschreibbare Aufgabe.
* Übergabe und Rückgabe erfolgen über Register `R0`–`R3` und werden am Unterprogramm dokumentiert.
* `R14` (`LR`) wird durch `BL` gesetzt und im Unterprogramm nicht verändert; geschachtelte `BL`-Aufrufe ohne `LR`-Sicherung werden vermieden.

---

;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Franz Korf	
;* Version            : V1.0
;* Date               : 11.05.2022
;* Description        : Rahmen zur Loesung von GTP Woche 7-9 (Stoppuhr).
;
;*******************************************************************************

; Define address of selected GPIO and Timer registers
PERIPH_BASE     	equ	0x40000000                 ;Peripheral base address
AHB1PERIPH_BASE 	equ	(PERIPH_BASE + 0x00020000)
APB1PERIPH_BASE     equ PERIPH_BASE

GPIOD_BASE			equ	(AHB1PERIPH_BASE + 0x0C00)
GPIOF_BASE			equ	(AHB1PERIPH_BASE + 0x1400)
TIM2_BASE           equ (APB1PERIPH_BASE + 0x0000)
	
GPIO_F_PIN        	equ	(GPIOF_BASE + 0x10)		; Adresse zum Auslesen des aktuellen Zustands der Taster 

GPIO_D_PIN			equ	(GPIOD_BASE + 0x10)		; Auslesen von aktuellen Zustand von LEDs
GPIO_D_SET			equ (GPIOD_BASE + 0x18)		; Bei 1 an entsprechendem Bit --> LED geht an (andere LEDs nicht beeinflusst)
GPIO_D_CLR			equ	(GPIOD_BASE + 0x1A)		; Bei 1 an entsprechendem Bit --> LED geht aus (andere LEDs nicht beeinflusst)
	
; Statusregister des Hardware-Timers:
TIMER				equ (TIM2_BASE + 0x24)   ; CNT : current time stamp (32 bit),  resolution
TIM2_PSC			equ (TIM2_BASE + 0x28)   ; Prescaler  resolution
TIM2_ERG			equ (TIM2_BASE + 0x14)   ; 16 Bit register, Bit 0 : 1 Restart Timer


    EXTERN initITSboard
    EXTERN GUI_init
	EXTERN TP_Init
	EXTERN initTimer
	EXTERN lcdSetFont
	EXTERN lcdGotoXY      		; TFT goto x y function
	EXTERN lcdPrintS			; TFT output function	
    EXTERN lcdPrintC            ; TFT output one character		
	EXTERN Delay				; Delay (ms) function


;********************************************
; Data section, aligned on 4-byte boundery
;********************************************
	AREA MyData, DATA, align = 2

DEFAULT_BRIGHTNESS	DCW     800
MY_TEXT				DCB		"HOLD down different buttons from S0 to S7 and watch D8 to D15.", 0

;********************************************
; Code section, aligned on 8-byte boundery
;********************************************
	AREA |.text|, CODE, READONLY, ALIGN = 3


;--------------------------------------------
; main subroutine
;--------------------------------------------
	EXPORT main [CODE]
	
main	PROC

		; Initialisierung der HW
		BL		initITSboard
		ldr   	r1, =DEFAULT_BRIGHTNESS
		ldrh 	r0, [r1]
		bl   	GUI_init
		bl  	initTimer
		ldr 	R1,=TIM2_PSC   			; Set pre scaler such that 1 timer tick represents 10 us
		mov 	R0,#(90*10-1) 
		strh	R0,[R1]
		ldr 	R1,=TIM2_ERG   			; Restart timer	
		mov		R0,#0x01
		strh	R0,[R1]					; Set UG Bit
		MOV 	R0, #24					; Schriftgröße
		bl  	lcdSetFont

		; Ihre Initialisierung

		; Simple test code
		LDR 	R0,=MY_TEXT
		BL  	lcdPrintS
superloop
		; read buttons 
		LDR		R0,=GPIO_F_PIN		
		ldrh	R0,[R0]				; 16-Bit-Register der Taster einlesen 
		and		R0,#0xFF   			; set bit 31 to 8 of R0 to 0 ; bit 7 to 0 do not change (nur relevante Bits werden mitgenommen)
		; bit i for R0 is 1 <=> button S<i> not pressed (for 0 <= i <= 7)
		; bit i for R0 is 0 <=> button S<i>     pressed (for 0 <= i <= 7)
		
		; switch LEDs off (button s<i> not pressed : LED D<�+8> switched off (for 0 <= i <= 7)
		LDR		R1,=GPIO_D_CLR
		str		R0,[R1]
		
		; switch LEDs on (button s<i>      pressed : LED D<�+8> switched on  (for 0 <= i <= 7)
		eor		R0,R0,#0xFF       ; toogle bit 0 to 7 of R1
		LDR		R1,=GPIO_D_SET
		str		R0,[R1]	

		LDR		R2,=0x00400000

wait_loop
		SUBS	R2,R2,#1				; Zähler herunterzählen und Flags setzen
		BNE		wait_loop				; Wiederholen, bis R2 == 0

		BAL		superloop				; End of superloop
		ENDP

		ALIGN
		END