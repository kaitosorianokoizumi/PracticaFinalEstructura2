*-------------------------------------------------------------------------------
; FONDO ANIMADO: Cielo al atardecer, sol animado y nubes animadas.
; Todo depende de "RELOJ_FONDO", que avanza cada tic.
*-------------------------------------------------------------------------------

ALTURA_HORIZONTE                EQU     300     ; Línea del horizonte
ALTURA_MUELLE                   EQU     384     ; Inicio del 'muelle'

*-------------------------------------------------------------------------------
DIBUJAR_FONDO
; Dibuja el fondo completo cubriendo la pantalla completa
; INPUT    : "RELOJ_FONDO"
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D7/A0,-(A7)
            JSR     DIBUJAR_CIELO
            JSR     DIBUJAR_SOL
            JSR     DIBUJAR_MAR
            JSR     DIBUJAR_NUBES
            JSR     DIBUJAR_MUELLE
            MOVEM.L (A7)+,D0-D7/A0
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_CIELO
; Degradado del cielo en rectángulos
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : D0-D4,A0
*-------------------------------------------------------------------------------

            LEA     .TABLA,A0
            CLR.W   D2                          ; Y inicial del rectángulo
.BUCLE      MOVE.W  (A0)+,D4                    ; Y final (0 = fin de tabla)
            BEQ     .FIN
            MOVE.L  (A0)+,D1
            JSR     FIJAR_COLOR
            CLR.W   D1
            MOVE.W  #ANCHO_PANTALLA,D3
            JSR     RECTANGULO
            MOVE.W  D4,D2
            BRA     .BUCLE
.FIN        RTS

.TABLA                  DC.W    50
            DC.L    $00502040
            DC.W    95
            DC.L    $0068286A
            DC.W    135
            DC.L    $00703898
            DC.W    175
            DC.L    $006848C8
            DC.W    210
            DC.L    $005060E8
            DC.W    245
            DC.L    $003880F8
            DC.W    275
            DC.L    $0038A0FF
            DC.W    ALTURA_HORIZONTE
            DC.L    $0050C0FF
            DC.W    0

*-------------------------------------------------------------------------------
DIBUJAR_SOL
; Sol con rayos. Su altura sigue una onda triangular muy lenta.
; INPUT    : "RELOJ_FONDO"
; OUTPUT   : "SOL_Y"
; MODIFICA : D0-D5
*-------------------------------------------------------------------------------

            MOVE.W  (RELOJ_FONDO),D5
            LSR.W   #3,D5
            AND.W   #127,D5                     ; 0...127
            CMP.W   #64,D5
            BLT     .CENTRO
            SUB.W   #127,D5                     ; Bajada: 63...0
            NEG.W   D5
.CENTRO     ADD.W   #232,D5                     ; Centro entre 232 y 295
            MOVE.W  D5,(SOL_Y)
            MOVE.W  (RELOJ_FONDO),D0            ; Rayos: un radio 62...69
            LSR.W   #2,D0
            AND.W   #7,D0
            ADD.W   #62,D0
            MOVE.L  #$0060C8FF,D1
            JSR     FIJAR_COLOR
            JSR     .DISCO
            MOVE.L  #$0090F0FF,D1
            JSR     FIJAR_COLOR
            MOVE.W  #50,D0

.DISCO      MOVE.W  #ANCHO_PANTALLA/2,D1        ; Disco de radio D0 en (320,D5)
            MOVE.W  D1,D3
            SUB.W   D0,D1
            ADD.W   D0,D3
            MOVE.W  D5,D2
            MOVE.W  D2,D4
            SUB.W   D0,D2
            ADD.W   D0,D4
            JSR     ELIPSE
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_MAR
; Mar que tapa el sol bajo el horizonte y reflejos que oscilan
; INPUT    : "RELOJ_FONDO"
; OUTPUT   : NADA
; MODIFICA : D0-D6,A0
*-------------------------------------------------------------------------------

            MOVE.L  #$00582850,D1               ; El agua
            JSR     FIJAR_COLOR
            CLR.W   D1
            MOVE.W  #ALTURA_HORIZONTE,D2
            MOVE.W  #ANCHO_PANTALLA,D3
            MOVE.W  #ALTURA_MUELLE,D4
            JSR     RECTANGULO
            MOVE.L  #$0040A8F8,D1               ; Dibujo de los reflejos del sol
            JSR     FIJAR_COLOR
            MOVE.W  #7,D6
            MOVE.W  #ALTURA_HORIZONTE+4,D2
            LEA     .OLEAJE,A0
