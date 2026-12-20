# Update 0.99 — Acessório de impulso

## Origem

O usuário pediu acessórios que mudam a maneira de jogar, incluindo mobilidade e a ideia de pulo duplo. Como o mapa é top-down, traduzir a mobilidade vertical literalmente criaria altura sem função no mundo. A esquiva já é uma ação de movimento e combate com janela e recarga definida; este pacote oferece uma repetição mais rápida dessa ação.

## Objetivo

Adicionar uma escolha equipável que encurte a recarga da esquiva sem aumentar sua duração, alcance ou invulnerabilidade. O efeito vale no combate local e no PvP, calculado a partir do equipamento normalizado.

## Escopo fechado

- Criar o **Amuleto de Impulso**, um acessório com redução de 35% no tempo de recarga da esquiva.
- Usar uma receita de progressão industrial já acessível e mostrar ingredientes, disponibilidade e efeito na lista de fabricação.
- Manter três slots de acessório, mochila arrastável, armaduras 0.98 e os efeitos de corrida, prospecção e defesa.
- Aplicar o mesmo multiplicador no `Player.try_dodge` local e no host autoritativo do PvP.
- Sincronizar apenas IDs de itens; o host não aceita multiplicadores ou recargas numéricas enviados pelo cliente.
- Criar ícone pixel art 16×16 próprio, sem geração de imagem ou som, sem alterar o formato de save.

## Tarefas

### Documentação

- [x] Registrar como a ação de esquiva adapta a intenção de mobilidade ao mapa top-down.
- [x] Definir efeito e limites antes do código.

### Produção

- [ ] Adicionar o item, receita, nome, ícone e armazenamento.
- [ ] Derivar o tempo de recarga do catálogo equipado no jogo local e no host PvP.
- [ ] Preservar a esquiva base quando o acessório não está equipado e manter a janela de invulnerabilidade.
- [ ] Manter cada arquivo abaixo de 400 linhas.

### Verificação e entrega

- [ ] Testar receita, troca de acessórios, save/load e recarga local medida com e sem o item.
- [ ] Testar a recarga em dois processos PvP e rejeitar qualquer multiplicador forjado pelo cliente.
- [ ] Rodar suíte completa, `graphify update .`, smoke, exports Android/Web/Windows e Pages.
- [ ] Conferir mochila e lista de fabricação em desktop/mobile, sem erros JavaScript.
- [ ] Atualizar tarefas, roteiro, README do Brain e registrar o código estável.

## Fora deste pacote

- Adicionar altura física ou salto ao mapa top-down.
- Aumentar a janela de invulnerabilidade, alcance da esquiva ou dano das armas.
- Adicionar slots extras, matchmaking, contas ou servidor WSS público.

## Critérios de saída

- O amuleto é craftável, aparece no inventário e equipa por drag-and-drop/toque em um dos slots de acessório.
- A recarga cai de 1,05 s para aproximadamente 0,68 s; sem o amuleto permanece em 1,05 s.
- PvP deriva a mesma recarga do loadout validado no host e ignora valores numéricos adulterados.
- A UI mantém receitas em lista, mochila arrastável, slots de armadura e acessórios em desktop/mobile.
- Suíte, exports e Pages passam antes da auditoria final de cobertura para 1.0.

## Estado

Plano documental. A implementação começa após este push.
