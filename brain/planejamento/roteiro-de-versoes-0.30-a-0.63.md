# Roadmap de versões: 0.30–0.63

## Update 0.30 — Liga de aço

**Objetivo:** acrescentar uma receita curta com dois minérios e dar um uso imediato à liga na progressão industrial.

- Uma fundidora com `iron_ore` e `carbon_ore` disponíveis produz uma `steel_plate` por ciclo de 2,2 s.
- A liga consome um minério de ferro e um minério de carbono; minério excedente não é consumido. Sem o par, as receitas atuais de chapa de cobre e ferro continuam funcionando.
- Quando as duas entradas estão presentes, a fundidora prioriza aço. Linhas separadas permitem produzir aço, chapa de ferro e chapa de cobre em paralelo; a escolha nasce da logística, sem menu novo.
- A `steel_plate` é adicionada ao final de `STORAGE_ITEM_KINDS`, com nome, inventário, esteiras e save v25; saves v24 iniciam sem unidades de aço.
- A perfuradora avançada passa a custar 1 circuito, 1 chapa de ferro, 1 chapa de aço e 4 pedras. A liga tem uso concreto desde a primeira versão.
- Sem novos prédios, som, imagens geradas, química longa ou elementos sem uso.

Plano: [`update-0.30-liga-de-aco.md`](update-0.30-liga-de-aco.md).

- **Status:** estável; documentação `5441965` passou no run #74 e código `b8dc5b8` passou no run #75 com gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.31 — Seleção de receita da fundidora

**Objetivo:** deixar explícito qual material cada fundidora produz, preservando o modo automático que usa o aço quando há ferro e carbono juntos.

- `E` perto da fundidora percorre `Automático → Chapa de cobre → Chapa de ferro → Aço → Automático` na máquina mais próxima.
- Automático mantém a regra atual: ferro + carbono no buffer priorizam aço; sem o par, seguem as receitas atuais.
- Chapa de cobre consome cobre ou carbono; chapa de ferro consome ferro; aço exige um ferro e um carbono. Modos específicos aguardam seus insumos, sem trocar silenciosamente para outra receita.
- Trocar o modo zera o tempo parcial do ciclo, mas não consome nem devolve minério.
- Status da fábrica e mensagem da interação mostram modo escolhido e produto; receita bloqueada conserva os insumos.
- Save v26 persiste o modo; saves v25 ou anteriores carregam em `Automático` e mantêm o restante do estado.
- Sem itens, construções, máquinas, imagens ou sons novos.

Plano: [`update-0.31-receita-fundidora.md`](update-0.31-receita-fundidora.md).

- **Status:** estável; documentação `a36d6a4` passou no Actions run #76 e código `7675846` passou no run #77 com gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.32 — Indicador de receita da fundidora

**Objetivo:** permitir que o jogador leia a configuração de cada fundidora e organize linhas paralelas com menos tentativa e erro.

- Exibir em cada fundidora um selo pequeno com `AUTO`, `Cu`, `Fe` ou `AÇO`.
- Usar texto e fundo de alto contraste em uma área compacta do azulejo; não cobrir a direção de saída nem o centro da máquina.
- Explicar no HUD que `E` perto da fundidora percorre os quatro modos.
- Reutilizar o modo e o save v26 existentes; sem alterar receitas, tempos, recursos, custos ou compatibilidade.
- Sem imagens ou sons gerados.

Plano: [`update-0.32-indicador-fundidora.md`](update-0.32-indicador-fundidora.md).

- **Status:** estável; documentação `4dfb456` passou no Actions run #78 e código `fcce576` passou no run #79 com gameplay, exports Android/Web/Windows, uploads e Pages.

## Update 0.33 — Biomas e recursos regionais

**Objetivo:** transformar uma superfície procedural genérica em regiões reconhecíveis que dão motivos distintos para explorar e instalar linhas de mineração.

