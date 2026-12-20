# Update 0.91 — Auditoria visual e fechamento pré-1.0

## Objetivo

Revisar a experiência jogável real em desktop e mobile antes de declarar a versão 1.0. O pacote verifica os pedidos visuais e de interface do usuário que já foram implementados, registra evidências e corrige bloqueios concretos. Não adiciona uma nova linha de progressão.

## Origem e decisões

- A visão do usuário pediu câmera próxima, biomas com transição suave, personagens e criaturas reconhecíveis, ferramentas visíveis na mão e respostas claras a coleta/ataque.
- O usuário pediu painel técnico apenas no desktop por F3, controles touch no mobile, inventário por slots com arrastar e soltar, janelas próprias para NPCs e uma interface que permita jogar sem instruções de debug.
- O usuário também pediu ícones desktop/mobile e remover “PES” do nome do aplicativo, mantendo PES como nome do repositório.
- Updates 0.47, 0.80 e 0.83 registram a jogabilidade touch, arte e critérios visuais. A janela completa do jogo ainda estava sem inspeção registrada; esta versão fecha essa evidência.
- O código 0.90 está estável em `master` (`a740b13`); Actions #189 passou o smoke, exports e Pages.

## Escopo fechado

1. Abrir uma partida nova no desktop e verificar o primeiro olhar: sem painel de debug, movimento/interação claros e mundo visível.
2. Alternar F3 e confirmar que o painel técnico abre/fecha apenas no desktop e mostra dados úteis sem cobrir o fluxo normal.
3. Verificar inventário por slots, arraste/troca de itens, barra rápida, janela de interação com NPC e informação de receita/custo.
4. Inspecionar sprites e terreno contra as referências do usuário: personagem e criaturas com silhuetas distintas, árvores maiores que um tile, itens reconhecíveis, ferramenta na mão, água/lava/rocha/grama legíveis e retorno visual ao coletar/atacar.
5. Conferir câmera, leitura dos biomas e transição de clima sem mudanças bruscas de cor.
6. Abrir a experiência mobile e validar joystick, botões de ação, toque em inventário/interação, escala da interface e ausência do painel técnico.
7. Conferir nome e ícones nos exports desktop e Android; “PES” deve continuar restrito ao repositório.
8. Comparar cada requisito da visão do usuário com teste ou evidência. Se aparecer um gap funcional fora desta auditoria, registrá-lo e criar outro update 0.x antes de 1.0.

## Tarefas

### Documentação

- [x] Publicar este plano depois da estabilidade do 0.90.
- [ ] Atualizar o registro de cada requisito com evidência visual, teste automatizado ou artefato de build.
- [ ] Registrar qualquer limitação que dependa de infraestrutura externa, sem tratá-la como teste concluído.

### Inspeção e correções

- [ ] Abrir o jogo desktop, verificar uma partida nova, F3, câmera, sprites, coleta, inventário e interação com NPC.
- [ ] Abrir a experiência mobile com controles touch e verificar leitura/uso da interface numa tela pequena.
- [ ] Corrigir bloqueios visuais ou de interação encontrados dentro do escopo acima; manter os arquivos GDScript abaixo de 400 linhas.
- [ ] Não iniciar ideias próprias enquanto os requisitos do usuário estiverem pendentes.

### Verificação e entrega

- [ ] Rodar importação e suíte completa do Godot, incluindo os fluxos de desktop e touch cobertos pelos testes.
- [ ] Passar smoke, exports Android/Web/Windows, uploads e publicação Pages no Actions.
- [ ] Registrar capturas e resultados observados; não afirmar inspeção de Android físico se apenas uma simulação touch estiver disponível.
- [ ] Declarar 1.0 somente se a auditoria não encontrar gap do usuário sem evidência; caso contrário, abrir próximo update 0.x.

## Critérios de saída

- Desktop inicia sem painel técnico; F3 o alterna e nenhum atalho de debug aparece como orientação normal de jogo.
- Mobile mostra controles touch utilizáveis e não exibe painel de debug.
- Mochila e janelas permanecem por slots/ações; sprites, itens, árvores e efeitos de ação são distinguíveis sem conhecimento de implementação.
- Nome e ícones do aplicativo correspondem ao pedido.
- Requisitos da visão do usuário têm evidência de implementação e estabilidade. Um gap real impede o fechamento da 1.0.
- A suíte e o workflow de builds/publicação passam.

