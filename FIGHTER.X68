*-------------------------------------------------------------------------------
; Luchador: máquina de estados, física con gravedad y dibujo
; todas las subrutinas trabajan sobre la estructura apuntada por A0, de modo
; que el mismo código sirve para los dos jugadores.
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
INICIALIZAR_LUCHADOR
; Prepara un luchador para un asalto (no borra los asaltos ganados)
; INPUT    : A0 = LUCHADOR, D0.W = X INICIAL, D1.W = SENTIDO
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.W  D0,LUCHADOR_X(A0)
            MOVE.W  #ALTURA_SUELO,LUCHADOR_Y(A0)
            CLR.W   LUCHADOR_VELOCIDAD_X(A0)
            CLR.W   LUCHADOR_VELOCIDAD_Y(A0)
            CLR.W   LUCHADOR_ESTADO(A0)
            CLR.W   LUCHADOR_TIEMPO(A0)
            MOVE.W  D1,LUCHADOR_DIRECCION(A0)
            MOVE.W  #VIDA_MAXIMA,LUCHADOR_VIDA(A0)
            MOVE.W  #COSTE_ONDA,LUCHADOR_ENERGIA(A0)
            CLR.W   LUCHADOR_ENFRIAMIENTO(A0)
            CLR.W   LUCHADOR_YA_GOLPEO(A0)
            CLR.W   LUCHADOR_ANIMACION(A0)
            CLR.B   LUCHADOR_ENTRADA(A0)
            CLR.B   LUCHADOR_PULSACION(A0)
            CLR.W   LUCHADOR_ONDA_ACTIVA(A0)
            RTS

*-------------------------------------------------------------------------------
ENTRADA_LUCHADOR
; Entrega una nueva entrada al luchador y calcula sus flancos. Es la única vía
; de control: el teclado y la CPU usan esta subrutina.
; INPUT    : A0 = LUCHADOR, D0.B = BITS DE ENTRADA
; OUTPUT   : LUCHADOR_ENTRADA, LUCHADOR_PULSACION
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.L  D1,-(A7)
            MOVE.B  LUCHADOR_ENTRADA(A0),D1
            NOT.B   D1
            AND.B   D0,D1
            MOVE.B  D1,LUCHADOR_PULSACION(A0)
            MOVE.B  D0,LUCHADOR_ENTRADA(A0)
            MOVE.L  (A7)+,D1
            RTS

*-------------------------------------------------------------------------------
CAMBIAR_ESTADO
; Cambia de estado
; INPUT    : A0 = LUCHADOR, D0.W = ESTADO
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.W  D0,LUCHADOR_ESTADO(A0)
            CLR.W   LUCHADOR_TIEMPO(A0)
            CLR.W   LUCHADOR_YA_GOLPEO(A0)
            RTS

*-------------------------------------------------------------------------------
ACTUALIZAR_LUCHADOR
; Actualiza un luchador un tic: contadores, estado y física
; INPUT    : A0 = LUCHADOR, A1 = RIVAL
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2/A2,-(A7)
            ADDQ.W  #1,LUCHADOR_TIEMPO(A0)
            ADDQ.W  #1,LUCHADOR_ANIMACION(A0)
            TST.W   LUCHADOR_ENFRIAMIENTO(A0)
            BEQ     .ENERGIA
            SUBQ.W  #1,LUCHADOR_ENFRIAMIENTO(A0)
.ENERGIA    MOVE.W  LUCHADOR_ANIMACION(A0),D0   ; 1 de energía cada 4 tics
            AND.W   #3,D0
            BNE     .ESTADO
            CMP.W   #ENERGIA_MAXIMA,LUCHADOR_ENERGIA(A0)
            BGE     .ESTADO
            ADDQ.W  #1,LUCHADOR_ENERGIA(A0)
