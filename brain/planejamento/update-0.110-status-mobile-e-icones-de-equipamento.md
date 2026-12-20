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
- [x] Publicar este plano antes de editar código em `2c1772e`.

### Produção

- [x] Reduzir o status mobile sem perder mensagem curta de colheita, ação contextual ou vida/bioma.
- [x] Desenhar ícones 16×16 para cabeça, peito, pernas e acessórios e usar ícone mais rótulo curto nos seis slots vazios.
- [x] Cobrir responsividade, nomes, tooltips e slots equipado/vazio em regressão; manter movimento por toque e arraste na suíte anterior.

### Verificação e entrega

- [x] Rodar a suíte local: as 44 verificações passaram; executar `graphify update .`.
- [x] Conferir no Web publicado 1280×720, toque 390×844 e 480×320; objetivo e feedback `+1 pedra` cabem, ícones aparecem nos seis slots vazios, inventário abre e as páginas responderam sem erro JavaScript.
- [x] Confirmar Android, Web, Windows e Pages no Actions `50638844753`.

## Critério para passar

Estável no código `329fecc`; Actions `50638844753` passou smoke, Android/Web/Windows e Pages. A suíte local passou 44 verificações. No Web ao vivo, o status mobile mostra vida/bioma e instrução de coleta curta; após toque em pedra, exibe `+1 pedra`. A mochila mostra ícones pixel art para os seis slots vazios, com rótulos curtos; drag/drop desktop e mover por toque continuam funcionando. Desktop 1280×720, toque 390×844 e compacto 480×320 abriram sem erro JavaScript. O próximo gap está no painel de diálogo de NPC em telas touch estreitas; o jogo segue abaixo da 1.0.
