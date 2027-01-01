*-------------------------------------------------------------------------------
; MARCADORES: FPS, vida, energía, asaltos, tiempo y mensajes
*-------------------------------------------------------------------------------

ANCHO_BARRA                     EQU     VIDA_MAXIMA*2     ; Width de las barras
BARRA_VIDA_Y                    EQU     26

*-------------------------------------------------------------------------------
DIBUJAR_MARCADORES
; Barras de vida y energía, nombres, rondas ganadas y cronómetro.
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D7/A0-A1,-(A7)
            LEA     DATOS_JUGADOR_1,A0
            MOVE.W  #20,D5
            MOVE.W  #146,(MARCAS_ASALTO_X)
            JSR     DIBUJAR_BARRAS
            LEA     PALETA_TEXTO_NORMAL,A1
            MOVE.W  #TEXTO_JUGADOR_1,D0
            MOVE.W  #74,D1
            MOVE.W  #67,D2
            JSR     DIBUJAR_TEXTO
            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO)
            BNE     .DUELO
            JSR     MARCADOR_HORDA              ; Sustituye al rival y al reloj
            BRA     .FIN

.DUELO      LEA     DATOS_JUGADOR_2,A0
            MOVE.W  #ANCHO_PANTALLA-20-ANCHO_BARRA,D5
            MOVE.W  #464,(MARCAS_ASALTO_X)
            JSR     DIBUJAR_BARRAS
            LEA     PALETA_TEXTO_NORMAL,A1
            MOVE.W  #TEXTO_JUGADOR_2,D0
            MOVE.W  #ANCHO_PANTALLA-74,D1
            MOVE.W  #67,D2
            JSR     DIBUJAR_TEXTO
            JSR     DIBUJAR_CRONOMETRO

.FIN        MOVEM.L (A7)+,D0-D7/A0-A1
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_CRONOMETRO
; Cronómetro. Se incluye el detallito de que se pone en rojo los últimos 10s.
; INPUT    : "TIEMPO_RESTANTE"
; OUTPUT   : NADA
; MODIFICA : D0-D6/A1
*-------------------------------------------------------------------------------

            MOVE.L  #COLOR_AMARILLO,D1          ; Marco del cronómetro
            JSR     FIJAR_COLOR
            MOVE.W  #ANCHO_PANTALLA/2-34,D1
            MOVE.W  #12,D2
            MOVE.W  #ANCHO_PANTALLA/2+34,D3
            MOVE.W  #60,D4
            JSR     RECTANGULO
            MOVE.L  #COLOR_PANEL,D1
            JSR     FIJAR_COLOR
            MOVE.W  #ANCHO_PANTALLA/2-30,D1
            MOVE.W  #16,D2
            MOVE.W  #ANCHO_PANTALLA/2+30,D3
            MOVE.W  #56,D4
            JSR     RECTANGULO
            MOVE.W  (TIEMPO_RESTANTE),D0        ; En segundos y redondeo hacia arriba
            EXT.L   D0
            ADD.L   #FRAMES_PER_SECOND-1,D0
            DIVU    #FRAMES_PER_SECOND,D0
            LEA     PALETA_TEXTO_NORMAL,A1
            CMP.W   #10,D0
            BGT     .DIBUJAR
            LEA     PALETA_TEXTO_ROJO,A1

.DIBUJAR    MOVEQ   #2,D5                       ; Dos cifras max
            MOVEQ   #2,D6                       ; Duplica el tamaño
            MOVE.W  #ANCHO_PANTALLA/2-22,D1
            MOVE.W  #22,D2
            JSR     DIBUJAR_NUMERO
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_BARRAS
; Barras de vida, de energía y marca de rondas de un luchador
; INPUT    : A0 = LUCHADOR, D5.W = X IZQUIERDA DE LAS BARRAS
; OUTPUT   : NADA
; MODIFICA : D0-D4,D6-D7
*-------------------------------------------------------------------------------

            MOVE.L  #COLOR_PANEL,D1           ; Marco de la barra
            JSR     FIJAR_COLOR
            MOVE.W  D5,D1
            SUBQ.W  #3,D1
            MOVE.W  #BARRA_VIDA_Y-3,D2
            MOVE.W  D5,D3
            ADD.W   #ANCHO_BARRA+3,D3
            MOVE.W  #BARRA_VIDA_Y+35,D4
            JSR     RECTANGULO
            MOVE.L  #COLOR_ROJO,D1            ; Muestra la vida perdida en rojo
            JSR     FIJAR_COLOR
            MOVE.W  D5,D1
            MOVE.W  #BARRA_VIDA_Y,D2
            MOVE.W  D5,D3
            ADD.W   #ANCHO_BARRA,D3
            MOVE.W  #BARRA_VIDA_Y+18,D4
            JSR     RECTANGULO
            MOVE.W  LUCHADOR_VIDA(A0),D6      ; Mustra la vida que queda en verde
            BLE     .ENERGIA
            ADD.W   D6,D6
            MOVE.L  #COLOR_VERDE,D1
            JSR     FIJAR_COLOR
            MOVE.W  D5,D1
            MOVE.W  D5,D3
            ADD.W   D6,D3
            JSR     RECTANGULO

.ENERGIA    MOVE.W  LUCHADOR_ENERGIA(A0),D6    ; Barra de energía
            BLE     .VICTORIAS
            MOVE.L  #COLOR_GRIS,D1             ; Se muestra gris hasta poder
                                               ; lanzar la bola
            CMP.W   #COSTE_ONDA,D6
            BLT     .COLOR
            MOVE.L  #COLOR_AZUL,D1

.COLOR      JSR     FIJAR_COLOR
            ADD.W   D6,D6
            MOVE.W  D5,D1
            MOVE.W  #BARRA_VIDA_Y+23,D2
            MOVE.W  D5,D3
            ADD.W   D6,D3
            MOVE.W  #BARRA_VIDA_Y+31,D4
            JSR     RECTANGULO

; La victorias de ronda de cada luchador se van a representar con un
; círculo de color amarillo debajo de las barras. Al principio se verán
; "apagadas". Gana el mejor a 2.
.VICTORIAS  MOVE.W  #ASALTOS_PARA_GANAR-1,D7
.BUCLE      MOVE.L  #COLOR_PANEL,D1
            CMP.W   LUCHADOR_VICTORIAS(A0),D7
            BGE     .MARCA
            MOVE.L  #COLOR_AMARILLO,D1
.MARCA      JSR     FIJAR_COLOR
            MOVE.W  D7,D1
            MULU    #18,D1
            ADD.W   (MARCAS_ASALTO_X),D1
            MOVE.W  #68,D2
            MOVE.W  D1,D3
            ADD.W   #12,D3
            MOVE.W  #80,D4
            JSR     ELIPSE
            DBRA    D7,.BUCLE
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_ROTULO
; Dibuja un rótulo grande centrado
; INPUT    : D0.W = SPRITE DEL ROTULO, D2.W = Y
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D1/D3/A1,-(A7)
            MOVE.W  #ANCHO_PANTALLA/2,D1
            MOVE.W  #1,D3
            LEA     PALETA_ROTULOS,A1
            JSR     DIBUJAR_SPRITE
            MOVEM.L (A7)+,D1/D3/A1
            RTS
