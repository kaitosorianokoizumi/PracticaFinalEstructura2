*-------------------------------------------------------------------------------
; UTILIDADES: colores, rectángulos, elipses y números
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
FIJAR_COLOR
; Fija el mismo color para el borde y el relleno
; INPUT    : D1.L = COLOR $00BBGGRR
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.L  D0,-(A7)
            MOVE.B  #80,D0
            TRAP    #15
            MOVE.B  #81,D0
            TRAP    #15
            MOVE.L  (A7)+,D0
            RTS

*-------------------------------------------------------------------------------
RECTANGULO
; Rectángulo relleno con el color actual
; INPUT    : D1.W X0, D2.W Y0, D3.W X1, D4.W Y1
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.L  D0,-(A7)
            MOVE.B  #87,D0
            TRAP    #15
            MOVE.L  (A7)+,D0
            RTS

*-------------------------------------------------------------------------------
ELIPSE
; Elipse rellena con el color actual
; INPUT    : D1.W X0, D2.W Y0, D3.W X1, D4.W Y1
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.L  D0,-(A7)
            MOVE.B  #88,D0
            TRAP    #15
            MOVE.L  (A7)+,D0
            RTS

*-------------------------------------------------------------------------------
LINEA
; Linea con el color de borde actual
; INPUT    : D1.W X0, D2.W Y0, D3.W X1, D4.W Y1
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.L  D0,-(A7)
            MOVE.B  #84,D0
            TRAP    #15
            MOVE.L  (A7)+,D0
            RTS

*-------------------------------------------------------------------------------
NUMERO_A_TEXTO
; Convierte un número en cifras decimales con ceros a la izquierda
; INPUT    : D0.W = VALOR, D1.W = NUMERO DE CIFRAS, A1 = DESTINO
; OUTPUT   : CIFRAS ESCRITAS EN (A1)
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2/A1,-(A7)
            ADD.W   D1,A1                       ; Se escribe de derecha a izquierda
            AND.L   #$FFFF,D0
            SUBQ.W  #1,D1

.BUCLE      DIVU    #10,D0
            SWAP    D0                          ; Resto en la palabra baja
            MOVE.B  D0,D2
            ADD.B   #'0',D2
            MOVE.B  D2,-(A1)
            CLR.W   D0
            SWAP    D0                          ; Cociente
            DBRA    D1,.BUCLE
            MOVEM.L (A7)+,D0-D2/A1
            RTS
