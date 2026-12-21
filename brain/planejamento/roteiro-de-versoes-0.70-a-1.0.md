# Roadmap de versões: 0.70–1.0

## Update 0.70 — Reforma visual, interfaces e começo do zero

Plano: [`update-0.70-reforma-visual-e-jogabilidade.md`](update-0.70-reforma-visual-e-jogabilidade.md).

- **Estado:** estável em `master`; código `9287169`, Actions #146 verdes em gameplay, exports Android/Web/Windows e Pages. Importação Godot e suíte completa passaram localmente; inspeção visual aguarda uma sessão gráfica.
- **Escopo:** pacote maior inspirado nas imagens do usuário e em referências pesquisadas. Refazer sprites e paleta, dar identidades a personagens/criaturas, animar ferramenta e reação ao impacto, reorganizar inventário/fabricação e diálogo de NPC, e iniciar mundos novos com inventário vazio sem apagar saves existentes.

## Update 0.71 — Eventos orgânicos e registros de ocorrência

Plano: [`update-0.71-eventos-organicos.md`](update-0.71-eventos-organicos.md).

- **Estado:** estável em `master`: código `a4dfcff`; Actions #148 verde para smoke test, exports Android/Web/Windows, uploads e Pages. A corrida de importação do #147 foi corrigida com `--import`; a suíte completa passou localmente. Revisão manual da janela gráfica sem evidência por falta de desktop nesta sessão.
- **Escopo:** conectar eventos legíveis a caçadas reais, raids de dungeon e cargueiros que já percorrem rotas/manifiestos válidos. Registrar causa, local, participantes, objetivo, janela de resposta, risco/recompensa e resultado, com save/load e painel de eventos.

## Update 0.72 — Reforço de arte e interface

Plano: [`update-0.72-art-e-interface.md`](update-0.72-art-e-interface.md).

- **Estado:** estável em `master`; código `a4bab4a`, Actions #151 verde em gameplay, exports Android/Web/Windows e Pages. Importação e suíte completa passaram localmente; abertura visual bloqueada por falta de X11/Wayland.
- **Escopo:** revisar o mundo, personagens, criaturas, itens e feedback de ação com as referências visuais do usuário; transformar a mochila numa grade claramente arrastável e reforçar a fabricação inicial, a leitura das janelas e a apresentação de NPCs.

## Update 0.73 — Cidade em expansão e novos moradores

Plano: [`update-0.73-cidade-em-expansao.md`](update-0.73-cidade-em-expansao.md).

- **Estado:** estável em `master`; código `511598f`, Actions #153 verde em gameplay, exports Android/Web/Windows e Pages. Importação e suíte completa passaram localmente; controle visual indisponível nesta sessão.
- **Escopo:** tornar moradias construídas no distrito urbano uma capacidade real; depois de um dia, casas vagas podem receber moradores procedurais com identidade, profissão, rotina e pedido existentes. Registrar a chegada como evento ligado à casa e ao morador.

## Update 0.74 — Contratos pela janela de NPC

Plano: [`update-0.74-contratos-painel-npc.md`](update-0.74-contratos-painel-npc.md).

- **Estado:** estável em `master`; código `ed52ef4`, Actions #155 passou gameplay, exports Android/Web/Windows e Pages. Importação e suíte completa passaram localmente; controle gráfico indisponível nesta sessão.
- **Escopo:** expor contratar/dispensar fazendeiros e ferreiros dentro da janela do morador, mostrar pré-requisitos e local de trabalho, e fazer o mesmo controle funcionar por mouse, toque e atalho existente.

## Update 0.75 — Acessórios equipáveis do jogador

Plano: [`update-0.75-acessorios-equipaveis.md`](update-0.75-acessorios-equipaveis.md).

- **Estado:** estável em `master`; código `b81a559`, Actions #157 verde em gameplay, exports Android/Web/Windows e Pages. Importação Godot e suíte completa passaram localmente.
- **Escopo:** tornar os espaços de pernas e acessório da mochila funcionais, com botas que aumentam a velocidade e um broche que reduz golpes fortes; permitir equipar por arrastar no desktop e por toque no mobile, fabricar pela mochila e preservar os itens no save.

## Update 0.76 — Tripulação e fundição orbital

Plano: [`update-0.76-tripulacao-e-fundicao-orbital.md`](update-0.76-tripulacao-e-fundicao-orbital.md).

- **Estado:** estável em `master`; código `fa6c222`, Actions #159 verde em gameplay, exports Android/Web/Windows e Pages. Importação e suíte completa passaram localmente.
- **Escopo:** instalar alojamento e fundição na nave, recrutar cooperativamente um ferreiro elegível e transformar minério de ferro e carbono da carga em placas de aço durante a órbita; salvar tripulação e progresso no save v45.

