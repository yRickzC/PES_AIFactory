# Update 0.100 — Interface configurável e mochila expandida

## Origem

O usuário pediu ícones reconhecíveis nos botões em vez de rótulos longos, uma tela de configurações para volume e tamanho dos controles, e uma avaliação real de clareza de uso em desktop e mobile. Também esclareceu que as referências são inspiração, não um molde de tela ou de quantidade de slots.

## Pesquisa de usabilidade

Abri referências públicas no navegador. A página do Google recusou as consultas automatizadas por tráfego incomum; consultei diretamente fontes primárias:

- [Game Accessibility Guidelines — Full list](https://gameaccessibilityguidelines.com/full-list/): recomenda alvos de toque grandes e espaçados, ajuste de sensibilidade, interfaces redimensionáveis e controles independentes de volume para efeitos e música/ambiente.
- [Godot — Audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html): explica buses de áudio independentes e controle de volume por canal, permitindo sliders separados.

Aplicação ao projeto: ícones para inventário, eventos, ajuda e configurações com tooltip; controles legíveis e redimensionáveis; sliders separados de áudio; opção de sensibilidade do joystick. Manter texto de ajuda só onde ele evita ambiguidade.

## Objetivo

Fazer a interface comunicar melhor suas ações e permitir que o jogador ajuste som e tamanho. Expandir a mochila de 27 para 36 espaços sem quebrar saves ou leitura no mobile. Esta versão não fecha 1.0; a auditoria da visão continua em updates 0.x se faltar escopo.

## Escopo fechado

- Usar quatro linhas de nove slots na mochila (36), mais a hotbar de nove; preservar a ordem e os itens dos saves v58 e preencher os nove espaços novos vazios, sem mudar formato ou versão do save.
- Trocar texto extenso nos botões do HUD por ícones próprios em pixel art: mochila/inventário, eventos, ajuda e configurações. Usar tooltip/nome de acessibilidade para explicar cada ícone e badge numérico para eventos ativos.
- Adicionar painel de configurações acessível pelo ícone de engrenagem, com sliders para volume geral, música e efeitos, escala/tamanho da interface e sensibilidade do joystick.
- Aplicar ajustes em tempo real e persistir em arquivo próprio de preferências; separar esses dados do save do mundo.
- Criar buses Music e SFX; atribuir o alarme de raid aos efeitos. O bus de música fica pronto para conteúdo futuro, sem adicionar música ou novos sons neste pacote.
- Manter fabricação em lista de receitas e espaços próprios para armadura de cabeça/peito/pernas e três acessórios.
- Inspecionar o jogo como jogador em desktop 1280×720 e mobile 390×844: identificar ações sem ler um painel longo, abrir configurações, usar sliders e confirmar que controles ampliados continuam dentro da tela.

## Tarefas

### Documentação

- [x] Registrar que referências orientam função e legibilidade, não cópia literal.
- [x] Pesquisar recomendações de acessibilidade e áudio e documentar as fontes consultadas.
- [x] Publicar este plano antes do push de código.
- [ ] Manter a matriz de requisito → update → teste/evidência; anotar lacunas que precisem de outro 0.x.

### Produção

- [ ] Ampliar o layout mínimo de 36 para 45 slots totais e mostrar 36 espaços de mochila.
- [ ] Adicionar ícones de pixel art, tooltips e estados selecionados/abertos aos botões principais do HUD.
- [ ] Implementar sliders de áudio, tamanho da interface/controles e sensibilidade; salvar e carregar preferências.
- [ ] Manter alvos de toque legíveis em retrato e todos os arquivos GDScript abaixo de 400 linhas.

### Verificação e entrega

- [ ] Testar layout v58 com itens na borda antiga, preservação 35→35, novos slots 36–44 vazios e drag de 35→44.
- [ ] Testar cada slider, persistência após reiniciar e escala mínima/máxima em desktop e mobile.
- [ ] Abrir o jogo nos dois tamanhos, conferir se os ícones são identificáveis, se os tooltips explicam ações e se nenhum controle fica cortado.
- [ ] Rodar suíte completa, duelo PvP de dois processos, exports Android/Web/Windows e publicação Pages.
- [ ] Atualizar Brain e a matriz de cobertura; não declarar 1.0 enquanto restar requisito do usuário sem evidência.

## Critérios de saída

- Saves v58 preservam tudo e ganham nove espaços vazios; mochila tem 36 slots e hotbar 9 com drag-and-drop/toque.
- Ícones reduzem rótulos do HUD sem deixar ações ambíguas; configurações permitem alterar e persistir áudio e tamanho.
- Configurações e controles cabem no desktop e mobile; área de toque continua confortável nos extremos do slider.
- Suíte, PvP local, exports e Pages passam; a página publicada é inspecionada visualmente.
- A auditoria deixa o próximo escopo bem definido. 0.100 não fecha 1.0.

## Limites registrados

- PvP direto entre duas instâncias com anfitrião autoritativo na rede local é a fatia comprovada. Pages HTTPS não hospeda retransmissão WSS; não anunciar PvP online pela página.
- Não adicionar história, mídia em lote ou propostas próprias antes de fechar a visão original.

## Estado

Plano documental atualizado após o novo pedido de UI. Nenhum código deste pacote foi enviado. A 1.0 permanece um marco final, não o próximo número.
