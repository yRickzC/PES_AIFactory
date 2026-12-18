# Update 0.6 — Expansão da vila e defesa

## Objetivo

Permitir que o jogador transforme o vilarejo 0.5 em um assentamento fisicamente maior e testar uma defesa urbana com causa conhecida. A primeira invasão vem de uma dungeon real próxima; não surge de uma tabela de encontros sem ligação com o mundo.

## Origem e escolhas de escopo

### Visão do usuário

- O jogador pode construir sobre uma vila e desenvolver serviços e estruturas próprias.
- Uma dungeon próxima pode enviar criaturas para atacar a cidade; outros grupos e ataques vindos de naves ficam para versões futuras.
- Construir e cooperar é uma rota. Dominação e trabalho forçado são outra, com consequências sociais reais.
- Eventos devem estar ligados a locais, entidades e motivos já existentes.

### Proposta do assistente para esta fatia

- Começar com uma só vila, uma só fonte de invasão e uma única defesa jogável. Usar muralhas e uma torre de vigia, materiais que já existem, integridade da vila e um evento que pode ocorrer uma vez por save.
- O grupo invasor pertence à dungeon identificada pelo seed. Ele só pode aparecer quando essa dungeon estiver ativa e a uma distância configurada da vila. Guardião derrotado, dungeon distante ou evento já resolvido impedem o encontro.
- A rota de dominação e o trabalho de aldeões têm peso suficiente para virar um pacote separado. Esta versão conserva consequências da intimidação de 0.5 e não oferece controle superficial de trabalhadores.
- Um alarme curto e reutilizável é o único som novo deste update; os demais sinais são visuais, sem lote de áudio ou imagem gerada.

## Escopo

### Construção do assentamento

- Colocar segmentos de muralha e uma torre de vigia a até 10 tiles do centro da vila, sem cobrir água, casas, oficinas, caminhos ou depósitos.
- Reusar madeira, pedra e placa de ferro: muralha custa 2 madeira + 3 pedra; torre custa 5 madeira + 4 pedra + 1 placa de ferro. Mostrar custo, seleção, alcance permitido e motivo de uma colocação inválida no HUD.
- Cada muralha acrescenta um ponto de defesa; a torre acrescenta dois pontos e sinaliza o ataque 8 segundos antes.
- Posições e estruturas usam células do mundo; identidade e layout continuam determinísticos pelo seed.
- Não deslocar vilas existentes ao mudar o gerador. Saves 0.5 continuam usando as mesmas IDs/posições; a nova simulação adiciona campos com defaults.
- Construção livre de casas, porto, mercado e distritos produtivos permanece no roadmap; cada estrutura futura deverá ter função econômica ou social.

### Invasão com causa persistente

- Criar um registro estável `raid_id` ligado ao `dungeon_id` e `village_id`, com estado `locked`, `warning`, `active`, `repelled` ou `reached_town`.
- Só elegível se o guardião continua vivo, a dungeon está a até 16 tiles do centro da vila e a vila ainda não resolveu essa invasão. A janela abre no primeiro dia local após o jogador entrar na vila. Se o mapa não cumprir a distância, não há raid neste pacote e a progressão permanece liberada.
- Mostrar a origem da ameaça, direção aproximada, participantes e 12 segundos para resposta. Ao iniciar, usar dois invasores simples que caminham do lado da dungeon para a vila.
- O jogador pode enfrentá-los com o ataque atual. Muralhas atrasam a chegada; torre concede aviso e dano automático limitado. Não adicionar uma nova árvore de combate ou uma facção inteira nesta versão.
- A integridade começa em 100. Se o grupo chega ao centro, o dano é `max(5, 25 - 3 × muralhas - 5 × torres)` e a vila perde 5 de reputação; se todos os invasores forem derrotados, resolver como `repelled` e conceder 5 de reputação. A invasão não pode repetir e a vila não pode ser apagada nesta fatia.
- Moradores perto do ataque procuram abrigo e voltam à rotina depois. Serviços e pedidos continuam persistentes.

### Interface e áudio

- Controles novos: selecionar muralha/torre e construir com o mouse. Mostrar integridade, estado do evento, origem/contador e custo.
- Desenhar peças, invasores e efeitos de alerta usando primitivas existentes.
- Reproduzir um único sinal curto de alerta, criado localmente/reutilizado; não usar geração externa de áudio.

