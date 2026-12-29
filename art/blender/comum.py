"""Ferramentas dos scripts de modelo (ART-08, ART-09). Tudo determinístico."""
import math
from pathlib import Path

import bpy
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
FPS = 30


def limpar_cena():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = FPS


class Tela:
    """Desenho em pixels, com a origem no canto de cima."""

    def __init__(self, largura, altura, cor=(0, 0, 0)):
        self.l, self.a = largura, altura
        self.px = [[cor] * largura for _ in range(altura)]

    def ponto(self, x, y, cor):
        if 0 <= x < self.l and 0 <= y < self.a:
            self.px[y][x] = cor

    def ret(self, x, y, l, a, cor):
        for j in range(y, y + a):
            for i in range(x, x + l):
                self.ponto(i, j, cor)

    def elipse(self, cx, cy, rx, ry, cor):
        for j in range(cy - ry, cy + ry + 1):
            for i in range(cx - rx, cx + rx + 1):
                if ((i - cx) / (rx + 0.3)) ** 2 + ((j - cy) / (ry + 0.3)) ** 2 <= 1:
                    self.ponto(i, j, cor)

    def linha(self, x0, y0, x1, y1, cor, espessura=1):
        passos = max(abs(x1 - x0), abs(y1 - y0), 1)
        for p in range(passos + 1):
            x = round(x0 + (x1 - x0) * p / passos)
            y = round(y0 + (y1 - y0) * p / passos)
            self.ret(x, y, espessura, espessura, cor)

    def imagem(self, nome):
        img = bpy.data.images.new(nome, self.l, self.a, alpha=False)
        plano = []
        for linha in reversed(self.px):  # o Blender começa por baixo
            for r, g, b in linha:
                plano += [r / 255, g / 255, b / 255, 1.0]
        img.pixels = plano
        img.file_format = "PNG"
        img.pack()
        return img


