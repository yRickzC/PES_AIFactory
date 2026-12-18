# Quadro de tarefas

O quadro acompanha tarefas pequenas, verificáveis e ligadas a uma versão. Não criar tarefa de código como concluída enquanto existir apenas documentação.

## Update documental inicial

- [x] Consolidar a visão de jogo recebida em documentos de planejamento.
- [x] Separar propostas e críticas do assistente da visão do usuário.
- [x] Definir primeiro pacote jogável e critérios de saída.
- [x] Registrar o fluxo de dois pushes por update: docs primeiro, implementação depois.

## Update 0.1 — Primeiro planeta jogável

### Design

- [x] Confirmar a pequena cadeia de produção e o objetivo final do protótipo no próprio GDD.
- [x] Fixar as ações de jogador e os controles de teclado/controle.
- [x] Escolher os poucos recursos do protótipo sem contradizer o catálogo de longo prazo.

### Programação

- [x] Ler a configuração de cena/projeto existente antes de substituir qualquer arquivo.
- [x] Implementar mundo procedural de superfície determinístico por seed.
- [x] Implementar movimentação, câmera, interação, inventário e HUD.
- [x] Implementar coleta manual e primeiro equipamento/máquina de extração.
- [x] Implementar um fluxo curto de processamento/receita e armazenamento.
- [x] Implementar a transição mínima para o subsolo e compartilhar a jazida.
- [x] Salvar seed e alterações essenciais para reabrir o protótipo.

### Arte e áudio

- [x] Usar formas, cores e ícones desenhados no próprio projeto para a primeira iteração.
- [x] Não gerar imagens nem áudio neste update.
- [x] Deixar som para depois; o feedback atual é visual.

### Verificação e entrega

- [x] Rodar importação e inicialização headless do Godot.
- [x] Rodar o smoke test de gameplay: mineradora → esteira → fundidora, save/load e jazida compartilhada.
- [ ] Confirmar os exports Android, Web e Windows no workflow; a máquina local não tem templates 4.7.2/SDK Android.
- [x] Atualizar o Graphify depois de alterações no código.
- [ ] Fazer o segundo push do update em `master` e confirmar a conclusão do workflow.

## Backlog depois de 0.1

- [ ] 0.2 — cadeias de fabricação, receitas equivalentes, inventário e save robusto.
- [ ] 0.3 — cavernas, combate, mini-chefe/chefe e dungeons persistentes.
- [ ] 0.4 — criaturas procedurais, captura, catálogo e batalha automática.
- [ ] 0.5 — aldeias, NPCs, relações, cidades e defesas.
- [ ] 0.6 — veículo terrestre e logística intermediária.
- [ ] 1.0 — experiência planetária com ato pré-espaço completo.
- [ ] 2.0 — naves, outros planetas, economia e eventos espaciais.
- [ ] Definir formato, número de jogadores e sincronização para PvP.
- [ ] Catalogar os elementos químicos com função real e progressão, sem criar itens sem uso.
