# Update 0.97 — Armaduras no PvP

## Origem

O usuário pediu armaduras e acessórios úteis, combate dinâmico e PvP. O 0.92 já entrega peças equipáveis com bônus; o 0.96 conecta as armas ao duelo. Falta que a proteção equipada altere o dano PvP de forma legível.

As referências são inspiração. Manter a fabricação em lista, a mochila drag-and-drop e os slots atuais de cabeça, peito, pernas e acessórios sem copiar a composição de telas de outro jogo.

## Objetivo

Fazer armaduras e o broche de guarda protegerem o jogador em duelos locais. O anfitrião deriva a mitigação dos IDs de equipamento aceitos, mantém dano mínimo de um e ignora valores numéricos enviados pelos clientes.

## Escopo fechado

- Transportar os IDs dos seis slots atuais no estado da sessão e normalizar cada valor pelo tipo do slot usando o catálogo de equipamento. Remover IDs desconhecidos, peças no slot errado e cópias duplicadas.
- Aumentar a versão do protocolo para rejeitar sessões antigas sem estado de equipamento.
- Calcular a proteção no anfitrião: somar defesa de capacete/peitoral/pernas; aplicar o broche de guarda como um ponto adicional de redução em golpes de pelo menos dois pontos; nunca reduzir dano abaixo de um.
- Mostrar ao defensor quanto equipamento mitigou em um golpe recebido. Manter dano base, habilidade, alcance, esquiva, recarga e invulnerabilidade definidos pelo anfitrião.
- Sincronizar o equipamento validado em snapshots, entrada e reconexão. Preservar save v58 e retorno após derrota.
- Preservar a mochila arrastável, as seis vagas de equipamento e a fabricação em lista em desktop e mobile.
- Limitar a validação a IDs e tipos de slot conhecidos. A sessão direta não prova que o outro processo possui a peça no próprio save; não apresentar isso como autenticação de inventário.
- Manter todos os arquivos GDScript abaixo de 400 linhas.

## Tarefas

### Documentação

- Publicar este plano e atualizar o roteiro, o Brain e o quadro de tarefas antes do código.
- Definir o formato do loadout, as regras de mitigação e a limitação de propriedade remota.

### Produção

- Normalizar slots e calcular mitigação a partir de `player_equipment_catalog.gd`.
- Incluir loadout no estado de sessão, no protocolo PvP e nos snapshots do duelo.
- Fazer o anfitrião aplicar defesa e broche ao dano real; rejeitar IDs inválidos e ignorar `damage`, `defense` ou reduções enviados pelo cliente.
- Informar o defensor quando o equipamento reduzir um golpe.
- Reutilizar a lista de receitas, a mochila e a UI de equipamento existente.

### Verificação e entrega

- Em dois processos Godot, conferir ataque sem equipamento, defesa de capacete/peitoral, redução do broche, dano mínimo de um e combinação de itens.
- Tentar IDs desconhecidos, itens no slot errado, duplicatas e números de dano/defesa adulterados; confirmar que o anfitrião não usa estatísticas fornecidas pelo cliente.
- Conferir ataque de espada/martelo, habilidades, esquiva, derrota, retorno e reconexão com loadout.
- Rodar a suíte completa, Graphify, exports Android/Web/Windows e Pages.
- Revisar a interface publicada em desktop e mobile para confirmar que a lista de fabricação, a mochila arrastável e os seis slots continuam utilizáveis.

## Fora deste pacote

- Autenticar posse de itens em saves remotos ou criar progressão ranqueada.
- Aplicar bônus de movimento ou alcance de mineração ao deslocamento PvP.
- Criar servidor WSS ou declarar que Pages hospeda PvP online.
- Alterar receitas, slots, arte ou equilíbrio fora da mitigação necessária.

## Critérios de saída

- Capacete, peitoral e broche reduzem dano conforme o catálogo, com mínimo de um ponto por golpe.
- O anfitrião deriva a proteção de IDs válidos e ignora qualquer defesa ou dano numérico enviado pelo cliente.
- Loadout, feedback, habilidades, reconexão e retorno passam no teste de dois processos.
- Interface de fabricação, mochila e equipamento passa regressão em desktop/mobile; suíte, exports e Pages passam.

## Estado

Estável em `master` no código `34b7a14`. A suíte completa e o teste PvP em dois processos passaram localmente; Actions `50587836526` passou gameplay smoke, exports Android/Web/Windows e deploy Pages. A página publicada abriu em desktop e mobile sem erros JavaScript.
