"""Genera DATA/SPRITES.BIN y los WAV de SND/ (requiere Pillow).

Cada pose se define como un esqueleto, se rasteriza en una rejilla de celdas
(1 celda = 4 pixeles en el juego), se fusiona en rectangulos del mismo color
y se guarda en binario big-endian, listo para el 68000.
"""
import math, os, random, struct, wave
from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
W, H, CX, CY = 56, 40, 28, 38          # lienzo y punto de anclaje (pies)
PIEL, PIEL2, ROPA, ROPA2, CINTO, PELO, CINTA, NEGRO = range(1, 9)

# pose: cadera, pecho, cabeza, codo/mano (atras, delante), rodilla/pie (idem)
def P(hip, chest, head, ab, ah, fb, fh, kb, pb, kf, pf):
    return dict(hip=hip, chest=chest, head=head, ab=ab, ah=ah, fb=fb, fh=fh,
                kb=kb, pb=pb, kf=kf, pf=pf)

BASE = P((0,-13), (1,-21), (2,-28), (-4,-18), (2,-21), (5,-17), (8,-22),
         (-4,-7), (-6,-1), (4,-7), (6,-1))

def var(**k):
    d = dict(BASE); d.update(k); return d

POSES = [
    BASE,                                                              # 0 reposo A
    var(chest=(1,-20), head=(2,-27), ah=(2,-20), fh=(8,-21)),          # 1 reposo B
    var(kb=(-2,-7), pb=(-3,-1), kf=(3,-8), pf=(3,-1)),                 # 2 andar A
    var(kb=(-5,-7), pb=(-8,-1), kf=(5,-7), pf=(8,-1)),                 # 3 andar B
    var(hip=(0,-15), chest=(1,-23), head=(2,-30), ah=(-5,-27), ab=(-5,-21),
        fh=(9,-27), fb=(6,-21), kb=(-5,-12), pb=(-3,-6), kf=(6,-13), pf=(4,-6)),  # 4 salto
    var(hip=(-1,-8), chest=(0,-15), head=(1,-21), ab=(3,-11), ah=(5,-18),
        fb=(7,-12), fh=(6,-20), kb=(-7,-6), pb=(-7,-1), kf=(6,-7), pf=(7,-1)),    # 5 guardia
    var(chest=(0,-21), head=(1,-28), ab=(-3,-19), ah=(2,-20), fb=(-4,-19),
        fh=(1,-21)),                                                   # 6 prepara punetazo
    var(hip=(1,-12), chest=(3,-21), head=(4,-28), ab=(-4,-19), ah=(-1,-17),
        fb=(10,-21), fh=(17,-21), kf=(6,-7), pf=(8,-1)),               # 7 punetazo
    var(chest=(-1,-21), head=(0,-28), kf=(7,-14), pf=(5,-8)),          # 8 prepara patada
    var(hip=(1,-13), chest=(-4,-20), head=(-5,-27), ah=(-9,-18), ab=(-8,-21),
        fb=(0,-16), fh=(3,-22), kf=(9,-16), pf=(18,-19)),              # 9 patada
    var(hip=(0,-16), chest=(-3,-23), head=(-3,-30), ah=(-10,-25), ab=(-7,-21),
        kb=(-5,-11), pb=(-9,-8), kf=(9,-13), pf=(17,-9)),              # 10 patada aerea
    var(hip=(-1,-12), chest=(-1,-20), head=(1,-27), ab=(-7,-19), ah=(-6,-15),
        fb=(-2,-15), fh=(-6,-15), kb=(-6,-7), pb=(-8,-1), kf=(5,-7), pf=(7,-1)),  # 11 carga
    var(hip=(1,-12), chest=(3,-20), head=(3,-27), ab=(6,-17), ah=(12,-18),
        fb=(8,-19), fh=(13,-19), kb=(-6,-7), pb=(-10,-1), kf=(7,-7), pf=(8,-1)),  # 12 onda
    var(hip=(-1,-12), chest=(-4,-19), head=(-7,-25), ah=(-10,-27), ab=(-8,-21),
        fh=(3,-27), fb=(0,-20), kf=(4,-7), pf=(3,-1)),                 # 13 golpeado
    var(hip=(1,-3), chest=(-7,-3), head=(-14,-3), ab=(-7,-1), ah=(-2,-1),
        fb=(-9,-6), fh=(-4,-7), kb=(7,-6), pb=(12,-2), kf=(9,-3), pf=(17,-2)),    # 14 KO
    var(fb=(7,-25), fh=(6,-34), ah=(-4,-15), ab=(-5,-18)),             # 15 victoria
]

