# Update 0.43 — Bronze para locomotivas

## Objetivo

Dar uma aplicação prática ao estanho do catálogo periódico e ampliar a cadeia de ligas sem criar máquinas novas: cobre e estanho viram bronze na fundidora, e barras de bronze entram no custo de uma locomotiva de carga.

## Origem e decisões de escopo

- **Visão do usuário:** os 118 elementos precisam ter aplicações úteis, os planetas podem variar seus recursos, e a fábrica deve oferecer rotas claras sem receitas longas demais.
- O Update 0.42 já estabeleceu receitas alternativas de condutores; o Update 0.43 abre outra família de matéria-prima com uma liga curta.
- Uma receita manual de fundidora usa 2 minérios de cobre e 1 minério de estanho para produzir 1 barra de bronze.
- No modo automático, a fundidora escolhe bronze quando existe um lote completo; a seleção manual mantém o jogador no controle quando há receitas concorrentes.
- Duas barras de bronze passam a compor o custo da locomotiva, junto aos 4 aços e 2 circuitos existentes. A liga funciona como material de engrenagem/acionamento e ganha uma finalidade industrial direta.
- `bronze_bar` entra no fim da lista de armazenamento para manter estáveis os índices de filtro e saída automática já salvos.
- A atualização acrescenta `bronze_bar` ao inventário e migra saves v33 para v34, inicializando o item novo em zero sem mexer nas construções e rotas existentes.
- Sem máquina ou subproduto novo; preservar as receitas atuais de cobre, ferro, aço, wafer, alumínio e nichrome.

## Escopo fechado

- Adicionar a receita selecionável `bronze_bar` à fundidora: 2 `copper_ore` + 1 minério de estanho do catálogo (`element_050_sn_ore`) → 1 barra.
- Reconhecer o lote completo em seleção manual e no modo automático, sem consumir cobre ou estanho parcialmente quando faltar material ou espaço de saída.
- Dar ao bronze nome, estoque, filtro, esteira, depósito, trem e ofertas de compra/venda.
- Cobrar 2 barras de bronze ao instalar uma locomotiva, mantendo os materiais e os requisitos de rota existentes.
- Atualizar os indicadores de receita da fundidora e o texto de custo da locomotiva.
- Persistir o novo estoque no save v34; migrar v33 adicionando `bronze_bar: 0` e preservando saves antigos.

## Fora deste pacote

- Novas classes de locomotiva, velocidade, combustível ou layout ferroviário.
- Novas máquinas, minério de estanho processado em múltiplos estágios ou cadeia química complexa.
- Receitas de bronze para outros itens; primeiro validar a finalidade na locomotiva.
- Propostas do assistente fora da visão recebida, que só começam após a 1.0 estável.

## Tarefas

### Documentação

- [x] Registrar uso do estanho, receita, custo da locomotiva e critérios antes do código.
- [x] Atualizar o Brain com o estado estável 0.42 e este próximo pacote.
- [x] Publicar o plano em `master` (`6d86d49`) e confirmar Actions #100 verde antes de alterar código.

### Produção

- [x] Adicionar bronze à receita automática e manual da fundidora, incluindo badge e nome.
- [x] Integrar `bronze_bar` à locomotiva, inventário, mercado e logística existente.
- [x] Manter os índices dos depósitos e migrar saves v33 para v34.
- [x] Atualizar Graphify e revisar o diff.

### Verificação e entrega

- [x] Testar lote completo/incompleto, seleção manual/automática e saída bloqueada da fundidora.
- [x] Testar transporte, armazenamento, filtros, trem e comércio para barras de bronze.
- [x] Testar custo de locomotiva e garantir que uma rota inválida não consuma bronze nem os demais materiais.
- [x] Cobrir save v34 e migração v33, sem alterar receitas ou trens já existentes.
- [x] Rodar gameplay smoke e inicialização headless.
- [ ] Confirmar exports Android/Web/Windows e Pages no GitHub Actions.
- [ ] Fazer o segundo push de código em `master` e aguardar Actions verde.

## Critérios de saída

- Uma fundidora transforma exatamente 2 minérios de cobre e 1 de estanho em 1 barra de bronze.
- A fundidora não perde insumos em lotes incompletos nem quando a saída está bloqueada.
- A locomotiva exige e consome duas barras de bronze apenas quando uma instalação válida conclui.
- Bronze circula pelos depósitos, filtros, esteiras, trens e mercado sem perda.
- Saves v33 carregam com estoque de bronze zerado e preservam os demais dados; v34 salva as novas barras.
- Gameplay, exports e deploy passam no GitHub Actions.

## Registro de execução

- **Estado anterior:** Update 0.42 estável; código `8eafb16`/Actions #99.
- **Push documental:** `6d86d49`.
- **Actions documental:** run #100 verde para exports Android/Web/Windows e Pages.
- **Verificação local:** gameplay smoke, migração v33/v34, `git diff --check` e inicialização headless passaram.
- **Push de código e Actions:** pendentes.
