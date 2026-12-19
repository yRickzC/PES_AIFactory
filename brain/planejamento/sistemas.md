# Caderno de sistemas

Este documento detalha os sistemas descritos pelo usuário. A implementação deve respeitar o escopo da versão em andamento; esta lista não significa que todos os sistemas estão aprovados para a primeira entrega.

## 1. Geração procedural

### Requisitos da visão

- Gerar mundos, planetas, biomas, recursos e encontros sem mapas de campanha pré-montados.
- Permitir salas e componentes autorais para dungeons, com ordem, conexões e layout escolhidos proceduralmente.
- Manter um identificador estável para cada mundo, depósito, espécie, cidade, nave e evento.
- Gerar combinações numerosas, mas válidas: regras determinam compatibilidade entre habitat, clima, recurso, criatura e máquina.
- Montar nomes de espécies com componentes combináveis e tabelas por família, ligados a uma seed persistente; buscar diversidade entre jogadores sem depender de uma lista manual curta nem prometer ausência absoluta de colisões.

### Proposta de implementação incremental

Começar com seed fixa e uma única região de superfície. Separar geração em funções determinísticas e tabelas de dados. Gerar em blocos ao expandir o mundo. Guardar a seed e as alterações do jogador, não uma cópia redundante de cada tile. Só adicionar múltiplos planetas depois que geração, salvamento e recarga de um planeta forem confiáveis.

O Update 0.33 entrega variedade dentro do primeiro planeta: biomas regionais derivados da seed mudam a distribuição de recursos existentes e a leitura visual do terreno. O ponto inicial mantém floresta e jazidas garantidas; o save continua v26, sem clima ou receitas novas.

## 2. Depósitos e equivalência de minério

Um depósito lógico pode possuir uma manifestação de superfície para máquina e uma continuação subterrânea para exploração. Ambas apontam para o mesmo `deposit_id` e compartilham quantidade/estado, para não duplicar minério. Máquinas coletam eficientemente recursos expostos; o jogador encontra veios e geodos no subsolo usando ferramentas.

**Estado implementado:** o mapa guarda a quantidade no mesmo depósito por coordenada global; na caverna, um veio em parede natural abre a célula correspondente e a mineração reduz a reserva compartilhada. O teste de gameplay já confirma que minerar o cobre no subsolo também reduz o depósito de superfície. Não criar uma segunda reserva subterrânea ao ampliar cavernas.

Receitas futuras podem aceitar grupos de insumos com função semelhante. Exemplo: minérios locais de famílias diferentes podem fornecer material condutor suficiente para um fio básico; juntar dois insumos raros pode abrir uma liga superior. As alternativas precisam ser explicitadas na receita, não decididas de maneira invisível.

## 3. Produção e logística

