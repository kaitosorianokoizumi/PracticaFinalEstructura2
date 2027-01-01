*-------------------------------------------------------------------------------
; CONSTANTES DEL JUEGO
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
; ESTADOS DEL JUEGO
*-------------------------------------------------------------------------------

JUEGO_EN_MENU                   EQU     0       ; Pantalla inicial
JUEGO_EN_COMBATE                EQU     1       ; Combate

*-------------------------------------------------------------------------------
; MODOS DE JUEGO
*-------------------------------------------------------------------------------

MODO_DOS_JUGADORES              EQU     0       ; PvP
MODO_HORDA                      EQU     1       ; Jugador vs 100 minions
MODO_ENTRENAMIENTO              EQU     2       ; Entrenamiento

*-------------------------------------------------------------------------------
; FASES DE UN COMBATE
*-------------------------------------------------------------------------------

FASE_ANUNCIO                    EQU     0       ; Anuncio de la ronda
FASE_LUCHA                      EQU     1       ; Lucha
FASE_FIN_ASALTO                 EQU     2       ; K.O. o fin de tiempo
FASE_FIN_COMBATE                EQU     3       ; Fin del combate

DURACION_ANUNCIO                EQU     45      ; Duración del anuncio en TICS
DURACION_FIN_ASALTO             EQU     75      ; Duración del K.O. en TICS
SEGUNDOS_POR_ASALTO             EQU     60      ; Segundos por ronda
ASALTOS_PARA_GANAR              EQU     2       ; Rondas para ganar el combate

*-------------------------------------------------------------------------------
; ESTRUCTURA DE UN LUCHADOR. DESPLAZAMIENTOS SOBRE A0
*-------------------------------------------------------------------------------

LUCHADOR_X                      EQU     0       ; .W X del centro
LUCHADOR_Y                      EQU     2       ; .W Y de los pies
LUCHADOR_VELOCIDAD_X            EQU     4       ; .W velocidad horizontal
LUCHADOR_VELOCIDAD_Y            EQU     6       ; .W velocidad vertical
LUCHADOR_ESTADO                 EQU     8       ; .W estado
LUCHADOR_TIEMPO                 EQU     10      ; .W tics en el estado
LUCHADOR_DIRECCION              EQU     12      ; .W 1 derecha, -1 izquierda
LUCHADOR_VIDA                   EQU     14      ; .W vida
LUCHADOR_ENERGIA                EQU     16      ; .W energía
LUCHADOR_ENFRIAMIENTO           EQU     18      ; .W enfriamiento de ataque
LUCHADOR_YA_GOLPEO              EQU     20      ; .W el ataque actual ya ha impactado
LUCHADOR_ANIMACION              EQU     22      ; .W contador de animación
LUCHADOR_VICTORIAS              EQU     24      ; .W rondas ganadas
LUCHADOR_ENTRADA                EQU     26      ; .B entradas actuales
LUCHADOR_PULSACION              EQU     27      ; .B flancos de subida
LUCHADOR_PALETA                 EQU     28      ; .L paleta
LUCHADOR_PRIMER_SPRITE          EQU     32      ; .W primer sprite del personaje
LUCHADOR_ONDA_ACTIVA            EQU     34      ; .W bola activa
LUCHADOR_ONDA_X                 EQU     36      ; .W X de la bola
LUCHADOR_ONDA_Y                 EQU     38      ; .W Y de la bola
LUCHADOR_ONDA_DIRECCION         EQU     40      ; .W sentido de la bola
LUCHADOR_TAMANO                 EQU     42

*-------------------------------------------------------------------------------
; ESTADOS DEL LUCHADOR
*-------------------------------------------------------------------------------

ESTADO_REPOSO                   EQU     0       ; Reposo
ESTADO_ANDAR                    EQU     1       ; Mover
ESTADO_SALTO                    EQU     2       ; Salto
ESTADO_CUBRIRSE                 EQU     3       ; Agachar
ESTADO_PUNETAZO                 EQU     4       ; Puñetazo
ESTADO_PATADA                   EQU     5       ; Patada
ESTADO_PATADA_AEREA             EQU     6       ; Patada voladora
ESTADO_ONDA                     EQU     7       ; Bola de energía
ESTADO_GOLPEADO                 EQU     8       ; Golpeado
ESTADO_DERRIBADO                EQU     9       ; Fuera de combate
ESTADO_VICTORIA                 EQU     10      ; Victoria

*-------------------------------------------------------------------------------
; FISICA
*-------------------------------------------------------------------------------

ALTURA_SUELO                    EQU     436     ; Suelo
LIMITE_IZQUIERDO                EQU     40      ; Límites horizontales
LIMITE_DERECHO                  EQU     ANCHO_PANTALLA-40
GRAVEDAD                        EQU     2       ; PIXELS/TIC por TIC
IMPULSO_SALTO                   EQU     -22     ; Impulso inicial del salto
AVANCE_SALTO                    EQU     7       ; Avance durante del salto
VELOCIDAD_ANDAR                 EQU     6       ; Velocidad al moverse
DISTANCIA_MINIMA                EQU     48      ; Separación MIN entre cuerpos

