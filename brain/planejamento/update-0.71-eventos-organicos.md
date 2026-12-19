# Update 0.71 — Eventos orgânicos e registros de ocorrência

## Origem

Depois da reforma visual 0.70, a próxima fatia volta ao ciclo de eventos pedido para o mundo. O usuário quer encontros que nasçam de uma causa real e que expliquem local, participantes, objetivo, janela de resposta, risco/recompensa e resultado. Um cargueiro precisa conservar origem, destino e manifesto; fauna e ataques de dungeon também devem decorrer de entidades e lugares reais.

O caderno de sistemas já define esse contrato. O jogo tem peças utilizáveis — caça de fauna, ataques da dungeon à vila/distritos e rotas de cargueiros — mas ainda não há uma camada única que apresente esses encontros como eventos legíveis e persistentes. Esta versão conecta esses sistemas sem criar aparições sem origem.

## Objetivo

Mostrar ao jogador eventos de mundo que sejam explicáveis e acionáveis: quem está envolvido, por que aconteceu, onde ocorre, o que pode ser feito e o que mudou depois.

## Escopo fechado

1. Criar um registro de evento com `id`, `tipo`, `causa`, `local`, participantes, objetivo, prazo ou janela de resposta, risco, recompensa, estado e resultado.
2. Emitir eventos a partir dos sistemas existentes:
   - **Caçada local:** representar uma perseguição real entre predador e presa da fauna existente, apenas quando os participantes estiverem perto do jogador.
   - **Incursão da dungeon:** expor o aviso e a resposta da raid atual com a dungeon de origem, o distrito alvo, as criaturas envolvidas e o tempo disponível.
   - **Cargueiro observado:** usar a rota, manifesto, corpo orbital e histórico reais do cargueiro ativo; nunca inventar uma carga, origem ou destino para preencher a tela.
3. Mostrar um resumo discreto na HUD e abrir uma janela de detalhes/histórico pelo controle de Eventos. A janela deve explicar o que disparou o evento e permitir as ações já suportadas pelo jogo.
4. Registrar resultados existentes — caça abandonada, presa perdida, raid repelida/chegada ao alvo e inspeção de manifesto — sem duplicar itens ou pagar recompensa duas vezes.
5. Dar IDs determinísticos a eventos derivados de seed, fonte e sequência; limitar a frequência e não atualizar eventos distantes a cada quadro.
6. Persistir registros ativos e recentes com migração de save, mantendo os campos desconhecidos e evitando duplicar eventos depois de carregar.

## Regras de implementação

- Evento não cria uma criatura, nave ou carga só para justificar a própria existência; deve apontar para fonte e participantes que já existem no mundo.
- Reutilizar caça, raid, rota e histórico atuais. Se uma condição não tiver participantes válidos, não emitir evento.
- Um evento resolvido fica arquivado, não reaparece como ativo ao recarregar o save.
- Respostas e recompensas reaproveitam ações e regras já implementadas; nenhuma recompensa é concedida por apenas abrir o painel.
- Manter o limite de 400 linhas por script GDScript e não adicionar assets de imagem ou áudio gerados.

## Fora deste pacote

- Interceptação e combate de nave cargueira, roubo de manifesto ou alteração de uma rota entre planetas.
- Cadeias de missões narrativas, novos chefes ou uma economia nova de recompensas.
- Simulação ecológica de fauna distante em alta frequência.

## Tarefas

- [x] Definir o formato persistente de evento e a migração compatível com saves atuais.
- [x] Conectar perseguições de fauna, raids de dungeon e avistamentos/inspeções de cargueiro ao registro.
- [x] Criar resumo na HUD e diário de eventos com causa, local, participantes, objetivo, prazo, risco, recompensa e resultado.
- [x] Cobrir eventos ativos, resolvidos, salvamento/reload e frequência em testes determinísticos.
- [x] Executar importação Godot, suíte completa e pipeline Android/Web/Windows/Pages.
- [ ] Inspecionar a interface no desktop e em viewport mobile; registrar limitações reais da sessão.

## Implementação local

- `game_module_35.gd` transforma caçadas em andamento, raids reais e cargueiros presentes na órbita atual em registros com fontes, participantes e resultados; não cria criaturas, navios, itens ou recompensas.
- O diário abre pelo botão **Eventos** (atalho `L` no desktop), mostra registros recentes e estado ativo; o número de encontros ativos aparece no botão da HUD. A janela oferece a inspeção do manifesto apenas enquanto o cargueiro real está na mesma órbita e reutiliza o registro de carga já existente.
- O save v43 mantém compatibilidade: `world_events` é um campo opcional, limitado a 24 ocorrências. Saves antigos começam com o histórico vazio.
- `tests/verify_module_42.gd` cobre ausência de eventos inventados, início/resolução de caça e raid, inspeção e fim de observação do cargueiro, serialização, janela do diário e encaixe dos controles em 320×640.
- Importação headless e suíte completa passaram em Godot 4.7.2. A tentativa de abrir a janela falhou porque esta sessão não tem servidor X11 nem Wayland; a inspeção visual desktop/mobile permanece sem evidência.
- O workflow #147 expôs uma corrida: `--editor --quit` encerrou a varredura de imports antes do smoke test, deixando o áudio da raid sem artefato importado. O passo foi trocado para `--import`; o Actions #148 passou no smoke test, exports Android/Web/Windows, uploads e Pages após o push `a4dfcff`.
- A janela não pôde ser aberta para revisão manual porque esta sessão não oferece servidor X11/Wayland nem um desktop CUA utilizável. Os testes automatizados verificaram abertura/fechamento, inspeção do manifesto e encaixe dos controles touch.

## Critérios de saída

- Cada evento mostrado aponta para uma causa, local e participantes existentes, com objetivo, janela de resposta, risco/recompensa e resultado claros.
- Uma caçada só aparece quando uma presa e um predador reais entram em perseguição perto do jogador.
- A raid exibe a dungeon e o distrito que realmente a originaram; repeli-la ou deixá-la chegar registra apenas o resultado correspondente.
- O cargueiro observado usa o manifesto e o histórico da rota ativa, incluindo origem e destino válidos.
- Salvar e carregar não duplica eventos nem volta resultados resolvidos ao estado ativo.
- Android, Web, Windows e Pages passam no pipeline; scripts editados permanecem até 400 linhas.
