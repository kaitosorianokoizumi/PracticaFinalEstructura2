*-------------------------------------------------------------------------------
; Modo horda: el jugador 1 se enfrenta a 100 MINIONS que entran de uno en uno.
; Cada minion se acerca y repite siempre la misma secuencia de ataques. Se
; gana al derrotar a los 100 Y se pierde si el jugador se queda sin vida.
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
DECIDIR_MINION
; Genera las "TECLAS" del minion. Lejos, avanza; cerca, repite el patrón
; puño, puño, patada. Las pausas se acortan cada 25 Minions derrotados.
; INPUT    : A0 = MINION, A1 = JUGADOR
; OUTPUT   : D0.B = BITS DE ENTRADA
; MODIFICA : D0
*-------------------------------------------------------------------------------

            MOVEM.L D1-D2/A2,-(A7)
            CLR.B   D0
            CMP.W   #ESTADO_DERRIBADO,LUCHADOR_ESTADO(A1)
            BEQ     .FIN
            MOVE.W  LUCHADOR_X(A1),D1           ; D1 = distancia al jugador
            SUB.W   LUCHADOR_X(A0),D1
            MOVE.B  #1<<BIT_DERECHA,D2
            TST.W   D1
            BPL     .DISTANCIA
            NEG.W   D1
            MOVE.B  #1<<BIT_IZQUIERDA,D2
