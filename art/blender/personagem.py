"""O que os três suspeitos têm em comum: rosto, braços, animações e exportação."""
import math

import bpy
from mathutils import Euler, Vector

import comum as c

EMOCOES = ["neutro", "feliz", "bravo", "triste",
           "nervoso", "chocado", "desconfiado", "ofendido"]
ESCURO, BRANCO, AGUA = (48, 34, 34), (255, 253, 246), (120, 180, 232)
# Quanto o corpo sobe para sentar no assento da cadeira.
ASSENTO = 0.40
# Cotovelos dobrados, com as mãos sobre o colo.
REPOUSO = {"BracoD": (-12, 5, 0), "BracoE": (-12, -5, 0),
           "AntebracoD": (-48, 0, 0), "AntebracoE": (-48, 0, 0)}


def braco(lado, ombro, cotovelo):
    """Pose de um braço. X negativo no cotovelo dobra para a frente; em Z, o lado D
    fecha para o centro com valor positivo e o lado E com negativo."""
    return {"Braco" + lado: {"rot": ombro}, "Antebraco" + lado: {"rot": cotovelo}}


def par(ombro, cotovelo):
    """Os dois braços em espelho; os valores são os do lado D."""
    def espelho(r):
        return (r[0], -r[1], -r[2])
    return {**braco("D", ombro, cotovelo), **braco("E", espelho(ombro), espelho(cotovelo))}


def dobrar(poses):
    """Pose que só diz para onde o braço aponta ganha um cotovelo: o ombro cede
    metade e o antebraço completa, e a mão acaba quase no mesmo lugar."""
    saida = dict(poses)
    for lado in "DE":
        ombro = poses.get("Braco" + lado)
        if ombro is None or "Antebraco" + lado in poses:
            continue
        x, y, z = ombro["rot"]
        dobra = 15 if x > 0 else (28 if x < -100 else 44)
        saida.update(braco(lado, (x + dobra / 2, y, z), (-dobra, 0, 0)))
    return saida


def membro(mat, lado, x, z_ombro, z_cotovelo, pai, superior, inferior, juntas):
    """Braço em duas peças. `superior(m)` e `inferior(m)` desenham cada uma.
    `juntas` é (raio, célula) do ombro e do cotovelo."""
    (r_ombro, cel_ombro), (r_cotovelo, cel_cotovelo) = juntas
    nome = "D" if lado < 0 else "E"
    m = c.Malha(mat)
    superior(m)
    m.esfera((x, 0, z_ombro), r_ombro, cel_ombro)
    ombro = m.objeto("Braco" + nome, origem=(x, 0, z_ombro), pai=pai)
    m = c.Malha(mat)
    inferior(m)
    m.esfera((x, 0, z_cotovelo), r_cotovelo, cel_cotovelo)
    return ombro, m.objeto("Antebraco" + nome, origem=(x, 0, z_cotovelo), pai=ombro)