- Receitas básicas devem poder ser compreendidas sem uma cadeia enorme de subprodutos.
- A complexidade vem primeiro de layout, distância, gargalos, throughput, energia e terreno.
- O plano do Update 0.13 prova essa infraestrutura com um único fluido: petróleo bruto segue por tubos direcionais até um tanque e uma refinaria. Sem pressão, ramificações ou química extensa nesta primeira fatia.
- Gases, outros fluidos e subprodutos ficam para depois que o transporte e o armazenamento de petróleo tiverem sido validados.
- O plano do Update 0.14 adiciona um primeiro circuito elétrico somente à extração e ao refino de petróleo. A rede usa postes com alcance, geradores com capacidade limitada e carbono/combustível refinado como carga; mineração, esteiras, fundição e fazenda continuam mecânicas neste pacote.
- O plano do Update 0.15 fecha uma rota automática da refinaria ao gerador usando a esteira existente. Se houver correia à frente, o combustível ocupa esse fluxo; se ela estiver bloqueada, a refinaria preserva insumos e progresso. Sem correia de saída, o produto continua no inventário. O gerador só recebe uma unidade da correia quando consegue guardar todo o valor energético, evitando perda em um buffer quase cheio.
- O Update 0.16 é uma proposta do assistente para validar um consumidor elétrico de mineração em uma única máquina. A perfuradora mecânica permanece disponível; a variante elétrica só extrai se estiver alimentada, tiver depósito mineral válido e conseguir transferir para uma esteira de saída.
- O Update 0.17 é uma proposta do assistente para fechar a primeira etapa de uma cadeia intermediária física: fundidora → esteira de placa → estiradora de fio. Sem correia na fundidora, a placa continua no inventário; sem vaga ou com item incompatível, a correia espera sem perder carga.
- O Update 0.18 é uma proposta do assistente para continuar a logística da estiradora: fios prontos podem sair em unidades por uma correia direcionada. O buffer de saída retém as unidades se o belt estiver ocupado e deve sobreviver ao save v14; sem correia, o inventário continua sendo o fallback.
- O Update 0.19 é uma proposta do assistente para automatizar a receita já existente de circuito: a montadora acumula dois fios e uma placa de ferro recebidos por esteiras e produz um circuito no inventário. Entrada incompleta fica retida e precisa sobreviver ao save v15.
- Cada fábrica precisa de uma finalidade: equipamento, construção, energia, comércio, missão ou pesquisa.
- O Update 0.42 amplia a equivalência de recursos na eletrônica: barra de níquel vira fio na estiradora, e a montadora aceita dois fios de cobre/níquel como condutores alternativos para circuito. A mistura é permitida; a fila conserva o tipo de cada fio. Estável no código `8eafb16`, Actions #99; documentação `d082ab7`, Actions #98.
- O Update 0.43 planeja uma liga de bronze com 2 minérios de cobre e 1 de estanho, para dar aplicação industrial ao estanho e compor o custo da locomotiva sem abrir uma cadeia extensa.
- Mineração e agricultura podem formar zonas dedicadas. Trabalhadores ajudam tarefas de bancada e alimentação de máquinas em versões próprias.
- Robôs de logística e construção entram depois que a logística manual por máquina/veículo já é divertida.
- Carro, trens e transporte interplanetário devem ocupar faixas de progressão distintas; cada meio conserva alguma utilidade após o próximo desbloqueio.
- O Update 0.35 começa a validar transporte ferroviário em uma rota curta: dois depósitos existentes compartilham uma linha reta, e uma locomotiva leva buffers de um terminal ao outro. Sem linha física, o rastreador continua sendo a opção de exploração; sem combustível ou espaço de destino, o trem retém a carga.

## 4. Elementos químicos

### Requisito recebido

A visão pede todos os elementos da tabela periódica no jogo e admite que minérios e materiais variem entre planetas.

### Estado e direção

O Update 0.40 já entrega um catálogo jogável de 118 elementos, com depósitos seedados, IDs persistentes, itens de minério e produtos de fundição, descoberta, logística e comércio. As próximas versões 0.x devem ampliar as receitas e aplicações úteis: elementos podem surgir como minério, gás, liga, composto ou subproduto conforme a química e a geração do planeta. Cada item obtido precisa ter função na fabricação, exploração, comércio ou progressão antes da 1.0; não deixar o catálogo como decoração. A complexidade deve vir de escolhas logísticas e alternativas compreensíveis, sem cadeias excessivas de subprodutos.

O Update 0.41 estabilizou a liga de níquel-cromo: 2 minérios de níquel e 2 de cromo entram na fundidora e produzem nichrome para a perfuradora avançada; o modo automático reconhece um lote completo sem alterar as receitas anteriores. O Update 0.42 dá um segundo uso ao níquel em fios e circuitos: uma barra rende dois fios na estiradora, e esses fios podem formar circuitos sozinhos ou misturados a cobre. Plano `d082ab7`/Actions #98 e código `8eafb16`/Actions #99 verdes. O Update 0.43 está planejado para usar estanho e cobre na receita curta de bronze.

## 5. Criaturas e espécies

O gerador combina partes visuais, tipo, atributos, habitat, dieta e comportamento. Uma identidade pode usar `world_seed + species_seed + template_version`, para que um catálogo raro continue reconhecível em saves e compartilhamentos. A aleatoriedade deve multiplicar combinações válidas sem criar espécies impossíveis de renderizar ou balancear.

Comportamento sugerido para uma primeira escada de IA:

1. Ambiental: vaguear, alimentar-se, procurar abrigo.
2. Predador: detectar presa em alcance, perseguir, abandonar se for perigoso, atacar ou emboscar.
3. Criatura domesticável: responder ao dono e participar de batalhas automáticas.
4. Espécie inteligente: usar rotinas, profissão, relações, agenda e objetivos em versões futuras.