def pt(p): return (CX + p[0], CY + p[1])

def limb(d, a, b, c, col, width, end, r):
    d.line([pt(a), pt(b), pt(c)], fill=col, width=width, joint='curve')
    x, y = pt(c)
    d.rectangle([x-r, y-r, x+r, y+r], fill=end)        # guante o pie cuadrado

def luchador(p, pelo_largo):
    """Estilo plano: pocas piezas grandes, sin contorno ni detalles finos."""
    im = Image.new('L', (W, H), 0); d = ImageDraw.Draw(im)
    hip, ch, hd = p['hip'], p['chest'], p['head']
    hombro = (ch[0], ch[1] + 1)
    # miembros traseros (un tono mas oscuro para separarlos)
    limb(d, hip, p['kb'], p['pb'], ROPA2, 4, CINTO, 2)
    limb(d, hombro, p['ab'], p['ah'], PIEL2, 3, CINTA, 1)
    # torso y cinturon
    d.line([pt(ch), pt(hd)], fill=PIEL, width=3)                # cuello
    d.line([pt(hip), pt(ch)], fill=ROPA, width=8)
    x, y = pt(ch); d.rectangle([x-3, y-2, x+3, y+1], fill=ROPA)      # hombros
    x, y = pt(hip); d.line([(x-3, y-1), (x+3, y-1)], fill=CINTO, width=2)
    # pierna delantera
    limb(d, hip, p['kf'], p['pf'], ROPA, 5, CINTO, 2)
    # cabeza: cara, pelo y cinta
    x, y = pt(hd)
    d.rectangle([x-4, y-4, x+3, y+3], fill=PIEL)
    d.rectangle([x-4, y-6, x+3, y-4], fill=PELO)
    d.rectangle([x-5, y-5, x-4, y+(5 if pelo_largo else 0)], fill=PELO)
    d.line([(x-3, y-3), (x+3, y-3)], fill=CINTA)
    d.point((x+1, y-1), fill=NEGRO)
    # brazo delantero por encima de todo
    limb(d, hombro, p['fb'], p['fh'], PIEL, 3, CINTA, 2)
    return im

def rectangulos(im, ax, ay):
    """Fusion voraz de celdas contiguas del mismo color en rectangulos."""
    w, h = im.size; px = im.load(); visto = set(); res = {}
    for j in range(h):
        for i in range(w):
            c = px[i, j]
            if not c or (i, j) in visto: continue
            rw = 1
            while i+rw < w and px[i+rw, j] == c and (i+rw, j) not in visto: rw += 1
            rh = 1
            while j+rh < h and all(px[i+k, j+rh] == c and (i+k, j+rh) not in visto
                                   for k in range(rw)): rh += 1
            visto.update((i+a, j+b) for a in range(rw) for b in range(rh))
            res.setdefault(c, []).append((i-ax, j-ay, rw, rh))
    return res

def empaquetar(grupos):
    data = b''
    for color, rs in sorted(grupos.items()):
        data += struct.pack('>HH', color, len(rs))
        for r in rs: data += struct.pack('>bbBB', *r)
    return data + struct.pack('>H', 0)

