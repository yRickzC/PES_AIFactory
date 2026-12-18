# Propostas e riscos do assistente

Estas são propostas, não falas do usuário. Servem para tornar a visão viável, manter sistemas relacionados e evitar que uma ideia grande vire um protótipo impossível de concluir.

## Escopo do primeiro protótipo

Começar com uma fatia vertical de um planeta: terreno pequeno gerado por seed, personagem, coleta de poucos recursos, uma linha de produção curta, uma transição de caverna e um objetivo simples. O loop ideal é: explorar → coletar → automatizar → descobrir uma barreira → preparar o próximo passo. Não implementar espaço, cidade, coleção completa, PvP nem 118 receitas antes de validar esse loop.

Essa redução é de sequência, não de visão. O projeto continua orientado à combinação de indústria e aventura; versões posteriores adicionam camadas conforme os sistemas funcionam.

## Recomendações de design

1. **Origem dos eventos:** modelar eventos como consequências da simulação (rota, recurso, conflito ou relação) com uma apresentação procedural. Cada evento precisa de causa, opções de resposta e resultado persistente.
2. **Recursos equivalentes:** criar famílias de propriedades/receitas, como `condutor`, `combustivel_denso` ou `estrutura`, além dos nomes de minério. Isso permite planetas diferentes sem exigir receita alternativa escrita para cada planeta.
3. **Elementos da tabela:** manter catálogo de 118 elementos como objetivo final, mas representar cada elemento de acordo com uso real de jogo: minério, componente de liga, gás, composto, traço raro ou dado de composição. Não colocar os 118 na primeira versão.
4. **Sementes estáveis:** separar seed de mundo, gerador, espécie e facção. Versão do gerador junto ao save permite consertar algoritmos sem corromper partidas.
5. **Escada de inteligência:** criaturas ambientais usam necessidades e regras simples; predadores usam decisão local; NPCs ganham rotina e relação; estratégias complexas aparecem apenas perto do jogador. Isso reduz custo sem deixar os animais como figuras andando sem propósito.
6. **Adaptação de chefes:** medir hábitos em uma janela curta e escolher entre algumas contramedidas legíveis. Adaptar com aviso visual e cooldown; nunca aprender a neutralizar para sempre um estilo do jogador.
7. **Dungeons combinatórias:** criar sala inicial/final e um pequeno conjunto de módulos com portas compatíveis e tags de dificuldade. Gerar caminhos e layout com esses módulos evita salas aleatórias sem conexão funcional.
8. **Rede de cargueiros:** manter um grafo produtor → carregamento → rota → consumidor. O manifesto e o histórico são derivados desse grafo, de modo que investigar uma carga leva a locais existentes.
9. **Simulação por distância:** simular detalhes perto do jogador; resumir necessidades, trabalho e tráfego de entidades distantes em ticks menos frequentes. Recalcular visual e combate local quando o jogador chega.
10. **PvP:** primeiro provar combate e resultados determinísticos em uma máquina; depois testar um duelo pequeno com autoridade do servidor. Base livre persistente e invasões exigem regras de desconexão, proteção contra griefing e custo de servidor, então não devem surgir sem modo definido.
11. **Visual e som econômicos:** usar inicialmente formas geométricas, tilemaps simples e paleta curta. Dar prioridade a animações funcionais e efeitos de leitura. O usuário aprovou som em pequena quantidade; reaproveitar alguns efeitos curtos e evitar geração externa em lote de áudio ou imagem.
12. **Título:** manter nome de trabalho `PES_AIFactory` até uma rodada de nomes original, depois de provar o protótipo.
13. **Itens de apoio em batalhas de criaturas:** quando essa camada chegar, começar com um slot curto de consumíveis e poucos efeitos legíveis (por exemplo, cura ou bônus temporário). Em batalha em tempo real, limitar recarga e quantidade para a escolha do jogador importar sem virar spam de poção.
14. **Defesa urbana em uma fatia:** associar a primeira invasão a uma dungeon ativa dentro de uma distância curta. Dar aviso e oportunidade de resposta; se a vila não tiver estrutura defensiva, permitir dano limitado, mas não destruir a base do jogador nem bloquear o save.
15. **Veículo antes do trem:** introduzir um único veículo terrestre com papel claro de travessia e custo de combustível; guardar trem, carga automatizada e rede entre regiões para depois que o mapa criar uma necessidade real. Usar carbono do planeta inicial como combustível provisório cria uma escolha industrial, sem declarar que toda variante planetária terá o mesmo recurso.
16. **Intervenção pequena em batalha de companheiros:** manter o combate automático em tempo real e começar com uma ação ofensiva persistente por equipamento e um tônico de cura com recarga. A batalha continua enquanto o jogador decide usar o tônico; não multiplicar atalhos nem pausar o perigo.
17. **Tipos pequenos antes da taxonomia:** associar três afinidades às famílias de criaturas já existentes e usar um ciclo de vantagem com bônus de dano de apenas um ponto. Isso prova a leitura tática sem criar dezenas de espécies, estatísticas ou receitas antes de existir uma necessidade de balanceamento.
18. **Evolução legível sem arte nova:** manter a silhueta atual da criatura e usar uma segunda borda geométrica, além do ganho permanente de vida, para mostrar a evolução sem custo de geração de imagem.
19. **Um posto antes da economia de trabalho:** provar a rotina de uma pessoa em uma máquina existente e medir o efeito em produção antes de simular salários, vários cargos, coerção, fuga ou sabotagem.
20. **Uma cultura antes da fazenda automática:** validar semente → crescimento → colheita com uma fruta que já cura o jogador. A lavoura fica manual neste primeiro ciclo; medir duração, utilidade e renovação antes de adicionar trabalhador, irrigação, estoque de muitos alimentos ou novas culturas.
21. **Um fazendeiro antes da cadeia agrícola:** agora que o ciclo manual passou no jogo e nos exports, reutilizar o agricultor e o contrato social existentes para cuidar de um único canteiro. O NPC só deve plantar/colher durante o expediente e quando estiver fisicamente no posto; assim o trabalho fica legível e não produz em qualquer lugar ou horário.
22. **Mercado local antes da economia espacial:** reutilizar o comerciante e seu pedido já existente, liberando uma banca simples quando a relação estiver estabelecida. Dar à comida e aos produtos industriais um uso econômico, com preços fixos e diferença entre compra e venda; começar só com itens já úteis e manter minério avançado fora da prateleira. Validar primeiro esse ciclo local antes de simular estoque procedural, rotas de cargueiros ou preços entre planetas.
23. **Um fluido antes da química:** provar extração, transporte direcional, armazenamento com capacidade limitada e consumo por máquina usando apenas petróleo bruto. Um tubo carrega uma unidade; se a próxima peça estiver ocupada, cheia ou sem espaço no tanque, o fluxo espera sem perder recurso. O refino transforma duas unidades em combustível que dá três pontos de energia ao rastreador, dando à fábrica uma saída imediatamente útil. Deixar pressão, ramificações, subprodutos e outros fluidos para depois de validar esse circuito.
24. **Uma rede elétrica antes de eletrificar toda a fábrica:** usar um gerador com carga limitada e postes de alcance para energizar somente bomba extratora e refinaria. Carbono mantém o gerador ativo por uma unidade de tempo; combustível refinado dura três. Deixar mineração, esteiras, fundição, lavoura, baterias, tensão e cabos com perdas fora desta primeira rede para proteger a progressão mecânica já estável.
25. **Fechar o circuito do combustível com esteiras:** depois de validar a energia, permitir que a refinaria direcione o produto para uma esteira à frente e que o gerador consuma carbono ou combustível refinado transportado até ele. Se a correia ou o buffer não tiver capacidade, conservar a carga e pausar sem consumir insumos. Sem correia conectada, manter a saída no inventário para o uso manual no rastreador; não criar uma segunda receita nem um item de saída sem finalidade.
26. **Tratar nomes como identidade de mundo:** combinar sílabas e terminações a partir de uma seed e de uma família de espécie. Isso dá variedade sem manter milhares de nomes à mão; a seed precisa preservar o nome em save e catálogo. Colisões raras entre jogadores são aceitáveis até existir uma necessidade de unicidade global.
27. **Modelar retaliação por relações persistentes:** antes de simular NPCs hostis perseguindo o jogador por galáxias, representar o conflito como uma relação e um evento com facção, motivo, alcance e custo. Isso mantém a fantasia de consequência sem exigir que cada NPC simule uma viagem completa em tempo real.
28. **Manter buracos negros como infraestrutura de navegação controlada:** usar ligações entre escalas só quando o jogador tiver equipamento, combustível e informação para a travessia. Se virarem teletransporte grátis, anulam a rota de cargueiros, a autonomia limitada e a exploração.
29. **Dar espaço ao PvP sem deixá-lo dominar a primeira fatia:** manter em aberto se o formato será duelo, invasão ou mundo compartilhado. Primeiro provar combate, saves e geração determinística; escolher uma fatia pequena antes de desenhar rede persistente, proteção de bases e regras anti-abuso.
30. **Dar uma finalidade industrial à energia com uma perfuradora elétrica:** testar um consumidor claro na mineração, deixando a máquina mecânica ativa como alternativa sem energia. Limitar o update a uma máquina, um recurso mineral e a esteira existente para validar a rede antes de energizar toda a fábrica.
31. **Fechar uma transformação física de placa em componente:** permitir saída da fundidora para a esteira e usar uma estiradora que consome uma placa de cobre para gerar os dois fios que o jogo já usa. Isso reduz crafting manual repetitivo sem criar outro item ou uma cadeia longa; postes e circuitos dão uso imediato ao fio produzido.
32. **Continuar o fio pela logística física:** permitir que a estiradora solte cada fio em uma esteira de saída, mantendo uma fila persistente quando a correia está cheia. Isso prepara a montagem automática de circuitos em um update futuro, sem empilhar toda essa complexidade na primeira transformação.
33. **Montar o circuito pela linha automatizada:** reutilizar a receita atual de dois fios e uma placa de ferro em uma máquina de montagem. Buffer limitado e esteiras bloqueáveis mantêm a logística legível; o craft manual deve seguir como alternativa para quem prefere explorar.

