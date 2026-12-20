# Update 0.103 — Painéis contextuais legíveis

## Origem

O usuário pediu janelas claras para NPCs e interações, com menos texto e mais ícones. A revisão 0.102 cobriu o HUD, as ações touch e a barra de construção; agora o percurso passa pelos painéis de morador, banca e diário de eventos. Esses painéis já existem e preservam as ações, mas ainda usam botões quase só com texto e não tiveram o fluxo compacto inspecionado.

## Objetivo

Fazer o jogador reconhecer as ações de NPC, mercado e eventos com ícones e rótulos curtos, mantendo descrições completas para estados e custos.

## Escopo

- Criar ou reutilizar ícones pixel art 16×16 para conversar, comércio, trabalho, tripulação, coerção, inspeção, combate e fechar.
- Adicionar ícone aos botões contextuais de NPC, banca e eventos; manter rótulos concisos, tooltips explicativos e as razões de botões desativados.
- Distinguir compra/venda e ações de inspecionar/abordar no painel de eventos com o mesmo vocabulário visual.
- Preservar a hierarquia dos painéis: identidade e fala do morador, oferta e troca da banca, estado/local/objetivo/recompensa dos eventos.
- Manter listas roláveis e ajustar tamanhos para desktop e touch sem cortar ações ou cobrir o mundo com janelas fora da tela.
- Não mudar contratos, reputação, comércio, combate, manifesto de cargueiro ou resultados de eventos.

## Verificação

- Abrir os três painéis e conferir ícones, textos, tooltips, estados desabilitados e fechamento.
- Ativar conversar, abrir banca, mudar comprar/vender, selecionar uma oferta e abrir/fechar o diário sem alterar regras do jogo.
- Testar o tamanho dos painéis em 1280×720, 390×844 e 480×320; listas longas devem rolar dentro do painel.
- Rodar a suíte completa, exports Android/Web/Windows e deploy de Pages.
- Inspecionar a página publicada em desktop e touch e conferir que cada painel pode ser aberto e fechado sem erro JavaScript.
- Manter cada GDScript editado com no máximo 400 linhas.

## Fora deste pacote

- Adicionar novas profissões, itens, contratos, ofertas, recompensas ou tipos de evento.
- Alterar os resultados de amizade, coerção, combate, compra, venda e abordagens.
- Fechar a auditoria geral ou declarar a versão 1.0.

## Estado

Estável em `master` com o código `2ebd2a9`. A suíte local passou com 39 verificações; Actions `50609656328` passou gameplay smoke, exports Android/Web/Windows, artefato e Pages. A publicação foi aberta em 1280×720, 390×844 e 480×320, sem erro JavaScript; diário de eventos conferido visualmente. Os testes verificam ícones, tooltips, encaminhamento de ações e limites dos painéis nas três resoluções. A auditoria de 1.0 continua aberta.
