;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Joscha und Yasin	
;* Description        : Stoppuhr Aufgabe Wochen 7 - 9
;
;*******************************************************************************

; Vorgegebene Konstanten: 
PERIPH_BASE     	equ	0x40000000                 ;Peripheral base address
AHB1PERIPH_BASE 	equ	(PERIPH_BASE + 0x00020000)
APB1PERIPH_BASE     equ PERIPH_BASE

GPIOD_BASE			equ	(AHB1PERIPH_BASE + 0x0C00)
GPIOF_BASE			equ	(AHB1PERIPH_BASE + 0x1400)
TIM2_BASE           equ (APB1PERIPH_BASE + 0x0000)
	
GPIO_F_PIN        	equ	(GPIOF_BASE + 0x10)		; Adresse zum Auslesen des aktuellen Zustand der Taster 

GPIO_D_PIN			equ	(GPIOD_BASE + 0x10)		; Auslesen von aktuellen Zustand von LEDs
GPIO_D_SET			equ (GPIOD_BASE + 0x18)		; Bei 1 an entsprechendem Bit --> LED geht an (andere LEDs nicht beeinflusst)
GPIO_D_CLR			equ	(GPIOD_BASE + 0x1A)		; Bei 1 an entsprechendem Bit --> LED geht aus (andere LEDs nicht beeinflusst)
	
; Statusregister des Hardware-Timers:
TIMER				equ (TIM2_BASE + 0x24)   ; CNT : current time stamp (32 bit),  resolution
TIM2_PSC			equ (TIM2_BASE + 0x28)   ; Prescaler  resolution
TIM2_ERG			equ (TIM2_BASE + 0x14)   ; 16 Bit register, Bit 0 : 1 Restart Timer

; Bitmasken für die Taster:
BUTTON_5			equ 0x20
BUTTON_6			equ 0x40
BUTTON_7			equ 0x80
BUTTONS_MASK		equ 0xE0

; Zustände:
INIT				equ	0
RUNNING				equ	1
HOLD				equ	2

; Bitmasken für LEDs:
LED_D8				equ 0x01
LED_D9				equ 0x02
ALL_LED_MASK		equ 0xFF				; Löschen der LEDs

; Zeitkonstanten für Moduloberechnung: 
TICKS_PER_10MS		equ	1000 				; (10 ms = nn)
TICKS_PER_SEC		equ	100000 				; (1 s = ss)
TICKS_PER_MIN		equ 6000000				; (1 min = mm) 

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
MY_TEXT				DCB		"Mal schauen, welcher Schalter gedrueckt wird.", 0
TIME_TEST			DCB		"00:00.00", 0
TIME_TEST2			DCB		"11:11.11", 0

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

		; Display testen
		LDR 	R0,=MY_TEXT
		BL  	lcdPrintS

		MOV		R0, #0
		MOV		R1, #3
		BL		lcdGotoXY
		LDR		R0, =TIME_TEST
		MOV		R1, #3
		STRB	R1, [R0, #4]
		BL		lcdPrintS

		MOV		R0, #12
		MOV		R1, #3
		BL		lcdGotoXY
		MOV		R0, #'!'
		BL		lcdPrintC

superloop
		BL		read_buttons
		BL		turnOff_leds
		BL		update_leds

		BAL		superloop
		ENDP							; Schließt main PROC sauber ab

;--------------------------------------------
; read_buttons
; Zweck:  Liest Taster S5..S7 (Active-Low) ein und liefert Maske (1 = gedrückt).
; Input:  keine
; Output: R0 = Bitmaske (Bit 5 = S5, Bit 6 = S6, Bit 7 = S7; LR unverändert)
;--------------------------------------------
read_buttons	PROC
		NOP
		ldr		R0, =GPIO_F_PIN
		LDRH	R0, [R0]				; 16-Bit-Register der Taster einlesen
		AND		R0, R0, #ALL_BUTTONS_MASK	; Nur relevante Bits werden mitgenommen
		EOR		R0, R0, #ALL_BUTTONS_MASK	; Bits invertieren (0 -> 1 für gedrückt)
		BX		LR
		ENDP

update_leds		PROC
		NOP
		LDR		R1,=GPIO_D_SET
		strh	R0,[R1]
		BX		LR
		ENDP

turnOff_leds	PROC
		NOP
		MOV		R2, #0xFF				
		LDR		R1, =GPIO_D_CLR
		STRH	R2, [R1]
		BX		LR
		ENDP

ALIGN
END