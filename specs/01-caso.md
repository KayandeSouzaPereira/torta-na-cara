# SDD 01 — Caso "Torta na Cara" (contém a solução)

> Fonte dos dados: `data/cases/torta_na_cara.json`. Se houver divergência, vale o JSON.

## Verdade

| Hora | O que aconteceu |
| --- | --- |
| 12h | No almoço de prova, o Barão põe ketchup no suflê do Chef Banha |
| 13h | Banha põe a torta no freezer para virar pedra |
| 20h | A festa começa |
| 21h10 | O Palhaço Soluço apaga a luz como parte do número. O roteiro estava na cozinha, então Banha sabia |
| 21h10 a 21h15 | Banha arremessa a torta pelo passa-pratos e perde a luva. Soluço rouba a prataria no bufê ao lado e leva a luva. Chantilly beija o garçom na despensa fria e arranca a etiqueta do freezer |
| 21h15 | A luz volta. O Barão está morto |
| 22h | A polícia chega. A torta derreteu por fora, mas o miolo segue gelado |

**Culpado:** Chef Bartolomeu Banha.

## Mentiras e o que as derruba

| Depoimento | Quem | Como surge | Prova que derruba | Libera |
| --- | --- | --- | --- | --- |
| D1 "Segurei a mão do meu marido" | Chantilly | abertura | Bigode com batom | **Etiqueta do freezer** |
| D3 "Fiquei no palco" | Soluço | abertura | Trilha de garfos | **Luva com chantilly** |
| D5 "Nem cheguei perto do passa-pratos" | Banha | abertura | Luva com chantilly | nada |
| D6 "A torta saiu fofinha do forno" | Banha | tópico torta | Torta gelada, laudo ou etiqueta | D7 |
| D7 "Qualquer um entra na cozinha" | Banha | após D6 | Etiqueta ou caderno | nada |
| D8 "O Barão amava minha comida" | Banha | tópico almoço | Ketchup de bolso | **Caderno do chef** |

D2 (Chantilly, sobre o ketchup) e D4 (Soluço, sobre a luz) são verdadeiros e servem de pista. Contestá-los custa credibilidade.

## Acusação

| Categoria | Prova correta | Vem de |
| --- | --- | --- |
| Arma | Etiqueta do freezer | confissão de Chantilly |
| Oportunidade | Luva com chantilly | confissão de Soluço |
| Motivo | Caderno do chef | raiva de Banha |

| Final | Condição |
| --- | --- |
| Perfeito | Banha e 3 categorias corretas |
| Bom | Banha e 2 categorias corretas |
| Fraco | Banha e 0 ou 1 categoria correta |
| Errado | Qualquer outro suspeito |

Banha só confessa no texto do final. Durante o interrogatório ele nega sempre.

## Garantias verificadas por `tools/validate_case.py`

- Toda mentira pode ser derrubada e toda prova pode ser obtida.
- O final perfeito é possível.
- O final bom é possível só com os depoimentos de abertura, em 2 confrontos.
- Nenhuma prova de acusação está disponível de graça.
- Nenhum segredo listado aparece no contexto inicial do próprio suspeito.

## Tom

Pastelão: exagero, orgulho ferido e consequência física boba. Sem sangue, sem crueldade e sem piada com aparência, gênero ou origem. A morte é tratada como desenho animado.
