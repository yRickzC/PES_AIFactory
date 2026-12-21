# Update 0.130 — Catálogo visual de companheiros

## Origem

O jogo já gera fauna por corpo, captura criaturas, mantém companheiros no save e oferece batalhas automáticas. O jogador ainda depende de atalhos e mensagens para ver e escolher seus companheiros; não há uma janela própria para o catálogo pedido na visão de criaturas.

## Objetivo

Dar ao jogador uma janela visual, clara e responsiva para consultar e selecionar criaturas capturadas no desktop e no mobile, usando os dados e a arte procedural já existentes.

## Escopo

1. Incluir um botão de ícone para o catálogo na interface normal, com tooltip e acesso equivalente por toque.
2. Mostrar cada companheiro em cartão selecionável com retrato, nome gerado, afinidade, habitat, vida, nível, vínculo, habilidade desbloqueada, evolução e amuleto equipado.
3. Destacar o companheiro atual e atualizar `selected_companion_id` ao selecionar outro; manter Tab/atalho e o combate atual funcionando.
4. Mostrar um estado vazio curto com a dica de capturar fauna usando bio-selo; não exibir lista de depuração.
5. Manter rolagem e dimensões utilizáveis em 1280×720, 390×844 e 480×320; fechar a janela e devolver foco ao jogo sem deixar outra janela aberta atrás.
6. Reusar retratos pixel art e ícones do jogo. Não gerar imagem nem som nesta versão.
7. Adicionar a verificação 61 em módulo separado e preservar GDScript abaixo de 400 linhas.
8. Atualizar Brain/wiki, rodar a suíte, exportar Android/Web/Windows e conferir a página de jogo publicada.

## Decisões

- O catálogo usa `creature_catalog` e a identidade já salva; não precisa de uma nova moeda nem de outra migração de save.
- Selecionar um companheiro é independente de iniciar uma batalha. O encontro continua automático e ocorre no mundo.
- A janela usa arte existente e apresenta primeiro a criatura; os detalhes dão contexto sem transformar a interface numa lista de texto.

## Verificação e entrega

- [x] O botão tem ícone e tooltip; abre/fecha no desktop e no mobile.
- [x] O estado vazio e a coleção mostram retratos, nível, vínculo, habitat, habilidade, evolução e amuleto conforme os dados.
- [x] Selecionar um cartão atualiza o companheiro; save/load preserva seleção, identidade e habitat.
- [x] Layouts e rolagem cabem em desktop, mobile e compacto sem colisão com navegação ou buildbar.
- [x] As 61 verificações locais passaram; Actions #323 (`50794278873`) publicou Android, Web, Windows e Pages. Portal, wiki e jogo responderam HTTP 200.
- [ ] Revisão visual do catálogo no jogo publicado: a captura automatizada do canvas Web não terminou; manter a inspeção visual no fechamento da matriz 1.0.

## Implementação local

O painel ficou em `scripts/companion_catalog_panel.gd`, separado do HUD. A verificação 61 confirma retratos, estado vazio, seleção, dados de habitat persistidos e rolagem responsiva. Actions #323 passou os exports Android/Web/Windows e publicou o portal, a wiki e o jogo. A revisão visual manual do catálogo continua pendente para a auditoria final.

## Critério para passar

O jogador consegue abrir o catálogo, entender quem capturou, escolher um companheiro e voltar ao mundo sem depender de F3 ou de uma linha de debug. A 1.0 continua aberta para os outros gaps da matriz.