## Riscos que precisam de revisão por update

- **Escala:** simular fábrica, ecologia, dezenas de NPCs, cidades, naves, muitos planetas e PvP é uma visão de vários anos. Critério: cada update é finalizável sem depender de todos os outros sistemas.
- **Procedural sem direção:** aleatoriedade pode produzir mundos vazios ou injustos. Critério: validar seeds com regras de viabilidade, recursos mínimos e rotas de progressão alternativas.
- **Economia sem propósito:** itens e recursos podem se acumular sem uso. Critério: cada receita ou item deve servir a uma mecânica, avanço, comércio, missão ou coleção.
- **Múltiplas rotas desequilibradas:** indústria pode dominar combate ou o inverso. Critério: testar recompensas de poder similares e comparar tempo/esforço por rota.
- **IA pesada:** comportamento detalhado de muitos agentes pode comprometer FPS. Critério: taxas de simulação por distância e orçamento por quadro.
- **PvP cedo demais:** rede amplia o custo de cada sistema e pode transformar o loop em infraestrutura. Critério: estabilizar simulação local e testar uma fatia multiplayer pequena antes de projetar mundos persistentes online.
- **Mundo procedural difícil de ler:** combinações de espécie, nome, rotina e habitat podem gerar variedade sem identidade. Critério: cada criatura e facção precisa de sinais visuais/comportamentais consistentes e um identificador estável, mesmo quando a aparência e o nome mudam.
- **Retaliação global excessiva:** uma relação ruim que sempre alcança o jogador pode parecer perseguição arbitrária. Critério: indicar causa, rede de informação, alcance e oportunidade de resposta antes de uma facção agir fora de sua região.
- **Referências externas:** pesquisar jogos e algoritmos para entender princípios; não assumir que conteúdo ou código de terceiros pode ser copiado. Conferir licença e fazer implementação própria.
- **Builds:** a infraestrutura atual tem Godot 4.4.1 e jobs de Android, Web e Windows. Cada update de código deve continuar abrindo e exportando nesses alvos quando o workflow aplicável exigir.