- Gerar três biomas pela seed: `Floresta`, `Deserto` e `Terras altas`.
- Garantir floresta e recursos iniciais junto ao ponto de entrada; outros setores variam em madeira, cobre/carbono, ferro e pedra.
- Recolorir grama e rocha com paletas por bioma e mostrar o nome da região no HUD.
- Manter a topologia atual do terreno, água, cavernas, vila e dungeon; sem itens, receitas ou assets novos.
- Derivar o mapa de biomas da seed ao carregar e conservar os recursos modificados nos dados de save v26; sem migração.
- Clima, habitabilidade, aquecimento de máquinas e fundações ficam para depois.

Plano: [`update-0.33-biomas-regionais.md`](update-0.33-biomas-regionais.md).

- **Status:** estável. Documentação `f8bb4a5`/Actions #80 e código `b09e890`/Actions #81 passaram gameplay, exports Android/Web/Windows e deploy Pages; save v26 foi mantido.

## Update 0.34 — Habitats regionais da fauna

**Objetivo:** dar função ecológica às regiões do planeta, ligando a distribuição dos animais aos biomas procedurais.

- Manter o elenco e a população atuais: três herbívoros, dois animais pequenos e dois predadores.
- Usar preferências de habitat por arquétipo para sortear células de surgimento entre floresta, deserto e terras altas, com busca limitada e alternativa segura quando o habitat preferido não tiver uma célula válida.
- Preservar variedade entre regiões e a sobreposição necessária para que predadores encontrem presas; indivíduos podem cruzar as fronteiras com a IA atual.
- Usar a seed para reproduzir posições, identidades e distribuição; não alterar rotinas, dieta, captura, batalha, itens ou save.
- Não adicionar animais, assets, som ou simulação de ambiente neste pacote.

Plano: [`update-0.34-habitats-regionais.md`](update-0.34-habitats-regionais.md).

- **Status:** estável. Documentação `b1282d7`/Actions #82 e código `52e6786`/Actions #83 passaram gameplay, exports Android/Web/Windows e deploy Pages, sem migração de save.

## Regra de versão dada pelo usuário

Os números 0.x continuam enquanto qualquer item da visão do usuário estiver faltando. **A 1.0 só fecha quando todo esse escopo offline estiver implementado e estável**, incluindo exploração espacial, logística entre planetas, catálogo químico completo, eventos e entidades controladas pelo jogo. Multiplayer e combate entre jogadores não fazem parte desse escopo. O antigo corte “planeta em 1.0, espaço em 2.0” não vale mais. As ideias próprias do assistente só começam depois de fechar a 1.0.

## Updates 0.35–0.39 — entregues

- **0.35 — Trem de carga entre depósitos:** linha reta entre dois depósitos, carga filtrada, combustível finito, persistência e migração v26→v27. Estável: documentação `39001ce`/Actions #84; código `d6f4ca2`/Actions #85. Plano: [`update-0.35-trem-de-carga.md`](update-0.35-trem-de-carga.md).
- **0.36 — Espécies inteligentes:** moradores com espécie, identidade por seed, aparência simples e save v28. Estável: documentação `481f1c0`/Actions #86; código `d63ffd1`/Actions #87. Plano: [`update-0.36-especies-inteligentes.md`](update-0.36-especies-inteligentes.md).
- **0.37 — Silício e wafer:** recurso por seed/bioma, processamento, logística e uso na perfuradora avançada; save v29. Estável: documentação `764526a`/Actions #88; código `cdec09e`/Actions #89. Plano: [`update-0.37-silicio-e-wafer.md`](update-0.37-silicio-e-wafer.md).
- **0.38 — Alumínio industrial:** minério, placa, logística e uso na esteira rápida; save v30. Estável: documentação `d20c7b2`/Actions #90; código `74ec3ea`/Actions #91. Plano: [`update-0.38-aluminio-industrial.md`](update-0.38-aluminio-industrial.md).
- **0.39 — Pilares sincronizados:** depósitos superficiais e pilares de caverna compartilham identidade e reserva; save v30 reconstrói os vínculos. Estável: documentação `ac4ce92`/Actions #92; código `d828432`/Actions #93. Plano: [`update-0.39-pilares-sincronizados.md`](update-0.39-pilares-sincronizados.md).

## Update 0.40 — Catálogo periódico de recursos

