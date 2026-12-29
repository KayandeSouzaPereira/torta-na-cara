"""Chef Banha, sentado: quase quadrado, chapéu mais alto que o corpo e só uma luva.
Uso: blender -b -P art/blender/banha.py"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
import bpy
from mathutils import Euler, Vector

import comum as c
import personagem as p

CREME, SOMBRA = (240, 232, 214), (198, 188, 170)
PELE, ROSADO = (226, 164, 128), (214, 118, 104)
VINHO, MOSTARDA = (122, 30, 48), (214, 160, 36)
ABACATE, ESCURO = (112, 130, 52), (48, 34, 34)
BRANCO = (255, 253, 246)

# Células do atlas do corpo (4x4 de 32 px).
JALECO, FRENTE, MAO, CHAPEU, CALCA, SAPATO, LUVA, LENCO, FAIXA, COLHER, SOMBRA_CEL = range(11)


TIGELA = (0.14, -0.58, 1.12)
PEGADA = (0.89, -0.05, 0.58)  # onde a mão nua segura o fuê


def atlas_corpo():
    t = c.Tela(128, 128, CREME)

    def celula(i):
        return (i % 4) * 32, (i // 4) * 32

    def pintar(i, cor):
        x, y = celula(i)
        t.ret(x, y, 32, 32, cor)
        return x, y

    x, y = pintar(JALECO, CREME)
    t.ret(x, y + 27, 32, 5, SOMBRA)
    x, y = pintar(FRENTE, CREME)
    t.linha(x + 9, y, x + 9, y + 31, SOMBRA, 2)
    t.elipse(x + 27, y + 19, 2, 3, MOSTARDA)  # mancha de molho
    pintar(MAO, PELE)
    pintar(CHAPEU, BRANCO)
    pintar(CALCA, ESCURO)
    pintar(SAPATO, (30, 20, 22))
    x, y = pintar(LUVA, ABACATE)
    pintar(LENCO, VINHO)
    x, y = pintar(FAIXA, MOSTARDA)
    t.ret(x, y + 12, 32, 6, VINHO)
    pintar(COLHER, (168, 112, 62))
    pintar(SOMBRA_CEL, SOMBRA)
    return t.imagem("banha_corpo")


def bigode(emocao, linha):
    ponta = {"feliz": 37, "triste": 49, "bravo": 47}.get(emocao, 43)
    linha(31, 41, 17, 43, ESCURO, 4)
    linha(17, 43, 9, ponta, ESCURO, 3)
    linha(33, 41, 46, 43, ESCURO, 4)
    linha(46, 43, 54, ponta, ESCURO, 3)


ESTILO = {"pele": PELE, "rosado": ROSADO, "boca": VINHO, "depois": bigode}


def luva_de_forno(m, x, y):
    """Punho largo, palma, ponta arredondada e o polegar bem afastado."""
    m.caixa((x, y, 0.84), (0.50, 0.38, 0.20), FAIXA)  # punho
    m.caixa((x, y, 0.60), (0.38, 0.30, 0.28), LUVA)  # palma
    m.tubo(0.36, 0.46, 0.22, 0.25, 8, LUVA, fundo=True, centro=(x, y))
    m.tubo(0.26, 0.36, 0.11, 0.22, 8, LUVA, fundo=True, centro=(x, y))  # ponta
    m.caixa((x + 0.27, y - 0.03, 0.62), (0.14, 0.20, 0.16), LUVA)  # raiz do polegar
    m.caixa((x + 0.36, y - 0.04, 0.50), (0.14, 0.20, 0.24), LUVA, topo_escala=1.1)
    m.caixa((x - 0.28, y, 0.94), (0.06, 0.06, 0.16), FAIXA)  # alça de pendurar
    m.caixa((x - 0.04, y - 0.17, 0.45), (0.18, 0.06, 0.14), CHAPEU)  # chantilly


def modelo():
    corpo_mat = c.material("corpo", atlas_corpo())
    rosto_mat = c.material("rosto", p.atlas_rosto("banha", ESTILO))
    raiz = c.vazio("Banha")

    pernas = c.Malha(corpo_mat)
    for x in (-0.38, 0.38):
        pernas.caixa((x, -0.36, 0.91), (0.46, 0.86, 0.24), CALCA)  # coxa
        pernas.caixa((x, -0.66, 0.50), (0.40, 0.30, 0.76), CALCA)  # canela
        pernas.caixa((x, -0.78, 0.07), (0.48, 0.66, 0.14), SAPATO)
        pernas.esfera((x, -0.66, 0.90), 0.18, CALCA)  # joelho
        pernas.esfera((x, -0.70, 0.14), 0.16, CALCA)  # tornozelo
    pernas.caixa((0, -0.04, 0.90), (1.22, 0.72, 0.36), CALCA)  # quadril
    pernas.objeto("Pernas", pai=raiz)

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 1.02), (1.50, 0.90, 1.24), JALECO, frente=FRENTE, topo_escala=0.92)
    m.caixa((0, -0.02, 0.48), (1.54, 0.94, 0.14), FAIXA)
    m.caixa((0, -0.40, 1.58), (0.52, 0.12, 0.18), LENCO)
    for dx in (-0.16, 0.16):  # jaleco trespassado
        for z in (0.80, 1.04, 1.28):
            m.caixa((dx, -0.47, z), (0.09, 0.06, 0.09), LENCO)
    for dx in (-0.20, 0.20):  # colarinho e pontas do lenço
        m.caixa((dx * 1.5, -0.40, 1.66), (0.26, 0.12, 0.12), JALECO)
        m.caixa((dx * 0.45, -0.47, 1.45), (0.12, 0.08, 0.18), LENCO, topo_escala=1.4)
    # colher de pau no bolso
    m.caixa((0.52, -0.48, 0.80), (0.30, 0.10, 0.22), SAPATO)
    m.caixa((0.52, -0.49, 1.05), (0.06, 0.05, 0.40), COLHER)
    m.caixa((0.52, -0.49, 1.30), (0.17, 0.06, 0.20), COLHER, topo_escala=0.6)
    m.caixa((0, -0.50, 1.50), (0.20, 0.10, 0.14), LENCO)  # nó do lenço
    for x in (-0.62, 0.62):  # costura dos ombros
        m.caixa((x, -0.02, 1.64), (0.30, 0.70, 0.07), SOMBRA_CEL)
    m.caixa((-0.45, -0.46, 1.26), (0.36, 0.05, 0.07), FAIXA)  # bolso do peito
    m.caixa((-0.45, -0.47, 1.14), (0.32, 0.03, 0.22), JALECO)
    m.caixa((-0.52, -0.49, 1.32), (0.04, 0.03, 0.20), SAPATO)  # caneta
    m.caixa((0.46, -0.47, 1.42), (0.18, 0.04, 0.18), FAIXA)  # medalha
    m.caixa((0.46, -0.49, 1.42), (0.09, 0.03, 0.09), COLHER)
    m.caixa((0, -0.47, 0.62), (1.10, 0.06, 0.40), CHAPEU)  # avental
    m.tubo(1.50, 1.82, 0.26, 0.23, 8, MAO, tampa=True)  # pescoço
    for x in (-1, 1):  # ombros
        m.osso((x * 0.55, 0, 1.45), (x * 0.89, 0, 1.52), 0.17, 0.17, JALECO)
    tronco = m.objeto("Tronco", origem=(0, 0, 0.40), pai=raiz)

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 1.95), (0.74, 0.66, 0.62), MAO)
    m.tubo(2.22, 2.36, 0.42, 0.42, 10, FAIXA)
    m.tubo(2.36, 3.18, 0.38, 0.44, 10, CHAPEU)
    m.tubo(3.18, 3.34, 0.44, 0.62, 10, CHAPEU)
    m.tubo(3.34, 3.56, 0.62, 0.56, 10, CHAPEU)
    m.tubo(3.56, 3.70, 0.56, 0.30, 10, CHAPEU, tampa=True)
    p.orelhas(m, 0.37, 1.95, MAO)
    for x in (-0.36, 0.36):
        m.caixa((x, -0.14, 1.86), (0.08, 0.14, 0.24), SAPATO)  # costeletas
    for i in range(14):  # pregas do chapéu
        a = 2 * math.pi * i / 14
        m.caixa((0.41 * math.cos(a), 0.41 * math.sin(a), 2.78), (0.07, 0.07, 0.78), CHAPEU)
    for i in range(9):
        a = 2 * math.pi * i / 9
        m.tubo(3.30, 3.62, 0.17, 0.12, 6, CHAPEU, tampa=True,
               centro=(0.43 * math.cos(a), 0.43 * math.sin(a)))
    cabeca = m.objeto("Cabeca", origem=(0, 0, 1.66), pai=tronco)

    p.rosto_curvo(rosto_mat, cabeca, 1.95, (0.74, 0.66, 0.62), 0.34, 1.67, 2.23)

    bracos = []
    for lado, mao in ((-1, LUVA), (1, MAO)):
        x = lado * 0.89

        def superior(m):
            m.caixa((x, 0, 1.34), (0.30, 0.34, 0.44), JALECO)

        def inferior(m):
            m.caixa((x, 0, 0.97), (0.27, 0.31, 0.40), JALECO)
            if mao != LUVA:  # punho dobrado, com dois botões
                m.caixa((x, 0, 0.82), (0.31, 0.35, 0.10), FAIXA)
                for z in (0.80, 0.86):
                    m.caixa((x, -0.18, z), (0.05, 0.03, 0.04), LENCO)
            if mao == LUVA:
                luva_de_forno(m, x - 0.10, -0.16)
            else:
                m.caixa((x, 0, 0.67), (0.26, 0.28, 0.22), MAO)
                p.dedos(m, x, 0.56, 0.28, MAO, -lado)
        bracos += p.membro(corpo_mat, lado, x, 1.52, 1.14, tronco, superior, inferior,
                           ((0.18, JALECO), (0.165, JALECO)))

    # Tigela e fuê: só aparecem enquanto ele pensa. A tigela inclina para quem olha.
    cx, cy, cz = TIGELA
    m = c.Malha(corpo_mat)
    m.tubo(cz - 0.14, cz + 0.14, 0.24, 0.40, 8, FAIXA, fundo=True, centro=(cx, cy))
    m.tubo(cz + 0.10, cz + 0.11, 0.34, 0.34, 8, CHAPEU, tampa=True, centro=(cx, cy))  # creme
    tigela = m.objeto("Pensar_Tigela", origem=TIGELA, pai=tronco)

    gx, gy, gz = PEGADA
    m = c.Malha(corpo_mat)  # o fuê vai preso à mão nua
    m.caixa((gx, gy, gz - 0.01), (0.08, 0.08, 0.26), COLHER)
    for dx in (-0.08, 0.0, 0.08):
        m.caixa((gx + dx, gy, gz - 0.22), (0.025, 0.025, 0.18), SAPATO)
    m.caixa((gx, gy, gz - 0.31), (0.19, 0.04, 0.03), SAPATO)
    fue = m.objeto("Pensar_Fue", origem=PEGADA, pai=bracos[3])

    p.sentar(tronco)
    return [raiz, tronco, cabeca, *bracos, tigela, fue]


def batendo():
    """A mão leva o fuê em círculos dentro da tigela; a luva segura a borda."""
    cx, cy, cz = TIGELA
    luva_o, luva_c = p.alcancar((-0.89, 0, 1.52), 1.14, (-0.99, -0.16, 0.55),
                                (cx - 0.40, cy - 0.02, cz - 0.04), (-20, 0, 30, -70, 20))
    quadros = {}
    semente = (-45, 0, -30, -60, -30)
    anterior = Euler((0, 0, 0))
    for i in range(9):
        a = 2 * math.pi * i / 4  # duas voltas
        alvo = (cx + 0.13 + 0.08 * math.cos(a), cy - 0.08 + 0.06 * math.sin(a), cz + 0.38)
        ombro, cotovelo = p.alcancar((0.89, 0, 1.52), 1.14, PEGADA, alvo, semente)
        semente = (*ombro, cotovelo[0], cotovelo[2])
        # O fuê fica inclinado para dentro da tigela, qualquer que seja o braço.
        cabo = Vector((0.42 + 0.14 * math.cos(a), -0.06, 0.9)).normalized()
        local = (p.giro(ombro) @ p.giro(cotovelo)).inverted() @ cabo.to_track_quat("Z", "Y").to_matrix()
        anterior = local.to_euler("XYZ", anterior)
        quadros[i * 3] = {
            "Pensar_Tigela": {"rot": (28, 0, 0)},
            "Pensar_Fue": {"rot": tuple(math.degrees(v) for v in anterior)},
            **p.braco("D", luva_o, luva_c), **p.braco("E", ombro, cotovelo),
            "Cabeca": {"rot": (16, 0, 6 * math.cos(a))}}
    return quadros


def apavorado():
    """Sem fôlego: treme, enxuga a testa e vigia os dois lados."""
    quadros = {}
    for i in range(25):
        lado = 1 if i % 2 else -1
        olha = 30 if 6 <= i < 12 else (-30 if 16 <= i < 22 else 0)
        enxuga = -30 - 18 * (1 if (i // 2) % 2 else -1)
        quadros[i * 3] = {
            **p.braco("D", (-40, 14, 10), (-112, 0, 34 + 6 * lado)),
            **p.braco("E", (-75, -10, 0), (-115, 0, enxuga)),
            "Cabeca": {"rot": (6, 3 * lado, olha)},
            "Tronco": {"rot": (6, 2 * lado, 0), "esc": (0.98, 1, 0.97)},
            "Banha": {"pos": (0.035 * lado, 0, 0)}}
    quadros[72] = quadros[0]
    return quadros


def orgulhoso():
    """Calmo: peito estufado, queixo alto, alisa o bigode e olha os outros de cima."""
    def pose(esquerdo=None, cabeca=(-7, 0, 0), tronco=(-5, 0, 0), sobe=0.0):
        return {**p.braco("D", (-14, 14, 0), (-62, 0, 12)),
                **(esquerdo or p.braco("E", (-4, -16, 0), (-58, 0, -40))),
                "Cabeca": {"rot": cabeca},
                "Tronco": {"rot": tronco, "esc": (1 + sobe / 2, 1, 1 + sobe)}}

    def bigode(z):
        return p.braco("E", (-110, -50, -10), (-43, 0, z))
    return {0: pose(), 20: pose(sobe=0.03), 36: pose(bigode(-10), (-4, -6, -6)),
            46: pose(bigode(-32), (-6, -6, -8)), 56: pose(bigode(-10), (-4, -6, -6)),
            74: pose(), 90: pose(cabeca=(-14, 6, 22), tronco=(-8, 0, 6), sobe=0.04),
            106: pose(cabeca=(-12, 6, 20), tronco=(-7, 0, 5)), 120: pose()}


def main():
    c.limpar_cena()
    # Tique: levanta a luva e confere o estrago.
    def olhar(z):
        return {**p.braco("D", (-48, 10, 0), (-95, 0, z)), "Cabeca": {"rot": (14, 0, -20)}}
    p.concluir("banha", modelo(), "Banha", {
        "pensando": batendo(),
        "esgotado": apavorado(),
        "parado": orgulhoso(),
        "tique": {0: {}, 10: olhar(35), 18: olhar(-5), 26: olhar(35), 34: olhar(-5), 40: {}}})

main()
