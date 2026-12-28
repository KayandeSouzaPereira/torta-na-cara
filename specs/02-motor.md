# SDD 02 — Motor do interrogatório

Lógica pura, sem nós de cena e sem rede. Tudo aqui é determinístico e testável em modo headless.

## Estado

| Campo | Início | Observação |
| --- | --- | --- |
| `provas` | provas com `inicial: true`, conforme coletadas no salão | nunca se perdem |
| `depoimentos` | vazio | cada um está `anotado` ou `refutado` |
| `folego[suspeito]` | 8 | um por suspeito |
| `credibilidade` | 5 | única para a partida |
| `fatos[suspeito]` | vazio | segredos já revelados |
| `historico[suspeito]` | vazio | perguntas e respostas |
| `fase` | `investigacao` | `investigacao`, `acusacao` ou `final` |

## Requisitos

### Entrada na sala

- **INT-01** QUANDO o jogador encontra um suspeito pela primeira vez, ENTÃO o depoimento de `abertura` é exibido e anotado, sem gastar fôlego.
- **INT-02** O interrogatório só abre depois que as 5 provas iniciais foram coletadas.

### Pergunta livre

- **INT-03** QUANDO uma pergunta é enviada, ENTÃO o fôlego do suspeito cai 1. Pergunta vazia ou só com espaços é ignorada sem custo.
- **INT-04** QUANDO a pergunta contém palavra-chave de um tópico com depoimento ainda não anotado daquele suspeito, ENTÃO o texto do depoimento é exibido e anotado **sem chamar a IA**. A comparação é por palavra inteira, sem acento e sem diferenciar maiúsculas. Se houver mais de um tópico, vale o primeiro na ordem do JSON.
- **INT-05** SENÃO, a IA é chamada. Se ela devolver um `topico` válido e ainda não anotado para aquele suspeito, a `fala` é descartada e vale o texto do depoimento, como em INT-04.
- **INT-06** SENÃO, a `fala` é exibida e nada é anotado.
- **INT-07** ENQUANTO uma resposta está pendente, enviar pergunta, confrontar, trocar de suspeito e acusar ficam bloqueados.

### Fôlego

- **INT-08** QUANDO o fôlego chega a 0, ENTÃO, depois da resposta, os depoimentos de `topico` ainda não anotados do suspeito são exibidos e anotados num desabafo. Assim ninguém fica travado.
- **INT-09** COM fôlego 0, perguntas são recusadas com o texto `recusa`. Confrontos continuam permitidos.

### Confronto

- **INT-10** O jogador escolhe um depoimento `anotado` do suspeito atual e uma prova que possui.
- **INT-11** SE a prova está em `refutado_por`, ENTÃO o depoimento vira `refutado`, a reação de `ao_refutar` é exibida, `fato` entra em `fatos[suspeito]`, provas e depoimentos são liberados e o fôlego sobe 3, até o máximo de 8.
- **INT-12** SENÃO, a credibilidade cai 1 e é exibida uma das `reservas` do suspeito. Vale também para depoimento verdadeiro.
- **INT-13** Um par depoimento e prova que já falhou fica marcado e não pode ser repetido.
- **INT-14** Confronto nunca chama a IA.
- **INT-15** QUANDO a credibilidade chega a 0, ENTÃO o delegado encerra a investigação e a fase vira `acusacao`, sem volta.

### Acusação

- **INT-16** O jogador pode acusar a qualquer momento após INT-02, com confirmação, pois há uma única tentativa.
- **INT-17** A acusação tem um suspeito e no máximo uma prova por categoria, só entre as que o jogador possui. Categoria vazia é permitida.
- **INT-18** O final segue a tabela de `01-caso.md`, com `minimo_para_condenar` lido do JSON.

## API

```
class_name MotorCaso extends RefCounted

func carregar(caso: Dictionary) -> void
func coletar_prova(id: String) -> bool
func entrar(suspeito: String) -> Array[Evento]
func perguntar(texto: String) -> ResultadoPergunta      # RESOLVIDA, PRECISA_IA ou RECUSADA
func aplicar_resposta_ia(resposta: RespostaIA) -> Array[Evento]
func confrontar(depoimento: String, prova: String) -> Array[Evento]
func acusar(suspeito: String, provas: Dictionary) -> String  # perfeito, bom, fraco ou errado
```

`Evento` descreve o que mostrar: `FALA`, `ANOTADO`, `REFUTADO`, `PROVA_LIBERADA`, `CREDIBILIDADE`, `FOLEGO` ou `FASE`. A interface só reage a eventos.

`ResultadoPergunta` tem `status` e `eventos: Array[Evento]`, com a fala do depoimento ou da recusa.
