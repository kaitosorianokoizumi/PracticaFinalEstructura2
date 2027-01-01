*-------------------------------------------------------------------------------
; SYSTEMA: inicialización, temporizador por interrupción, teclado y ratón
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
INICIALIZAR_SISTEMA
; Inicializa el sistema
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            JSR     INICIALIZAR_TECLADO
            JSR     INICIALIZAR_PANTALLA
            JSR     INICIALIZAR_TEMPORIZADOR
            RTS

*-------------------------------------------------------------------------------
INICIALIZAR_PANTALLA
; Resolución, modo ventana y doble buffer
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D1,-(A7)
            MOVE.B  #33,D0                      ; Resolución
            MOVE.L  #(ANCHO_PANTALLA<<16)+ALTO_PANTALLA,D1
            TRAP    #15
            MOVE.L  #1,D1                       ; Modo ventana
            TRAP    #15
            MOVE.B  #92,D0                      ; Activa el doble buffer
            MOVE.B  #17,D1
            TRAP    #15
            MOVE.B  #11,D0                      ; Limpia la pantalla
            MOVE.W  #$FF00,D1
            TRAP    #15
            MOVE.B  #12,D0                      ; Sin eco de teclado
            CLR.B   D1
            TRAP    #15
            MOVE.B  #24,D0                      ; Sin atajos del simulador, para
            MOVE.L  #1,D1                       ; Poder leer todas las teclas
            TRAP    #15
            MOVEM.L (A7)+,D0-D1
            RTS

*-------------------------------------------------------------------------------
INICIALIZAR_TEMPORIZADOR
; Instala y activa la interrupción periódica del temporizador
; INPUT    : NADA
; OUTPUT   : (TICS_PENDIENTES) SE INCREMENTA CADA MILISEGUNDOS_POR_TIC MILISEGUNDOS
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D3,-(A7)
            CLR.B   (TICS_PENDIENTES)
            MOVE.L  #INTERRUPCION_TEMPORIZADOR,($60+NIVEL_INTERRUPCION*4) ; Vector de interrupción
            MOVE.B  #32,D0
            MOVE.B  #5,D1                       ; Permite procesar excepciones
            TRAP    #15
            MOVE.B  #6,D1                       ; Auto-IRQ periódica
            MOVE.B  #$80+NIVEL_INTERRUPCION,D2
            MOVE.L  #MILISEGUNDOS_POR_TIC,D3
            TRAP    #15
            ANDI.W  #$F8FF,SR                   ; Habilita las interrupciones
            MOVEM.L (A7)+,D0-D3
            RTS

*-------------------------------------------------------------------------------
INTERRUPCION_TEMPORIZADOR
; Rutina de servicio del temporizador
; INPUT    : NADA
; OUTPUT   : (TICS_PENDIENTES)+1
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            ADDQ.B  #1,(TICS_PENDIENTES)
            RTE

*-------------------------------------------------------------------------------
MOSTRAR_PANTALLA
; Vuelca el buffer oculto a la pantalla
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D1,-(A7)
            IFNE    RETARDO_DE_PRUEBA
            MOVE.B  #23,D0                      ; Carga artificial de prueba
            MOVE.L  #RETARDO_DE_PRUEBA,D1
            TRAP    #15
            ENDC
            MOVE.B  #94,D0                      ; Repinta la pantalla
            TRAP    #15
            MOVEM.L (A7)+,D0-D1
            RTS

*-------------------------------------------------------------------------------
INICIALIZAR_TECLADO
; Borra las variables de teclado y ratón
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            CLR.B   (TECLADO_JUGADOR_1)
            CLR.B   (TECLADO_JUGADOR_2)
            CLR.B   (PULSACION_JUGADOR_1)
            CLR.B   (PULSACION_JUGADOR_2)
            CLR.B   (TECLAS_SISTEMA)
            CLR.B   (PULSACION_SISTEMA)
            CLR.B   (RATON_BOTON)
            CLR.B   (RATON_CLIC)
            CLR.B   (RATON_MOVIDO)
            CLR.W   (RATON_X)
            CLR.W   (RATON_Y)
            RTS

