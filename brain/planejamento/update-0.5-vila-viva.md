# Update 0.5 — Vila viva, ofícios e relações

## Objetivo

Dar ao planeta uma comunidade pequena, seedada e útil. A primeira vila comprova que NPCs têm uma identidade persistente, rotina diária, profissão, relação com o jogador e um motivo concreto para trocar recursos. A cidade construída pelo jogador e sua defesa ficam no update 0.6, para não misturar duas escalas de sistema.

## Fantasia e ciclo

1. Encontrar um vilarejo de moradores com nomes, casas e postos de trabalho reproduzíveis pelo seed.
2. Observar os moradores percorrerem casa, trabalho e ponto de encontro ao longo do dia.
3. Conversar com um deles, aceitar um pedido curto e usar recursos que já existem no inventário.
4. Escolher ajudar para aumentar reputação e relação, ou intimidar para obter um atalho e perder confiança.
5. Desbloquear uma troca de ferreiro útil à coleta e às batalhas de criaturas.

## Escopo

### Vila e identidade

- Gerar uma vila em uma área de grama segura, sem cobrir depósitos iniciais, entrada de caverna, fábrica ou pontos de fauna.
- Construir o layout a partir de poucos módulos determinísticos; as posições dos módulos dependem de `world_seed` e versão do gerador.
- Criar quatro NPCs de duas espécies visuais simples, com nome, ID, espécie, profissão, casa, trabalho, relação, pedido e estado próprios.
- Derivar o ID do NPC do seed do mundo e do identificador da vila; gerar nomes com sílabas originais e reprodutíveis.
- Usar formas e paleta já disponíveis; sem pacote de imagens ou áudio gerado.

### Relógio e rotinas

- Acrescentar um relógio comprimido de quatro minutos por dia e mostrar a fase no HUD.
- Cada NPC mantém três etapas: início do dia em casa, trabalho durante o dia e convivência/retorno para casa no fim do dia. No encontro, cada pessoa vai para uma posição própria ao redor do ponto central para não empilhar quatro sprites no mesmo tile.
- A rotina usa destinos seedados e caminhada simples; não introduzir pathfinding extenso, economia de necessidades ou simulação de aldeões distantes.
- Atualizar decisões em intervalos curtos, não em lógica complexa a cada quadro.

### Pedidos, reputação e escolhas

- Cada morador gera um único pedido por seed, usando um material já existente e em quantidade pequena. Exemplos: madeira, pedra, placa de cobre ou placa de ferro.
- E perto do NPC apresenta o pedido; repetir E aceita ou entrega os itens quando houver quantidade suficiente. Pedido concluído não pode gerar recompensa repetida.
- Ajudar consome os itens pedidos, aumenta a relação individual e a reputação da vila e concede um bio-selo útil para captura.
- K intimida o morador próximo: reduz relação e reputação, interrompe o pedido ativo e pode fechar o acesso ao serviço. Esta versão registra a consequência sem implementar trabalho forçado, prisão ou combate completo de NPCs.
- Relação negativa permanece no save. Uma pessoa hostil deixa de oferecer comércio e pedidos; a cidade ainda não lança ataques nesta versão.

### Profissão e troca

- O ferreiro oferece uma única melhoria de lâmina quando a reputação da vila e a relação com ele alcançam um limiar. A melhoria consome duas placas de ferro e aumenta em um ponto o dano do ataque corpo a corpo contra criaturas.
- O serviço é persistente e não pode ser comprado repetidas vezes.
- Outros moradores orientam o jogador por seus pedidos e profissões; não criar moeda sem uso, muitas tabelas de compra ou itens de recompensa isolados.

## Persistência e compatibilidade

- Salvar o relógio, a identidade e posição dos NPCs, a fase de rotina, as relações, a reputação coletiva, os pedidos e a melhoria do ferreiro.
- O layout da vila continua derivado do seed; carregar não deve criar duas vilas ou duplicar IDs/recompensas.
- Saves 0.1–0.4 recebem relógio inicial, vila seedada, reputação neutra, pedidos novos e ferreiro ainda sem melhoria, mantendo fábrica, fauna, catálogo, batalha, caverna e guardião.
- Usar save v5 e manter uma migração testada para saves anteriores.

## Critérios de saída

1. Mesmo seed e versão geram as mesmas casas, identidades, nomes, profissões e destinos de rotina.
2. Quatro NPCs caminham entre destinos distintos conforme a fase do relógio e exibem sua profissão.
3. Um pedido pode ser aceito, concluído uma só vez, consome os itens corretos e concede recompensa e reputação.
4. Intimidar um morador altera relação/reputação e bloqueia o serviço correspondente.
5. O ferreiro libera a melhoria apenas no limiar, consome as placas de ferro uma vez e afeta o dano contra criaturas.
6. Save/load preserva relógio, posições/rotina, identidades, pedidos, relações, recompensa e melhoria do ferreiro.
7. Saves 0.1–0.4 carregam sem perda e recebem uma vila neutra.
8. Smoke test cobre determinismo, rotina, pedido, escolha, serviço e migração; Actions exporta Android, Web e Windows e publica Pages.

## Fora deste pacote

- Construção livre ou expansão de cidades pelo jogador.
- Muralhas, portos, fábricas de aldeia, ataque de dungeon, cerco e defesa em grupo.
- Escravização/trabalho forçado, prisão, revolta ou sabotagem; a intimidação desta fatia só representa custo social e bloqueio de serviço.
- Relações entre dezenas de NPCs, romances, árvores de diálogo longas e história principal.
- Profissões com cadeias de produção completas, economia com moeda e simulação detalhada fora da tela.
- Naves, fauna espacial, PvP, minijogos, imagens e áudio gerados.

As ideias de cidade, defesa e dominação permanecem no sistema/roadmap e serão retomadas em 0.6 com causas e consequências explícitas.

## Tarefas

### Design e documentação

- [x] Consolidar a visão já registrada para moradores, profissões, relações e reputação.
- [x] Delimitar uma vila e rotinas locais, deixando construção urbana e ataques para 0.6.
- [x] Publicar este plano em `master` antes do código.

### Produção

- [x] Gerar layout e quatro NPCs determinísticos com IDs e nomes seedados.
- [x] Implementar relógio comprimido, movimento entre destinos e estados de rotina.
- [x] Implementar pedidos sem recompensa repetível, reputação, relação e intimidação.
- [x] Implementar melhoria única do ferreiro e dano útil em combate de criaturas.
- [x] Persistir estado em save v5 e migrar saves 0.1–0.4.

### Verificação e entrega

- [x] Adicionar testes de geração, rotina, escolhas, recompensa, serviço e migração.
- [x] Rodar importação e smoke test local com Godot 4.7.2.
- [x] Atualizar Graphify e conferir o diff.
- [x] Fazer o segundo push de código em `master` e aguardar Actions verde para Android/Web/Windows e Pages.

**Entrega estável:** código em `d15a79f28e3fa2491f79d6cbcf3dca42ee1f3037`; Actions run #23 passou no smoke test, exports Android/Web/Windows, uploads e deploy Pages.