## Fora deste pacote

- Conteúdo novo de aventura, indústria, fauna, cidade, nave ou PvP que não seja necessário para corrigir um bloqueio observado.
- Propostas próprias do assistente antes de fechar 1.0.
- Geração de imagem ou áudio.

## Registro de execução

Plano publicado após a estabilidade do 0.90; a Actions #190 passou no smoke, exports Android/Web/Windows e Pages. No build Web publicado, o Chromium abriu o jogo em 1280×720 com título `AIFactory` e sem erros JavaScript. F3 alternou o painel técnico; o inventário abriu com mochila 9×3 e barra rápida.

## Achados da auditoria

- A tela desktop inicia sem o painel técnico, mas o cartão normal de status ocupa 460×881 pixels e cobre cerca de um terço do mundo. A leitura da árvore Godot mostrou que a primeira disposição acontece antes de as dimensões dos rótulos estabilizarem; uma segunda chamada a `_layout()` reduz o cartão para 460×116.
- Em retrato mobile (390×844), a página Web preserva a área de jogo 16:9 numa faixa central de 390×219; os controles touch ficam pequenos. Corrigir o aspecto expandido do viewport para usar a altura disponível.
- Correção implementada: o HUD agenda um novo layout depois do primeiro frame e o cartão estabiliza em 460×116; o projeto usa aspecto expandido para telas altas.
- O teste local completo passou com regressão que impede o cartão inicial de cobrir o mundo. O export Web local não está disponível porque esta máquina não tem os templates Godot 4.7.2; a Actions #191 exportou e publicou o baseline antes desta correção.
- As Actions #192 e #193 falharam na regressão do cartão com Godot 4.4.1; esperar um frame não foi suficiente. A correção agora usa um painel de tamanho fixo, sem deixar o container expandir até a altura mínima inicial do rótulo. Em Godot 4.7.2 a caixa mede 460×116 e a suíte completa passou; aguardar nova execução remota.
- A interface Android física, o gesto de arrastar itens com objetos presentes e a leitura visual de Windows ainda precisam de evidência. O build Web permite conferir os controles touch, mas não substitui teste em aparelho físico.
- O usuário esclareceu que a fabricação pode continuar em lista ou grade, mas a mochila precisa aceitar arraste e soltura, e o equipamento do jogador precisa ter armaduras e múltiplos acessórios. Hoje há mochila 9×3 com drag and drop, botas no slot de pernas e um único slot de acessório; faltam peças de cabeça/peito e outros espaços de acessório. Registrar isso para o próximo pacote antes de 1.0.
- A Actions #194 passou smoke, Android/Web/Windows e publicação Pages. A inspeção Web em 1280×720 confirmou o cartão de status com altura corrigida e a página sem erros de JavaScript.
- A inspeção Web em 390×844 mostrou que expandir o aspecto sozinho deixa a HUD e os controles de toque pequenos demais: a tela virtual ainda parte de 1280 px de largura. O 0.91 segue aberto para escalar a HUD touch em coordenadas de tela e verificar joystick, ações, mochila e hotbar em retrato.
- O ajuste de escala e zoom foi publicado na Actions 50569024534; smoke, exports Android/Web/Windows e Pages passaram. Em Chrome com toque emulado, status, joystick e hotbar agora ocupam tamanho de tela, mas os rótulos mínimos dos botões fazem o bloco de ações sair pela borda inferior/direita. Ajustar dimensões e posição da hotbar, depois conferir abertura da mochila e retrato novamente.
- Validação final: a suíte completa local passou e a Actions 50569889942 passou smoke, exports Android/Web/Windows e Pages. Em Chrome 1280×720 e 390×844 com toque emulado, a página não teve erros JavaScript; joystick, seis ações e hotbar cabem no retrato, e a mochila abre com grade de 9×3 e slots usáveis. O teste automatizado existente cobre mover pilhas por arraste no desktop e seleção por toque.
- Não houve aparelho Android físico nem sessão nativa Windows disponível nesta execução; a confirmação de plataforma é pelo export, e a conferência interativa mobile foi feita no Web com toque emulado.

## Próximo estado

0.91 está concluído. Abrir o 0.92 para completar equipamento do jogador com cabeça, peito, pernas e vários acessórios. A 1.0 continua bloqueada até as lacunas restantes terem evidência de implementação e estabilidade.
