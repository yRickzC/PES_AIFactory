# Update 0.12 — Mercado local

## Origem e decisão

- A visão do usuário inclui comércio em aldeias e postos, além de rotas de carga entre mundos no futuro. O jogo já tem um comerciante, pedidos de moradores, produção industrial e colheita renovável, mas nenhum mercado que dê valor de troca a esses excedentes.
- O Update 0.11 está estável; a fazenda cooperativa pode produzir comida sem o jogador estar no canteiro. O próximo passo é testar uma economia local pequena antes de criar uma rede espacial.
- A sincronização entre jazidas de superfície e veios subterrâneos já está implementada e testada; esta atualização não a duplica.

## Objetivo

Permitir que o jogador troque excedentes úteis com o comerciante da vila por créditos e use esses créditos para comprar provisões básicas. O mercado deve recompensar a produção sem substituir mineração, receitas industriais ou exploração como rotas de progressão.

## Escopo fechado

### Acesso e interface

- O comerciante só abre o mercado quando seu pedido está concluído, sua relação é pelo menos 20 e ele não está hostil, ameaçado ou se abrigando.
- O jogador precisa estar na superfície e a até 1,6 tile do comerciante.
- `O` abre ou fecha o mercado; `Tab` alterna entre comprar e vender; setas para cima/baixo selecionam uma oferta; `Enter` troca uma unidade; `Esc` fecha.
- Enquanto a banca estiver aberta, a interface mostra comerciante, créditos, nome e preço das ofertas, seleção atual e mensagens de erro/sucesso. A simulação inteira pausa — incluindo movimento, fábrica, rotinas e combate — até fechar o mercado.
- O menu é estado temporário de interface e sempre inicia fechado; a escolha atual não é persistida.

### Ofertas e equilíbrio

Os preços são fixos e cada confirmação troca uma unidade. A banca não simula estoque nem altera preços nesta versão.

| Ação | Item | Preço em créditos |
|---|---|---:|
| Comprar | Madeira | 4 |
| Comprar | Pedra | 4 |
| Comprar | Semente de cultivo | 5 |
| Comprar | Comida de campo | 4 |
| Vender | Comida de campo | 2 |
| Vender | Placa de cobre | 5 |
| Vender | Placa de ferro | 8 |
| Vender | Circuito | 16 |

- O inventário começa com zero créditos. A diferença de preço da comida impede arbitragem simples; produtos industriais pagam mais conforme o processamento já existente.
- A banca vende apenas materiais básicos, semente e alimento. Não vende minério, placas, circuitos, equipamentos, combustível ou itens que pulem uma etapa de progressão.
- A venda só funciona quando o jogador possui a unidade; a compra só funciona quando possui créditos suficientes. Operações inválidas não alteram saldo nem inventário.
- Os primeiros usos dos créditos são comprar materiais básicos ou alimento. Construções, máquinas e receitas não passam a exigir créditos nesta fatia.

### Save e compatibilidade

- Incrementar o save para v11 para registrar o novo campo `credits` no inventário.
- Um save anterior sem esse campo entra com zero créditos e mantém fábrica, vila, fazenda, veículos, criaturas, camada e progresso de dungeons.
- Saldo carregado é inteiro e nunca negativo; dados ausentes ou inválidos usam zero.

## Fora deste pacote

- Estoque limitado, demanda procedural, inflação, reputação comercial, contratos recorrentes e preço dinâmico.
- Comprar metais, máquinas, armas, acessórios, combustível ou naves; abrir novas rotas de progressão por dinheiro.
- Comerciantes adicionais, postos espaciais, nave cargueira, logística entre planetas, assalto a rotas e registro de manifestos.
- Vendas por lote, interface com mouse, áudio ou imagem gerada.

## Tarefas

### Documentação

- [x] Registrar a estabilidade do Update 0.11 e os resultados do run #35.
- [x] Conferir que a sincronização de depósitos entre superfície e caverna já existe, para não duplicar o sistema.
- [x] Definir a primeira cesta de ofertas, os preços e os limites contra compra sem saldo e venda sem item.
- [x] Publicar este plano em `master` antes de alterar código.

### Produção

- [x] Adicionar saldo de créditos ao inventário e compatibilidade de save v11.
- [x] Abrir a banca do comerciante somente depois do pedido e relação exigidos, respeitando proximidade e estado social.
- [x] Implementar lista de compra/venda, seleção por teclado e transação unitária com validação antes de alterar dados.
- [x] Mostrar os créditos e o resultado da transação no HUD sem encobrir os controles principais.

### Verificação e entrega

- [x] Testar acesso negado antes do pedido, longe do comerciante, em caverna, sob ameaça e com relação insuficiente.
- [x] Testar compra, venda, saldo insuficiente, item ausente, spread da comida e ausência de saldos negativos.
- [x] Testar save v11 e migração de save v10 sem créditos, preservando estado anterior.
- [x] Rodar Graphify, importação Godot, suíte de gameplay e smoke local.
- [x] Fazer o segundo push de código e confirmar Actions verde para gameplay, Android, Web, Windows, uploads e Pages (código `4c31808`, run #37).

## Critérios de saída

- Só o comerciante acessível e confiável libera o mercado; condições sociais ou espaciais inválidas não permitem negociar.
- Cada confirmação muda exatamente uma unidade e mantém inventário e créditos não negativos.
- A diferença entre comprar comida e revendê-la não permite lucro por repetição da mesma transação.
- A lista não compra recursos industriais que substituam mineração, fábrica ou chefes.
- Save v10 migra para v11 com zero créditos e sem perder o mundo ou seus sistemas existentes.
- A versão só fica estável depois dos testes locais e do workflow completo de Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.11, código `259dd23`, Actions run #35 verde.
- **Push documental:** `b42e876` em `master`, Actions run #36 verde para Android, Web, Windows, uploads e Pages.
- **Verificação local:** Graphify, importação Godot, gameplay com comércio e migração v10→v11 e smoke passaram.
- **Push de código:** `4c31808` em `master`.
- **Actions do código:** run #37 verde; gameplay, Android, Web, Windows, uploads e Pages concluídos.
- **Resultado:** Update 0.12 estável; o comerciante troca provisões e excedentes por créditos depois de estabelecer a relação.
