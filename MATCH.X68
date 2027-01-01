*-------------------------------------------------------------------------------
; COMBATE AL MEJOR DE TRES: anuncio, lucha, fin de asalto y ganador
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
INICIALIZAR_COMBATE
; Empieza un combate nuevo
; INPUT    : (MODO_DE_JUEGO)
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.W  #JUEGO_EN_COMBATE,(ESTADO_DEL_JUEGO)
            CLR.W   (NUMERO_ASALTO)
            CLR.W   (EN_PAUSA)
            MOVE.L  #PALETA_JUGADOR_1,(DATOS_JUGADOR_1+LUCHADOR_PALETA)
            MOVE.L  #PALETA_JUGADOR_2,(DATOS_JUGADOR_2+LUCHADOR_PALETA)
            MOVE.W  #0,(DATOS_JUGADOR_1+LUCHADOR_PRIMER_SPRITE)
            MOVE.W  #POSES_POR_LUCHADOR,(DATOS_JUGADOR_2+LUCHADOR_PRIMER_SPRITE)
            CLR.W   (DATOS_JUGADOR_1+LUCHADOR_VICTORIAS)
            CLR.W   (DATOS_JUGADOR_2+LUCHADOR_VICTORIAS)
            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO)
            BNE     INICIALIZAR_ASALTO
            JSR     INICIALIZAR_HORDA
            BRA     INICIALIZAR_ASALTO

*-------------------------------------------------------------------------------
INICIALIZAR_ASALTO
; Empieza un asalto
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D1/A0,-(A7)
            ADDQ.W  #1,(NUMERO_ASALTO)
            LEA     DATOS_JUGADOR_1,A0
            MOVE.W  #170,D0
            MOVE.W  #1,D1
            JSR     INICIALIZAR_LUCHADOR
            LEA     DATOS_JUGADOR_2,A0
            MOVE.W  #ANCHO_PANTALLA-170,D0
            MOVE.W  #-1,D1
            JSR     INICIALIZAR_LUCHADOR
            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO)
            BNE     .FASE
            MOVE.W  #VIDA_MINION,LUCHADOR_VIDA(A0)
            CLR.W   (PASO_MINION)

.FASE       MOVE.W  #FASE_ANUNCIO,(FASE_COMBATE)
            CLR.W   (TIEMPO_DE_FASE)
            MOVE.W  #SEGUNDOS_POR_ASALTO*FRAMES_PER_SECOND,(TIEMPO_RESTANTE)
            CLR.W   (CHISPA_TIEMPO)
            CLR.W   (ESPERA_MINION)
            CLR.W   (GANADOR)
            MOVEM.L (A7)+,D0-D1/A0
            RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_PARTIDA
; Actualiza el combate un tic
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : D0-D1/A0-A1
*-------------------------------------------------------------------------------

            BTST    #BIT_SISTEMA,(PULSACION_JUGADOR_2) ; ESC: volver al menú
            BEQ     .SIGUE
            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO) ; Al abandonar se guarda el record
            BNE     INICIALIZAR_MENU
            CMP.W   #FASE_FIN_COMBATE,(FASE_COMBATE)
            BEQ     INICIALIZAR_MENU
            JSR     GUARDAR_RECORD
            BRA     INICIALIZAR_MENU

.SIGUE
            BTST    #BIT_SISTEMA,(PULSACION_JUGADOR_1) ; P: pausa
            BEQ     .VER_PAUSA
            EORI.W  #1,(EN_PAUSA)

.VER_PAUSA
            TST.W   (EN_PAUSA)
            BNE     .FIN
            JSR     LEER_ENTRADAS_COMBATE       ; Entradas de este tic
            ADDQ.W  #1,(TIEMPO_DE_FASE)
            ADDQ.W  #1,(RELOJ_FONDO)
            MOVE.W  (FASE_COMBATE),D0
            LSL.W   #2,D0
            LEA     .TABLA,A0
            MOVE.L  (A0,D0.W),A0
            JSR     (A0)

.FIN        RTS

.TABLA                  DC.L    ACTUALIZAR_ANUNCIO,ACTUALIZAR_LUCHA,ACTUALIZAR_FIN_ASALTO,ACTUALIZAR_FIN_COMBATE