## Update 0.77 — Segundo ofício e hidroponia orbital

Plano: [`update-0.77-hidroponia-e-tripulacao.md`](update-0.77-hidroponia-e-tripulacao.md).

- **Estado:** estável em `master`; código `53c9218`, Actions #161 verde em gameplay, exports Android/Web/Windows e Pages; importação e suíte completa passaram localmente.
- **Escopo:** ampliar o alojamento a dois tripulantes, permitir embarcar um fazendeiro e automatizar uma hidroponia que transforma sementes em comida e sementes dentro da capacidade da carga; salvar o novo progresso em v46 e preservar tripulação v45.

## Update 0.78 — Interceptação e saque de cargueiro

Plano: [`update-0.78-interceptacao-cargueiro.md`](update-0.78-interceptacao-cargueiro.md).

- **Estado:** estável em `master`; código `cab4ca7`, Actions #163 verde em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** preparar canhão e cápsula de abordagem, desabilitar o cargueiro carregado da rota local com munição/combustível e recolher o manifesto respeitando o porão; registrar a perda no destino e salvar combate/saque em v47.

## Update 0.79 — Levantamento orbital procedural

Plano: [`update-0.79-levantamento-orbital.md`](update-0.79-levantamento-orbital.md).

- **Estado:** estável em `master`; código `b95ada5`, Actions #165 verde em gameplay, exports Android/Web/Windows e Pages.
- **Escopo:** instalar scanner na nave, reconhecer deterministicamente ambiente e assinaturas de recursos em cada corpo local, preservar a reserva de retorno e salvar descobertas em v48; nave continua em órbita.

## Update 0.80 — Arte, interface e feedback de ação

Plano: [`update-0.80-arte-e-interacao.md`](update-0.80-arte-e-interacao.md).

- **Estado:** estável em `master`, código `a805b98`, Actions run `50530645377` verde para gameplay, Android/Web/Windows e Pages.
- **Escopo:** revisar arte pixelada do mundo, avatar, criaturas e itens; transformar mochila e telas de NPC em janelas de slots claras; mostrar ferramenta na mão e feedback animado em coleta e combate; manter F3 no desktop e não dar correias/máquinas no início.

## Update 0.81 — Expedição de superfície por cápsula

Plano: [`update-0.81-expedicao-de-superficie.md`](update-0.81-expedicao-de-superficie.md).

- **Estado:** estável em `master`, código `01d25cc`, Actions run `50533209623` verde para gameplay, Android/Web/Windows e Pages.
- **Escopo:** retroajustar nave antiga na doca orbital inicial e descer por cápsula a três superfícies proceduralmente geradas, colher depósitos reconhecidos e retornar com combustível reservado; salvar jazidas por corpo em v49 e manter a nave principal na órbita.

## Update 0.82 — Fauna viva nas expedições

Plano: [`update-0.82-ecologia-superficies.md`](update-0.82-ecologia-superficies.md).

- **Estado:** estável em `master`, código `3712384`, Actions run `50536431619` verde para gameplay, Android/Web/Windows e Pages.
- **Escopo:** gerar fauna determinística por corpo, reutilizar IA/captura/batalha existentes, expor ações no painel da cápsula e salvar habitats por corpo em v50.

## Update 0.83 — Reforma visual: personagens, mundo e interface

Plano: [`update-0.83-reforma-visual.md`](update-0.83-reforma-visual.md).

- **Estado:** estável em `master`, código `ee443ec`, Actions `50540487960` verde para gameplay, Android/Web/Windows e Pages.
- **Escopo entregue:** aumentar jogador, NPCs e criaturas; reforçar variação e paleta de terreno, ícones de itens, janelas e animações de impacto; manter mochila em grade arrastável e exigir craft da primeira correia. A revisão da janela completa ficou pendente por indisponibilidade da sessão gráfica.

## Update 0.84 — Cavernas orbitais e veios sincronizados

Plano: [`update-0.84-cavernas-orbitais.md`](update-0.84-cavernas-orbitais.md).

- **Estado:** estável em `master` no commit `e2253db`; Actions run `50541809115` passou gameplay, Android, Web, Windows e Pages.
- **Escopo:** gerar uma caverna compacta por corpo, ligar salas e túneis à superfície, sincronizar a quantidade de veios minerais nas duas camadas, adicionar controles de subida/descida e salvar em v51.

## Update 0.85 — Ruína e guardião orbital

