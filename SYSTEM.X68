*-----------------------------------------------------------
; SYSTEM
*-----------------------------------------------------------

; ----------------------------------------------------------
SYSINIT
; INICIALIZA EL SISTEMA
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
; ----------------------------------------------------------

            JSR SCRINIT
            
            RTS
            
; ----------------------------------------------------------            
SCRINIT
; INICIALIZAR PANTALLA. PONER LA RESOLUCION CORRECTA, 
; EL MODO VENTANA, LIMPIAR LA PANTALLA E INICIALIZAR
; EL DOBLE BUFFER
; INPUT     : NADA
; OUTPUT    : NADA
; MODIFICA  : NADA
; ----------------------------------------------------------   
            
            MOVEM.L D0-D1, -(A7)
            
            ; RESOLUCION
            MOVE.B #33, D0
            MOVE.L #SCRWIDTH<<16|SCRHEIGH, D1
            TRAP #15
            
            ; MODO VENTANA
            MOVE.L #1, D1
            TRAP #15
            
            ; LIMPIAR
            MOVE.B #11, D0
            MOVE.W #$FF00, D1
            TRAP #15
            
            ; INICIALIZAR EL DOBLE BUFFER
            MOVE.B #92, D0
            MOVE.B #17, D1
            TRAP #15
                        
            MOVEM.L (A7)+,D0-D1
            RTS
; ----------------------------------------------------------

; ----------------------------------------------------------
DETECTKB
; DETECTA LOS INPUTS DEL TECLADO
; INPUT    : NADA
; OUTPUT   : 
;           BIT 0 D7: W PULSADO
;           BIT 1 D7: A PULSADO
;           BIT 2 D7: S PULSADO
;           BIT 3 D7: D PULSADO
; MODIFICA : NADA
; ----------------------------------------------------------

            MOVEM.L D0-D1, -(A7)
            
            ; Comprobar tecla W
            MOVE.B  #19, D0                 ; Tarea 19: consultar estado de tecla
            MOVE.L  #TECLA_ARR, D1          ; Tecla a comprobar
            TRAP    #15
            BTST.L  #0, D1                  ; Bit 0 = 1 significa tecla pulsada
            BEQ     .W_NOT_PRESSED
            BSET    #0, D7                  ; Bit 0 D7 = 1 si W se ha detectado
            BRA     .DETECT_A
.W_NOT_PRESSED
            BCLR    #0, D7
            
            
.DETECT_A
            ; Comprobar tecla A
            MOVE.B  #19, D0                 ; Tarea 19: consultar estado de tecla
            MOVE.L  #TECLA_IZQ, D1          ; Tecla a comprobar
            TRAP    #15
            BTST.L  #0, D1                  ; Bit 0 = 1 significa tecla pulsada
            BEQ     .A_NOT_PRESSED
            BSET    #1, D7                  ; Bit 1 D7 = 1 si W se ha detectado
            BRA     .DETECT_S
.A_NOT_PRESSED
            BCLR    #1, D7
            
            
.DETECT_S   
            ; Comprobar tecla A
            MOVE.B  #19, D0                 ; Tarea 19: consultar estado de tecla
            MOVE.L  #TECLA_ABA, D1          ; Tecla a comprobar
            TRAP    #15
            BTST.L  #0, D1                  ; Bit 0 = 1 significa tecla pulsada
            BEQ     .S_NOT_PRESSED
            BSET    #2, D7                  ; Bit 2 D7 = 1 si W se ha detectado
            BRA     .DETECT_D
.S_NOT_PRESSED
            BCLR    #2, D7
            
            
.DETECT_D
            ; Comprobar tecla D
            MOVE.B  #19, D0                 ; Tarea 19: consultar estado de tecla
            MOVE.L  #TECLA_DER, D1          ; Tecla a comprobar
            TRAP    #15
            BTST.L  #0, D7                  ; Bit 0 = 1 significa tecla pulsada
            BEQ     .D_NOT_PRESSED
            BSET    #3, D7                  ; Bit 2 D7 = 1 si W se ha detectado
            BRA     .ENDKB
.D_NOT_PRESSED
            BCLR    #3, D1
.ENDKB
            
            MOVEM.L (A7)+, D0-D1



            
            


*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