.ESTADO     MOVE.W  LUCHADOR_ESTADO(A0),D0      ; Salto a la rutina del estado
            LSL.W   #2,D0
            LEA     .TABLA,A2
            MOVE.L  (A2,D0.W),A2
            JSR     (A2)
            JSR     APLICAR_FISICA
            MOVEM.L (A7)+,D0-D2/A2
            RTS
.TABLA                  DC.L    TURNO_LIBRE,TURNO_LIBRE,TURNO_SALTO,TURNO_LIBRE,TURNO_PUNETAZO,TURNO_PATADA
            DC.L    TURNO_PATADA_AEREA,TURNO_ONDA,TURNO_GOLPEADO,ESTADO_SIN_CAMBIOS,ESTADO_SIN_CAMBIOS

*-------------------------------------------------------------------------------
TURNO_LIBRE
; Estados libres (reposo, andar, cubrirse): el jugador puede iniciar cualquier
; acción. Se comprueban por orden de prioridad.
; INPUT    : A0 = LUCHADOR, A1 = RIVAL
; OUTPUT   : NADA
; MODIFICA : D0-D2
*-------------------------------------------------------------------------------

            MOVE.W  #1,D0                       ; Mirar siempre al rival
            MOVE.W  LUCHADOR_X(A1),D1
            CMP.W   LUCHADOR_X(A0),D1
            BGE     .ENCARAR
            MOVE.W  #-1,D0
.ENCARAR    MOVE.W  D0,LUCHADOR_DIRECCION(A0)
            CLR.W   LUCHADOR_VELOCIDAD_X(A0)
            MOVE.B  LUCHADOR_PULSACION(A0),D2
            TST.W   LUCHADOR_ENFRIAMIENTO(A0)   ; Ataques solo sin enfriamiento
            BNE     .MOVIMIENTO
            BTST    #BIT_ONDA,D2
            BEQ     .SIN_ONDA
            CMP.W   #COSTE_ONDA,LUCHADOR_ENERGIA(A0)
            BLT     .SIN_ONDA
            TST.W   LUCHADOR_ONDA_ACTIVA(A0)    ; Solo una onda a la vez
            BNE     .SIN_ONDA
            SUB.W   #COSTE_ONDA,LUCHADOR_ENERGIA(A0)
            MOVE.W  #ESTADO_ONDA,D0
            BRA     CAMBIAR_ESTADO
.SIN_ONDA   BTST    #BIT_PUNETAZO,D2
            BEQ     .SIN_PUNETAZO
            MOVE.W  #ESTADO_PUNETAZO,D0
            BRA     CAMBIAR_ESTADO
.SIN_PUNETAZO
            BTST    #BIT_PATADA,D2
            BEQ     .MOVIMIENTO
            MOVE.W  #ESTADO_PATADA,D0
            BRA     CAMBIAR_ESTADO
.MOVIMIENTO MOVE.B  LUCHADOR_ENTRADA(A0),D2
            MOVE.W  #0,D1                       ; D1 = dirección pedida
            BTST    #BIT_IZQUIERDA,D2
            BEQ     .SIN_IZQUIERDA
            MOVE.W  #-1,D1
.SIN_IZQUIERDA
            BTST    #BIT_DERECHA,D2
            BEQ     .SIN_DERECHA
            ADDQ.W  #1,D1
.SIN_DERECHA
            BTST    #BIT_ARRIBA,D2
            BEQ     .SIN_SALTO
            MULS    #AVANCE_SALTO,D1
            MOVE.W  D1,LUCHADOR_VELOCIDAD_X(A0)
            MOVE.W  #IMPULSO_SALTO,LUCHADOR_VELOCIDAD_Y(A0)
            MOVE.W  #ESTADO_SALTO,D0
            BRA     CAMBIAR_ESTADO
.SIN_SALTO  BTST    #BIT_ABAJO,D2
            BEQ     .SIN_ABAJO
            MOVE.W  #ESTADO_CUBRIRSE,D0
            BRA     .CAMBIAR
