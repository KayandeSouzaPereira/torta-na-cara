"""Desenhos em pixel dos billboards do cenário (ART-22). Determinístico.
Uso: blender -b -P art/blender/sprites.py"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
import bpy

import comum as c

TRACO = (30, 20, 26)
VERMELHO, VINHO, CREME = (196, 34, 48), (108, 30, 46), (255, 250, 236)
OURO, VERDE, VERDE_CLARO = (232, 190, 72), (78, 110, 52), (130, 158, 66)
PELE, MADEIRA, AZUL = (226, 164, 128), (112, 68, 40), (112, 146, 214)


class Desenho(c.Tela):
    """Tela de fundo transparente (None), com um traço escuro em volta de tudo."""

    def __init__(self, largura, altura, quadros=1):
        super().__init__(largura * quadros, altura, None)
        self.lado = largura

    def contornar(self):
        borda = [(x, y) for y in range(self.a) for x in range(self.l)
                 if self.px[y][x] is None and any(
                     0 <= x + i < self.l and 0 <= y + j < self.a
                     and self.px[y + j][x + i] not in (None, TRACO)
                     for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
        for x, y in borda:
            self.px[y][x] = TRACO

    def salvar(self, nome):
        self.contornar()
        img = bpy.data.images.new(nome, self.l, self.a, alpha=True)
        plano = []
        for linha in reversed(self.px):
            for cor in linha:
                plano += [0, 0, 0, 0] if cor is None else [v / 255 for v in cor] + [1.0]
        img.pixels = plano
        img.file_format = "PNG"
        destino = c.RAIZ / "assets/sprites" / f"{nome}.png"
        destino.parent.mkdir(parents=True, exist_ok=True)
        img.filepath_raw = str(destino)
        img.save()


def chama():
    t = Desenho(12, 18, 4)
    for q, (dx, alto) in enumerate(((0, 0), (1, 1), (0, 2), (-1, 1))):
        o = q * 12
        t.elipse(o + 6, 12, 3, 4, (240, 130, 40))
        t.linha(o + 5, 9, o + 5 + dx, 3 + alto, (240, 130, 40), 2)
        t.elipse(o + 6, 13, 1, 2, (255, 232, 120))
    t.salvar("chama")


def balao(nome, cor, brilho):
    t = Desenho(24, 56)
    t.elipse(12, 12, 9, 11, cor)
    t.elipse(8, 8, 2, 3, brilho)
    t.ret(11, 23, 3, 2, cor)
    for y in range(25, 55):
        t.ponto(12 + round(2 * math.sin(y * 0.3)), y, CREME)
    t.salvar(nome)


def palmeira():
    t = Desenho(48, 64)
    for x, y in ((3, 16), (8, 5), (24, 2), (40, 6), (45, 18), (5, 30), (43, 32)):
        t.linha(23, 30, x, y, VERDE, 3)
        t.linha(23, 30, (23 + x) // 2, (30 + y) // 2 - 4, VERDE_CLARO, 2)
    t.linha(23, 30, 23, 50, MADEIRA, 3)
    for j in range(13):
        t.ret(14 + j // 3, 50 + j, 21 - 2 * (j // 3), 1, VINHO)
    t.ret(13, 49, 23, 3, OURO)
    t.salvar("palmeira")


def convidado(nome, roupa, cabelo, chapeu):
    """Curioso de festa, de boca aberta."""
    t = Desenho(32, 64)
    t.ret(11, 46, 4, 16, TRACO)
    t.ret(18, 46, 4, 16, TRACO)
    for j in range(24):
        meia = 7 + j // 5
        t.ret(16 - meia, 25 + j, 2 * meia, 1, roupa)
    t.elipse(16, 16, 8, 9, PELE)
    t.elipse(16, 9, 9, 5, cabelo)
    for x in (13, 20):
        t.elipse(x, 15, 2, 2, CREME)
        t.ponto(x, 15, TRACO)
    t.elipse(16, 21, 2, 2, VINHO)
    for j in range(9):  # chapéu de festa
        t.ret(16 - j // 2, j - 1, 1 + 2 * (j // 2), 1, chapeu)
    t.linha(9, 30, 13, 22, roupa, 3)  # mão na boca
    t.elipse(14, 23, 2, 2, PELE)
    t.salvar(nome)


def fantasma():
    """A alma do Barão, de auréola: morte de desenho animado."""
    t = Desenho(32, 40, 2)
    alma = (214, 232, 248)
    for q in range(2):
        o = q * 32
        t.elipse(o + 16, 4, 8, 2, OURO)
        t.elipse(o + 16, 4, 5, 0, None)
        t.elipse(o + 16, 18, 10, 10, alma)
        t.ret(o + 6, 18, 21, 14, alma)
        for i in range(4):
            t.elipse(o + 9 + 5 * i, 32 + (i + q) % 2 * 3, 2, 3, alma)
        for x in (12, 20):
            t.linha(o + x - 2, 15, o + x + 1, 18, TRACO)
            t.linha(o + x + 1, 15, o + x - 2, 18, TRACO)
        t.linha(o + 9, 23, o + 15, 21, (140, 100, 70), 2)  # bigode
        t.linha(o + 17, 21, o + 23, 23, (140, 100, 70), 2)
    t.salvar("fantasma")


def flores():
    t = Desenho(24, 32)
    for x, y, cor in ((6, 9, VERMELHO), (17, 7, OURO), (12, 4, CREME), (11, 13, AZUL)):
        t.linha(12, 22, x, y, VERDE, 1)
        t.elipse(x, y, 3, 3, cor)
        t.ponto(x, y, OURO if cor != OURO else VINHO)
    for j in range(11):
        meia = 3 + int(3 * math.sin(math.pi * j / 11))
        t.ret(12 - meia, 20 + j, 2 * meia, 1, AZUL)
    t.salvar("flores")


def mosca():
    t = Desenho(9, 9, 2)
    for q in range(2):
        o = q * 9
        t.elipse(o + 4, 5, 2, 1, (40, 34, 40))
        for x in (2, 6):
            t.ret(o + x, 2 + q, 2, 2, (190, 210, 230))
    t.salvar("mosca")


def main():
    c.limpar_cena()
    chama()
    balao("balao_vermelho", VERMELHO, (240, 140, 140))
    balao("balao_ouro", OURO, (255, 236, 160))
    balao("balao_verde", VERDE_CLARO, (196, 214, 130))
    palmeira()
    convidado("convidada", (60, 100, 150), (232, 190, 72), VERMELHO)
    convidado("convidado", (104, 122, 56), (90, 60, 50), AZUL)
    fantasma()
    flores()
    mosca()
    print("OK sprites")


main()