## Pesquisa pendente

- Identificar o jogo 2D top-down de simulação de natureza citado pelo usuário como referência para caça, fuga e abrigo.
- Identificar o jogo de gerenciamento de cidade citado sem nome e comparar apenas o que faz sentido para geração de vilas e rotinas.
- Pesquisar como Starbound organiza o interior e a construção de naves e como Factorio: Space Age faz o lançamento de carga/foguetes, sem copiar implementação proprietária.
- Localizar o gerador procedural de planetas/estrelas/black holes mencionado para Godot; avaliar licença, versão e adequação antes de adotar qualquer código.

## Decisões provisórias até uma nova instrução

- Um jogador e save local no Update 0.1; manter código organizado para uma futura camada de rede.
- Sem história principal no primeiro teste; progressão por objetivos curtos e descoberta.
- Usar `PES_AIFactory` apenas como nome do projeto/repositório.
- Mundo inicial pequeno e seed fixa no primeiro protótipo; escala infinita e streaming de chunks vêm depois.
- Recursos do protótipo em número reduzido; o requisito de tabela periódica completa é da visão de longo prazo.
- Conflitos de cidade e rota moral sombria são sistemas futuros, não parte da primeira cena jogável.

## Proposta para o Update 0.20 — Depósito de carga

- **Origem:** proposta do assistente para dar às linhas atuais um destino físico para minério, placas e fios, sem inventar novas receitas.
- Um depósito recebe itens por correias direcionadas para ele e guarda no máximo 20 unidades somadas.
- O jogador retira tudo com `E` ao chegar perto; isso transforma o depósito em um ponto de coleta para fábricas pequenas.
- Quando o depósito está cheio, a correia conserva o item e volta a andar quando houver espaço. Carga que não pertença ao inventário também fica na correia.
- Ao desmontar o depósito, os materiais armazenados retornam ao inventário; o conteúdo persiste em save v16.
- **Limite crítico:** como o inventário do jogador já é global, o depósito vale pela coleta por correia e pelo buffer local; evitar acrescentar filtros, empilhamento por qualidade ou interface de baús neste pacote.

