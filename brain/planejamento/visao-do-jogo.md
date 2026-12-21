# Visão do jogo

**Estado:** visão inicial registrada; nenhuma história principal definida.
**Nome do jogo:** ainda não escolhido. `PES_AIFactory` é o nome do repositório, não necessariamente o título.

## Resumo

Um jogo 2D top-down de exploração, sobrevivência, automação industrial e combate, que começa em um planeta procedural e eventualmente se abre para naves, outros planetas e uma economia espacial. O jogador deve poder escolher entre construir uma fábrica, explorar cavernas e dungeons, desenvolver assentamentos, capturar criaturas ou combinar essas rotas.

As referências dadas pelo usuário incluem a liberdade de exploração e construção de Minecraft, logística e produção de Factorio, RPG e equipamentos de Terraria, criaturas colecionáveis em batalhas em tempo real, assentamentos com rotinas e relações, e exploração espacial inspirada em Starbound e No Man's Sky. São referências de gênero e sistemas; o jogo deve usar nomes, espécies, arte e conteúdo próprios.

## Pilares

1. **Liberdade de rota:** construir, explorar, lutar, comerciar, capturar criaturas e desenvolver cidades precisam ser rotas viáveis. Uma não pode bloquear a progressão básica das demais.
2. **Indústria como prioridade inicial:** a automação é a primeira área a validar em profundidade. Receitas compreensíveis; o desafio central da fábrica deve estar em organizar coleta, transporte, energia, espaço e subprodutos. Evitar cadeias artificiais de dezenas de etapas para itens básicos.
3. **Mundo vivo e procedural:** planetas, biomas, depósitos, dungeons, espécies, aldeias, rotas comerciais e eventos devem surgir de regras e sementes reproduzíveis, não de um mapa de campanha pré-montado.
4. **Combate e progressão legíveis:** armas com habilidades, defesa consistente, inimigos com padrões aprendíveis, equipamentos e acessórios que mudam a forma de jogar.
5. **Eventos com causa:** ataques, comércio e encontros devem ter origem e consequência compreensíveis. Um cargueiro deve transportar algo que alguém produziu e outro lugar realmente precisa.
6. **Entidades com aparência de jogador:** NPCs, rivais e adversários humanoides são controlados pelo jogo e participam da simulação offline; não são jogadores conectados.
7. **Conteúdo incremental:** a visão completa é grande. Cada versão deve ser um pacote fechável, estável e jogável, com escopo menor que a visão total.

## Referências e interação

As referências de outros jogos indicam a sensação e a função desejadas; não são especificações para copiar telas ou regras ao pé da letra. A fabricação pode ser uma lista de receitas e ingredientes, sem exigir uma grade de bancada. A mochila precisa aceitar arrastar e soltar itens; o número e a organização dos espaços podem acompanhar a necessidade do jogo, sem imitar uma contagem fixa. Armaduras e vários acessórios ficam em espaços de equipamento próprios e mudam atributos ou ações. A arte, os nomes e a composição visual permanecem originais.

O HUD usa ícones claros e texto curto, com ajuda contextual quando um ícone puder ser ambíguo. As configurações devem permitir ajustar escala dos controles, sensibilidade do joystick e volumes de áudio separados, com preferências salvas entre sessões.

## Fantasia e ciclo geral

O início do jogo acontece em um planeta de recursos básicos. O jogador coleta, minera, constrói ferramentas e monta uma primeira cadeia de produção. Pode aprofundar a exploração em cavernas, encontrar criaturas, pequenas dungeons e personagens, ou concentrar-se em automatizar a base. Descobertas, recursos e relações levam a equipamentos e tecnologias melhores. Em uma etapa futura, o jogador obtém ou constrói uma nave e passa a conectar mundos, fábricas, cidades e mercados.

Antes do espaço, a aspiração é uma etapa de aproximadamente 8–10 horas. A chegada ao espaço deve parecer uma virada de escala: o jogador pensa que dominou o ciclo principal e descobre uma camada maior. A etapa espacial deve expandir muito o conteúdo disponível, com uma meta aspiracional de pelo menos três vezes a duração anterior. Esses números são objetivos de conteúdo futuro, não promessas para o protótipo inicial.

Não há modo história aprovado. Por enquanto, progressão por sistemas, eventos, descoberta e chefes é suficiente. Uma narrativa pode ser avaliada depois que a experiência sistêmica provar que funciona.

## Mundo e exploração

