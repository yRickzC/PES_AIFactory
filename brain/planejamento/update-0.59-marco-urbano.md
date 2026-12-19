# Update 0.59 — Marco urbano

## Origem

O usuário pediu liberdade para construir cidades, com moradias, produção e defesas. A implementação atual permite muralhas e uma torre apenas dentro do raio do vilarejo procedural. Este pacote cria a primeira expansão espacial da construção do jogador sem tentar simular uma cidade inteira de uma vez.

## Objetivo

Permitir abrir um novo distrito de construção em terreno seguro e construir ali as estruturas defensivas já existentes.

## Escopo fechado

- Adicionar o marco urbano à lista de construções da cidade, com custo de 8 madeiras, 6 pedras e 2 placas de ferro.
- Permitir construí-lo na superfície, em terreno livre, seguro e dentro do alcance local de construção do jogador.
- Exigir que o novo marco fique fora do raio do vilarejo e de outros marcos; cada marco abre um raio de 10 tiles para construções da cidade.
- Permitir colocar muralhas e torres nos distritos abertos, preservando os limites, custos e regras atuais dessas estruturas.
- Mostrar o marco de forma reconhecível em pixel art vetorial simples; expor seleção no desktop e na hotbar touch.
- Salvar o marco no `city_buildings` existente. Não acrescentar campos nem mudar a versão v43, pois o save já registra posição e tipo das construções urbanas.
- Manter a integridade/defesa atuais globais; este pacote não cria moradores, comércio ou ataques independentes por distrito.
- Manter os arquivos de script/teste abaixo de 400 linhas.

## Fora do escopo

- Gerar ou recrutar moradores para distritos, criar casas funcionais, portos, ferreiros ou mercados locais.
- Reputação por cidade, conquista, coerção, autonomia local, raids independentes ou PvP.
- Mudanças em economia, defesa global, materiais, clima, save v43 ou geração procedural.

## Verificação e entrega

- Verificar seleção do marco em desktop e touch, custo, alcance do jogador, terreno seguro e recusa de locais ocupados ou dentro de distrito existente.
- Verificar que cada marco libera construção de muralha/torre até 10 tiles e não altera o raio em áreas sem marco.
- Verificar construção serializada e recarregada em save v43, preservando vilarejo, NPCs, muralhas, torre e fábrica; confirmar que não surge campo de migração novo.
- Rodar importação Godot, suíte completa de gameplay e `graphify update .`.
- Fazer o primeiro push documental em `master`; depois da implementação e das verificações, fazer o segundo push e aguardar gameplay, Android/Web/Windows e Pages verdes.

## Critérios de saída

- O jogador pode construir um marco fora da vila e usar o novo distrito para ampliar sua cidade com as defesas atuais.
- Um marco não pode ser colocado em local inseguro, ocupado ou dentro de um distrito existente.
- Saves v43 conservam posição e tipo dos marcos ao salvar/carregar sem migração.
- Gameplay, Android, Web, Windows e Pages passam no Actions.

## Registro de execução

- **Estado inicial:** Update 0.58 estável; documentação `72d2a83`/Actions #133 e código `cab28c7`/Actions #134 verdes.
- **Push documental:** `f2034df`; Actions #135 passou em gameplay, exports Android/Web/Windows e Pages.
- **Verificação local:** passou em `godot --headless --editor --path . --quit` e na suíte completa `godot --headless --path . --script tests/verify_game.gd`.
- **Push de código:** `a32891b`.
- **Actions:** run #136 passou em gameplay, exports Android/Web/Windows e Pages.
- **Resultado:** estável; o marco abre distritos de 10 tiles e o save v43 preserva marcos e defesas sem migração.