## Proposta para o Update 0.21 — Saída de circuitos pela esteira

- **Origem:** proposta do assistente para completar a ligação entre máquinas de fábrica e o depósito local aprovado no Update 0.20.
- A montadora conserva a saída atual para o inventário quando não há esteira na direção configurada.
- Com uma esteira, produz um circuito para a correia; se ela estiver ocupada, mantém uma unidade pendente e não consome a próxima receita.
- O depósito pode coletar circuitos sem inventar uma segunda forma de armazenamento ou novos itens.
- **Limite crítico:** deixar a fila com uma unidade; não acrescentar filtros ou novas receitas até existir um consumidor real para os circuitos.

## Proposta para o Update 0.22 — Distribuidor de correias

- **Origem:** proposta do assistente para testar ramificação logística depois que montadora e depósito formam uma linha útil.
- Um distribuidor de uma entrada e duas saídas laterais cria um problema de layout e balanceamento usando itens e esteiras que já existem.
- Alternar o lado preferido após cada entrega. Se o preferido estiver bloqueado, usar o outro; se ambos bloquearem, reter um item e bloquear a entrada.
- Salvar a preferência de saída evita que carregar uma partida sempre resete a sequência. A migração de save v17 começa por um lado determinístico.
- **Limite crítico:** não adicionar filtro nem fila grande. Medir primeiro se a bifurcação de duas saídas oferece decisões suficientes e mantém o estado legível.

## Proposta para o Update 0.23 — Combinador de correias

- **Origem:** proposta do assistente para completar a rede local com a operação inversa do distribuidor estável do Update 0.22.
- Duas entradas laterais podem alimentar uma saída frontal, útil para juntar recursos de linhas separadas antes da transformação ou do depósito.
- Alternar a preferência de entrada depois de cada carga recebida; se um lado estiver vazio, usar o outro. Saída cheia mantém um item no buffer e deixa as duas entradas esperando.
- Persistir a preferência deixa saves previsíveis e permite verificar a migração do Update 0.22.
- **Limite crítico:** um buffer de uma unidade e sem filtros já provam a utilidade do merge; evitar controle manual de prioridade até que a rede mostre uma necessidade real.
- **Resultado:** estável no código `d12a41c`, Actions run #61 verde. Alternância, fallback, bloqueio, save v19 e migração v18 passaram.

