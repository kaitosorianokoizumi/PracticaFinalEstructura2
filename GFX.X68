*-------------------------------------------------------------------------------
; SPRITES. Se cargan de DATA/SPRITES.BIN
; Generado con TOOLS/GENERAR_RECURSOS
; formato:
;   .W número de sprites
;   .L desplazamiento de cada sprite desde el inicio del fichero
;   Cada SPRITE: GRUPOS { .W COLOR, .W N, N*(.B X, .B Y, .B W, .B H) }, .W 0
; Los rectángulos se juntan por color para cambiarlo las veces mínimas.
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
CARGAR_SPRITES
; Carga el fichero de SPRITES en memoria. Si falta manda un aviso y termina.
; INPUT    : NADA
; OUTPUT   : "MEMORIA_SPRITES"
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2/A1,-(A7)
            MOVE.B  #50,D0                      ; Cierra ficheros anteriores
            TRAP    #15
            MOVE.B  #51,D0                      ; Abre fichero existente
            LEA     .NOMBRE,A1
            TRAP    #15
            TST.W   D0
            BNE     .ERROR
            MOVE.B  #53,D0                      ; Lee el fichero entero
            LEA     MEMORIA_SPRITES,A1
            MOVE.L  #TAMANO_MAXIMO_SPRITES,D2
            TRAP    #15
            CMP.W   #2,D0                       ; 0=todo bien, 1=fin de fichero
            BGE     .ERROR
            MOVE.B  #56,D0
            TRAP    #15
            MOVEM.L (A7)+,D0-D2/A1
            RTS

.ERROR      LEA     .MENSAJE,A1
            MOVE.B  #13,D0
            TRAP    #15
            MOVE.B  #9,D0                       ; Si no hay SPRITES, no hay juego
            TRAP    #15

.NOMBRE                 DC.B    'DATA/SPRITES.BIN',0
.MENSAJE                DC.B    'ERROR: NO SE PUEDE LEER DATA/SPRITES.BIN',0
            DS.W    0

*-------------------------------------------------------------------------------
DIBUJAR_SPRITE
; Dibuja un SPRITE
; INPUT    : D0.W = NUMERO DE SPRITE
;            D1.W = X del anclaje, D2.W = Y del anclaje
;            D3.W = sentido (1 normal, -1 espejado)
;            A1   = paleta (tabla de colores .L)
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D7/A0-A5,-(A7)
            MOVEQ   #ESCALA_SPRITE,D6           ; Celdas de 4 PIXELS

DIBUJAR_RECTANGULOS
            MOVE.W  D1,A2                       ; Anclaje
            MOVE.W  D2,A3
            MOVE.W  D3,A4
            LEA     MEMORIA_SPRITES,A0
            LSL.W   #2,D0
            MOVE.L  2(A0,D0.W),D0               ; Desplazamiento del SPRITE
            ADD.L   D0,A0

.GRUPO      MOVE.W  (A0)+,D1                    ; Color (0 = fin)
            BEQ     .FIN
            LSL.W   #2,D1
            MOVE.L  (A1,D1.W),D1
            JSR     FIJAR_COLOR
            MOVE.W  (A0)+,D0                    ; Número de rectángulos
            SUBQ.W  #1,D0
            MOVE.W  D0,A5

.SIGUIENTE  MOVE.B  (A0)+,D1                    ; X en celdas, incluye signo
            EXT.W   D1
            MOVE.B  (A0)+,D2                    ; Y en celdas, incluye signo
            EXT.W   D2
            CLR.W   D3
            MOVE.B  (A0)+,D3                    ; Width
            CLR.W   D4
            MOVE.B  (A0)+,D4                    ; Height
            CMP.W   #0,A4                       ; Mirror: X' = -X - ancho
            BGT     .ESCALAR
            NEG.W   D1
            SUB.W   D3,D1

