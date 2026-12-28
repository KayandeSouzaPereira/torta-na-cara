# Propostas de mudança nas specs (aguardam decisão)

Achados da etapa 1. O código segue a spec atual, salvo onde indicado.

1. **SDD 03, regras fixas:** o modelo não recebe a lista de emoções e gestos válidos. No teste com `gemma3`, todas as respostas exibidas saíram `neutro`/`nenhum`. Proposta: acrescentar as duas listas ao modelo de regras, antes da T07.
2. **IA-13:** o filtro só pega "matei" e "assassinei". No teste, um inocente disse "eu fiz isso! Eu derrubei a torta!". Proposta: ampliar as variações ou reforçar a regra no prompt.
3. **Invenções do modelo:** apareceu "o Barão odiava tortas", que não existe no caso. Observar no Portão 1 (critério 4 da visão).
4. **IA-03 e IA-12:** com o limite de 12 s e uma repetição, o jogador pode esperar 24 s antes da fala reserva. Proposta: não repetir quando for tempo esgotado.
5. **IA-12, chave recusada:** a spec não diz se o fôlego volta. O código devolve.
6. **UI-05:** "o segredo ao lado" não diz qual texto. O caderno mostra a fala de `ao_refutar`, porque `fato` é escrito para a IA, em segunda pessoa.
7. **Regra 5 do `AGENTS.md`:** as regras fixas citam "o Barão", então ficaram em `data/prompt_suspeito.txt`, fora do código.
