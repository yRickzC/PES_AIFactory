# Brain do PES_AIFactory

Este diretório guarda a memória de projeto entre conversas e entre etapas do loop. Ele separa o que veio da visão do usuário das propostas feitas pelo assistente.

## Categorias

- [`planejamento/`](planejamento/) — visão recebida, regras de design, roadmap e tarefas acordadas.
- [`ideias-assistente/`](ideias-assistente/) — propostas, críticas, riscos e decisões provisórias do assistente. Nada aqui substitui uma ideia do usuário sem registrar a mudança.

## Como atualizar o Brain

Quando chegar um novo áudio ou prompt:

1. Condensar o conteúdo novo e compará-lo com o que já está documentado.
2. Acrescentar ideias novas na categoria certa; se algo já foi implementado, registrar como concluído em vez de replanejar.
3. Atualizar roadmap, tarefas e decisões afetadas antes de programar.
4. Preservar a origem das decisões: `Visão do usuário`, `Proposta do assistente` ou `Decisão provisória`.
5. Consultar o Graphify para navegar relações relevantes quando o grafo estiver disponível; atualizar o grafo depois de mudanças no código.

## Ciclo de entrega

Cada atualização percorre: idealização → documentação e tarefas → push da documentação em `master` → implementação a partir dos `.md` → verificações e deploy → correções até a atualização ficar estável → push do código em `master` → próxima atualização. Esta sequência foi pedida pelo usuário para manter a documentação recuperável antes de cada etapa de código. O escopo desta sessão é trabalhar continuamente até o limite autorizado de cinco horas ou até o usuário interromper.

Não iniciar uma atualização sem revisar o Brain. Não misturar propostas do assistente com requisitos atribuídos ao usuário. O usuário aprovou som, mas pediu poucos recursos de áudio; priorizar efeitos curtos reutilizáveis e não gerar grandes lotes de imagem/áudio. Manter o custo das ferramentas baixo e usar formas e recursos simples enquanto forem suficientes.

## Estado atual

