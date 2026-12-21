# Update 0.134 — Fauna viva nas cavernas de expedição

## Lacuna confirmada

O 0.131 corrigiu captura e progressão entre corpos, mas só cobre a superfície. A inspeção do fluxo de caverna mostrou que a fauna para de atualizar e ataque, captura e batalha são bloqueados no subsolo. A caverna procedural tem salas, piso, veios e guardião, porém nenhuma vida selvagem própria.

## Objetivo

Levar ao subsolo a ecologia procedural já usada na superfície: animais passivos e predadores com rotina de movimento, alimentação, descanso, fuga e combate. A fauna da caverna pertence ao corpo e persiste separada da fauna de superfície.

## Escopo

1. Gerar fauna determinística por seed e corpo, usando templates e nomes procedurais existentes, com ao menos um animal passivo e um predador.
2. Posicionar criaturas somente em piso livre, longe da escada e do cofre do guardião. Cada criatura recebe ID e espécie exclusivos para aquele corpo.
3. Reusar as decisões existentes de fome, repouso, caça, aproximação, ataque e recuperação. Manter a simulação da fauna suspensa enquanto o jogador está na superfície.
4. Permitir ataque com arma, batalha de companheiros em tempo real e captura com bio-selo na caverna. Não mudar o comportamento de superfície nem o encontro com o guardião.
5. Mostrar contagem e disponibilidade da fauna na interface da expedição, com o mesmo desenho pixel art usado no exterior.
6. Persistir posição, espécie, saúde e estado de decisão por corpo. Saves v62 recebem fauna uma vez ao entrar em uma caverna antiga; capturar ou derrotar criaturas não faz com que reapareçam ao recarregar.
7. Cobrir geração estável, piso seguro, hostis/passivos, batalha, captura, troca de camada, save/load e migração. Manter os scripts abaixo de 400 linhas e atualizar Graphify.

## Fora deste pacote

- Vida na caverna inicial do primeiro planeta e comportamento de habitantes de dungeons independentes.
- Novos tipos de criatura, equipamento ou recurso de captura.
- Atualização da fauna enquanto o jogador está fora da expedição.

## Critérios de saída

- Sementes iguais geram as mesmas espécies, posições e estados iniciais; corpos diferentes têm IDs únicos.
- Nenhuma criatura aparece em parede, escada ou dentro do cofre do guardião.
- Pelo menos um predador pode caçar e batalhar, e ao menos um animal passivo pode fugir, descansar e ser capturado.
- Capturas e combates alteram apenas a fauna daquele corpo. Voltar à superfície preserva ambas as populações.
- Save/load preserva fauna restante e captura concluída sem duplicar nem restaurar criaturas removidas; migração v62 inicializa o subsolo uma única vez.
- Testes locais e Actions passam; Android, Web e Windows exportam; Pages publica e a página do jogo abre sem erros de navegador.

## Registro de execução

- [x] Implementar população determinística separada por corpo e contexto de simulação para cavernas.
- [x] Ligar desenho, ataque, batalha, captura e resumo da expedição ao estado cavernícola.
- [x] Persistir fauna restante por corpo em save v63; save v62 sem fauna inicializa o subsolo uma vez.
- [x] Passar 64 verificações locais no Godot 4.7.2, incluindo posicionamento, captura, batalha, round-trip v63 e migração v62.
- [x] Actions `50821471021` passou o smoke test, as 64 verificações e exports Android/Web/Windows; Pages publicou o portal.
- [x] `/`, `/wiki/` e `/jogo/` responderam HTTP 200. O jogo Web desenhou um canvas visível em 1280×720 sem erros JavaScript.