*-------------------------------------------------------------------------------
DETECTAR_TECLADO
; Lee el teclado. Cada llamada a la tarea 19 consulta 4 teclas; EMPAQUETAR_TECLAS las
; convierte en 4 bits. La primera consulta queda en los bits altos.
; INPUT    : NADA
; OUTPUT   : TECLADO_JUGADOR_1, TECLADO_JUGADOR_2, TECLAS_SISTEMA Y SUS FLANCOS DE SUBIDA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D3,-(A7)
            CLR.B   D2                          ; Jugador 1
            MOVE.L  #('P'<<24)+('H'<<16)+('G'<<8)+'F',D1
            JSR     EMPAQUETAR_TECLAS
            MOVE.L  #('S'<<24)+('W'<<16)+('D'<<8)+'A',D1
            JSR     EMPAQUETAR_TECLAS
            MOVE.B  (TECLADO_JUGADOR_1),D0      ; Flanco = no anterior y actual
            NOT.B   D0
            AND.B   D2,D0
            MOVE.B  D0,(PULSACION_JUGADOR_1)
            MOVE.B  D2,(TECLADO_JUGADOR_1)

            CLR.B   D2                          ; Jugador 2
            MOVE.L  #(TECLA_ESCAPE<<24)+('L'<<16)+('K'<<8)+'J',D1
            JSR     EMPAQUETAR_TECLAS
            MOVE.L  #(TECLA_ABAJO<<24)+(TECLA_ARRIBA<<16)+(TECLA_DERECHA<<8)+TECLA_IZQUIERDA,D1
            JSR     EMPAQUETAR_TECLAS
            MOVE.B  (TECLADO_JUGADOR_2),D0
            NOT.B   D0
            AND.B   D2,D0
            MOVE.B  D0,(PULSACION_JUGADOR_2)
            MOVE.B  D2,(TECLADO_JUGADOR_2)

            CLR.B   D2                          ; Teclas de sistema
            MOVE.L  #(TECLA_ESPACIO<<24)+(TECLA_ESPACIO<<16)+(TECLA_ESPACIO<<8)+TECLA_ENTER,D1
            JSR     EMPAQUETAR_TECLAS
            TST.B   D2                          ; Cualquiera de las dos vale
            SNE     D2
            AND.B   #1,D2
            MOVE.B  (TECLAS_SISTEMA),D0
            NOT.B   D0
            AND.B   D2,D0
            MOVE.B  D0,(PULSACION_SISTEMA)
            MOVE.B  D2,(TECLAS_SISTEMA)
            MOVEM.L (A7)+,D0-D3
            RTS

*-------------------------------------------------------------------------------
EMPAQUETAR_TECLAS
; Consulta 4 teclas y añade 4 bits a D2 (la tarea 19 devuelve un byte $FF o
; $00 por tecla)
; INPUT    : D1.L = 4 CODIGOS DE TECLA, D2.B = BITS PREVIOS
; OUTPUT   : D2.B CON 4 BITS NUEVOS EN LA PARTE BAJA
; MODIFICA : D0,D1,D3
*-------------------------------------------------------------------------------

            MOVE.B  #19,D0
            TRAP    #15
            MOVE.W  #3,D3
.BUCLE      LSL.L   #8,D1                       ; El bit que sale va a X
            ROXL.B  #1,D2                       ; Y de X entra en D2
            DBRA    D3,.BUCLE
            RTS

*-------------------------------------------------------------------------------
DETECTAR_RATON
; Lee el estado actual del ratón
; INPUT    : NADA
; OUTPUT   : RATON_X, RATON_Y, RATON_BOTON, RATON_CLIC (FLANCO IZQUIERDO), RATON_MOVIDO
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2,-(A7)
            MOVE.B  #61,D0
            CLR.B   D1                          ; 0 = estado actual
            TRAP    #15
            AND.B   #1,D0                       ; Botón izquierdo
            MOVE.B  (RATON_BOTON),D2
            NOT.B   D2
            AND.B   D0,D2
            MOVE.B  D2,(RATON_CLIC)
            MOVE.B  D0,(RATON_BOTON)
            CLR.B   (RATON_MOVIDO)
            CMP.W   (RATON_X),D1                ; X en la palabra baja
            BEQ     .COMPROBAR_Y
            MOVE.B  #1,(RATON_MOVIDO)

.COMPROBAR_Y
            MOVE.W  D1,(RATON_X)
            SWAP    D1                          ; Y en la palabra alta
            CMP.W   (RATON_Y),D1
            BEQ     .GUARDAR_Y
            MOVE.B  #1,(RATON_MOVIDO)

.GUARDAR_Y  MOVE.W  D1,(RATON_Y)
            MOVEM.L (A7)+,D0-D2
            RTS
