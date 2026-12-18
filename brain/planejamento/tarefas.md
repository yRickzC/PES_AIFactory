# Quadro de tarefas

O quadro acompanha tarefas pequenas, verificáveis e ligadas a uma versão. Não criar tarefa de código como concluída enquanto existir apenas documentação.

## Update documental inicial

- [x] Consolidar a visão de jogo recebida em documentos de planejamento.
- [x] Separar propostas e críticas do assistente da visão do usuário.
- [x] Definir primeiro pacote jogável e critérios de saída.
- [x] Registrar o fluxo de dois pushes por update: docs primeiro, implementação depois.

## Update 0.1 — Primeiro planeta jogável

### Design

- [ ] Confirmar a pequena cadeia de produção e o objetivo final do protótipo no próprio GDD.
- [ ] Fixar as ações de jogador e os controles de teclado/controle.
- [ ] Escolher os poucos recursos do protótipo sem contradizer o catálogo de longo prazo.

### Programação

- [ ] Ler a configuração de cena/projeto existente antes de substituir qualquer arquivo.
- [ ] Implementar mundo procedural de superfície determinístico por seed.
- [ ] Implementar movimentação, câmera, interação, inventário e HUD.
- [ ] Implementar coleta manual e primeiro equipamento/máquina de extração.
- [ ] Implementar um fluxo curto de processamento/receita e armazenamento.
- [ ] Implementar a transição mínima para o subsolo ou provar a relação entre duas representações do mesmo depósito.
- [ ] Salvar seed e alterações essenciais para reabrir o protótipo.

### Arte e áudio

- [ ] Usar formas, cores e ícones desenhados no próprio projeto para a primeira iteração.
- [ ] Não gerar imagens nem áudio neste update.
- [ ] Adicionar sons apenas se houver uma opção leve já disponível e uma necessidade clara de feedback.

### Verificação e entrega

- [ ] Rodar importação e inicialização headless do Godot.
- [ ] Rodar os checks/configuração de build disponíveis para Android, Web e Windows.
- [ ] Corrigir falhas antes do push de código.
- [ ] Atualizar o Graphify depois de alterações no código.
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