**Objetivo:** estabelecer a base de dados e a representação jogável de todos os 118 elementos químicos pedidos pelo usuário, preservando as cadeias existentes.

- Cada elemento recebe número atômico, símbolo, nome em português, classe/origem e ID persistente; o catálogo não depende de nomes traduzidos para salvar partidas.
- IDs atuais de cobre, carbono, ferro, silício e alumínio permanecem compatíveis com saves, construções, filtros e receitas já publicadas.
- A interface do catálogo permite consultar identidade, descoberta e origem dos recursos sem listar 118 entradas no HUD principal.
- Recursos e produtos químicos usam os sistemas existentes de inventário, mineração, esteira, depósito, fundidora e mercado; nenhum novo item fica sem uso inicial.
- A geração continua seedada e limitada por origem, região e abundância. Elementos que exigem síntese avançada ficam identificados como tais e recebem uma rota de obtenção planejada antes da 1.0.
- Saves atuais migram sem perda de recursos, cargas, receitas, construções ou descoberta; manter verificação de gameplay e exports Android/Web/Windows/Pages.

Plano: [`update-0.40-catalogo-periodico.md`](update-0.40-catalogo-periodico.md).

- **Estável:** catálogo jogável dos 118 elementos, depósitos seedados, fundição genérica, tela, comércio e migração v30→v31; gameplay, exports Android/Web/Windows e Pages passaram. Plano documental `8a9264b`/Actions #94; código `a10a51d`/Actions #95.

## Update 0.41 — Liga de níquel e cromo

**Objetivo:** transformar dois elementos do catálogo periódico em uma liga industrial com uso claro, expandindo a cadeia química e a logística sem criar uma receita longa.

- Usar 2 minérios de níquel e 2 minérios de cromo como insumos da fundidora para produzir 1 barra de nichrome (liga de níquel-cromo).
- Integrar a receita à seleção manual e automática da fundidora, preservando os modos e saves existentes.
- Dar à liga uma função prática como requisito unitário para construir uma perfuradora avançada nova, e permitir que ela percorra esteiras, depósitos, trens e mercado já existentes.
- No modo automático, escolher nichrome apenas quando ambos os minérios estiverem disponíveis; manter a saída e o buffer bloqueados sem perda se a receita não puder concluir.
- Manter buffers quando qualquer insumo ou saída estiver bloqueado; não consumir parcialmente materiais em uma tentativa sem espaço.
- Migrar saves v31 para v32 sem apagar inventário, receitas, cargas, construções ou progresso.
- Verificar gameplay e exports Android/Web/Windows/Pages.

Plano: [`update-0.41-liga-de-niquel-cromo.md`](update-0.41-liga-de-niquel-cromo.md).

- **Estável:** receita de nichrome na fundidora com 2 minérios de níquel e 2 de cromo, custo da perfuradora avançada, mercado/logística e save v32 com migração v31; gameplay, exports Android/Web/Windows e Pages passaram. Plano documental `56f04ab`/Actions #96; código `63c1ef7`/Actions #97.

## Update 0.42 — Fio de níquel e receita alternativa de circuito

**Objetivo:** permitir que a indústria converta níquel em um condutor e use fios de cobre e níquel como alternativas equivalentes para circuitos, ajudando partidas e planetas com distribuições diferentes de recursos.

- A estiradora mantém a receita de 1 placa de cobre → 2 fios de cobre e aceita também 1 barra de níquel → 2 fios de níquel.
- A montadora de circuitos e a receita manual aceitam 2 fios no total — cobre, níquel ou uma combinação — mais 1 placa de ferro.
- Fios de níquel são itens identificáveis de inventário e circulam na logística, no depósito, no trem e no mercado.
- A fila da estiradora guarda o tipo dos fios ainda não enviados; sem saída disponível, conserva quantidade e tipo.
- Saves v32 migram para v33 sem perda. Fios pendentes de saves antigos são tratados como fios de cobre, preservando a receita anterior.
- Verificar gameplay e exports Android/Web/Windows/Pages.

