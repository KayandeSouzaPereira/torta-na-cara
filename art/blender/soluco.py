"""Palhaço Soluço, sentado: magro, sapatos enormes e calça larga cheia de garfos.
Uso: blender -b -P art/blender/soluco.py"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True

import comum as c
import personagem as p

PELE, BRANCO, VERMELHO = (226, 176, 146), (246, 242, 232), (204, 40, 44)
AZUL, AMARELO, LARANJA = (70, 104, 150), (222, 188, 70), (222, 108, 34)
ABACATE, PRATA, ESCURO = (112, 130, 52), (198, 204, 212), (48, 34, 34)

CALCA, CAMISA, ROSTO, CABELO, SAPATO, GARFO, LUVA, GRAVATA, CHAPEU = range(9)
AZUL_CEL = CALCA  # o remendo é um retalho da calça


def atlas_corpo():
    def calca(t, x, y):
        t.ret(x, y, 32, 32, AZUL)
        for i in range(0, 32, 16):
            t.ret(x + i + 3, y + 3, 9, 9, AMARELO)
            t.ret(x + (i + 11) % 32, y + 19, 9, 9, ABACATE)

    def camisa(t, x, y):
        t.ret(x, y, 32, 32, AMARELO)
        for j in (8, 18, 28):
            t.elipse(x + 16, y + j, 2, 2, VERMELHO)

    def sapato(t, x, y):
        t.ret(x, y, 32, 32, VERMELHO)
        t.ret(x, y + 24, 32, 8, ESCURO)
        t.elipse(x + 9, y + 8, 4, 3, BRANCO)

    def garfo(t, x, y):
        t.ret(x, y, 32, 32, PRATA)
        t.ret(x + 4, y, 6, 32, BRANCO)

    def gravata(t, x, y):
        t.ret(x, y, 32, 32, ABACATE)
        for i in range(6, 32, 10):
            t.elipse(x + i, y + 16, 3, 3, BRANCO)

    return p.atlas("soluco", [calca, camisa, BRANCO, LARANJA, sapato, garfo, BRANCO,
                              gravata, (90, 90, 100)], AZUL)


def pintura(elipse):
    for x in (19, 44):
        elipse(x, 25, 11, 13, (168, 190, 214))  # sombra triste nos olhos
    elipse(32, 52, 17, 12, (240, 200, 196))  # contorno da boca


def nariz_e_lagrima(emocao, linha):
    linha(49, 33, 49, 38, (70, 104, 150), 3)  # lágrima pintada


ESTILO = {"pele": BRANCO, "rosado": (232, 140, 130), "boca": VERMELHO, "nariz": VERMELHO,
          "antes": pintura, "depois": nariz_e_lagrima}

# Garfos espetados na calça: (x, y, z, inclinação em x)
GARFOS = [(-0.50, -0.62, 1.00, 0.05), (-0.30, -0.30, 1.02, -0.07), (0.34, -0.55, 1.02, 0.08),
          (0.56, -0.22, 0.98, 0.12), (-0.58, -0.20, 0.98, -0.12), (0.18, -0.20, 1.02, 0.02)]


def modelo():
    corpo_mat = c.material("corpo", atlas_corpo())
    rosto_mat = c.material("rosto", p.atlas_rosto("soluco", ESTILO))
    raiz = c.vazio("Soluco")

    pernas = c.Malha(corpo_mat)
    for x in (-0.33, 0.33):
        pernas.caixa((x, -0.34, 0.93), (0.56, 0.84, 0.28), CALCA)  # calça larga
        pernas.caixa((x, -0.70, 0.56), (0.42, 0.34, 0.64), CALCA, topo_escala=1.15)
        pernas.caixa((x, -0.70, 0.22), (0.14, 0.14, 0.14), ROSTO)  # tornozelo fino
        pernas.caixa((x, -0.98, 0.11), (0.52, 0.96, 0.22), SAPATO)  # sapatão
        pernas.caixa((x, -1.42, 0.17), (0.40, 0.20, 0.30), SAPATO)  # bico
        pernas.caixa((x, -1.50, 0.18), (0.30, 0.08, 0.20), LUVA)  # biqueira branca
        for y in (-0.80, -0.96):
            pernas.caixa((x, y, 0.235), (0.34, 0.06, 0.04), CHAPEU)  # cadarço
        pernas.esfera((x, -0.70, 0.88), 0.19, CALCA)  # joelho
        pernas.esfera((x, -0.70, 0.24), 0.10, ROSTO)
    pernas.caixa((0, -0.04, 0.90), (0.74, 0.54, 0.34), CALCA)  # quadril
    pernas.objeto("Pernas", pai=raiz)

    garfos = []
    for i, (x, y, z, inclina) in enumerate(GARFOS):
        m = c.Malha(corpo_mat)
        # chapas de dois lados: cabo, travessa e três dentes
        for dx, baixo, largura, altura in ((0.0, 0.0, 0.06, 0.30),
                                           (inclina * 0.3, 0.28, 0.18, 0.08),
                                           (inclina * 0.7 - 0.07, 0.36, 0.035, 0.14),
                                           (inclina * 0.7, 0.36, 0.035, 0.14),
                                           (inclina * 0.7 + 0.07, 0.36, 0.035, 0.14)):
            cx, z0, meia = x + dx, z + baixo, largura / 2
            pontos = [(cx - meia, y, z0), (cx + meia, y, z0),
                      (cx + meia, y, z0 + altura), (cx - meia, y, z0 + altura)]
            m.face(pontos, GARFO)
            m.face(list(reversed(pontos)), GARFO)
        garfos.append(m.objeto(f"Garfo{i}", origem=(x, y, z + 0.2), pai=raiz))

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 0.60), (0.66, 0.46, 0.40), CALCA)
    m.caixa((0, 0, 1.18), (0.50, 0.36, 0.80), CAMISA, topo_escala=1.12)
    m.caixa((-0.13, -0.24, 1.53), (0.24, 0.10, 0.20), GRAVATA)
    m.caixa((0.13, -0.24, 1.53), (0.24, 0.10, 0.20), GRAVATA)
    m.tubo(1.52, 1.90, 0.11, 0.10, 8, ROSTO, tampa=True)  # pescoço fino
    for x in (-1, 1):  # ombros
        m.osso((x * 0.18, 0, 1.47), (x * 0.40, 0, 1.50), 0.12, 0.10, CAMISA)
    for i in range(8):  # gola de babados
        a = 2 * math.pi * i / 8
        m.caixa((0.27 * math.cos(a), 0.23 * math.sin(a), 1.62), (0.19, 0.19, 0.08),
                LUVA if i % 2 else SAPATO)
    for x in (-0.17, 0.17):  # suspensórios
        m.caixa((x, -0.22, 1.16), (0.07, 0.04, 0.76), SAPATO)
        m.caixa((x, -0.25, 0.80), (0.10, 0.05, 0.10), CHAPEU)
    for z in (0.98, 1.20, 1.42):  # pompons
        m.caixa((0, -0.25, z), (0.11, 0.10, 0.11), SAPATO)
    m.caixa((0.30, -0.19, 1.34), (0.16, 0.05, 0.16), AZUL_CEL)  # remendo
    for dx in (-0.05, 0.05):
        m.caixa((0.30 + dx, -0.22, 1.34), (0.02, 0.02, 0.18), LUVA)  # pontos
    tronco = m.objeto("Tronco", origem=(0, 0, 0.40), pai=raiz)

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 2.02), (0.60, 0.54, 0.62), ROSTO)
    for x in (-0.38, 0.38):
        m.caixa((x, 0.02, 2.10), (0.24, 0.36, 0.34), CABELO, topo_escala=0.6)
    m.tubo(2.33, 2.37, 0.30, 0.30, 8, CHAPEU, tampa=True)
    m.tubo(2.37, 2.66, 0.18, 0.15, 8, CHAPEU, tampa=True)
    m.caixa((0.14, -0.17, 2.56), (0.05, 0.05, 0.22), GRAVATA)  # flor murcha, caída
    for dx, dz in ((-0.09, 0.0), (0.09, 0.0), (0.0, 0.09), (0.0, -0.09)):
        m.caixa((0.22 + dx, -0.20, 2.62 + dz), (0.09, 0.05, 0.09), LUVA)
    m.caixa((0.22, -0.23, 2.62), (0.08, 0.05, 0.08), CABELO)
    p.orelhas(m, 0.30, 2.00, ROSTO)
    for lado in (-1, 1):  # tufos do cabelo
        for dx, dy, dz in ((0.46, -0.08, 2.16), (0.50, 0.10, 2.06), (0.42, 0.16, 2.26),
                           (0.40, -0.04, 2.30), (0.44, 0.20, 1.96)):
            m.caixa((lado * dx, dy, dz), (0.15, 0.15, 0.15), CABELO)
    m.tubo(2.36, 2.43, 0.19, 0.19, 8, SAPATO)  # fita do chapéu
    cabeca = m.objeto("Cabeca", origem=(0, 0, 1.72), pai=tronco)
    p.rosto_curvo(rosto_mat, cabeca, 2.02, (0.60, 0.54, 0.62), 0.28, 1.74, 2.31)
    nariz = c.Malha(corpo_mat)
    nariz.caixa((0, -0.33, 1.99), (0.13, 0.11, 0.12), SAPATO)
    nariz.objeto("Nariz", origem=(0, -0.33, 1.99), pai=cabeca)

    bracos = []
    for lado in (-1, 1):
        x = lado * 0.40

        def superior(m):
            m.caixa((x, 0, 1.33), (0.15, 0.17, 0.42), CAMISA)

        def inferior(m):
            m.caixa((x, 0, 0.95), (0.13, 0.15, 0.36), CAMISA)
            m.caixa((x, 0, 0.71), (0.24, 0.23, 0.20), LUVA)
            p.dedos(m, x, 0.62, 0.26, LUVA, -lado)
            for i in range(9):  # babado do punho
                a = 2 * math.pi * i / 9
                m.caixa((x + 0.12 * math.cos(a), 0.12 * math.sin(a), 0.84), (0.09, 0.09, 0.07),
                        GRAVATA if i % 2 else LUVA)
        bracos += p.membro(corpo_mat, lado, x, 1.50, 1.12, tronco, superior, inferior,
                           ((0.12, CAMISA), (0.11, CAMISA)))

    m = c.Malha(corpo_mat)  # balão: só aparece enquanto ele pensa
    m.tubo(1.66, 1.90, 0.02, 0.26, 6, CABELO, centro=(0, -0.62))
    m.tubo(1.90, 2.14, 0.26, 0.04, 6, CABELO, centro=(0, -0.62))
    m.caixa((0, -0.38, 1.88), (0.06, 0.20, 0.06), SAPATO)  # bico
    balao = m.objeto("Pensar_Balao", origem=(0, -0.34, 1.88), pai=cabeca)

    p.sentar(tronco)
    return [raiz, tronco, cabeca, *bracos, *garfos, balao]


def soprando():
    maos = p.par((-66, 10, 22), (-84, 0, 0))

    def pose(tamanho, inclina):
        return {**maos, "Pensar_Balao": {"esc": (tamanho,) * 3}, "Cabeca": {"rot": (inclina, 0, 0)}}
    return {0: pose(0.35, 6), 10: pose(0.9, -4), 16: pose(0.75, 6), 28: pose(1.4, -6),
            34: pose(1.2, 4), 46: pose(1.9, -10), 50: pose(0.2, 12), 56: pose(0.35, 6)}


def tristonho():
    """Calmo: murcho, balança devagar, brinca com os dedos, soluça e suspira."""
    moles = p.par((-10, 4, 0), (-36, 0, 6))
    dedos = p.par((-16, 2, 0), (-72, 0, 48))

    def pose(maos=moles, lado=0, cabeca=16, sobe=0.0, encurva=11):
        return {**maos, "Cabeca": {"rot": (cabeca, 7 * lado, 4 * lado)},
                "Tronco": {"rot": (encurva, 4 * lado, 0), "pos": (0, 0, sobe)}}
    mexe = p.par((-18, 2, 0), (-82, 0, 40))
    return {0: pose(), 18: pose(lado=1), 36: pose(dedos, 0, 20), 44: pose(mexe, -1, 20),
            52: pose(dedos, -1, 20), 60: pose(mexe, 0, 20), 74: pose(lado=-1),
            86: pose(), 89: pose(cabeca=-4, sobe=0.11, encurva=4), 94: pose(),
            108: pose(cabeca=-2, encurva=2), 120: pose()}


def solucando():
    """Sem fôlego: um soluço atrás do outro, tapando a boca entre um e outro."""
    boca = p.par((-52, 4, 20), (-112, 0, 22))
    solta = p.par((-30, 42, 0), (-60, 0, 0))
    quadros = {}
    for i, lado in enumerate((1, -1, 1)):
        q = i * 27  # o mesmo compasso do som
        quadros[q] = {**solta, "Soluco": {"pos": (0, 0, 0.24)},
                      "Tronco": {"rot": (-10, 6 * lado, 0), "esc": (0.95, 1, 1.08)},
                      "Cabeca": {"rot": (-24, 10 * lado, 0)}}
        quadros[q + 6] = {**boca, "Tronco": {"rot": (16, 0, 0), "esc": (1.05, 1, 0.94)},
                          "Cabeca": {"rot": (18, -6 * lado, 0)}}
        quadros[q + 22] = {**boca, "Tronco": {"rot": (10, 0, 0)}, "Cabeca": {"rot": (8, 4 * lado, 0)}}
    quadros[81] = quadros[0]
    return quadros


def queda():
    """No gesto de derrubar garfos, eles saltam da calça e caem no chão."""
    voando, chao = {}, {}
    for i, (x, y, z, _inclina) in enumerate(GARFOS):
        lado = -1 if x < 0 else 1
        voando[f"Garfo{i}"] = {"pos": (0.45 * lado, -0.1, 0.45), "rot": (40, 90 * lado, 0)}
        chao[f"Garfo{i}"] = {"pos": (0.75 * lado, -0.25 + 0.1 * (i % 3), -z - 0.15),
                             "rot": (90, 30 * i, 0)}
    return {"derrubar_garfos": {12: voando, 24: chao}}


def main():
    c.limpar_cena()
    objetos = modelo()
    extras = queda()
    # Os garfos usam os mesmos quadros do corpo, para uma pose não apagar a outra.
    # Tique: soluça, e o corpo dá um pulinho.
    hic = {"Tronco": {"pos": (0, 0, 0.16)}, "Cabeca": {"rot": (-16, 0, 0)}}
    extras["tique"] = {6: hic, 10: {}, 22: hic, 26: {}}
    extras["pensando"] = soprando()
    extras["parado"] = tristonho()
    extras["esgotado"] = solucando()
    p.concluir("soluco", objetos, "Soluco", extras)


main()