# ---- rotulos con fuente propia de 5x7 ---------------------------------
GLIFOS = {
 'B':'11110 10001 10001 11110 10001 10001 11110',
 'F':'11111 10000 10000 11110 10000 10000 10000',
 'G':'01111 10000 10000 10111 10001 10001 01111',
 'J':'00111 00010 00010 00010 00010 10010 01100',
 'Q':'01110 10001 10001 10001 10101 10010 01101',
 'S':'01111 10000 10000 01110 00001 00001 11110',
 'V':'10001 10001 10001 10001 10001 01010 00100',
 'W':'10001 10001 10001 10101 10101 10101 01010',
 'X':'10001 10001 01010 00100 01010 10001 10001',
 'Y':'10001 10001 01010 00100 00100 00100 00100',
 'Z':'11111 00001 00010 00100 01000 10000 11111',
 'Ñ':'01110 00000 10001 11001 10101 10011 10001',
 '0':'01110 10001 10011 10101 11001 10001 01110',
 '4':'00010 00110 01010 10010 11111 00010 00010',
 '5':'11111 10000 11110 00001 00001 10001 01110',
 '6':'00110 01000 10000 11110 10001 10001 01110',
 '7':'11111 00001 00010 00100 01000 01000 01000',
 '8':'01110 10001 10001 01110 10001 10001 01110',
 '9':'01110 10001 10001 01111 00001 00010 01100',
 ':':'00000 00100 00100 00000 00100 00100 00000',
 '/':'00001 00001 00010 00100 01000 10000 10000',
 'A':'01110 10001 10001 11111 10001 10001 10001','C':'01111 10000 10000 10000 10000 10000 01111',
 'D':'11110 10001 10001 10001 10001 10001 11110','E':'11111 10000 10000 11110 10000 10000 11111',
 'H':'10001 10001 10001 11111 10001 10001 10001','I':'11111 00100 00100 00100 00100 00100 11111',
 'K':'10001 10010 10100 11000 10100 10010 10001','L':'10000 10000 10000 10000 10000 10000 11111',
 'M':'10001 11011 10101 10101 10001 10001 10001','N':'10001 11001 10101 10011 10001 10001 10001',
 'O':'01110 10001 10001 10001 10001 10001 01110','P':'11110 10001 10001 11110 10000 10000 10000',
 'R':'11110 10001 10001 11110 10100 10010 10001','T':'11111 00100 00100 00100 00100 00100 00100',
 'U':'10001 10001 10001 10001 10001 10001 01110','1':'00100 01100 00100 00100 00100 00100 01110',
 '2':'01110 10001 00001 00110 01000 10000 11111','3':'11110 00001 00001 01110 00001 00001 11110',
 '.':'00000 00000 00000 00000 00000 01100 01100','!':'00100 00100 00100 00100 00100 00000 00100',
 ' ':'000 000 000 000 000 000 000',
}
def rotulo(texto, esc):
    ancho = sum(len(GLIFOS[c].split()[0]) + 1 for c in texto) * esc + 2
    im = Image.new('L', (ancho, 7*esc + 3), 0); d = ImageDraw.Draw(im); x = 0
    for c in texto:
        filas = GLIFOS[c].split()
        for j, f in enumerate(filas):
            for i, b in enumerate(f):
                if b == '1':
                    X, Y = x + i*esc, j*esc
                    d.rectangle([X+1, Y+1, X+esc, Y+esc], fill=2)      # sombra
        for j, f in enumerate(filas):
            for i, b in enumerate(f):
                if b == '1':
                    X, Y = x + i*esc, j*esc
                    d.rectangle([X, Y, X+esc-1, Y+esc-1], fill=1 if j < 4 else 3)
        x += (len(filas[0]) + 1) * esc
    return im

# textos del juego: se dibujan con rectangulos, sin usar las fuentes de Windows
TEXTOS = [('DOS_JUGADORES','JUGADOR CONTRA JUGADOR'), ('HORDA','MODO HORDA: 100 MINIONS'),
 ('ENTRENAMIENTO','ENTRENAMIENTO'), ('SALIR','SALIR'), ('JUGADOR_1','JUGADOR 1'), ('JUGADOR_2','JUGADOR 2'),
 ('RECORD','RECORD HORDA:'), ('AYUDA_JUGADOR_1','J1: WASD  F PUÑO  G PATADA  H ONDA'),
 ('AYUDA_JUGADOR_2','J2: FLECHAS  J PUÑO  K PATADA  L ONDA'), ('GANA_JUGADOR_1','GANA EL JUGADOR 1'),
 ('GANA_JUGADOR_2','GANA EL JUGADOR 2'), ('HORDA_SUPERADA','HAS DERROTADO A LOS 100 MINIONS'),
 ('HORDA_PERDIDA','LOS MINIONS TE HAN VENCIDO'), ('VOLVER','ENTER O CLIC PARA VOLVER'),
 ('PAUSA_Y_MENU','P PAUSA   ESC MENU'), ('AYUDA_ENTRENAMIENTO','F PUÑO  G PATADA  H ONDA  ESC MENU'),
 ('PAUSA','PAUSA'), ('MINIONS','MINIONS'), ('DE_CIEN','/100')]