*-------------------------------------------------------------------------------
LEER_ENTRADAS_COMBATE
; Obtiene la entrada de cada luchador segun el modo (teclado o minion)
; INPUT    : (MODO_DE_JUEGO)
; OUTPUT   : LUCHADOR_ENTRADA Y LUCHADOR_PULSACION DE AMBOS
; MODIFICA : D0-D1/A0-A1
*-------------------------------------------------------------------------------

            MOVE.B  (TECLADO_JUGADOR_1),D1
            AND.B   #$7F,D1                     ; Sin el bit de sistema
            MOVE.B  (TECLADO_JUGADOR_2),D0
            AND.W   #$7F,D0
            CMP.W   #MODO_DOS_JUGADORES,(MODO_DE_JUEGO)
            BEQ     .APLICAR
            CLR.B   D0                          ; Entrenamiento: rival quieto
            CMP.W   #MODO_ENTRENAMIENTO,(MODO_DE_JUEGO)
            BEQ     .APLICAR
            LEA     DATOS_JUGADOR_2,A0
            LEA     DATOS_JUGADOR_1,A1
            JSR     DECIDIR_MINION

.APLICAR    LEA     DATOS_JUGADOR_2,A0
            JSR     ENTRADA_LUCHADOR
            LEA     DATOS_JUGADOR_1,A0
            EXG     D0,D1
            JSR     ENTRADA_LUCHADOR
            RTS

*-------------------------------------------------------------------------------
MOVER_LUCHADORES
; Mueve a los dos luchadores y resuelve los golpes
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : A0-A1
*-------------------------------------------------------------------------------

            LEA     DATOS_JUGADOR_1,A0
            LEA     DATOS_JUGADOR_2,A1
            JSR     ACTUALIZAR_LUCHADOR
            EXG     A0,A1
            JSR     ACTUALIZAR_LUCHADOR
            MOVE.W  #PUNETAZO_DANO,(FUERZA_DEL_GOLPE) ; Tipo de sonido del impacto
            CMP.W   #ESTADO_PATADA,(DATOS_JUGADOR_1+LUCHADOR_ESTADO)
            BEQ     .GOLPE_FUERTE
            CMP.W   #ESTADO_PATADA,(DATOS_JUGADOR_2+LUCHADOR_ESTADO)
            BNE     .SEGUIR

.GOLPE_FUERTE
            MOVE.W  #PATADA_DANO,(FUERZA_DEL_GOLPE)
.SEGUIR     JSR     ACTUALIZAR_COMBATE
            RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_ANUNCIO
; Anuncio del asalto: los luchadores esperan
; INPUT    : (TIEMPO_DE_FASE)
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            ADDQ.W  #1,(DATOS_JUGADOR_1+LUCHADOR_ANIMACION)
            ADDQ.W  #1,(DATOS_JUGADOR_2+LUCHADOR_ANIMACION)
            CMP.W   #DURACION_ANUNCIO,(TIEMPO_DE_FASE)
            BLT     .FIN
            MOVE.W  #FASE_LUCHA,(FASE_COMBATE)
            CLR.W   (TIEMPO_DE_FASE)

.FIN        RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_LUCHA
; Lucha: termina por K.O. O por tiempo
; INPUT    : NADA
; OUTPUT   : (GANADOR) 0 EMPATE, 1 J1, 2 J2
; MODIFICA : D0-D1
*-------------------------------------------------------------------------------

            JSR     MOVER_LUCHADORES
            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO) ; La horda no tiene reloj
            BEQ     ACTUALIZAR_HORDA
            CMP.W   #MODO_ENTRENAMIENTO,(MODO_DE_JUEGO) ; Entrenamiento: sin fin
            BNE     .NORMAL
            CMP.W   #ESTADO_REPOSO,(DATOS_JUGADOR_2+LUCHADOR_ESTADO)
            BNE     .VER_CAIDA
            MOVE.W  #VIDA_MAXIMA,(DATOS_JUGADOR_2+LUCHADOR_VIDA) ; El dummy se recupera

.VER_CAIDA
            CMP.W   #ESTADO_DERRIBADO,(DATOS_JUGADOR_2+LUCHADOR_ESTADO)
            BNE     .FIN
            CMP.W   #40,(DATOS_JUGADOR_2+LUCHADOR_TIEMPO)
            BLT     .FIN
            MOVE.W  #VIDA_MAXIMA,(DATOS_JUGADOR_2+LUCHADOR_VIDA)
            CLR.W   (DATOS_JUGADOR_2+LUCHADOR_ESTADO)

