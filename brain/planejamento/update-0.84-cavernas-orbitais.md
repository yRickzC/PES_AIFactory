# Update 0.84 — Cavernas orbitais e veios sincronizados

## Objetivo

Este pacote foi reordenado para que a revisão visual solicitada seja o próximo update depois do 0.82. O escopo de cavernas permanece igual e será retomado como 0.84 após a entrega estável da reforma visual 0.83.

Conectar a superfície visitada pela cápsula a uma camada subterrânea procedural. A mineração das duas camadas deve consumir a mesma reserva geológica, seguindo o princípio já usado entre superfície e pilares no planeta inicial.

## Visão do usuário aplicada

- Os três corpos exploráveis ganham uma entrada de caverna descoberta no terreno, sem construir uma segunda base.
- A caverna tem salas e túneis variados por seed, mas conserva uma rota caminhável até a entrada.
- Uma assinatura mineral reconhecida aparece na superfície e como veio subterrâneo. Os dois pontos são faces de uma única reserva.
- O painel da cápsula mostra em qual camada o jogador está e oferece descer/subir no desktop e no toque.
- A fauna existente permanece na superfície neste pacote; combate de caverna, chefes e dungeons serão um update separado.

## Escopo

1. Gerar para cada corpo uma entrada fixa e uma caverna procedural compacta, com quatro câmaras ligadas por túneis e paredes transitáveis somente nas rotas abertas.
2. Colocar a entrada em terreno sólido e seguro, fora da área inicial, e desenhar uma escada legível na paleta pixelada atual.
3. Derivar os veios das assinaturas do relatório orbital. Cada veio recebe ID por corpo e elemento, nós acessíveis na superfície e no subterrâneo e uma quantidade compartilhada.
4. Reduzir a reserva comum ao minerar qualquer nó; atualizar imediatamente as duas representações e impedir extração depois de esgotada.
5. Reaproveitar a interface da cápsula, a picareta de pedra, as animações de mineração e o save por corpo. Manter criaturas capturadas no catálogo global.
6. Subir de save v50 para v51 e carregar os saves antigos sem alterar inventário, corpos pesquisados ou fauna.

## Geração e persistência

- Seed de caverna deriva do universo, ID do corpo e relatório orbital; visitar ou carregar um corpo não redesenha seus túneis.
- As câmaras partem da entrada e cada uma recebe pelo menos uma conexão válida. O gerador rejeita rotas fora da grade e depósitos em paredes.
- Veio armazena `vein_id`, elemento e `remaining` uma única vez. Nós de superfície e subterrâneos referenciam esse estado e não gravam contadores independentes.
- Posição atual e camada do explorador são salvas. Recarregar na caverna restaura a cápsula na entrada subterrânea e preserva o caminho de volta.
- A reserva de combustível para retorno continua protegida enquanto se troca de camada.

## Verificação e critérios de saída

- Mesmo corpo/seed reproduz entrada, câmaras, túneis e IDs dos veios; outros corpos têm IDs diferentes.
- Há rota caminhável entre entrada e cada câmara; nós de minério ficam em células acessíveis.
- Minerar em qualquer camada reduz exatamente uma unidade do veio compartilhado; esgotar um lado também esgota o outro.
- Entrada e saída funcionam por botão, teclado e painel de toque; água e parede continuam bloqueadas.
- Save v51 faz round-trip de camada, posição, quantidade compartilhada e fauna v50; carregar v50 gera as cavernas e veios sem quebrar o mundo.
- Suíte de gameplay, importação Godot e exports Android/Web/Windows/Pages passam.

## Fora deste pacote

Bases remotas, colocação de máquinas na caverna, fauna subterrânea, chefes, dungeons persistentes e cavernas infinitas. Este update estabelece uma única caverna de extração por corpo, pronta para receber combate e salas especiais depois.

## Execução e evidência

- Estável em `master` no commit `e2253db`; save v51 preserva camada, posição e reserva compartilhada dos veios.
- A suíte `godot --headless --path . --script res://tests/verify_game.gd` passou localmente, incluindo geração determinística, conectividade, mineração sincronizada e migração de save.
- Actions run `50541809115` passou gameplay smoke, exports Android/Web/Windows, upload dos artefatos e publicação no Pages.
- A inspeção interativa da janela completa segue pendente: o controle de desktop Cloud recusou iniciar nesta sessão.