.SIN_ABAJO  MOVE.W  #ESTADO_REPOSO,D0
            TST.W   D1
            BEQ     .CAMBIAR
            MULS    #VELOCIDAD_ANDAR,D1
            MOVE.W  D1,LUCHADOR_VELOCIDAD_X(A0)
            MOVE.W  #ESTADO_ANDAR,D0
.CAMBIAR    CMP.W   LUCHADOR_ESTADO(A0),D0      ; No reiniciar el mismo estado
            BNE     CAMBIAR_ESTADO
            RTS

*-------------------------------------------------------------------------------
TURNO_SALTO
; En el aire solo se puede lanzar la patada aerea
; INPUT    : A0 = LUCHADOR
; OUTPUT   : NADA
; MODIFICA : D0
*-------------------------------------------------------------------------------

            MOVE.B  LUCHADOR_PULSACION(A0),D0
            AND.B   #(1<<BIT_PUNETAZO)+(1<<BIT_PATADA),D0
            BEQ     ESTADO_SIN_CAMBIOS
            MOVE.W  #ESTADO_PATADA_AEREA,D0
            BRA     CAMBIAR_ESTADO

*-------------------------------------------------------------------------------
TURNO_PUNETAZO
; Puñetazo: al terminar vuelve a reposo con enfriamiento
; INPUT    : A0 = LUCHADOR
; OUTPUT   : NADA
; MODIFICA : D0
*-------------------------------------------------------------------------------

            CMP.W   #PUNETAZO_DURACION,LUCHADOR_TIEMPO(A0)
            BLT     ESTADO_SIN_CAMBIOS
            MOVE.W  #PUNETAZO_ENFRIAMIENTO,LUCHADOR_ENFRIAMIENTO(A0)
            MOVE.W  #ESTADO_REPOSO,D0
            BRA     CAMBIAR_ESTADO

*-------------------------------------------------------------------------------
TURNO_PATADA
; Patada
; INPUT    : A0 = LUCHADOR
; OUTPUT   : NADA
; MODIFICA : D0
*-------------------------------------------------------------------------------

            CMP.W   #PATADA_DURACION,LUCHADOR_TIEMPO(A0)
            BLT     ESTADO_SIN_CAMBIOS
            MOVE.W  #PATADA_ENFRIAMIENTO,LUCHADOR_ENFRIAMIENTO(A0)
            MOVE.W  #ESTADO_REPOSO,D0
            BRA     CAMBIAR_ESTADO

*-------------------------------------------------------------------------------
TURNO_ONDA
; Onda de energía: carga, disparo en el tic ONDA_INSTANTE_DISPARO Y recuperación
; INPUT    : A0 = LUCHADOR
; OUTPUT   : NADA
; MODIFICA : D0-D1
*-------------------------------------------------------------------------------

            CMP.W   #ONDA_INSTANTE_DISPARO,LUCHADOR_TIEMPO(A0)
            BNE     .COMPROBAR_FIN
            JSR     LANZAR_ONDA
.COMPROBAR_FIN
            CMP.W   #ONDA_DURACION,LUCHADOR_TIEMPO(A0)
            BLT     ESTADO_SIN_CAMBIOS
            MOVE.W  #ONDA_ENFRIAMIENTO,LUCHADOR_ENFRIAMIENTO(A0)
            MOVE.W  #ESTADO_REPOSO,D0
            BRA     CAMBIAR_ESTADO

*-------------------------------------------------------------------------------
TURNO_GOLPEADO
; Aturdido: el retroceso se frena poco a poco
; INPUT    : A0 = LUCHADOR
; OUTPUT   : NADA
; MODIFICA : D0
*-------------------------------------------------------------------------------

            MOVE.W  LUCHADOR_VELOCIDAD_X(A0),D0 ; VX = 3/4 DE VX
            ASR.W   #2,D0
            SUB.W   D0,LUCHADOR_VELOCIDAD_X(A0)
            CMP.W   #DURACION_ATURDIMIENTO,LUCHADOR_TIEMPO(A0)
            BLT     ESTADO_SIN_CAMBIOS
            CMP.W   #ALTURA_SUELO,LUCHADOR_Y(A0) ; No se recupera en el aire
            BLT     ESTADO_SIN_CAMBIOS
            MOVE.W  #ESTADO_REPOSO,D0
            BRA     CAMBIAR_ESTADO

