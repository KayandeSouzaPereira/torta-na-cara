"""Salão de festas com o Barão estendido no chão, torta na cara. Tela de título.
Sem sangue: a morte é tratada como desenho animado.
Uso: blender -b -P art/blender/cena_do_crime.py"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
import comum as c

MOSTARDA, VINHO, ABACATE = (190, 140, 40), (108, 30, 46), (104, 122, 56)
CREME, MADEIRA, ESCURO = (255, 250, 236), (112, 68, 40), (30, 24, 30)
PELE, VERMELHO = (226, 164, 128), (196, 34, 48)

PAREDE, CORTINA, PISO, TOALHA, MASSA, CHANTILLY, CEREJA, FORMA = range(8)
TERNO, PEITO, PELE_C, CABELO, SAPATO, OURO, TAPETE, BALAO_A = range(8, 16)


def atlas():
    t = c.Tela(128, 128, ESCURO)

    def pintar(i, cor):
        x, y = (i % 4) * 32, (i // 4) * 32
        t.ret(x, y, 32, 32, cor)
        return x, y

    x, y = pintar(PAREDE, MOSTARDA)
    for i in range(0, 32, 8):
        t.ret(x + i, y, 3, 32, (170, 122, 34))
    x, y = pintar(CORTINA, VINHO)
    for i in range(0, 32, 8):
        t.ret(x + i, y, 3, 32, (78, 18, 32))
        t.ret(x + i + 4, y, 1, 32, (146, 48, 66))
    x, y = pintar(PISO, (232, 222, 200))
    t.ret(x, y, 16, 16, (60, 40, 40))
    t.ret(x + 16, y + 16, 16, 16, (60, 40, 40))
    x, y = pintar(TOALHA, CREME)
    for i in range(0, 32, 8):
        t.elipse(x + i + 4, y + 30, 4, 4, ABACATE)
    x, y = pintar(MASSA, (214, 154, 78))
    t.ret(x, y + 24, 32, 8, (176, 112, 50))
    x, y = pintar(CHANTILLY, CREME)
    for i, j in ((6, 8), (20, 5), (13, 20), (26, 24)):
        t.elipse(x + i, y + j, 4, 3, (222, 214, 200))
    pintar(CEREJA, VERMELHO)
    x, y = pintar(FORMA, (170, 174, 184))
    for i in range(2, 32, 6):
        t.ret(x + i, y, 2, 32, (214, 218, 226))
    pintar(TERNO, (44, 40, 62))
    x, y = pintar(PEITO, CREME)
    t.ret(x + 2, y + 2, 28, 7, VERMELHO)  # gravata borboleta
    for j in (14, 21, 28):
        t.elipse(x + 16, y + j, 2, 2, ESCURO)
    pintar(PELE_C, PELE)
    x, y = pintar(CABELO, (196, 196, 204))
    for i in range(0, 32, 5):
        t.linha(x + i, y, x + i + 4, y + 31, (150, 150, 162))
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
    for mx in (-4.6, 4.6):
        m.tubo(0.0, 1.3, 1.15, 0.95, 10, TOALHA, tampa=True, centro=(mx, 3.4))
        z, raio = 1.3, 0.62
        for _andar in range(3):
            m.tubo(z, z + 0.36, raio, raio, 10, CHANTILLY, tampa=True, centro=(mx, 3.4))
            m.tubo(z + 0.28, z + 0.36, raio + 0.04, raio + 0.04, 10, CEREJA, centro=(mx, 3.4))
            z, raio = z + 0.36, raio * 0.7
        m.caixa((mx, 3.4, z + 0.12), (0.18, 0.18, 0.22), CEREJA)

    # balões com barbante
    for x, y, z, celula in ((-6.0, 4.6, 4.2, BALAO_A), (-5.2, 5.2, 4.8, CEREJA),
                            (5.7, 4.8, 4.6, OURO), (6.5, 5.3, 3.9, CEREJA),
                            (-6.7, 5.0, 3.6, OURO), (4.9, 5.4, 5.0, BALAO_A)):
        m.tubo(z - 0.42, z, 0.08, 0.40, 8, celula, centro=(x, y))
        m.tubo(z, z + 0.42, 0.40, 0.06, 8, celula, tampa=True, centro=(x, y))
        m.caixa((x, y, z - 1.2), (0.02, 0.02, 1.6), CHANTILLY)

    # lustre torto
    m.caixa((0, 3.6, 6.2), (0.05, 0.05, 1.6), OURO)
    m.tubo(5.2, 5.45, 1.0, 0.5, 10, OURO, tampa=True, centro=(0, 3.6))
    for i in range(8):
        a = 2 * math.pi * i / 8
        m.caixa((0.95 * math.cos(a), 3.6 + 0.95 * math.sin(a), 5.55), (0.10, 0.10, 0.34), CHANTILLY)
        m.caixa((0.95 * math.cos(a), 3.6 + 0.95 * math.sin(a), 5.80), (0.12, 0.12, 0.16), OURO)


def barao(m):
    """Deitado de costas, cabeça à esquerda de quem olha, pés para cima à direita."""
    y = -0.4
    m.caixa((-0.1, y, 0.55), (2.1, 1.45, 1.05), TERNO, topo_escala=0.82)  # barrigão
    # peito branco, gravata e botões
    m.face([(-0.95, y - 0.56, 1.085), (0.55, y - 0.56, 1.085), (0.55, y + 0.56, 1.085),
            (-0.95, y + 0.56, 1.085)], CHANTILLY)
    for dy in (-0.2, 0.2):
        m.caixa((-0.82, y + dy, 1.14), (0.24, 0.30, 0.10), CEREJA)
    m.caixa((-0.82, y, 1.15), (0.14, 0.12, 0.12), CEREJA)
    for x in (-0.4, 0.0, 0.4):
        m.caixa((x, y, 1.12), (0.13, 0.13, 0.08), SAPATO)
    for dy, abre in ((-0.38, -0.25), (0.38, 0.25)):
        m.caixa((1.45, y + dy + abre * 0.4, 0.34), (1.1, 0.46, 0.44), TERNO)
        m.caixa((2.15, y + dy + abre, 0.55), (0.34, 0.44, 0.92), SAPATO)  # sola para cima
    for dy in (-1.1, 1.1):  # braços abertos
        m.caixa((-0.55, y + dy, 0.22), (0.46, 0.95, 0.30), TERNO)
        m.caixa((-0.55, y + dy * 1.6, 0.20), (0.36, 0.36, 0.22), PELE_C)

    hx = -1.75
    m.caixa((hx, y, 0.45), (0.95, 0.90, 0.70), PELE_C)
    m.caixa((hx - 0.55, y, 0.42), (0.22, 1.00, 0.66), CABELO)

    # a torta, levemente torta, cobrindo o rosto
    m.tubo(0.80, 1.00, 0.68, 0.80, 12, FORMA, fundo=True, centro=(hx, y))
    m.tubo(1.00, 1.12, 0.82, 0.78, 12, MASSA, centro=(hx, y))
    m.tubo(1.12, 1.34, 0.76, 0.46, 12, CHANTILLY, centro=(hx, y))
    m.tubo(1.34, 1.52, 0.46, 0.10, 12, CHANTILLY, tampa=True, centro=(hx, y))
    m.caixa((hx + 0.05, y - 0.05, 1.62), (0.22, 0.22, 0.20), CEREJA)

    # respingos, monóculo e taça caída
    for x, dy, r in ((-3.0, -0.6, 0.28), (-2.6, 1.0, 0.18), (-0.9, -1.5, 0.22),
                     (-3.3, 0.5, 0.14), (0.2, 1.2, 0.12), (-2.3, -1.4, 0.34)):
        disco(m, (x, y + dy, 0.05), r, CHANTILLY, 8)
    disco(m, (-0.6, -2.0, 0.07), 0.22, OURO)
    disco(m, (-0.6, -2.0, 0.09), 0.15, FORMA)
    m.caixa((1.0, -1.9, 0.10), (0.55, 0.20, 0.18), FORMA, topo_escala=0.7)
    disco(m, (1.55, -1.85, 0.05), 0.30, BALAO_A)  # ponche derramado




def main():
    c.limpar_cena()
    m = c.Malha(c.material("cena", atlas()))
    salao(m)
    barao(m)
    m.objeto("Cena")
    total = c.triangulos()
    if total > 3000:
        raise SystemExit(f"triângulos demais: {total}")
    c.exportar("cena_do_crime")
    c.previa("cena_do_crime", (0, 0, 1.6), 12.0, 640, 480)
    print(f"OK cena: {total} triângulos")


main()