def linea(texto, centrado=True):
    """Texto de un color (indice 2) sobre una caja (indice 1). 1 celda = 2 px."""
    ancho = len(texto)*6 - 1
    im = Image.new('L', (ancho, 7), 0); d = ImageDraw.Draw(im)
    for n, c in enumerate(texto):
        for j, f in enumerate(GLIFOS[c].split()):
            for i, b in enumerate(f):
                if b == '1': d.point((n*6+i, j), fill=2)
    ax = ancho//2 if centrado else 0
    res = rectangulos(im, ax, 0)
    # las cifras van seguidas: su caja no debe tapar la cifra anterior
    res[1] = [(-ax-2, -2, ancho+4, 11) if centrado else (-1, -2, 7, 11)]
    return res

def generar_sprites(previsualizar=None):
    imagenes = [luchador(p, largo) for largo in (False, True) for p in POSES]
    sprites = [rectangulos(i, CX, CY) for i in imagenes]
    for t, e in (('SUNSET', 2), ('FIGHTER', 2), ('K.O.', 3), ('RONDA 1', 1),
                 ('RONDA 2', 1), ('RONDA 3', 1), ('LUCHA!', 2), ('TIEMPO', 2)):
        im = rotulo(t, e)
        sprites.append(rectangulos(im, im.width//2, 0))
    ids = []
    for k in range(10):
        ids.append(('TEXTO_CIFRA_%d' % k, len(sprites))); sprites.append(linea(str(k), False))
    for nombre, t in TEXTOS:
        ids.append(('TEXTO_' + nombre, len(sprites))); sprites.append(linea(t))
    with open(os.path.join(RAIZ, 'NUMEROS_TEXTO.X68'), 'w', newline='\r\n') as f:
        f.write('*----=========================================================================\n')
        f.write('; NUMEROS DE SPRITE DE CADA TEXTO (GENERADO POR TOOLS/GENERAR_RECURSOS.PY)\n')
        f.write('*----=========================================================================\n\n')
        for nombre, n in ids: f.write('%-31s EQU     %d\n' % (nombre, n))
    bloques = [empaquetar(s) for s in sprites]
    off = 2 + 4*len(bloques); tabla = b''
    for b in bloques:
        tabla += struct.pack('>I', off); off += len(b)
    data = struct.pack('>H', len(bloques)) + tabla + b''.join(bloques)
    with open(os.path.join(RAIZ, 'DATA', 'SPRITES.BIN'), 'wb') as f: f.write(data)
    n = [sum(len(v) for v in s.values()) for s in sprites]
    print('sprites', len(sprites), 'bytes', len(data), 'rects max', max(n), 'media', sum(n)//len(n))
    if previsualizar:
        pal = [(245,150,90),(240,184,136),(192,128,90),(208,48,32),(128,24,24),(32,32,32),(48,24,16),(255,208,0),(0,0,0)]
        hoja = Image.new('RGB', (W*8, H*4), pal[0])
        for k, im in enumerate(imagenes):
            q = Image.new('RGB', im.size); q.putdata([pal[v] for v in im.getdata()])
            hoja.paste(q, ((k % 8)*W, (k//8)*H))
        hoja.resize((W*32, H*16), Image.NEAREST).save(previsualizar)

def wav(nombre, dur, f):
    r = random.Random(7); sr = 11025
    with wave.open(os.path.join(RAIZ, 'SND', nombre), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(1); w.setframerate(sr)
        n = int(dur*sr)
        w.writeframes(bytes(int(128 + 100*max(-1, min(1, f(i/sr, r)))*(1 - i/n)) for i in range(n)))

if __name__ == '__main__':
    import sys
    generar_sprites(sys.argv[1] if len(sys.argv) > 1 else None)
    s = lambda hz, t: math.sin(2*math.pi*hz*t)
    wav('PUNCH.WAV', .10, lambda t, r: .5*r.uniform(-1, 1) + .6*s(140, t))
    wav('KICK.WAV', .16, lambda t, r: .4*r.uniform(-1, 1) + .8*s(90 - 200*t, t))
    wav('ONDA.WAV', .60, lambda t, r: .7*s(220 + 500*t, t) + .2*r.uniform(-1, 1))
    wav('KO.WAV', .90, lambda t, r: .6*s(330 - 150*t, t) + .4*s(165 - 70*t, t))
