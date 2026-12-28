"""As fotos das pistas, uma por prova, em assets/provas/<id>.png (ART-16).
Uso: blender -b -P art/blender/provas.py"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True

import bpy
from mathutils import Vector

import comum as c

CORES = [(246, 242, 228), (204, 40, 44), (236, 186, 160), (122, 80, 46), (48, 34, 34),
         (198, 204, 212), (214, 160, 36), (112, 130, 52), (150, 190, 230), (108, 30, 46),
         (255, 253, 250), (168, 24, 72), (120, 120, 116), (222, 208, 180), (90, 60, 140)]
(CREME, VERMELHO, PELE, MADEIRA, ESCURO, PRATA, MOSTARDA, ABACATE, GELO, VINHO,
 BRANCO, BATOM, METAL, PAPELAO, ROXO) = range(15)


def atlas():
    t = c.Tela(128, 128, CORES[0])
    for i, cor in enumerate(CORES):
        t.ret((i % 4) * 32, (i // 4) * 32, 32, 32, cor)
    return t.imagem("provas")


def texto(m, x, y, z, largura, linhas, celula=ESCURO, passo=0.16):
    """Rabiscos deitados, imitando escrita."""
    for i in range(linhas):
        curto = 0.75 if i % 2 else 1.0
        m.caixa((x - largura * (1 - curto) / 2, y - i * passo, z),
                (largura * curto, 0.05, 0.02), celula)


def torta_gelada(m):
    m.tubo(0.0, 0.14, 0.95, 1.10, 10, METAL, tampa=True)
    m.tubo(0.14, 0.45, 1.00, 0.92, 10, PAPELAO, tampa=True)
    m.tubo(0.45, 0.72, 0.90, 0.55, 10, BRANCO, tampa=True)
    for dx, dy in ((0.0, 0.0), (0.45, -0.3), (-0.5, -0.1), (0.1, 0.45)):
        m.caixa((dx, dy, 0.80), (0.26, 0.26, 0.26), GELO)
    m.tubo(0.92, 1.12, 0.12, 0.10, 6, VERMELHO, tampa=True)


def laudo_galo(m):
    m.caixa((0, 0, 0.03), (1.80, 2.30, 0.06), BRANCO)
    texto(m, 0, 0.90, 0.08, 1.30, 3)
    m.tubo(0.06, 0.34, 0.45, 0.14, 8, PELE, tampa=True, centro=(-0.1, -0.15))  # o galo
    m.tubo(0.34, 0.42, 0.14, 0.06, 8, VERMELHO, tampa=True, centro=(-0.1, -0.15))
    texto(m, 0, -0.78, 0.08, 1.30, 2)
    m.tubo(0.07, 0.10, 0.22, 0.22, 8, VERMELHO, tampa=True, centro=(0.55, -0.55))  # carimbo


def bigode_batom(m):
    for lado in (-1, 1):
        m.caixa((0.35 * lado, 0, 0.14), (0.70, 0.40, 0.24), MADEIRA)
        m.caixa((0.85 * lado, 0.12, 0.14), (0.45, 0.30, 0.20), MADEIRA, topo_escala=0.7)
        m.caixa((1.14 * lado, 0.34, 0.14), (0.20, 0.30, 0.16), MADEIRA)
    for x, y in ((0.30, -0.04), (0.46, 0.04), (0.60, -0.06)):  # o beijo
        m.caixa((x, y, 0.28), (0.20, 0.16, 0.04), BATOM)


def garfo_prata(m):
    for x, y, giro in ((-0.75, -0.55, 0.5), (0.0, 0.05, 0.2), (0.75, 0.6, -0.1)):
        def p(u, v, largo, alto):
            cg, sg = math.cos(giro), math.sin(giro)
            pontos = [(u - largo / 2, v - alto / 2), (u + largo / 2, v - alto / 2),
                      (u + largo / 2, v + alto / 2), (u - largo / 2, v + alto / 2)]
            m.face([(x + a * cg - b * sg, y + a * sg + b * cg, 0.08) for a, b in pontos], PRATA)
        p(0, -0.30, 0.14, 0.70)
        p(0, 0.10, 0.44, 0.14)
        for u in (-0.16, 0.0, 0.16):
            p(u, 0.34, 0.09, 0.36)
    m.caixa((0.78, 0.98, 0.10), (0.22, 0.14, 0.03), BRANCO)  # tinta de palhaço


def ketchup_monogramado(m):
    m.tubo(0.0, 1.30, 0.55, 0.55, 8, VERMELHO, tampa=True)
    m.tubo(1.30, 1.60, 0.55, 0.22, 8, VERMELHO)
    m.tubo(1.60, 1.90, 0.24, 0.24, 8, BRANCO, tampa=True)
    m.caixa((0, -0.55, 0.68), (0.66, 0.08, 0.62), CREME)
    for x, z, l, a in ((-0.13, 0.68, 0.09, 0.40), (0.02, 0.84, 0.22, 0.08),
                       (0.02, 0.68, 0.22, 0.08), (0.02, 0.52, 0.22, 0.08), (0.14, 0.76, 0.07, 0.12),
                       (0.14, 0.60, 0.07, 0.12)):  # o monograma
        m.caixa((x, -0.61, z), (l, 0.03, a), MOSTARDA)


def etiqueta_freezer(m):
    m.caixa((0, 0, 0.04), (2.10, 1.30, 0.08), PAPELAO)
    m.tubo(0.08, 0.10, 0.14, 0.14, 8, ESCURO, tampa=True, centro=(-0.82, 0.0))  # furo
    m.caixa((-1.25, 0.20, 0.06), (0.70, 0.05, 0.03), BRANCO)  # barbante
    texto(m, 0.20, 0.40, 0.10, 1.35, 4, passo=0.24)
    for x, y in ((0.78, -0.45), (0.90, 0.50), (-0.35, -0.52)):
        m.caixa((x, y, 0.14), (0.20, 0.20, 0.10), GELO)


def luva_chantilly(m):
    m.caixa((0, -0.85, 0.20), (1.10, 0.50, 0.36), MOSTARDA)  # punho
    m.caixa((0, -0.20, 0.18), (0.94, 0.85, 0.32), ABACATE)
    m.tubo(0.02, 0.34, 0.52, 0.48, 8, ABACATE, tampa=True, centro=(0, 0.35))
    m.caixa((0.66, -0.05, 0.18), (0.34, 0.62, 0.28), ABACATE, topo_escala=0.85)  # polegar
    for x, y, r in ((-0.15, 0.55, 0.30), (0.18, 0.30, 0.22), (-0.30, 0.15, 0.16)):
        m.tubo(0.34, 0.58, r, r * 0.3, 7, BRANCO, tampa=True, centro=(x, y))
    texto(m, 0, -0.85, 0.40, 0.66, 1)  # bordado


def caderno_chef(m):
    m.caixa((0, 0, 0.05), (2.30, 1.60, 0.10), VINHO)
    for lado in (-1, 1):
        m.caixa((0.53 * lado, 0, 0.14), (1.00, 1.44, 0.08), CREME)
        texto(m, 0.53 * lado, 0.50, 0.19, 0.78, 5, passo=0.22)
    m.caixa((0.02, 0, 0.19), (0.07, 1.50, 0.02), ESCURO)
    m.tubo(0.19, 0.21, 0.20, 0.20, 7, VERMELHO, tampa=True, centro=(0.70, -0.45))  # ketchup


def fotografar(nome, desenhar):
    c.limpar_cena()
    m = c.Malha(c.material("provas", atlas()))
    desenhar(m)
    m.objeto("Prova")
    c.exportar("prova_" + nome)  # o mesmo objeto gira no jogo (UI-11)
    # Enquadra pelo que foi desenhado.
    minimo = Vector([min(v[i] for v in m.verts) for i in range(3)])
    maximo = Vector([max(v[i] for v in m.verts) for i in range(3)])
    alvo = (minimo + maximo) / 2
    cena = bpy.context.scene
    camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = max(maximo - minimo) * 1.18
    direcao = Vector((-0.15, -0.75, 0.9)).normalized()
    camera.location = alvo + direcao * 10
    camera.rotation_euler = (-direcao).to_track_quat("-Z", "Y").to_euler()
    cena.collection.objects.link(camera)
    cena.camera = camera
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.display.shading.light = "STUDIO"
    cena.display.shading.color_type = "TEXTURE"
    cena.display.shading.show_object_outline = True
    cena.display.render_aa = "OFF"
    cena.world = bpy.data.worlds.new("mundo")
    cena.world.color = (0.05, 0.035, 0.05)  # feltro escuro
    cena.view_settings.view_transform = "Standard"
    cena.view_settings.exposure = 0.7
    cena.render.resolution_x = cena.render.resolution_y = 96
    destino = c.RAIZ / "assets/provas" / f"{nome}.png"
    destino.parent.mkdir(parents=True, exist_ok=True)
    cena.render.filepath = str(destino)
    bpy.ops.render.render(write_still=True)
    print("OK", nome)


for desenho in (torta_gelada, laudo_galo, bigode_batom, garfo_prata, ketchup_monogramado,
                etiqueta_freezer, luva_chantilly, caderno_chef):
    fotografar(desenho.__name__, desenho)