.FIN        RTS

.NORMAL     MOVE.W  (DATOS_JUGADOR_1+LUCHADOR_VIDA),D0
            MOVE.W  (DATOS_JUGADOR_2+LUCHADOR_VIDA),D1
            SUBQ.W  #1,(TIEMPO_RESTANTE)
            BLE     .GANADOR
            TST.W   D0
            BEQ     .GANADOR
            TST.W   D1
            BNE     .FIN

.GANADOR
            CLR.W   (GANADOR)                   ; Gana quien conserve más vida
            CMP.W   D1,D0
            BEQ     .TERMINADO
            BGT     .GANA_UNO
            MOVE.W  #2,(GANADOR)
            ADDQ.W  #1,(DATOS_JUGADOR_2+LUCHADOR_VICTORIAS)
            BRA     .TERMINADO

.GANA_UNO   MOVE.W  #1,(GANADOR)
            ADDQ.W  #1,(DATOS_JUGADOR_1+LUCHADOR_VICTORIAS)

.TERMINADO  MOVE.W  #FASE_FIN_ASALTO,(FASE_COMBATE)
            CLR.W   (TIEMPO_DE_FASE)
            RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_FIN_ASALTO
; Fin de asalto: la física sigue pero nadie ataca. Después, otro asalto o fin.
; INPUT    : (TIEMPO_DE_FASE)
; OUTPUT   : NADA
; MODIFICA : D0/A0-A1
*-------------------------------------------------------------------------------

            CLR.B   (DATOS_JUGADOR_1+LUCHADOR_ENTRADA)
            CLR.B   (DATOS_JUGADOR_2+LUCHADOR_ENTRADA)
            CLR.B   (DATOS_JUGADOR_1+LUCHADOR_PULSACION)
            CLR.B   (DATOS_JUGADOR_2+LUCHADOR_PULSACION)
            JSR     MOVER_LUCHADORES
            CMP.W   #30,(TIEMPO_DE_FASE)        ; Pose de victoria
            BNE     .TIEMPO
            MOVE.W  #ESTADO_VICTORIA,D0
            LEA     DATOS_JUGADOR_1,A0
            CMP.W   #1,(GANADOR)
            BEQ     .POSE
            LEA     DATOS_JUGADOR_2,A0
            CMP.W   #2,(GANADOR)
            BNE     .TIEMPO

.POSE       JSR     CAMBIAR_ESTADO

.TIEMPO     CMP.W   #DURACION_FIN_ASALTO,(TIEMPO_DE_FASE)
            BLT     .FIN
            CMP.W   #ASALTOS_PARA_GANAR,(DATOS_JUGADOR_1+LUCHADOR_VICTORIAS)
            BGE     .COMBATE
            CMP.W   #ASALTOS_PARA_GANAR,(DATOS_JUGADOR_2+LUCHADOR_VICTORIAS)
            BGE     .COMBATE
            BRA     INICIALIZAR_ASALTO

.COMBATE    MOVE.W  #FASE_FIN_COMBATE,(FASE_COMBATE)
            CLR.W   (TIEMPO_DE_FASE)
            JSR     ANOTAR_RESULTADO

.FIN        RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_FIN_COMBATE
; Pantalla de ganador: ENTER, espacio o clic para volver al menú
; INPUT    : (TIEMPO_DE_FASE)
; OUTPUT   : NADA
; MODIFICA : D0
*-------------------------------------------------------------------------------

            CMP.W   #30,(TIEMPO_DE_FASE)        ; Evita salir sin querer
            BLT     .FIN
            CMP.W   #FRAMES_PER_SECOND*8,(TIEMPO_DE_FASE)
            BGT     INICIALIZAR_MENU
            MOVE.B  (PULSACION_SISTEMA),D0
            OR.B    (RATON_CLIC),D0
            BNE     INICIALIZAR_MENU
.FIN        RTS

*-------------------------------------------------------------------------------
ANOTAR_RESULTADO
; Anota el resultado en el historial (solo PVP Y horda)
; INPUT    : (MODO_DE_JUEGO), (GANADOR)
; OUTPUT   : NADA
; MODIFICA : D0/A0
*-------------------------------------------------------------------------------

            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO)
            BEQ     GUARDAR_RECORD
            CMP.W   #MODO_ENTRENAMIENTO,(MODO_DE_JUEGO)
            BGE     .FIN
            LEA     HISTORIAL,A0
            CLR.W   D0
            CMP.W   #1,(GANADOR)
            BEQ     .SUMAR
            ADDQ.W  #2,D0

