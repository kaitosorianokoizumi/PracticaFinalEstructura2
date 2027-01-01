*-------------------------------------------------------------------------------
; COMBATE: Detección de golpes, bolas de energía y daño
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
ACTUALIZAR_COMBATE
; Resuelve las interacciones entre los dos luchadores en un tic. Los dos golpes
; se detectan antes de aplicarlos para que ningún jugador tenga ventaja.
; INPUT    : "DATOS_JUGADOR_1" y "DATOS_JUGADOR_2"
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D4/A0-A1,-(A7)
            LEA     DATOS_JUGADOR_1,A0
            LEA     DATOS_JUGADOR_2,A1
            JSR     COMPROBAR_GOLPE             ; D0 = daño de J1 a J2
            MOVE.W  D0,D3
            EXG     A0,A1
            JSR     COMPROBAR_GOLPE             ; D0 = daño de J2 a J1
            MOVE.W  D0,D4
            TST.W   D3
            BEQ     .GOLPE_DOS
            MOVE.W  D3,D0
            EXG     A0,A1                       ; A0=J1 ataca, A1=J2 recibe
            JSR     APLICAR_DANO
            EXG     A0,A1

.GOLPE_DOS
            TST.W   D4
            BEQ     .ONDAS
            MOVE.W  D4,D0
            JSR     APLICAR_DANO                ; A0=J2 ataca, A1=J1 recibe

.ONDAS      LEA     DATOS_JUGADOR_1,A0
            LEA     DATOS_JUGADOR_2,A1
            JSR     ACTUALIZAR_ONDA
            EXG     A0,A1
            JSR     ACTUALIZAR_ONDA
            JSR     CHOQUE_DE_ONDAS
            JSR     SEPARAR_LUCHADORES
            TST.W   (CHISPA_TIEMPO)
            BEQ     .FIN
            SUBQ.W  #1,(CHISPA_TIEMPO)
.FIN        MOVEM.L (A7)+,D0-D4/A0-A1
            RTS

*-------------------------------------------------------------------------------
COMPROBAR_GOLPE
; Comprueba si el ataque cuerpo a cuerpo de A= le llega a A1
; INPUT    : A0 = ATACANTE, A1 = DEFENSOR
; OUTPUT   : D0.W = DAÑO (= 0 si no hay impacto)
; MODIFICA : D0-D2
*-------------------------------------------------------------------------------

            MOVEM.L D5-D7/A2,-(A7)
            TST.W   LUCHADOR_YA_GOLPEO(A0)      ; Cada ataque impacta una vez
            BNE     .FALLO
            CMP.W   #ESTADO_DERRIBADO,LUCHADOR_ESTADO(A1)
            BEQ     .FALLO
            MOVE.W  LUCHADOR_ESTADO(A0),D0
            LEA     .PUNETAZO,A2
            CMP.W   #ESTADO_PUNETAZO,D0
            BEQ     .COMPROBAR
            LEA     .PATADA,A2
            CMP.W   #ESTADO_PATADA,D0
            BEQ     .COMPROBAR
            LEA     .AEREA,A2
            CMP.W   #ESTADO_PATADA_AEREA,D0
            BNE     .FALLO

.COMPROBAR  MOVE.W  LUCHADOR_TIEMPO(A0),D0      ; Ventana activa del ataque
            CMP.W   (A2)+,D0
            BLT     .FALLO
            CMP.W   (A2)+,D0
            BGT     .FALLO
            MOVE.W  (A2)+,D1                    ; Alacance desde el centro
            MOVE.W  LUCHADOR_X(A1),D0           ; Distancia en el sentido del golpe
            SUB.W   LUCHADOR_X(A0),D0
            MULS    LUCHADOR_DIRECCION(A0),D0
            CMP.W   #-CUERPO_MEDIO_ANCHO,D0     ; detrás (?
            BLT     .FALLO
            SUB.W   #CUERPO_MEDIO_ANCHO,D0
            CMP.W   D1,D0                       ; Demasiado lejos
            BGT     .FALLO
            MOVE.W  LUCHADOR_Y(A0),D1           ; Franja vertical del golpe
            SUB.W   (A2)+,D1                    ; D1 = borde superior
            MOVE.W  LUCHADOR_Y(A0),D2
            SUB.W   (A2)+,D2                    ; D2 = borde inferior
            CMP.W   LUCHADOR_Y(A1),D1
            BGT     .FALLO                      ; Pasa por debajo de los pies
            MOVE.W  #CUERPO_ALTURA,D5
            CMP.W   #ESTADO_CUBRIRSE,LUCHADOR_ESTADO(A1)
            BNE     .DE_PIE
            MOVE.W  #CUERPO_ALTURA_CUBIERTO,D5
