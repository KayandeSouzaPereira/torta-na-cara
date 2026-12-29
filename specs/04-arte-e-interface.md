# SDD 04 — Arte e interface

## Direção

PS1, não N64: textura pixelada, vértice tremendo e pouca cor. Festa cafona dos anos 70, com mostarda, vinho e verde-abacate, e chantilly branco como cor de destaque.

## Render

- **ART-01** Renderizador Compatibility. Janela de 960x720 (4:3).
- **ART-02** O 3D é desenhado num `SubViewport` de 480x360 e ampliado 2x com filtro *nearest*, sem anti-aliasing.
- **ART-03** A interface fica fora do SubViewport, em 960x720, para o texto continuar legível.
- **ART-04** Um shader `ps1.gdshader` arredonda os vértices para a grade de 480x360, com intensidade ajustável. Textura *affine* é opcional.
- **ART-05** Uma opção reduz o tremor para quem se sente mal com ele.
- **ART-15** O interrogatório é *noir*: sala na penumbra, um foco quente com sombra sobre o suspeito e o luar frio da persiana. Na sala há janela, mural do caso, relógio, arquivo, cabide e, na mesa, gravador, café, pasta e cinzeiro.
- **ART-16** Cada prova tem uma foto, `assets/provas/<id>.png`, gerada por `art/blender/provas.py`.
- **ART-17** Enquanto o suspeito fala, soa um blá-blá de sílabas sintetizadas pelo jogo, uma por grupo de vogais, até 28. O timbre vem do campo `voz` do suspeito no caso; a emoção muda tom e pressa, pergunta sobe no fim e o palhaço soluça.
- **ART-19** Com fôlego 0, o repouso do suspeito muda: a viúva desmaia e volta a si para se abanar, o palhaço soluça sem parar (com som) e o chef treme, enxuga a testa e vigia os lados. Recuperou fôlego, volta ao normal.
- **ART-18** Partículas: poeira no foco e fumaça do café na sala, gotas de suor com tensão alta, respingo de chantilly quando uma mentira cai e confete no título.
- **ART-14** A respiração acelera e aprofunda com a tensão (emoção, fôlego gasto e mentiras derrubadas). Cada suspeito pensa do seu jeito: leque no rosto, balão e creme batido no fuê.
- **UI-08** A ficha do topo mostra a emoção e a tensão do suspeito.
- **ART-13** *Cel shading*: a luz cai em faixas e um traço escuro contorna os volumes. Texturas de cores chapadas, com detalhe só onde identifica o objeto.

## Modelos

| Item | Triângulos | Textura |
| --- | --- | --- |
| Personagem | até 10000 | corpo 128x128 e rosto 256x128 |
| Salão | até 16000 no total | até 4 de 128x128 |
| Sala de interrogatório | até 12000 | 1 de 128x128 |
| Prova | até 2000 | 64x64 |

- **ART-06** O rosto é um plano com atlas de 4 colunas por 2 linhas, cada quadro com 64x64. Ordem: neutro, feliz, bravo, triste; nervoso, chocado, desconfiado, ofendido. Trocar a emoção é mudar o UV.
- **ART-07** Animações por personagem: `parado`, `falando`, `pensando` e uma para cada gesto. Gesto ausente cai em `parado`. Sem gesto, a emoção escolhe a reação e ela se alterna a cada fala (feliz ri ou comemora, nervoso treme ou se esconde). Toda fala mexe o corpo. Os braços dobram no cotovelo. Calmo, cada um se porta do seu jeito: o chef estufa o peito e alisa o bigode, a viúva se abana e ajeita o penteado, o palhaço murcha, mexe os dedos e soluça. Parado, cada um tem um tique: a luva, o leque e o soluço.
- **ART-08** Modelos são gerados por script, um por arquivo: `blender -b -P art/blender/<nome>.py`. A saída é `assets/models/<nome>.glb`. Rodar de novo gera a mesma geometria.
- **ART-09** Cada script também grava uma imagem de prévia em `art/previews/`, para revisão sem abrir o Blender.

- **ART-10** No interrogatório, o suspeito fica sentado numa cadeira, atrás de uma mesa, dentro da sala.
- **ART-11** Arrastar o mouse sobre o suspeito gira a vista em volta dele. Dois cliques voltam à vista de frente. Trocar de suspeito também.

