# Torta na Cara

Jogo de detetive pastelão com interrogatório por IA. Etapa 1 (texto, com um cubo no lugar do suspeito) pronta para o Portão 1.

## Jogar

```powershell
& C:\dev\tools\godot-4.8\Godot_v4.8-stable_win64.exe --path C:\dev\torta-na-cara
```

O jogo começa sem IA. Para ligar, use "Configurar IA" no título. Com o Ollama deste computador:

- Endereço: `http://localhost:11434/v1`
- Modelo: `gemma3:latest`
- Chave: vazia

## Verificar

```
python tools/validate_case.py
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd
```

`godot` é o `Godot_v4.8-stable_win64_console.exe`.

Para experimentar as respostas de um modelo de verdade (fora dos testes automáticos):

```
godot --headless --path . -s tools/testar_ia_real.gd -- http://localhost:11434/v1 gemma3:latest
```

Regras de trabalho em `AGENTS.md`, specs em `specs/`.
