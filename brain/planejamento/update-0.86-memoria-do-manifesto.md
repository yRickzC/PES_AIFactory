# Update 0.86 — Memória do manifesto

## Objetivo

Adicionar um minijogo curto ao entreposto orbital que transforme uma observação real de cargueiro em uma pista útil para exploração e interceptação. O pacote também dá ao jogador um motivo lúdico para retornar à órbita do estaleiro.

## Contexto e lacunas confirmados

- O entreposto atual fica em `dry_orbit` e já mostra comércio, abastecimento e uma rota de combustível.
- O sistema de eventos já registra `cargo_sighting` quando um cargueiro real passa carregado pela órbita atual; o registro tem manifesto, histórico e identidade da remessa.
- A janela do entreposto ainda não tem bar, jogo ou interação social. Não foi encontrada implementação de minijogo.
- A regra do usuário pede que eventos tenham causa, origem, destino e consequência coerentes. O minijogo não pode inventar um cargueiro ou uma carga que não existe.

## Decisão de design

O minijogo se chama **Memória do Manifesto**. O jogador combina quatro pares em oito cartas, usando símbolos e nomes curtos dos itens, sem imagens ou áudio novos. O tabuleiro é criado deterministicamente a partir da identificação de uma remessa `cargo_sighting` ativa na órbita `dry_orbit`.

Ao concluir, o jogador recebe um rumor com a rota e a carga que constam no evento real, o registro entra no computador da nave para consulta e o inventário recebe uma unidade de combustível refinado. A vitória só pode pagar uma vez por remessa; o tabuleiro e a recompensa ficam salvos junto ao estado do evento. Se não houver cargueiro carregado na órbita, a interface explica que a mesa está aguardando sinais.

## Escopo

- Abrir a mesa da cantina pela janela do entreposto em desktop e touch.
- Mostrar oito cartas, impedir escolher duas cartas ao mesmo tempo, preservar pares encontrados e contar tentativas.
- Gerar as cartas de maneira determinística usando o `shipment_id` do cargueiro real; não criar encontros, itens de carga ou destinos falsos.
- Ao vencer, registrar rumor verificável com origem, destino e manifesto reais, adicionar a rota ao histórico de inspeção e conceder `refined_fuel` uma única vez por remessa.
- Preservar a partida e o prêmio através de save/load; elevar o save para v53 e aceitar saves v52 sem uma partida ativa.
- Usar os estilos, cores e controles de botão já existentes no entreposto; manter o comércio e o abastecimento atuais intactos.
- Manter scripts novos/alterados abaixo de 400 linhas e não gerar áudio nem imagens.

## Tarefas

1. Criar uma ideia separada para o minijogo, com regras, recompensa e riscos registrados.
2. Estender o estado de eventos/outpost com uma partida vinculada ao `shipment_id`, usando somente `cargo_sighting` válido em `dry_orbit`.
3. Implementar a memória de quatro pares, seleção de cartas, bloqueio durante a virada e conclusão sem recompensas duplicadas.
4. Integrar rumor e inspeção ao registro real do cargueiro; a pista deve continuar legível mesmo se a janela orbital do evento terminar após o início da partida.
5. Adicionar uma janela de cantina que funcione com mouse, teclado e toque, com estado vazio quando não houver remessa válida.
6. Salvar e migrar v52→v53, preservando uma partida em andamento, cartas encontradas e prêmio já recebido.
7. Testar remessa ausente, partida determinística, combinações, derrota/retomada, vitória, histórico, prêmio único e migração; rodar a suíte completa e o workflow Android/Web/Windows/Pages.

## Verificação e critérios de saída

- O minijogo só começa com cargueiro carregado e evento real na órbita correta.
- O mesmo `shipment_id` sempre produz o mesmo tabuleiro; remessas diferentes podem gerar tabuleiros diferentes.
- Uma carta não pode ser contada duas vezes no mesmo turno; pares corretos permanecem abertos e pares errados retornam ao estado fechado.
- A vitória revela dados presentes no manifesto/histórico do evento, grava o rumor e dá exatamente uma unidade de combustível refinado.
- Não é possível recomeçar o mesmo evento para repetir a recompensa; salvar e carregar não reinicia o tabuleiro.
- Falta de evento, fechamento da interface e falha no minijogo não alteram inventário, créditos, combustível ou rotas.
- A janela preserva legibilidade e controle em Android, Web e Windows; a suíte e o deploy passam no Actions.

## Fora deste pacote

Adicionar outras mesas ou jogos, criar uma economia de apostas, trazer serviço online, mudar rotas de cargueiros ou começar o PvP fica fora do 0.86. O próximo pacote segue reservado ao PvP jogável; se a implementação revelar um requisito ausente, ele recebe outro 0.x antes da 1.0.

## Registro de execução

Estável em `master`. Código `21d9616` (save v53); plano documental `9cb5b9d`. A suíte completa local passou e Actions run #181 passou gameplay smoke, APK Android, export Web, Windows e deploy Pages. O estado do minijogo e a recompensa única por remessa são persistidos; saves v52 migram para v53.