*-------------------------------------------------------------------------------
; COMBATE
*-------------------------------------------------------------------------------

VIDA_MAXIMA                     EQU     100
ENERGIA_MAXIMA                  EQU     100
COSTE_ONDA                      EQU     50      ; ENERGIA que gasta la bola
DURACION_ATURDIMIENTO           EQU     10      ; Tics de aturdimiento
CUERPO_MEDIO_ANCHO              EQU     20      ; Media anchura del cuerpo
CUERPO_ALTURA                   EQU     130     ; Altura de pie
CUERPO_ALTURA_CUBIERTO          EQU     100     ; Altura cubierto
VELOCIDAD_ONDA                  EQU     11      ; Velocidad de la bola
RADIO_ONDA                      EQU     16      ; Radio de la bola

; PUÑETAZO. Declaramos duración, enfriamiento, ventana activa y daño
PUNETAZO_DURACION               EQU     10
PUNETAZO_ENFRIAMIENTO           EQU     6
PUNETAZO_INICIO                 EQU     3
PUNETAZO_FINAL                  EQU     6
PUNETAZO_DANO                   EQU     6

; PATADA. Declaramos duración, enfriamiento, ventana activa y daño
PATADA_DURACION                 EQU     16
PATADA_ENFRIAMIENTO             EQU     8
PATADA_INICIO                   EQU     5
PATADA_FINAL                    EQU     9
PATADA_DANO                     EQU     10
PATADA_AEREA_DANO               EQU     9       ; Patada voladora

; Onda
ONDA_INSTANTE_DISPARO           EQU     12      ; Tic en el que sale la onda
ONDA_DURACION                   EQU     22
ONDA_ENFRIAMIENTO               EQU     10
ONDA_DANO                       EQU     20

*-------------------------------------------------------------------------------
; MODO MINIONS
*-------------------------------------------------------------------------------

TOTAL_MINIONS                   EQU     100     ; MINIONS que hay que derrotar
VIDA_MINION                     EQU     10      ; Vida de cada minion
REDUCCION_DANO_MINION           EQU     1       ; Su daño se divide entre 2^REDUCCION_DANO_MINION
VIDA_POR_MINION                 EQU     4       ; Vida que recupera el jugador
ESPERA_NUEVO_MINION             EQU     30      ; Tics hasta que entre el siguiente
DISTANCIA_ATAQUE_MINION         EQU     90      ; Distancia a la que ataca
BARRA_MINION_X                  EQU     ANCHO_PANTALLA-220 ; Barra de vida del minion

*-------------------------------------------------------------------------------
; SPRITES
*-------------------------------------------------------------------------------

ESCALA_SPRITE                   EQU     2       ; 1 celda = 2^ESCALA_SPRITE píxeles
POSES_POR_LUCHADOR              EQU     16      ; Poses por personaje
ROTULO_TITULO_1                 EQU     32      ; ROTULOS. Ver GENERADOR PY
ROTULO_TITULO_2                 EQU     33
ROTULO_KO                       EQU     34
ROTULO_RONDA_1                  EQU     35
ROTULO_LUCHA                    EQU     38
ROTULO_TIEMPO                   EQU     39
TAMANO_MAXIMO_SPRITES           EQU     40000   ; Tamaño del buffer de sprites

*-------------------------------------------------------------------------------
; SONIDOS
*-------------------------------------------------------------------------------

SONIDO_PUNETAZO                 EQU     0
SONIDO_PATADA                   EQU     1
SONIDO_ONDA                     EQU     2
SONIDO_KO                       EQU     3

*-------------------------------------------------------------------------------
; MENU
*-------------------------------------------------------------------------------

BOTON_X                         EQU     160     ; Posición y tamaño de los
                                                ; botones
BOTON_ANCHO                     EQU     320
BOTON_Y                         EQU     184
BOTON_ALTO                      EQU     38
BOTON_SEPARACION                EQU     48
NUMERO_BOTONES                  EQU     4

*-------------------------------------------------------------------------------
; COLORES ($00BBGGRR)
*-------------------------------------------------------------------------------

COLOR_BLANCO                    EQU     $00FFFFFF
COLOR_NEGRO                     EQU     $00000000
COLOR_PANEL                     EQU     $00301820 ; Fondo de paneles
COLOR_AMARILLO                  EQU     $0000D8FF
COLOR_ROJO                      EQU     $002830E0
COLOR_VERDE                     EQU     $0050D050
COLOR_AZUL                      EQU     $00F0A040
COLOR_GRIS                      EQU     $00808080