Atualizar IA distante em intervalos maiores e manter decisões táticas locais em frequência alta. Isso conserva a sensação de inteligência sem simular cada entidade complexamente a cada quadro.

O Update 0.34 conecta a fauna à geografia: os mesmos sete indivíduos e arquétipos recebem preferências de habitat na escolha de onde surgem. A distribuição usa as três regiões já geradas por seed e mantém presas e predadores próximos o suficiente para que a IA existente continue encontrando alvos. A movimentação não fica limitada ao habitat; templates, campos de save e decisões por quadro não mudam.

## 6. NPCs, relações e cidades

NPCs gerados têm profissão, rotina, casa/local de trabalho, relações e necessidades compatíveis com a vila. Ações de jogador alteram reputação, comércio, ajuda, missões e risco de hostilidade. Uma cidade criada pelo jogador pode conter porto, ferreiro, moradias, produção e defesas. Grupos hostis ou dungeons podem atacá-la.

A rota cooperativa oferece acesso gradual a serviços e recursos por reputação, missões e presença. Recrutar moradores permite que mantenham sua profissão em postos de trabalho da cidade ou da nave. A rota de dominação/trabalho forçado é opcional e deve ter custo sistêmico explícito: fuga, sabotagem, revolta, perda de comércio ou retaliação. Relações e atos hostis podem persistir entre locais; um NPC ou facção prejudicada pode reconhecer o jogador numa viagem posterior e iniciar uma resposta que tenha meios e motivo no mundo.

## 7. Combate e progressão

- Ação em tempo real, com ataque, defesa/esquiva e habilidade.
- Um eixo principal de dano e defesa para a primeira progressão; evitar múltiplos tipos de dano e uma tabela extensa de resistências antes de existir necessidade demonstrada.
- Habilidade associada a cada arma ou família de armas.
- Equipamentos e acessórios afetam velocidade, altura de salto, pulo duplo e outras estratégias.
- Uma escala de defesa consistente limita explosões de poder.
- Chefes têm conjuntos de ataques legíveis, variação controlada e oportunidades de punição.
- Adaptação a hábitos do jogador é leve e configurável; nunca anula uma estratégia válida.
- Combates entre criaturas são em tempo real e visíveis, com habilidades, tipos, nível, equipamentos, acessórios e poções/itens consumíveis que o jogador pode usar para apoiar seu companheiro durante o confronto.
- Exploração, chefes, indústria e comércio entregam recompensas equivalentes em poder para não forçar uma única rota.

## 8. Dungeons e eventos

Dungeons podem combinar módulos de sala com conectores e regras de profundidade. Guardiões controlam acesso a tesouros ou à desmontagem da estrutura. Mini-chefes podem destravar setores. Algumas dungeons conectam superfície e subsolo; dungeons espaciais são uma etapa posterior.

Um evento deve registrar: causa, local, participantes, objetivo, janela de resposta, recompensa/risco e resultado. Evento de cargueiro deve vir de uma rota e manifesto reais. Evento de ataque deve vir de uma facção, necessidade ou conflito. Isso evita aparições arbitrárias sem relação com o mundo.

## 9. Espaço e rede de carga

Naves têm módulos funcionais e visuais separados, peso, capacidade de motor, combustível, armas, tripulação, computador e carga; permanecem em órbita e não pousam nos planetas. Tripulantes recrutados mantêm profissões e podem operar postos e pequenas linhas de produção. Módulos industriais podem ser lançados de uma instalação planetária por foguetes. Buracos negros são uma possível ligação entre escalas do mapa, sujeita a custos e regras que preservem a logística de combustível. O mapa espacial contém planetas, luas, postos, rotas, comunidades, cargueiros e encontros. Cada local tem condições e conteúdo próprios.

Uma rede de carga conecta produtores e consumidores e produz manifesto e histórico. O computador da nave pode revelar origem e destino da carga. O jogador pode criar rotas, vender itens, interceptar naves e rastrear os elos anteriores para descobrir por que uma carga existia.

## 10. Salvamento e consistência

Guardar seed do mundo, versão do gerador, alterações do jogador e estado de simulação essencial. Atualizações futuras precisam tratar saves antigos de maneira explícita. Identidades persistentes e resultados determinísticos facilitam replays, eventos orgânicos e eventual rede/PvP.
