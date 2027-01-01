*-------------------------------------------------------------------------------
; Historial de victorias en DATA/STATS.DAT (4 palabras):
; J1 vs J2, J2 vs J1, record de bajas en hoard, hordas completadas
*-------------------------------------------------------------------------------

TAMANO_HISTORIAL                EQU     8

*-------------------------------------------------------------------------------
CARGAR_HISTORIAL
; Carga el historial. Si no existe o está incompleto, se pone a 0.
; INPUT    : NADA
; OUTPUT   : "HISTORIAL"
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2/A1,-(A7)
            CLR.L   (HISTORIAL)
            CLR.L   (HISTORIAL+4)
            MOVE.B  #51,D0
            LEA     NOMBRE_FICHERO_HISTORIAL,A1
            TRAP    #15
            TST.W   D0
            BNE     .CERRAR
            MOVE.B  #53,D0
            LEA     HISTORIAL,A1
            MOVE.L  #TAMANO_HISTORIAL,D2
            TRAP    #15
            CMP.L   #TAMANO_HISTORIAL,D2
            BEQ     .CERRAR
            CLR.L   (HISTORIAL)
            CLR.L   (HISTORIAL+4)
.CERRAR     MOVE.B  #50,D0
            TRAP    #15
            MOVEM.L (A7)+,D0-D2/A1
            RTS

*-------------------------------------------------------------------------------
GUARDAR_HISTORIAL
; Guarda el historial
; INPUT    : "HISTORIAL"
; OUTPUT   : FICHERO DATA/STATS.DAT
; MODIFICA : NADA
*-------------------------------------------------------------------------------

            MOVEM.L D0-D2/A1,-(A7)
            MOVE.B  #52,D0                      ; crea o sobreescribe
            LEA     NOMBRE_FICHERO_HISTORIAL,A1
            TRAP    #15
            TST.W   D0
            BNE     .CERRAR
            MOVE.B  #54,D0
            LEA     HISTORIAL,A1
            MOVE.L  #TAMANO_HISTORIAL,D2
            TRAP    #15

.CERRAR     MOVE.B  #50,D0
            TRAP    #15
            MOVEM.L (A7)+,D0-D2/A1
            RTS

NOMBRE_FICHERO_HISTORIAL DC.B    'DATA/STATS.DAT',0
            DS.W    0
