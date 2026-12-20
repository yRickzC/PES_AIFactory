# Update 0.96 — Armas equipadas no PvP

## Origem

O usuário pediu combate PvP e armas com habilidades próprias. O 0.88 tornou ataque e esquiva autoritativos; o 0.95 acrescentou o martelo e seu golpe distinto no jogo solo. Falta fazer o PvP respeitar a arma selecionada sem confiar em dano enviado pelo cliente.

O usuário também esclareceu que as referências visuais inspiram a experiência, sem exigir cópia literal: a fabricação pode ser uma lista, a mochila precisa aceitar arrastar/soltar e o jogador deve equipar armaduras e acessórios. A página publicada já mostra a lista, a mochila 9×3 e seis espaços de equipamento dos Updates 0.92/0.94; este pacote os preserva e retesta.

## Objetivo

Usar espada e martelo equipados em sessões PvP com ataques e habilidades distintos, mantendo o anfitrião como autoridade para alcance, dano, recarga e estado do combate.

## Escopo fechado

- Sincronizar a arma ativa do hotbar como um ID do catálogo; o cliente nunca envia dano, alcance ou recarga confiáveis. O anfitrião deriva esses valores.
- Manter o ataque rápido e frontal da espada e o ataque mais lento/curto do martelo no combate de sala.
- Levar a habilidade da arma ativa para PvP: habilidade frontal da espada e impacto circular do martelo, com recarga, alcance e efeito autoritativos.
- Permitir ataque e habilidade por controles desktop/mobile já existentes. Mostrar feedback de acerto, esquiva, recarga e arma selecionada.
- Preservar vida, esquiva, invulnerabilidade, derrota, saída/reentrada da sala, combate solo e save v58.
- Preservar a fabricação em lista, a mochila arrastável e os slots de cabeça, peito, pernas e três acessórios; não copiar literalmente a composição de telas dos jogos de referência.

## Tarefas

### Documentação

- Publicar este plano antes do código.
- Definir os campos de protocolo permitidos e os valores derivados apenas pelo anfitrião.

### Produção

- Integrar o catálogo e as regras de combate das armas com o protocolo de PvP.
- Fazer o anfitrião validar o ID conhecido da arma, tipo de ação, orientação, alcance, recarga e estado do alvo.
- Rejeitar arma ou habilidade desconhecida, repetição fora da recarga e valores adulterados pelo cliente. Neste PvP direto, o inventário remoto não é compartilhado nem autenticado; validar o ID não prova propriedade no save do outro jogador.
- Reutilizar feedback pixel art existente e manter scripts abaixo de 400 linhas.

### Verificação e entrega

- Em dois processos Godot reais, testar duelo com espada e com martelo: ataques básicos, habilidades, alcance, dano, empurrão, esquiva e recarga.
- Confirmar que só o anfitrião altera vida e que tentativas de forjar arma/dano são rejeitadas.
- Testar os controles desktop e mobile, derrota e retorno da sala sem perda de estado.
- Regressar inventário arrastável, lista de receitas e seis slots de equipamento em desktop e mobile.
- Rodar a suíte completa, Graphify, exports Android/Web/Windows e Pages; manter explícita a limitação HTTPS se não houver host WSS validado.

## Fora deste pacote

- Adicionar novas armas, dano elementar ou progressão de equipamento.
- Hospedar um servidor público WSS ou afirmar que Pages sozinho suporta PvP online.
- Autenticar inventário remoto ou impedir que um par local escolha um ID de arma permitido que não possua no próprio save.
- Alterar os layouts já estáveis de mochila, receitas e equipamento além do necessário para controles e feedback de combate.

## Critérios de saída

- Espada e martelo causam resultados distintos no PvP com regras calculadas pelo anfitrião.
- Cada arma tem ataque e habilidade utilizáveis, legíveis e limitados por alcance/recarga.
- Manipulação de valores pelo cliente não altera o resultado autoritativo.
- Inventário, equipamento, lista de receitas, sessão PvP e demais controles passam regressão.
- Suíte, exports e Pages passam; teste de rede real documenta o ambiente usado.

## Estado

Estável em `master` no código `019dce5`. A suíte completa local passou; Actions `50585111652` passou gameplay smoke, exports Android/Web/Windows e deploy Pages. O duelo em dois processos Godot cobriu espada, martelo, habilidades, alcance, dano, esquiva, validação e retorno à sala. A página publicada abriu com HTTP 200 em desktop 1280×720 e mobile 390×844, com canvas e sem erros JavaScript; a fabricação continuou em lista e a mochila mostrou drag-and-drop, 9×3, três slots de armadura e três de acessório.
