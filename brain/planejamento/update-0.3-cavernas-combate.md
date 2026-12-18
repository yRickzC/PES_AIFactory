# Update 0.3 — Cavernas, combate e guardião

**Tipo:** primeira fatia jogável de aventura e combate.
**Origem:** visão do usuário para cavernas, dungeons, armas e chefes; limites de escopo e números iniciais são propostas do assistente.
**Pré-requisito:** Update 0.2 estável; publicar este documento antes do código.

## Objetivo

Criar uma rota de progressão que funcione sem depender da fábrica: entrar na caverna, encontrar uma sala procedural de dungeon, vencer um guardião legível e voltar com uma melhoria útil para a arma.

## Loop do jogador

Explorar a caverna → localizar uma passagem → entrar na sala do guardião → ler o aviso do ataque → atacar e esquivar → vencer → melhorar a habilidade da arma → voltar à superfície.

## Geração da caverna e dungeon

- Manter a caverna ligada à mesma seed e às jazidas compartilhadas com a superfície.
- Escolher uma sala de uma pequena biblioteca de layouts autorais e variar forma, dimensões e deslocamento do corredor pela seed. A sala é um módulo; sua posição, ligação e configuração são geradas.
- Dar à dungeon um identificador estável derivado da seed. Carregar o mesmo mundo não pode mover a sala, duplicar o guardião ou reaparecer sua recompensa.
- Usar uma única sala e um guardião neste pacote. A estrutura deve aceitar outras salas e dungeons mais tarde, sem prometer geração infinita agora.
- A área da dungeon não pode ser removida enquanto o guardião estiver vivo; derrotá-lo abre a saída e libera a recompensa.

## Combate

- Visão top-down em tempo real, sem trocar para combate por turnos.
- O jogador começa com uma lâmina de campo: `Espaço` ou clique esquerdo faz um golpe curto na direção do olhar; `Shift` esquiva com uma janela breve de invulnerabilidade e recarga; `X` usa uma habilidade de arma com recarga maior.
- O HUD mostra vida do jogador, vida do guardião, recargas e controles. A esquiva não consome item.
- O Guardião de Veio tem 8 pontos de vida; o jogador começa com 6. Golpes têm distância e direção limitadas para evitar ataques globais.
- O guardião alterna entre telegráfico, ataque e recuperação. Dois padrões são suficientes: investida em linha reta e impacto em área com aviso visual. Abaixo da metade da vida ele encurta as pausas, sem mudar as regras do golpe.
- Se a vida do jogador zerar, ele volta à entrada da caverna com vida cheia. Itens, fábrica e dano já causado ao chefe permanecem; não há perda de inventário nesta prova.
- Adaptação mínima: após duas esquivas perfeitas, o guardião encurta uma vez o aviso do golpe seguinte (mantendo uma janela visível de reação) e informa isso na interface. Não tenta invalidar uma estratégia válida.

## Recompensa e progressão

- Vencer o guardião entrega um Núcleo de Veio, usado imediatamente para melhorar a habilidade da lâmina. O núcleo não fica como item sem função no inventário.
- A habilidade melhorada tem efeito observável e persiste no save. O jogador pode usá-la em novos inimigos nas próximas versões.
- O equipamento não terá raridades ou dezenas de atributos ainda; esta versão prova um ataque básico, uma esquiva e uma melhoria concreta.

## Persistência e compatibilidade

- Avançar o save para versão 3 e manter inventário, depósitos, máquinas, seed e camada dos saves 0.1/0.2.
- Adicionar vida do jogador, vida/derrota do guardião e nível da habilidade. Posições da sala vêm da seed; estado de conclusão vem do save.
- Ao migrar um save antigo, iniciar a sala e o guardião como conteúdo novo, preservar toda a fábrica e oferecer vida cheia.
- Salvar após a vitória e carregar não pode duplicar a recompensa nem reabrir o encontro.

## Interface e recursos

- Desenhar sala, guardião, avisos, golpes e indicadores com primitivas do Godot e cores distintas.
- Não gerar nem adicionar arquivos de imagem ou áudio externos.
- Mensagens devem explicar esquiva em recarga, ataque fora de alcance, derrota do chefe e saída desbloqueada.

## Critérios de saída

1. Duas cargas do mesmo save geram a mesma sala e preservam jazidas sincronizadas.
2. A sala é alcançável a partir da entrada subterrânea e bloqueia sua saída até a derrota.
3. Ataque do jogador respeita alcance, direção e recarga.
4. A esquiva evita um golpe telegrafado quando usada no tempo certo; um jogador parado pode receber dano.
5. Os dois padrões do guardião são legíveis e podem ser vencidos sem dano inevitável.
6. Após duas esquivas perfeitas, o guardião encurta um aviso uma única vez, com feedback e tempo ainda reagível.
7. Derrotar o guardião uma única vez melhora a habilidade e desbloqueia a saída.
8. Morte, save e load preservam o estado essencial sem apagar itens ou máquinas.
9. Saves 0.1 e 0.2 carregam com vida cheia e a nova dungeon disponível.
10. Smoke test cobre geração, combate, adaptação, recompensa única, save/migração e o workflow Android/Web/Windows/Pages.

## Resultado estável

- Implementação entregue em `3b94e653997b5ae96da9a017424e8b2c35fd161b`; planejamento documental publicado antes do código em `68137d0`.
- O smoke test local confirmou layout reproduzível, combate, padrões do guardião, esquiva, recompensa, save/load e migrações 0.1/0.2.
- Actions run [#19](https://github.com/yRickzC/PES_AIFactory/actions/runs/50267966588) passou no smoke test, exports Android/Web/Windows, uploads de artefatos e deploy Pages.
- A dungeon usa poucas salas modulares determinísticas e desenho simples. Variedade extensa, chefes múltiplos e arte final permanecem trabalho futuro.
- Próximo pacote: [`update-0.4-vida-selvagem.md`](update-0.4-vida-selvagem.md), com criaturas ambientais, captura e combate entre criaturas.

## Fora do escopo

Sem captura de criaturas, espécies procedurais, aldeias, NPCs, cidades, multiplayer/PvP, modo história, sistema amplo de armadura/acessórios, outras dungeons ou geração de áudio/imagem. A próxima versão de fauna recebe entidades e catálogo próprios.
