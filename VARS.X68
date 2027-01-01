*-------------------------------------------------------------------------------
; VARIABLES DEL JUEGO
*-------------------------------------------------------------------------------

ESTADO_DEL_JUEGO        DS.W    1               ; Menú or combate
MODO_DE_JUEGO           DS.W    1               ; Modo de juego
BOTON_ELEGIDO           DC.W    0               ; Botón seleccionado
FASE_COMBATE            DS.W    1               ; Fase del combate
TIEMPO_DE_FASE          DS.W    1               ; Tics en la fase
NUMERO_ASALTO           DS.W    1               ; Número de asalto
TIEMPO_RESTANTE         DS.W    1               ; Tics restantes del asalto
GANADOR                 DS.W    1               ; Ganador del asalto
EN_PAUSA                DS.W    1
RELOJ_FONDO             DC.W    0               ; Reloj de animación del fondo
SOL_Y                   DS.W    1               ; Altura del sol
CHISPA_TIEMPO           DS.W    1               ; Chispa: tics, X, Y
CHISPA_X                DS.W    1
CHISPA_Y                DS.W    1
FUERZA_DEL_GOLPE        DS.W    1               ; Fuerza del golpe (sonido)
ESPERA_MINION           DS.W    1
PASO_MINION             DS.W    1               ; Paso del patrón del minion
MINIONS_DERROTADOS      DS.W    1               ; Minions derrotados
CUENTA_NUEVO_MINION     DS.W    1               ; Espera hasta el siguiente
TEXTO_NUMERO            DS.B    6
MARCAS_ASALTO_X         DS.W    1               ; X de las marcas de asaltos
            DS.W    0
DATOS_JUGADOR_1         DS.B    LUCHADOR_TAMANO ; Luchador 1
DATOS_JUGADOR_2         DS.B    LUCHADOR_TAMANO ; Luchador 2
HISTORIAL               DS.W    4               ; Historial
            DS.W    0
MEMORIA_SPRITES         DS.B    TAMANO_MAXIMO_SPRITES ; Sprites cargados
