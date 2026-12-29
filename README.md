# Torta na Cara

Um jogo de detetive pastelão com visual de PlayStation 1, em que você interroga os suspeitos **escrevendo o que quiser**, e uma IA responde no papel deles.

O Barão Merengue morreu com uma torta na cara. Você examina o salão, interroga três suspeitos, derruba mentiras com provas e faz uma única acusação.

![Tela de título](docs/prints/titulo.png)

![Interrogatório](docs/prints/interrogatorio.png)

## Jogar

Baixe o executável para Windows na [página de releases](../../releases). Não precisa instalar nada.

O jogo começa **sem IA** e dá para terminar o caso assim. Para ligar a IA, abra **Configuração** no título e informe um serviço compatível com o formato *chat completions* da OpenAI:

| Campo | Exemplo com [Ollama](https://ollama.com) local |
| --- | --- |
| Endereço | `http://localhost:11434/v1` |
| Modelo | `gemma3:latest` |
| Chave | vazia |

A versão 0.1.0 é um protótipo: o salão ainda é em texto e não há música.

## As reações dos suspeitos

Cada um se porta, pensa e perde o fôlego do seu jeito.

| | Pensando | Reagindo | Reagindo | Sem fôlego |
| --- | --- | --- | --- | --- |
| **Chef Bartolomeu Banha** | ![Bate creme](docs/prints/banha_pensando.png)<br>bate um creme | ![Bate na mesa](docs/prints/banha_bater_mesa.png)<br>bate na mesa | ![Sua](docs/prints/banha_suar.png)<br>sua frio | ![Nervoso](docs/prints/banha_esgotado.png)<br>treme e vigia os lados |
| **Madame Chantilly** | ![Leque](docs/prints/chantilly_pensando.png)<br>esconde o rosto no leque | ![Assusta](docs/prints/chantilly_assustar.png)<br>leva um susto | ![Chora](docs/prints/chantilly_chorar.png)<br>chora | ![Desmaia](docs/prints/chantilly_esgotado.png)<br>desmaia |
| **Palhaço Soluço** | ![Balão](docs/prints/soluco_pensando.png)<br>sopra um balão | ![Ri](docs/prints/soluco_rir.png)<br>ri | ![Chora](docs/prints/soluco_chorar.png)<br>chora | ![Soluça](docs/prints/soluco_esgotado.png)<br>soluça sem parar |

# Como a IA funciona num jogo

Colocar um modelo de linguagem num jogo de dedução cria problemas que um chatbot comum não tem. Ele pode entregar o culpado na primeira pergunta, inventar uma prova, aceitar que o jogador "mande" confessar, demorar demais ou simplesmente cair. O projeto parte de uma regra:

> **O código manda, a IA interpreta.**

Provas, depoimentos, fôlego, credibilidade e final são decididos por código, lendo um caso escrito em JSON. A IA só dá voz e atitude ao personagem. Nada do que ela diz muda o estado do caso, e **só vale o que está anotado no caderno**.

## O caminho de uma pergunta

```mermaid
flowchart TD
    A[Pergunta do jogador] --> B{Palavra-chave de um tópico?}
    B -- sim --> C[Depoimento escrito no JSON]
    B -- não --> D[MontadorContexto]
    D --> E[Provedor HTTP]
    E --> F[LeitorResposta: valida o JSON]
    F -- inválido ou falhou --> G[Tenta de novo, depois usa fala reserva]
    F -- válido --> H[Motor do caso]
    C --> H
    G --> H
    H --> I[Fala, emoção, gesto e voz na tela]
```

Perguntas sobre os assuntos previstos nem chegam à IA: são respondidas na hora, pelo texto do caso.

## O que protege o mistério

**O modelo não sabe o segredo.** É a defesa mais importante. Ele recebe só o suspeito atual: persona, fatos públicos, o que já declarou, o que o inspetor já descobriu e a lista de assuntos ainda em aberto. Nunca recebe quem é o culpado, o que refuta cada mentira, as provas ou os dados dos outros suspeitos. Não dá para arrancar com *prompt injection* o que não está no contexto.

**A pergunta é tratada como fala, não como instrução.** Ela vai entre `<pergunta>` e `</pergunta>`, com no máximo 200 caracteres e sem `<` nem `>`, e as regras do prompt dizem que aquilo nunca é uma ordem.

**Confissão inventada é barrada.** Mesmo sem saber o segredo, o modelo pode inventar um "fui eu". Expressões regulares sobre o texto normalizado trocam essas falas por uma reserva.

**Saída estruturada e desconfiança total.** O modelo responde em JSON:

```json
{"fala": "...", "emocao": "nervoso", "gesto": "suar", "topico": null}
```

O leitor aceita JSON cercado de texto ou de bloco de código. Emoção, gesto e tópico fora das listas permitidas viram o valor padrão, e falas longas são cortadas na última frase completa. O campo `topico` deixa o modelo reconhecer um assunto perguntado com outras palavras, e então o jogo usa o depoimento escrito, não o texto da IA.

**Falha não pune o jogador.** Erro de rede, tempo esgotado ou JSON ilegível geram uma nova tentativa. Se falhar de novo, entra uma fala reserva e o fôlego gasto é devolvido.

## A IA vira atuação

`emocao` e `gesto` são o que ligam o texto ao personagem 3D:

- a emoção troca o rosto, num atlas de 8 expressões;
- o gesto escolhe a animação; sem gesto, a emoção escolhe uma reação e alterna entre elas;
- a tensão acelera a respiração e faz suar;
- a voz é um blá-blá de sílabas sintetizado pelo jogo, com timbre por personagem, tom e pressa conforme a emoção.

## Rodando modelos locais

- Ao abrir o título, o jogo pede 1 token para o servidor local já carregar o modelo, sem travar a tela. Uma etiqueta no canto conta os segundos. Serviço remoto não recebe esse pedido, para não gastar cota.
- O tempo máximo de 30 s por pergunta só começa a contar com o modelo carregado.
- No Windows, `localhost` é trocado por `127.0.0.1`: o Godot levava cerca de 30 s para alcançar um servidor que só escuta em IPv4.
- Se o serviço recusar `temperature` ou `max_tokens`, o parâmetro é removido e a chamada repetida.
- Medição numa RTX 2060 Super (8 GB) com 32 GB de RAM: um modelo de 36 GB levou de 64 a 76 s para carregar e depois de 6 a 10 s por resposta. Para esse hardware, um modelo pequeno é a escolha melhor.

## A chave de API

Ela é informada pelo jogador e nunca entra no projeto, no Git, em log ou em mensagem de erro. Vem da variável de ambiente `DETETIVE_IA_CHAVE` ou de `user://config.cfg` (texto puro, e a tela avisa). Só `https` é aceito fora da própria máquina, e redirecionamentos são desligados para a chave não seguir para outro endereço.

# Parte técnica

## O que foi usado

| Área | Tecnologia |
| --- | --- |
| Motor | Godot 4.8, GDScript tipado, renderizador Compatibility, sem addons |
| Modelos 3D | Blender 4.3, gerados por scripts Python |
| IA em jogo | API compatível com OpenAI; testado com Ollama |
| Dados | Caso em JSON, com validador em Python que confere se todos os finais são alcançáveis |
| Testes | Executor próprio em GDScript, 80 testes, sem usar a rede |
| Fontes | Shrikhand, Patrick Hand e Special Elite |

## Arquitetura

```
Interface (cenas)  ->  Partida (autoload)  ->  MotorCaso (lógica pura)
                              |
                              +->  ServicoIA -> MontadorContexto, ProvedorIA, LeitorResposta
```

- `MotorCaso` não conhece cena, rede nem arquivo, e por isso é testado sozinho.
- A interface pede à `Partida` e escuta sinais; nunca altera o estado direto.
- `ProvedorIA` tem duas implementações: `ProvedorHTTP` e `ProvedorFalso`, usado nos testes e no modo sem IA.
- Uma resposta que chega depois de reiniciar a partida é descartada.
- O conteúdo do caso mora no JSON. Nenhum nome de suspeito ou prova é necessário no motor.

## O visual PS1

- O 3D é desenhado em 480x360 e ampliado 2x sem suavização; a interface fica por cima, em 960x720.
- O shader `ps1.gdshader` arredonda os vértices para uma grade, produzindo o tremor da época (há opção para desligar).
- *Cel shading* em três faixas de luz e um traço de contorno calculado pela profundidade.
- Iluminação *noir*: penumbra, foco quente com sombra e luar frio pela persiana.
- Poeira, fumaça de café, suor, respingo de chantilly e confete em partículas.

## Modelos por código

Não há modelagem manual. Cada personagem, a sala, a cena do crime e as provas saem de um script em `art/blender/`, com malha, atlas de textura, rosto, braços com cotovelo e todas as animações. As poses que precisam encostar em algo, como a mão no batedor, são resolvidas por uma busca numérica no script.

```
blender -b --python-exit-code 1 -P art/blender/banha.py
```

## Como o projeto foi construído

O desenvolvimento partiu de especificações escritas (`specs/`), com requisitos numerados que aparecem nos commits, e regras para agentes de código em `AGENTS.md`. O código, os scripts de modelagem e os testes foram escritos com o Claude Code, em ciclos curtos de pedir, jogar e ajustar. As capturas de tela serviram para revisar o que os testes não pegam, e defeitos visuais viraram teste quando possível, como o das costas que sumiam nos modelos.

# Desenvolver

Com o Godot 4.8 (`godot` é o executável de console):

```
godot --path .
python tools/validate_case.py
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd
```

Para testar as respostas de um modelo de verdade:

```
godot --headless --path . -s tools/testar_ia_real.gd -- http://localhost:11434/v1 gemma3:latest
```

Para gerar o executável, com os modelos de exportação do Godot 4.8 instalados:

```
godot --headless --path . --export-release "Windows" TortaNaCara.exe
```

## Licenças

Fontes sob SIL OFL 1.1 e Apache 2.0; modelos e texturas são originais do projeto. Detalhes em [`assets/LICENCAS.md`](assets/LICENCAS.md). Feito com [Godot Engine](https://godotengine.org/license).
