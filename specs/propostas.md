# Propostas de mudança nas specs (aguardam decisão)

Achados da etapa 1. O código segue a spec atual, salvo onde indicado.

1. **Emoções e gestos (aplicado em 28/12):** as listas entraram nas regras fixas, sem `derrubar_garfos`, cujo nome contém um segredo. Em 54 respostas do `gemma3`, 22 vieram com emoção ou gesto (contando as 2 falas reserva entre as demais) e 1 escreveu o gesto dentro da fala.
2. **Quase confissão (aplicado em parte, 28/12):** as regras proíbem insinuar ato contra o Barão. Nenhum "eu matei" nas 54 respostas, mas o modelo ainda disse "a torta foi um acidente". A regra no prompt não garante; o filtro IA-13 não cobre esse tipo de frase.
3. **Invenções do modelo:** apareceu "o Barão odiava tortas", que não existe no caso. Observar no Portão 1 (critério 4 da visão).
4. **IA-03 e IA-12:** com o limite de 12 s e uma repetição, o jogador pode esperar 24 s antes da fala reserva. Proposta: não repetir quando for tempo esgotado.
5. **IA-12, chave recusada:** a spec não diz se o fôlego volta. O código devolve.
6. **UI-05:** "o segredo ao lado" não diz qual texto. O caderno mostra a fala de `ao_refutar`, porque `fato` é escrito para a IA, em segunda pessoa.
7. **Regra 5 do `AGENTS.md`:** as regras fixas citam "o Barão", então ficaram em `data/prompt_suspeito.txt`, fora do código.
