"""Salão de festas com o Barão estendido no chão, torta na cara. Tela de título.
Sem sangue: a morte é tratada como desenho animado.
Uso: blender -b -P art/blender/cena_do_crime.py"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
from mathutils import Vector

import comum as c

MOSTARDA, VINHO, ABACATE = (190, 140, 40), (108, 30, 46), (104, 122, 56)
CREME, MADEIRA, ESCURO = (255, 250, 236), (112, 68, 40), (30, 24, 30)
PELE, VERMELHO = (226, 164, 128), (196, 34, 48)


PAREDE, CORTINA, PISO, TOALHA, MASSA, CHANTILLY, CEREJA, FORMA = range(8)
TERNO, PEITO, PELE_C, CABELO, SAPATO, OURO, TAPETE, BALAO_A = range(8, 16)
ABACATE_C = BALAO_A


def atlas():
    t = c.Tela(128, 128, ESCURO)

    def pintar(i, cor):
        x, y = (i % 4) * 32, (i // 4) * 32
        t.ret(x, y, 32, 32, cor)
        return x, y

    x, y = pintar(PAREDE, MOSTARDA)
    x, y = pintar(CORTINA, VINHO)
    t.ret(x, y, 10, 32, (84, 20, 36))  # uma dobra por gomo
    x, y = pintar(PISO, (232, 222, 200))
    t.ret(x, y, 16, 16, (60, 40, 40))
    t.ret(x + 16, y + 16, 16, 16, (60, 40, 40))
    x, y = pintar(TOALHA, CREME)
    for i in range(0, 32, 8):
        t.elipse(x + i + 4, y + 30, 4, 4, ABACATE)
    x, y = pintar(MASSA, (214, 154, 78))
    t.ret(x, y + 24, 32, 8, (176, 112, 50))
    x, y = pintar(CHANTILLY, CREME)
    pintar(CEREJA, VERMELHO)
    x, y = pintar(FORMA, (170, 174, 184))
    t.ret(x + 4, y, 6, 32, (214, 218, 226))
    pintar(TERNO, (44, 40, 62))
    x, y = pintar(PEITO, CREME)
    t.ret(x + 2, y + 2, 28, 7, VERMELHO)  # gravata borboleta
    for j in (14, 21, 28):
        t.elipse(x + 16, y + j, 2, 2, ESCURO)
    pintar(PELE_C, PELE)
    x, y = pintar(CABELO, (96, 58, 38))
    x, y = pintar(SAPATO, (26, 20, 24))
    t.elipse(x + 8, y + 8, 4, 2, (130, 130, 140))
    pintar(OURO, (232, 190, 72))
    x, y = pintar(TAPETE, (132, 30, 44))
    t.ret(x + 2, y + 2, 28, 28, (158, 46, 56))
    t.ret(x + 7, y + 7, 18, 18, (132, 30, 44))
    x, y = pintar(BALAO_A, ABACATE)
    t.elipse(x + 10, y + 9, 4, 5, (176, 196, 110))
    return t.imagem("cena")


def disco(m, centro, raio, celula, lados=10):
    cx, cy, cz = centro
    m.face([(cx + raio * math.cos(2 * math.pi * i / lados),
             cy + raio * math.sin(2 * math.pi * i / lados), cz) for i in range(lados)], celula)


def salao(m):
    for i in range(10):
        for j in range(11):
            x, y = -8 + i * 1.6, -9.2 + j * 1.4
            m.face([(x, y, 0), (x + 1.6, y, 0), (x + 1.6, y + 1.4, 0), (x, y + 1.4, 0)], PISO)
    fundo = 6.2
    for i in range(10):
        x = -8 + i * 1.6
        celula = CORTINA if i in (0, 1, 8, 9) else PAREDE
        for z in (0, 2.5, 5.0):
            m.face([(x, fundo, z), (x + 1.6, fundo, z), (x + 1.6, fundo, z + 2.5),
                    (x, fundo, z + 2.5)], celula)
    # tapete sob o corpo
    m.face([(-3.4, -2.3, 0.02), (3.4, -2.3, 0.02), (3.4, 1.3, 0.02), (-3.4, 1.3, 0.02)], TAPETE)

    # mesas de festa com bolo
    for mx in (-4.0, 4.0):
        m.tubo(0.0, 0.85, 0.85, 0.70, 10, TOALHA, tampa=True, centro=(mx, 3.4))
        z, raio = 0.85, 0.46
        for _andar in range(3):
            m.tubo(z, z + 0.26, raio, raio, 10, CHANTILLY, tampa=True, centro=(mx, 3.4))
            m.tubo(z + 0.20, z + 0.26, raio + 0.03, raio + 0.03, 10, CEREJA, centro=(mx, 3.4))
            z, raio = z + 0.26, raio * 0.7
        m.caixa((mx, 3.4, z + 0.12), (0.18, 0.18, 0.22), CEREJA)

    # lustre torto
    m.caixa((0, 3.6, 6.2), (0.05, 0.05, 1.6), OURO)
    m.tubo(5.2, 5.45, 1.0, 0.5, 10, OURO, tampa=True, centro=(0, 3.6))
    for i in range(8):
        a = 2 * math.pi * i / 8
        m.caixa((0.95 * math.cos(a), 3.6 + 0.95 * math.sin(a), 5.55), (0.10, 0.10, 0.34), CHANTILLY)
        m.caixa((0.95 * math.cos(a), 3.6 + 0.95 * math.sin(a), 5.80), (0.12, 0.12, 0.16), OURO)


# A cabeça está virada para a câmera: u aponta para a direita, v para o alto do
# rosto e w para fora dele.
ESCALA_DO_BARAO = 0.84
CABECA = Vector((-1.95, -0.60, 0.98))
ESCALA = 1.4
U = Vector((1.0, 0.0, 0.0))
V = Vector((0.0, 0.707, 0.707))
W = U.cross(V)


def no_rosto(u, v, w):
    return CABECA + (U * u + V * v + W * w) * ESCALA


def caixa_no_rosto(m, centro, tamanho, celula):
    cu, cv, cw = centro
    u, v, w = (t / 2 for t in tamanho)
    p = [no_rosto(cu + i * u, cv + j * v, cw + k * w)
         for k in (-1, 1) for j in (-1, 1) for i in (-1, 1)]
    for a, b, c_, d in ((4, 5, 7, 6), (1, 0, 2, 3), (0, 4, 6, 2), (5, 1, 3, 7),
                        (6, 7, 3, 2), (0, 1, 5, 4)):
        m.face([p[a], p[b], p[c_], p[d]], celula)


def bola(m, centro, raios, celula, lados=8, aneis=4):
    """Bola presa à cabeça: (u, v, w) e raios nos mesmos eixos."""
    m.esfera(tuple(no_rosto(*centro)), tuple(r * ESCALA for r in raios), celula, lados, aneis,
             eixos=(U, V, W))


def pele(u, v):
    """Profundidade (w) da superfície do rosto naquele ponto."""
    return -0.40 + 0.44 * math.sqrt(max(0.0, 1.0 - (u / 0.52) ** 2 - (v / 0.56) ** 2))


def traco(m, a, b, raio, celula, fora=0.03):
    m.osso(no_rosto(a[0], a[1], pele(*a) + fora), no_rosto(b[0], b[1], pele(*b) + fora),
           raio, raio, celula, lados=4)


def cabeca(m):
    """Redonda e careca, com o que a torta deixou à mostra."""
    bola(m, (0, 0, -0.40), (0.52, 0.56, 0.44), PELE_C, 12, 6)
    for lado in (-1, 1):
        bola(m, (lado * 0.52, 0.02, -0.46), (0.12, 0.16, 0.10), PELE_C)  # orelha
        for v, raio in ((0.26, 0.17), (0.06, 0.15), (-0.14, 0.13)):  # tufos
            bola(m, (lado * 0.45, v, -0.56), (raio, raio, raio), CABELO)
    # olho em xis, sobrancelha, bigode caído e boca aberta
    for giro in (-1, 1):
        traco(m, (0.20, 0.23 - 0.08 * giro), (0.36, 0.23 + 0.08 * giro), 0.028, SAPATO)
    traco(m, (0.17, 0.38), (0.39, 0.34), 0.03, CABELO)
    for lado in (-1, 1):
        traco(m, (0.02 * lado, -0.21), (0.17 * lado, -0.19), 0.06, CABELO, 0.05)
        traco(m, (0.17 * lado, -0.19), (0.30 * lado, -0.29), 0.04, CABELO, 0.05)
    bola(m, (0.03, -0.35, pele(0.03, -0.35)), (0.09, 0.07, 0.05), SAPATO)


def tortada(m):
    """A torta foi atirada: um monte de chantilly no meio da cara, os cacos da borda
    grudados em volta, pingos escorrendo e a forma escorregando para o lado."""
    cabeca(m)
    cu, cv = -0.17, 0.05
    bola(m, (cu, cv, pele(cu, cv)), (0.28, 0.28, 0.20), CHANTILLY, 12, 6)
    for i in range(11):  # beirada fofa e irregular
        a = 2 * math.pi * i / 11
        u, v = cu + 0.27 * math.cos(a), cv + 0.27 * math.sin(a)
        r = (0.13, 0.09, 0.11, 0.08)[i % 4]
        if not (u > 0.10 and v > 0.08):  # o olho fica de fora
            bola(m, (u, v, pele(u, v) + 0.02), (r, r, r * 0.8), CHANTILLY)
    for i in range(12):  # borda dourada da massa, quebrada
        a = 2 * math.pi * i / 12
        u, v = cu + 0.40 * math.cos(a), cv + 0.39 * math.sin(a)
        if i not in (0, 1, 2, 9):
            bola(m, (u, v, pele(u, v) + 0.03), (0.095, 0.075, 0.06), MASSA, 6, 3)
    for u, v, fim in ((-0.34, -0.14, -0.52), (-0.12, -0.20, -0.44), (0.12, -0.08, -0.22)):
        traco(m, (u, v), (u, fim), 0.05, CHANTILLY, 0.07)
        bola(m, (u, fim, pele(u, fim) + 0.08), (0.075, 0.09, 0.07), CHANTILLY)
    topo = pele(cu, cv) + 0.24
    bola(m, (cu, cv + 0.02, topo), (0.11, 0.11, 0.11), CEREJA)
    m.osso(no_rosto(cu, cv + 0.11, topo + 0.03), no_rosto(cu + 0.09, cv + 0.25, topo + 0.08),
           0.022, 0.018, SAPATO, lados=4)

    # a forma, amassada de quina, deslizando pelo lado do rosto
    centro = Vector((-3.10, -1.10, 0.52))
    eixo_a = Vector((0.45, -0.20, 0.87)).normalized()
    eixo_b = Vector((0.0, 1.0, 0.23)).normalized()

    def anel(raio, fundura):
        frente = eixo_a.cross(eixo_b)
        return [centro + (eixo_a * math.cos(2 * math.pi * i / 12)
                          + eixo_b * math.sin(2 * math.pi * i / 12)) * raio + frente * fundura
                for i in range(12)]
    fora, dentro = anel(0.68, 0.0), anel(0.46, 0.25)
    for i in range(12):
        j = (i + 1) % 12
        for faixa, celula in (([fora[i], fora[j], dentro[j], dentro[i]], FORMA),):
            m.face(faixa, celula)
            m.face(list(reversed(faixa)), MASSA if i % 3 else FORMA)
    m.face(dentro, FORMA)
    m.face(list(reversed(dentro)), CHANTILLY)

    # pedaços de massa e gotas lançados para longe do golpe
    for x, y, z, t in ((-3.30, -1.30, 0.10, 0.26), (-2.55, -1.75, 0.08, 0.20),
                       (-1.55, -1.70, 0.07, 0.18), (-0.95, -1.55, 0.06, 0.13),
                       (-3.00, 0.45, 0.09, 0.22), (-2.20, 0.75, 0.07, 0.15),
                       (-0.45, -0.50, 1.20, 0.16), (0.15, -0.05, 1.16, 0.11)):
        m.caixa((x, y, z), (t, t * 0.8, t * 0.6), MASSA, topo_escala=0.6)
        m.caixa((x + t * 0.8, y - t * 0.3, z), (t * 0.6, t * 0.6, t * 0.4), CHANTILLY)
    for x, y, r in ((-3.55, -0.75, 0.30), (-2.10, -1.55, 0.36), (-1.35, -1.90, 0.16),
                    (-3.60, -1.85, 0.14), (-2.90, -2.05, 0.20), (-3.95, -1.30, 0.10)):
        disco(m, (x, y, 0.06), r, CHANTILLY, 7)


def cenario(m):
    """Os lugares da noite: despensa fria, passa-pratos, bufê e palco."""
    y = 6.12
    # porta da despensa fria, no fundo à esquerda
    m.caixa((-3.0, y, 1.75), (2.0, 0.12, 3.5), FORMA)
    m.caixa((-3.0, y - 0.09, 1.70), (1.65, 0.08, 3.25), PISO)
    m.caixa((-2.4, y - 0.17, 1.60), (0.16, 0.12, 0.55), OURO)
    # passa-pratos aberto para a cozinha e o bufê embaixo
    m.caixa((1.7, y, 2.45), (2.2, 0.10, 1.25), OURO)
    m.caixa((1.7, y - 0.08, 2.45), (1.95, 0.06, 1.0), SAPATO)
    m.caixa((1.7, y - 0.25, 1.82), (2.3, 0.45, 0.10), OURO)
    m.caixa((1.7, 5.4, 0.55), (2.6, 0.9, 1.1), TOALHA)
    for x in (0.9, 1.5, 2.1, 2.6):
        m.caixa((x, 5.3, 1.16), (0.34, 0.34, 0.08), FORMA)
    # palco do animador, à direita
    m.caixa((5.3, 5.0, 0.25), (2.6, 2.2, 0.5), CABELO)
    m.caixa((5.3, 3.93, 0.25), (2.6, 0.08, 0.5), CEREJA)
    m.caixa((5.3, 4.6, 1.3), (0.07, 0.07, 1.6), FORMA)
    m.caixa((5.3, 4.55, 2.17), (0.22, 0.22, 0.26), SAPATO)


def cadeira(m, x, y, giro, caida=False):
    """Cadeira de festa, de pé ou tombada de costas."""
    cos, sen = math.cos(giro), math.sin(giro)

    def em(a, b, z):
        if caida:  # o encosto deita no chão
            b, z = z - 0.05, -b + 0.42
        return (x + a * cos - b * sen, y + a * sen + b * cos, z)
    for a in (-0.30, 0.30):
        for b in (-0.30, 0.30):
            m.osso(em(a, b, 0.0), em(a, b, 0.62), 0.045, 0.055, CABELO, lados=5)
        m.osso(em(a, 0.30, 0.62), em(a, 0.34, 1.45), 0.055, 0.050, CABELO, lados=5)
    m.osso(em(-0.36, 0.0, 0.66), em(0.36, 0.0, 0.66), 0.34, 0.34, CEREJA, lados=4)
    for z in (1.05, 1.38):
        m.osso(em(-0.34, 0.33, z), em(0.34, 0.33, z), 0.085, 0.085, CABELO, lados=6)


def mesinha(m, x, y):
    """Mesa de convidado, com pratos, taças e uma garrafa."""
    m.tubo(0.0, 0.88, 0.62, 0.50, 8, TOALHA, tampa=True, centro=(x, y))
    for dx, dy in ((-0.24, -0.12), (0.22, 0.18)):
        m.tubo(0.89, 0.93, 0.14, 0.18, 6, FORMA, tampa=True, centro=(x + dx, y + dy))
        m.tubo(0.88, 1.14, 0.03, 0.09, 4, OURO, tampa=True, centro=(x + dx + 0.20, y + dy - 0.12))
    m.tubo(0.88, 1.26, 0.10, 0.10, 6, BALAO_A, tampa=True, centro=(x - 0.02, y + 0.20))
    m.tubo(1.26, 1.44, 0.10, 0.035, 6, BALAO_A, tampa=True, centro=(x - 0.02, y + 0.20))


def presente(m, centro, lado, papel, fita):
    x, y, z = centro
    m.caixa((x, y, z + lado / 2), (lado, lado, lado), papel)
    for tam in ((lado * 0.18, lado + 0.02, lado + 0.02), (lado + 0.02, lado * 0.18, lado + 0.02)):
        m.caixa((x, y, z + lado / 2), tam, fita)


def enfeites(m):
    """A festa interrompida. Nada fica onde o jogo pousa as pistas."""
    cadeira(m, -5.0, -0.2, 0.5, caida=True)
    cadeira(m, 4.7, -2.1, -0.4, caida=True)
    mesinha(m, -6.6, 0.2)
    mesinha(m, 6.7, 0.4)
    presente(m, (-6.0, 4.3, 0.0), 0.9, ABACATE_C, OURO)
    presente(m, (-5.1, 4.6, 0.0), 0.6, CEREJA, CHANTILLY)
    presente(m, (-5.9, 4.3, 0.9), 0.5, OURO, CEREJA)

    y = 6.12
    # o retrato do aniversariante, ainda inteiro
    m.caixa((-0.9, y, 3.45), (1.35, 0.10, 1.65), OURO)
    m.caixa((-0.9, y - 0.07, 3.45), (1.10, 0.06, 1.40), CORTINA)
    m.esfera((-0.9, y - 0.12, 3.62), (0.34, 0.06, 0.38), PELE_C)
    m.caixa((-0.9, y - 0.16, 3.10), (0.70, 0.08, 0.50), TERNO)
    m.caixa((-0.9, y - 0.21, 3.30), (0.26, 0.04, 0.10), CEREJA)
    for dx in (-0.12, 0.12):
        m.caixa((-0.9 + dx, y - 0.19, 3.70), (0.07, 0.03, 0.08), SAPATO)
        m.caixa((-0.9 + dx * 1.1, y - 0.20, 3.50), (0.22, 0.04, 0.07), CABELO)
    # relógio parado na hora do apagão
    m.osso((4.1, y, 3.6), (4.1, y - 0.10, 3.6), 0.48, 0.48, OURO, lados=10)
    m.osso((4.1, y - 0.10, 3.6), (4.1, y - 0.12, 3.6), 0.39, 0.39, CHANTILLY, lados=10)
    m.osso((4.1, y - 0.15, 3.6), (4.36, y - 0.15, 3.74), 0.030, 0.015, SAPATO, lados=4)
    m.osso((4.1, y - 0.15, 3.6), (4.22, y - 0.15, 3.94), 0.025, 0.010, SAPATO, lados=4)
    # bandeirinhas em duas voltas
    cores = (CEREJA, OURO, BALAO_A, CHANTILLY)
    for i in range(36):
        x = -7.6 + i * 0.44
        z = 5.05 - 0.45 * abs(math.sin(math.pi * (x + 7.6) / 5.2))
        m.face([(x, y - 0.1, z), (x + 0.18, y - 0.1, z - 0.42), (x + 0.36, y - 0.1, z)], cores[i % 4])
    # poncheira e pilha de pratos no bufê
    m.tubo(1.16, 1.50, 0.16, 0.36, 8, FORMA, centro=(0.75, 5.55))
    m.tubo(1.44, 1.46, 0.32, 0.32, 8, CEREJA, tampa=True, centro=(0.75, 5.55))
    for i in range(4):
        m.tubo(1.11 + i * 0.07, 1.15 + i * 0.07, 0.24, 0.28, 8, CHANTILLY if i % 2 else FORMA,
               tampa=True, centro=(2.75, 5.5))
    # malabares largados no palco e o chapéu de festa
    for dx, dy, cor in ((-0.8, -0.4, CEREJA), (-0.45, 0.2, OURO), (0.75, -0.55, BALAO_A)):
        m.esfera((5.3 + dx, 5.0 + dy, 0.66), 0.16, cor)
    m.tubo(0.50, 1.06, 0.26, 0.0, 8, CEREJA, centro=(6.0, 4.7))
    # cacos, guardanapos e talheres pelo chão
    for x, y_, t in ((1.9, -1.2, 0.22), (2.15, -1.0, 0.14), (1.75, -0.95, 0.10), (-4.4, -2.2, 0.18),
                     (3.9, 1.9, 0.16), (-2.0, 2.6, 0.20)):
        m.face([(x - t, y_, 0.04), (x + t * 0.4, y_ - t * 0.7, 0.04), (x + t * 0.7, y_ + t, 0.09)],
               CHANTILLY)
    for x, y_, a in ((-4.1, -1.9, 0.3), (2.6, 1.5, 2.1), (-1.6, 2.9, 1.0)):
        d = Vector((math.cos(a), math.sin(a), 0)) * 0.28
        m.osso(Vector((x, y_, 0.06)) - d, Vector((x, y_, 0.06)) + d, 0.035, 0.035, FORMA, lados=4)


def membro_caido(m, pontos, raios, celula):
    """Braço ou perna de três pontos (raiz, dobra, ponta), com bola em cada junta."""
    for i in range(2):
        m.osso(pontos[i], pontos[i + 1], raios[i], raios[i + 1], celula)
    for p, r in zip(pontos, raios):
        m.esfera(p, r * 1.06, celula)


def mao(m, punho, direcao):
    """Luva de festa: punho, palma, quatro dedos abertos e o polegar."""
    p = Vector(punho)
    d = Vector((direcao[0], direcao[1], 0)).normalized()
    lado = Vector((-d.y, d.x, 0))
    m.osso(p - d * 0.04, p + d * 0.10, 0.17, 0.17, CHANTILLY)  # punho da camisa
    palma = p + d * 0.26
    m.esfera(tuple(palma), (0.19, 0.19, 0.11), PELE_C)
    for k in (-1.5, -0.5, 0.5, 1.5):
        raiz = palma + d * 0.11 + lado * (k * 0.085)
        ponta = raiz + (d + lado * (k * 0.16)) * (0.22 - abs(k) * 0.02)
        m.osso(raiz, ponta, 0.045, 0.038, PELE_C, lados=5)
    m.osso(palma + lado * 0.14, palma + lado * 0.30 + d * 0.08, 0.055, 0.045, PELE_C, lados=5)


def barao(m):
    """Deitado de costas, cabeça à esquerda de quem olha, pés para cima à direita.
    O corpo é contínuo: pescoço, ombros, cotovelos, quadril e joelhos se emendam."""
    y = -0.4
    m.caixa((-0.1, y, 0.55), (2.1, 1.45, 1.05), TERNO, topo_escala=0.82)  # barrigão
    m.esfera((0.78, y, 0.46), (0.50, 0.66, 0.43), TERNO)  # quadril
    # pescoço e colarinho ligam o tronco à cabeça
    m.osso((-0.85, y, 0.60), (-1.60, -0.52, 0.78), 0.34, 0.32, PELE_C)
    m.osso((-0.95, y - 0.01, 0.62), (-1.16, y - 0.04, 0.66), 0.45, 0.40, CHANTILLY)
    # peito branco, gravata e botões
    m.face([(-0.95, y - 0.56, 1.085), (0.55, y - 0.56, 1.085), (0.55, y + 0.56, 1.085),
            (-0.95, y + 0.56, 1.085)], CHANTILLY)
    for dy in (-0.2, 0.2):
        m.caixa((-0.82, y + dy, 1.14), (0.24, 0.30, 0.10), CEREJA)
    m.caixa((-0.82, y, 1.15), (0.14, 0.12, 0.12), CEREJA)
    for x in (-0.4, 0.0, 0.4):
        m.caixa((x, y, 1.12), (0.13, 0.13, 0.08), SAPATO)

    for lado, joelho in ((-1, (1.52, y - 0.56, 0.40)), (1, (1.50, y + 0.52, 0.34))):
        tornozelo = (2.10, y + lado * 0.64, 0.34)
        membro_caido(m, [(0.82, y + lado * 0.34, 0.44), joelho, tornozelo], (0.31, 0.25, 0.19), TERNO)
        m.caixa((2.22, y + lado * 0.64, 0.55), (0.34, 0.44, 0.92), SAPATO)  # sola para cima
        m.caixa((2.40, y + lado * 0.64, 0.66), (0.05, 0.30, 0.52), FORMA)

    # um braço aberto para trás, o outro dobrado junto da barriga
    atras = [(-0.66, y + 0.60, 0.50), (-0.40, y + 1.20, 0.30), (-0.95, y + 1.62, 0.22)]
    frente = [(-0.66, y - 0.60, 0.50), (-0.32, y - 1.12, 0.34), (0.12, y - 0.90, 0.56)]
    for pontos, rumo in ((atras, (-0.8, 0.6)), (frente, (1.0, -0.2))):
        membro_caido(m, pontos, (0.29, 0.21, 0.15), TERNO)
        mao(m, pontos[2], rumo)

    tortada(m)

    # respingos, monóculo e taça caída
    for x, dy, r in ((-3.0, -0.6, 0.28), (-2.6, 1.0, 0.18), (-0.9, -1.5, 0.22),
                     (-3.3, 0.5, 0.14), (0.2, 1.2, 0.12), (-2.3, -1.4, 0.34)):
        disco(m, (x, y + dy, 0.05), r, CHANTILLY, 8)
    disco(m, (-1.05, -2.35, 0.07), 0.22, OURO)
    disco(m, (-1.05, -2.35, 0.09), 0.15, FORMA)
    m.caixa((1.0, -1.9, 0.10), (0.55, 0.20, 0.18), FORMA, topo_escala=0.7)
    disco(m, (1.55, -1.85, 0.05), 0.30, BALAO_A)  # ponche derramado




def cadeira_de_suspeito(m):
    """Larga e de espaldar alto; o assento fica na altura de quem senta na escala 0,7."""
    for x in (-0.55, 0.55):
        for y in (-0.40, 0.45):
            m.osso((x, y, 0.0), (x, y, 0.45), 0.055, 0.07, CABELO, lados=6)
        m.osso((x, 0.48, 0.45), (x, 0.56, 1.85), 0.075, 0.065, CABELO, lados=6)
        m.esfera((x, 0.56, 1.90), 0.11, OURO)
    m.caixa((0, 0.02, 0.49), (1.26, 1.0, 0.15), CEREJA)
    m.caixa((0, 0.53, 1.30), (1.02, 0.10, 0.90), CORTINA)
    m.osso((-0.55, 0.55, 1.76), (0.55, 0.55, 1.76), 0.07, 0.07, OURO, lados=6)


def garcom(m):
    """De pé, com a bandeja no alto e o guardanapo no braço. Só assiste."""
    for x in (-0.20, 0.20):
        m.osso((x, 0, 1.55), (x, 0, 0.16), 0.18, 0.13, TERNO)
        m.caixa((x, -0.12, 0.09), (0.30, 0.56, 0.18), SAPATO)
    m.esfera((0, 0, 1.57), (0.38, 0.28, 0.24), TERNO)
    m.osso((0, 0, 1.55), (0, 0, 2.48), 0.34, 0.42, TERNO, lados=10)
    m.esfera((0, 0, 2.46), (0.50, 0.36, 0.22), TERNO)  # ombros
    m.caixa((0, -0.38, 2.20), (0.26, 0.08, 0.58), CHANTILLY)  # camisa
    for z in (2.04, 2.22):
        m.caixa((0, -0.43, z), (0.05, 0.03, 0.05), SAPATO)
    for x in (-0.11, 0.11):  # gravata borboleta
        m.caixa((x, -0.43, 2.50), (0.18, 0.06, 0.15), CEREJA)
    m.caixa((0, -0.45, 2.50), (0.07, 0.06, 0.08), CEREJA)
    m.caixa((0, -0.35, 1.30), (0.66, 0.08, 0.66), CHANTILLY)  # avental
    m.osso((0, 0, 2.52), (0, 0, 2.78), 0.14, 0.13, PELE_C)
    m.esfera((0, 0, 3.04), (0.34, 0.32, 0.38), PELE_C, 12, 6)
    m.esfera((0, 0.05, 3.27), (0.36, 0.34, 0.22), CABELO, 12, 4)  # cabelo lambido
    for x in (-0.34, 0.34):
        m.esfera((x, 0, 3.00), (0.07, 0.09, 0.12), PELE_C)
    for x in (-0.12, 0.12):
        m.caixa((x, -0.31, 3.08), (0.07, 0.04, 0.09), SAPATO)
        m.caixa((x, -0.31, 3.19), (0.15, 0.04, 0.04), CABELO)
    m.esfera((0, -0.33, 2.97), (0.07, 0.08, 0.07), PELE_C)  # nariz
    m.caixa((0, -0.29, 2.84), (0.16, 0.05, 0.04), SAPATO)
    # braço da bandeja e braço do guardanapo, com bola em cada junta
    membro_caido(m, [(-0.48, 0, 2.42), (-0.78, -0.08, 1.96), (-0.86, -0.34, 2.46)],
                 (0.17, 0.13, 0.10), TERNO)
    m.esfera((-0.87, -0.37, 2.55), (0.13, 0.13, 0.08), CHANTILLY)  # luva
    m.tubo(2.62, 2.67, 0.46, 0.48, 10, FORMA, tampa=True, fundo=True, centro=(-0.88, -0.38))
    for dx, dy in ((-0.20, 0.05), (0.14, -0.12), (0.08, 0.20)):
        m.tubo(2.67, 2.92, 0.05, 0.11, 6, OURO, tampa=True, centro=(-0.88 + dx, -0.38 + dy))
    membro_caido(m, [(0.48, 0, 2.42), (0.66, -0.06, 1.88), (0.22, -0.46, 1.84)],
                 (0.17, 0.13, 0.10), TERNO)
    m.esfera((0.14, -0.50, 1.83), (0.13, 0.11, 0.09), CHANTILLY)
    m.caixa((0.42, -0.34, 1.72), (0.24, 0.12, 0.46), CHANTILLY)


def main():
    c.limpar_cena()
    m = c.Malha(c.material("cena", atlas()))
    salao(m)
    cenario(m)
    enfeites(m)
    m.objeto("Cena")
    corpo = c.Malha(c.material("barao", atlas()))
    barao(corpo)
    corpo.objeto("Barao", origem=(0, -0.4, 0)).scale = (ESCALA_DO_BARAO,) * 3
    total = c.triangulos()
    if total > 16000:
        raise SystemExit(f"triângulos demais: {total}")
    c.exportar("cena_do_crime")
    c.previa("cena_do_crime", (0, 0, 1.6), 12.0, 640, 480)
    print(f"OK cena: {total} triângulos")

    c.limpar_cena()
    m = c.Malha(c.material("cena", atlas()))
    cadeira_de_suspeito(m)
    m.objeto("Cadeira")
    c.exportar("cadeira_festa")

    c.limpar_cena()
    m = c.Malha(c.material("cena", atlas()))
    garcom(m)
    m.objeto("Garcom")
    c.exportar("garcom")


main()
