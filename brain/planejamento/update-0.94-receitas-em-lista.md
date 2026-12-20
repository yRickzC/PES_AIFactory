# Update 0.94 — Receitas em lista

## Origem

Depois da revisão visual do 0.93, o usuário esclareceu que referências servem de inspiração e não devem ser copiadas ao pé da letra. A mochila precisa continuar arrastável; receitas podem aparecer em lista, no estilo de organização industrial do Factorio. Armaduras e acessórios no painel da mochila já foram entregues no 0.92.

## Objetivo

Trocar a seleção de receitas em grade e a prévia visual de bancada 2×2 por uma interface própria de lista. O jogador escolhe uma receita, confere ingredientes e custo, e fabrica pelo botão da receita. Preservar as receitas, itens, efeitos, equipamento e save v57 atuais.

## Escopo fechado

- Mostrar receitas em linhas verticais roláveis, com ícone, nome, ingredientes e quantidade disponível/faltante.
- Indicar se a receita pode ser fabricada e dar feedback claro quando faltarem materiais. Uma ação de fabricar usa a receita existente, sem grade manual de ingredientes.
- Remover a apresentação 2×2 que sugere uma bancada Minecraft e a grade de botões da aba Receitas. Usar a identidade visual verde e pixel art já aprovada, sem copiar a aparência literal de outro jogo.
- Manter a mochila 9×3 e a barra rápida com drag-and-drop no desktop, seleção por toque no mobile, divisão de pilhas, salvamento da ordem e os slots de cabeça, peito, pernas e três acessórios.
- Manter os seis espaços de equipamento visíveis enquanto a mochila estiver aberta; as receitas ficam numa aba própria para não comprimir os itens.
- Fazer a lista funcionar em desktop e celular retrato, com rolagem e alvos de toque legíveis. Não alterar receitas, bônus ou economia.
- Save permanece v57; esta mudança é somente de apresentação e interação de fabricação.

## Tarefas

### Documentação

- Registrar a distinção: inventário arrastável; receitas selecionadas em lista; equipamento em slots próprios.
- Publicar este plano antes de alterar código.

### Produção

- Substituir a grade de receitas e a prévia 2×2 por uma lista vertical com nomes e ingredientes.
- Ligar cada linha ao método de fabricação existente e atualizar materiais disponíveis ao selecionar/fabricar.
- Tratar receitas de ferramentas, fábrica, armadura e acessórios sem remover nenhuma opção.
- Manter arquivos GDScript abaixo de 400 linhas; extrair a apresentação em helper se necessário.

### Verificação e entrega

- Conferir todas as receitas existentes, custo, estado fabricável e consumo correto.
- Testar mochila arrastável e slots de equipamento antes e depois de trocar de aba.
- Testar seleção e rolagem da lista no desktop e no mobile 390×844; confirmar que ícones, nomes e custo não cortam.
- Rodar suíte completa, Graphify, smoke, exports Android/Web/Windows e Pages.
- Publicar a documentação antes do push do código; avançar para o próximo update após Actions verde.

## Fora deste pacote

- Alterar árvore de progressão, custos, atributos ou equilíbrio das receitas.
- Refazer a mochila, mudar quantidade de slots ou remover equipamento.
- Imitar fielmente a interface de Factorio, Minecraft ou Terraria.
- Declarar 1.0 enquanto os demais itens da visão original ainda estiverem abertos.

## Critérios de saída

- Receitas aparecem em lista selecionável, não numa grade de bancada.
- O botão de uma receita fabrica o item correto e respeita materiais disponíveis.
- Mochila mantém drag-and-drop, pilhas e ordem; equipamento mantém os seis slots e bônus.
- A lista e a mochila cabem no desktop e mobile; suíte, exports e Pages passam.

## Estado

Estável em `master` no código `9934974`, após o plano `e441459`. A suíte completa local passou; Actions `50578270663` passou smoke, Android, Web, Windows e Pages. A lista e a mochila foram inspecionadas em desktop 1280×720 e mobile 390×844; canvas presente e sem erros JavaScript. A lista rola no celular, as linhas têm área de fabricação própria, e a aba da mochila mantém a grade 9×3 e os seis slots de equipamento.