*-------------------------------------------------------------------------------
ESTADO_SIN_CAMBIOS
; Nada que hacer (KO, victoria y estados en curso)
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            RTS

*-------------------------------------------------------------------------------
APLICAR_FISICA
; Aplica velocidad y gravedad, gestiona el aterrizaje y los límites
; INPUT    : A0 = LUCHADOR
; OUTPUT   : NADA
; MODIFICA : D0
*-------------------------------------------------------------------------------

            MOVE.W  LUCHADOR_VELOCIDAD_X(A0),D0
            ADD.W   D0,LUCHADOR_X(A0)
            CMP.W   #ALTURA_SUELO,LUCHADOR_Y(A0) ; En el suelo y sin impulso?
            BLT     .AEREA
            TST.W   LUCHADOR_VELOCIDAD_Y(A0)
            BGE     .LIMITES
.AEREA      MOVE.W  LUCHADOR_VELOCIDAD_Y(A0),D0
            ADD.W   D0,LUCHADOR_Y(A0)
            ADD.W   #GRAVEDAD,LUCHADOR_VELOCIDAD_Y(A0)
            CMP.W   #ALTURA_SUELO,LUCHADOR_Y(A0)
            BLT     .LIMITES
            MOVE.W  #ALTURA_SUELO,LUCHADOR_Y(A0) ; Aterrizaje
            CLR.W   LUCHADOR_VELOCIDAD_Y(A0)
            CLR.W   LUCHADOR_VELOCIDAD_X(A0)
            CMP.W   #ESTADO_SALTO,LUCHADOR_ESTADO(A0)
            BEQ     .ATERRIZAR
            CMP.W   #ESTADO_PATADA_AEREA,LUCHADOR_ESTADO(A0)
            BNE     .LIMITES
            MOVE.W  #PUNETAZO_ENFRIAMIENTO,LUCHADOR_ENFRIAMIENTO(A0)
.ATERRIZAR  MOVE.W  #ESTADO_REPOSO,D0
            JSR     CAMBIAR_ESTADO
.LIMITES    CMP.W   #LIMITE_IZQUIERDO,LUCHADOR_X(A0)
            BGE     .LIMITE_DERECHO
            MOVE.W  #LIMITE_IZQUIERDO,LUCHADOR_X(A0)
.LIMITE_DERECHO
            CMP.W   #LIMITE_DERECHO,LUCHADOR_X(A0)
            BLE     .FIN
            MOVE.W  #LIMITE_DERECHO,LUCHADOR_X(A0)
.FIN        RTS

*-------------------------------------------------------------------------------
TURNO_PATADA_AEREA
; Patada aerea: dura hasta aterrizar (lo gestiona APLICAR_FISICA)
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            RTS

*-------------------------------------------------------------------------------
ELEGIR_POSE
; Elige la pose segun el estado y el tiempo (animación)
; INPUT    : A0 = LUCHADOR
; OUTPUT   : D0.W = NUMERO DE SPRITE
; MODIFICA : D0
*-------------------------------------------------------------------------------

            MOVEM.L D1/A1,-(A7)
            MOVE.W  LUCHADOR_TIEMPO(A0),D1
            MOVE.W  LUCHADOR_ESTADO(A0),D0
            LSL.W   #2,D0
            LEA     .TABLA,A1
            MOVE.L  (A1,D0.W),A1
            JSR     (A1)
            ADD.W   LUCHADOR_PRIMER_SPRITE(A0),D0
            MOVEM.L (A7)+,D1/A1
            RTS
.TABLA                  DC.L    .REPOSO,.ANDAR,.SALTO,.CUBIERTO,.PUNETAZO,.PATADA
            DC.L    .PATADA_AEREA,.LANZA_ONDA,.GOLPEADO,.DERRIBADO,.VICTORIA