.DE_PIE     MOVE.W  LUCHADOR_Y(A1),D6
            SUB.W   D5,D6                       ; D6 = cabeza del defensor
            CMP.W   D6,D2
            BLT     .FALLO                      ; Pasa por encima
            MOVE.W  #1,LUCHADOR_YA_GOLPEO(A0)
            MOVE.W  (A2),D0                     ; Daño
            BRA     .FIN
.FALLO      CLR.W   D0
.FIN        MOVEM.L (A7)+,D5-D7/A2
            RTS

; Tic inicial, tic final, alcance, altura superior, altura inferior, daño
.PUNETAZO               DC.W    PUNETAZO_INICIO,PUNETAZO_FINAL,76,96,72,PUNETAZO_DANO
.PATADA                 DC.W    PATADA_INICIO,PATADA_FINAL,84,92,56,PATADA_DANO
.AEREA                  DC.W    2,99,76,60,10,PATADA_AEREA_DANO

*-------------------------------------------------------------------------------
APLICAR_DANO
; Aplica un impacto. Si está agachado solo recibe un cuarto.
; INPUT    : A0 = ATACANTE, A1 = DEFENSOR, D0.W = DAÑO
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2/A0,-(A7)
            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO) ; Los minions son weak
            BNE     .CHISPA
            CMP.L   #DATOS_JUGADOR_2,A0
            BNE     .CHISPA
            IFNE    REDUCCION_DANO_MINION
            LSR.W   #REDUCCION_DANO_MINION,D0
            ENDC

.CHISPA     MOVE.W  LUCHADOR_X(A0),D1           ; Chispas entre los dos
            ADD.W   LUCHADOR_X(A1),D1
            ASR.W   #1,D1
            MOVE.W  D1,(CHISPA_X)
            MOVE.W  LUCHADOR_Y(A1),D1
            SUB.W   #84,D1
            MOVE.W  D1,(CHISPA_Y)
            MOVE.W  #6,(CHISPA_TIEMPO)
            MOVE.W  #1,D2                       ; D2 = sentido del retroceso
            MOVE.W  LUCHADOR_X(A1),D1
            CMP.W   LUCHADOR_X(A0),D1
            BGE     .RETROCESO
            MOVE.W  #-1,D2

.RETROCESO  ADD.W   #5,LUCHADOR_ENERGIA(A0)     ; Hacer daño da energía
            ADD.W   #5,LUCHADOR_ENERGIA(A1)
            CMP.W   #ENERGIA_MAXIMA,LUCHADOR_ENERGIA(A0)
            BLE     .ENERGIA_DEFENSOR
            MOVE.W  #ENERGIA_MAXIMA,LUCHADOR_ENERGIA(A0)

.ENERGIA_DEFENSOR
            CMP.W   #ENERGIA_MAXIMA,LUCHADOR_ENERGIA(A1)
            BLE     .CUBIERTO
            MOVE.W  #ENERGIA_MAXIMA,LUCHADOR_ENERGIA(A1)

; Defensor
.CUBIERTO   MOVE.L  A1,A0
            CMP.W   #ESTADO_CUBRIRSE,LUCHADOR_ESTADO(A0)
            BNE     .SIN_CUBRIR
            ASR.W   #2,D0
            MULS    #10,D2                      ; Empujón pequeño
            ADD.W   D2,LUCHADOR_X(A0)
            SUB.W   D0,LUCHADOR_VIDA(A0)
            BGT     .SONIDO
            BRA     .DERRIBADO

.SIN_CUBRIR MULS    #10,D2
            MOVE.W  D2,LUCHADOR_VELOCIDAD_X(A0)
            SUB.W   D0,LUCHADOR_VIDA(A0)
            BLE     .DERRIBADO
            MOVE.W  #ESTADO_GOLPEADO,D0
            JSR     CAMBIAR_ESTADO

.SONIDO     MOVE.B  #SONIDO_PUNETAZO,D1
            CMP.W   #PATADA_DANO,(FUERZA_DEL_GOLPE)
            BLT     .SONAR
            MOVE.B  #SONIDO_PATADA,D1
            BRA     .SONAR

.DERRIBADO  CLR.W   LUCHADOR_VIDA(A0)
            MOVE.W  D2,LUCHADOR_VELOCIDAD_X(A0)
            MOVE.W  #-14,LUCHADOR_VELOCIDAD_Y(A0) ; Sale disparado
            MOVE.W  #ESTADO_DERRIBADO,D0
            JSR     CAMBIAR_ESTADO
            MOVE.B  #SONIDO_KO,D1
.SONAR      JSR     REPRODUCIR_SONIDO
            MOVEM.L (A7)+,D0-D2/A0
            RTS