.BUCLE      MOVE.W  (RELOJ_FONDO),D0            ; Cambio de fase en cada línea
            LSR.W   #2,D0
            ADD.W   D6,D0
            ADD.W   D6,D0
            ADD.W   D6,D0
            AND.W   #7,D0
            CLR.W   D5
            MOVE.B  (A0,D0.W),D5                ; Dezplazamiento 0...16
            MOVE.W  D6,D0
            LSL.W   #3,D0
            ADD.W   #16,D0
            ADD.W   D5,D0
            MOVE.W  #ANCHO_PANTALLA/2,D1
            SUB.W   D0,D1
            ADD.W   D5,D1
            MOVE.W  #ANCHO_PANTALLA/2,D3
            ADD.W   D0,D3
            SUB.W   D5,D3
            MOVE.W  D2,D4
            ADDQ.W  #3,D4
            JSR     RECTANGULO
            ADD.W   #10,D2
            DBRA    D6,.BUCLE
            RTS

.OLEAJE                 DC.B    0,4,9,14,16,14,9,4
            DS.W    0

*-------------------------------------------------------------------------------
DIBUJAR_NUBES
; Las nubes, que son un grupo de bolas conjuntas y para añadir efecto, primero
; se dibuja el tono de sombra y después encima el mismo conjunto pero con un
; color más clarito
; INPUT    : "RELOJ_FONDO"
; OUTPUT   : NADA
; MODIFICA : D0-D7,A0-A1
*-------------------------------------------------------------------------------

            LEA     .TABLA,A0
            MOVE.W  #2,D6
.BUCLE      CLR.L   D5
            MOVE.W  (RELOJ_FONDO),D5
            MOVE.W  (A0)+,D0                    ; Divisor de velocidad en BITS
            LSR.W   D0,D5
            ADD.W   (A0)+,D5                    ; Posición inicial
            DIVU    #840,D5
            SWAP    D5
            SUB.W   #160,D5                     ; D5 = X de la nube
            MOVE.W  (A0)+,D7                    ; D7 = Y de la nube
            MOVE.L  #$00B088E0,D1               ; Sombra
            JSR     FIJAR_COLOR
            JSR     .BOLAS
            SUBQ.W  #5,D7                   ; Luz
            MOVE.L  #$00D8C8FF,D1
            JSR     FIJAR_COLOR
            JSR     .BOLAS
            DBRA    D6,.BUCLE
            RTS
.BOLAS      LEA     .FORMA,A1
            MOVEQ   #5,D0                   ; Las seis bolas que forman la nube
.BOLA       MOVE.W  D5,D1
            ADD.W   (A1)+,D1
            MOVE.W  D7,D2
            ADD.W   (A1)+,D2
            MOVE.W  D5,D3
            ADD.W   (A1)+,D3
            MOVE.W  D7,D4
            ADD.W   (A1)+,D4
            JSR     ELIPSE
            DBRA    D0,.BOLA
            RTS
.FORMA                  DC.W    0,12,44,40   ; X0,Y0,X1,Y1 de cada bola
            DC.W    20,0,62,38
            DC.W    44,-10,92,36
            DC.W    74,2,112,38
            DC.W    94,14,134,40
            DC.W    16,18,118,44
.TABLA                  DC.W    1,90,82      ; El desplazamiento, fase y altura
            DC.W    2,430,128
            DC.W    3,700,92

*-------------------------------------------------------------------------------
DIBUJAR_MUELLE
; Suelo
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : D0-D5
*-------------------------------------------------------------------------------

            MOVE.L  #$00284878,D1
            JSR     FIJAR_COLOR
            CLR.W   D1
            MOVE.W  #ALTURA_MUELLE,D2
            MOVE.W  #ANCHO_PANTALLA,D3
            MOVE.W  #ALTO_PANTALLA,D4
            JSR     RECTANGULO
            MOVE.L  #$00183050,D1               ; Juntas horizontales
            JSR     FIJAR_COLOR
            CLR.W   D1
            MOVE.W  #ANCHO_PANTALLA,D3
            MOVE.W  #ALTURA_MUELLE,D2
            MOVE.W  #ALTURA_MUELLE+6,D4
            JSR     RECTANGULO
            MOVE.W  #418,D2
            MOVE.W  #421,D4
            JSR     RECTANGULO
            MOVE.W  #456,D2
            MOVE.W  #459,D4
            JSR     RECTANGULO
            MOVE.W  #7,D5
; Los postes para darle un efecto mas a muelle
.POSTES     MOVE.W  D5,D1
            MULU    #90,D1
            ADD.W   #4,D1
            MOVE.W  D1,D3
            ADD.W   #10,D3
            MOVE.W  #ALTURA_MUELLE-22,D2
            MOVE.W  #ALTURA_MUELLE,D4
            JSR     RECTANGULO
            DBRA    D5,.POSTES
            RTS
