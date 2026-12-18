# Update 0.9 — Trabalho e autonomia dos moradores

## Origem e escolhas

### Visão do usuário

Moradores têm profissões e rotinas. O jogador deve poder colocá-los para trabalhar na fábrica e aproveitar as bancadas ligadas às profissões. A vila também pode ser dominada, mas a rota de trabalho forçado traz consequências sociais como fuga e sabotagem. Os habitantes precisam continuar com rotinas simples e relações persistentes.

### Proposta do assistente para esta fatia

- Começar com um único posto cooperativo: o ferreiro da vila opera uma fundidora construída pelo jogador.
- Usar a conclusão do pedido do ferreiro e a relação positiva já existente como consentimento/contrato. Isso aproveita sistemas do update 0.5 sem inventar salário ou moeda.
- Dar um benefício mensurável, mas limitado: 50% mais velocidade enquanto o ferreiro está no posto e no horário de trabalho. Não produzir itens de graça.
- Implementar e testar esse contrato antes de adicionar coerção, fuga e sabotagem. A rota sombria permanece no roadmap e não é descartada.

## Estado atual observado

- A vila cria moradores com identidade e seed estáveis; os papéis atuais são agricultor, ferreiro, comerciante e batedor.
- Cada morador tem casa, posto de trabalho, convivência, fase do dia, estado da rotina, pedido e relação.
- O ferreiro pede duas placas de ferro; completar o pedido acrescenta 20 de relação e 10 de reputação. Intimidar pode torná-lo hostil e abandonar o pedido.
- A fundidora recebe minério pela esteira e transforma uma unidade em placa a cada 2,2 segundos.
- O save v8 já serializa posição, rotina, relação, abrigo, pedidos e estado dos moradores; fábrica e veículo também persistem.
- O Graphify orienta a navegação do Brain, mas o extrator instalado não indexa GDScript. As referências de implementação foram confirmadas diretamente nos pontos correspondentes.

## Escopo fechado

### Contrato e posto

- Adicionar `P` para contratar ou dispensar o ferreiro próximo; manter `E` para conversa/pedido e `K` para intimidação.
- Permitir contratação somente depois que o pedido do ferreiro estiver concluído, com relação mínima 20 e sem hostilidade. A conclusão do pedido já entrega esse requisito naturalmente.
- Associar o ferreiro à fundidora livre mais próxima dentro de 10 tiles do posto original. Cada morador e cada máquina podem ter no máximo uma associação.
- Se não houver fundidora livre no alcance ou as condições sociais não forem atendidas, explicar o motivo e não alterar o estado.
- `P` alterna contratação e dispensa. A contratação escolhe a fundidora livre mais próxima; pressionar `P` de novo limpa a associação. Não há troca direta entre máquinas neste pacote; desmontar a fundidora associada também libera o contrato.

### Rotina e efeito de produção

- Durante a fase de trabalho, o ferreiro caminha até uma posição adjacente à fundidora e muda para o estado `working` depois de chegar.
- Fora do trabalho, mantém rotina de casa e convivência. Durante abrigo, hostilidade ou afastamento do posto, não acelera a fábrica.
- A fundidora associada trabalha com multiplicador 1,5 somente quando o ferreiro está no posto. Não acelera outras máquinas, não adiciona produtos e não acumula múltiplos bônus.
- Mostrar no HUD o nome do funcionário, o posto e se o bônus está ativo; indicar `P` para contratar/dispensar.

### Persistência e migração

- Salvar o identificador/célula da fundidora associada no estado do ferreiro.
- Atualizar para save v9. Um save v8 carrega com todos os moradores sem associação e mantém os demais dados.
- Se a fundidora associada não existir ao carregar ou for desmontada, limpar a associação sem apagar o morador.
- Preservar veículo, fábrica, relações, pedidos, rotina, catálogo de criaturas e batalha de criaturas.

## Fora deste pacote

- Trabalho forçado, fuga, sabotagem, dominação e retaliação; seguem no plano futuro e exigem uma fatia própria.
- Agricultores em lavouras, comerciantes em rotas de venda, batedores em expedições e vários trabalhadores por máquina.
- Salário, moeda nova, pathfinding global, logística entre regiões, trens e trabalhadores em naves.
- Simulação detalhada de moradores distantes ou atualização de decisão a cada quadro.

## Tarefas

### Documentação

- [x] Registrar a visão do usuário e o estado atual dos moradores e da fundidora.
- [x] Delimitar um contrato cooperativo e manter a rota de coerção para uma versão posterior.
- [x] Publicar este plano em `master` antes do código.
- [x] Registrar o Update 0.8 como estável: código `b4361ca`, Actions run #29.

### Produção

- [x] Implementar associação/desassociação pelo ferreiro e validação do pedido/relação.
- [x] Integrar o posto à rotina diária do morador.
- [x] Aplicar o multiplicador 1,5 apenas enquanto o ferreiro estiver trabalhando na fundidora.
- [x] Limpar a associação ao desmontar a máquina e atualizar save v9/migração v8.

### Critérios de saída

- [x] Contratar só após pedido concluído e relação mínima 20; rejeitar hostilidade e falta de fundidora.
- [x] Verificar horário de trabalho, bônus 1,5 ativo, pausa fora do posto/horário, abrigo, ameaça e retorno à rotina normal.
- [x] Verificar que um minério rende exatamente um produto e que o bônus só usa a fundidora associada.
- [x] Dispensar e desmontar a fundidora sem deixar referência quebrada.
- [x] Salvar/carregar associação v9; migrar save v8 sem perder vila, fábrica, criaturas ou relações. A cobertura de veículo permanece nas verificações regressivas existentes.
- [x] Rodar Graphify, importação Godot, suíte de gameplay e smoke local.
- [ ] Fazer o segundo push de código em `master`; confirmar Actions verde para smoke, Android, Web, Windows, uploads e Pages.

## Verificação local

- O push documental `f197676` passou no Actions run #30: smoke, exports Android/Web/Windows, uploads e Pages.
- O importador Godot, `tests/verify_game.gd` e o smoke headless passaram na workspace para a implementação local.
- O segundo push `ab2a772` passou no Actions run #31: smoke, exports Android/Web/Windows, uploads e Pages.
- O teste de migração v8 preserva vila, relações, fundidora, companheiro e veículo; o contrato novo começa vazio.
- A etapa está estável; o próximo plano começa no Update 0.10.

## Registro de execução

- **Push documental:** `f197676`, antes do código; Actions run #30 verde.
- **Push de código:** `ab2a772` em `master`.
- **Actions:** run #31 verde, incluindo smoke, Android, Web, Windows, uploads e Pages.
- **Resultado:** Update 0.9 estável.
