# Update 0.87 — Sessão PvP direta

## Objetivo

Entregar a primeira fatia reproduzível do PvP pedido pelo usuário: duas pessoas entram na mesma sessão, veem o outro jogador e compartilham o estado básico sem depender de matchmaking ou serviço pago.

## Contexto e decisões

- O GDD define PvP como pilar, mas deixa formato, quantidade de jogadores, transporte e servidor em aberto. Este pacote fixa provisoriamente duas pessoas por sessão.
- Usar um anfitrião autoritativo e conexão direta por endereço/porta na rede local. O anfitrião valida a sala e mantém a seed e o corpo ativos; o convidado recebe esse contexto no handshake.
- A sessão é temporária e isolada do save individual: não salvar estado de conexão, identidade remota ou inventário do convidado no mundo do anfitrião.
- Escolher o transporte depois de validar a compatibilidade real do Godot 4.4.1 com Windows, Android e Web. Não declarar suporte de Web em HTTPS se o navegador bloquear o transporte; a publicação Pages está em HTTPS e não fornece um servidor de retransmissão.
- Sem matchmaking, conta, leaderboard, servidor pago ou sincronização de fábrica/NPCs neste pacote.

## Escopo

1. Acrescentar opções claras para hospedar, conectar por endereço/porta e sair, utilizáveis por mouse e toque.
2. Negociar versão de protocolo, identificador de sala, seed e corpo no início; rejeitar cliente incompatível ou terceira conexão sem alterar o save local.
3. Criar e remover a presença visual do jogador remoto; replicar posição, direção e estado básico com o anfitrião como autoridade.
4. Preservar o modo solo quando nenhum peer estiver conectado e limpar corretamente a sala quando o anfitrião encerrar.
5. Manter todos os scripts GDScript em até 400 linhas; dividir o transporte, a sincronização e a interface em módulos pequenos.

## Verificação e critérios de saída

- Rodar uma prova automatizada com dois peers reais em processos separados: conexão, handshake, seed/corpo, movimento remoto, rejeição de protocolo incompatível e saída limpa.
- Verificar que host e convidado não gravam estado remoto no save do outro e que o modo solo permanece funcional.
- Passar a suíte de gameplay, importação Godot, smoke e exports Android, Web e Windows; confirmar deploy Pages.
- Registrar separadamente quais plataformas realmente completaram a conexão. Exportar um alvo não conta como evidência de que o transporte funciona nele.
- Só marcar estável quando as duas instâncias forem observadas trocando estado; se uma plataforma não suportar a conexão direta, anotar o limite e não prometer esse modo nela.

## Fora deste pacote

- Dano entre jogadores, validação de ataque/esquiva, morte e retorno à sessão — 0.88.
- Hospedagem pública, matchmaking e relay central.
- Progresso persistente compartilhado, comércio entre jogadores ou fábrica cooperativa.

## Registro de execução

Estável em `master`. Código `1370f72`, sem migração de save. A suíte completa local passou e `godot --headless --path . --script res://tests/verify_pvp_pair.gd` conectou dois processos Godot, sincronizou posição e rejeitou uma seed diferente. Actions run #183 (`50552091653`) passou smoke, APK Android, Web, Windows e Pages. A prova de rede executada foi loopback nativo; os exports foram compilados, mas a conexão PvP ainda não foi observada em aparelho Android, Windows executado ou página HTTPS. A tela Web explica que uma origem HTTPS precisa de host WSS.
