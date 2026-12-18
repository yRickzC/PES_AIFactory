# Update 0.36 — Espécies inteligentes geradas por seed

## Objetivo

Dar aos moradores da vila identidades de espécie procedurais e visíveis, preparadas para serem reutilizadas por assentamentos e comunidades espaciais futuras. Cada espécie deve ser reproduzível no mesmo mundo e ter uma identidade diferente em mundos com outras seeds.

## Origem e decisão de escopo

**Visão do usuário:** espécies inteligentes devem variar e ser catalogáveis; nomes devem vir de combinações amplas para reduzir repetições entre jogadores. NPCs também precisam continuar gerados e manter suas rotinas.

**Fatia escolhida pelo assistente:** transformar a identidade hoje limitada a dois nomes fixos em uma combinação determinística de sílabas, seed, paleta e forma. Usar os quatro moradores já existentes como população de teste, sem mudar quantidade, profissão, relações, pedidos ou horários. A apresentação usa geometria e cores existentes; não requer arte ou áudio novos.

## Escopo fechado

- Gerar `species_seed` estável a partir da seed do mundo e do índice do morador.
- Formar nome, ID de catálogo, paleta visual e perfil corporal com tabelas próprias para espécies inteligentes. A combinação de três sílabas deve oferecer centenas de nomes; incluir a seed na identidade estável para diferenciar espécies mesmo em caso de colisão nominal.
- Dar a cada morador um nome individual e uma espécie distintos como campos separados; exibir a espécie na linha do morador próximo.
- Usar a paleta para variar a cor da pele e o perfil para acrescentar pequenas marcas, orelhas ou chifres por desenho geométrico. Manter a cor das roupas associada à profissão e a silhueta legível.
- Preservar quantidade de moradores, profissões, relações com o jogador, rotinas, pedidos, tarefas, vila e defesa atuais.
- Atualizar saves para v28. Ao carregar v27 ou anterior, gerar a nova espécie deterministicamente a partir da seed/vila sem resetar nomes pessoais, relações, pedidos, rotinas ou contratos. Salvar campos procedurais para preservar a identidade em v28.
- Atualizar HUD e testes de migração. Não alterar fauna, catálogo de companheiros ou comportamento de combate neste pacote.

## Fora deste pacote

- Novos papéis de NPC, mais habitantes, relações entre NPCs, facções, aldeias extras, comércio ou missões.
- Escravidão, rebelião, fuga, sabotagem ou eventos de vingança.
- Espécies capturáveis, novos animais, novos tipos de combate ou vantagens entre espécies.
- Nave espacial, retratos, geração de imagens, gravações de áudio ou assets externos.
- Mudar a seed/posição/rotina de um morador quando um save v27 for migrado.

## Tarefas

### Documentação

- [x] Registrar 0.35 estável no Brain: código `d6f4ca2`, Actions run #85 verde.
- [x] Publicar este plano em `master` e esperar Actions verde antes de implementar: commit `481f1c0`, run #86 verde.

### Produção

- [x] Gerar ID, nome, seed, paleta e forma de espécie com combinações determinísticas.
- [x] Exibir variação geométrica da espécie sem ocultar a profissão ou a personalidade individual do morador.
- [x] Mostrar o nome da espécie no HUD de proximidade.
- [x] Salvar e carregar identidades em v28; migrar v27 mantendo os dados individuais existentes.

### Verificação e entrega

- [x] Confirmar que a mesma seed repete espécie, nome e aparência; seeds distintas geram identidades diferentes na população de teste.
- [x] Confirmar que as quatro profissões e rotinas da vila permanecem intactas e que o HUD mostra espécie e profissão.
- [x] Confirmar save v28, round-trip de campos de espécie e migração v27 sem perder nomes pessoais, relação, pedido, rotina ou contrato.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [x] Fazer push de código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages: commit `d63ffd1`, run #87 verde.

## Critérios de saída

- Os quatro residentes mantêm papéis e rotinas, mas deixam de compartilhar uma espécie fixa alternada.
- Identidade e aparência do mesmo residente são estáveis ao recarregar e ao migrar um save.
- A espécie é legível tanto pelo nome no HUD quanto por uma variação visual pequena e clara.
- O save v27 migra sem perder estado social ou trabalho.
- O push documental e o push de código terminam verdes no Actions.

## Registro de execução

- **Push de documentação:** commit `481f1c0` em `master`; Actions run #86 verde antes da implementação.
- **Verificação local:** gameplay (`godot --headless --path . --script tests/verify_game.gd`), smoke (`godot --headless --path . --quit-after 2`), `graphify update .` e `git diff --check` aprovados.
- **Push de código:** commit `d63ffd1` em `master`.
- **Actions do código:** run #87 verde em gameplay, exports Android/Web/Windows, uploads e deploy Pages.
- **Estabilidade:** Update 0.36 concluído; ciclo 0.37 começa pela documentação.

- **Estabilidade anterior:** Update 0.35, documentação `39001ce`/Actions #84 e código `d6f4ca2`/Actions #85 verdes.
- **Push documental:** pendente.
- **Verificação local:** pendente.
- **Push de código:** pendente.
- **Actions do código:** pendente.
