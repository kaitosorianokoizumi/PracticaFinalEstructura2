*-------------------------------------------------------------------------------
; ESTADOS DEL JUEGO
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
ACTUALIZAR_JUEGO
; Actualiza el estado actual un tic
; INPUT    : (ESTADO_DEL_JUEGO)
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D7/A0-A1,-(A7)
            TST.W   (ESTADO_DEL_JUEGO)
            BNE     .COMBATE
            JSR     ACTUALIZAR_MENU
            BRA     .FIN
.COMBATE    JSR     ACTUALIZAR_PARTIDA
.FIN        MOVEM.L (A7)+,D0-D7/A0-A1
            RTS

*-------------------------------------------------------------------------------
DIBUJAR_JUEGO
; Dibuja el estado actual
; INPUT    : "ESTADO_DEL_JUEGO"
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            TST.W   (ESTADO_DEL_JUEGO)
            BEQ     DIBUJAR_MENU
            BRA     DIBUJAR_COMBATE