.REPOSO     MOVE.W  LUCHADOR_ANIMACION(A0),D0   ; Respiración: poses 0 Y 1
            LSR.W   #3,D0
            AND.W   #1,D0
            RTS
.ANDAR      MOVE.W  LUCHADOR_ANIMACION(A0),D0   ; Pasos: poses 2 Y 3
            LSR.W   #2,D0
            AND.W   #1,D0
            ADDQ.W  #2,D0
            RTS
.SALTO      MOVEQ   #4,D0
            RTS
.CUBIERTO   MOVEQ   #5,D0
            RTS
.PUNETAZO   MOVEQ   #6,D0                       ; Prepara - extiende - recoge
            CMP.W   #PUNETAZO_INICIO,D1
            BLT     .TERMINADO
            CMP.W   #PUNETAZO_FINAL+1,D1
            BGT     .TERMINADO
            MOVEQ   #7,D0
            RTS
.PATADA     MOVEQ   #8,D0
            CMP.W   #PATADA_INICIO,D1
            BLT     .TERMINADO
            CMP.W   #PATADA_FINAL+1,D1
            BGT     .TERMINADO
            MOVEQ   #9,D0
            RTS
.PATADA_AEREA
            MOVEQ   #10,D0
            RTS
.LANZA_ONDA MOVEQ   #11,D0                      ; Carga y disparo
            CMP.W   #ONDA_INSTANTE_DISPARO,D1
            BLT     .TERMINADO
            MOVEQ   #12,D0
.TERMINADO  RTS
.GOLPEADO   MOVEQ   #13,D0
            RTS
.DERRIBADO  MOVEQ   #13,D0                      ; Cae y queda tendido
            CMP.W   #ALTURA_SUELO,LUCHADOR_Y(A0)
            BLT     .TERMINADO
            MOVEQ   #14,D0
            RTS
.VICTORIA   MOVEQ   #15,D0
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_LUCHADOR
; Dibuja sombra, luchador Y, si la esta cargando, la esfera de energía
; INPUT    : A0 = LUCHADOR
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D4/A1,-(A7)
            MOVE.L  #$00183050,D1               ; Sombra en el suelo
            JSR     FIJAR_COLOR
            MOVE.W  LUCHADOR_X(A0),D1
            SUB.W   #40,D1
            MOVE.W  D1,D3
            ADD.W   #80,D3
            MOVE.W  #ALTURA_SUELO-5,D2
            MOVE.W  #ALTURA_SUELO+7,D4
            JSR     ELIPSE
            JSR     ELEGIR_POSE
            MOVE.W  LUCHADOR_X(A0),D1
            MOVE.W  LUCHADOR_Y(A0),D2
            MOVE.W  LUCHADOR_DIRECCION(A0),D3
            MOVE.L  LUCHADOR_PALETA(A0),A1
            JSR     DIBUJAR_SPRITE
            CMP.W   #ESTADO_ONDA,LUCHADOR_ESTADO(A0) ; Esfera creciente al cargar
            BNE     .FIN
            MOVE.W  LUCHADOR_TIEMPO(A0),D0
            CMP.W   #ONDA_INSTANTE_DISPARO,D0
            BGE     .FIN
            ADDQ.W  #4,D0
            MOVE.L  #$00FFF080,D1
            JSR     FIJAR_COLOR
            MOVE.W  LUCHADOR_DIRECCION(A0),D1
            MULS    #-22,D1                     ; A la altura de las manos
            ADD.W   LUCHADOR_X(A0),D1
            MOVE.W  D1,D3
            SUB.W   D0,D1
            ADD.W   D0,D3
            MOVE.W  LUCHADOR_Y(A0),D2
            SUB.W   #60,D2
            MOVE.W  D2,D4
            SUB.W   D0,D2
            ADD.W   D0,D4
            JSR     ELIPSE
.FIN        MOVEM.L (A7)+,D0-D4/A1
            RTS
