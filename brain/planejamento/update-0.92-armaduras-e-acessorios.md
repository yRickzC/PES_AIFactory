# Update 0.92 — Armaduras e acessórios do jogador

## Origem

Na correção de interface, o usuário esclareceu que o inventário precisa aceitar drag-and-drop como referência Minecraft e também pediu armaduras e vários acessórios inspirados em Terraria. A fabricação pode continuar em lista ou grade; o pacote não muda a apresentação de receitas sem necessidade.

## Objetivo

Completar o equipamento do personagem com peças visíveis, fabricáveis e úteis. O jogador deve conseguir equipar pelo inventário com mouse ou toque, entender os bônus e manter tudo após salvar e carregar.

## Escopo fechado

### Slots e peças

- Separar o equipamento do jogador em **Cabeça**, **Peito**, **Pernas** e **três espaços de acessório**. O equipamento de companheiros mantém seu sistema próprio.
- Preservar as botas de trilha (`field_boots`) no slot de pernas e o broche de guarda (`guard_brooch`) no primeiro acessório.
- Adicionar um capacete de cobre (`copper_cap`, +1 defesa), um peitoral de ferro (`iron_vest`, +2 defesa), um amuleto de corrida (`runner_charm`, +10% velocidade) e um pingente de prospecção (`prospector_charm`, +1 tile de alcance para minerar).
- Permitir uma instância de cada peça equipada. Somar velocidade de botas/amuleto com teto de bônus de 30%; defesa nunca reduz um golpe recebido abaixo de 1 ponto. O broche conserva sua redução de 1 ponto para ataques de pelo menos 2.
- Fabricar cada peça com materiais já existentes: capacete com placas de cobre/ferro, peitoral com placas de ferro, amuleto com fio de cobre e circuito, pingente com pedra e cobre. Mostrar custo e bônus na receita e no tooltip do slot.
- Criar ícones pixelados 16×16 distintos para as novas peças e diferenciar visualmente os espaços de armadura e acessórios vazios/equipados.

### Uso e inventário

- Desktop: arrastar uma peça compatível da mochila para o slot. Uma peça ocupada pode ser trocada sem perder item.
- Mobile: tocar no slot da mochila para selecionar e depois tocar no slot de equipamento; tocar em slot ocupado devolve a peça para a mochila.
- Recusar tipo incorreto, peça duplicada ou operação durante batalha. Se todos os slots estiverem ocupados ao devolver a peça substituída, aumentar a mochila em um slot antes de confirmar a troca; não consumir nem descartar itens.
- Preservar a mochila de 9×3 e a hotbar por slots com quantidades, ordem, pilhas e drag-and-drop. Crafting permanece na lista/grade atual.
- Mostrar os totais de defesa, velocidade e alcance de mineração no painel de equipamento, além do bônus de cada peça.

### Save e compatibilidade

- Atualizar o save do jogador de v55 para v56.
- Migrar `field_boots` para Pernas e `guard_brooch` para o primeiro acessório; iniciar Cabeça, Peito e outros acessórios vazios.
- Manter compatibilidade ao carregar saves v55 e anteriores sem alterar inventário, itens de companheiros, contratos, fábricas, nave ou dados de mundo.
- Salvar e restaurar cada slot, quantidade e ID de item; normalizar IDs inválidos sem apagar peças recuperáveis.

## Tarefas

### Documentação

- Registrar slots, bônus, receitas, regra de substituição e migração v55→v56.
- Atualizar roteiro, quadro de tarefas e registro do Brain antes da implementação.

### Produção

- Expandir os dados do equipamento e validar bônus agregados de defesa, movimento e mineração.
- Expandir a janela com posições e ícones de Cabeça, Peito, Pernas e três acessórios, mantendo os arquivos de código em até 400 linhas.
- Integrar receitas e nomes localizados aos sistemas atuais de fabricação e catálogo.
- Implementar drag-and-drop no desktop e seleção por toque no mobile com substituição segura.
- Persistir equipamento v56 e migrar os campos legados de botas/broche.

### Verificação e entrega

- Testar fabricação, colocação no slot correto, rejeição de slot incompatível, substituição e expansão da mochila quando a troca devolve uma peça com todos os slots ocupados.
- Testar drag-and-drop e pilhas no desktop; seleção e toque nos slots em layout mobile retrato/paisagem.
- Testar bônus individuais, limite de velocidade, defesa mínima, alcance de mineração e bloqueio de equipamento durante batalha.
- Testar save/load v56 e migração v55, incluindo o equipamento de companheiros e o restante do inventário.
- Rodar a suíte completa, atualizar o Graphify, exportar Android/Web/Windows e conferir a Actions/Pages antes de seguir para outra versão.

## Fora deste pacote

- Reescrever a fabricação para imitar outro jogo.
- Adicionar salto simples ou duplo ao movimento top-down.
- Refazer a mochila ou os equipamentos de criaturas/companheiros.
- Fechar a 1.0 sem reavaliar os outros requisitos da visão e as evidências de PvP.

## Critérios de saída

- Cabeça, peito, pernas e três acessórios aceitam apenas itens compatíveis e mostram estado/bônus.
- Drag-and-drop desktop e transferência por toque mobile funcionam sem perda nem duplicação.
- Defesa, mobilidade e mineração respondem aos itens; os limites definidos são respeitados.
- Save v56 e migração v55 preservam peças, quantidades, inventário e dados não relacionados.
- Suíte, exports Android/Web/Windows e deploy Pages passam; a interface visual é conferida em desktop e mobile emulado.

## Estado

Estável em `master`. Código final `5def05a`; suíte completa local e Actions `50574184614` passaram smoke, exports Android/Web/Windows e Pages. A interface publicada foi conferida em 1280×720 e 390×844: mochila 9×3 e seis slots de equipamento visíveis, texto dos slots legível, sem erro JavaScript.