Plano: [`update-0.85-ruina-guardiao-orbital.md`](update-0.85-ruina-guardiao-orbital.md).

- **Estado:** estável em `master`; código `7f9b329`, save v52 e Actions run #179 passaram smoke test, exports Android/Web/Windows e Pages.
- **Escopo:** acrescentar uma ruína opcional às cavernas existentes, guardião com sinais de ataque e cofre que libera um elemento útil do corpo; salvar estado por corpo em v52.

## Update 0.86 — Memória do manifesto

Plano: [`update-0.86-memoria-do-manifesto.md`](update-0.86-memoria-do-manifesto.md). Ideia: [`../ideias-assistente/minijogo-memoria-do-manifesto.md`](../ideias-assistente/minijogo-memoria-do-manifesto.md).

- **Estado:** estável em `master`; código `21d9616`, save v53 e Actions run #181 passaram smoke test, exports Android/Web/Windows e Pages.
- **Escopo:** minijogo de memória no entreposto, ligado somente a um cargueiro real; vitória revela manifesto/rota, concede combustível útil uma vez por remessa e persiste em v53.

## Update 0.87 — Sessão PvP direta

**Registro histórico:** esta atualização nasceu de uma interpretação incorreta. A sessão entre jogadores não faz parte do jogo offline nem dos requisitos futuros da 1.0.

Plano: [`update-0.87-sessao-pvp-direta.md`](update-0.87-sessao-pvp-direta.md).

- **Estado:** estável em `master`; código `1370f72` e Actions run #183 passaram gameplay smoke, exports Android/Web/Windows e Pages.
- **Escopo:** provar uma sessão local de duas pessoas, com anfitrião autoritativo, conexão direta por endereço, mundo/seed identificados no handshake e presença/movimento remoto. Começar pela rede local; não incluir matchmaking ou serviço pago. Combate PvP, desconexão e retorno ficam para 0.88.

## Update 0.88 — Combate e retorno da sala PvP

**Registro histórico:** a sala e o combate entre instâncias foram retirados do escopo do produto; a 1.0 avalia combate local contra entidades do jogo.

Plano: [`update-0.88-combate-retorno-pvp.md`](update-0.88-combate-retorno-pvp.md).

- **Estado:** estável em `master`; código `7a78a81` e Actions #185 (`50555822544`) passaram gameplay smoke, exports Android/Web/Windows e Pages.
- **Escopo entregue:** duelo em tempo real com ataque e habilidade direcionais, esquiva, dano validado pelo anfitrião, vida por jogador, derrota sem perda de itens, reconexão temporária e expiração do estado. A rede real foi testada entre dois processos Godot em loopback; PvP Web HTTPS continua bloqueado por falta de host WSS confiável.

## Update 0.89 — Trabalho coercivo e consequências sociais

Plano: [`update-0.89-trabalho-coercivo-e-consequencias.md`](update-0.89-trabalho-coercivo-e-consequencias.md).

- **Estado:** estável em `master`; código `d347c2d` e Actions #187 passaram gameplay smoke, exports Android/Web/Windows e Pages.
- **Escopo entregue:** coerção de ferreiro/fazendeiro após intimidação, trabalho em posto compatível, dispensa, fuga e sabotagem após dois dias, consequências de reputação/integridade, interface de NPC, save v54 e migração v53.

## Update 0.90 — Análise espectral e usos periódicos

Plano: [`update-0.90-analise-espectral-e-usos-periodicos.md`](update-0.90-analise-espectral-e-usos-periodicos.md).

- **Estado:** estável em `master`; código `a740b13` e Actions #189 passaram suíte, smoke, exports Android/Web/Windows e Pages.
- **Escopo entregue:** modo de fundidora produz dado espectral para qualquer um dos 118 elementos; matriz na nave usa o produto para economizar combustível por trecho, sem criar 118 receitas.

## Caminho restante até 1.0

A 0.1–0.138 têm pacotes estáveis. O 0.137 passou 67 verificações e Actions #341; o 0.138 passou 68 verificações e Actions #343, com Android/Web/Windows e Pages publicados. O manifesto da nave do jogador cobre embarque, viagem, entrega, processamento, save/load e carga legada. A inspeção Web confirmou inventário e configurações em touch, F3 no desktop e zero erros JavaScript; nela foi encontrado um rótulo F3 antigo (0.79), que será corrigido no fechamento final. A 1.0 é o próximo e último pacote deste escopo: executar a auditoria final, alinhar o rótulo de versão e publicar os critérios completos sem abrir 0.139.

