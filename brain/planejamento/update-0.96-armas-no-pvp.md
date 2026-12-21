# Registro histórico 0.96 — Armas em salas de rede

## Correção de escopo

O jogo desejado é offline e single-player. Quando o usuário disse “PvP”, ele se referia a entidades que parecem jogadores: NPCs ou adversários controlados pelo próprio jogo. Não existe requisito de jogador remoto, duelo entre pessoas, sala, matchmaking ou serviço de rede.

## Entrega publicada por engano de interpretação

O 0.96 conectou espada e martelo à sala entre duas instâncias, com ataques e habilidades validados pelo anfitrião. Isso foi publicado no código `019dce5`; Actions `50585111652` passou testes, exports Android/Web/Windows e Pages. O código e a evidência ficam registrados para histórico, mas essa implementação de rede não faz parte do produto desejado, não é trabalho futuro e não bloqueia a 1.0.

## O que continua no jogo offline

Espada, martelo, alcance, dano, esquiva, recarga e habilidades são mecânicas do jogador contra fauna, NPCs hostis, guardiões e outros adversários simulados localmente. Novos encontros devem usar esses alvos controlados pelo jogo, sem acrescentar infraestrutura de sessão entre pessoas.
