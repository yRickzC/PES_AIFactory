# Update 0.119 — Feedback de construção touch

## Origem

Na revisão do 0.118, a grade móvel de construção apareceu inteira, mas os 12 botões ficam só com ícones abaixo de 78 px. O botão selecionado ganha destaque, porém o tooltip com nome e custo não aparece por toque, e o texto longo da seleção é encurtado na HUD. Um jogador novo ainda pode não saber o que selecionou nem o que falta para construir.

## Pesquisa e decisões

- Reutilizar a pesquisa registrada em [0.113](update-0.113-auditoria-usabilidade.md): ícone familiar, rótulo curto e feedback imediato após a ação.
- Não repetir pesquisa pública nem gerar arte. Os ícones de construção e os botões de 44–48 px já existem.
- Manter os botões icon-first. Ao selecionar, usar o estado destacado do ícone e a área de status existente para mostrar nome curto, custo e uma instrução curta de posicionamento.
- Preservar mensagens de erro e clima; falta de material deve continuar visível e não ser substituída pelo resumo da seleção.
- Não alterar fabricação, custos, comportamento desktop, mochila ou os 12 atalhos.

## Escopo

- No touch, ao selecionar uma construção, mostrar nome curto e custo no status da HUD; mostrar também que o terreno recebe o toque para posicionar.
- Ocultar o resumo quando a seleção for cancelada ou mudar para outra ação.
- Manter o ícone selecionado destacado e os tooltips existentes no desktop.
- Cobrir tela estreita 320×568, retrato 390×844 e landscape 480×320, inclusive nomes e custos que possam quebrar em duas linhas.

## Tarefas

### Documentação

- [x] Registrar o achado do teste ao vivo e manter a referência às fontes já pesquisadas.
- [x] Fechar o 0.118 com evidência de suíte, exports e inspeção publicada.

### Produção

- [x] Substituir o resumo truncado da seleção por nome curto, custo e instrução de posicionamento na HUD touch.
- [x] Manter seleção visual do ícone ativo e mensagens de falta de recursos.
- [x] Preservar texto e tooltips no desktop sem alterar as receitas.

### Verificação e entrega

- [x] Testar seleção, troca e cancelamento de construção em touch.
- [x] Confirmar visualmente que nome, custo e instrução cabem em 320×568, 390×844 e 480×320.
- [x] Confirmar pela suíte que falta de material continua visível e que a mensagem muda ou some conforme a seleção.
- [x] Rodar a suíte local completa (50 grupos), atualizar Graphify e Actions com exports Android/Web/Windows e Pages.
- [x] Revisar a página publicada sem erros de runtime.

## Critério para passar

Ao tocar num dos 12 atalhos, o jogador vê qual ícone ficou ativo, seu nome curto, o custo e onde tocar para posicioná-lo. A informação permanece legível nas três telas mobile, some ao cancelar a seleção, e mensagens de erro de materiais continuam tendo prioridade. O desktop mantém seus nomes e tooltips atuais.

## Registro da entrega

- Código: `f1dc583` na `master`.
- Suíte local: 50 grupos passaram no Godot.
- Actions run `50712747592` (execução 298): smoke, exports Android/Web/Windows e Pages passaram.
- Web publicado: HTTP 200, sem erros JavaScript, revisão visual com seleção ativa em 320×568, 390×844 e 480×320.
