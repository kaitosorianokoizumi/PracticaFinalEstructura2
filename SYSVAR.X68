*-------------------------------------------------------------------------------
; VARIABLES DEL SISTEMA
*-------------------------------------------------------------------------------

TICS_PENDIENTES         DS.B    1               ; Tics pendientes de atender
TECLADO_JUGADOR_1       DS.B    1               ; Teclas jugador 1
TECLADO_JUGADOR_2       DS.B    1               ; Teclas jugador 2
PULSACION_JUGADOR_1     DS.B    1               ; Flancos jugador 1
PULSACION_JUGADOR_2     DS.B    1               ; Flancos jugador 2
TECLAS_SISTEMA          DS.B    1               ; Teclas de sistema
PULSACION_SISTEMA       DS.B    1
RATON_BOTON             DS.B    1               ; Botón del ratón
RATON_CLIC              DS.B    1               ; Se acaba de pulsar
RATON_MOVIDO            DS.B    1               ; El ratón se ha movido
            DS.W    0
RATON_X                 DS.W    1               ; Posición del ratón
RATON_Y                 DS.W    1