*-------------------------------------------------------------------------------
LANZAR_ONDA
; Crea la bola
; INPUT    : A0 = LUCHADOR
; OUTPUT   : NADA
; MODIFICA : D0-D1
*-------------------------------------------------------------------------------

            MOVE.W  #1,LUCHADOR_ONDA_ACTIVA(A0)
            MOVE.W  LUCHADOR_DIRECCION(A0),D0
            MOVE.W  D0,LUCHADOR_ONDA_DIRECCION(A0)
            MULS    #60,D0
            ADD.W   LUCHADOR_X(A0),D0
            MOVE.W  D0,LUCHADOR_ONDA_X(A0)
            MOVE.W  LUCHADOR_Y(A0),D0
            SUB.W   #72,D0
            MOVE.W  D0,LUCHADOR_ONDA_Y(A0)
            MOVE.B  #SONIDO_ONDA,D1
            JSR     REPRODUCIR_SONIDO
            RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_ONDA
; Movimiento de la bola de A0 y comprueba si alcanza A1
; INPUT    : A0 = EMISOR, A1 = RIVAL
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2,-(A7)
            TST.W   LUCHADOR_ONDA_ACTIVA(A0)
            BEQ     .FIN
            MOVE.W  LUCHADOR_ONDA_DIRECCION(A0),D0
            MULS    #VELOCIDAD_ONDA,D0
            ADD.W   D0,LUCHADOR_ONDA_X(A0)
            CMP.W   #-RADIO_ONDA,LUCHADOR_ONDA_X(A0) ; Fuera de la pantalla
            BLT     .APAGAR
            CMP.W   #ANCHO_PANTALLA+RADIO_ONDA,LUCHADOR_ONDA_X(A0)
            BGT     .APAGAR
            CMP.W   #ESTADO_DERRIBADO,LUCHADOR_ESTADO(A1)
            BEQ     .FIN
            MOVE.W  LUCHADOR_ONDA_X(A0),D0
            SUB.W   LUCHADOR_X(A1),D0
            BPL     .VALOR_ABSOLUTO
            NEG.W   D0

.VALOR_ABSOLUTO
            CMP.W   #CUERPO_MEDIO_ANCHO+RADIO_ONDA,D0
            BGT     .FIN
            MOVE.W  LUCHADOR_Y(A1),D0           ; Se esquiva saltando por encima
            MOVE.W  LUCHADOR_ONDA_Y(A0),D1
            ADD.W   #RADIO_ONDA,D1
            MOVE.W  D0,D2
            SUB.W   #CUERPO_ALTURA,D2
            CMP.W   #ESTADO_CUBRIRSE,LUCHADOR_ESTADO(A1)
            BNE     .VERTICAL
            MOVE.W  D0,D2
            SUB.W   #CUERPO_ALTURA_CUBIERTO,D2

.VERTICAL   CMP.W   D2,D1                       ; Bola por encima de la cabeza
            BLT     .FIN
            SUB.W   #RADIO_ONDA*2,D1
            CMP.W   D0,D1                       ; Bola por debajo de los pies
            BGT     .FIN
            MOVE.W  #ONDA_DANO,D0
            MOVE.W  D0,(FUERZA_DEL_GOLPE)
            JSR     APLICAR_DANO

.APAGAR     CLR.W   LUCHADOR_ONDA_ACTIVA(A0)
.FIN        MOVEM.L (A7)+,D0-D2
            RTS

*-------------------------------------------------------------------------------
CHOQUE_DE_ONDAS
; Dos bolas chocan
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : D0-D1
*-------------------------------------------------------------------------------

            TST.W   (DATOS_JUGADOR_1+LUCHADOR_ONDA_ACTIVA)
            BEQ     .FIN
            TST.W   (DATOS_JUGADOR_2+LUCHADOR_ONDA_ACTIVA)
            BEQ     .FIN
            MOVE.W  (DATOS_JUGADOR_1+LUCHADOR_ONDA_X),D0
            SUB.W   (DATOS_JUGADOR_2+LUCHADOR_ONDA_X),D0
            BPL     .VALOR_ABSOLUTO
            NEG.W   D0

.VALOR_ABSOLUTO
            CMP.W   #RADIO_ONDA*2,D0
            BGT     .FIN
            CLR.W   (DATOS_JUGADOR_1+LUCHADOR_ONDA_ACTIVA)
            CLR.W   (DATOS_JUGADOR_2+LUCHADOR_ONDA_ACTIVA)
            MOVE.W  (DATOS_JUGADOR_1+LUCHADOR_ONDA_X),(CHISPA_X)
            MOVE.W  (DATOS_JUGADOR_1+LUCHADOR_ONDA_Y),(CHISPA_Y)
            MOVE.W  #8,(CHISPA_TIEMPO)
            MOVE.B  #SONIDO_PATADA,D1
            JSR     REPRODUCIR_SONIDO
.FIN        RTS