## Persistência e migração

- Atualizar para save v6: estruturas construídas, integridade da vila, contador de dias, estado da invasão e posições/saúde dos invasores.
- Saves 0.1–0.5 mantêm mundo, recursos, fábrica, dungeon, fauna, coleção e moradores; recebem integridade cheia, nenhuma peça construída e invasão ainda bloqueada.
- Recarregar um evento warning/active não deve duplicar inimigos nem zerar o contador. Um resultado concluído continua concluído.

## Critérios de saída

1. A muralha e a torre têm custo, posicionamento determinístico, leitura visual e função verificável; fora do raio ou sobre célula ocupada a construção é recusada.
2. A invasão registra origem e só inicia para uma dungeon ativa e próxima; distância, guardião derrotado e estado concluído são condições testadas.
3. O aviso dá tempo de resposta; muralhas/torre alteram o tempo de chegada e o dano. Derrotar invasores resolve o evento uma vez.
4. Se a defesa falhar, a integridade cai mas a vila permanece utilizável; os moradores voltam às rotinas.
5. Save/load preserva peças, evento, temporizadores, integridade e inimigos; saves 0.1–0.5 ganham defaults sem perder sistemas anteriores.
6. Smoke test cobre limites de construção, elegibilidade, aviso, vitória/derrota e migrações.
7. Actions passa smoke, exports Android/Web/Windows, uploads e Pages.

## Fora deste pacote

- Construir uma cidade inteira com porto, mercado, moradias ilimitadas, fábricas próprias e novas profissões.
- Invasões por naves, facções espaciais, PvP, campanhas recorrentes ou destruição total da vila.
- Ordens produtivas e trabalho forçado completo. O update 0.9 é o candidato planejado para ligar trabalho, acordos, fuga e sabotagem.
- Muitas ondas, chefes de cerco, pathfinding de guerra ou arte/áudio exclusivos por invasor.

## Tarefas

### Design e documentação

- [x] Conectar expansão e defesa às seções de NPCs, dungeons, eventos e saves do Brain.
- [x] Reduzir a invasão a uma causa local persistente e definir suas condições de elegibilidade.
- [x] Separar esta defesa da futura simulação de trabalho/dominação.
- [x] Fazer o primeiro push documental em `master` antes do código.

### Produção

- [x] Acrescentar muralha e torre ao sistema de construção da vila, com limites e custos.
- [x] Implementar integridade, evento ligado à dungeon e inimigos que se aproximam.
- [x] Ligar combate e defesa aos resultados de invasão sem apagar o assentamento.
- [x] Mostrar o alerta e adicionar um som curto reutilizável.
- [x] Persistir defesa e migrar saves 0.1–0.5 para v6.

### Verificação e entrega

- [x] Cobrir posicionamento, elegibilidade, resposta, vitória/derrota, aviso persistido e migração v5 nos testes de gameplay.
- [x] Rodar importação e smoke local.
- [x] Atualizar Graphify, revisar diff e rodar os exports do workflow.
- [x] Fazer o segundo push de código em `master` e confirmar Actions verde.

## Resultado local

- Implementação v6: peças de defesa no raio de 10 tiles, uma torre por vila, integridade e dia local, invasão única ligada à dungeon próxima, alerta de 12 segundos (+8 com torre), abrigo de moradores, muralhas que atrasam invasores, torre com disparo automático e combate do jogador.
- A cidade não pode ser destruída nesta versão. Uma invasão repelida ou concluída não volta a disparar; vitória e falha alteram reputação, e a falha também reduz integridade.
- Save v6 guarda construções, integridade, dia, descoberta, temporizadores, estado e saúde/posição dos invasores. Saves v5 ganham defaults neutros; as migrações anteriores permanecem cobertas pela suíte.
- `godot --headless --editor --path . --quit`, `godot --headless --path . --script tests/verify_game.gd` e `godot --headless --path . --quit-after 2` passaram localmente.
- Entrega estável: código em `2c72337`; Actions run #25 passou o smoke, exports Android/Web/Windows, uploads e publicação Pages.
