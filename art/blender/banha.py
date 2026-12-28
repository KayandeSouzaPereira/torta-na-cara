"""Chef Banha: quase quadrado, chapéu mais alto que o corpo e só uma luva.
Uso: blender -b -P art/blender/banha.py"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
import bpy

import comum as c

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


def rosto(t, ox, oy, emocao):
    def ret(x, y, l, a, cor):
        t.ret(ox + x, oy + y, l, a, cor)

    def elipse(x, y, rx, ry, cor):
        t.elipse(ox + x, oy + y, rx, ry, cor)

    def linha(x0, y0, x1, y1, cor, e=3):
        t.linha(ox + x0, oy + y0, ox + x1, oy + y1, cor, e)

    ret(0, 0, 64, 64, PELE)
    elipse(10, 40, 7, 5, ROSADO)
    elipse(54, 40, 7, 5, ROSADO)

    # olhos: (raio x, raio y, pupila x, pupila y)
    rx, ry, px, py = {
        "neutro": (7, 6, 0, 0), "feliz": (7, 6, 0, 0), "bravo": (7, 5, 0, 1),
        "triste": (7, 6, 0, 2), "nervoso": (7, 7, 2, 0), "chocado": (9, 10, 0, 0),
        "desconfiado": (8, 3, 4, 0), "ofendido": (7, 5, -3, -2)}[emocao]
    for x in (19, 44):
        if emocao == "feliz":
            linha(x - 7, 27, x, 21, ESCURO)
            linha(x, 21, x + 6, 27, ESCURO)
            continue
        elipse(x, 25, rx, ry, BRANCO)
        raio = 1 if emocao in ("chocado", "nervoso") else 2
        elipse(x + px, 25 + py, raio, raio, ESCURO)

    # sobrancelhas: altura de fora e de dentro, para cada olho
    esq, dir_ = {
        "neutro": ((13, 13), (13, 13)), "feliz": ((11, 10), (10, 11)),
        "bravo": ((8, 18), (18, 8)), "triste": ((17, 9), (9, 17)),
        "nervoso": ((14, 7), (7, 14)), "chocado": ((6, 4), (4, 6)),
        "desconfiado": ((17, 17), (6, 9)), "ofendido": ((8, 6), (14, 16))}[emocao]
    linha(11, esq[0], 27, esq[1], ESCURO)
    linha(36, dir_[0], 52, dir_[1], ESCURO)

    elipse(32, 35, 5, 4, ROSADO)  # nariz

    # bigode
    ponta = {"feliz": 37, "triste": 49, "bravo": 47}.get(emocao, 43)
    linha(31, 41, 17, 43, ESCURO, 4)
    linha(17, 43, 9, ponta, ESCURO, 3)
    linha(33, 41, 46, 43, ESCURO, 4)
    linha(46, 43, 54, ponta, ESCURO, 3)

    if emocao == "neutro":
        ret(25, 52, 14, 3, VINHO)
    elif emocao == "feliz":
        elipse(32, 52, 11, 8, VINHO)
        ret(20, 43, 25, 7, PELE)
        linha(31, 41, 17, 43, ESCURO, 4)
        linha(33, 41, 46, 43, ESCURO, 4)
        ret(26, 51, 13, 3, BRANCO)
    elif emocao == "bravo":
        ret(21, 49, 22, 11, VINHO)
        ret(22, 50, 20, 3, BRANCO)
        ret(22, 56, 20, 3, BRANCO)
    elif emocao == "triste":
        linha(23, 57, 31, 52, VINHO)
        linha(31, 52, 41, 57, VINHO)
        elipse(12, 36, 2, 4, (120, 180, 232))  # lágrima
    elif emocao == "nervoso":
        for i in range(20, 44, 6):
            linha(i, 55, i + 3, 51, VINHO, 2)
            linha(i + 3, 51, i + 6, 55, VINHO, 2)
        elipse(57, 14, 3, 5, (120, 180, 232))  # gota de suor
        ret(56, 7, 3, 4, (120, 180, 232))
    elif emocao == "chocado":
        elipse(32, 54, 7, 8, VINHO)
    elif emocao == "desconfiado":
        linha(25, 55, 41, 50, VINHO)
    elif emocao == "ofendido":
        elipse(38, 53, 4, 4, VINHO)  # bico torto
        linha(3, 8, 9, 14, VINHO, 2)  # veia saltada
        linha(9, 8, 3, 14, VINHO, 2)


def atlas_rosto():
    """ART-06: 4 colunas por 2 linhas de 64x64, na ordem das emoções."""
    t = c.Tela(256, 128, PELE)
    emocoes = ["neutro", "feliz", "bravo", "triste",
               "nervoso", "chocado", "desconfiado", "ofendido"]
    for i, emocao in enumerate(emocoes):
        rosto(t, (i % 4) * 64, (i // 4) * 64, emocao)
    c.salvar_previa(t, "banha_rosto", 3)
    return t.imagem("banha_rosto")


def modelo():
    corpo_mat = c.material("corpo", atlas_corpo())
    rosto_mat = c.material("rosto", atlas_rosto())
    raiz = c.vazio("Banha")

    pernas = c.Malha(corpo_mat)
    for x in (-0.38, 0.38):
        pernas.caixa((x, 0, 0.27), (0.42, 0.44, 0.30), CALCA)
        pernas.caixa((x, -0.1, 0.06), (0.48, 0.66, 0.12), SAPATO)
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

    # O rosto é um plano à frente da cabeça; o UV começa no primeiro quadro.
    face = c.Malha(rosto_mat, 1, 4096)
    face.face([(-0.34, -0.34, 1.67), (0.34, -0.34, 1.67),
               (0.34, -0.34, 2.23), (-0.34, -0.34, 2.23)], 0,
              uv=[(0, 0), (1, 0), (1, 1), (0, 1)])
    obj_face = face.objeto("Rosto", origem=(0, 0, 1.66), pai=cabeca)
    for dado in obj_face.data.uv_layers[0].data:
        dado.uv = (0.25 if dado.uv.x > 0.5 else 0.0, 1.0 if dado.uv.y > 0.5 else 0.5)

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

    return [raiz, tronco, cabeca, *bracos]


def animacoes(objetos):
    """Frente é -Y. Girar o braço em X negativo o leva para a frente; em Y, para o lado.
    BracoD (com a luva) fica à esquerda de quem olha, em X negativo."""
    def abrir(graus):
        return {"BracoD": {"rot": (0, graus, 0)}, "BracoE": {"rot": (0, -graus, 0)}}

    def bracos(x, y=0):
        return {"BracoD": {"rot": (x, y, 0)}, "BracoE": {"rot": (x, -y, 0)}}

    c.animar(objetos, "parado", {
        0: abrir(4),
        24: {**abrir(8), "Tronco": {"esc": (1.01, 1.02, 1.025)}},
        48: abrir(4)})
    c.animar(objetos, "falando", {
        0: {},
        6: {"Cabeca": {"rot": (8, 0, 4)}, "BracoD": {"rot": (-45, 20, 0)}},
        12: {"Cabeca": {"rot": (-4, 0, 0)}, "BracoE": {"rot": (-30, -10, 0)}},
        18: {"Cabeca": {"rot": (6, 0, -4)}, "BracoD": {"rot": (-25, 35, 0)}},
        24: {}})
    mao_no_queixo = {"rot": (-125, -35, 0)}
    c.animar(objetos, "pensando", {
        0: {"BracoE": mao_no_queixo, "Cabeca": {"rot": (0, -10, -8)}},
        24: {"BracoE": mao_no_queixo, "Cabeca": {"rot": (-6, 10, 8)}},
        48: {"BracoE": mao_no_queixo, "Cabeca": {"rot": (0, -10, -8)}}})
    suar = {0: {}}
    for i, quadro in enumerate(range(4, 41, 4)):
        lado = 1 if i % 2 else -1
        suar[quadro] = {"Cabeca": {"rot": (5, 0, 14 * lado)},
                        "Tronco": {"pos": (0.03 * lado, 0, 0), "esc": (0.98, 1, 0.99)},
                        "BracoE": {"rot": (-140, -30, 0)}}
    suar[46] = {}
    c.animar(objetos, "suar", suar)
    alto = {**bracos(-150, 15), "Tronco": {"rot": (-8, 0, 0)}}
    baixo = {**bracos(-55, 8), "Tronco": {"rot": (16, 0, 0), "esc": (1.06, 1.06, 0.92)},
             "Cabeca": {"rot": (8, 0, 0)}}
    c.animar(objetos, "bater_mesa", {0: {}, 8: alto, 12: baixo, 18: alto, 22: baixo, 30: baixo, 38: {}})
    deitado = {"Banha": {"rot": (0, 78, 0), "pos": (-0.9, 0, 0.6)}, **abrir(60)}
    c.animar(objetos, "desmaiar", {
        0: {}, 8: {"Cabeca": {"rot": (-20, 0, 0)}, "BracoE": {"rot": (-160, -20, 0)}},
        20: deitado, 44: deitado, 60: {}})
    c.animar(objetos, "derrubar_garfos", {
        0: {}, 6: {**bracos(-90, 60), "Cabeca": {"rot": (-12, 0, 0)}},
        12: {**bracos(-20, 90), "Tronco": {"pos": (0, 0, 0.12)}},
        24: {"Cabeca": {"rot": (26, 0, 0)}, "Tronco": {"rot": (12, 0, 0)}},
        36: {}})
    ombros = {**bracos(-35, 55), "Tronco": {"pos": (0, 0, 0.14)}, "Cabeca": {"rot": (0, 14, 0)}}
    c.animar(objetos, "dar_de_ombros", {0: {}, 8: ombros, 22: ombros, 30: {}})


def main():
    c.limpar_cena()
    objetos = modelo()
    total = c.triangulos()
    if total > 800:
        raise SystemExit(f"triângulos demais: {total}")
    animacoes(objetos)
    c.exportar("banha")
    c.previa("banha", (0, 0, 1.85), 4.3)
    print(f"OK banha: {total} triângulos")


main()