## Proposta para o Update 0.24 — Esteira rápida

- **Origem:** ideia do usuário de incluir esteiras mais rápidas, refinada como resposta ao gargalo de vazão criado pelos módulos 0.22 e 0.23.
- Criar uma esteira de custo industrial que mantenha a mesma carga e orientação da correia comum, mas mova item em cerca de metade do tempo.
- Reusar placas de ferro e circuito; não criar receita nem recurso sem função.
- **Limite crítico:** preservar o buffer unitário e o bloqueio recuperável. A esteira rápida deve melhorar vazão, sem tornar a comum inútil nem antecipar uma cadeia nova de upgrades.
- **Plano atual:** `brain/planejamento/update-0.24-esteira-rapida.md`; usar intervalos de 0,65 s e 0,35 s, sem alterar o save v19.
- **Resultado:** estável no código `28181d6`, Actions run #63 verde. Hotkey, custo, rotação, velocidades, conexões, bloqueio e save v19 passaram.

## Proposta para o Update 0.25 — Distribuidor por item

- **Origem:** proposta do assistente para dar controle útil ao distribuidor do 0.22 depois que os updates 0.23 e 0.24 completaram junção e vazão.
- Copiar o tipo de item que está esperando na entrada traseira para configurar uma saída esquerda fixa; demais itens vão à direita.
- Configurar com `E` perto do distribuidor; pressionar sem item na entrada limpa o filtro. Não consumir a carga usada para configurar.
- Sem filtro, manter o roteamento alternado existente. Com filtro, bloquear se a saída atribuída não puder receber a carga, em vez de encaminhar ao lado errado.
- **Limite crítico:** permitir configuração apenas quando o buffer interno estiver vazio, para que uma mudança não altere o destino de um item que já foi aceito.

## Proposta para o Update 0.26 — Prioridade no combinador

- **Origem:** proposta do assistente, revisitando a prioridade configurável que ficou fora do escopo do combinador 0.23. Depois do filtro do distribuidor 0.25, faz sentido dar controle equivalente à entrada das linhas.
- Ciclar perto do combinador entre alternância justa, prioridade à entrada esquerda e prioridade à entrada direita.
- Em modo prioritário, escolher a entrada selecionada quando houver item válido; recorrer à outra se a prioritária estiver vazia, desalinhada ou sem item reconhecido.
- Preservar a carga não escolhida na esteira e manter o buffer unitário e o bloqueio sem perdas.
- **Risco:** prioridade fixa pode deixar a linha secundária esperando se a prioritária nunca esvaziar. Manter alternância justa como padrão e exibir sempre o modo ativo.
- Salvar a preferência em v21 e migrar v20 para alternância, preservando a preferência de alternância anterior.

## Proposta para o Update 0.27 — Cruzamento de esteiras

- **Origem:** proposta do assistente para aliviar o principal custo de layout das redes atuais: duas linhas perpendiculares não podem atravessar o mesmo tile sem parar ou desviar a fábrica.
- Adicionar um edifício simétrico de cruzamento, selecionado com `Shift+3`, com um canal horizontal e outro vertical independentes.
- Cada canal segura uma carga e mantém a direção de entrada; os dois lados de cada eixo podem enviar itens, alternando se ambas as entradas estiverem carregadas.
- Um bloqueio em um eixo segura só aquele canal. O outro continua funcionando; a carga nunca muda de eixo nem é descartada.
- **Limite crítico:** um cruzamento não substitui splitter ou combinador. Mantém apenas um item pendente por eixo para que o buffer não vire depósito disfarçado.
- Persistir carga, direção e preferência de entrada dos dois canais em save v22.
- **Resultado:** entregue no Update 0.27; código `fbc3f36`, Actions run #69 verde.

## Proposta para o Update 0.28 — Saída automática do depósito