def salvar_previa(tela, nome, ampliacao):
    """Grava um desenho ampliado em art/previews/, para revisão (ART-09)."""
    grande = Tela(tela.l * ampliacao, tela.a * ampliacao)
    for y in range(grande.a):
        for x in range(grande.l):
            grande.px[y][x] = tela.px[y // ampliacao][x // ampliacao]
    img = grande.imagem(nome + "_previa")
    img.filepath_raw = str(RAIZ / "art/previews" / f"{nome}.png")
    img.save()
    bpy.data.images.remove(img)


def material(nome, imagem):
    mat = bpy.data.materials.new(nome)
    mat.use_nodes = True
    nos = mat.node_tree.nodes
    tex = nos.new("ShaderNodeTexImage")
    tex.image = imagem
    tex.interpolation = "Closest"
    bsdf = nos["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 1.0
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    nos.active = tex
    return mat


def raio_da_quina(meias):
    """Quanto uma caixa arredonda. As peças muito finas continuam vivas."""
    menor = min(meias)
    return 0.0 if menor < 0.035 else min(menor * 0.75, 0.24)


class Malha:
    """Junta caixas e tubos num único objeto, cada face numa célula do atlas."""

    def __init__(self, mat, celulas_por_lado=4, lado_atlas=128):
        self.mat = mat
        self.n = celulas_por_lado
        self.margem = 1.0 / lado_atlas
        self.verts, self.faces, self.uvs = [], [], []
        self.suaves = []  # quais faces têm sombreado contínuo

    def _uv(self, celula, u, v):
        col, lin = celula % self.n, celula // self.n
        t = 1.0 / self.n
        m = self.margem
        return (col * t + m + u * (t - 2 * m), 1.0 - (lin + 1) * t + m + v * (t - 2 * m))

    def _ponto(self, p, soldados):
        """Vértice; com `soldados`, faces vizinhas dividem o mesmo."""
        chave = tuple(round(v, 5) for v in p)
        if soldados is not None and chave in soldados:
            return soldados[chave]
        self.verts.append(Vector(p))
        if soldados is not None:
            soldados[chave] = len(self.verts) - 1
        return len(self.verts) - 1

    def face(self, pontos, celula, uv=None, soldados=None):
        self.faces.append([self._ponto(p, soldados) for p in pontos])
        self.suaves.append(soldados is not None)
        if uv is None:
            n = len(pontos)
            if n == 4:
                uv = [(0, 0), (1, 0), (1, 1), (0, 1)]
            else:
                uv = [(0.5 + 0.5 * math.cos(2 * math.pi * i / n),
                       0.5 + 0.5 * math.sin(2 * math.pi * i / n)) for i in range(n)]
        self.uvs.append([self._uv(celula, u, v) for u, v in uv])

    def caixa(self, centro, tamanho, celula, frente=None, topo_escala=1.0):
        """Caixa de cantos arredondados. A frente é o lado -Y, que vira a face voltada
        para a câmera no jogo. As peças grandes ganham um passo a mais na quina."""
        meias = [t / 2 for t in tamanho]
        menor = min(meias)
        raio = raio_da_quina(meias)
        frente = celula if frente is None else frente

        def amostras(h):
            """(posição na malha, coordenada de textura de 0 a 1)"""
            if raio == 0.0:
                pos = [-h, h]
            elif menor >= 0.2:
                pos = [-h, -h + raio * 0.42, -h + raio, h - raio, h - raio * 0.42, h]
            else:
                pos = [-h, -h + raio, h - raio, h]
            return [(v, (v + h) / (2 * h)) for v in pos]

        def arredondar(p):
            if raio == 0.0:
                q = list(p)
            else:
                dentro = [max(-(h - raio), min(h - raio, v)) for v, h in zip(p, meias)]
                fora = Vector([v - d for v, d in zip(p, dentro)])
                q = [d + f for d, f in zip(dentro, fora.normalized() * raio)]
            escala = 1.0 + (topo_escala - 1.0) * (q[2] + meias[2]) / (2 * meias[2])
            return (centro[0] + q[0] * escala, centro[1] + q[1] * escala, centro[2] + q[2])

        soldados = {}
        # (eixo fixo, lado, eixo u, sentido de u, eixo v, sentido de v, célula)
        for fixo, lado, eu, su, ev, sv, cel in (
                (1, -1, 0, 1, 2, 1, frente), (0, 1, 1, 1, 2, 1, celula),
                (1, 1, 0, -1, 2, 1, celula), (0, -1, 1, -1, 2, 1, celula),
                (2, 1, 0, 1, 1, 1, celula), (2, -1, 0, 1, 1, -1, celula)):
            # O sentido de u e v decide para que lado a face olha: não reordenar.
            us = [(v * su, u) for v, u in amostras(meias[eu])]
            vs = [(v * sv, u) for v, u in amostras(meias[ev])]

            def ponto(a, b):
                p = [0.0, 0.0, 0.0]
                p[fixo], p[eu], p[ev] = lado * meias[fixo], a, b
                return arredondar(p)

            for (a0, u0), (a1, u1) in zip(us, us[1:]):
                for (b0, v0), (b1, v1) in zip(vs, vs[1:]):
                    self.face([ponto(a0, b0), ponto(a1, b0), ponto(a1, b1), ponto(a0, b1)],
                              cel, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)],
                              soldados if raio else None)

    def tubo(self, z0, z1, r0, r1, lados, celula, tampa=False, fundo=False, centro=(0, 0)):
        cx, cy = centro
        if lados >= 6:
            lados *= 2

        def anel(r, z):
            return [(cx + r * math.cos(2 * math.pi * i / lados),
                     cy + r * math.sin(2 * math.pi * i / lados), z) for i in range(lados)]
        a, b = anel(r0, z0), anel(r1, z1)
        soldados = {}
        for i in range(lados):
            j = (i + 1) % lados
            pontos = [a[i], a[j], b[j], b[i]]
            # um cone que fecha em ponta vira triângulos
            if r1 == 0.0:
                pontos = [a[i], a[j], b[i]]
                self.face(pontos, celula, [(0, 0), (1, 0), (0.5, 1)], soldados)
            elif r0 == 0.0:
                self.face([a[i], b[j], b[i]], celula, [(0.5, 0), (1, 1), (0, 1)], soldados)
            else:
                self.face(pontos, celula, soldados=soldados)
        if tampa and r1 > 0.0:
            self.face(b, celula)
        if fundo and r0 > 0.0:
            self.face(list(reversed(a)), celula)

    def esfera(self, centro, raio, celula, lados=8, aneis=4, eixos=None):
        """Bola de poucos lados; `raio` pode ser (x, y, z). Posta no ponto em torno do
        qual uma peça gira, tapa a fresta em qualquer pose (ART-21)."""
        r = (raio,) * 3 if isinstance(raio, (int, float)) else raio
        c = Vector(centro)
        ex, ey, ez = eixos or (Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1)))

        def ponto(i, j):
            a, b = 2 * math.pi * (i % lados) / lados, math.pi * (j / aneis - 0.5)
            raso = 0.0 if j in (0, aneis) else math.cos(b)
            return tuple(c + ex * (r[0] * raso * math.cos(a)) + ey * (r[1] * raso * math.sin(a))
                         + ez * (r[2] * math.sin(b)))
        soldados = {}
        for j in range(aneis):
            for i in range(lados):
                cantos = [ponto(i, j), ponto(i + 1, j), ponto(i + 1, j + 1), ponto(i, j + 1)]
                if j == 0:
                    cantos = [cantos[0], cantos[2], cantos[3]]
                elif j == aneis - 1:
                    cantos = cantos[:3]
                self.face(cantos, celula, soldados=soldados)

    def osso(self, a, b, r0, r1, celula, lados=8):
        """Tubo entre dois pontos quaisquer, com as pontas tampadas."""
        a, b = Vector(a), Vector(b)
        eixo = (b - a).normalized()
        u = eixo.orthogonal().normalized()
        v = eixo.cross(u)

        def anel(centro, raio):
            return [tuple(centro + (u * math.cos(2 * math.pi * i / lados)
                                    + v * math.sin(2 * math.pi * i / lados)) * raio)
                    for i in range(lados)]
        de, ate = anel(a, r0), anel(b, r1)
        soldados = {}
        for i in range(lados):
            j = (i + 1) % lados
            self.face([de[i], de[j], ate[j], ate[i]], celula, soldados=soldados)
        self.face(ate, celula)
        self.face(list(reversed(de)), celula)

    def objeto(self, nome, origem=(0, 0, 0), pai=None):
        """A origem é o ponto em torno do qual o objeto gira."""
        o = Vector(origem)
        malha = bpy.data.meshes.new(nome)
        malha.from_pydata([v - o for v in self.verts], [], self.faces)
        camada = malha.uv_layers.new(name="UVMap")
        i = 0
        for uvs in self.uvs:
            for uv in uvs:
                camada.data[i].uv = uv
                i += 1
        malha.materials.append(self.mat)
        for poligono, suave in zip(malha.polygons, self.suaves):
            poligono.use_smooth = suave
        malha.set_sharp_from_angle(angle=math.radians(50))  # quinas continuam quinas
        obj = bpy.data.objects.new(nome, malha)
        bpy.context.collection.objects.link(obj)
        posicionar(obj, o, pai)
        return obj


