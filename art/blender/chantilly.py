"""Madame Chantilly, sentada: penteado em espiral, como cobertura de bolo, e leque.
Uso: blender -b -P art/blender/chantilly.py"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True

from mathutils import Euler

import comum as c
import personagem as p

PELE, ROSADO, BATOM = (236, 186, 160), (226, 120, 130), (168, 24, 72)
VINHO, MOSTARDA, ABACATE = (122, 30, 48), (214, 160, 36), (112, 130, 52)
CREME, SOMBRA = (255, 250, 236), (222, 208, 180)

VESTIDO, CORPETE, MAO, CABELO, BARRA, SAPATO, LEQUE, PEROLA, JOIA = range(9)


def atlas_corpo():
    def vestido(t, x, y):
        t.ret(x, y, 32, 32, VINHO)

    def corpete(t, x, y):
        vestido(t, x, y)
        for i in range(0, 14):
            t.ret(x + 16 - i, y, 2 * i, 1 + (13 - i), PELE)  # decote
        for i in range(4, 30, 4):
            t.elipse(x + i, y + 15 - abs(16 - i) // 3, 1, 1, CREME)  # colar

    def cabelo(t, x, y):
        t.ret(x, y, 32, 32, CREME)
        t.ret(x, y + 26, 32, 6, SOMBRA)  # a volta de baixo de cada gomo

    def leque(t, x, y):
        t.ret(x, y, 32, 32, MOSTARDA)
        for i in range(2, 32, 6):
            t.linha(x + 16, y + 31, x + i, y, VINHO)
        t.ret(x, y, 32, 4, ABACATE)

    return p.atlas("chantilly", [vestido, corpete, PELE, cabelo, MOSTARDA, (60, 14, 28),
                                 leque, CREME, (214, 36, 60)], VINHO)


def pinta(emocao, linha):
    linha(46, 46, 47, 47, (60, 30, 26), 2)


ESTILO = {"pele": PELE, "rosado": ROSADO, "boca": BATOM, "cilios": True,
          "sobrancelha": (120, 70, 50), "depois": pinta}


def espiral(m, base_z):
    """Voltas cada vez menores, girando: chantilly de confeiteiro."""
    lados, voltas = 8, 7
    z, raio = base_z, 0.56
    for i in range(voltas):
        desvio = (0.07 * math.cos(i * 1.7), 0.05 + 0.07 * math.sin(i * 1.7))
        m.tubo(z, z + 0.10, raio * 0.86, raio, lados, CABELO, fundo=i == 0, centro=desvio)
        m.tubo(z + 0.10, z + 0.19, raio, raio * 0.72, lados, CABELO, centro=desvio)
        z, raio = z + 0.17, raio * 0.83
    m.tubo(z, z + 0.20, raio, 0.0, lados, CABELO, centro=(0.06, 0.02))


def leque_aberto(m, x, y, z):
    """Varetas, pano em gomos e renda na borda."""
    def no(raio, graus, dy=0.0):
        a = math.radians(graus)
        return (x + raio * math.cos(a), y + dy, z + raio * math.sin(a))

    def dos_dois_lados(pontos, celula):
        m.face(pontos, celula)
        m.face(list(reversed(pontos)), celula)

    for i in range(8):
        a0, a1 = 20 + 17 * i, 37 + 17 * i
        meio = (a0 + a1) / 2
        dos_dois_lados([no(0.16, a0), no(0.54, a0), no(0.54, a1), no(0.16, a1)],
                       LEQUE if i % 2 else VESTIDO)
        dos_dois_lados([no(0.54, a0), no(0.64, meio), no(0.54, a1)], PEROLA)  # renda
        dos_dois_lados([no(0.0, a0, -0.01), no(0.56, a0 - 1.2, -0.01),
                        no(0.56, a0 + 1.2, -0.01)], SAPATO)  # vareta
    m.caixa((x, y - 0.02, z), (0.10, 0.08, 0.10), BARRA)


def modelo():
    corpo_mat = c.material("corpo", atlas_corpo())
    rosto_mat = c.material("rosto", p.atlas_rosto("chantilly", ESTILO))
    raiz = c.vazio("Chantilly")

    saia = c.Malha(corpo_mat)
    saia.caixa((0, -0.35, 0.90), (1.14, 0.92, 0.26), VESTIDO)
    saia.caixa((0, -0.72, 0.46), (1.04, 0.36, 0.76), VESTIDO, topo_escala=0.88)
    saia.caixa((0, -0.72, 0.11), (1.16, 0.44, 0.10), BARRA)
    for x in (-0.22, 0.22):
        saia.caixa((x, -0.98, 0.05), (0.22, 0.30, 0.10), SAPATO)
    saia.osso((-0.54, -0.72, 0.82), (0.54, -0.72, 0.82), 0.20, 0.20, VESTIDO)  # joelhos
    saia.caixa((0, -0.04, 0.86), (0.90, 0.62, 0.30), VESTIDO)  # quadril
    saia.objeto("Saia", pai=raiz)

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 0.62), (0.70, 0.54, 0.42), VESTIDO, topo_escala=0.9)
    m.caixa((0, 0, 0.87), (0.62, 0.48, 0.10), BARRA)  # faixa na cintura
    m.caixa((0, 0, 1.25), (0.72, 0.52, 0.66), VESTIDO, frente=CORPETE, topo_escala=1.25)
    m.tubo(1.52, 1.90, 0.14, 0.13, 8, MAO, tampa=True)  # pescoço
    for x in (-1, 1):  # ombros
        m.osso((x * 0.34, 0, 1.47), (x * 0.55, 0, 1.52), 0.15, 0.14, VESTIDO)
    for i in range(7):  # colar de pérolas
        a = math.radians(200 + i * 23.3)
        m.caixa((0.27 * math.cos(a), -0.38, 1.60 + 0.20 * math.sin(a)), (0.09, 0.07, 0.09), PEROLA)
    m.caixa((0, -0.39, 1.36), (0.11, 0.06, 0.14), JOIA)
    for i in range(13):  # renda do decote
        t = i / 12
        x = -0.36 + 0.72 * t
        m.caixa((x, -0.34, 1.58 - 0.17 * math.sin(math.pi * t)), (0.09, 0.06, 0.08), CABELO)
    for z in (0.98, 1.08, 1.18):  # botões do corpete
        m.caixa((0, -0.36, z), (0.07, 0.05, 0.07), PEROLA)
    for x in (-0.14, 0.14):  # laço da faixa
        m.caixa((x, -0.29, 0.87), (0.22, 0.06, 0.13), BARRA)
    tronco = m.objeto("Tronco", origem=(0, 0, 0.40), pai=raiz)

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 2.02), (0.68, 0.60, 0.58), MAO)
    for x in (-0.38, 0.38):
        m.caixa((x, -0.06, 1.88), (0.10, 0.10, 0.12), PEROLA)  # brincos
        m.caixa((x, 0.10, 2.10), (0.16, 0.44, 0.48), CABELO)
    m.caixa((0, 0.34, 2.06), (0.84, 0.14, 0.60), CABELO)
    espiral(m, 2.30)
    for lado in (-1, 1):  # laço preto do luto
        m.caixa((0.30 + 0.14 * lado, -0.44, 2.48), (0.22, 0.10, 0.18), SAPATO, topo_escala=0.6)
    m.caixa((0.30, -0.46, 2.48), (0.09, 0.09, 0.09), SAPATO)
    m.tubo(3.42, 3.56, 0.10, 0.12, 6, JOIA, tampa=True, fundo=True, centro=(0.06, 0.02))  # cereja
    m.caixa((0.10, 0.02, 3.64), (0.03, 0.03, 0.16), SAPATO)
    p.orelhas(m, 0.34, 2.02, MAO)
    for x in (-0.41, 0.41):
        m.caixa((x, -0.07, 1.78), (0.07, 0.07, 0.10), JOIA)  # pingentes
    for lado in (-1, 1):  # cachos ao lado do rosto
        for i in range(4):
            m.tubo(1.78 + 0.13 * i, 1.89 + 0.13 * i, 0.07 + 0.008 * i, 0.09, 6, CABELO,
                   fundo=True, tampa=True, centro=(lado * (0.42 + 0.02 * (i % 2)), 0.08))
    for i in range(14):  # pérolas enroladas no penteado
        a, z = i * 0.9, 2.40 + 0.066 * i
        raio = 0.55 - 0.030 * i
        m.caixa((raio * math.cos(a), 0.05 + raio * math.sin(a), z), (0.07, 0.07, 0.07), PEROLA)
    cabeca = m.objeto("Cabeca", origem=(0, 0, 1.73), pai=tronco)
    p.rosto_curvo(rosto_mat, cabeca, 2.02, (0.68, 0.60, 0.58), 0.31, 1.76, 2.30)

    bracos = []
    for lado in (-1, 1):
        x = lado * 0.55

        def superior(m):
            m.caixa((x, 0, 1.45), (0.28, 0.32, 0.26), VESTIDO)  # manga bufante
            m.caixa((x, 0, 1.31), (0.25, 0.29, 0.06), BARRA)
            for dy in (-0.14, 0.0, 0.14):  # franzido
                m.caixa((x + lado * 0.13, dy, 1.45), (0.05, 0.07, 0.24), JOIA)
            m.caixa((x, 0, 1.22), (0.17, 0.19, 0.28), MAO)

        def inferior(m):
            m.caixa((x, 0, 0.95), (0.15, 0.17, 0.34), MAO)
            m.caixa((x, 0, 0.76), (0.19, 0.21, 0.14), MAO)
            p.dedos(m, x, 0.69, 0.20, MAO, -lado)
            for i in range(8):  # pulseira de pérolas
                a = 2 * math.pi * i / 8
                m.caixa((x + 0.10 * math.cos(a), 0.11 * math.sin(a), 0.86), (0.06, 0.06, 0.06), PEROLA)
            if lado > 0:  # o anelão da viúva
                m.caixa((x, -0.12, 0.70), (0.14, 0.05, 0.12), BARRA)
                m.caixa((x, -0.15, 0.72), (0.08, 0.05, 0.08), JOIA)
        ombro, antebraco = p.membro(corpo_mat, lado, x, 1.52, 1.12, tronco, superior, inferior,
                                    ((0.17, VESTIDO), (0.11, MAO)))
        bracos += [ombro, antebraco]
        if lado < 0:  # o leque é um objeto à parte, para ficar em pé quando o braço sobe
            m = c.Malha(corpo_mat)
            leque_aberto(m, x, -0.14, 0.72)
            leque = m.objeto("Leque", origem=(x, -0.10, 0.72), pai=antebraco)

    p.sentar(tronco)
    return [raiz, tronco, cabeca, *bracos, leque]


def abanando(ombro, cotovelo, vira=0):
    """Braço do leque numa pose, com o leque em pé apesar do braço."""
    def matriz(graus):
        return Euler([math.radians(g) for g in graus], "XYZ").to_matrix()
    desfaz = (matriz(ombro) @ matriz(cotovelo)).inverted()
    giro = (desfaz @ matriz((0, vira, 0))).to_euler("XYZ")
    return {**p.braco("D", ombro, cotovelo),
            "Leque": {"rot": tuple(math.degrees(a) for a in giro)}}


def escondida():
    def pose(ombro, cabeca):
        return {**abanando(ombro, (-31, 0, 10)), "Cabeca": {"rot": cabeca}}
    atras = pose((-97, 50, 20), (10, 0, 0))
    espia = pose((-84, 44, 16), (-4, 16, -14))
    return {0: atras, 16: atras, 24: espia, 34: espia, 44: atras, 56: atras}


def desmaiada():
    """Sem fôlego: desaba de lado com a mão na testa; volta a si, abana e apaga de novo."""
    testa = p.braco("E", (-95, -20, 0), (-122, 0, -38))
    caida = {**abanando((-6, 30, 0), (-18, 0, 0), 75), **testa,
             "Tronco": {"rot": (-14, 34, 0)}, "Cabeca": {"rot": (-24, 22, 8)}}

    def fraca(vira):
        return {**abanando((-30, 14, 18), (-70, 0, 26), vira), **testa,
                "Tronco": {"rot": (-8, 14, 0)}, "Cabeca": {"rot": (-6, 6, 0)}}
    return {0: caida, 54: caida, 66: fraca(-10), 74: fraca(14), 82: fraca(-8), 96: caida,
            120: caida}


def languida():
    """Calma de novela: abana-se sem pressa, ajeita o penteado e suspira para o alto."""
    colo = p.braco("E", (-10, -6, 0), (-62, 0, -42))
    cabelo = p.braco("E", (-95, -42, 0), (-105, 0, -30))

    def pose(vira, esquerdo=colo, cabeca=(0, -10, 0), tronco=(0, -3, 0), sobe=0.0):
        return {**abanando((-26, 20, 20), (-55, 0, 10), vira), **esquerdo,
                "Cabeca": {"rot": cabeca},
                "Tronco": {"rot": tronco, "esc": (1, 1, 1 + sobe)}}
    return {0: pose(-12), 12: pose(16), 24: pose(-12), 36: pose(16),
            48: pose(-6), 62: pose(0, cabelo, (6, 14, 10), (0, 4, 0)),
            70: pose(8, p.braco("E", (-104, -36, 0), (-112, 0, -36)), (4, 18, 12), (0, 5, 0)),
            80: pose(0, cabelo, (6, 14, 10), (0, 4, 0)), 94: pose(-12),
            106: pose(10, cabeca=(-20, -6, -12), tronco=(-7, 0, 0), sobe=0.05),
            120: pose(-12)}


def main():
    c.limpar_cena()
    # Tique: abana o leque junto ao rosto, depressa.
    def abana(z):
        return {**abanando((-66, 40, 20), (-55, 0, z), z - 12),
                "Cabeca": {"rot": (-8, 8, 0)}}
    quadros = {q: abana(34 if (q // 5) % 2 else -4) for q in range(5, 36, 5)}
    # Fora das poses próprias, o leque acompanha a mão.
    p.concluir("chantilly", modelo(), "Chantilly",
               {"tique": quadros, "pensando": escondida(), "parado": languida(),
                "esgotado": desmaiada()})

main()