- **Origem:** o depósito 0.20 já recebe e guarda itens de forma automática, mas só devolve o conteúdo inteiro ao jogador. Uma saída para esteira fecha uma lacuna concreta na automação e permite abastecer outra linha.
- Usar a direção escolhida com `R` antes da colocação como uma única porta de saída automática. Quando houver uma esteira vazia e alinhada na frente, enviar um item guardado.
- Percorrer os tipos de item em ordem circular, avançando a preferência após cada entrega e pulando tipos sem estoque. Isso evita que uma pilha reposta continuamente monopolize a saída.
- Sem esteira, com a saída desalinhada ou ocupada, manter o estoque e a preferência; o jogador ainda pode recolher tudo com `E`.
- Persistir a preferência circular em save v23; saves v22 ou anteriores começam no primeiro tipo e preservam todo o estoque.
- **Limite crítico:** sem filtro configurável nesta fatia; a ordem circular mantém produção justa e previsível sem acrescentar interface de seleção.
- **Risco:** um depósito com uma esteira na seta começará a esvaziar sozinho depois da atualização. O comportamento fica opt-in pela conexão frontal e deve aparecer claramente no ícone e no status da fábrica.
- **Documentação:** `581d2e0`, Actions run #70 verde; código `ebd1f08`, Actions run #71 verde. Update 0.28 estável.

## Proposta para o Update 0.29 — Filtro de saída do depósito

- **Origem:** a saída automática do Update 0.28 é justa, mas um depósito conectado a uma linha ainda mistura todos os itens guardados. A proposta complementa a roteação por item do distribuidor com uma seleção simples na fonte.
- `M` perto do depósito percorre, na ordem existente de `STORAGE_ITEM_KINDS`, os tipos distintos que já estão guardados; depois retorna a `Sem filtro`. A carga não é consumida ao configurar.
- Com filtro ativo, só o tipo escolhido sai. Outros itens ficam no depósito. Se o tipo escolhido acabar, a configuração permanece aguardando estoque e não deixa escapar outro tipo.
- Sem filtro, manter exatamente o round-robin justo do Update 0.28. `E` continua recolhendo tudo; entrada, capacidade e desmontagem permanecem iguais.
- Persistir `storage_output_filter` em save v24. Saves v23 ou anteriores começam sem filtro e preservam estoque, direção e preferência circular.
- **Limite crítico:** escolher entre os tipos que já existem no depósito; sem receitas, itens novos, prioridades adicionais ou menus de filtro.
- **Risco:** filtro ativo pode parecer uma saída parada se o tipo estiver sem estoque. O estado da fábrica e o indicador do depósito devem mostrar o item selecionado e que ele está aguardando.
- **Documentação:** `9112d9c`, Actions run #72 verde após repetição do job devido a uma falha transitória de rede no checkout. **Código:** `4497e03`, Actions run #73 verde; Update 0.29 estável.

## Proposta para o Update 0.30 — Liga de aço

- **Origem:** visão do usuário: a fábrica deve ter cadeias úteis, com receitas curtas; a logística deve oferecer espaço para planejamento. Minérios precisam ter funções e a perfuradora avançada já é uma etapa industrial importante.
- Produzir uma chapa de aço na fundidora ao receber um `iron_ore` e um `carbon_ore`. Cada ciclo leva os mesmos 2,2 s das receitas atuais e consome somente o par exigido.
- Se ferro e carbono estiverem juntos no buffer, priorizar aço. Caso contrário, conservar as receitas atuais de chapa de ferro e chapa de cobre. Separar as correias em fundidoras diferentes é a escolha para fazer vários produtos ao mesmo tempo.
- Usar a chapa de aço na perfuradora avançada imediatamente: circuito 1, chapa de ferro 1, chapa de aço 1 e pedra 4. Evita um material novo sem função e torna a receita alternativa relevante.
- Adicionar o item ao final da lista de tipos que atravessa depósitos, para não mudar o índice do cursor de saída já salvo. Persistir o novo estado de inventário em save v25; v24 migra com estoque de aço zero.
- **Limite:** um material, uma receita, uma alteração de custo e integração com sistemas existentes. Sem nova máquina, menu de seleção, subprodutos ou cadeia química extensa.
- **Risco de leitura:** a entrada mista passa a significar aço. Mostrar o produto/status da fundidora e documentar que linhas separadas controlam produtos simultâneos. Saída bloqueada conserva os dois minérios.
- **Estado:** estável; documentação `5441965`/Actions run #74 e código `b8dc5b8`/Actions run #75 verdes.