Plano: [`update-0.42-fio-de-niquel-e-circuitos.md`](update-0.42-fio-de-niquel-e-circuitos.md).

- **Estável:** estiradora de níquel, circuitos de cobre/níquel, logística/mercado e save v33 com migração v32; gameplay, exports Android/Web/Windows e Pages passaram. Plano `d082ab7`/Actions #98; código `8eafb16`/Actions #99.

## Update 0.43 — Bronze para locomotivas

**Objetivo:** dar uso industrial ao estanho do catálogo periódico com uma liga de bronze curta e necessária para construir a locomotiva de carga.

- A fundidora transforma 2 minérios de cobre e 1 minério de estanho em 1 barra de bronze, no modo automático ou selecionável.
- Duas barras de bronze entram no custo da locomotiva junto aos aços e circuitos já exigidos.
- Bronze circula por esteiras, depósitos, filtros, trem e mercado; receitas incompletas ou saídas bloqueadas não consomem material.
- Saves v33 migram para v34 sem perder inventário, construções ou rotas.

Plano: [`update-0.43-bronze-para-locomotivas.md`](update-0.43-bronze-para-locomotivas.md).

- **Estado:** estável; plano `6d86d49`/Actions #100 e código `49167b4`/Actions #101 verdes, gameplay, exports Android/Web/Windows e Pages passaram.

## Update 0.44 — Bioma vulcânico e fundação refratária

Plano: [`update-0.44-bioma-vulcanico-fundacao.md`](update-0.44-bioma-vulcanico-fundacao.md).

- **Estado:** estável; plano `2c12bbd`/Actions #102 e código `363594b`/Actions #103 verdes, gameplay, exports Android/Web/Windows e Pages passaram.
- **Escopo:** gerar terreno vulcânico por seed; lava bloqueia caminhada e máquinas até a construção de uma fundação refratária; fundações persistem sob máquinas e em saves v35.

## Update 0.45 — Frio ambiental e aquecedores

Plano: [`update-0.45-frio-e-aquecedores.md`](update-0.45-frio-e-aquecedores.md).

- **Estado:** estável; plano `c5270de`/Actions #104 e código `50d3f87`/Actions #105 verdes, gameplay, exports Android/Web/Windows e Pages passaram.
- **Escopo:** região congelada procedural; aquecedores usam a rede elétrica existente e mantêm máquinas e logística ativas dentro do seu alcance.

## Update 0.46 — Satélite orbital e visão do planeta

Plano: [`update-0.46-satelite-orbital.md`](update-0.46-satelite-orbital.md).

- **Estado:** estável; plano `30d3753`/Actions #106 e código `dc5c74f`/Actions #107 verdes, gameplay, exports Android/Web/Windows e Pages passaram.
- **Escopo:** base de lançamento industrial; satélite de levantamento libera a visão do planeta inteiro.

## Update 0.47 — Jogabilidade mobile e leitura visual

Plano: [`update-0.47-jogabilidade-mobile-ui.md`](update-0.47-jogabilidade-mobile-ui.md).

- **Estado:** estável. Documentação `68a32ca`/Actions #109 e código `bac960d`/Actions #110 verdes em gameplay, exports Android/Web/Windows e GitHub Pages.
- **Escopo:** joystick e ações de toque, HUD de jogo com inventário e hotbar, painel de debug opcional, terreno em pixel art 16×16 e árvores com copa maior que a colisão do tronco; código e testes divididos em arquivos de até 400 linhas.

## Update 0.48 — Nave modular e propulsão orbital

Plano: [`update-0.48-nave-modular.md`](update-0.48-nave-modular.md).

- **Estado:** estável. Plano `b70c4a9`/Actions #111 e código `6a93002`/Actions #112 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** montar uma nave em grade touch de até 128 módulos conectados; alternar deck lógico/visual; acompanhar massa, empuxo e combustível; lançar apenas projetos viáveis e manter a nave em órbita sem pouso.

## Update 0.49 — Rotas orbitais e sistema local

Plano: [`update-0.49-rotas-orbitais.md`](update-0.49-rotas-orbitais.md).

