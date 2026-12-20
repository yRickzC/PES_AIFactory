# Update 0.110 — Status mobile e ícones de equipamento

## Evidência que abriu este pacote

No 0.109, a página publicada foi conferida em desktop 1280×720, browser com toque emulado 390×844 e janela compacta 480×320. A mochila, o ajuste/reset de escala, receitas e movimentação de itens funcionaram. Ao colher uma pedra por toque, o feedback apareceu como `+1 pedra (3 restant…`; o objetivo inicial também quebrou em várias linhas e perdeu o final. Na mochila, os seis espaços vazios de cabeça, peito, pernas e acessórios ainda são botões de texto com `+`, sem silhuetas para explicar a função. O usuário pediu ícones claros e menos texto.

## Objetivo

Deixar o começo de jogo legível no telefone e tornar cada espaço de equipamento reconhecível visualmente, mantendo nome/tooltip, arraste desktop e seleção por toque.

## Escopo

- No HUD touch, priorizar vida e bioma e exibir objetivo/feedback de coleta em poucas linhas que caibam sem reticências que escondam a informação principal.
- Encurtar o cartão de status mobile para liberar terreno e manter sua área sem conflito com navegação e barra de construção.
- Criar silhuetas pixel art pequenas para cabeça, peito, pernas e acessórios; mostrar a silhueta nos espaços vazios e o item equipado no espaço preenchido.
- Manter rótulos curtos no toque e nomes/efeitos completos em tooltip e no estado acessível do botão; distinguir visualmente os três espaços de acessório.
- Preservar os seis espaços, bônus, inventário em grade, receitas, arraste desktop, mover por toque e todos os controles já configuráveis.
- Não adicionar conteúdo de jogo, mudar receita ou alterar a escala/posição de controles desktop.

## Tarefas

### Documentação

- [x] Registrar observações da build viva e fonte de cada lacuna.
- [ ] Publicar este plano antes de editar código.

### Produção

- [ ] Reduzir o status mobile sem perder mensagem curta de colheita, ação contextual ou vida/bioma.
- [ ] Desenhar ícones de slot compactos e usar ícone mais rótulo curto em cada estado de equipamento.
- [ ] Cobrir responsividade, nomes, tooltips, slot equipado/vazio e movimentação por toque/arraste em regressão.

### Verificação e entrega

- [ ] Rodar a suíte local e `graphify update .`.
- [ ] Conferir no Web publicado 1280×720, toque 390×844 e 480×320; testar status inicial, colheita, equipamento vazio/preenchido, fechar/abrir mochila e arrastar/mover slot.
- [ ] Confirmar Android, Web, Windows e Pages no Actions e abrir a revisão publicada sem erros JavaScript.

## Critério para passar

O objetivo/feedback cabe sem perder a ação principal; os espaços de equipamento ficam identificáveis sem depender de `Cabeça +`/`Peito +`; os nomes ainda podem ser encontrados sem hover no toque; os seis slots e o equipamento continuam operando nos dois métodos de entrada. A versão só fecha depois dos exports e da revisão visual publicada.
