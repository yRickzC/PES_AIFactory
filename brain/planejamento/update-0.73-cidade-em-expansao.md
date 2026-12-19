# Update 0.73 — Cidade em expansão e novos moradores

## Origem

O Update 0.6 permitiu fundar distritos urbanos e defender a vila; muralhas e torres já têm custos e efeitos. A cidade do jogador ainda não oferece moradia nem atrai moradores. A visão do jogo pede assentamentos que cresçam com construções funcionais, NPCs procedurais, profissões, rotinas e relações.

O Update 0.71 forneceu um diário que só registra acontecimentos com causa e participantes reais. Depois da revisão de arte e interface do Update 0.72, este pacote usa esse sistema para comunicar chegadas que dependem de casas vagas, em vez de criar moradores aleatórios sem um lugar para viver.

## Objetivo

Construir moradias no distrito do assentamento para ampliar sua capacidade. Depois de um dia de jogo, uma casa vaga pode receber um morador procedural que passa a participar da vila e dos sistemas de NPC já existentes.

## Escopo fechado

### Moradia e capacidade

- Adicionar a casa residencial como prédio urbano construível dentro da área válida do marco de assentamento. Usar recursos já existentes: 8 madeiras e 4 pedras.
- Cada casa comporta um morador. Moradores e casas iniciais da vila continuam intactos; as casas novas aumentam a capacidade disponível para recém-chegados.
- Uma casa precisa permanecer livre por um dia completo antes de receber alguém. Chega no máximo um morador por dia de jogo e o assentamento tem limite de oito moradores atraídos nesta fatia.
- Impedir a desmontagem de uma casa ocupada. Casas vagas podem ser desmontadas pelo fluxo existente.

### Moradores e eventos

- Gerar nome, espécie, paleta, profissão, pedido e identidade por seed/sequence usando os geradores existentes. Moradores novos reutilizam as profissões, rotinas, diálogo, relações e contratos que o jogo já suporta; não recebem inventário, moedas ou itens gratuitos.
- Dar ao recém-chegado uma casa livre como `home_position` e ligá-lo ao posto de trabalho e à rotina social compatíveis com a profissão.
- Registrar uma chegada no diário do Update 0.71 com a causa concreta (casa e ocupante), local, participantes, objetivo de interação e resultado. A chegada não concede recompensas materiais.
- Exibir população/capacidade da cidade no estado da vila, na HUD e ao inspecionar o assentamento. Informar quantas casas estão vagas ou ocupadas.

### Save e compatibilidade

- Persistir sequência procedural, dia mínimo de chegada, casas ocupadas e associação do morador à sua casa.
- Manter save v43 compatível com campos opcionais. Saves antigos preservam os moradores atuais e começam sem sequência de recém-chegados.
- Carregar um save repetidamente não duplica residentes nem eventos de chegada. Remover uma casa vaga libera sua capacidade; não remove residentes existentes.

## Regras de implementação

- Não atrair ninguém sem uma casa residencial válida e vaga. Construir várias casas não permite mais de uma chegada no mesmo dia.
- Selecionar identidades e profissões de forma reproduzível pelo seed e sequência, evitando colisões com os quatro moradores iniciais.
- Reutilizar `CITY_BUILDING_COSTS`, a interface de construção existente, a rotina da vila e o painel de eventos; manter os scripts tocados com no máximo 400 linhas.
- Não gerar novas imagens nem sons. Reaproveitar os sprites procedurais atuais e mostrar a ocupação com os ícones já disponíveis.

## Fora deste pacote

- Moradores que chegam por nave, colônias em outros planetas e imigração entre facções.
- Novas profissões, salários, múltiplos funcionários por máquina, trabalhadores em naves, coerção e sabotagem.
- Mudança de moradia, demolição de casas ocupadas ou perda de população por fome/raids.

## Tarefas

- [x] Publicar este plano em `master` antes do código do Update 0.73.
- [x] Adicionar a casa residencial ao custo, construção, hotbar e validação do distrito.
- [x] Implementar capacidade, ocupação, chegada no dia certo e limite diário/global.
- [x] Criar moradores procedurais integrados às rotinas, pedidos, diálogo, relações e contratos existentes.
- [x] Registrar a chegada no diário do Update 0.71 e exibir população/capacidade e vagas.
- [x] Persistir residentes/casas e preservar save v43 sem duplicação.
- [x] Cobrir ausência de casa, datas, vagas, limite, identidade determinística, save/load, interação, evento e desmontagem segura.
- [ ] Importação Godot e suíte completa passaram. O controle visual ficou indisponível neste Cloud; aguardar os exports Android/Web/Windows e Pages do GitHub Actions.

## Critérios de saída

- Nenhum novo morador aparece sem casa construída e dia de espera concluído; não mais que um aparece por dia nem acima do limite de oito.
- Nome, espécie, profissão e pedido permanecem iguais após salvar/carregar e são diferentes dos quatro moradores iniciais.
- O morador usa uma casa ocupada e participa das rotinas, pedidos, relações e interações existentes.
- A cidade mostra população, capacidade e casas livres/ocupadas; uma chegada aparece no diário com causa real.
- Casa ocupada não pode ser desmontada; casa vaga pode ser removida sem afetar outros moradores.
- Saves v43 antigos abrem sem alteração dos moradores existentes; novo progresso não duplica após recarregar.
- Importação Godot, suíte completa e pipeline Android/Web/Windows/Pages passam; scripts editados permanecem até 400 linhas.
