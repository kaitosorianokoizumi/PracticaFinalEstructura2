# SUNSET FIGHTER
> Videojuego de lucha, al estilo Street Fighter, programado en ensamblador Motorola 68000 con EASy68K.
> Práctica final de Estructura de Computadores II.
> Curso 2026/2027

# Autores
    Fatima Azdad Kohkoh
    Kaito Soriano

# Modos de juego
1. Jugador contra jugador (PvP): combate al mejor de 2 de 60 segundos.
2. Horda: 100 minions aparecen de uno en uno. Se gana al derrotarlos a todos.
3. Entrenamiento: el rival no se mueve y recupera su vida.

# Controles
Jugador 1
- Caminar: A y D
- Saltar: W
- Agacharse/cubrirse: S
- Puñetazo: F
- Patada: G
- Bola: H


Jugador 2
- Caminar: flechas izquierda y derecha
- Saltar: flecha arriba
- Agacharse/cubrirse: flecha abajo
- Puñetazo: J
- Patada: K
- Bola: L

- P: para pausar.
- ESC: para volver al menú.

> El menú se maneja con el ratón o el teclado (ENTER o espacio para elegir).
> La bola de energía necesita al menos media barra de energía.


# Ejecución
Abre JOC/MAIN.X68. No ensambles los demás archivos por separado.


# Características
- Sprites, rótulos y textos cargados desde un fichero externo.
- Historial de victorias y récord de la horda guardados en disco.
- Control del menú con ratón.
- Fotogramas dinámicos dónde la velocidad del juego se mantiene aunque bajen los dibujos.
- Fondo de atardecer animado, salto con gravedad y efectos de sonido.


# Estructura
- MAIN.X68: Inicialización y bucle principal
- SYSTEM.X68: Pantalla, temporizador, teclado y ratón
- UTIL.X68, GFX.X68: Dibujo y sprites
- BACKGND.X68: Fondo animado
- FIGHTER.X68, COMBAT.X68: Luchadores y combate
- HORDE.X68: Modo 100 minions
- MATCH.X68, HUD.X68: Rondas y marcadores
- MENU.X68, STATES.X68: Menú y estados del juego
- FILES.X68, AUDIO.X68: Historial y sonido
- CONST.X68, SYSCONST.X68, NUMEROS_TEXTO.X68: Constantes
- VARS.X68, SYSVAR.X68: Variables
- DATA/, SND/ : Sprites y sonidos
- TOOLS/generar_recursos.py: Genera los sprites y sonidos (requiere Python y Pillow)


# Referencias
- https://github.com/aburguera/SFIGHTER
- https://github.com/aburguera/YAP
- https://github.com/aburguera/YAR
- https://github.com/JacobEdelen/DragonBallZ-Easy68K/tree/master/WorldTournament
- https://acorn.huininga.nl/pub/projects/CiscOS/_emulators/EASy68Ksource/EASy68K_Help/graphics.htm
- https://www.slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation
- https://gafferongames.com/post/fix_your_timestep/
- https://pillow.readthedocs.io/en/stable/reference/ImageDraw.html
- https://web.cs.wpi.edu/~claypool/courses/frontiers-06/samples/pixel-artist/chapter9.htm
