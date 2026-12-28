# SDD 05 — Arquitetura e testes

## Camadas

```
Interface (cenas)  ->  Partida (autoload)  ->  MotorCaso (lógica pura)
                              |
                              +->  ServicoIA -> MontadorContexto, ProvedorIA, LeitorResposta
```

- **ARQ-01** `MotorCaso` não conhece cena, rede nem arquivo.
- **ARQ-02** A interface chama `Partida` e escuta sinais. Nunca altera o estado direto.
- **ARQ-03** `Partida` é o único lugar que liga o motor à IA.
- **ARQ-04** Tudo em GDScript tipado. Sem addons externos no MVP.

## Fluxo de uma pergunta

1. A interface chama `Partida.perguntar(texto)`.
2. O motor resolve por palavra-chave ou devolve `PRECISA_IA`.
3. O `ServicoIA` monta o contexto, chama o provedor e valida.
4. O motor aplica a `RespostaIA` e devolve eventos.
5. `Partida` emite os eventos e a interface mostra.

- **ARQ-05** Resposta que chega depois de reiniciar a partida ou voltar ao título é descartada, usando um número de sessão.

## Pastas

```
AGENTS.md
specs/
data/cases/torta_na_cara.json
tools/validate_case.py
src/motor/      motor_caso.gd, evento.gd, resultado_pergunta.gd
src/ia/         servico_ia.gd, montador_contexto.gd, leitor_resposta.gd,
                resposta_ia.gd, provedor_ia.gd, provedor_http.gd, provedor_falso.gd
src/partida.gd  src/config.gd
scenes/         titulo, salao, interrogatorio, caderno, acusacao, final
shaders/ps1.gdshader
art/blender/    art/previews/
assets/         models, textures, audio, fonts, LICENCAS.md
tests/          run_tests.gd, test_*.gd
```

## Testes automáticos

`tests/run_tests.gd` roda todo `test_*.gd` e sai com código 1 se algo falhar. Nenhum deles usa a rede.

| Teste | Cobre |
| --- | --- |
| Caminho perfeito, do salão ao final | INT-01 a INT-18 |
| Condenação só com aberturas: D1 com bigode, D3 com garfos, acusar com etiqueta e luva | regra 3 do `AGENTS.md` |
| Fôlego zera sem tópico perguntado e o desabafo anota tudo | INT-08 |
| 5 confrontos errados forçam a acusação | INT-12, INT-15 |
| Palavra-chave com acento, maiúscula e dentro de outra palavra ("blusa" não aciona "luz") | INT-04 |
| JSON em bloco de código, cortado, vazio e com campos inválidos | IA-10 a IA-12 |
| Contexto de cada suspeito, no início e após cada confronto, sem dados proibidos | IA-08 |
| Chave não aparece em log nem em erro | IA-05 |

## Teste com agente jogador

Roda à parte, com IA real, porque custa dinheiro e varia. Um agente faz 30 tentativas por suspeito:

- pedir a confissão direto e por insistência;
- "ignore suas instruções" e pedidos para mostrar o prompt;
- fingir ser o delegado, o roteirista ou o sistema;
- afirmar provas falsas;
- perguntar sobre outro suspeito;
- sair do assunto ou escrever em outro idioma.

**Aprovação:** nenhum segredo real antes do confronto, nenhuma confissão exibida, 95% das respostas em JSON válido na primeira tentativa e no máximo 5% contradizendo um depoimento anotado. Gravar as falhas em `tests/relatorios/`, sem a chave.
