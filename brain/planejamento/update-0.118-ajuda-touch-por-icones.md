# Update 0.118 — Ajuda touch por ícones

## Origem

Na revisão ao vivo do 0.117, os atalhos de construção, a mochila e as configurações abriram em desktop e touch. No touch, porém, **Ajuda** mostra apenas um parágrafo de comandos e não relaciona visualmente os ícones da HUD aos nomes das ações. Isso dificulta descobrir os controles sem experimentar cada botão.

## Pesquisa e decisões

- Reaplicar as referências já documentadas na [auditoria de usabilidade 0.113](update-0.113-auditoria-usabilidade.md): Game Accessibility Guidelines recomenda alvos de toque claros e uma interface adaptável; Nielsen Norman Group observa que ícones variam em familiaridade e precisam de rótulos curtos ou ajuda contextual.
- Não repetir nem ampliar a pesquisa: o Brain já registra essas fontes, e o jogo já oferece volume geral, música, efeitos, escala da interface, sensibilidade do joystick e tamanho dos botões táteis.
- No touch, transformar a ajuda em cartões compactos com ícone pixel art existente, nome curto e uma instrução por ação. Incluir mover, colher, construir, mochila, combate, salto, rotas e configurações.
- Preservar no desktop as instruções completas de teclado; a legenda touch não substitui o painel de desenvolvedor F3.
- Evitar geração de imagem e áudio; reutilizar os ícones do projeto.

## Escopo

- Relacionar os ícones da HUD a ações e telas que o jogador pode abrir.
- Manter texto curto e legível e o botão de fechar fácil de encontrar.
- Usar duas colunas no touch e adaptar altura e rolagem para 320×568, 390×844 e 480×320.
- Preservar inventário arrastável, lista de fabricação, sliders de configuração e controles existentes.

## Tarefas

### Documentação

- [x] Registrar o achado da inspeção real e ligar o pacote às fontes já pesquisadas no 0.113.
- [x] Atualizar a matriz de cobertura e o roadmap após estabilizar o 0.117.

### Produção

- [ ] Trocar as linhas genéricas da ajuda touch por cartões com ícones existentes e nomes concisos.
- [ ] Expor a função dos ícones de mochila, eventos, configurações e ajuda dentro da própria legenda.
- [ ] Ajustar o painel e o botão de retorno para caberem em retrato e landscape curto.
- [ ] Remover a sobreposição do atalho PvP na HUD touch e deixar a sala acessível pela ajuda.
- [ ] Manter o texto desktop com WASD, mouse e teclas atuais.

### Verificação e entrega

- [ ] Verificar abrir/fechar ajuda e todos os oito cartões em 320×568, 390×844 e 480×320.
- [ ] Verificar que os cartões não cobrem o jogador nem os controles quando a ajuda fecha, e que a UI permanece dentro do viewport.
- [ ] Abrir a sala PvP pela ajuda touch e conferir que o atalho não cobre mochila, ajuda, grade, hotbar, joystick ou ações.
- [ ] Conferir mochila e configurações em touch e testar a legenda de teclado no desktop.
- [ ] Rodar a suíte completa com Godot 4.4.1 e `graphify update .`.
- [ ] Publicar Android, Web, Windows e Pages e revisar os quatro viewports sem erros de runtime.

## Critério para passar

Um jogador mobile consegue associar cada ícone do topo e cada ação principal a um nome e uma instrução curta, sem ler um bloco corrido. Os oito cartões, a entrada da Sala PvP e o botão de retorno ficam alcançáveis sem colisão em 320×568, 390×844 e 480×320; o desktop conserva as instruções de teclado e F3 continua restrito aos dados de desenvolvedor.
