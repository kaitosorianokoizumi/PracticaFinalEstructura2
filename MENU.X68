*-------------------------------------------------------------------------------
; PANTALLA INICIAL: Botones con ratón o teclado, historial y controles
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
INICIALIZAR_MENU
; Vuelve al menú
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.W  #JUEGO_EN_MENU,(ESTADO_DEL_JUEGO)
            CLR.W   (EN_PAUSA)
            RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_MENU
; Mueve la selección y activa los botones
; INPUT    : Flancos de teclado y ratón
; OUTPUT   : NADA
; MODIFICA : D0-D2
*-------------------------------------------------------------------------------

            ADDQ.W  #1,(RELOJ_FONDO)
.NAVEGAR    MOVE.B  (PULSACION_JUGADOR_1),D0  ; Flachas or W/S
            OR.B    (PULSACION_JUGADOR_2),D0
            MOVE.W  (BOTON_ELEGIDO),D1
            BTST    #BIT_ARRIBA,D0
            BEQ     .BAJAR
            SUBQ.W  #1,D1
            BPL     .BAJAR
            MOVE.W  #NUMERO_BOTONES-1,D1

.BAJAR      BTST    #BIT_ABAJO,D0
            BEQ     .GUARDAR
            ADDQ.W  #1,D1
            CMP.W   #NUMERO_BOTONES,D1
            BLT     .GUARDAR
            CLR.W   D1

.GUARDAR    MOVE.W  D1,(BOTON_ELEGIDO)
            TST.B   (RATON_MOVIDO)            ; El ratón selecciona al pasar
            BNE     .RATON
            TST.B   (RATON_CLIC)
            BEQ     .TECLAS

.RATON      JSR     BOTON_BAJO_RATON          ; D0 = botón bajo el cursor or -1
            TST.W   D0
            BMI     .TECLAS
            MOVE.W  D0,(BOTON_ELEGIDO)
            TST.B   (RATON_CLIC)
            BNE     ACTIVAR_BOTON
.TECLAS     BTST    #BIT_ACEPTAR,(PULSACION_SISTEMA)
            BNE     ACTIVAR_BOTON
            RTS

*-------------------------------------------------------------------------------
BOTON_BAJO_RATON
; Busca el botón que hay bajo el ratón
; INPUT    : "RATON_X", "RATON_Y"
; OUTPUT   : D0.W = INDICE DEL BOTON or -1
; MODIFICA : D0
*-------------------------------------------------------------------------------

            MOVE.L  D1,-(A7)
            CMP.W   #BOTON_X,(RATON_X)
            BLT     .NINGUNO
            CMP.W   #BOTON_X+BOTON_ANCHO,(RATON_X)
            BGT     .NINGUNO
            MOVE.W  (RATON_Y),D1
            SUB.W   #BOTON_Y,D1
            BMI     .NINGUNO
            EXT.L   D1
            DIVU    #BOTON_SEPARACION,D1        ; Cociente = botón
            MOVE.W  D1,D0
            CMP.W   #NUMERO_BOTONES,D0
            BGE     .NINGUNO
            SWAP    D1                          ; RESTO: hueco entre botones
            CMP.W   #BOTON_ALTO,D1
            BGT     .NINGUNO
            BRA     .FIN

.NINGUNO    MOVEQ   #-1,D0

.FIN        MOVE.L  (A7)+,D1
            RTS

*-------------------------------------------------------------------------------
ACTIVAR_BOTON
; Ejecuta el botón seleccionado
; INPUT    : (BOTON_ELEGIDO)
; OUTPUT   : NADA
; MODIFICA : D0/A0
*-------------------------------------------------------------------------------

            MOVE.W  (BOTON_ELEGIDO),D0
            LSL.W   #2,D0
            LEA     .TABLA,A0
            MOVE.L  (A0,D0.W),A0
            JMP     (A0)

.TABLA                  DC.L    .DOS_JUGADORES,.HORDA,.ENTRENAMIENTO,.SALIR

.DOS_JUGADORES
            MOVE.W  #MODO_DOS_JUGADORES,(MODO_DE_JUEGO)
            BRA     INICIALIZAR_COMBATE

.HORDA      MOVE.W  #MODO_HORDA,(MODO_DE_JUEGO)
            BRA     INICIALIZAR_COMBATE

.ENTRENAMIENTO
            MOVE.W  #MODO_ENTRENAMIENTO,(MODO_DE_JUEGO)
            BRA     INICIALIZAR_COMBATE