.SUMAR      ADDQ.W  #1,(A0,D0.W)
            JSR     GUARDAR_HISTORIAL

.FIN        RTS

*-------------------------------------------------------------------------------
DIBUJAR_COMBATE
; Dibuja el combate y el mensaje de la fase actual
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D4/A0-A1,-(A7)
            JSR     DIBUJAR_FONDO
            LEA     DATOS_JUGADOR_1,A0
            JSR     DIBUJAR_LUCHADOR
            LEA     DATOS_JUGADOR_2,A0
            JSR     DIBUJAR_LUCHADOR
            JSR     DIBUJAR_EFECTOS
            JSR     DIBUJAR_MARCADORES
            MOVE.W  #150,D2
            CMP.W   #FASE_ANUNCIO,(FASE_COMBATE)
            BNE     .FIN_DE_ASALTO
            MOVE.W  (NUMERO_ASALTO),D0          ; "RONDA N" Y después "LUCHA!"
            CMP.W   #3,D0
            BLE     .ASALTO
            MOVE.W  #3,D0

.ASALTO     ADD.W   #ROTULO_RONDA_1-1,D0
            CMP.W   #DURACION_ANUNCIO*2/3,(TIEMPO_DE_FASE)
            BLT     .MOSTRAR
            MOVE.W  #ROTULO_LUCHA,D0

.MOSTRAR    JSR     DIBUJAR_ROTULO
            BRA     .MODO

.FIN_DE_ASALTO
            CMP.W   #FASE_FIN_ASALTO,(FASE_COMBATE)
            BNE     .GANADOR
            MOVE.W  #ROTULO_KO,D0
            TST.W   (TIEMPO_RESTANTE)
            BGT     .MOSTRAR_FINAL
            MOVE.W  #ROTULO_TIEMPO,D0

.MOSTRAR_FINAL
            JSR     DIBUJAR_ROTULO
            BRA     .MODO

.GANADOR
            CMP.W   #FASE_FIN_COMBATE,(FASE_COMBATE)
            BNE     .MODO
            MOVE.W  #TEXTO_GANA_JUGADOR_1,D0
            CMP.W   #1,(GANADOR)
            BEQ     .COMPROBAR_HORDA
            MOVE.W  #TEXTO_GANA_JUGADOR_2,D0

.COMPROBAR_HORDA
            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO)
            BNE     .ESCRIBIR
            MOVE.W  #TEXTO_HORDA_SUPERADA,D0
            CMP.W   #1,(GANADOR)
            BEQ     .ESCRIBIR
            MOVE.W  #TEXTO_HORDA_PERDIDA,D0

.ESCRIBIR   LEA     PALETA_TEXTO_AMARILLO,A1
            MOVE.W  #ANCHO_PANTALLA/2,D1
            MOVE.W  #180,D2
            JSR     DIBUJAR_TEXTO
            LEA     PALETA_TEXTO_NORMAL,A1
            MOVE.W  #TEXTO_VOLVER,D0
            MOVE.W  #212,D2
            JSR     DIBUJAR_TEXTO

.MODO       LEA     PALETA_TEXTO_NORMAL,A1
            MOVE.W  #ANCHO_PANTALLA/2,D1
            MOVE.W  #ALTO_PANTALLA-20,D2
            MOVE.W  #TEXTO_AYUDA_ENTRENAMIENTO,D0
            CMP.W   #MODO_ENTRENAMIENTO,(MODO_DE_JUEGO)
            BEQ     .AYUDA
            MOVE.W  #TEXTO_PAUSA_Y_MENU,D0

.AYUDA      JSR     DIBUJAR_TEXTO
            TST.W   (EN_PAUSA)
            BEQ     .FIN
            LEA     PALETA_TEXTO_AMARILLO,A1
            MOVE.W  #TEXTO_PAUSA,D0
            MOVE.W  #230,D2
            JSR     DIBUJAR_TEXTO

.FIN        MOVEM.L (A7)+,D0-D4/A0-A1
            RTS
