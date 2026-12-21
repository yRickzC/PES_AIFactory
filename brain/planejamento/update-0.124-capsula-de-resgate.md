# Update 0.124 — Cápsula de resgate e primeira expedição

## Origem

O 0.114 abre o espaço para a rota de aventura: vencer o Guardião dá uma nave pronta. Essa nave tem computador, casco, um motor e um tanque. Ela pode viajar, mas não tem scanner nem cápsula; a rota não consegue levantar nem visitar uma superfície. O jogador ainda precisa construir outra nave pela fábrica, embora a ideia permita chegar ao espaço pela aventura.

## Objetivo

Levar a rota do Guardião até uma primeira expedição de superfície e de volta, usando a nave recuperada, o mapa orbital e combustível finito.

## Escopo

1. Revisar a nave de resgate com computador, casco, três motores, dois tanques, scanner orbital e cápsula. A composição usa peças existentes, soma massa 31 e empuxo 36 e comporta oito unidades de combustível.
2. Entregar cinco unidades na recuperação da nave. Uma viagem entre o planeta inicial e a Lua, um levantamento, a descida e a subida deixam combustível reservado para a volta ao planeta inicial.
3. Migrar o projeto exato da antiga nave de resgate de saves v60. Preservar combustível restante, posição orbital, visitas e outros dados. Não alterar projetos industriais ou naves diferentes.
4. Pela interface de rotas, viajar à Lua, fazer o levantamento com o scanner, descer pela cápsula, extrair um depósito, voltar à nave e retornar ao planeta inicial.
5. Preservar o mundo e a camada em que o jogador estava ao embarcar, inclusive quando a nave é recuperada numa caverna. Save/load preserva expedição e nave.
6. Revisar os mesmos controles de mapa no desktop e no touch; manter botões de retorno e ações visíveis.
7. Corrigir qualquer lacuna encontrada, manter os arquivos em até 400 linhas e publicar Android/Web/Windows e Pages.

## Decisões

- A recompensa reaproveita módulos e regras de massa, empuxo, combustível e scanner que já existem.
- A migração só reconhece a geometria exata da antiga nave de resgate; não troca naves customizadas.
- A nave continua em órbita. A cápsula faz a expedição de superfície e retorna à nave.
- A versão mantém a partida offline e não adiciona multiplayer, imagem gerada ou áudio novo.

## Verificação e entrega

- [ ] Regressão da recompensa nova e migração da nave de resgate v60.
- [ ] Fluxo de rota, levantamento, descida, mineração, subida e retorno usando as ações da interface.
- [ ] Save/load da posição da nave, combustível, corpo visitado e estado da expedição.
- [ ] Passar a suíte local e o workflow com smoke, Android, Web, Windows e Pages.
- [ ] Revisar a interface publicada em desktop e nos três tamanhos touch.

## Critério para passar

Depois de vencer o Guardião, o jogador consegue usar a nave recuperada para chegar à Lua, levantar dados, fazer uma expedição de cápsula e voltar sem exceder combustível ou perder estado. Saves existentes preservam projetos que não sejam a antiga nave de resgate.
