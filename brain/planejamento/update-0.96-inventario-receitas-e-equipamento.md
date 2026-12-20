# Update 0.96 — Inventário, receitas e equipamento

## Origem

O usuário esclareceu que as imagens de referência inspiram a aparência e a interação, sem exigir cópia literal de telas. A fabricação pode seguir uma lista como em Factorio; o inventário deve permitir arrastar e soltar como no Minecraft; o equipamento deve oferecer espaços de armadura e acessórios como em Terraria.

## Objetivo

Conferir e polir a interação entre mochila, receitas e equipamento em desktop e mobile, respeitando as referências como direção. Reutilizar os sistemas já estáveis do 0.92 e 0.94.

## Escopo fechado

- Preservar a mochila em slots com pilhas e a hotbar. Em desktop, arrastar itens entre espaços; em mobile, tocar para selecionar e tocar no destino. Trocas e retornos não podem perder itens.
- Preservar os slots de cabeça, peito, pernas e três acessórios. Mostrar claramente o item equipado, o tipo de espaço e os bônus; aceitar apenas peças compatíveis.
- Manter receitas numa lista rolável com custos, disponibilidade e botão próprio de fabricação. Não introduzir uma grade de crafting 2×2 ou 3×3.
- Usar ícones pixelados, cores e feedback coerentes com a identidade atual, com alvos de toque legíveis. Referências de outros jogos orientam a experiência, sem copiar a composição exata de seus painéis.
- Preservar o save v58, a ordem e as quantidades da mochila, os atalhos e os bônus atuais.

## Tarefas

### Documentação

- Publicar esta correção de entendimento antes do código.
- Manter a fabricação em lista separada da mochila e do equipamento.

### Produção

- Revisar os estados de seleção, origem, destino, troca e devolução de item na mochila e no equipamento.
- Melhorar os sinais visuais dos slots vazios, selecionados e ocupados, com foco em toque e leitura em telas pequenas.
- Preservar o painel de receitas com um botão por receita e mostrar claramente quando faltam materiais.

### Verificação e entrega

- Testar mover, trocar e dividir pilhas; equipamento compatível/incompatível; e retorno sem perda quando a mochila está cheia.
- Testar seleção por toque e destino em mobile, além de arrastar e soltar em desktop.
- Conferir que fabricar continua em lista, que os seis slots de equipamento permanecem visíveis e que os bônus aparecem corretamente.
- Rodar a suíte completa, Graphify, exports Android/Web/Windows e Pages; conferir UI em 1280×720 e 390×844.
- Publicar o código e só avançar depois que os checks e Pages ficarem verdes.

## Fora deste pacote

- Trocar a lista de receitas por uma grade de crafting.
- Copiar literalmente telas, molduras ou proporções dos jogos de referência.
- Acrescentar novos tipos de armadura, acessórios, armas ou receitas.

## Critérios de saída

- Mochila arrastável no desktop e utilizável por seleção/toque no mobile, com movimento e troca sem perda de itens.
- Armaduras de cabeça, peito e pernas e três acessórios equipáveis, com compatibilidade e bônus legíveis.
- Receitas em lista com custos, disponibilidade e ação de fabricação separada.
- Suíte, exports, Pages e conferência visual desktop/mobile passam.

## Estado

Planejado após o 0.95 ficar estável em `master` (`340ddd2`, Actions `50581701682`). Implementação começa depois deste plano documental.
