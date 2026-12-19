# Update 0.88 — Combate e retorno da sala PvP

## Objetivo

Transformar a sessão direta do 0.87 em um duelo jogável de duas pessoas, preservando o combate em tempo real e mantendo o anfitrião como autoridade sobre acertos, vida e reentrada.

## Decisões

- A partida é temporária; derrota ou desconexão não grava vida, posição ou identidade de rede no save local.
- O anfitrião calcula o resultado do ataque a partir da posição, direção, recarga e janela de esquiva recebidas. O cliente envia intenção; nunca decide o próprio dano ou a vida do oponente.
- Usar a lâmina curta já existente: alcance limitado e direção do olhar; a esquiva conserva a janela e a recarga da campanha. A vida PvP é independente da vida de criaturas e do guardião.
- Ao zerar a vida, o jogador volta a uma posição segura do mesmo corpo, recupera vida e não perde itens.
- Se o convidado cair, o anfitrião conserva a sala por 30 segundos. A mesma instância pode conectar de novo e recuperar estado temporário; depois do prazo a sala volta à espera de outro jogador.
- A compatibilidade Web em HTTPS só conta quando uma sessão WSS real completa o duelo. Não fornecer matchmaking, contas ou relay hospedado neste pacote.

## Escopo

1. Criar vida e recargas separadas por jogador, com snapshots autoritativos do anfitrião.
2. Levar o ataque curto e a esquiva às entradas de teclado, mouse e toque; validar alcance, orientação, recarga e invulnerabilidade no servidor.
3. Mostrar vida dos dois jogadores e feedback claro de golpe, esquiva, derrota e retorno.
4. Manter o anfitrião disponível após a desconexão; reentrar pelo mesmo IP/porta durante a janela de 30 segundos e recuperar posição e vida da sessão.
5. Encerrar o estado temporário quando a sala for fechada ou o tempo de retorno acabar, sem alterar arquivos de save.
6. Manter cada arquivo GDScript abaixo de 400 linhas e separar protocolo, combate e apresentação.

## Verificação e critérios de saída

- Testar dois processos Godot reais: ataque frontal no alcance acerta; golpe fora do alcance ou virado para longe não acerta; esquiva protege durante a janela e respeita a recarga.
- Verificar que somente o anfitrião altera vida, que ambos recebem o mesmo resultado e que derrotar um jogador o reposiciona sem apagar inventário.
- Desconectar o convidado, confirmar que o anfitrião permanece aberto, reconectar a mesma instância antes de 30 segundos e restaurar estado; verificar expiração após o prazo.
- Confirmar que sair/fechar não grava dados remotos e que o modo solo e o combate existente continuam sem alterações.
- Passar suíte de gameplay, importação, smoke, exports Android/Web/Windows e Pages. Anotar quais plataformas completaram uma sessão de rede real; build verde sozinho não é teste de PvP.
- Testar Web publicado em HTTPS somente por uma sala WSS confiável. Se esse host não estiver disponível, manter o aviso visível e registrar o bloqueio, sem afirmar que Pages conecta em `ws://`.

## Fora deste pacote

- Matchmaking, contas, servidor pago ou relay público.
- Fábrica, inventário, cidade e progresso persistentes compartilhados entre jogadores.
- Mais de duas pessoas por sessão.

## Registro de execução

- **Código:** commit `7a78a81` em `master`; sem mudança no save, que continua em v53.
- **Verificação local:** importação Godot, suíte completa e teste de dois processos passaram. O teste cobre limite de alcance, direção, habilidade, esquiva, dano autoritativo, contra-ataque, reconexão com vida/inventário preservados, derrota/retorno e expiração do estado.
- **Actions:** run #185 (`50555822544`) verde em gameplay smoke, exports Android/Web/Windows, uploads e Pages; Update 0.88 estável.
- **Limite observado:** a sessão de rede real foi loopback nativo. O build Web HTTPS passou, mas PvP Web ainda não foi validado porque Pages não fornece um host WSS confiável.
