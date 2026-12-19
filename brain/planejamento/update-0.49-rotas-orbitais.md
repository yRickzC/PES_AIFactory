# Update 0.49 — Rotas orbitais e sistema local

## Objetivo

Dar à primeira nave orbital um destino jogável: um sistema local gerado por seed, mapa de corpos em órbita e viagens que consomem combustível conforme a rota e a configuração da nave. Este passo inicia a exploração espacial pedida pelo usuário sem abrir pouso ou geração de novas superfícies ainda.

## Origem e escolhas de escopo

O usuário pediu vários planetas e luas, naves que viajam pelo universo, combustível finito, computadores que mostram destinos e estimativas de rota e uma nave que permanece em órbita. O Update 0.48 já monta e lança a nave no planeta inicial; agora o mapa da nave precisa ligar destinos e consumo de combustível de um modo que possa ser testado.

Para não criar um sistema de galáxias sem conteúdo jogável, esta fatia entrega apenas um sistema local. Os destinos têm identidades estáveis por seed e orbitam um mesmo sol. O mapa opera pelo computador/base orbital, com os mesmos botões touch e desktop. A nave é comandada por rota automática; tripulação, controle de nave por personagem, pouso, combate, comércio e sistemas adicionais ficam para outros updates.

## Escopo fechado

- Disponibilizar a tela **Rotas** depois de o satélite de levantamento e uma nave orbital terem sido liberados. Abrir pelo botão touch da oficina ou por tecla dedicada no desktop; fechar e voltar ao jogo sem alterar seleção, combustível ou save.
- Gerar sempre o mesmo sistema local a partir da seed do planeta: estrela central, órbita inicial e quatro corpos próprios (lua rochosa, planeta árido, planeta gelado e cinturão de asteroides). Cada corpo recebe ID, nome procedural, tipo, distância orbital e posição de mapa determinística.
- O mapa mostra o corpo atual, corpos conhecidos, conexões de rota e quais destinos já foram visitados. Reabrir o mapa ou carregar save não muda nomes, tipo ou posição para a mesma seed.
- Liberar apenas rotas diretas entre corpos conectados. Um computador simples exibe origem/destino, distância e combustível estimado. Exibir também o combustível que restará na chegada e a menor reserva necessária para voltar ao corpo inicial.
- Calcular custo da perna: `máximo(1, teto(distância × massa da nave ÷ empuxo total))`. A massa e o empuxo vêm dos módulos validados do Update 0.48. A tela atualiza estimativa antes da confirmação.
- Para iniciar viagem, exigir combustível para a perna e para o menor caminho conhecido de volta ao corpo inicial. Sem essa reserva, desativar **Viajar** e explicar o requisito. Nunca debitar combustível nem trocar o corpo atual em uma tentativa bloqueada.
- Ao confirmar, consumir o custo uma vez, mover a nave para o destino e registrar a visita. O jogador e o mundo de superfície permanecem no planeta inicial nesta fatia; a viagem é comandada pelo computador e a nave segue em órbita, sem pouso ou teleporte da base.
- Salvar em v38 o corpo orbital atual e os IDs visitados. A tabela local é derivada da seed; saves v37 com uma nave orbital migram para a órbita inicial. Saves anteriores continuam sem nave até cumprir o progresso existente.
- Desenhar corpos e rotas com formas vetoriais e a paleta atual; sem geração de imagens ou áudio.

## Regras de segurança e limites

- Nunca permitir combustível negativo, viagem para ID inexistente, rota que não parte do corpo atual ou estado orbital sem uma configuração de nave válida.
- Reservar combustível suficiente para o caminho de volta pelo grafo. Se nenhum caminho de volta estiver conectado, a rota fica indisponível.
- O mapa descreve órbitas; ele ainda não simula a superfície, clima, pouso, estação de abastecimento ou presença de NPCs nesses corpos.
- Não criar combustível infinito, atalhos por buraco negro, batalha automática ou rota de cargueiro nesta fatia.

## Tarefas

### Documentação

- [x] Registrar sistema local seedado, rota, custo pela massa/empuxo, reserva de retorno e limites desta fatia.
- [x] Publicar primeiro push documental depois de 0.48 estável.

### Produção

- [x] Criar dados de sistema local determinísticos, IDs de corpos e grafo pequeno de rotas.
- [x] Criar mapa touch/desktop com corpo atual, destinos, conexões, estimativa e reserva de retorno.
- [x] Implementar cálculo de combustível pela massa, empuxo e distância e bloqueio atômico de rota sem combustível.
- [x] Atualizar a órbita da nave e guardar corpos visitados sem mover o jogador nem alterar a superfície.
- [x] Persistir corpo atual e visitas em save v38; migrar save v37 preservando nave, combustível e planeta.
- [x] Manter todos os scripts e testes `.gd` em até 400 linhas, dividindo módulos se necessário.

### Verificação e entrega

- [x] Testar determinismo por seed, IDs, nomes, corpo inicial e grafo de rotas.
- [x] Testar fórmula com designs de massas/empuxos diferentes; confirmar estimativa, consumo exato e combustível restante.
- [x] Testar ida e volta com reserva, rota sem combustível, rota inválida, dados corrompidos e ausência de débito em falhas.
- [x] Testar botões touch, tecla desktop, atualização de destino no mapa, save/load v38 e migração v37→v38.
- [x] Confirmar que o jogador, fábricas e terreno continuam no planeta inicial e que nenhum fluxo pousa em outro planeta.
- [x] Rodar importação Godot, teste de gameplay em viewport 480×320 e smoke headless.
- [x] Fazer o segundo push de código em `master` após a verificação local.
- [x] Confirmar o workflow do push: gameplay, exports Android/Web/Windows e Pages verdes antes de 0.50.

## Critérios de saída

- O mesmo planeta salvo gera a mesma estrela e os mesmos destinos orbitais.
- Toda rota válida mostra custo e reserva de volta antes da confirmação; rota inválida não altera estado.
- Viagens válidas alteram só combustível, corpo orbital atual e visitas; nenhum item ou estrutura de superfície desaparece.
- Save v37 carrega sem perda do planeta ou da nave e começa na órbita inicial; save v38 conserva posição e visitas.
- O sistema continua jogável no mobile e desktop; todos os controles do mapa podem ser operados por toque.

## Registro de execução

- Plano publicado em `598a499`; Actions #113 passou em gameplay, Android, Web, Windows e Pages.
- Gameplay local cobre sistema seedado, viagem de ida e volta com reserva, bloqueio sem combustível, estimativas para motores diferentes, UI touch/teclado, save v38, migração v37 e dados de navegação corrompidos.
- Importação Godot, teste em viewport 480×320 e smoke headless passam; todos os `.gd` novos ou alterados ficam em até 400 linhas.
- Código publicado em `11cbdaa`; Actions #114 passou gameplay, exports Android/Web/Windows e deploy em Pages. Update 0.49 está estável.
