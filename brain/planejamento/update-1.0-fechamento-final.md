# Versão 1.0 — fechamento final do escopo offline

## Decisão

0.138 foi a última prévia. A próxima publicação fecha a 1.0; não haverá pacote 0.139. A 1.0 reúne os sistemas jogáveis do escopo original num protótipo offline e single-player, sem declarar que todas as combinações de um mundo procedural foram percorridas.

## Evidência da implementação

- A suíte acumulada agora executa 69 verificações de geração, fábrica, clima, combate, fauna, NPCs, cidades, naves, eventos, saves e migrações.
- A rota industrial e a rota de aventura têm progressões integradas; o catálogo de 118 elementos tem fontes, produtos e consumidores reais.
- A interface Web anterior foi revisada em desktop e toque, incluindo mochila, configurações, controles e F3. O fechamento muda o F3 para a versão configurada no projeto.
- A matriz aponta as regressões de cada área e tira sessões PvP entre pessoas do escopo. Os eventos e entidades continuam offline.

## Alterações da 1.0

1. Declarar `application/config/version` como `1.0` e exibir esse valor no painel F3.
2. Adicionar regressão para metadata, F3 inicialmente fechado e abertura desktop com versão correta.
3. Fechar a matriz de cobertura com as regressões acumuladas e os limites verificáveis do protótipo.
4. Atualizar a wiki HTML para descrever 1.0 e ligar cada área à sua regressão.
5. Publicar Android, Web, Windows, wiki e jogo Web pelo workflow; conferir Pages e a interface publicada.

## Fora do escopo

- Multiplayer, PvP entre pessoas, lobbies ou WSS. Humanoides são NPCs ou adversários do jogo.
- Campanha narrativa obrigatória. A progressão vem de sistemas e eventos.
- Teste exaustivo de todas as combinações possíveis de geração procedural.

## Validação local

- [x] `godot --headless --path . --script tests/verify_game.gd` — 69 verificações passaram em Godot 4.7.2.
- [x] Scripts abaixo de 400 linhas; `game_module_18.gd` tem 389 linhas.
- [x] `graphify update .` — grafo atualizado com 1.810 nós.
- [x] Revisar a matriz e sincronizar a wiki local.
- [ ] Passar workflow de exports e deploy no GitHub Actions.
- [ ] Conferir `/`, `/wiki/` e `/jogo/` e revisar o jogo publicado em desktop e toque.

## Critério de encerramento

O release só fica marcado como estável depois do Actions verde para smoke, Android, Web, Windows e Pages, com as três rotas públicas respondendo e a revisão visual publicada sem cortes ou erros de JavaScript.
