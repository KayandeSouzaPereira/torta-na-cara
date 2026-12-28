"""Chef Banha, sentado: quase quadrado, chapéu mais alto que o corpo e só uma luva.
Uso: blender -b -P art/blender/banha.py"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
import bpy

import comum as c
import personagem as p

CREME, SOMBRA = (240, 232, 214), (198, 188, 170)
PELE, ROSADO = (226, 164, 128), (214, 118, 104)
VINHO, MOSTARDA = (122, 30, 48), (214, 160, 36)
ABACATE, ESCURO = (112, 130, 52), (48, 34, 34)
BRANCO = (255, 253, 246)

# Células do atlas do corpo (4x4 de 32 px).
JALECO, FRENTE, MAO, CHAPEU, CALCA, SAPATO, LUVA, LENCO, FAIXA = range(9)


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
    for j in range(4, 30, 7):
        t.elipse(x + 14, y + j, 2, 2, VINHO)
        t.elipse(x + 23, y + j, 2, 2, VINHO)
    t.elipse(x + 27, y + 19, 2, 3, MOSTARDA)  # mancha de molho
    pintar(MAO, PELE)
    x, y = pintar(CHAPEU, BRANCO)
    for i in range(3, 32, 7):
        t.ret(x + i, y, 2, 32, SOMBRA)
    x, y = pintar(CALCA, ESCURO)
    for i in range(0, 32, 8):
        t.ret(x + i, y, 2, 32, (92, 76, 66))
        t.ret(x, y + i, 32, 2, (92, 76, 66))
    pintar(SAPATO, (30, 20, 22))
    x, y = pintar(LUVA, ABACATE)
    for i in range(0, 32, 8):
        t.linha(x + i, y, x + i + 7, y + 7, MOSTARDA, 2)
    t.elipse(x + 10, y + 20, 6, 4, BRANCO)  # chantilly
    t.elipse(x + 22, y + 12, 4, 3, BRANCO)
    pintar(LENCO, VINHO)
    x, y = pintar(FAIXA, MOSTARDA)
    t.ret(x, y + 12, 32, 6, VINHO)
    return t.imagem("banha_corpo")


def bigode(emocao, linha):
    ponta = {"feliz": 37, "triste": 49, "bravo": 47}.get(emocao, 43)
    linha(31, 41, 17, 43, ESCURO, 4)
    linha(17, 43, 9, ponta, ESCURO, 3)
    linha(33, 41, 46, 43, ESCURO, 4)
    linha(46, 43, 54, ponta, ESCURO, 3)


ESTILO = {"pele": PELE, "rosado": ROSADO, "boca": VINHO, "depois": bigode}


def modelo():
    corpo_mat = c.material("corpo", atlas_corpo())
    rosto_mat = c.material("rosto", p.atlas_rosto("banha", ESTILO))
    raiz = c.vazio("Banha")

    pernas = c.Malha(corpo_mat)
    for x in (-0.38, 0.38):
        pernas.caixa((x, -0.36, 0.91), (0.46, 0.86, 0.24), CALCA)  # coxa
        pernas.caixa((x, -0.66, 0.50), (0.40, 0.30, 0.76), CALCA)  # canela
        pernas.caixa((x, -0.78, 0.07), (0.48, 0.66, 0.14), SAPATO)
    pernas.objeto("Pernas", pai=raiz)

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 1.02), (1.50, 0.90, 1.24), JALECO, frente=FRENTE, topo_escala=0.92)
    m.caixa((0, -0.02, 0.48), (1.54, 0.94, 0.14), FAIXA)
    m.caixa((0, -0.40, 1.58), (0.52, 0.12, 0.18), LENCO)
    tronco = m.objeto("Tronco", origem=(0, 0, 0.40), pai=raiz)

    m = c.Malha(corpo_mat)
    m.caixa((0, 0, 1.95), (0.74, 0.66, 0.62), MAO)
    m.tubo(2.22, 2.36, 0.42, 0.42, 10, FAIXA)
    m.tubo(2.36, 3.18, 0.38, 0.44, 10, CHAPEU)
    m.tubo(3.18, 3.34, 0.44, 0.62, 10, CHAPEU)
    m.tubo(3.34, 3.56, 0.62, 0.56, 10, CHAPEU)
    m.tubo(3.56, 3.70, 0.56, 0.30, 10, CHAPEU, tampa=True)
    cabeca = m.objeto("Cabeca", origem=(0, 0, 1.66), pai=tronco)

    p.rosto_plano(rosto_mat, cabeca, 0.34, -0.34, 1.67, 2.23)

    bracos = []
    for nome, lado, mao in (("BracoD", -1, LUVA), ("BracoE", 1, MAO)):
        x = lado * 0.89
        m = c.Malha(corpo_mat)
        m.caixa((x, 0, 1.17), (0.30, 0.34, 0.78), JALECO)
        if mao == LUVA:
            m.caixa((x - 0.10, -0.16, 0.58), (0.56, 0.52, 0.52), LUVA)
            m.caixa((x + 0.20, -0.30, 0.70), (0.16, 0.22, 0.26), LUVA)
        else:
            m.caixa((x, 0, 0.66), (0.26, 0.28, 0.26), MAO)
        bracos.append(m.objeto(nome, origem=(x, 0, 1.52), pai=tronco))

    p.sentar(tronco)
    return [raiz, tronco, cabeca, *bracos]


def main():
    c.limpar_cena()
    p.concluir("banha", modelo(), "Banha")


main()
