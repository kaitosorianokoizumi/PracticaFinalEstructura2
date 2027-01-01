*-------------------------------------------------------------------------------
; CONSTANTES DEL SISTEMA: pantalla, cronómetro y teclado
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
; PANTALLA
*-------------------------------------------------------------------------------

ANCHO_PANTALLA                  EQU     640     ; Width en píxeles
ALTO_PANTALLA                   EQU     480     ; Heigth en píxeles

*-------------------------------------------------------------------------------
; TEMPORIZADOR
*-------------------------------------------------------------------------------
; FRAMES_PER_SECOND es el ritmo objetivo. El juego está ajustado para 30 FPS.

FRAMES_PER_SECOND               EQU     30
MILISEGUNDOS_POR_TIC            EQU     1000/FRAMES_PER_SECOND ; Periodo del
                                                               ; temporizador ms.
MAXIMO_SALTO_DIBUJOS            EQU     4       ; El máximo de actualizaciones
                                                ; por dibujo.
RETARDO_DE_PRUEBA               EQU     0       ; Retardo artificial al dibujar
                                                ; (1/100s).
NIVEL_INTERRUPCION              EQU     1       ; Nivel de interrumpción del timer

*-------------------------------------------------------------------------------
; CODIGOS DE TECLA
*-------------------------------------------------------------------------------

TECLA_IZQUIERDA                 EQU     $25
TECLA_ARRIBA                    EQU     $26
TECLA_DERECHA                   EQU     $27
TECLA_ABAJO                     EQU     $28
TECLA_ENTER                     EQU     $0D
TECLA_ESCAPE                    EQU     $1B
TECLA_ESPACIO                   EQU     $20

*-------------------------------------------------------------------------------
; BITS DE ENTRADA DE CADA JUGADOR "TECLADO_JUGADOR_1", "TECLADO_JUGADOR_2" y  FG.IN
*-------------------------------------------------------------------------------

BIT_IZQUIERDA                   EQU     0
BIT_DERECHA                     EQU     1
BIT_ARRIBA                      EQU     2
BIT_ABAJO                       EQU     3
BIT_PUNETAZO                    EQU     4
BIT_PATADA                      EQU     5
BIT_ONDA                        EQU     6
BIT_SISTEMA                     EQU     7       ; J1: pausa "P" / J2: ESC

*-------------------------------------------------------------------------------
; BITS DE TECLAS DE SISTEMA "TECLAS_SISTEMA"
*-------------------------------------------------------------------------------

BIT_ACEPTAR                     EQU     0       ; ENTER or espacio