- **ART-12** A tela de título mostra o salão com o Barão estendido no chão, torta na cara, sem sangue, e o nome do jogo numa fonte estilizada.

- **ART-20** O salão é 3D, de câmera fixa, com a porta da despensa, o passa-pratos, o bufê e o palco, e a festa interrompida: cadeiras tombadas, mesas postas, presentes, bandeirinhas, retrato e relógio. Cada prova inicial fica onde diz o campo `no_salao` do caso, com a própria pista pousada no chão e um marcador clicável ("?" antes, "ok" depois).

- **ART-21** Personagens e o Barão não têm juntas soltas: pescoço, ombros, cotovelos, quadril e joelhos se emendam, com uma bola no ponto em torno do qual cada peça gira.
- **ART-22** Velas, candelabros, balões, plantas e flores são *billboards*: desenhos em pixel, gerados por `art/blender/sprites.py`, que olham sempre para a câmera.

- **ART-23** No título e no salão, os investigados esperam sentados nos cantos, um garçom assiste ao fundo, e a luz é *noir*: luar azul, um foco sobre o corpo, um sobre cada suspeito e a chama dos candelabros.

## Silhuetas

- **Chantilly:** penteado em espiral, como cobertura de bolo, e leque.
- **Soluço:** magro, sapatos enormes e calça larga cheia de garfos.
- **Banha:** quase quadrado, chapéu de chef mais alto que o corpo e só uma luva.

## Telas

1. **Título:** Jogar, Configuração, Sair.
2. **Salão:** câmera fixa com 5 pontos clicáveis. Ao coletar todos, surge "Interrogar".
3. **Interrogatório:** suspeito no centro; embaixo, a fala e o campo de pergunta; no topo, fôlego do suspeito e credibilidade; na lateral, o caderno e os botões de suspeito.
4. **Caderno:** abas Depoimentos e Provas. Selecionar um de cada habilita "Confrontar".
5. **Acusação:** suspeito, três espaços de prova e confirmação.
6. **Final:** título, polaroid em preto e branco do desfecho, texto e "Jogar de novo".

- **UI-01** Fonte com todos os acentos do português, no mínimo 20 px, e licença que permita distribuição.
- **UI-02** Texto aparece letra a letra. Um clique completa.
- **UI-03** Enquanto a IA responde, o suspeito faz a animação "pensando" e o envio fica travado.
- **UI-04** Emoção e estado nunca são indicados só por cor.
- **UI-05** Depoimento anotado aparece com carimbo e som. Refutado aparece riscado, com o segredo ao lado.
- **UI-12** Prova que já derrubou um depoimento leva o carimbo "usada" no caderno, e a ficha dela diz qual. Ela continua selecionável.
- **UI-06** Na primeira vez no interrogatório, três dicas curtas: pergunte, só vale o caderno, confronte com provas.

- **UI-13** A polaroid do final aparece inclinada e se revela em 2 s.
- **ART-24** Cada final tem uma foto própria em preto e branco, em `assets/finais/<final>.png`, gerada por `tools/fotos_finais.gd`.
- **UI-10** A Configuração tem as abas IA, Vídeo (tela cheia, sincronização vertical, tremor) e Áudio (volume, voz dos suspeitos, ouvir um exemplo). Vale ao salvar.
- **UI-11** Na polaroid do salão a pista é um modelo 3D que gira sozinho e acompanha o arraste do mouse. No interrogatório, "Examinar de perto" abre a mesma vista, grande, com a descrição.
- **UI-09** As pistas aparecem como polaroids, no salão e na aba de provas. Ao clicar, a descrição é escrita letra a letra; um clique no texto ou outro na foto completa.
- **UI-07** A interface imita um dossiê de detetive: fichas, bloco de notas pautado com espiral e pasta. Anotações em letra à mão (Patrick Hand), títulos e carimbos em máquina de escrever (Special Elite).

## Som

Fala em murmúrio sintetizado, com tom por personagem. Efeitos de carimbo, soluço, garfo caindo, torta e batida na mesa, mais queda, papel, erro e as duas vinhetas de final, todos sintetizados por `scenes/sons.gd`. Tudo original ou com licença registrada em `assets/LICENCAS.md`.
