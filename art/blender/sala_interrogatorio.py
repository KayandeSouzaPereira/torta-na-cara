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
LUAR, CORTICA, PAPEL, CASACO, FITA, CAFE = range(10, 16)


def atlas():
    t = c.Tela(128, 128, ESCURO)

    def pintar(i, cor):
        x, y = (i % 4) * 32, (i // 4) * 32
        t.ret(x, y, 32, 32, cor)
        return x, y

    x, y = pintar(PAREDE, MOSTARDA)
    x, y = pintar(LAMBRIL, VINHO)
    t.ret(x, y, 32, 3, CREME)
    x, y = pintar(PISO, ABACATE)
    t.ret(x, y, 16, 16, (92, 108, 48))
    t.ret(x + 16, y + 16, 16, 16, (92, 108, 48))
    x, y = pintar(TAMPO, MADEIRA)
    pintar(PE, ESCURO)
    x, y = pintar(ESTOFADO, (150, 64, 30))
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
    pintar(LUAR, (112, 140, 190))
    x, y = pintar(CORTICA, (150, 108, 64))
    for i in range(3, 32, 7):
        t.elipse(x + i, y + (i * 5) % 29, 1, 1, (116, 80, 46))
    x, y = pintar(PAPEL, CREME)
    for j in range(7, 28, 6):
        t.ret(x + 5, y + j, 22, 2, (120, 112, 104))
    pintar(CASACO, (134, 112, 78))
    x, y = pintar(FITA, (156, 28, 36))
    pintar(CAFE, (60, 34, 22))
    return t.imagem("sala")


def na_parede(m, x, z0, z1, largura, celula, y=3.98):
    """Retângulo chapado colado à parede do fundo."""
    a, b = x - largura / 2, x + largura / 2
    m.face([(a, y, z0), (b, y, z0), (b, y, z1), (a, y, z1)], celula)


def escritorio(m, brilho):
    """Delegacia à noite: janela com persiana, mural, arquivo, cabide e a mesa do inspetor."""
    # janela: o luar entra pelas frestas
    m.caixa((-1.9, 3.95, 3.05), (1.90, 0.08, 1.90), PE)
    for i in range(7):
        z = 2.24 + 0.245 * i
        na_parede(brilho, -1.9, z, z + 0.12, 1.66, LUAR, 3.89)
    m.caixa((-1.22, 3.86, 2.75), (0.03, 0.03, 1.10), METAL)  # cordão
    for z in (0.35, 1.55):  # aquecedor embaixo dela
        m.caixa((-1.9, 3.86, z), (1.50, 0.16, 0.10), METAL)
    for i in range(4):
        m.caixa((-2.41 + 0.34 * i, 3.86, 0.95), (0.20, 0.14, 1.20), METAL)

    # riscas de luz da persiana atravessando a parede do outro lado
    for i in range(5):
        z = 1.75 + 0.42 * i
        brilho.face([(3.3, 3.99, z), (4.9, 3.99, z + 0.55), (4.9, 3.99, z + 0.66),
                     (3.3, 3.99, z + 0.11)], LUAR)

    # mural do caso, com fotos, papéis e barbante vermelho
    m.caixa((1.25, 3.95, 2.75), (1.50, 0.08, 1.20), CORTICA)
    for x, z, l, a in ((0.8, 3.02, 0.34, 0.40), (1.62, 3.10, 0.42, 0.30),
                       (1.05, 2.45, 0.46, 0.34), (1.72, 2.52, 0.28, 0.38)):
        na_parede(m, x, z - a / 2, z + a / 2, l, PAPEL, 3.89)
    for (x0, z0), (x1, z1) in (((0.8, 3.2), (1.62, 3.23)), ((1.62, 3.23), (1.05, 2.6)),
                               ((1.05, 2.6), (1.72, 2.7))):
        m.face([(x0, 3.88, z0), (x1, 3.88, z1), (x1, 3.88, z1 + 0.035), (x0, 3.88, z0 + 0.035)], FITA)

    # relógio de parede
    m.caixa((0.15, 3.94, 3.70), (0.66, 0.08, 0.66), PE)
    na_parede(m, 0.15, 3.43, 3.97, 0.54, PAPEL, 3.89)
    m.caixa((0.15, 3.87, 3.80), (0.04, 0.02, 0.22), PE)
    m.caixa((0.07, 3.87, 3.70), (0.18, 0.02, 0.04), PE)

    # arquivo de aço com caixas em cima
    m.caixa((2.55, 3.55, 0.85), (0.90, 0.80, 1.70), METAL)
    for z in (0.45, 0.95, 1.45):
        m.caixa((2.55, 3.12, z), (0.74, 0.04, 0.40), METAL)
        m.caixa((2.55, 3.08, z + 0.08), (0.24, 0.04, 0.06), PE)
    m.caixa((2.45, 3.55, 1.86), (0.66, 0.50, 0.32), CORTICA)

    # cabide com o sobretudo e o chapéu do inspetor
    m.caixa((-4.95, 3.3, 1.55), (0.12, 0.12, 3.10), PE)
    m.caixa((-4.95, 3.3, 0.06), (0.80, 0.60, 0.12), PE)
    m.caixa((-4.85, 3.1, 1.85), (0.80, 0.34, 1.60), CASACO, topo_escala=0.6)
    m.tubo(3.05, 3.11, 0.44, 0.44, 8, CASACO, tampa=True, fundo=True, centro=(-4.95, 3.3))
    m.tubo(3.11, 3.40, 0.27, 0.20, 8, CASACO, tampa=True, centro=(-4.95, 3.3))

    # rodapé, friso e interruptor
    for z, altura in ((0.10, 0.20), (1.52, 0.08), (4.55, 0.14)):
        m.caixa((0, 3.96, z), (11.9, 0.08, altura), PE)
    m.caixa((-2.95, 3.95, 1.95), (0.18, 0.06, 0.26), PAPEL)
    m.caixa((-2.95, 3.91, 1.97), (0.05, 0.04, 0.09), PE)
    # cano que desce pelo canto, com abraçadeiras
    m.tubo(0.2, 5.2, 0.09, 0.09, 6, METAL, centro=(3.45, 3.85))
    for z in (1.0, 2.6, 4.2):
        m.caixa((3.45, 3.88, z), (0.30, 0.18, 0.08), PE)
    # tapete sob a mesa
    m.caixa((0, -0.8, 0.02), (5.0, 3.4, 0.04), FITA)
    m.caixa((0, -0.8, 0.03), (4.5, 2.9, 0.04), CASACO)
    # correntes da luminária
    for i in range(7):
        m.caixa((0, -0.4, 5.0 + 0.11 * i), (0.09 if i % 2 else 0.04, 0.04 if i % 2 else 0.09, 0.08), METAL)
    # botões e gola do sobretudo
    for z in (1.45, 1.75, 2.05):
        m.caixa((-4.85, 2.90, z), (0.09, 0.05, 0.09), PE)
    for x in (-5.02, -4.68):
        m.caixa((x, 2.92, 2.42), (0.20, 0.06, 0.34), CORTICA)
    # livros sobre o arquivo
    for i, (cel, largo) in enumerate(((FITA, 0.52), (PE, 0.44), (PAPEL, 0.48))):
        m.caixa((2.82 - 0.02 * i, 3.40, 1.74 + 0.09 * i), (largo * 0.6, 0.46, 0.085), cel)

    # telefone preto na ponta da mesa
    m.caixa((-0.62, -1.20, 1.28), (0.44, 0.34, 0.16), PE)
    m.tubo(1.36, 1.38, 0.10, 0.10, 8, PAPEL, tampa=True, centro=(-0.62, -1.24))
    for x in (-0.83, -0.41):
        m.caixa((x, -1.14, 1.45), (0.14, 0.16, 0.12), PE)
    m.caixa((-0.62, -1.14, 1.50), (0.40, 0.09, 0.07), PE)
    # lápis e fotos espalhadas
    m.caixa((0.95, -1.95, 1.22), (0.40, 0.04, 0.04), LUZ)
    for x, y in ((0.20, -1.95), (0.36, -1.88)):
        m.caixa((x, y, 1.215), (0.22, 0.28, 0.02), PAPEL)

    # sobre a mesa: gravador, café, pasta do caso e cinzeiro
    m.caixa((-1.12, -1.45, 1.33), (0.66, 0.44, 0.26), PE)
    for x in (-1.28, -0.96):
        m.tubo(1.46, 1.49, 0.13, 0.13, 8, METAL, tampa=True, centro=(x, -1.45))
    m.caixa((-0.92, -1.69, 1.36), (0.08, 0.05, 0.08), FITA)
    m.tubo(1.20, 1.46, 0.10, 0.12, 8, PAPEL, centro=(1.20, -1.40))
    m.tubo(1.42, 1.43, 0.11, 0.11, 8, CAFE, tampa=True, centro=(1.20, -1.40))
    m.caixa((0.55, -1.75, 1.22), (0.62, 0.46, 0.04), CASACO)
    m.caixa((0.52, -1.74, 1.25), (0.48, 0.38, 0.02), PAPEL)
    m.tubo(1.20, 1.28, 0.17, 0.20, 8, METAL, tampa=True, centro=(-0.35, -1.85))
    m.caixa((-0.28, -1.85, 1.30), (0.20, 0.05, 0.04), PAPEL)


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


def separar_fundo(m):
    """Tira de `m` o que fica junto à parede do fundo, menos o chão. O jogo esconde
    isso quando a câmera passa para trás dela (ART-11)."""
    fundo = c.Malha(m.mat)
    fundo.verts = list(m.verts)
    ficam = []
    for face, uv, suave in zip(m.faces, m.uvs, m.suaves):
        pontos = [m.verts[i] for i in face]
        junto = all(v.y > 2.6 for v in pontos) and any(v.z > 0.1 for v in pontos)
        if junto:
            fundo.faces.append(face)
            fundo.uvs.append(uv)
            fundo.suaves.append(suave)
        else:
            ficam.append((face, uv, suave))
    m.faces, m.uvs, m.suaves = (list(x) for x in zip(*ficam))
    return fundo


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
    # O que brilha sozinho leva o material "brilho".
    brilho = c.Malha(c.material("brilho", mat.node_tree.nodes.active.image))
    brilho.tubo(4.62, 4.65, 0.30, 0.30, 8, LUZ, fundo=True)
    escritorio(m, brilho)
    separar_fundo(m).objeto("Fundo")
    separar_fundo(brilho).objeto("FundoBrilho")
    m.objeto("Sala")
    brilho.objeto("Brilho")


def main():
    c.limpar_cena()
    modelo()
    total = c.triangulos()
    if total > 12000:
        raise SystemExit(f"triângulos demais: {total}")
    c.exportar("sala_interrogatorio")
    c.previa("sala_interrogatorio", (0, 0, 2.2), 9.0, 640, 480)
    print(f"OK sala: {total} triângulos")


main()
