# Roadmap de versões

O registro detalhado está dividido para manter cada arquivo fácil de revisar.

- [Updates 0.1–0.29](roteiro-de-versoes-0.1-a-0.29.md)
- [Updates 0.30–0.63](roteiro-de-versoes-0.30-a-0.63.md)
- [Updates 0.70–1.0](roteiro-de-versoes-0.70-a-1.0.md)
- [Matriz de cobertura para 1.0](matriz-de-cobertura-1.0.md)

## Estado atual

O 0.134 está estável: 64 verificações locais e Actions `50821471021` passaram; Android/Web/Windows foram exportados e Pages publicado. `/`, `/wiki/` e `/jogo/` responderam HTTP 200; o canvas do jogo ficou visível em 1280×720 sem erros JavaScript. A faixa de caverna agora tem fauna determinística, captura, batalha e save v63 com migração v62. O 0.135 está estável com 65 verificações e Actions #337: fábricas continuam ativas em corpos remotos, o estoque fica por planeta e é recolhido no depósito; saves agora usam v64.

O 0.136 conecta a fuga e sabotagem de um residente coagido ao diário persistente de eventos, sem duplicar a consequência que o jogo já aplica. As 66 verificações e Actions #339 passaram; Android, Web, Windows e Pages foram publicados.

O 0.137 está estável: 67 verificações e Actions #341 passaram; Android, Web, Windows e Pages foram publicados. A tabela mostra a rota industrial dos 118 elementos até casco, combustível, gerador ou scanner.

O 0.138 registra no porão da nave a origem de cada lote e onde foi entregue ou processado em órbita. As 68 verificações locais e Actions #343 passaram; Android, Web, Windows e Pages foram publicados.

A versão 1.0 fecha o escopo offline: a metadata do projeto e o F3 exibem `1.0`, a matriz aponta regressões por sistema e as 69 verificações locais passaram. Actions #345, commit `93bad19`, passou smoke, Android/Web/Windows e Pages; as três rotas públicas responderam HTTP 200 e o jogo abriu em desktop e touch. Não abrir 0.139.

A 1.0 só será declarada quando todos os requisitos offline do usuário tiverem evidência de código, situação jogável, regressão e publicação. A partida permanece single-player; entidades com aparência de jogador são NPCs e adversários do mundo. As sessões/PvP entre jogadores registradas em versões antigas são histórico técnico, fora do produto.
