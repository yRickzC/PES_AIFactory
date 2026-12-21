# Update 0.128 — Veios sincronizados em múltiplos corpos

## Origem

O 0.84 ligou os depósitos da superfície aos pilares das cavernas; o 0.127 provou uma rota de mineração lunar dentro da partida industrial completa. A matriz ainda só tem auditoria detalhada de um corpo. Os seis destinos de superfície suportados precisam conservar geologia própria e veios ligados entre camadas sem compartilhar estoque entre planetas.

## Objetivo

Provar que lua, mundo árido e mundo gelado, nas duas galáxias atualmente exploráveis, geram superfícies e cavernas determinísticas, mantêm a quantidade de cada veio sincronizada e persistem o estado por corpo após salvar e carregar.

## Escopo

1. Cobrir `moon_orbit`, `dry_orbit`, `ice_orbit`, `g2_moon_orbit`, `g2_dry_orbit` e `g2_ice_orbit` com a geração procedural existente.
2. Confirmar que cada depósito subterrâneo aponta para um veio da superfície do mesmo corpo, com minério e quantidade iguais, e que os IDs dos veios distinguem corpos diferentes.
3. Minerar um veio na caverna e confirmar a atualização da superfície; testar também a direção superfície → caverna. Corpos distintos com o mesmo minério mantêm reservas independentes.
4. Salvar e carregar o progresso de pelo menos dois corpos, reconstruir as ligações derivadas e confirmar que o veio esgotado não reaparece nem altera o outro corpo.
5. Adicionar a verificação 59 em arquivo de teste separado, mantendo cada GDScript com menos de 400 linhas. Corrigir qualquer falha encontrada sem acrescentar itens sem consumidor.
6. Rodar as verificações locais, atualizar Graphify, exportar Android/Web/Windows e publicar Pages; conferir a página Web ao final do pacote.

## Verificação e entrega

- [x] A mesma seed e corpo reproduzem terreno, depósitos e links.
- [x] Os seis corpos têm links de caverna válidos e reservas isoladas.
- [x] Mineração alternada entre caverna e superfície atualiza os dois lados do veio.
- [x] Save/load dos seis corpos preserva as reservas independentes; a rota retorna à nave.
- [x] 59 verificações locais passaram; Actions #319 (`50779383523`) passou smoke, Android, Web, Windows e Pages após o push `ad7bbb5`.
- [x] Portal, wiki, progresso, escopo 1.0 e jogo Web responderam em 200 nos tamanhos 1280×720, 390×844 e 480×320; sem erros JavaScript e com o canvas presente.

## Critério para passar

Os seis corpos exploráveis passam a regressão de geração, ligação, mineração e persistência. A 1.0 continua aberta para os demais gaps da matriz.
