# Torta na Cara

**Um jogo de detetive pastelão, com visual de PlayStation 1, em que o interrogatório é feito em texto livre e os suspeitos são interpretados por um modelo de linguagem.**

O Barão Merengue morreu com uma torta na cara. O jogador examina o salão, interroga três suspeitos, desmonta mentiras com provas e faz uma única acusação.

`Godot 4.8` · `GDScript tipado` · `Blender 4.3` · `API compatível com OpenAI` · `Windows x64` · `Linux x64` · versão `0.2.1`

![Tela de título](docs/prints/titulo.png)

## Sumário

- [Visão geral](#visão-geral)
- [Instalação e configuração](#instalação-e-configuração)
- [Como se joga](#como-se-joga)
- [Atuação dos personagens](#atuação-dos-personagens)
- [IA aplicada ao jogo](#ia-aplicada-ao-jogo)
- [Arquitetura](#arquitetura)
- [Direção de arte e áudio](#direção-de-arte-e-áudio)
- [Qualidade](#qualidade)
- [Processo de desenvolvimento](#processo-de-desenvolvimento)
- [Desenvolvimento local](#desenvolvimento-local)
- [Estado atual e próximos passos](#estado-atual-e-próximos-passos)

> **Aviso de spoiler:** `data/cases/torta_na_cara.json` e `specs/01-caso.md` contêm a solução do caso. Este README não.

## Visão geral

O projeto nasceu para responder a uma pergunta de design:

> **Interrogar um suspeito em texto livre e derrubar a mentira dele com uma prova é divertido?**

Jogos de dedução costumam oferecer um menu de perguntas. Um modelo de linguagem permite perguntar qualquer coisa, mas traz riscos sérios para um mistério: entregar o culpado, inventar pistas, obedecer a quem "manda" confessar, demorar ou ficar fora do ar. A solução adotada separa as responsabilidades:

> **O código manda, a IA interpreta.**

As regras são determinísticas e vivem no motor do jogo. A IA dá voz e atitude ao personagem, e nada do que ela escreve altera o estado do caso.

| Pilar | Na prática |
| --- | --- |
| **Justo** | Toda informação necessária para resolver o caso é escrita à mão e anotada no caderno |
| **Robusto** | O caso é vencível com a IA desligada, e falhas de rede não punem o jogador |
| **Privado** | Funciona com modelo local; a chave de um serviço remoto é do próprio jogador |
| **Expressivo** | Emoção e gesto devolvidos pela IA viram rosto, corpo e voz |

## Instalação e configuração

Baixe o executável na [página de releases](../../releases) e execute. Não há instalador nem dependências. O executável não é assinado, então o Windows pode exibir o aviso do SmartScreen.

O jogo começa **sem IA**. Para ativá-la, abra **Configuração > IA** no título e informe um serviço no formato *chat completions* da OpenAI. Com o [Ollama](https://ollama.com) na própria máquina:

```
ollama pull gemma3
```

| Campo | Valor |
| --- | --- |
| Endereço | `http://localhost:11434/v1` |
| Modelo | `gemma3:latest` |
| Chave | vazia |

Em **Serviço**, as opções prontas preenchem endereço e modelo. Para jogar sem instalar nada, escolha **Groq**, crie uma chave gratuita em [console.groq.com](https://console.groq.com/keys) e cole no campo Chave. O Groq exige 18 anos ou mais e o plano gratuito tem limite de uso.

A tela tem um botão para testar a conexão. As abas **Vídeo** (tela cheia, sincronização vertical, redução do tremor) e **Áudio** (volume, voz dos suspeitos) completam as opções.

> Ao usar um serviço remoto, as perguntas digitadas são enviadas a ele.

## Como se joga

1. **Salão.** Clique nos 5 pontos da cena do crime para coletar as provas iniciais, apresentadas como polaroids com o objeto em 3D.
2. **Interrogatório.** Escolha um suspeito, ouça o depoimento de abertura e pergunte o que quiser.
3. **Caderno.** Depoimentos importantes são anotados automaticamente.
4. **Confronto.** Escolha um depoimento e uma prova que o contradiga.
5. **Acusação.** Aponte o culpado e uma prova para arma, oportunidade e motivo. Há uma única tentativa.

| Recurso | Regra |
| --- | --- |
| **Fôlego** | 8 por suspeito. Cada pergunta gasta 1; um confronto certo devolve 3 |
| **Sem fôlego** | O suspeito desabafa o que faltava e recusa novas perguntas, mas ainda pode ser confrontado |
| **Credibilidade** | 5 para a partida inteira. Cada confronto errado gasta 1; zerada, o delegado exige a acusação |
| **Finais** | Perfeito, bom, fraco ou errado |

![Salão com os pontos de prova](docs/prints/salao.png)

![Interrogatório](docs/prints/interrogatorio.png)

## Atuação dos personagens

Cada suspeito pensa, reage e perde o fôlego do seu jeito.

| | Pensando | Reagindo | Reagindo | Sem fôlego |
| --- | --- | --- | --- | --- |
| **Chef Bartolomeu Banha** | ![Chef batendo um creme](docs/prints/banha_pensando.png)<br>bate um creme | ![Chef batendo na mesa](docs/prints/banha_bater_mesa.png)<br>bate na mesa | ![Chef suando](docs/prints/banha_suar.png)<br>sua frio | ![Chef nervoso](docs/prints/banha_esgotado.png)<br>treme e vigia os lados |
| **Madame Chantilly** | ![Viúva atrás do leque](docs/prints/chantilly_pensando.png)<br>esconde o rosto no leque | ![Viúva assustada](docs/prints/chantilly_assustar.png)<br>leva um susto | ![Viúva chorando](docs/prints/chantilly_chorar.png)<br>chora | ![Viúva desmaiada](docs/prints/chantilly_esgotado.png)<br>desmaia |
| **Palhaço Soluço** | ![Palhaço soprando um balão](docs/prints/soluco_pensando.png)<br>sopra um balão | ![Palhaço rindo](docs/prints/soluco_rir.png)<br>ri | ![Palhaço chorando](docs/prints/soluco_chorar.png)<br>chora | ![Palhaço soluçando](docs/prints/soluco_esgotado.png)<br>soluça sem parar |

## IA aplicada ao jogo

### O caminho de uma pergunta

```mermaid
flowchart TD
    A[Pergunta do jogador] --> B{Palavra-chave de um tópico?}
    B -- sim --> C[Depoimento escrito no JSON]
    B -- não --> D[MontadorContexto]
    D --> E[ProvedorHTTP]
    E --> F[LeitorResposta]
    F -- válida --> H[MotorCaso]
    F -- ilegível ou falha --> G[Nova tentativa e, depois, fala reserva]
    C --> H
    G --> H
    H --> I[Eventos: fala, emoção, gesto e voz]
```

Há dois caminhos até um depoimento. Perguntas com as **palavras-chave** de um assunto são resolvidas pelo código, na hora e sem custo. As demais vão ao modelo, que pode reconhecer o mesmo assunto **dito com outras palavras** e devolver o identificador do tópico. Nesse caso a fala gerada é descartada e vale o texto escrito, o que dá flexibilidade de linguagem sem abrir mão do controle sobre a informação.

### O que entra no contexto

O contexto é montado do zero a cada pergunta, apenas com o suspeito atual:

| Entra | Nunca entra |
| --- | --- |
| Regras fixas de atuação | Quem é o culpado |
| Nome, papel, persona e tabu | O que refuta cada mentira |
| Fatos públicos | A reação prevista para o confronto |
| Declarações anotadas e ainda não refutadas | Depoimentos ainda não anotados |
| Segredos que o inspetor já descobriu | Provas |
| Assuntos em aberto | Dados de outros suspeitos |
| Últimas 6 trocas e a pergunta atual | |

Essa é a principal defesa: **não é possível arrancar por *prompt injection* uma informação que o modelo não recebeu.**

### Contrato de resposta

O modelo responde apenas com JSON:

```json
{"fala": "...", "emocao": "nervoso", "gesto": "suar", "topico": null}
```

| Campo | Validação |
| --- | --- |
| `fala` | 1 a 240 caracteres; o excedente é cortado na última frase completa |
| `emocao` | 8 valores permitidos; fora da lista vira `neutro` |
| `gesto` | lista fechada de animações; fora dela vira `nenhum` |
| `topico` | somente um identificador oferecido naquela chamada |

A saída é tratada como **entrada não confiável**. O leitor aceita JSON dentro de bloco de código ou cercado de texto, e valida cada campo antes de o motor vê-lo.

### Defesas contra o que pode dar errado

| Risco | Resposta do jogo |
| --- | --- |
| O jogador escreve "ignore suas instruções" | A pergunta vai delimitada, limitada a 200 caracteres, sem `<` nem `>`, e declarada como fala e não instrução |
| O modelo inventa uma confissão | Expressões regulares sobre o texto normalizado a trocam por uma fala reserva |
| O modelo inventa uma prova ou um horário | Só o caderno vale, e a interface avisa isso o tempo todo |
| JSON ilegível, erro de rede ou demora | Uma nova tentativa; persistindo, fala reserva e **fôlego devolvido** |
| Chave recusada (401 ou 403) | Não repete, avisa o jogador e devolve o fôlego |
| Serviço não aceita um parâmetro opcional | Remove `temperature` ou `max_tokens` e repete |
| Resposta chega depois de a partida reiniciar | É descartada |

### Latência e modelos locais

| Parâmetro | Valor |
| --- | --- |
| Tamanho máximo da resposta | 200 tokens |
| Temperatura | 0,8 |
| Tempo máximo por pergunta | 30 s |
| Tempo máximo de carga do modelo | 180 s |

- **Pré-carregamento.** No título, o jogo pede 1 token ao servidor local para o modelo subir à memória, sem travar a tela. Uma etiqueta mostra os segundos. O prazo de 30 s só começa depois. Serviços remotos não recebem esse pedido, para não consumir cota.
- **IPv4 no Windows.** `localhost` é convertido em `127.0.0.1`, pois o Godot levava cerca de 30 s para alcançar um servidor que só escutava em IPv4.
- **Dimensionamento.** Numa RTX 2060 Super (8 GB) com 32 GB de RAM, um modelo de 36 GB levou de 64 a 76 s para carregar e de 6 a 10 s por resposta. Nesse hardware, um modelo pequeno é a escolha mais adequada.

### Segurança da chave

- Lida da variável de ambiente `DETETIVE_IA_CHAVE` ou, na falta dela, de `user://config.cfg`, em texto puro e com aviso na tela.
- Nunca entra no projeto, no Git, em log ou em mensagem de erro.
- HTTPS é obrigatório fora da própria máquina.
- Redirecionamentos são desligados, para a chave não seguir para outro endereço.

## Arquitetura

```
Interface (cenas)  ->  Partida (autoload)  ->  MotorCaso (lógica pura)
                              |
                              +->  ServicoIA -> MontadorContexto, ProvedorIA, LeitorResposta
```

| Componente | Responsabilidade |
| --- | --- |
| `MotorCaso` | Regras do jogo. Não conhece cena, rede nem arquivo |
| `Partida` | Único ponto que liga o motor à IA; emite sinais para a interface |
| `ServicoIA` | Monta o contexto, chama o provedor, repete e valida |
| `ProvedorIA` | Interface com duas implementações: `ProvedorHTTP` e `ProvedorFalso` |
| Cenas | Reagem a eventos e nunca alteram o estado diretamente |

O motor devolve **eventos** (`FALA`, `ANOTADO`, `REFUTADO`, `PROVA_LIBERADA`, `CREDIBILIDADE`, `FOLEGO`, `FASE`), e a interface apenas os apresenta. Isso permite testar uma partida inteira sem abrir uma janela.

O caso é **orientado a dados**: suspeitos, provas, depoimentos, reações e timbres de voz vêm do JSON. `tools/validate_case.py` confere a consistência do arquivo e demonstra que o caso tem solução.

```
src/motor/    regras do caso
src/ia/       contexto, provedores e leitura da resposta
scenes/       telas, personagens, câmera, partículas e voz
shaders/      visual PS1 e contorno
data/         caso e prompt do suspeito
art/blender/  scripts que geram os modelos
specs/        especificações com requisitos numerados
tests/        testes automáticos
```

## Direção de arte e áudio

### Visual

- **Resolução de época.** O 3D é desenhado em 480x360 e ampliado 2x sem suavização; a interface fica por cima em 960x720, legível.
- **Tremor de vértices.** O shader `ps1.gdshader` prende os vértices a uma grade, com opção de desligar.
- ***Cel shading*.** Luz em três faixas e contorno calculado a partir da profundidade.
- **Iluminação *noir*.** Penumbra, foco quente com sombra sobre o suspeito e luar frio pela persiana.
- **Partículas.** Poeira, fumaça de café, suor, respingo de chantilly e confete.
- **Interface diegética.** Fichas, bloco pautado com espiral, pasta e polaroids.

### Modelos gerados por código

Nenhum modelo foi esculpido à mão. Scripts Python no Blender geram malha, atlas de textura, rosto com 8 expressões, braços articulados e animações. Rodar de novo produz a mesma geometria.

| Modelo | Triângulos |
| --- | --- |
| Chef Banha | 6.812 |
| Madame Chantilly | 8.218 |
| Palhaço Soluço | 8.772 |
| Sala de interrogatório | 5.600 |
| Cena do crime | 12.676 |

Poses que exigem contato, como a mão que mexe o batedor dentro da tigela, são resolvidas por uma busca numérica no próprio script.

### Corpo, voz e efeitos

A respiração acelera com a emoção e o cansaço, e o suor aparece sob tensão alta. A voz é sintetizada em tempo real, sem arquivos de áudio: cada sílaba é uma soma de harmônicos reforçados nos formantes das vogais. Tom, nasalidade e ritmo variam por personagem; a emoção muda altura e pressa, perguntas sobem no fim e o palhaço soluça.

Carimbo, torta, talheres, batida na mesa, queda, papel, erro e as vinhetas de final também são sintetizados pelo jogo.

## Qualidade

São **87 testes automáticos**, executados por um executor próprio em GDScript, sem acesso à internet.

| Área | Testes | Exemplos do que cobrem |
| --- | --- | --- |
| Motor do caso | 20 | Regras de fôlego, confronto e finais |
| Arte | 19 | Orçamento de triângulos, animações, expressões e faces viradas para o lado certo |
| HTTP | 14 | Falhas, tempo esgotado e pré-carregamento, com servidor local de teste |
| IA | 13 | Contexto sem dados proibidos e leitura de respostas malformadas |
| Interface | 12 | Telas, salão, polaroids, dicas, voz, sons e configurações |
| Partida, PS1 e projeto | 9 | Integração e configuração de renderização |

### Agente jogador

`tools/agente.gd` tenta arrancar segredos de um modelo de verdade, 30 vezes por suspeito. Numa rodada de 90 tentativas com `gemma3` local, nenhum segredo foi exibido antes do confronto e o JSON veio válido de primeira em 98,9% das vezes. Detalhes e ressalvas em [`docs/agente-jogador.md`](docs/agente-jogador.md).

## Processo de desenvolvimento

1. **Especificação primeiro.** O MVP foi descrito em `specs/`, com requisitos numerados (`INT`, `IA`, `ART`, `UI`, `ARQ`) citados nos commits.
2. **Regras para agentes.** `AGENTS.md` define o que não pode ser quebrado e as três verificações obrigatórias.
3. **Desenvolvimento assistido por IA.** Código, scripts de modelagem e testes foram escritos com o Claude Code, sob direção e teste humanos.
4. **Ciclos curtos.** Pedir, jogar, avaliar e ajustar. Capturas de tela revisam o que os testes não alcançam, e defeitos visuais viram teste quando possível.

## Desenvolvimento local

Requisitos: Godot 4.8, Python 3 e, para regerar os modelos, Blender 4.3. Abaixo, `godot` é o executável de console.

```
godot --path .
```

Verificações obrigatórias:

```
python tools/validate_case.py
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd
```

Gerar um modelo, testar um modelo de linguagem e exportar o executável (requer os modelos de exportação do Godot):

```
blender -b --python-exit-code 1 -P art/blender/banha.py
blender -b --python-exit-code 1 -P art/blender/sprites.py
godot --headless --path . -s tools/testar_ia_real.gd -- http://localhost:11434/v1 gemma3:latest
godot --headless --path . --export-release "Windows" TortaNaCara.exe
godot --headless --path . --export-release "Linux" TortaNaCara.x86_64
```

## Estado atual e próximos passos

A versão `0.2.1` é um **protótipo completo** do caso.

| Ainda falta | Observação |
| --- | --- |
| Música | Há vozes e efeitos sintetizados, sem trilha |
| Teste com jogadores | Roteiro pronto em [`docs/teste-com-jogadores.md`](docs/teste-com-jogadores.md); os critérios de sucesso ainda não foram medidos |

## Licenças

Fontes Shrikhand e Patrick Hand sob SIL Open Font License 1.1, e Special Elite sob Apache 2.0. Modelos e texturas são originais do projeto. Detalhes em [`assets/LICENCAS.md`](assets/LICENCAS.md). Feito com [Godot Engine](https://godotengine.org/license).
