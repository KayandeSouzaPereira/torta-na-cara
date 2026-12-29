#!/usr/bin/env python3
"""Valida um caso e prova que ele tem solução. Uso: python tools/validate_case.py [caso.json]"""
import json
import sys
from pathlib import Path

PADRAO = Path(__file__).resolve().parent.parent / "data/cases/torta_na_cara.json"
EMOCOES = {"neutro", "feliz", "bravo", "triste", "nervoso", "chocado", "desconfiado", "ofendido"}
GESTOS = {"nenhum", "suar", "bater_mesa", "desmaiar", "derrubar_garfos", "dar_de_ombros",
          "rir", "chorar", "negar", "apontar", "assustar", "cruzar_bracos",
          "pular", "esconder", "debrucar", "comemorar", "tremer", "recuar"}
GATILHOS = {"abertura", "topico", "revelacao"}


def alcancavel(caso, com_topicos):
    """Aplica todos os confrontos possíveis até nada mudar. O caso é monotônico: nada se perde."""
    provas = {p["id"] for p in caso["provas"] if p["inicial"]}
    deps = {d["id"]: d for d in caso["depoimentos"]}
    vistos = {i for i, d in deps.items()
              if d["gatilho"] == "abertura" or (com_topicos and d["gatilho"] == "topico")}
    refutados = set()
    mudou = True
    while mudou:
        mudou = False
        for i in sorted(vistos - refutados):
            if provas & set(deps[i]["refutado_por"]):
                refutados.add(i)
                provas |= set(deps[i]["ao_refutar"]["libera_provas"])
                vistos |= set(deps[i]["ao_refutar"]["libera_depoimentos"])
                mudou = True
    return provas, vistos, refutados


def categorias_ok(caso, provas):
    return sum(bool(provas & set(v)) for v in caso["acusacao"]["categorias"].values())


def validar(caso):
    erros = []
    ids = {}
    for grupo in ("suspeitos", "provas", "depoimentos", "topicos"):
        lista = [x["id"] for x in caso[grupo]]
        ids[grupo] = set(lista)
        if len(lista) != len(ids[grupo]):
            erros.append(f"id repetido em {grupo}")

    def existe(grupo, valores, onde):
        for v in valores:
            if v not in ids[grupo]:
                erros.append(f"{onde}: '{v}' não existe em {grupo}")

    pares = set()
    for d in caso["depoimentos"]:
        onde = d["id"]
        existe("suspeitos", [d["suspeito"]], onde)
        existe("provas", d["refutado_por"], onde)
        if d["gatilho"] not in GATILHOS:
            erros.append(f"{onde}: gatilho inválido")
        if d["gatilho"] == "topico":
            existe("topicos", [d.get("topico")], onde)
            par = (d["suspeito"], d.get("topico"))
            if par in pares:
                erros.append(f"{onde}: suspeito já tem depoimento nesse tópico")
            pares.add(par)
        if d["verdadeiro"] and d["refutado_por"]:
            erros.append(f"{onde}: depoimento verdadeiro não pode ser refutado")
        if not d["verdadeiro"]:
            r = d.get("ao_refutar")
            if not d["refutado_por"] or not r:
                erros.append(f"{onde}: mentira sem prova ou sem reação")
                continue
            existe("provas", r["libera_provas"], onde)
            existe("depoimentos", r["libera_depoimentos"], onde)
            if r["emocao"] not in EMOCOES or r["gesto"] not in GESTOS:
                erros.append(f"{onde}: emoção ou gesto fora da lista")

    for s in ids["suspeitos"]:
        n = sum(d["suspeito"] == s and d["gatilho"] == "abertura" for d in caso["depoimentos"])
        if n != 1:
            erros.append(f"{s}: precisa de exatamente 1 depoimento de abertura, tem {n}")

    for p in caso["provas"]:
        onde = p.get("no_salao")
        if p["inicial"] and not (isinstance(onde, list) and len(onde) == 3
                                 and all(isinstance(v, (int, float)) for v in onde)):
            erros.append(f"{p['id']}: prova inicial precisa de no_salao [x, y, z]")

    ac = caso["acusacao"]
    existe("suspeitos", [ac["culpado"]], "acusacao")
    for cat, provas in ac["categorias"].items():
        existe("provas", provas, f"acusacao.{cat}")
    if erros:
        return erros

    # O contexto inicial de cada suspeito não pode conter os próprios segredos.
    for s in caso["suspeitos"]:
        meus = [d for d in caso["depoimentos"] if d["suspeito"] == s["id"]]
        partes = caso["fatos_publicos"] + [s["papel"], s["persona"], s["tabu"], s["recusa"], *s["reservas"]]
        partes += [d["texto"] for d in meus if d["gatilho"] != "revelacao"]
        partes += [t["descricao"] for t in caso["topicos"]]
        texto = " ".join(partes).lower()
        for d in meus:
            for termo in d.get("termos_secretos", []):
                if termo.lower() in texto:
                    erros.append(f"{s['id']}: segredo de {d['id']} ('{termo}') vaza no contexto inicial")

    provas, vistos, refutados = alcancavel(caso, com_topicos=True)
    for p in sorted(ids["provas"] - provas):
        erros.append(f"prova inalcançável: {p}")
    for d in caso["depoimentos"]:
        if d["id"] not in vistos:
            erros.append(f"depoimento inalcançável: {d['id']}")
        elif not d["verdadeiro"] and d["id"] not in refutados:
            erros.append(f"mentira impossível de derrubar: {d['id']}")
    if categorias_ok(caso, provas) != len(ac["categorias"]):
        erros.append("final perfeito é impossível")

    provas_min, _, _ = alcancavel(caso, com_topicos=False)
    if categorias_ok(caso, provas_min) < ac["minimo_para_condenar"]:
        erros.append("sem tópicos, não dá para condenar o culpado")
    iniciais = {p["id"] for p in caso["provas"] if p["inicial"]}
    if categorias_ok(caso, iniciais) > 0:
        erros.append("há prova de acusação disponível sem nenhum confronto")
    return erros


def main():
    caminho = Path(sys.argv[1]) if len(sys.argv) > 1 else PADRAO
    caso = json.loads(caminho.read_text(encoding="utf-8"))
    erros = validar(caso)
    for e in erros:
        print("ERRO:", e)
    if erros:
        return 1
    print(f"OK: {caso['titulo']} - {len(caso['suspeitos'])} suspeitos, {len(caso['provas'])} provas, "
          f"{len(caso['depoimentos'])} depoimentos. Todos os finais são alcançáveis.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
