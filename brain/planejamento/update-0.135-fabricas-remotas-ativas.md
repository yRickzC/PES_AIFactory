# Update 0.135 — Fábricas planetárias ativas fora de foco

## Lacuna confirmada

Fábricas do jogador salvam edifícios, minério, buffers, temperatura e estado de energia por corpo, mas a cadeia só avança quando a superfície planetária está ativa. Ao voltar à base, viajar ou explorar outro corpo, as máquinas remotas ficam congeladas. A instalação NPC e o cargueiro do 0.132 têm ciclos próprios e não substituem a continuidade da fábrica do jogador.

## Objetivo

Manter as fábricas de superfícies visitadas produzindo durante o tempo de jogo, mesmo quando o jogador está em outro planeta, em órbita ou na base. Reusar as regras atuais de energia, combustível, temperatura, extração, correias e fundição, com população e reservas independentes por corpo.

## Escopo

1. Avançar, em ordem determinística por corpo, cada superfície visitada que tenha uma fábrica do jogador. Corpos sem edifícios industriais não entram na simulação.
2. Preservar a cadeia real de minério finito, buffer, fundidora e logística; sem energia, combustível ou proteção térmica, as máquinas pausam segundo as regras atuais.
3. Atualizar fábricas em tempo de jogo enquanto o jogador estiver em outra camada ou corpo. Não usar relógio de parede nem simular períodos com o jogo fechado.
4. Manter a superfície em que o jogador está usando o ciclo normal, sem atualizar a mesma fábrica duas vezes. Limitar custo por ciclo e tratar retornos atrasados sem produzir carga explosiva em um único frame.
5. Persistir edifícios, reservas, energia, buffers e progresso parcial de ciclo antes de trocar de corpo ou salvar. Manter cada fábrica ligada ao ID do seu planeta.
6. Reaplicar clima e fundação do planeta original ao simular uma fábrica distante. Não permitir que uma máquina produza sobre lava ou frio sem as proteções já exigidas pela superfície.
7. Preservar saves v63. Só aumentar a versão de save se a nova simulação exigir campos que não possam ser derivados com segurança do estado atual.

## Fora deste pacote

- Novas máquinas, itens ou linhas de receita.
- Produção de fábricas quando o jogo está fechado.
- Instalações NPC, que seguem o ciclo e a economia próprios documentados no 0.132.
- Transporte automático de carga entre planetas; a fábrica produz e guarda os itens no corpo de origem.

## Critérios de saída

- Uma fábrica de outro corpo avança durante o tempo de jogo e transforma somente recursos realmente disponíveis.
- Minério, combustível, energia e capacidade de buffers são conservados; não surgem itens no inventário do jogador.
- Máquina fria, sem energia ou sobre lava sem fundação não avança. Proteção correta permite retomar a produção.
- Voltar ao corpo não duplica nem reinicia o ciclo; o depósito e os buffers refletem o tempo simulado.
- Save/load v63 preserva vários corpos sem misturar recursos ou atualizar duas vezes a superfície ativa.
- A suíte completa, exports Android/Web/Windows e Pages passam; a wiki mostra que fábricas continuam no tempo de jogo, sem prometer produção offline.

## Registro de execução

- [ ] Confirmar o ciclo de fábrica remota quando o jogador deixa uma superfície.
- [ ] Implementar avanço limitado de corpos inativos, reutilizando energia, clima e receitas existentes.
- [ ] Testar produção, pausas ambientais, limite de minério, múltiplos corpos e save/load v63.
- [ ] Passar testes, exports, deploy e revisão da página publicada.
