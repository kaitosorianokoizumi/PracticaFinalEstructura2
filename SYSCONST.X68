*-----------------------------------------------------------
;CONSTANTES DEL SISTEMA
*-----------------------------------------------------------
;-- CONSTANTES DE LA PANTALLA --

SCRWIDTH    EQU 800
SCRHEIGH    EQU 600

;-- CONSTANTES DEL FRAMERATE --

FPS         EQU 60
WAITTIME    EQU 100/FPS

;-- CONSTANTES DEL TECLADO --

; Codigos ASCII de las teclas necesarias
             
KEYW            EQU     'W'
KEYA            EQU     'A'       
KEYS            EQU     'S'            
KEYD            EQU     'D'

; Bits de KBVAL en los que se guarda cada tecla

BITKEYW         EQU     3
BITKEYA         EQU     2
BITKEYS         EQU     1
BITKEYD         EQU     0             








*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