**Correção de escopo:** o jogo é offline e single-player. As implementações de sessão/PvP entre jogadores registradas nas versões 0.87–0.118 vieram de uma leitura equivocada do pedido por entidades que parecem jogadores. Essas notas permanecem como histórico do que foi publicado, mas multiplayer, rede, salas e combate entre jogadores não fazem parte do produto desejado nem bloqueiam a 1.0. Entidades humanoides ou com aparência de jogador são NPCs/adversários controlados pelo jogo.

- **0.85:** concluído e estável — dungeon opcional, guardião e recompensa nas cavernas orbitais.
- **0.86:** concluído e estável — minijogo original no entreposto, ligado a cargueiro real, rumor e combustível útil.
- **0.87:** histórico técnico — sala direta local para duas instâncias, implementada após uma interpretação incorreta de entidades humanoides como jogadores conectados; fora do escopo da 1.0.
- **0.88:** histórico técnico — combate entre instâncias e retorno de sala, pela mesma interpretação incorreta; fora do escopo da 1.0.
- **0.89:** concluído e estável — coerção, fuga/sabotagem, persistência v54 e interface desktop/mobile.
- **0.90:** concluído e estável — análise espectral para os 118 produtos, transporte por correias/depósitos, matriz de nave com economia de combustível, save v55 e migração v54. Suíte local e Actions #189 passaram; código `a740b13`.
- **0.91:** concluído e estável — HUD/joystick dimensionados para retrato, seis ações e hotbar sem corte, câmera mais próxima no mobile, inventário 9×3 e janela sem F3. Suíte local e Actions `50569889942` passaram; desktop e Web com toque emulado foram conferidos.
- **0.92:** concluído e estável — slots de cabeça, peito, pernas e três acessórios; drag-and-drop na mochila, seleção por toque, bônus e migração v55→v56. A mochila continua em grade e a fabricação em lista/grade. Suíte local e Actions `50574184614` passaram; UI publicada foi conferida em desktop e mobile 390×844; código `5def05a`.
- **0.93:** concluído e estável — quatro saídas industriais por classe, com consumidor real no casco, combustível, gerador e scanner; correias e depósitos aceitam as novas peças, análise espectral preservada e save v57 migra v56. Suíte completa local e Actions `50576757794` passaram smoke, Android, Web, Windows e Pages. Código `f51f96c`.
- **0.94:** concluído e estável — receitas em lista rolável com ingredientes, disponibilidade e ação de fabricação; mochila drag-and-drop e seis slots de equipamento permanecem independentes. Suíte local e Actions `50578270663` passaram; interface publicada revisada em desktop 1280×720 e mobile 390×844 sem erros JavaScript. Código `9934974`; [plano](update-0.94-receitas-em-lista.md).
- **0.95:** concluído e estável — martelo craftável com habilidade distinta, resposta limitada do guardião a esquivas repetidas e migração v57→v58. Suíte local e Actions `50581701682` passaram smoke, Android, Web, Windows e Pages; UI publicada conferida em desktop/mobile, sem erro JavaScript. Código `340ddd2`; [plano](update-0.95-armas-e-habilidades.md).
- **0.96:** histórico técnico — extensão do combate entre instâncias com espada e martelo; não é requisito da visão offline. [Registro](update-0.96-armas-no-pvp.md).
- **0.97:** histórico técnico — integração de armaduras ao combate entre instâncias; não é requisito da visão offline. [Registro](update-0.97-armaduras-no-pvp.md).
- **0.98:** concluído e estável — elmo de ferro, peitoral de cobre e grevas de cobre/ferro completam escolhas defensivas para cabeça, peito e pernas; as botas preservam a alternativa de mobilidade. Dez receitas de equipamento aparecem na lista; mochila arrastável e acessórios continuam separados. Actions `50589737691` passou smoke, Android, Web, Windows e Pages. Código `edff1fe`; [plano](update-0.98-progressao-de-armaduras.md).
- **0.99:** estável — Amuleto de Impulso reduz a recarga da esquiva no combate offline; qualquer integração de rede citada no registro é histórica e não faz parte do escopo. Código `c78fa7d8`; Actions `50591456579` passou smoke, exports Android/Web/Windows e Pages. UI publicada conferida no desktop e no mobile. [Plano](update-0.99-acessorio-de-impulso.md).
- **0.100:** estável — mochila com 36 espaços, HUD com ícones e tooltips, volumes separados, escala de controles e sensibilidade do joystick; preferências persistem. Suíte local e Actions `50600309242` passaram smoke, Android/Web/Windows e Pages. A interface foi conferida em 1280×720 e 390×844; os 36 slots ficam visíveis e a hotbar cabe a 140%. Código final `527a0a8`. [Plano](update-0.100-interface-e-configuracoes.md).
- **0.101:** estável — amuleto de salto vetorial com arco visual, um salto sobre água e segundo impulso no ar; `Alt` no desktop e ação por ícone no mobile. Suíte e Actions `50604682544` passaram smoke, exports Android/Web/Windows e Pages. Desktop e mobile publicados responderam sem erro JavaScript; inventário e configurações abriram e couberam na tela. Código `26b00e2`; [plano](update-0.101-salto-vetorial.md).
- **0.102:** estável — ícones pixel art nas ações touch e barra de construção, rótulos curtos e nomes/custos nos tooltips. Layout compacto separa status, construção, hotbar, joystick e ações em 480×320. Os 38 checks locais e Actions `50607774568` passaram smoke, Android/Web/Windows e Pages; publicação verificada sem erros JS em 1280×720, 390×844 e 480×320. Código final `54318ac`; [plano](update-0.102-icones-de-controle.md).
- **0.103:** estável — ícones e tooltips nos painéis de NPC, banca e eventos; Actions `50609656328` passou smoke, exports Android/Web/Windows e Pages; inspeção publicada em 1280×720, 390×844 e 480×320. Código `2ebd2a9`; [plano](update-0.103-paineis-contextuais.md).
- **0.104:** estável — ícones pixel art e tooltips para volumes, escala da interface, joystick e restaurar padrões; os cinco valores são gravados e restaurados. Actions `50612004193` passou smoke, Android/Web/Windows e Pages; UI publicada revisada em 1280×720, 390×844 e 480×320. Código `8fe3bfd`; [plano](update-0.104-icones-das-configuracoes.md).
- **0.105:** estável — o painel da expedição mostra temperatura e biomas com ícones e rolagem para telas baixas. Os 40 checks locais passaram; Actions `50614543808` passou smoke, Android, Web, Windows e Pages. A publicação respondeu em 200 em desktop e mobile touch, sem erros JavaScript. Código `bd8b7ce`; [plano](update-0.105-biomas-visiveis-na-expedicao.md).
- **0.106:** histórico técnico — ajustes de interface da sala entre instâncias; fora do escopo da visão offline. [Registro](update-0.106-pvp-escalavel-mobile.md).
- **0.107:** concluído e estável — fábricas persistentes nas superfícies orbitais aplicam clima local, energia, extração e processamento; lava exige fundação refratária. Suíte completa e Actions `50621156518` passaram smoke, Android/Web/Windows e Pages; publicação inspecionada em desktop, mobile e compacto. Código `f06a602`; [plano](update-0.107-fabrica-orbital-e-clima.md).
- **0.108:** concluído e estável — escala independente de botões táteis entre 80–125% e ícones com tooltips no cabeçalho e na troca de páginas da mochila. As 43 verificações locais passaram; Actions `50624761709` passou smoke, Android/Web/Windows e Pages. A inspeção abriu os painéis em desktop, mobile e compacto, e deixou achados de escala/ajuda de toque para 0.109. Código `0d4dee5`; [plano](update-0.108-botoes-toque-e-inventario-por-icones.md).
- **0.109:** concluído e estável — escala Web em viewport compacto/de alta densidade, dica correta de mouse/toque e rolagem completa da mochila; os ajustes de interface da sessão online listados no registro são históricos. As 43 verificações locais passaram; Actions `50634743633` publicou Android/Web/Windows e Pages. Teste vivo confirmou colheita e mudança de slots por toque, drag-and-drop desktop, receitas e escala 135%→100%, em desktop 1280×720, toque 390×844 e compacto 480×320, sem erro JavaScript. Código `256a1d0`; [plano](update-0.109-interface-compacta-e-mochila-toque.md).
- **0.110:** concluído e estável — HUD touch curto com vida/bioma, instrução clara e coleta `+1 pedra`; seis espaços vazios de equipamento recebem silhuetas 16×16 por categoria, com rótulo e tooltip. 44 verificações passaram; Actions `50638844753` passou smoke, Android/Web/Windows e Pages. UI publicada conferida em desktop 1280×720, toque 390×844 e compacto 480×320, sem erro JavaScript. Código `329fecc`; [plano](update-0.110-status-mobile-e-icones-de-equipamento.md).
- **0.111:** concluído e estável — ações da janela de NPC distribuídas de acordo com a largura, alvos touch de 44 px e revisão de mochila, configurações, banca e eventos. Suíte local e Actions `50643291852` passaram gameplay smoke, Android/Web/Windows e Pages; UI publicada conferida em desktop, retrato 320×568 e 390×844 e landscape 480×320. Código `86e5a54`. A revisão registrou legibilidade abaixo do ideal em retrato estreito, encaminhada ao 0.112. [Plano e execução](update-0.111-dialogo-npc-touch-estreito.md).
- **0.112:** concluído e estável junto à auditoria 0.113 — navegação estreita, HUD e tipografia mobile, 19 receitas roláveis e mochila sem corte em 320×568. Suíte completa e Actions 50660128419 passaram; UI publicada conferida em 320×568 a 140%, 390×844, 480×320 e desktop. [Plano](update-0.112-legibilidade-mobile-e-configuracao.md).
- **0.113:** concluído e estável — auditoria de usabilidade com quatro referências públicas, reflow da mochila/quickbar e configurações compactas a 140%. Suíte completa e Actions 50660128419 passaram smoke, exports Android/Web/Windows e Pages. Web publicada conferida em desktop, 390×844, 480×320 e 320×568 até escala máxima, sem erro JavaScript. Código 47f0a4f. [Plano](update-0.113-auditoria-usabilidade.md).
- **0.114:** concluído e estável — primeira nave de resgate pela rota do Guardião, com combustível finito, navegação orbital e compatibilidade com saves antigos. Suíte local (47 grupos) e Actions `50664488502` passaram smoke, exports Android/Web/Windows e Pages. UI publicada também foi revisada em desktop, retrato touch e landscape touch; configurações por ícone e ajuste de botões confirmados. Código `072c5f2`. [Plano](update-0.114-nave-de-resgate.md).
- **0.115:** concluído e estável — duas galáxias determinísticas ligadas por passagem de buraco negro, combustível finito, expedições e saves compatíveis. 48 grupos locais passaram; Actions `50668850900` passou gameplay smoke, exports Android/Web/Windows e Pages. UI publicada conferida em desktop, retrato e landscape; mochila e configurações responderam sem erros JS. Código `a596b18`. [Plano](update-0.115-galaxias-e-buraco-negro.md).
- **0.116:** concluído e estável — cargueiro industrial atravessa a rota física do buraco negro; a produção de 4 placas por ciclo atende o estaleiro da segunda galáxia até 12 unidades de demanda, com reparos, inspeção, interceptação e save persistentes. O mapa orbital escala com a tela; ações em duas colunas e resumo compacto mantêm os controles visíveis em 320×568, 390×844 e 480×320. 49 grupos locais passaram no Godot 4.4.1; Actions `50681576144` passou smoke, Android/Web/Windows e Pages. Publicação HTTP 200 em desktop e mobile, sem erros JavaScript; revisão visual abriu o pacote seguinte para a barra de construção mobile. Código `0c23895`. [Plano](update-0.116-cargueiro-intergalactico.md).
- **0.117:** concluído e estável — grade touch com os 12 atalhos visíveis em quatro colunas no retrato e seis no landscape curto; barra desktop permanece horizontal. 49 grupos locais passaram; Actions `50685607505` passou smoke, Android/Web/Windows e Pages. Publicação HTTP 200 em 1280×720, 390×844, 320×568 e 480×320, sem erros JavaScript. Código `beb09fe`. [Plano](update-0.117-grade-de-construcao-mobile.md).
- **0.118:** concluído e estável — ajuda mobile com dez ícones, rótulos de uma palavra e alvos de toque de 44 px. 49 grupos locais e Actions `50699519912` passaram; Android/Web/Windows e Pages publicados. UI conferida em 320×568, 390×844, 480×320 e desktop 1280×720; HTTP 200 e sem erros JavaScript. Código `69766e2`. [Plano](update-0.118-ajuda-touch-por-icones.md). A sessão entre jogadores descrita no histórico foi retirada do escopo do produto.
- **0.119:** estável — HUD touch mostra o nome, custo e instrução ao selecionar uma construção; mensagens de material e clima continuam prioritárias. 50 grupos locais, Actions `50712747592`, exports Android/Web/Windows e Pages passaram; revisão publicada em 320×568, 390×844 e 480×320, sem erros JavaScript. Código `f1dc583`. [Plano](update-0.119-feedback-construcao-touch.md).
- **0.120:** concluído e estável — partida vazia chega à primeira placa de cobre por coleta, fabricação touch e linha automatizada, sem materiais injetados. 51 grupos locais passaram; Actions #300 (`50715909593`) publicou Android/Web/Windows e Pages. Web revisado em 1280×720, 320×568, 390×844 e 480×320, HTTP 200 e sem erro JavaScript. Código `dd50b52`. [Plano](update-0.120-primeira-linha-industrial.md).
- **0.121:** concluído e estável — partida vazia produz o primeiro circuito automatizado e o usa num divisor. 52 verificações locais; Actions #302 passou smoke, Android/Web/Windows e Pages; Web revisado em desktop e três viewports touch. Código `c8e7552`. [Plano](update-0.121-primeiro-circuito.md).
- **0.122:** estável — a partida vazia minera e processa aço, alumínio, silício e petróleo, fabrica circuitos, constrói a plataforma e lança o satélite pela interação normal; save/reload funciona antes e depois. 53 verificações locais passaram; Actions #306 passou smoke, Android/Web/Windows e Pages. UI publicada revisada em desktop e três tamanhos touch; os rótulos dos atalhos de construção no touch precisam do ajuste encaminhado ao 0.123. Código `5d77d98`. [Plano](update-0.122-primeiro-lancamento-orbital.md).
- **0.123:** concluído e estável — faixa de construção touch de uma linha com rótulos, deslize e seleção por toque; inventário/configurações abrem e fecham; F3 permanece no desktop. 54 verificações locais e Actions #309 (`50732341717`) passaram smoke, Android, Web, Windows e Pages. Publicação conferida em 320×568, 390×844, 480×320 e 1280×720; `/wiki/` responde e tem sete páginas com links para o jogo. Código `d217913`. [Plano](update-0.123-legibilidade-mobile-e-auditoria.md).
- **0.124:** concluído e estável — a nave de resgate recebe scanner, cápsula e combustível para a rota Lua → levantamento → expedição → retorno. A camada e posição de origem persistem; a migração v60 só troca a geometria antiga de resgate. 55 verificações locais e Actions #311 (`50736823871`) passaram smoke, Android/Web/Windows e Pages. Código `def20ce`. [Plano](update-0.124-capsula-de-resgate.md).
- **0.125:** concluído e estável — depósitos a até três células abastecem a oficina orbital com materiais entregues por correia. A oficina combina o estoque do depósito e da mochila, preserva materiais em falhas e mantém save/load. 56 verificações locais; Actions #313 (`50741099720`) passou smoke, Android/Web/Windows e Pages. Código `15010e2`. [Plano](update-0.125-estaleiro-abastecido.md).
- **0.126:** concluído e estável — oficina orbital com ícones, custos por origem e prontidão de voo; montagem de nave industrial e expedição lunar com retorno. 57 verificações locais passaram; Actions #315 (`50748666860`) publicou Android/Web/Windows e Pages. Código `850ec53`. A verificação usa um checkpoint de estaleiro, então a sequência industrial completa desde a partida vazia continua aberta. [Registro](update-0.126-primeira-nave-industrial.md).
- **0.127:** concluído e estável — partida vazia produz materiais, monta a nave, chega à Lua, minera, salva/carrega e retorna. 58 verificações locais; Actions #317 (`50773523764`) passou smoke, Android, Web, Windows e Pages. A publicação foi inspecionada em 1280×720, 390×844 e 480×320; mochila arrastável verificada no desktop e abertura por toque no mobile, sem erros JavaScript. Código `163bf0c`. [Plano](update-0.127-rota-industrial-da-nave.md).
- **0.128:** concluído e estável — veios de superfície/caverna, mineração nos dois sentidos, isolamento entre corpos e save/load foram validados nos seis corpos exploráveis atuais. 59 verificações locais; Actions #319 (`50779383523`) passou smoke, Android, Web, Windows e Pages. A publicação respondeu sem erros JS em 1280×720, 390×844 e 480×320. Código `ad7bbb5`. [Plano](update-0.128-veios-multicorpo.md).
- **0.129:** concluído e estável — planetas temperados procedurais nas duas galáxias, com atmosfera, temperatura, biomas, fauna, rotas e expedições; 60 verificações locais passam, incluindo veios e save/load nos oito corpos. Actions #321 publicou Android/Web/Windows e Pages; portal, wiki e jogo responderam HTTP 200. Código `3d761ef`. [Plano](update-0.129-planetas-temperados.md).
- **0.130:** estável no workflow — catálogo visual, navegável e responsivo dos companheiros capturados, com retratos procedurais, seleção, nível, vínculo, habitat, habilidade, evolução e amuleto. As 61 verificações passaram; Actions #323 (`50794278873`) publicou Android/Web/Windows e Pages. Portal, wiki e jogo responderam HTTP 200; revisão visual manual segue pendente na auditoria final. [Plano](update-0.130-catalogo-de-companheiros.md).
- **0.131:** concluído e estável — captura em Lua e mundo árido preserva bioma/corpo, catálogo mostra origem e batalhas elevam vínculo até habilidade/evolução; cavernas continuam sem fauna. As 62 verificações locais e Actions `50800409982` passaram; Android/Web/Windows exportados e Pages publicado. [Plano](update-0.131-origem-e-progressao-de-companheiros.md).
- **0.132:** concluído e estável — a cadeia remota `iron_ore → smelter → iron_plate` usa depósito finito, buffer e estoque persistente; entrega e interceptação não duplicam unidades. Save v62; 62 verificações; Actions `50808354334` passou exports e publicou Pages. [Plano](update-0.132-fabrica-remota-e-carga-intergalactica.md).
- **0.133:** concluído e estável — detecção touch do navegador, atalhos superiores em duas colunas nos retratos estreitos, ações por ícones e câmera 20% mais próxima no touch. Actions `50813966530` passou 63 verificações, exportou Android/Web/Windows e publicou Pages; desktop e touch foram revisados sem erros JavaScript. [Plano](update-0.133-mobile-publicado-jogavel.md).
- **0.135:** estável — fábricas visitadas continuam produzindo durante a exploração de outro corpo, usando clima, energia e depósitos locais; save v64. 65 verificações e Actions #337 passaram.
- **0.136:** estável — fuga e sabotagem de morador coagido viram ocorrência persistente no diário, vinculada à causa e ao NPC. 66 verificações e Actions #339 passaram; Android/Web/Windows e Pages publicados. [Plano](update-0.136-retaliacao-npc-eventos.md).
- **0.137:** estável — catálogo periódico mostra a saída de refino e o consumidor real de cada elemento. As 67 verificações cobrem 118 entradas e destinos em casco, combustível, gerador e scanner; Actions #341 passou smoke, exports e Pages. [Plano](update-0.137-rotas-industriais-periodicas.md).
- **0.138:** concluído e estável — manifesto persistente para carga da nave do jogador, com origem, entrega e processamento orbital; 68 verificações e Actions #343 passaram; exports e Pages publicados. [Plano](update-0.138-manifesto-da-carga-do-jogador.md).
- **1.0:** próximo e último pacote — fechar a matriz de cobertura, alinhar o rótulo da versão no F3 e repetir suíte, exports, deploy e inspeção publicada. Não há 0.139.
- **1.0:** marco final. Só será declarado depois que a matriz confirmar implementação e estabilidade de cada requisito do usuário, incluindo a wiki HTML com a página do build Web jogável.