def atlas(nome, pintores, fundo):
    """Atlas do corpo, 4x4 de 32 px. `pintores[i](t, x, y)` pinta a célula i."""
    t = c.Tela(128, 128, fundo)
    for i, pintor in enumerate(pintores):
        x, y = (i % 4) * 32, (i // 4) * 32
        if callable(pintor):
            pintor(t, x, y)
        else:
            t.ret(x, y, 32, 32, pintor)
    return t.imagem(nome + "_corpo")


def _rosto(t, ox, oy, emocao, estilo):
    pele, rosado, boca = estilo["pele"], estilo["rosado"], estilo["boca"]
    marca = estilo.get("sobrancelha", ESCURO)

    def ret(x, y, l, a, cor):
        t.ret(ox + x, oy + y, l, a, cor)

    def elipse(x, y, rx, ry, cor):
        t.elipse(ox + x, oy + y, rx, ry, cor)

    def linha(x0, y0, x1, y1, cor, e=3):
        t.linha(ox + x0, oy + y0, ox + x1, oy + y1, cor, e)

    ret(0, 0, 64, 64, pele)
    if "antes" in estilo:
        estilo["antes"](elipse)
    elipse(10, 40, 7, 5, rosado)
    elipse(54, 40, 7, 5, rosado)

    # olhos: (raio x, raio y, pupila x, pupila y)
    rx, ry, px, py = {
        "neutro": (7, 6, 0, 0), "feliz": (7, 6, 0, 0), "bravo": (7, 5, 0, 1),
        "triste": (7, 6, 0, 2), "nervoso": (7, 7, 2, 0), "chocado": (9, 10, 0, 0),
        "desconfiado": (8, 3, 4, 0), "ofendido": (7, 5, -3, -2)}[emocao]
    for x, fora in ((19, -1), (44, 1)):
        if emocao == "feliz":
            linha(x - 7, 27, x, 21, ESCURO)
            linha(x, 21, x + 6, 27, ESCURO)
            continue
        elipse(x, 25, rx, ry, BRANCO)
        raio = 1 if emocao in ("chocado", "nervoso") else 2
        elipse(x + px, 25 + py, raio, raio, ESCURO)
        if estilo.get("cilios"):
            linha(x - rx, 25 - ry + 1, x + rx, 25 - ry + 1, ESCURO, 2)
            linha(x + fora * rx, 25 - ry + 1, x + fora * (rx + 4), 25 - ry - 3, ESCURO, 2)

    # sobrancelhas: altura de fora e de dentro, para cada olho
    esq, dir_ = {
        "neutro": ((13, 13), (13, 13)), "feliz": ((11, 10), (10, 11)),
        "bravo": ((8, 18), (18, 8)), "triste": ((17, 9), (9, 17)),
        "nervoso": ((14, 7), (7, 14)), "chocado": ((6, 4), (4, 6)),
        "desconfiado": ((17, 17), (6, 9)), "ofendido": ((8, 6), (14, 16))}[emocao]
    linha(11, esq[0], 27, esq[1], marca)
    linha(36, dir_[0], 52, dir_[1], marca)

    nariz = estilo.get("nariz", rosado)
    elipse(32, 35, 5, 4, nariz)

    if emocao == "neutro":
        ret(25, 52, 14, 3, boca)
    elif emocao == "feliz":
        for dy in range(9):  # só a metade de baixo de uma elipse
            meia = round(11 * (1 - (dy / 8.3) ** 2) ** 0.5)
            ret(32 - meia, 50 + dy, 2 * meia + 1, 1, boca)
        ret(26, 51, 13, 3, BRANCO)
    elif emocao == "bravo":
        ret(21, 49, 22, 11, boca)
        ret(22, 50, 20, 3, BRANCO)
        ret(22, 56, 20, 3, BRANCO)
    elif emocao == "triste":
        linha(23, 57, 31, 52, boca)
        linha(31, 52, 41, 57, boca)
        elipse(12, 36, 2, 4, AGUA)  # lágrima
    elif emocao == "nervoso":
        for i in range(20, 44, 6):
            linha(i, 55, i + 3, 51, boca, 2)
            linha(i + 3, 51, i + 6, 55, boca, 2)
        elipse(57, 14, 3, 5, AGUA)  # gota de suor
        ret(56, 7, 3, 4, AGUA)
    elif emocao == "chocado":
        elipse(32, 54, 7, 8, boca)
    elif emocao == "desconfiado":
        linha(25, 55, 41, 50, boca)
    elif emocao == "ofendido":
        elipse(38, 53, 4, 4, boca)  # bico torto
        linha(3, 8, 9, 14, (122, 30, 48), 2)  # veia saltada
        linha(9, 8, 3, 14, (122, 30, 48), 2)

    if "depois" in estilo:
        estilo["depois"](emocao, linha)


def atlas_rosto(nome, estilo):
    """ART-06: 4 colunas por 2 linhas de 64x64, na ordem das emoções."""
    t = c.Tela(256, 128, estilo["pele"])
    for i, emocao in enumerate(EMOCOES):
        _rosto(t, (i % 4) * 64, (i // 4) * 64, emocao, estilo)
    c.salvar_previa(t, nome + "_rosto", 3)
    return t.imagem(nome + "_rosto")


def rosto_curvo(mat, cabeca, centro_z, tamanho, meia_largura, z0, z1):
    """Malha colada na frente arredondada da cabeça (uma caixa de `tamanho` centrada em
    `centro_z`); o UV começa no primeiro quadro do atlas."""
    hx, hy, hz = (t / 2 for t in tamanho)
    raio = c.raio_da_quina((hx, hy, hz))
    passos = 10

    def ponto(i, j):
        x = -meia_largura + 2 * meia_largura * i / passos
        z = z0 + (z1 - z0) * j / passos - centro_z
        dx = max(0.0, abs(x) - (hx - raio))
        dz = max(0.0, abs(z) - (hz - raio))
        fora = math.hypot(dx, dz)
        if fora > raio:  # o canto do desenho dobra junto com a cabeça
            escala = raio / fora
            x = math.copysign(abs(x) - dx + dx * escala, x)
            z = math.copysign(abs(z) - dz + dz * escala, z)
            dx, dz = dx * escala, dz * escala
        fundo = math.sqrt(max(0.0, raio * raio - dx * dx - dz * dz))
        return (x, -(hy - raio + fundo) - 0.015, centro_z + z)

    face = c.Malha(mat, 1, 4096)
    soldados = {}
    for i in range(passos):
        for j in range(passos):
            cantos = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            face.face([ponto(*q) for q in cantos], 0,
                      [(a / passos, b / passos) for a, b in cantos], soldados)
    obj = face.objeto("Rosto", origem=(0, 0, z0), pai=cabeca)
    for dado in obj.data.uv_layers[0].data:
        dado.uv = (0.25 * dado.uv.x, 0.5 + 0.5 * dado.uv.y)


def orelhas(m, meia, z, celula):
    for lado in (-1, 1):
        m.caixa((lado * (meia + 0.03), 0.02, z), (0.10, 0.12, 0.20), celula)
        m.caixa((lado * (meia + 0.07), -0.01, z - 0.01), (0.05, 0.06, 0.10), celula)


def dedos(m, x, z, largura, celula, polegar):
    """Quatro dedos separados e um polegar do lado de dentro (`polegar` é -1 ou 1)."""
    passo = largura / 4
    for i in range(4):
        dx = -largura / 2 + passo * (i + 0.5)
        curto = 0.02 if i in (0, 3) else 0.0
        m.caixa((x + dx, -0.04, z - 0.06 + curto), (passo * 0.82, 0.09, 0.13 - curto), celula)
    m.caixa((x + polegar * (largura / 2 + 0.03), -0.06, z + 0.04), (0.08, 0.09, 0.14), celula)


def giro(graus):
    return Euler([math.radians(g) for g in graus], "XYZ").to_matrix()


def alcancar(ombro, z_cotovelo, ponto, alvo, semente):
    """Ângulos do ombro e do cotovelo que levam `ponto`, preso ao antebraço no modelo
    em repouso, até `alvo`. Busca a partir de `semente`, sempre com o mesmo resultado."""
    ombro, alvo = Vector(ombro), Vector(alvo)
    braco_acima = Vector((0, 0, z_cotovelo - ombro.z))
    resto = Vector(ponto) - Vector((ombro.x, 0, z_cotovelo))

    def erro(a):
        u = giro(a[:3])
        f = giro((a[3], 0, a[4]))
        return (ombro + u @ braco_acima + u @ f @ resto - alvo).length + 0.0001 * abs(a[1])

    angulos, passo = list(semente), 24.0
    while passo > 0.3:
        melhorou = False
        for i in range(5):
            for sinal in (1, -1):
                tentativa = list(angulos)
                tentativa[i] += sinal * passo
                # o cotovelo só dobra para a frente
                if -155 <= tentativa[3] <= 0 and erro(tentativa) < erro(angulos) - 1e-6:
                    angulos, melhorou = tentativa, True
        if not melhorou:
            passo /= 2
    return tuple(angulos[:3]), (angulos[3], 0, angulos[4])


def sentar(tronco):
    tronco.location.z += ASSENTO


def animacoes(objetos, nome_raiz, extras=None):
    """Frente é -Y. Girar o braço em X negativo o leva para a frente; em Y, para o lado.
    BracoD fica à esquerda de quem olha, em X negativo. `extras` acrescenta poses
    por animação: {animação: {quadro: {objeto: pose}}}."""
    def bracos(x, y=0):
        return {"BracoD": {"rot": (x, y, 0)}, "BracoE": {"rot": (x, -y, 0)}}

    extras = dict(extras or {})

    def animar(nome, quadros):
        for quadro, poses in extras.get(nome, {}).items():
            quadros[quadro] = {**quadros.get(quadro, {}), **poses}
        c.animar(objetos, nome, {q: dobrar(v) for q, v in quadros.items()}, REPOUSO)

    # O jeito calmo, o de pensar e o de quem perdeu o fôlego são inteiros de cada um.
    for nome in ("parado", "pensando", "esgotado"):
        animar(nome, extras.pop(nome))
    # Três jeitos de falar, para o corpo não repetir sempre o mesmo.
    animar("falando", {
        0: {},
        6: {"Tronco": {"rot": (8, 0, 8)}, "Cabeca": {"rot": (10, 0, 6)},
            "BracoD": {"rot": (-95, 35, 0)}},
        12: {"Cabeca": {"rot": (-6, 0, 0)}, "BracoE": {"rot": (-80, -20, 0)}},
        18: {"Tronco": {"rot": (8, 0, -8)}, "Cabeca": {"rot": (8, 0, -6)},
             "BracoD": {"rot": (-75, 55, 0)}},
        24: {}})
    abertos = {**bracos(-80, 62), "Tronco": {"rot": (-10, 0, 0)}, "Cabeca": {"rot": (-10, 0, 0)}}
    animar("falando2", {
        0: {}, 8: abertos,
        16: {**bracos(-60, 20), "Tronco": {"rot": (14, 0, 0)}, "Cabeca": {"rot": (12, 0, 0)}},
        24: abertos, 32: {}})

    def mao(lado):
        return {"BracoE": {"rot": (-115, -25 * lado, 0)}, "Tronco": {"rot": (4, 12 * lado, 6 * lado)},
                "Cabeca": {"rot": (0, -14 * lado, 0)}}
    animar("falando3", {0: {}, 8: mao(1), 16: mao(-1), 24: mao(1), 32: {}})
    def enxuga(z):
        return braco("E", (-75, -10, 0), (-115, 0, z))
    suar = {0: {}}
    for i, quadro in enumerate(range(4, 41, 4)):
        lado = 1 if i % 2 else -1
        suar[quadro] = {"Cabeca": {"rot": (5, 0, 14 * lado)},
                        "Tronco": {"pos": (0.03 * lado, 0, 0), "esc": (0.98, 1, 0.99)},
                        **enxuga(-30 - 15 * lado)}
    suar[46] = {}
    animar("suar", suar)
    alto = {**par((-100, 15, 0), (-80, 0, 0)), "Tronco": {"rot": (-6, 0, 0)}}
    baixo = {**par((-45, 8, 0), (-22, 0, 0)), "Tronco": {"rot": (18, 0, 0)},
             "Cabeca": {"rot": (6, 0, 0)}}
    animar("bater_mesa", {0: {}, 8: alto, 12: baixo, 18: alto, 22: baixo, 30: baixo, 38: {}})
    # Desmaia de lado, sem sair da cadeira.
    caido = {"Tronco": {"rot": (-12, 48, 0)}, "Cabeca": {"rot": (-18, 24, 0)},
             "BracoD": {"rot": (0, 10, 0)}, "BracoE": {"rot": (-10, -75, 0)}}
    animar("desmaiar", {
        0: {}, 8: {"Cabeca": {"rot": (-20, 0, 0)}, "BracoE": {"rot": (-160, -20, 0)}},
        20: caido, 44: caido, 60: {}})
    animar("derrubar_garfos", {
        0: {}, 6: {**bracos(-90, 60), "Cabeca": {"rot": (-12, 0, 0)}},
        12: {**bracos(-30, 90), "Tronco": {"pos": (0, 0, 0.12)}},
        24: {"Cabeca": {"rot": (26, 0, 0)}, "Tronco": {"rot": (12, 0, 0)}},
        36: {}})
    ombros = {**par((-8, 20, 0), (-82, 0, -48)), "Tronco": {"pos": (0, 0, 0.12)}, "Cabeca": {"rot": (0, 14, 0)}}
    animar("dar_de_ombros", {0: {}, 8: ombros, 22: ombros, 30: {}})

    def sacode(rot, sobe):
        return {**par((-8, 26, 0), (-78, 0, 55)), "Cabeca": {"rot": (-20, rot, 0)},
                "Tronco": {"rot": (-16, rot, 0), "pos": (0, 0, sobe), "esc": (1.04, 1, 1 - sobe / 2)}}
    animar("rir", {0: {}, 6: sacode(12, 0.14), 11: sacode(-12, 0.0), 16: sacode(12, 0.14),
                   21: sacode(-12, 0.0), 26: sacode(12, 0.14), 34: {}})

    def pranto(lado):
        return {**par((-55, -8, 12), (-118, 0, 22)), "Cabeca": {"rot": (26, 12 * lado, 0)},
                "Tronco": {"rot": (20, 9 * lado, 0)}}
    animar("chorar", {0: {}, 10: pranto(1), 18: pranto(-1), 26: pranto(1), 34: pranto(-1),
                      42: pranto(1), 52: {}})

    def nao(lado):
        return {"Cabeca": {"rot": (0, 0, 34 * lado)}, "Tronco": {"rot": (-6, 0, 22 * lado)},
                **braco("D", (-35, 8, 0), (-100, 0, 30 * lado)),
                **braco("E", (-35, -8, 0), (-100, 0, 30 * lado))}
    animar("negar", {0: {}, 6: nao(1), 12: nao(-1), 18: nao(1), 24: nao(-1), 32: {}})

    dedo = {**braco("E", (-96, -6, 0), (0, 0, 0)), **braco("D", (20, 45, 0), (-75, 0, 70)),
            "Tronco": {"rot": (24, 0, -14)}, "Cabeca": {"rot": (8, 0, 6)}}
    soco = {**dedo, "Tronco": {"rot": (32, 0, -16)}}
    animar("apontar", {0: {}, 7: dedo, 12: soco, 17: dedo, 22: soco, 30: dedo, 40: {}})

    pulo = {**bracos(-120, 75), "Cabeca": {"rot": (-24, 0, 0)},
            "Tronco": {"rot": (-18, 0, 0), "esc": (0.93, 1, 1.09)}, nome_raiz: {"pos": (0, 0, 0.34)}}
    animar("assustar", {0: {}, 4: pulo, 16: pulo,
                        22: {"Tronco": {"esc": (1.08, 1, 0.90)}, **bracos(-40, 40)}, 30: {}})

    # Corpo inteiro: pula da cadeira, se esconde, desaba na mesa, comemora, treme e recua.
    def salto(altura, x, y):
        return {**bracos(x, y), nome_raiz: {"pos": (0, 0, altura)}}
    agachado = {**bracos(-30, 25), "Tronco": {"esc": (1.08, 1, 0.88), "rot": (10, 0, 0)}}
    animar("pular", {0: {}, 4: agachado, 10: salto(0.55, -150, 40), 16: agachado,
                     22: salto(0.45, -150, 40), 28: agachado, 36: {}})

    def sumido(espia):
        return {**bracos(-160, -10), nome_raiz: {"pos": (0, 0.1, espia)},
                "Cabeca": {"rot": (20, 0, 0)}, "Tronco": {"rot": (14, 0, 0)}}
    animar("esconder", {0: {}, 8: sumido(-1.15), 26: sumido(-1.15),
                        32: {**sumido(-0.75), "Cabeca": {"rot": (-8, 0, 20)}},
                        40: sumido(-1.15), 52: {}})

    desabado = {**bracos(-112, 32), "Tronco": {"rot": (46, 0, 0)}, "Cabeca": {"rot": (20, 0, 14)}}
    quica = {**desabado, "Tronco": {"rot": (38, 0, 0)}}
    animar("debrucar", {0: {}, 8: {"Tronco": {"rot": (-16, 0, 0)}, **bracos(-150, 20)},
                        14: desabado, 18: quica, 22: desabado, 44: desabado, 56: {}})

    def festa(lado):
        return {**bracos(-168, 30), "BracoD": {"rot": (-168, 30 + 22 * lado, 0)},
                "BracoE": {"rot": (-168, -30 + 22 * lado, 0)},
                "Tronco": {"rot": (-6, 16 * lado, 0)}, "Cabeca": {"rot": (-12, -10 * lado, 0)},
                nome_raiz: {"pos": (0.06 * lado, 0, 0.16)}}
    animar("comemorar", {0: {}, 7: festa(1), 14: festa(-1), 21: festa(1), 28: festa(-1), 38: {}})

    tremor = {0: {}}
    for i, quadro in enumerate(range(3, 43, 3)):
        lado = 1 if i % 2 else -1
        tremor[quadro] = {**bracos(-70, -30), nome_raiz: {"pos": (0.09 * lado, 0, 0)},
                          "Tronco": {"rot": (12, 5 * lado, 0), "esc": (0.97, 1, 0.95)},
                          "Cabeca": {"rot": (10, 0, -12 * lado)}}
    tremor[48] = {}
    animar("tremer", tremor)

    para_tras = {**bracos(-105, 85), "Tronco": {"rot": (-34, 0, 0)}, "Cabeca": {"rot": (-14, 0, 0)}}
    animar("recuar", {0: {}, 6: para_tras,
                      12: {**para_tras, **bracos(-140, 60)}, 18: para_tras,
                      24: {**para_tras, **bracos(-140, 60)}, 32: para_tras, 44: {}})

    cruzado = {**braco("D", (-22, 8, 0), (-88, 0, 78)), **braco("E", (-32, -8, 0), (-92, 0, -78)),
               "Cabeca": {"rot": (4, -14, 10)}, "Tronco": {"rot": (-5, 0, 0)}}
    animar("cruzar_bracos", {0: {}, 10: cruzado, 45: cruzado, 55: {}})

    # O tique de cada um vem em `extras`; sem ele, fica em repouso.
    animar("tique", {0: {}, 40: {}})


def concluir(nome, objetos, nome_raiz, extras=None):
    total = c.triangulos()
    if total > 10000:
        raise SystemExit(f"triângulos demais: {total}")
    animacoes(objetos, nome_raiz, extras)
    c.exportar(nome)
    bpy.context.view_layer.update()
    c.previa(nome, (0, 0, 2.1), 4.6)
    print(f"OK {nome}: {total} triângulos")
