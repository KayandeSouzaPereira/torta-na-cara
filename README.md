# Torta na Cara

Jogo de detetive pastelão com interrogatório por IA. Os três suspeitos aparecem sentados numa sala de interrogatório, e arrastar o mouse gira a vista. O salão ainda é em texto (T08).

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

## Modelos

```
blender -b --python-exit-code 1 -P art/blender/banha.py
```

Há um script por modelo (`banha`, `chantilly`, `soluco`, `sala_interrogatorio`, `cena_do_crime`). Cada um gera o `.glb` em `assets/models/` e as prévias em `art/previews/`. O render PS1 pode ser visto sozinho em `scenes/teste_ps1.tscn`.