.DISTANCIA  CMP.W   #DISTANCIA_ATAQUE_MINION,D1
            BLE     .CERCA
            MOVE.W  LUCHADOR_ANIMACION(A0),D1   ; Anda 3 de cada 4 tics (es más
            AND.W   #3,D1                       ; Lento que el jugador)
            BEQ     .FIN
            MOVE.B  D2,D0
            BRA     .FIN

.CERCA      TST.W   (ESPERA_MINION)
            BEQ     .ATACAR
            SUBQ.W  #1,(ESPERA_MINION)
            BRA     .FIN

.ATACAR     MOVE.W  (PASO_MINION),D1            ; Siguiente paso del patrón
            LSL.W   #2,D1
            LEA     .PATRON,A2
            MOVE.W  (A2,D1.W),D0                ; Tecla
            MOVE.W  2(A2,D1.W),D2               ; Pausa posterior
            MOVE.W  (MINIONS_DERROTADOS),D1     ; -3 tics por cada 25 bajas
            EXT.L   D1
            DIVU    #25,D1
            MULU    #3,D1
            SUB.W   D1,D2
            MOVE.W  D2,(ESPERA_MINION)
            ADDQ.W  #1,(PASO_MINION)
            CMP.W   #3,(PASO_MINION)
            BLT     .FIN
            CLR.W   (PASO_MINION)

.FIN        MOVEM.L (A7)+,D1-D2/A2
            RTS

.PATRON                 DC.W    1<<BIT_PUNETAZO,20
            DC.W    1<<BIT_PUNETAZO,20
            DC.W    1<<BIT_PATADA,36

*-------------------------------------------------------------------------------
INICIALIZAR_HORDA
; Pone a cero la horda al empezar una partida
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            CLR.W   (MINIONS_DERROTADOS)
            CLR.W   (CUENTA_NUEVO_MINION)
            MOVE.L  #PALETA_MINION,(DATOS_JUGADOR_2+LUCHADOR_PALETA)
            RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_HORDA
; Cuenta las bajas, hace entrar al siguiente minion y comprueba el final
; INPUT    : NADA
; OUTPUT   : (MINIONS_DERROTADOS), (FASE_COMBATE), (GANADOR)
; MODIFICA : D0-D1/A0
*-------------------------------------------------------------------------------

            TST.W   (DATOS_JUGADOR_1+LUCHADOR_VIDA)
            BGT     .SIGUE_VIVO
            MOVE.W  #2,(GANADOR)                ; Jugador K.O.
            MOVE.W  #ASALTOS_PARA_GANAR,(DATOS_JUGADOR_2+LUCHADOR_VICTORIAS)
            BRA     .ACABAR

.SIGUE_VIVO TST.W   (CUENTA_NUEVO_MINION)
            BNE     .ESPERAR
            CMP.W   #ESTADO_DERRIBADO,(DATOS_JUGADOR_2+LUCHADOR_ESTADO)
            BNE     .FIN
            ADDQ.W  #1,(MINIONS_DERROTADOS)     ; Minion derrotado
            ADD.W   #VIDA_POR_MINION,(DATOS_JUGADOR_1+LUCHADOR_VIDA)
            CMP.W   #VIDA_MAXIMA,(DATOS_JUGADOR_1+LUCHADOR_VIDA)
            BLE     .CONTAR
            MOVE.W  #VIDA_MAXIMA,(DATOS_JUGADOR_1+LUCHADOR_VIDA)

.CONTAR     CMP.W   #TOTAL_MINIONS,(MINIONS_DERROTADOS)
            BLT     .SIGUIENTE
            MOVE.W  #1,(GANADOR)
            MOVE.W  #ASALTOS_PARA_GANAR,(DATOS_JUGADOR_1+LUCHADOR_VICTORIAS)

.ACABAR     MOVE.W  #FASE_FIN_ASALTO,(FASE_COMBATE)
            CLR.W   (TIEMPO_DE_FASE)
            RTS

.SIGUIENTE  MOVE.W  #ESPERA_NUEVO_MINION,(CUENTA_NUEVO_MINION)
            RTS

.ESPERAR    SUBQ.W  #1,(CUENTA_NUEVO_MINION)
            BNE     .FIN
            LEA     DATOS_JUGADOR_2,A0          ; Entra por el lado mas lejano
            MOVE.W  #LIMITE_DERECHO,D0
            MOVE.W  #-1,D1
            CMP.W   #ANCHO_PANTALLA/2,(DATOS_JUGADOR_1+LUCHADOR_X)
            BLT     .APARECER
            MOVE.W  #LIMITE_IZQUIERDO,D0
            MOVE.W  #1,D1

.APARECER   JSR     INICIALIZAR_LUCHADOR
            MOVE.W  #VIDA_MINION,LUCHADOR_VIDA(A0)
            CLR.W   (PASO_MINION)
            MOVE.W  #15,(ESPERA_MINION)

.FIN        RTS

*-------------------------------------------------------------------------------
GUARDAR_RECORD
; Guarda en el historial el record de bajas y las hordas completadas
; INPUT    : (MINIONS_DERROTADOS)
; OUTPUT   : FICHERO DATA/STATS.DAT
; MODIFICA : D0
*-------------------------------------------------------------------------------

            MOVE.W  (MINIONS_DERROTADOS),D0
            CMP.W   (HISTORIAL+4),D0
            BLE     .TERMINADO
            MOVE.W  D0,(HISTORIAL+4)

.TERMINADO  CMP.W   #TOTAL_MINIONS,D0
            BLT     .GUARDAR
            ADDQ.W  #1,(HISTORIAL+6)

.GUARDAR    JMP     GUARDAR_HISTORIAL

*-------------------------------------------------------------------------------
MARCADOR_HORDA
; Marcador de la horda: vida del minion actual y contador de bajas
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : D0-D6/A1
*-------------------------------------------------------------------------------

            MOVE.L  #COLOR_PANEL,D1
            JSR     FIJAR_COLOR
            MOVE.W  #BARRA_MINION_X-3,D1
            MOVE.W  #BARRA_VIDA_Y-3,D2
            MOVE.W  #BARRA_MINION_X+203,D3
            MOVE.W  #BARRA_VIDA_Y+21,D4
            JSR     RECTANGULO
            MOVE.W  (DATOS_JUGADOR_2+LUCHADOR_VIDA),D0
            BLE     .TEXTO
            MULU    #200/VIDA_MINION,D0
            MOVE.L  #$00C040A0,D1
            JSR     FIJAR_COLOR
            MOVE.W  #BARRA_MINION_X,D1
            MOVE.W  #BARRA_VIDA_Y,D2
            MOVE.W  D1,D3
            ADD.W   D0,D3
            MOVE.W  #BARRA_VIDA_Y+18,D4
            JSR     RECTANGULO

.TEXTO      LEA     PALETA_TEXTO_AMARILLO,A1
            MOVE.W  #TEXTO_MINIONS,D0
            MOVE.W  #BARRA_MINION_X+42,D1
            MOVE.W  #BARRA_VIDA_Y+30,D2
            JSR     DIBUJAR_TEXTO
            MOVE.W  (MINIONS_DERROTADOS),D0
            MOVEQ   #3,D5
            MOVEQ   #1,D6
            MOVE.W  #BARRA_MINION_X+100,D1
            JSR     DIBUJAR_NUMERO
            MOVE.W  #TEXTO_DE_CIEN,D0
            MOVE.W  #BARRA_MINION_X+160,D1
            JSR     DIBUJAR_TEXTO
            RTS
