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
        m.tubo(z, z + 0.10, raio * 0.86, raio, lados, CABELO, fundo=True, centro=desvio)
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
    saia.objeto("Saia", pai=raiz)

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 0.62), (0.70, 0.54, 0.42), VESTIDO, topo_escala=0.9)
    m.caixa((0, 0, 0.87), (0.62, 0.48, 0.10), BARRA)  # faixa na cintura
    m.caixa((0, 0, 1.25), (0.72, 0.52, 0.66), VESTIDO, frente=CORPETE, topo_escala=1.25)
    m.caixa((0, 0, 1.66), (0.22, 0.20, 0.18), MAO)  # pescoço
    for i in range(7):  # colar de pérolas
        a = math.radians(200 + i * 23.3)
        m.caixa((0.27 * math.cos(a), -0.38, 1.60 + 0.20 * math.sin(a)), (0.09, 0.07, 0.09), PEROLA)
    m.caixa((0, -0.39, 1.36), (0.11, 0.06, 0.14), JOIA)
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
    cabeca = m.objeto("Cabeca", origem=(0, 0, 1.73), pai=tronco)
    p.rosto_plano(rosto_mat, cabeca, 0.31, -0.31, 1.76, 2.30)

    bracos = []
    for nome, lado in (("BracoD", -1), ("BracoE", 1)):
        x = lado * 0.55
        m = c.Malha(corpo_mat)
        m.caixa((x, 0, 1.45), (0.26, 0.30, 0.26), VESTIDO)  # manga bufante
        m.caixa((x, 0, 1.08), (0.17, 0.19, 0.56), MAO)
        m.caixa((x, 0, 0.74), (0.19, 0.21, 0.18), MAO)
        if lado < 0:  # leque na mão
            pass  # o leque é um objeto à parte, para ficar em pé quando o braço sobe
        else:  # o anelão da viúva
            m.caixa((x, -0.12, 0.70), (0.14, 0.05, 0.12), BARRA)
            m.caixa((x, -0.15, 0.72), (0.08, 0.05, 0.08), JOIA)
        braco = m.objeto(nome, origem=(x, 0, 1.52), pai=tronco)
        bracos.append(braco)
        if lado < 0:
            m = c.Malha(corpo_mat)
            leque_aberto(m, x, -0.14, 0.72)
            leque = m.objeto("Leque", origem=(x, -0.10, 0.72), pai=braco)

    p.sentar(tronco)
    return [raiz, tronco, cabeca, *bracos, leque]


def em_pe(braco):
    """Rotação do leque que desfaz a do braço."""
    giro = Euler([math.radians(g) for g in braco], "XYZ").to_matrix().inverted()
    return tuple(math.degrees(a) for a in giro.to_euler("XYZ"))


def escondida():
    def pose(braco, cabeca):
        return {"BracoD": {"rot": braco}, "Leque": {"rot": em_pe(braco)}, "Cabeca": {"rot": cabeca}}
    atras = pose((-105, 0, 42), (10, 0, 0))
    espia = pose((-92, 0, 40), (-4, 16, -14))
    return {0: atras, 16: atras, 24: espia, 34: espia, 44: atras, 56: atras}


def main():
    c.limpar_cena()
    # Tique: abana o leque junto ao rosto.
    abre = {"BracoD": {"rot": (-105, -30, 0)}, "Cabeca": {"rot": (-8, 8, 0)}}
    fecha = {"BracoD": {"rot": (-105, 8, 0)}, "Cabeca": {"rot": (-8, 8, 0)}}
    quadros = {q: (abre if (q // 5) % 2 else fecha) for q in range(5, 36, 5)}
    p.concluir("chantilly", modelo(), "Chantilly",
               {"tique": quadros, "pensando": escondida()})


main()