- Câmera top-down 2D, inspirada no tipo de leitura espacial de Factorio.
- O mundo é procedural. Salas e módulos de dungeon podem ser peças autorais reutilizáveis; sua seleção, conexão e layout devem variar por semente.
- Existem uma camada de superfície e uma subterrânea. Uma jazida de superfície e o pilar de minério correspondente na caverna são representações do mesmo depósito, com identidade e quantidade sincronizadas.
- O terreno não usa altura 3D. Rios, penhascos, paredes, cavernas, escadas e passagens criam a sensação de elevação. Entradas de caverna levam a níveis subterrâneos, em uma transição legível.
- Há diferentes planetas, luas, biomas e condições ambientais. Nem todo mundo é habitável. Algumas condições afetam máquinas e construção: frio pede aquecimento; lava ou terreno hostil pede fundações adequadas.
- A geração deve permitir sementes reproduzíveis para salvar, testar e compartilhar mundos.
- A exploração pode revelar depósitos, ruínas, eventos, criaturas, comerciantes, naves abandonadas e dungeons. Descobertas equivalentes em poder podem vir de rotas distintas.
- Dungeons são estruturas persistentes e não podem ser desmontadas enquanto seu guardião principal estiver vivo. Algumas têm mini-chefes que liberam setores ou a desmontagem; outras seguem um encontro direto com chefe. Dungeons podem atravessar superfície e subsolo se isso funcionar para o layout.
- Uma vila próxima de uma dungeon pode ser ameaçada por criaturas que saem dela, conectando exploração, combate e construção de cidades.

## Recursos e progressão

- A visão final prevê incluir todos os elementos da tabela periódica, progressão por eras, receitas alternativas e equivalências de recursos entre mundos.
- Planetas de começo possuem recursos básicos, mas não precisam ter os mesmos minérios. Entradas equivalentes em uma família de receita permitem fabricar um item de função similar usando recursos locais; combinações raras podem liberar ligas melhores.
- Mineração manual em cavernas e extração com máquinas de depósitos de superfície são atividades distintas e complementares.
- O progresso oferece múltiplas rotas de poder comparável: mineração e indústria, exploração, chefes, comércio, cidades ou criaturas.
- Equipamentos e materiais avançam em mais níveis que os quatro degraus conhecidos de Minecraft. Cada novo degrau deve abrir opções, sem exigir uma única viagem longa e distante para continuar.
- Cada item importante deve ter uso em uma receita, uma função de mundo, comércio ou coleção. Evitar itens sem função.
- Combustível de nave é finito. Deve haver várias maneiras de obtê-lo em planetas e estilos de jogo diferentes; não deve ser possível ficar indefinidamente no espaço sem abastecimento.

## Indústria, assentamentos e logística

Fábricas começam com coleta e transformação legíveis e ganham complexidade por logística, terreno, energia, transporte e subprodutos. Petróleo e outros processos entram quando a progressão os sustenta. O jogador pode organizar zonas de mineração, agricultura, transformação e armazenagem. Trabalhadores podem operar bancadas ou tarefas simples; robôs de logística e construção entram em uma era posterior.

Há veículos terrestres e trens. O desbloqueio precisa ser espaçado: um meio de transporte deve continuar útil por tempo suficiente antes que outro o torne obsoleto. O carro pequeno pode preencher uma faixa de progressão antes dos trens e de logística interplanetária.

Assentamentos têm NPCs com profissões, rotinas, relações, reputação e necessidades. O jogador pode ajudar, negociar, estabelecer uma base, cumprir missões e expandir uma cidade com serviços como porto e ferreiro. A visão também permite dominar uma vila e impor trabalho como rota moralmente sombria, com consequências sociais e eventos próprios. Cidades podem sofrer ataques e precisam de planejamento defensivo.

No espaço, postos e comunidades alienígenas oferecem comércio e relações; suas localizações, espécies e serviços variam. O jogador pode vender excedentes e construir logística entre planetas.

## Criaturas, combate e eventos

Existem entidades ambientais e entidades de mundo. As ambientais incluem criaturas pacíficas e predadores. A geração combina aparência, atributos, comportamento, dieta e habitat. Predadores podem procurar presas, emboscar, fugir e buscar abrigo; criaturas pacíficas podem pastar ou servir como fonte de recursos.

As entidades de mundo incluem espécies inteligentes, habitantes de aldeias, comerciantes, tripulações e facções. Rotinas, profissões e relações podem ser geradas proceduralmente. Relações boas ou ruins podem abrir missões, comércio, ajuda, hostilidade e encontros posteriores.

Cada espécie recebe uma identidade persistente e um nome montado por regras e partes combináveis, com muitas famílias de sons, prefixos e terminações. A meta é uma variedade alta entre partidas e mundos; o identificador por seed evita renomear uma criatura já encontrada. Não prometer unicidade matemática entre todos os jogadores.

