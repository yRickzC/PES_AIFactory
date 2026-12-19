# Update 0.76 — Tripulação e fundição orbital

## Origem

O usuário descreveu naves modulares com tripulantes recrutados nas vilas, profissões mantidas a bordo e pequenas linhas de produção automáticas. A oficina já permite montar e abastecer a nave, mas ainda não transporta moradores nem produz itens durante a órbita.

## Objetivo

Provar uma primeira rotina de trabalho a bordo: um ferreiro contratado pode deixar a vila, embarcar numa nave equipada e fundir minério da carga enquanto a nave está em órbita.

## Escopo fechado

### Módulos e recrutamento

- Adicionar alojamento, com capacidade de um tripulante, e fundição orbital à grade lógica da nave. Ambos usam materiais existentes, ocupam massa e precisam estar conectados ao computador central.
- A janela do ferreiro mostra a opção de recrutá-lo para a nave. Exigir pedido concluído, relação mínima 20, ausência de hostilidade/ameaça e alojamento e fundição instalados no projeto ainda não lançado.
- Ao aceitar, o morador sai do assentamento e entra no manifesto da nave. A primeira fatia é cooperativa e aceita um ferreiro; não adiciona coerção nem outros ofícios.
- A oficina orbital mostra nome, profissão, capacidade de alojamento e condição atual da fundição.

### Produção a bordo

- Em órbita, o ferreiro opera a fundição a partir da carga: 1 minério de ferro + 1 minério de carbono produzem 1 placa de aço a cada 3 segundos.
- Sem tripulante, estrutura, ingredientes ou espaço/capacidade na carga, o processo pausa sem consumir material nem perder a fila.
- Produtos ficam no porão e continuam sujeitos à capacidade e massa já implementadas; não há geração grátis no inventário do jogador.

### Save e compatibilidade

- Salvar manifesto da tripulação e progresso parcial da receita na nave (save v45).
- Saves v44 carregam com manifesto vazio e mantêm desenho, combustível, carga, rotas e dados dos moradores.
- Ao carregar, validar funções, limite de alojamento e vínculo entre módulos; dados inválidos não podem bloquear o save.

## Fora deste pacote

- Outros ofícios a bordo, trabalho forçado, interiores navegáveis ou desembarque da tripulação.
- Novas receitas e elementos químicos; a fundição usa minério e produto que já existem.

## Verificação

- Testar custo/conexão e massa dos módulos, condições de recrutamento, saída do morador da vila, produção em órbita com e sem carga/ingredientes, bloqueio sem capacidade, save/load v45 e migração v44.
- Importar o projeto e rodar a suíte completa; o workflow valida gameplay, APK Android, Web, Windows e Pages.

## Critérios de saída

- A tripulação só entra quando há capacidade e posto válidos; o mesmo ferreiro não pode ser duplicado.
- Um ciclo de produção consome exatamente os dois minérios e coloca uma placa de aço no porão sem exceder a capacidade.
- Save novo e v44 preservam dados e retomam o jogo; suíte e workflow ficam verdes antes do update seguinte.

## Resultado estável

- Estável em `master`: código `fa6c222`; Actions #159 verde em gameplay, exports Android/Web/Windows e Pages.
- Importação Godot e suíte completa passaram localmente. O teste cobre convite pelo painel do ferreiro, produção de aço, pausa sem insumos/tripulação, limite de carga e migração de saves v44.
