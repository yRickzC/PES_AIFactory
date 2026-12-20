# Update 0.116 — Cargueiro intergaláctico

## Objetivo

Conectar a expansão 0.115 a uma linha de logística que atravesse o buraco negro. O jogador deve conseguir encontrar, inspecionar, perseguir e interceptar uma remessa com origem industrial e destino que realmente precise da carga.

## Lacuna confirmada

O universo tem duas galáxias ligadas por uma passagem navegável, mas os cargueiros atuais ainda percorrem ciclos locais fixos. O cargueiro de placas liga o cinturão ao estaleiro da primeira galáxia; a entrega de combustível liga a refinaria inicial ao mesmo estaleiro. Nenhuma carga usa a passagem ou atende um consumidor na segunda galáxia.

## Escopo e decisões

- Preservar os ciclos e IDs das rotas locais existentes. A nova remessa usa identidade própria derivada da seed e não altera manifestos ou históricos antigos.
- Criar uma rota entre corpos orbitais existentes em galáxias diferentes e derivar o caminho exclusivamente das conexões reais do grafo, incluindo a passagem por buraco negro. Não teleportar a nave nem inventar uma aresta direta.
- Usar uma cadeia industrial curta já existente: minério de ferro, fundição e placas de ferro. A origem precisa ter produção/estoque rastreável; a chegada atende uma demanda de reparo de naves em um posto orbital da segunda galáxia.
- Modelar o posto receptor como consumidor de carga com capacidade limitada. A entrega diminui a demanda e aumenta o estoque uma única vez; não criar placas, crédito ou combustível grátis. Interceptação encerra a remessa sem atender o destino.
- Fazer o cargueiro avançar por trechos reais da rota a partir do relógio do mundo, sem depender de manter a tela orbital aberta. Expor apenas sua posição e estado atuais no mapa/diário.
- Reutilizar a inspeção, o computador da nave e o combate/abordagem existentes. O histórico mostra origem, destino, produção, motivo, manifesto, trechos percorridos e resultado. O jogador não gasta combustível próprio ao apenas inspecionar; viajar ou interceptar preserva a reserva de retorno.
- Persistir posição da remessa, manifesto restante, demanda e entrega processada. Saves antigos mantêm as remessas locais e começam a nova linha no ciclo atual, sem crédito de entregas anteriores.
- Manter controles legíveis por mouse, teclado e toque, com ícones e rótulos curtos; sem geração de arte ou áudio.
- Manter scripts e testes alterados abaixo de 400 linhas.

## Critérios de aceite

- Uma mesma seed produz os mesmos IDs, origem, destino, cadeia, demanda e caminho; o caminho contém a passagem do buraco negro e cada par de corpos adjacentes tem uma rota real.
- A quantidade enviada não ultrapassa a produção/estoque rastreado da origem nem a demanda/capacidade do destino.
- O cargueiro aparece somente no corpo correspondente à etapa calculada; o manifesto e o histórico refletem apenas o que aconteceu.
- Uma chegada entrega a carga exatamente uma vez, inclusive após avançar vários ciclos, salvar e carregar. Estoque e demanda respeitam seus limites.
- Uma interceptação ou saque parcial não duplica itens nem entrega a carga ao destino; as regras existentes de módulos, munição, espaço no porão e combustível de retorno continuam válidas.
- A rota, o diário, a inspeção e a abordagem continuam utilizáveis em desktop, 320×568, 390×844 e 480×320.
- A suíte completa, gameplay smoke, exports Android/Web/Windows e Pages passam antes de marcar estável.

## Tarefas

### Documentação

- [x] Registrar a lacuna depois da primeira rota intergaláctica de 0.115 e enviar este plano para `master` antes do código.
- [x] Atualizar a matriz de cobertura e marcar o 0.115 estável com o Actions e o commit do código.

### Produção

- [x] Adicionar a rota de cargueiro intergaláctica sem substituir os ciclos locais.
- [x] Ligar origem, produção, estoque, demanda do posto orbital da segunda galáxia e limite de entrega.
- [x] Integrar caminho, posição, evento, manifesto, computador e interceptação à passagem por buraco negro.
- [x] Persistir remessa e estado do consumidor sem entregar novamente após save/load.
- [x] Adaptar os controles necessários e manter arquivos abaixo de 400 linhas.

### Verificação e entrega

- [x] Cobrir determinismo, adjacência de rotas, produção, demanda, entrega única, cargas parciais, interceptação e migração de save.
- [x] Rodar a suíte completa e `graphify update .`; corrigir falhas.
- [x] Confirmar gameplay smoke, exports Android/Web/Windows e Pages no Actions.
- [x] Conferir a publicação em desktop e retrato touch; validar o painel orbital nos três tamanhos compactos pela suíte Godot.
- [x] Fazer o push do código em `master`; só iniciar o pacote seguinte depois de o workflow ficar verde.

## Registro de execução

Plano enviado após a revisão visual da interface publicada e a estabilidade do 0.115. A implementação conecta a mina/fundidora do cinturão ao estaleiro de reparo da segunda galáxia por arestas reais e pela passagem de buraco negro. A demanda é limitada a 12 placas, a origem produz 4 por ciclo e cada 2 entregues registram um reparo; a chegada reduz a demanda uma vez. Inspeção, histórico, canhão, cápsula de abordagem, manifesto parcialmente saqueado e migração do save v59 têm cobertura na suíte. A revisão encontrou o rodapé orbital largo demais no celular: agora ele usa a escala CSS do HUD, quebra as quatro ações em duas colunas e deixa o mapa e os destinos roláveis. O resumo compacto mantém minério local, carga G2, demanda e combustível da refinaria em duas linhas; os botões ficam com alvo de toque mínimo de 44 px em landscape curto. Após reproduzir e corrigir o overflow do Actions `50679077023`, os 49 grupos passaram no Godot 4.4.1. Actions `50681576144` passou o smoke test, Android/Web/Windows e Pages. A página publicada respondeu HTTP 200 em desktop e mobile, apresentou o canvas esperado e não teve erros JavaScript. O 0.116 fica estável no commit `0c23895`; a revisão da tela inicial registrou a barra de construção mobile cortada na lateral para o próximo pacote.