.ESCALAR    LSL.W   D6,D1
            LSL.W   D6,D2
            LSL.W   D6,D3
            LSL.W   D6,D4
            ADD.W   A2,D1
            ADD.W   A3,D2
            ADD.W   D1,D3
            ADD.W   D2,D4
            SUBQ.W  #1,D3                       ; La tarea 87 incluye el último
            SUBQ.W  #1,D4
            MOVE.B  #87,D0
            TRAP    #15
            MOVE.W  A5,D0
            SUBQ.W  #1,A5
            DBRA    D0,.SIGUIENTE
            BRA     .GRUPO
.FIN        MOVEM.L (A7)+,D0-D7/A0-A5
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_TEXTO
; Dibuja un texto (o un rótulo pequeño) con celdas de 2 píxeles
; INPUT    : D0.W = SPRITE, D1.W = X, D2.W = Y, A1 = PALETA (CAJA, LETRA)
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D7/A0-A5,-(A7)
            MOVEQ   #1,D6
            MOVEQ   #1,D3
            BRA     DIBUJAR_RECTANGULOS

*-------------------------------------------------------------------------------
DIBUJAR_TEXTO_ESCALADO
; Es como DIBUJAR_TEXTO pero con la escala indicada en D6
; INPUT    : D0.W = SPRITE, D1.W = X, D2.W = Y, D6.W = ESCALA, A1 = PALETA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D7/A0-A5,-(A7)           ; Es la misma pila que DIBUJAR_SPRITE
            MOVEQ   #1,D3
            BRA     DIBUJAR_RECTANGULOS

*-------------------------------------------------------------------------------
DIBUJAR_NUMERO
; Dinuja un número cifra a cifra con celdas de 2^D6 PIXELS
; INPUT    : D0.W = VALOR, D5.W = CIFRAS, D1.W = X IZQUIERDA, D2.W = Y,
;            D6.W = escala (1 o 2), A1 = paleta
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D7/A0-A2,-(A7)
            MOVE.W  D1,D7                       ; D7 = X de la cifra
            MOVE.W  D5,D1
            LEA     TEXTO_NUMERO,A2
            EXG     A1,A2
            JSR     NUMERO_A_TEXTO
            EXG     A1,A2
            SUBQ.W  #1,D5
.BUCLE      CLR.W   D0
            MOVE.B  (A2)+,D0
            SUB.W   #'0',D0
            ADD.W   #TEXTO_CIFRA_0,D0
            MOVE.W  D7,D1
            BSR     DIBUJAR_TEXTO_ESCALADO
            MOVEQ   #6,D0                       ; AVANCE: 6 celdas
            LSL.W   D6,D0
            ADD.W   D0,D7
            DBRA    D5,.BUCLE
            MOVEM.L (A7)+,D0-D7/A0-A2
            RTS

*-------------------------------------------------------------------------------
; PALETAS. INDICE DE COLOR DEL SPRITE
*-------------------------------------------------------------------------------
;                  -      PIEL       SOMBRA     ROPA       SOMBRA
;                         CINTURON   PELO       CINTA      CONTORNO
PALETA_JUGADOR_1        DC.L    0,$0088B8F0,$005A80C0,$002030D0,$00181880
            DC.L    $00202020,$00101830,$0000D0FF,$00000000
PALETA_JUGADOR_2        DC.L    0,$0070A0D8,$004870A8,$00D06020,$00803810
            DC.L    $00202020,$0030D0F0,$00F0F0F0,$00000000
PALETA_MINION           DC.L    0,$0060C080,$00409060,$00803868,$00481838
            DC.L    $00202020,$00201020,$002020E0,$00000000

; Paletas de texto
PALETA_TEXTO_NORMAL     DC.L    0,COLOR_PANEL,COLOR_BLANCO
PALETA_TEXTO_ELEGIDO    DC.L    0,COLOR_AMARILLO,COLOR_NEGRO
PALETA_TEXTO_AMARILLO   DC.L    0,COLOR_PANEL,COLOR_AMARILLO
PALETA_TEXTO_ROJO       DC.L    0,COLOR_PANEL,COLOR_ROJO
PALETA_ROTULOS          DC.L    0,$0040F0FF,$00180830,$000080FF
