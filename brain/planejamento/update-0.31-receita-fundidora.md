# Update 0.31 — Seleção de receita da fundidora

**Origem:** proposta do assistente para complementar o modo automático da liga de aço do Update 0.30, preservando a liberdade de desenhar as linhas de produção.

## Objetivo

Permitir ao jogador escolher o produto de cada fundidora para que uma entrada compartilhada de minérios não force todas as máquinas a priorizar aço.

## Escopo fechado

- `E` perto da fundidora percorre `Automático → Chapa de cobre → Chapa de ferro → Aço → Automático`, atuando somente na máquina mais próxima.
- Automático conserva integralmente a regra do Update 0.30: ferro e carbono juntos produzem aço; sem o par, a fundidora mantém as receitas atuais.
- Chapa de cobre aceita `copper_ore` ou `carbon_ore`, com cobre primeiro e carbono como equivalente.
- Chapa de ferro consome `iron_ore`.
- Aço consome uma unidade de `iron_ore` e uma de `carbon_ore`.
- Um modo escolhido espera pelos ingredientes correspondentes. Não consome minério parcial nem troca para outro produto.
- Trocar o modo redefine o tempo parcial da fundição. Nenhum minério é consumido, devolvido ou deslocado pela interação.
- A fundidora mostra o modo atual e o produto escolhido no status; a interação confirma a mudança. Uma saída bloqueada conserva a carga e os ingredientes.
- Save v26 persiste `smelter_recipe_mode`. Saves v25 ou anteriores e valores inválidos carregam no modo `automatic`.
- Sem itens, máquinas, receitas, custos, efeitos de áudio ou imagens novos.

## Regras de seleção e consumo

1. O modo automático permanece o padrão para fundidoras novas e saves migrados.
2. O modo cobre seleciona o primeiro minério de cobre ou carbono disponível; ferro fica no buffer.
3. O modo ferro seleciona somente ferro; cobre e carbono ficam no buffer.
4. O modo aço só prepara um ciclo se os dois minérios necessários estiverem presentes.
5. Só consumir ingredientes quando o ciclo terminou e o destino tem espaço, igual ao contrato atual da fundidora.
6. Uma interação próxima muda somente a fundidora mais perto do jogador; as demais interações por `E` continuam escolhendo sua máquina-alvo mais próxima.

## Fora deste pacote

- Novos produtos, receitas ou velocidades.
- Lista de receitas, painel de fábrica, prioridades de entrada, separadores automáticos ou configuração em lote.
- Troca de item no buffer ao mudar de modo.
- Balanceamento da liga, perfuradora avançada ou perfuradora elétrica.

## Tarefas

### Documentação

- [x] Registrar o modo da fundidora, fechar o Update 0.30 como estável e publicar o primeiro push documental em `master`.
- [x] Confirmar Actions verde antes de iniciar código.

### Produção

- [x] Adicionar modos `automatic`, `copper_plate`, `iron_plate` e `steel_plate`; manter `automatic` como padrão.
- [x] Integrar `E` ao alvo de interação de superfície mais próximo, sem disparar duas ações.
- [x] Fazer receitas específicas aguardarem ingredientes e preservar excedentes e saídas bloqueadas.
- [x] Exibir modo atual e resultado previsto no status da fundidora e confirmar a troca.
- [x] Salvar em v26 e migrar v25 ou anterior para modo automático.

### Verificação e entrega

- [x] Testar ciclo completo dos quatro modos e segunda volta para automático.
- [x] Testar minério ausente, mistura de tipos, ingrediente excedente e progresso parcial ao trocar modo.
- [x] Testar saída por esteira, bloqueio e inventário sem perda de minério.
- [x] Testar interação com outras máquinas próximas e garantir que só um alvo mude por `E`.
- [x] Testar save v26, migração v25 e normalização de modo desconhecido.
- [x] Rodar gameplay, smoke headless, `graphify update .` e `git diff --check` localmente.
- [x] Publicar o push de código e confirmar Actions verde para gameplay, exports Android/Web/Windows, uploads e Pages.

## Critérios de saída

- `E` alterna os quatro modos apenas na fundidora mais próxima.
- `automatic` conserva a produção de aço do Update 0.30 e as receitas anteriores.
- Modos específicos só consomem ingredientes da receita selecionada; faltas ou bloqueios não consomem recursos.
- O produto escolhido e a espera por minério ou espaço ficam claros no status.
- Save v26 preserva o modo; save v25 ou anterior carrega em automático e mantém os demais dados.
- Os pushes documental e de código terminam verdes no Actions, com exports Android, Web, Windows e Pages.

## Registro de execução

- **Estabilidade anterior:** Update 0.30, documentação `5441965`/run #74 e código `b8dc5b8`/run #75 verdes.
- **Push documental:** `a36d6a4` / Actions #76 verde.
- **Verificação local:** gameplay (`godot --headless --path . --script tests/verify_game.gd`), startup headless (`godot --headless --path . --quit`), `graphify update .` e `git diff --check` aprovados.
- **Push de código:** `7675846`.
- **Actions do código:** run #77 verde; gameplay, exports Android/Web/Windows, uploads e Pages aprovados.