## Proposta para o Update 0.31 — Seleção de receita da fundidora

- **Origem:** o Update 0.30 introduziu o aço com prioridade automática quando ferro e carbono estão juntos. A visão do usuário pede liberdade de construção e complexidade logística; um controle por máquina evita que entradas mistas impeçam outra receita desejada.
- `E` perto da fundidora percorre `Automático`, `Chapa de cobre`, `Chapa de ferro`, `Aço` e volta a `Automático`. Usar o sistema existente de ação mais próxima para que depósito, distribuidor, combinador, gerador e outros pontos de interação continuem coerentes.
- Automático mantém a regra entregue no 0.30. Modo cobre consome cobre ou carbono, modo ferro usa ferro, modo aço exige os dois minérios. Um modo específico não cai para uma receita diferente se faltar insumo.
- Trocar o modo reinicia o progresso parcial do ciclo, sem mexer no buffer. Isso impede que o tempo acumulado em uma receita pareça concluir outra.
- Persistir `smelter_recipe_mode` em save v26. Saves v25 ou anteriores recebem `automatic`; valores desconhecidos ou inválidos também normalizam para o padrão.
- **Risco de interface:** `E` já configura outros equipamentos. Resolver pela distância para a máquina mais próxima e informar o modo após cada troca; evitar que uma tecla altere duas máquinas no mesmo uso.
- **Limite:** quatro modos, uma máquina próxima, sem mudar tempos, receitas, itens ou custos. A receita automática segue sendo o comportamento inicial.
- **Estado:** estável; documentação `a36d6a4`/Actions #76 e código `7675846`/Actions #77 verdes.

## Proposta para o Update 0.32 — Indicador de receita da fundidora

- **Origem:** o Update 0.31 adicionou modos por máquina, mas o HUD global informa apenas uma fundidora. Em linhas paralelas, o jogador não consegue conferir rapidamente a configuração de cada máquina.
- Desenhar um pequeno selo em cada fundidora com `AUTO`, `Cu`, `Fe` ou `AÇO`, usando texto curto, fundo escuro e cores distintas com contraste suficiente.
- Manter a tecla `E` e a seleção da máquina mais próxima; acrescentar ao HUD a sequência de modos para que o selo seja compreensível.
- Reutilizar `smelter_recipe_mode` do save v26; não adicionar campos, receitas, tempos ou custos.
- **Risco de interface:** rótulos podem ficar ilegíveis em zoom baixo ou cobrir o desenho. Limitar a área do selo ao topo do azulejo, testar o tamanho e preferir abreviações explícitas.
- **Limite:** indicador visual e instrução de controle; sem mudar simulação, arte gerada, som ou balanceamento.
- **Estado:** estável; documentação `4dfb456`/Actions #78 e código `fcce576`/Actions #79 verdes.

## Proposta para o Update 0.33 — Biomas e recursos regionais

- **Origem:** a visão do usuário pede planetas com vários biomas, e a geração atual ainda só varia água, grama, rocha e jazidas por ruídos separados. Um mapa macro de biomas é a próxima base de conteúdo planetário.
- Gerar `Floresta`, `Deserto` e `Terras altas` de forma determinística com a seed do mundo, deixando um corredor inicial de floresta com os recursos garantidos.
- Alterar a chance de recursos existentes por região: madeira na floresta, cobre/carbono no deserto, ferro/pedra nas terras altas. Sem elementos, itens ou receitas novos.
- Colorir os terrenos existentes conforme o bioma e mostrar o nome da região atual no HUD. Água, formas do terreno, cavernas, vilas e dungeon mantêm sua geração atual.
- Recalcular biomas pela seed no load. Não persistir uma segunda cópia do mapa nem alterar o save v26; as jazidas e quantidades continuam nos registros de recurso já salvos.
- **Risco:** mudanças em chances de spawn não podem ocupar o clareamento inicial ou remover depósitos garantidos. Aplicar as garantias depois de gerar o bioma e testar várias seeds.
- **Limite:** primeira passagem de biomas no planeta atual; clima hostil, máquinas que exigem aquecimento/fundação e planetas não habitáveis ficam em versões posteriores.
- **Estado:** estável no Update 0.33; documentação `f8bb4a5`/run #80 e código `b09e890`/run #81 verdes.

