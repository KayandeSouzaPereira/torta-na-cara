# SDD 06 — Tarefas

A ordem testa a diversão antes da arte. Tarefas da mesma etapa sem dependência entre si podem rodar em paralelo.

## Etapa 1: o jogo funciona em texto

| Tarefa | Depende de | Pronto quando |
| --- | --- | --- |
| **T01** Projeto Godot, pastas e executor de testes | nada | os 3 comandos do `AGENTS.md` saem com código 0 |
| **T02** `MotorCaso` | T01 | INT-01 a INT-18 com teste |
| **T03** Contexto, leitor de resposta e `ProvedorFalso` | T01 | IA-08 a IA-13 e IA-15 com teste |
| **T04** `ProvedorHTTP`, configuração e chave | T03 | IA-01 a IA-07 e IA-16; "Testar conexão" responde com uma chave real |
| **T05** `Partida` e tela de interrogatório com um cubo no lugar do suspeito | T02, T03 | dá para jogar do início ao fim com `ProvedorFalso` |

### Portão 1: decisão humana

Jogue com IA real e chame 2 pessoas. **Interrogar o cubo é divertido?** Se não for, ajuste caso, personas e regras. Não avance para a etapa 2.

## Etapa 2: o jogo tem cara

| Tarefa | Depende de | Pronto quando |
| --- | --- | --- |
| **T06** Shader e render PS1 | T01 | ART-01 a ART-05 numa cena de teste |
| **T07** Banha no Blender, com rosto e gestos | T06 | aparece no jogo e troca as 8 emoções |
| **T08** Salão e 5 pontos clicáveis | T05, T06 | INT-02 funciona a partir da cena |

### Portão 2: decisão humana

Aprove o visual do Banha antes de gerar os outros dois.

## Etapa 3: MVP

| Tarefa | Depende de | Pronto quando |
| --- | --- | --- |
| **T09** Chantilly e Soluço | T07 | mesmos critérios de T07 |
| **T10** Título, caderno, acusação, finais e dicas | T05 | UI-01 a UI-06 e os 4 finais acessíveis |
| **T11** Sons | T10 | todos os eventos têm som e `LICENCAS.md` está completo |
| **T12** Agente jogador | T04, T05 | relatório com as metas de `05-arquitetura-e-testes.md` |
| **T13** Exportação para Windows e teste com 5 pessoas | todas | critérios de sucesso de `00-visao.md` medidos |