Os números são pacotes de conteúdo, não prazo automático. Se a auditoria encontrar um gap real, ele ganha outro 0.x antes da 1.0; propostas próprias do assistente continuam bloqueadas até esse fechamento.

Matriz detalhada: [matriz de cobertura para 1.0](matriz-de-cobertura-1.0.md).

## Escopo do usuário que precisa estar estável antes da 1.0

- Planetas, luas e regiões procedurais habitáveis ou hostis; superfície e caverna com recursos relacionados; progressão de exploração e movimento.
- Temperatura ambiental que pode interromper máquinas incompatíveis, aquecedores para recuperar a operação e regras térmicas diferentes por planeta.
- Tabela periódica completa com fontes de obtenção, receitas úteis, alternativas de recursos, subprodutos e cadeias industriais sem itens inúteis.
- Combate em tempo real com armas, defesa, esquiva e habilidades; dungeons, chefes difíceis com padrões e adaptação limitada; criaturas procedurais, ecologia, captura e batalhas automáticas em tempo real.
- Equipamento do jogador com opções defensivas de cabeça, peito e pernas, além de vários acessórios que alteram velocidade, mineração, defesa e mobilidade por esquiva no mapa top-down.
- Espécies inteligentes, vilas, NPCs com rotinas/profissões/relações, comércio, trabalho em fábricas e nave, construção/expansão de cidades, conquista, coerção e defesa.
- Logística terrestre com veículos e trem, lançamentos industriais de foguetes, naves modulares com camadas lógica/visual, peso, propulsão, tripulação e combustível finito.
- Universo com galáxias, planetas e luas, postos/comunidades gerados, cargueiros com rotas justificadas e manifestos, comércio, abordagem, combate espacial, dungeons e eventos que tenham causa e destino coerentes.
- Eventos dinâmicos, minijogos, progressão por rotas de indústria/exploração/cidade/criaturas e NPCs/adversários simulados com aparência de jogador, tudo numa partida offline.

Só iniciar a etapa seguinte depois de a etapa atual passar no workflow. As entregas continuam em 0.x até todos os itens acima terem evidência de implementação e estabilidade; então o fechamento da 1.0 publica uma revisão de cobertura e os testes finais.
