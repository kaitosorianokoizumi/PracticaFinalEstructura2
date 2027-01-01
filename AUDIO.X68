*-------------------------------------------------------------------------------
; SONIDO: Efectos wav cargados en memoria
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
INICIALIZAR_SONIDO
; Carga los 4 efectos. Si alguno falta, el juego se inicia de igual manera sin
; este.
; INPUT    : NADA
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2/A1,-(A7)
            MOVE.B  #SONIDO_PUNETAZO,D1
            LEA     .PUNETAZO,A1
            MOVE.B  #71,D0
            TRAP    #15
            MOVE.B  #SONIDO_PATADA,D1
            LEA     .PATADA,A1
            MOVE.B  #71,D0
            TRAP    #15
            MOVE.B  #SONIDO_ONDA,D1
            LEA     .ONDA,A1
            MOVE.B  #71,D0
            TRAP    #15
            MOVE.B  #SONIDO_KO,D1
            LEA     .DERRIBADO,A1
            MOVE.B  #71,D0
            TRAP    #15
            MOVEM.L (A7)+,D0-D2/A1
            RTS
.PUNETAZO               DC.B    'SND/PUNCH.WAV',0
.PATADA                 DC.B    'SND/KICK.WAV',0
.ONDA                   DC.B    'SND/ONDA.WAV',0   ; Onda es la bola que lanzan
.DERRIBADO              DC.B    'SND/KO.WAV',0
            DS.W    0

*-------------------------------------------------------------------------------
REPRODUCIR_SONIDO
; Reproduce un efecto
; INPUT    : D1.B = IDENTIFICADOR
; OUTPUT   : NADA
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVE.L  D0,-(A7)
            MOVE.B  #72,D0
            TRAP    #15
            MOVE.L  (A7)+,D0
            RTS
