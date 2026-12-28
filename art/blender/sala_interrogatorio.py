"""Sala de interrogatório: festa cafona dos anos 70. Uma textura de 128x128.
Uso: blender -b -P art/blender/sala_interrogatorio.py"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
import comum as c

MOSTARDA, VINHO, ABACATE = (190, 140, 40), (108, 30, 46), (104, 122, 56)
CREME, MADEIRA, ESCURO = (240, 232, 214), (112, 68, 40), (44, 30, 28)

PAREDE, LAMBRIL, PISO, TAMPO, PE, ESTOFADO, METAL, LUZ, PORTA, QUADRO = range(10)


def atlas():
    t = c.Tela(128, 128, ESCURO)

    def pintar(i, cor):
        x, y = (i % 4) * 32, (i // 4) * 32
        t.ret(x, y, 32, 32, cor)
        return x, y

    x, y = pintar(PAREDE, MOSTARDA)
    for i in range(0, 32, 8):
        t.ret(x + i, y, 3, 32, (170, 122, 34))
        t.elipse(x + i + 5, y + (i % 16) + 6, 2, 2, (214, 168, 60))
    x, y = pintar(LAMBRIL, VINHO)
    t.ret(x, y, 32, 3, CREME)
    for i in range(0, 32, 16):
        t.ret(x + i + 3, y + 8, 10, 20, (88, 22, 36))
    x, y = pintar(PISO, ABACATE)
    t.ret(x, y, 16, 16, (84, 100, 44))
    t.ret(x + 16, y + 16, 16, 16, (84, 100, 44))
    x, y = pintar(TAMPO, MADEIRA)
    for j in (6, 15, 24):
        t.linha(x, y + j, x + 31, y + j + 2, (92, 54, 30))
    pintar(PE, ESCURO)
    x, y = pintar(ESTOFADO, (150, 64, 30))
    for i in range(4, 32, 10):
        for j in range(4, 32, 10):
            t.elipse(x + i, y + j, 1, 1, ESCURO)
    pintar(METAL, (120, 120, 116))
    pintar(LUZ, (255, 244, 190))
    x, y = pintar(PORTA, MADEIRA)
    t.ret(x + 5, y + 3, 22, 11, (92, 54, 30))
    t.ret(x + 5, y + 18, 22, 11, (92, 54, 30))
    t.elipse(x + 25, y + 16, 2, 2, (214, 168, 60))
    x, y = pintar(QUADRO, (214, 168, 60))
    t.ret(x + 3, y + 3, 26, 26, CREME)
    t.elipse(x + 16, y + 20, 10, 6, MADEIRA)  # uma torta emoldurada
    t.elipse(x + 16, y + 14, 8, 5, (255, 253, 246))
    t.elipse(x + 16, y + 8, 2, 2, VINHO)
    return t.imagem("sala")


def paredes(m, meia, fundo, frente):
    """Só a face de dentro: por fora a parede não aparece, e a vista pode girar."""
    def trecho(a, b):
        (ax, ay), (bx, by) = a, b
        for i in range(6):
            x0, y0 = ax + (bx - ax) * i / 6, ay + (by - ay) * i / 6
            x1, y1 = ax + (bx - ax) * (i + 1) / 6, ay + (by - ay) * (i + 1) / 6
            for z0, z1, celula in ((0, 1.5, LAMBRIL), (1.5, 3.5, PAREDE), (3.5, 5.5, PAREDE)):
                m.face([(x0, y0, z0), (x1, y1, z0), (x1, y1, z1), (x0, y0, z1)], celula)

    cantos = [(-meia, frente), (-meia, fundo), (meia, fundo), (meia, frente)]
    for i in range(4):
        trecho(cantos[i], cantos[(i + 1) % 4])


def modelo():
    mat = c.material("sala", atlas())
    meia, fundo, frente = 6.0, 4.0, -6.0
    m = c.Malha(mat)

    for i in range(8):
        for j in range(8):
            x0, x1 = -meia + i * 1.5, -meia + (i + 1) * 1.5
            y0, y1 = frente + j * 1.25, frente + (j + 1) * 1.25
            m.face([(x0, y0, 0), (x1, y0, 0), (x1, y1, 0), (x0, y1, 0)], PISO)
    paredes(m, meia, fundo, frente)

    # porta e quadro na parede do fundo
    for x, z0, z1, largura, celula in ((-3.6, 0, 3.4, 1.6, PORTA), (2.9, 2.3, 3.7, 1.4, QUADRO)):
        m.face([(x - largura / 2, fundo - 0.02, z0), (x + largura / 2, fundo - 0.02, z0),
                (x + largura / 2, fundo - 0.02, z1), (x - largura / 2, fundo - 0.02, z1)], celula)

    # cadeira do suspeito
    m.caixa((0, 0.05, 0.74), (1.30, 1.00, 0.12), ESTOFADO)
    m.caixa((0, 0.56, 1.45), (1.20, 0.14, 1.30), ESTOFADO)
    for x in (-0.55, 0.55):
        for y in (-0.35, 0.45):
            m.caixa((x, y, 0.34), (0.10, 0.10, 0.68), METAL)

    # mesa na frente do suspeito
    m.caixa((0, -1.55, 1.14), (3.20, 1.20, 0.12), TAMPO)
    for x in (-1.48, 1.48):
        for y in (-2.02, -1.08):
            m.caixa((x, y, 0.54), (0.12, 0.12, 1.08), PE)

    # luminária sobre a mesa
    m.caixa((0, -0.4, 5.25), (0.04, 0.04, 0.60), PE)
    m.tubo(4.65, 4.95, 0.55, 0.18, 8, METAL, tampa=True)
    m.tubo(4.62, 4.65, 0.30, 0.30, 8, LUZ, fundo=True)
    m.objeto("Sala")


def main():
    c.limpar_cena()
    modelo()
    total = c.triangulos()
    if total > 1000:
        raise SystemExit(f"triângulos demais: {total}")
    c.exportar("sala_interrogatorio")
    c.previa("sala_interrogatorio", (0, 0, 2.2), 9.0, 640, 480)
    print(f"OK sala: {total} triângulos")


main()
