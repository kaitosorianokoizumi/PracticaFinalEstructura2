*-------------------------------------------------------------------------------
; Title      : SUNSET FIGHTER
; Written by : Fatima Azdad Kohkoh
;              Kaito Soriano -
; Date       : CURSO 2026/2027 - ESTRUCTURA DE COMPUTADORES II
; Description: DOS LUCHADORES SE ENFRENTAN AL MEJOR DE 2.
;              MODOS: PvP, HORDA (100 MINIONS CPU) y ENTRENAMIENTO.
;              Controles:
;                J1: A y D mover, W saltar, S agachar, F puño, G patada, H bola
;                J2: FLECHAS, J puño, K patada, L bola.
;              EXTRA: P para pausar, ESC para volver al menú.
*-------------------------------------------------------------------------------

            ORG     $1000

*-------------------------------------------------------------------------------
; CONSTANTES
*-------------------------------------------------------------------------------

            INCLUDE "SYSCONST.X68"              ; Constantes del sistema
            INCLUDE "CONST.X68"                 ; Constantes del juego
            INCLUDE "NUMEROS_TEXTO.X68"         ; Números de los textos

*-------------------------------------------------------------------------------
; PROGRAMA PRINCIPAL
*-------------------------------------------------------------------------------

START       JSR     INICIALIZAR_SISTEMA      ; Pantalla, teclado y reloj
            JSR     CARGAR_SPRITES           ; Carga los sprites desde el disco
            JSR     CARGAR_HISTORIAL         ; Carga el historial de victorias
            JSR     INICIALIZAR_SONIDO       ; Carga los sonidos
            JSR     INICIALIZAR_MENU         ; Comienzo en el menú

; BUCLE PRINCIPAL: La lógica se ejecuta una por cada tic del reloj y el
; dibujo una sola vez. Si dibujar tarda más de un tic, se acumulan y la
; siguiente vuelta ejecuta varias actualizaciones, que son los FPS dinámicos.

BUCLE_PRINCIPAL
            TST.B   (TICS_PENDIENTES)           ; Espera al menos 1 tic
            BEQ     BUCLE_PRINCIPAL
            CLR.W   D7
            MOVE.B  (TICS_PENDIENTES),D7
            SUB.B   D7,(TICS_PENDIENTES)        ; Resta solo los tics atendidos
            CMP.W   #MAXIMO_SALTO_DIBUJOS,D7    ; Limita el salto de fotogramas
            BLE     .LEER
            MOVE.W  #MAXIMO_SALTO_DIBUJOS,D7

.LEER       JSR     DETECTAR_TECLADO
            JSR     DETECTAR_RATON
            SUBQ.W  #1,D7

.ACTUALIZAR JSR     ACTUALIZAR_JUEGO            ; Lógica, una vez por tic
            CLR.B   (PULSACION_SISTEMA)         ; Los flancos solo valen una vez
            CLR.B   (PULSACION_JUGADOR_1)
            CLR.B   (PULSACION_JUGADOR_2)
            CLR.B   (RATON_CLIC)
            DBRA    D7,.ACTUALIZAR
            JSR     DIBUJAR_JUEGO               ; Dibuja en el buffer oculto
            JSR     MOSTRAR_PANTALLA            ; Vuelca el buffer a la
                                                ; pantalla, lo muestra
            BRA     BUCLE_PRINCIPAL

*-------------------------------------------------------------------------------
; CODIGO
*-------------------------------------------------------------------------------

            INCLUDE "SYSTEM.X68"                ; Pantalla, tiempo y entradas
            INCLUDE "UTIL.X68"                  ; Dibujo básico y nums
            INCLUDE "GFX.X68"                   ; Sprites
            INCLUDE "FILES.X68"                 ; Historial de victorias
            INCLUDE "AUDIO.X68"                 ; Sonido
            INCLUDE "BACKGND.X68"               ; Fondo
            INCLUDE "FIGHTER.X68"               ; Máquina de estados del luchador
            INCLUDE "COMBAT.X68"                ; Golpes
            INCLUDE "HORDE.X68"                 ; Modo 100 MINIONS
            INCLUDE "HUD.X68"                   ; Marcadores
            INCLUDE "MATCH.X68"                 ; Rondas/luchas
            INCLUDE "MENU.X68"                  ; El menú/pantalla inicial
            INCLUDE "STATES.X68"                ; Máquina de estados del juego

*-------------------------------------------------------------------------------
; VARIABLES
*-------------------------------------------------------------------------------

            INCLUDE "SYSVAR.X68"                ; Variables del SISTEMA
            INCLUDE "VARS.X68"                  ; Variables del JUEGO

            END     START
