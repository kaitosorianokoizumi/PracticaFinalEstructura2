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
            JSR KBINIT
            RTS

; ----------------------------------------------------------
KBINIT
; INICIALIZA LAS VARIABLES DEL TECLADO
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
; ----------------------------------------------------------

            CLR.B   (KBVAL)
            CLR.B   (KBEDGE)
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
            MOVE.B  #33, D0
            MOVE.L  #SCRWIDTH<<16|SCRHEIGH, D1
            TRAP    #15
            
            ; MODO VENTANA
            MOVE.L  #1, D1
            TRAP    #15
            
            ; LIMPIAR
            MOVE.B  #11, D0
            MOVE.W  #$FF00, D1
            TRAP    #15
            
            ; INICIALIZAR EL DOBLE BUFFER
            MOVE.B  #92, D0
            MOVE.B  #17, D1
            TRAP    #15
                        
            MOVEM.L (A7)+,D0-D1
            RTS
; ----------------------------------------------------------

; ----------------------------------------------------------
DETECTKB
; DETECTA LOS INPUTS DEL TECLADO
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : KBVAL, KBEDGE
; ----------------------------------------------------------

            MOVEM.L D0-D3, -(A7)
            
            ; Consultamos el estado de las 4 teclas de movimiento
            MOVE.L  #(KEYW<<24)|(KEYA<<16)|(KEYS<<8)|(KEYD), D1
            MOVE.B  #19, D0
            TRAP    #15
            
            ; Convertimos el resultado al formato deseado
            CLR.B   D2
            JSR     .PACK
            
            ; Calculamos KBEDGE
            MOVE.B  (KBVAL), D0
            NOT.B   D0
            AND.B   D2, D0
            MOVE.B  D0, (KBEDGE)
            
            ; Guardamos KBVAL
            MOVE.B  D2, (KBVAL)
            
            
            MOVEM.L (A7)+, D0-D3
            RTS
            ; Subrutina para mover los bits de la deteccion del teclado 
            ; al principio: si las 4 teclas del trap estuvieran pulsadas
            ; devolveria 111...111. Con .PACK lo convertimos en 1111
.PACK
            MOVE.W  #3, D3
.LOOP
            LSL.L   #8, D1
            ROXL.B  #1, D2
            DBRA.W  D3, .LOOP
            RTS



            
            



*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