def vazio(nome, origem=(0, 0, 0), pai=None):
    obj = bpy.data.objects.new(nome, None)
    bpy.context.collection.objects.link(obj)
    posicionar(obj, Vector(origem), pai)
    return obj


def posicionar(obj, origem, pai):
    obj["origem"] = list(origem)
    if pai is None:
        obj.location = origem
    else:
        obj.parent = pai
        obj.location = origem - Vector(pai["origem"])


def animar(objetos, nome, quadros, repouso=None):
    """quadros: {quadro: {nome_do_objeto: {"rot": graus, "pos": deslocamento, "esc": fatores}}}.
    Todo objeto recebe chaves em toda animação, para a pose anterior não sobrar.
    `repouso` é a rotação de cada objeto quando a pose não diz outra."""
    repouso = repouso or {}
    for obj in objetos:
        base = obj.location.copy()
        dados = obj.animation_data_create()
        acao = bpy.data.actions.new(f"{obj.name}_{nome}")
        dados.action = acao
        obj.rotation_mode = "XYZ"
        for quadro, poses in sorted(quadros.items()):
            pose = poses.get(obj.name, {})
            obj.location = base + Vector(pose.get("pos", (0, 0, 0)))
            obj.rotation_euler = [math.radians(g) for g in pose.get("rot", repouso.get(obj.name, (0, 0, 0)))]
            obj.scale = pose.get("esc", (1, 1, 1))
            for caminho in ("location", "rotation_euler", "scale"):
                obj.keyframe_insert(caminho, frame=quadro)
        dados.action = None
        trilha = dados.nla_tracks.new()
        trilha.name = nome
        trilha.strips.new(nome, min(quadros), acao)
        trilha.mute = True
        obj.location = base
        obj.rotation_euler = [math.radians(g) for g in repouso.get(obj.name, (0, 0, 0))]
        obj.scale = (1, 1, 1)


def triangulos():
    return sum(len(p.vertices) - 2 for o in bpy.context.scene.objects if o.type == "MESH"
               for p in o.data.polygons)


def exportar(nome):
    destino = RAIZ / "assets/models" / f"{nome}.glb"
    destino.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=str(destino), export_format="GLB",
        export_animation_mode="NLA_TRACKS", export_yup=True, export_extras=False,
        # Senão, uma pose mantida do começo ao fim se perde.
        export_optimize_animation_size=False, export_optimize_animation_keep_anim_object=True)


def previa(nome, alvo, distancia, largura=480, altura=600):
    cena = bpy.context.scene
    camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = distancia
    direcao = Vector((-0.2, -1.0, 0.1)).normalized()
    camera.location = Vector(alvo) + direcao * 10
    camera.rotation_euler = (-direcao).to_track_quat("-Z", "Y").to_euler()
    cena.collection.objects.link(camera)
    cena.camera = camera
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.display.shading.light = "STUDIO"
    cena.display.shading.color_type = "TEXTURE"
    cena.display.render_aa = "OFF"
    cena.world = bpy.data.worlds.new("mundo")
    cena.world.color = (0.05, 0.006, 0.012)
    cena.view_settings.view_transform = "Standard"
    cena.render.resolution_x, cena.render.resolution_y = largura, altura
    cena.render.filepath = str(RAIZ / "art/previews" / f"{nome}.png")
    bpy.ops.render.render(write_still=True)