## Proposta para o Update 0.34 — Habitats regionais da fauna

- **Origem:** proposta do assistente para conectar os três biomas do Update 0.33 ao sistema de vida selvagem pedido pelo usuário. Regiões mudam a oferta de minérios e madeira; agora também podem explicar onde cada grupo de animal costuma aparecer.
- Manter os sete indivíduos e três arquétipos existentes, distribuindo herbívoros, animais pequenos e predadores por células que correspondam a pesos de habitat por bioma.
- Dar aos herbívoros preferência por floresta e terras altas, aos animais pequenos preferência por deserto e bordas de floresta, e aos predadores preferência por áreas onde já surgem presas. Usar uma alternativa determinística se faltarem células válidas.
- Preservar movimentos e decisões de caça atuais: as preferências guiam o surgimento, não confinam espécies a uma região. Isso evita predadores isolados e custo constante de navegação ambiental.
- Usar o RNG do mundo para manter sete animais e reproduzir espécies/posições por seed; os dados já salvos de animais continuam válidos e não exigem migração.
- **Risco:** regiões pequenas ou terreno bloqueado podem deixar um arquétipo sem lugar adequado. Limitar tentativas e usar fallback em uma célula transitável não ocupada; garantir sobreposição entre predadores e presas.
- **Limite:** sem animais novos, nomes/atributos novos, plantas, drops, equipamento, IA de clima, itens, áudio ou campos de save. Reavaliar variedade após observar as três sementes de teste.
- **Estado:** estável; documentação `b1282d7`/Actions #82 e código `52e6786`/Actions #83 verdes.

## Proposta para o Update 0.35 — Trem de carga entre depósitos

- **Origem:** o usuário pediu trens para transportar carga em uma faixa posterior ao veículo terrestre. A fábrica já tem correias, buffers de depósito e um veículo exploratório; a menor demonstração útil é um trem que conecta duas linhas físicas.
- Usar dois depósitos existentes como par de terminais. Trilhos contíguos formam uma rota reta horizontal ou vertical; um único trem percorre o trecho nos dois sentidos.
- No terminal de partida, carregar até oito itens dos buffers locais usando a mesma ordem justa e o filtro atual do depósito. No destino, descarregar respeitando a capacidade de 20; quando o terminal estiver cheio, parar com a carga preservada.
- Usar recursos existentes para trilhos e locomotiva, e carbono ou combustível refinado para abastecer uma reserva finita. A tecla `E` junto à locomotiva reabastece; sem combustível ela espera no terminal.
- Preservar depósitos e exportação por correia. Ambos os meios podem consumir o mesmo estoque, mas precisam compartilhar a preferência de saída para evitar duplicação ou starvation.
- Persistir rota, carga, combustível, estação atual e progresso em save v27; saves v26 ou anteriores carregam sem trem.
- **Risco:** curvas, ramificações e duas locomotivas tornam a busca e os bloqueios difíceis de ler. Limitar a rota a uma linha reta e uma locomotiva; rejeitar trilhos interrompidos, cruzamentos e uma terceira estação.
- **Risco de valor:** o inventário do jogador é global, então o transporte só faz sentido se mover buffers locais que vêm e vão por esteira. Não fazer o trem apenas como veículo visual.
- **Limite:** um par de depósitos, uma linha reta, até oito itens e um trem. O rastreador continua para atravessar terreno não preparado; cruzamentos, múltiplos trens, automação de rotas e carga interplanetária ficam para depois.
- **Estado:** plano documental do Update 0.35 publicado; aguardando Actions. Código não iniciado.