- **Estado:** estável em `master` (`11cbdaa`, Actions #114 verde); plano documental `598a499`, Actions #113 verde.
- **Escopo:** mapa local seedado, viagens entre órbitas procedurais, custo de combustível pela massa/empuxo, retorno sem encalhe e migração de save v37→v38; sem pouso em superfície.

## Update 0.50 — Interface mobile e leitura de jogo

Plano: [`update-0.50-interface-mobile-legivel.md`](update-0.50-interface-mobile-legivel.md).

- **Estado:** estável em `master` (`59f030a`, Actions #117 verde); plano documental `5367cff`, Actions #116 verde.
- **Escopo:** ajustar a UI touch existente para telas pequenas sem sobreposição, tornar mochila/ações e primeiro passo evidentes, recolher ajuda longa e debug na partida, e dar leitura distinta a montanha/rocha e lava com tiles pixel art 16×16. O joystick, inventário/hotbar, árvores de copa ampla e arte 16×16 já constam como entregues em 0.47; este update corrige gaps observáveis sem reconstruí-los.

## Update 0.51 — Rede local de cargueiros

Plano: [`update-0.51-rede-de-cargueiros.md`](update-0.51-rede-de-cargueiros.md).

- **Estado:** estável em `master` (`1e50b04`, Actions #120 verde); plano inicial `75d0b15` e ajuste de identidade `a254263`.
- **Escopo:** rota local seedada de placas de ferro ligadas a uma origem produtora e à demanda do estaleiro, posição e manifesto legíveis no mapa, histórico salvo v39, além de ícone pixel art e nome visível `AIFactory` nos builds Android e Windows. Combate/saque e rede entre galáxias continuam em atualizações seguintes.

## Update 0.52 — Entreposto orbital e comércio local

Plano: [`update-0.52-entreposto-orbital.md`](update-0.52-entreposto-orbital.md).

- **Estado:** estável em `master`; plano documental `4f7059c` e código `671f6d2`, Actions #122 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** tornar o destino do cargueiro um entreposto utilizável: vender placas de ferro ao estaleiro com limite diário, comprar combustível refinado de estoque finito, abastecer tanques enquanto a nave está em órbita, salvar o estado do mercado em v40 e remover `PES` do identificador Android do app.

## Update 0.53 — Rede de abastecimento orbital

Plano: [`update-0.53-rede-de-abastecimento-orbital.md`](update-0.53-rede-de-abastecimento-orbital.md).

- **Estado:** estável em `master`; código `c51b29e`, Actions #124 verdes em gameplay, Android/Web/Windows e Pages.
- **Escopo:** representar um cargueiro periódico de combustível refinado entre a refinaria do planeta inicial e o estaleiro orbital. A chegada física da remessa aumenta o estoque limitado; o saldo não reseta por dia e persiste em save v41. O mapa mantém o estado da rota em texto, sem ícones de cargueiro animados.

## Update 0.54 — Inventário, painel de desenvolvedor e biomas V2

Plano: [`update-0.54-inventario-e-biomas-v2.md`](update-0.54-inventario-e-biomas-v2.md).

- **Estado:** estável. Código `dd3c1ac`; Actions #126 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** inventário em grade com arrastar, trocar, combinar e dividir pilhas em save v42; painel de dados escondido e alternado por F3 apenas em desktop sem touch; câmera 1,3× mais próxima; transições de biomas guiadas por temperatura/umidade; personagem estático mais legível em pixel art; UI refinada sem novas animações.

## Update 0.55 — Rumor do explorador

Plano: [`update-0.55-rumor-do-explorador.md`](update-0.55-rumor-do-explorador.md).

- **Estado:** estável. Código `a679b22`; Actions #128 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** após concluir o pedido do explorador, aceitar uma pista determinística de bioma/direção/distância até a dungeon real, derrotar o guardião e voltar por créditos e reputação, com estado no save v43.

## Update 0.56 — Resfriamento industrial

Plano: [`update-0.56-resfriamento-industrial.md`](update-0.56-resfriamento-industrial.md).

- **Estado:** estável. Código `5e81287`; Actions #130 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** em células com temperatura acima do limite industrial, máquinas e logística param até um cooler ligado cobrir seu alcance ortogonal de quatro células; pausas preservam carga e progresso. O cooler usa placas de alumínio, aço e circuito, consome uma vaga de energia e não para por temperatura. Acesso por Shift+F2 e hotbar touch; sem novo formato de save, mantendo v43.

## Update 0.57 — Alerta térmico na HUD

Plano: [`update-0.57-alerta-termico-hud.md`](update-0.57-alerta-termico-hud.md).

- **Estado:** estável. Código `b139dee`; Actions #132 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** a HUD normal mostra um alerta curto só quando uma máquina ou carga está pausada por frio/calor, informa a quantidade de estruturas e a solução correta. Desktop e touch usam a mesma informação; o painel F3 continua reservado aos detalhes de desenvolvimento.

## Update 0.58 — Ferreiro abastece a fundidora

Plano: [`update-0.58-ferreiro-abastece-fundidora.md`](update-0.58-ferreiro-abastece-fundidora.md).

- **Estado:** estável. Código `cab28c7`; Actions #134 passou em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** um ferreiro cooperativo contratado e em expediente abastece a fundidora vinculada com minérios exigidos pela receita, retirados de um depósito ortogonalmente adjacente. O abastecimento respeita a receita selecionada, o espaço do buffer e os itens já suficientes; não altera a velocidade de +50% existente nem o save v43. Status da máquina e confirmação de contratação explicam a necessidade do depósito.

## Update 0.59 — Marco urbano

Plano: [`update-0.59-marco-urbano.md`](update-0.59-marco-urbano.md).

- **Estado:** estável. Plano `f2034df`/Actions #135 e código `a32891b`/Actions #136 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** construir um marco em terreno seguro fora dos distritos existentes para liberar um novo raio de construção; muralhas e torres existentes passam a aceitar esse raio. A construção fica registrada no mapa de edifícios da cidade e reutiliza o save v43.

## Update 0.60 — Defesa dos distritos

Plano: [`update-0.60-defesa-distritos.md`](update-0.60-defesa-distritos.md).

- **Estado:** estável. Plano `cefd901`/Actions #137 e código `baa7c9f`/Actions #138 verdes em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** uma dungeon próxima pode atacar o distrito urbano alcançável mais próximo; torres e muralhas locais passam a defender o alvo escolhido. Persistir o alvo em `village_raid` existente e manter compatibilidade com saves v43.

## Update 0.61 — Urânio como combustível

Plano: [`update-0.61-uranio-combustivel.md`](update-0.61-uranio-combustivel.md).

- **Estado:** estável. Plano `bf65738`/Actions #139 e código `3ab3b91`/Actions #140 passaram em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** lingote de urânio refinado na fundidora fornece seis cargas ao gerador existente; uso manual e por correia respeita a capacidade e mantém carbono/combustível refinado como alternativas.

## Update 0.62 — Veio de urânio na dungeon

Plano: [`update-0.62-veio-de-uranio-na-dungeon.md`](update-0.62-veio-de-uranio-na-dungeon.md).

- **Estado:** estável. Plano `fa14ab1`/Actions #141 e código `1dd4205`/Actions #142 passaram em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** uma jazida subterrânea determinística de 6–10 minérios fica na câmara de saída da dungeon. O jogador a acessa após derrotar o guardião, minera urânio e usa a fundidora e o gerador já existentes; save v43 permanece compatível.

## Update 0.63 — Porão de carga da nave

Plano: [`update-0.63-porao-de-carga.md`](update-0.63-porao-de-carga.md).

- **Estado:** estável em `master`; código `ef367be`, Actions #144 verdes em gameplay, exports Android/Web/Windows e Pages; importação Godot e suíte completa passaram. Plano `524117d`, Actions #143 verde.
- **Escopo:** instalar módulos de carga conectados, armazenar itens na nave, transferir unidades pelo painel da plataforma orbital antes ou durante voos, e incluir a carga na massa, empuxo e custo de combustível das rotas. Saves v43 existentes começam com porão vazio.