- Repositório: `PES_AIFactory`, branch `master`.
- Projeto: Godot; o workflow existente prepara exports Android, Web e Windows.
- O Update 0.1 está estável: mundo por seed, coleta, linha de cobre, save/load e passagem para a caverna; smoke test, exports Android/Web/Windows e deploy Web passaram no Actions, run #15. Espaço, cidades, PvP e catálogo químico completo continuam no roadmap; a fauna tem apenas a primeira fatia entregue em 0.4.
- O Update 0.2 também está estável: equivalência cobre/carbono, ferro, circuito, mineradora avançada, desmontagem e migração de saves; Actions run #17 passou no smoke test, exports Android/Web/Windows, uploads e Pages. Evidências: [`planejamento/update-0.2-fabrica-util.md`](planejamento/update-0.2-fabrica-util.md).
- O Update 0.3 está estável: dungeon seedada, combate direcional, esquiva, guardião com padrões adaptativos leves, recompensa persistente e migração de saves. Actions run #19 passou no smoke test, exports Android/Web/Windows, uploads e deploy Pages; código em `3b94e653997b5ae96da9a017424e8b2c35fd161b`.
- O Update 0.4 está estável: fauna seedada, comportamento de presa/predador, captura e catálogo, batalha automática em tempo real, vínculo e migração de save. Actions run #21 passou em smoke test, exports Android/Web/Windows, uploads e Pages; código em `ebd98338d5a8625a7522887ac5c41d5c78dc7281`. Evidências: [`planejamento/update-0.4-vida-selvagem.md`](planejamento/update-0.4-vida-selvagem.md).
- A visão recente também explicita que o jogador deve poder usar poções e consumíveis para apoiar suas criaturas durante as batalhas em tempo real; acessórios, níveis e evolução entram em um pacote posterior, depois da vila e dos veículos.
- A visão completa está em [`planejamento/visao-do-jogo.md`](planejamento/visao-do-jogo.md); a primeira fatia jogável está em [`planejamento/update-0.1-primeiro-planeta.md`](planejamento/update-0.1-primeiro-planeta.md), e a fábrica atual em [`planejamento/update-0.2-fabrica-util.md`](planejamento/update-0.2-fabrica-util.md).
- O Update 0.5 está estável: vila determinística, quatro rotinas, pedidos, reputação, intimidação, melhoria do ferreiro e save v5 passaram no smoke local e no Actions run #23, incluindo exports Android/Web/Windows e deploy Pages. Código em `d15a79f28e3fa2491f79d6cbcf3dca42ee1f3037`; plano: [`planejamento/update-0.5-vila-viva.md`](planejamento/update-0.5-vila-viva.md).
- O Update 0.6 está estável: defesa da vila, raid associada à dungeon, abrigo, integridade, reputação e migração de save passaram no Actions run #25.
- O Update 0.7 está estável: rastreador terrestre, combustível finito, HUD e migração de save v7. Código em `453f730`; o Actions run #27 passou no smoke, exports Android/Web/Windows, uploads e Pages. Plano: [`planejamento/update-0.7-veiculo-e-combustivel.md`](planejamento/update-0.7-veiculo-e-combustivel.md).
- O Update 0.8 está estável: afinidades, níveis, evolução, amuleto, tônico, HUD e save v8. Código `b4361ca`; Actions run #29 passou no smoke, exports Android/Web/Windows, uploads e Pages. O push documental `f3ba77a` passou no run #28. Plano: [`planejamento/update-0.8-companheiros-equipamento.md`](planejamento/update-0.8-companheiros-equipamento.md).
- O Update 0.9 está estável: o ferreiro cooperativo trabalha numa fundidora durante o horário da vila e aplica +50% apenas no posto; save v9 migra v8. Código `ab2a772`; Actions run #31 passou no smoke, exports Android/Web/Windows, uploads e Pages. Plano e evidências: [`planejamento/update-0.9-trabalho-e-autonomia.md`](planejamento/update-0.9-trabalho-e-autonomia.md).
- O Update 0.10 está estável: canteiro, fruta solar renovável, cura limitada e migração de save v9 para v10. Código `f1fa819`; Actions run #33 passou no smoke, exports e uploads Android/Web/Windows e deploy Pages. Plano: [`planejamento/update-0.10-cultivo-e-comida.md`](planejamento/update-0.10-cultivo-e-comida.md).
- O Update 0.11 está estável: o fazendeiro trabalha em um canteiro durante o expediente, sem produzir fora do posto, e reutiliza o save v10. Plano publicado em `709c8fe` (Actions run #34); código em `259dd23` (Actions run #35 verde para smoke, Android, Web, Windows, uploads e Pages). Plano e evidências: [`planejamento/update-0.11-fazendeiro-cooperativo.md`](planejamento/update-0.11-fazendeiro-cooperativo.md).
- O Update 0.12 está estável: mercado local com acesso social, créditos persistentes, preços com spread e migração de save v10→v11. Plano `b42e876` (Actions run #36) e código `4c31808` (Actions run #37); gameplay, Android, Web, Windows, uploads e Pages passaram. Detalhes: [`planejamento/update-0.12-mercado-local.md`](planejamento/update-0.12-mercado-local.md).
- O Update 0.13 está estável: circuito seedado de petróleo com bomba, tubos direcionais, tanque, refinaria e combustível refinado para o rastreador; save v12 migra v11. Plano `c297f90` (Actions run #38) e código `6f711d3` (Actions run #39) passaram em gameplay, Android, Web, Windows, uploads e Pages. Detalhes: [`planejamento/update-0.13-petroleo-e-combustivel.md`](planejamento/update-0.13-petroleo-e-combustivel.md).
- O Update 0.14 está estável: geradores abastecidos por carbono/combustível, rede de postes com capacidade determinística e energia para bombas/refinarias; saves v12 migram para v13. Plano `fa3d29f` (Actions run #40) e código `9fded5c` (Actions run #41) passaram em gameplay, exports Android/Web/Windows, uploads e Pages. Detalhes: [`planejamento/update-0.14-energia-industrial.md`](planejamento/update-0.14-energia-industrial.md).
- O Update 0.15 está estável: a refinaria automatiza o combustível até o gerador por esteiras, com bloqueios recuperáveis e save v13. Plano `6d92b17` (Actions run #42), consolidação da visão `6826e79` (run #43) e código `9825601` (run #44) passaram em gameplay, exports Android/Web/Windows, uploads e Pages. Detalhes: [`planejamento/update-0.15-combustivel-automatizado.md`](planejamento/update-0.15-combustivel-automatizado.md).
- O Update 0.16 está estável: a perfuradora elétrica usa a rede de energia para minerar a superfície e mostra estados ligado/sem energia, sem retirar a opção mecânica. Plano `95f96c9` (Actions run #45), código `69c3de1` (run #46) e correção de estado `288edf0` (run #47) passaram em gameplay, exports Android/Web/Windows, uploads e Pages. Detalhes: [`planejamento/update-0.16-mineracao-eletrica.md`](planejamento/update-0.16-mineracao-eletrica.md).
- O Update 0.17 está estável: a fundidora envia placas pela esteira e a estiradora converte cada placa de cobre em dois fios, sem alterar o save v13. Plano `906ab9d` (Actions run #48) e código `a2fa089` (run #49) passaram em gameplay, exports Android/Web/Windows, uploads e Pages. Detalhes: [`planejamento/update-0.17-estiradora-fio-cobre.md`](planejamento/update-0.17-estiradora-fio-cobre.md).
- O Update 0.18 está estável: a estiradora envia seus dois fios por esteira em unidades separadas, com fila sem perda e save v14; sem correia, mantém a saída no inventário. Plano `d7f078c` (Actions run #50) e código `acec947` (run #51) passaram em gameplay, exports Android/Web/Windows, uploads e Pages. Detalhes: [`planejamento/update-0.18-saida-de-fios.md`](planejamento/update-0.18-saida-de-fios.md).
- O Update 0.19 está estável: a montadora recebe dois fios de cobre e uma placa de ferro por esteira, monta um circuito em 1,5 s e conserva o buffer no save v15; save v14 migra sem entradas. Plano `0748b72` (run #52) e código `a57d27a` (run #53) passaram; gameplay, APK Android, Web, Windows, Pages e quatro artefatos ficaram verdes. Plano: [`planejamento/update-0.19-montadora-de-circuitos.md`](planejamento/update-0.19-montadora-de-circuitos.md).
- O Update 0.20 está implementado localmente: depósito de 20 unidades recebe itens por correia, permite coleta próxima com `E` e conserva excedentes; save v16 migra v15 vazio. Gameplay, smoke e Graphify passaram; o plano `9627131` (Actions run #54) está verde. Push de código e Actions pendentes. Plano: [`planejamento/update-0.20-deposito-de-carga.md`](planejamento/update-0.20-deposito-de-carga.md).
- A visão recebida nesta rodada reforça indústria como primeira prioridade de validação, PvP como pilar ainda sem formato decidido, tripulação trabalhando a bordo e identidades de espécie com nomes procedurais. A visão completa e as propostas separadas continuam nos documentos de suas categorias.
