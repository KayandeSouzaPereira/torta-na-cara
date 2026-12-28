# Regras para agentes

Jogo de detetive pastelão em Godot 4.8 (GDScript tipado), visual PS1. O jogador interroga suspeitos interpretados por uma IA.

## Leia antes de codar

1. `specs/00-visao.md`: o que é o MVP e o que fica fora
2. A spec da área que você vai mexer
3. `specs/06-tarefas.md`: sua tarefa, dependências e critério de pronto

## Regras que não se quebram

1. **O código manda, a IA interpreta.** Prova, depoimento, fôlego, credibilidade e final nunca mudam por causa da `fala` da IA.
2. **A IA nunca recebe** o campo `acusacao`, o culpado, segredos ainda não revelados nem dados de outro suspeito.
3. **O caso é vencível com a IA desligada.**
4. **A chave de API nunca entra** em `res://`, no Git, em log ou em mensagem de erro.
5. Conteúdo do caso mora no JSON. Não escreva nome de suspeito, prova ou fala no código.
6. Mudou o JSON? Rode `python tools/validate_case.py`.

## Como trabalhar

- Uma tarefa por branch. Não edite arquivos de outra tarefa em andamento.
- Cite os requisitos no commit, por exemplo `INT-04`.
- Se a spec estiver errada ou ambígua, pare e proponha a mudança nela. Não invente comportamento no código.
- Nomes de domínio em português (`depoimento`, `prova`), como no JSON.

## Verificação obrigatória

```
python tools/validate_case.py
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd
```

Os três precisam sair com código 0.