.SALIR      MOVE.B  #9,D0                       ; Fin del simulador
            TRAP    #15
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_MENU
; Dibuja la menú/pantalla inicial
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D7/A0-A2,-(A7)
            JSR     DIBUJAR_FONDO
            MOVE.W  #ROTULO_TITULO_1,D0         ; Título (SPRITES del fichero)
            MOVE.W  #16,D2
            JSR     DIBUJAR_ROTULO
            MOVE.W  #ROTULO_TITULO_2,D0
            MOVE.W  #78,D2
            JSR     DIBUJAR_ROTULO

            MOVE.W  (RELOJ_FONDO),D0            ; Animación de los luchadores
                                                ; respirando
            LSR.W   #3,D0
            AND.W   #1,D0
            MOVE.W  #90,D1
            MOVE.W  #ALTURA_SUELO,D2
            MOVE.W  #1,D3
            LEA     PALETA_JUGADOR_1,A1
            JSR     DIBUJAR_SPRITE
            ADD.W   #POSES_POR_LUCHADOR,D0
            MOVE.W  #ANCHO_PANTALLA-90,D1
            MOVE.W  #-1,D3
            LEA     PALETA_JUGADOR_2,A1
            JSR     DIBUJAR_SPRITE

            CLR.W   D5
            LEA     .TEXTOS,A2

.BUCLE      MOVE.W  D5,D6
            MULU    #BOTON_SEPARACION,D6
            ADD.W   #BOTON_Y,D6             ; D6 = Y del botón
            MOVE.L  #COLOR_PANEL,D7
            LEA     PALETA_TEXTO_NORMAL,A1
            CMP.W   (BOTON_ELEGIDO),D5
            BNE     .DIBUJAR
            MOVE.L  #COLOR_AMARILLO,D7      ; Actua como un subryador amarillo
                                            ; es decir que resalta
            LEA     PALETA_TEXTO_ELEGIDO,A1

.DIBUJAR    MOVE.L  D7,D1
            JSR     FIJAR_COLOR
            MOVE.W  #BOTON_X,D1
            MOVE.W  D6,D2
            MOVE.W  #BOTON_X+BOTON_ANCHO,D3
            MOVE.W  D6,D4
            ADD.W   #BOTON_ALTO,D4
            JSR     RECTANGULO

            ; Esto es el texto del botón
            MOVE.W  (A2)+,D0
            MOVE.W  #ANCHO_PANTALLA/2,D1
            MOVE.W  D6,D2
            ADD.W   #12,D2
            JSR     DIBUJAR_TEXTO
            ADDQ.W  #1,D5
            CMP.W   #NUMERO_BOTONES,D5
            BLT     .BUCLE

            ; Historial leído del fichero
            LEA     PALETA_TEXTO_AMARILLO,A1
            MOVE.W  #156,D2
            MOVEQ   #3,D5
            MOVEQ   #1,D6
            MOVE.W  #TEXTO_JUGADOR_1,D0
            MOVE.W  #74,D1
            JSR     DIBUJAR_TEXTO
            MOVE.W  (HISTORIAL),D0
            MOVE.W  #146,D1
            JSR     DIBUJAR_NUMERO
            MOVE.W  #TEXTO_JUGADOR_2,D0
            MOVE.W  #254,D1
            JSR     DIBUJAR_TEXTO
            MOVE.W  (HISTORIAL+2),D0
            MOVE.W  #326,D1
            JSR     DIBUJAR_NUMERO
            MOVE.W  #TEXTO_RECORD,D0
            MOVE.W  #468,D1
            JSR     DIBUJAR_TEXTO
            MOVE.W  (HISTORIAL+4),D0
            MOVE.W  #556,D1
            JSR     DIBUJAR_NUMERO
            LEA     PALETA_TEXTO_NORMAL,A1
            MOVE.W  #ANCHO_PANTALLA/2,D1
            MOVE.W  #ALTO_PANTALLA-38,D2
            MOVE.W  #TEXTO_AYUDA_JUGADOR_1,D0
            JSR     DIBUJAR_TEXTO
            MOVE.W  #ALTO_PANTALLA-18,D2
            MOVE.W  #TEXTO_AYUDA_JUGADOR_2,D0
            JSR     DIBUJAR_TEXTO
            MOVEM.L (A7)+,D0-D7/A0-A2
            RTS

.TEXTOS     DC.W    TEXTO_DOS_JUGADORES,TEXTO_HORDA,TEXTO_ENTRENAMIENTO,TEXTO_SALIR