Combate de jogador é em tempo real: ataque, defesa/esquiva e habilidades. Cada família de arma deve ter uma habilidade própria. A defesa precisa crescer sem ficar invulnerável. Chefes usam padrões reconhecíveis com pequenas variações e podem adaptar-se levemente a hábitos repetidos do jogador, sem aprendizagem que torne o combate impossível ou injusto.

O combate começa com um eixo principal de dano e defesa, sem uma matriz grande de resistências elementais. Acessórios podem mudar velocidade, altura do pulo ou permitir pulo duplo; cada bônus deve abrir uma opção de jogo e ter limite claro.

O jogador pode capturar criaturas para formar um grupo. As batalhas entre criaturas são em tempo real e observáveis: cada uma se move e usa habilidades por conta própria, sem o jogador atacar diretamente naquele confronto. Criaturas têm tipos, níveis, evolução, equipamentos e acessórios que alteram suas opções. O jogador também pode usar poções e outros consumíveis para ajudar seu companheiro durante a luta. Espécies e nomes devem ser originais para o jogo.

Eventos aleatórios são um pilar. Exemplos dados: uma nave que ataca durante uma viagem; uma nave cargueira em rota; encontro com animais; dungeon encontrada ao acaso; rinha de criaturas; bar com minijogos; jogo de estratégia em um posto; evento de matemática que concede um bônus ou abre uma missão. Um evento deve emergir de uma causa, ter uma oportunidade de resposta e deixar consequência.

## Nave e espaço

A nave permanece em órbita e não pousa diretamente em planetas. Ela é construída por módulos e pode crescer conforme seu motor suporta o peso total. Uma camada lógica define sistemas, dano, máquinas e operação; uma camada visual contém decoração e aparência. Expandir a camada visual exige estrutura equivalente na camada funcional.

O jogador pode obter naves por rotas diferentes: construí-las em uma cadeia industrial que lança módulos por foguete, comprá-las, encontrá-las em uma vila ou recuperá-las como recompensa de dungeon. A construção industrial envia peças por foguete, inspirada por logística espacial de fábricas, mas o jogador de exploração não deve ser obrigado a montar uma mega fábrica para chegar ao espaço.

A nave precisa de motores, combustível, armas, computadores, espaço de carga e tripulação. Tripulantes recrutados nas vilas mantêm suas profissões e podem operar postos e pequenas linhas de produção a bordo; coerção é uma rota possível, com consequências sociais e risco de sabotagem. Upgrades de computador podem mostrar destino, rota e estimativa de combustível. Há naves cargueiras, viagens entre planetas e galáxias, comércio, conflitos, possibilidade de conversar ou invadir naves e dungeons espaciais de grande escala. Planetas artificiais e estruturas tipo fortaleza são conteúdo raro e procedural.

Uma rota de carga é uma relação simulada: origem que produz, destino que consome, manifesto, motivo, caminho e registro de viagem. Ao abordar um cargueiro, o jogador pode descobrir o destino e rastrear a origem para achar a fábrica, mina ou cidade que justifica aquela carga. A mesma rede permite construir, atacar ou interromper cadeias próprias ou de NPCs.

O mapa estratégico não revela regiões distantes sem observação: ampliar a visão global exige um satélite ativo ou uma nave, dando função de exploração e custo tecnológico a essa informação. Buracos negros podem conectar escalas ou regiões distantes do universo, mas seu funcionamento e custo de viagem continuam como decisão de design; não devem tornar combustível e logística irrelevantes.

## Jogo offline e entidades com aparência de jogador

O jogo é single-player e funciona offline. Não há PvP entre jogadores, cooperação online, lobby, matchmaking nem servidor de rede no escopo. A expressão “entidades que parecem um jogador” descreve entidades controladas pelo jogo, como NPCs, habitantes, exploradores, rivais e adversários humanoides. Elas podem ter aparência, profissão, relações e comportamento próprios, seguindo os sistemas de NPCs, criaturas, dungeons e eventos.

As entregas 0.87–0.118 que implementaram salas de rede, combate entre jogadores e interfaces de PvP foram uma interpretação incorreta do termo. Permanecem no histórico técnico das versões que já foram enviadas, mas não são requisitos da visão, da matriz de fechamento ou da 1.0. A auditoria da 1.0 deve avaliar combate e eventos contra entidades simuladas pelo jogo, em uma partida offline.

## Arte, som e custo de produção

O jogo deve ter som, mas o usuário pediu para manter a quantidade baixa porque áudio e imagem gerados custam mais. Priorizar poucos efeitos curtos e reutilizáveis para ações importantes; usar formas, paletas e animações simples até que arte dedicada tenha impacto claro. Não transformar cada item, criatura ou evento em um recurso de áudio/imagem separado.