*-------------------------------------------------------------------------------
SEPARAR_LUCHADORES
; Impide que los luchadores se solapen
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : D0-D1
*-------------------------------------------------------------------------------

            CMP.W   #MODO_HORDA,(MODO_DE_JUEGO) ; Se pasa sobre un minion caído
            BNE     .CUERPOS
            CMP.W   #ESTADO_DERRIBADO,(DATOS_JUGADOR_2+LUCHADOR_ESTADO)
            BEQ     .FIN

.CUERPOS    MOVE.W  (DATOS_JUGADOR_1+LUCHADOR_Y),D0
            SUB.W   (DATOS_JUGADOR_2+LUCHADOR_Y),D0
            BPL     .ABSOLUTO_Y
            NEG.W   D0

.ABSOLUTO_Y
            CMP.W   #80,D0                      ; Se puede saltar por encima
            BGT     .FIN
            MOVE.W  (DATOS_JUGADOR_2+LUCHADOR_X),D0
            SUB.W   (DATOS_JUGADOR_1+LUCHADOR_X),D0 ; D0 = X2 - X1
            MOVE.W  #4,D1
            TST.W   D0
            BPL     .COMPROBAR
            NEG.W   D0
            NEG.W   D1

.COMPROBAR  CMP.W   #DISTANCIA_MINIMA,D0
            BGE     .FIN
            SUB.W   D1,(DATOS_JUGADOR_1+LUCHADOR_X)
            ADD.W   D1,(DATOS_JUGADOR_2+LUCHADOR_X)
.FIN        RTS

*-------------------------------------------------------------------------------
DIBUJAR_EFECTOS
; Dibuja las bolas y las chispa de impacto de estas
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D6/A0,-(A7)
            LEA     DATOS_JUGADOR_1,A0
            MOVE.L  #$000060FF,D6               ; Bola de J1: color naranja
            JSR     DIBUJAR_ONDA
            LEA     DATOS_JUGADOR_2,A0
            MOVE.L  #$00FF9020,D6               ; Bola de J2: color azul
            JSR     DIBUJAR_ONDA
            TST.W   (CHISPA_TIEMPO)
            BEQ     .FIN
            MOVE.L  #COLOR_AMARILLO,D1          ; Estrella de 4 lineas
            JSR     FIJAR_COLOR
            MOVE.W  #14,D0                      ; Crece al pasar el tiempo
            SUB.W   (CHISPA_TIEMPO),D0
            ADD.W   D0,D0
            MOVE.W  (CHISPA_X),D1
            SUB.W   D0,D1
            MOVE.W  (CHISPA_Y),D2
            MOVE.W  (CHISPA_X),D3
            ADD.W   D0,D3
            MOVE.W  D2,D4
            JSR     LINEA                       ; horizontal
            MOVE.W  (CHISPA_X),D1
            MOVE.W  D1,D3
            SUB.W   D0,D2
            ADD.W   D0,D4
            JSR     LINEA                       ; vertical
            SUB.W   D0,D1
            ADD.W   D0,D3
            JSR     LINEA                       ; diagonal 1
            EXG     D1,D3
            JSR     LINEA                       ; diagonal 2
.FIN        MOVEM.L (A7)+,D0-D6/A0
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_ONDA
; Dinuja la bola con el detalle del halo
; INPUT    : A0 = PROPIETARIO, D6.L = COLOR
; OUTPUT   : NADA
; MODIFICA : D0-D5
*-------------------------------------------------------------------------------

            TST.W   LUCHADOR_ONDA_ACTIVA(A0)
            BEQ     .FIN
            MOVE.L  D6,D1
            JSR     FIJAR_COLOR
            MOVE.W  LUCHADOR_ONDA_DIRECCION(A0),D5
            MULS    #-28,D5                     ; ESTELA: dos esferas mas pequeñas
            ADD.W   LUCHADOR_ONDA_X(A0),D5
            MOVE.W  #9,D0
            JSR     .ESFERA
            MOVE.W  LUCHADOR_ONDA_X(A0),D5
            MOVE.W  LUCHADOR_ANIMACION(A0),D0   ; Un radio palpitante
            AND.W   #3,D0
            ADD.W   #RADIO_ONDA,D0
            JSR     .ESFERA
            MOVE.L  #COLOR_BLANCO,D1
            JSR     FIJAR_COLOR
            MOVE.W  #9,D0

.ESFERA     MOVE.W  D5,D1                       ; Esfera de radio D0 en X = D5
            MOVE.W  D5,D3
            SUB.W   D0,D1
            ADD.W   D0,D3
            MOVE.W  LUCHADOR_ONDA_Y(A0),D2
            MOVE.W  D2,D4
            SUB.W   D0,D2
            ADD.W   D0,D4
            JSR     ELIPSE
.FIN        RTS
